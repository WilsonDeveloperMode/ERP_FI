-- Phase 1: staff logins and roles, contract PDF, payment stages, commissions.
--
-- Roles:
--   admin   - full access, manages staff roles
--   finance - sees and edits all contracts, payments and commissions
--   staff   - sees only contracts they created or are assigned to,
--             and only their own commission
--
-- Run this whole file once in the Supabase SQL editor (or `supabase db push`).

-- ---------------------------------------------------------------------------
-- Profiles and roles
-- ---------------------------------------------------------------------------

do $$ begin
  create type public.app_role as enum ('admin', 'finance', 'staff');
exception when duplicate_object then null;
end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  department text,
  role public.app_role not null default 'staff',
  created_at timestamptz not null default timezone('utc', now())
);

-- Create a profile automatically for every new login account.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Profiles for accounts that already exist.
insert into public.profiles (id, full_name)
select id, split_part(email, '@', 1) from auth.users
on conflict (id) do nothing;

create or replace function public.my_role()
returns public.app_role
language sql
stable
security definer
set search_path = ''
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_manager()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(public.my_role() in ('admin', 'finance'), false);
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(public.my_role() = 'admin', false);
$$;

alter table public.profiles enable row level security;

drop policy if exists "staff can read profiles" on public.profiles;
create policy "staff can read profiles"
on public.profiles for select to authenticated
using (true);

drop policy if exists "admin manages profiles" on public.profiles;
create policy "admin manages profiles"
on public.profiles for update to authenticated
using (public.is_admin())
with check (public.is_admin());

-- ---------------------------------------------------------------------------
-- Contracts: owner, PDF file, commission pool, status values
-- ---------------------------------------------------------------------------

alter table public.contracts
  add column if not exists created_by uuid references auth.users (id) default auth.uid(),
  add column if not exists contract_file_path text,
  add column if not exists commission_pool numeric(14, 2) not null default 0
    check (commission_pool >= 0);

-- PDD statuses: Pending, Active, Completed.
update public.contracts
set status = case
  when status = 'Active' then 'Active'
  when status = 'Completed' then 'Completed'
  else 'Pending'
end
where status not in ('Pending', 'Active', 'Completed');

alter table public.contracts alter column status set default 'Pending';

-- Only admin/finance may set the commission pool or change who owns a contract.
create or replace function public.protect_contract_fields()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if public.is_manager() then
    return new;
  end if;

  if tg_op = 'INSERT' then
    new.created_by := auth.uid();
    new.commission_pool := 0;
  else
    new.created_by := old.created_by;
    new.commission_pool := old.commission_pool;
  end if;
  return new;
end;
$$;

drop trigger if exists contracts_protect_fields on public.contracts;
create trigger contracts_protect_fields
before insert or update on public.contracts
for each row execute function public.protect_contract_fields();

alter table public.contracts drop constraint if exists contracts_status_check;
alter table public.contracts
  add constraint contracts_status_check
  check (status in ('Pending', 'Active', 'Completed'));

-- ---------------------------------------------------------------------------
-- Staff assigned to a contract, with their share of the commission pool
-- ---------------------------------------------------------------------------

create table if not exists public.contract_staff (
  id uuid primary key default gen_random_uuid(),
  contract_id uuid not null references public.contracts (id) on delete cascade,
  staff_id uuid not null references public.profiles (id) on delete restrict,
  responsibility text,
  commission_percent numeric(5, 2) not null
    check (commission_percent > 0 and commission_percent <= 100),
  created_at timestamptz not null default timezone('utc', now()),
  unique (contract_id, staff_id)
);

create index if not exists contract_staff_staff_idx on public.contract_staff (staff_id);

-- Shares on one contract can never add up to more than 100%.
create or replace function public.check_commission_total()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  total numeric;
begin
  select coalesce(sum(commission_percent), 0) into total
  from public.contract_staff
  where contract_id = new.contract_id;

  if total > 100 then
    raise exception 'Commission shares for this contract add up to % percent (maximum 100).', total
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

drop trigger if exists contract_staff_total_check on public.contract_staff;
create trigger contract_staff_total_check
after insert or update on public.contract_staff
for each row execute function public.check_commission_total();

-- ---------------------------------------------------------------------------
-- Visibility helpers (security definer so policies don't recurse)
-- ---------------------------------------------------------------------------

create or replace function public.can_view_contract(target_contract text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_manager()
    or exists (
      select 1 from public.contracts c
      where c.id::text = target_contract and c.created_by = auth.uid()
    )
    or exists (
      select 1 from public.contract_staff cs
      where cs.contract_id::text = target_contract and cs.staff_id = auth.uid()
    );
$$;

create or replace function public.can_edit_contract(target_contract text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select public.is_manager()
    or exists (
      select 1 from public.contracts c
      where c.id::text = target_contract and c.created_by = auth.uid()
    );
$$;

-- ---------------------------------------------------------------------------
-- Payment stages (split payments)
-- ---------------------------------------------------------------------------

create table if not exists public.payment_stages (
  id uuid primary key default gen_random_uuid(),
  contract_id uuid not null references public.contracts (id) on delete cascade,
  stage_number integer not null check (stage_number > 0),
  label text,
  due_date date not null,
  amount numeric(14, 2) not null check (amount > 0),
  status text not null default 'Pending' check (status in ('Pending', 'Paid')),
  paid_at date,
  proof_path text,
  notes text,
  created_at timestamptz not null default timezone('utc', now()),
  unique (contract_id, stage_number),
  check (status <> 'Paid' or paid_at is not null)
);

-- Stages can never add up to more than the contract value.
create or replace function public.check_payment_stage_total()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  stages_total numeric;
  contract_total numeric;
begin
  select coalesce(sum(amount), 0) into stages_total
  from public.payment_stages
  where contract_id = new.contract_id;

  select total_amount into contract_total
  from public.contracts
  where id = new.contract_id;

  if stages_total > contract_total then
    raise exception 'Payment stages add up to %, more than the contract value %.',
      stages_total, contract_total
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

drop trigger if exists payment_stages_total_check on public.payment_stages;
create trigger payment_stages_total_check
after insert or update on public.payment_stages
for each row execute function public.check_payment_stage_total();

-- ---------------------------------------------------------------------------
-- Commission payouts (with proof of payment)
-- ---------------------------------------------------------------------------

create table if not exists public.commission_payouts (
  id uuid primary key default gen_random_uuid(),
  contract_staff_id uuid not null references public.contract_staff (id) on delete cascade,
  amount numeric(14, 2) not null check (amount > 0),
  paid_at date not null default current_date,
  proof_path text,
  notes text,
  recorded_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default timezone('utc', now())
);

create index if not exists commission_payouts_staff_idx
  on public.commission_payouts (contract_staff_id);

-- One row per staff member per contract, with the amount worked out automatically.
create or replace view public.commission_overview
with (security_invoker = true)
as
select
  cs.id as contract_staff_id,
  cs.contract_id,
  c.contract_number,
  c.project_title,
  c.customer_name,
  c.status as contract_status,
  c.commission_pool,
  cs.staff_id,
  p.full_name as staff_name,
  p.department,
  cs.responsibility,
  cs.commission_percent,
  round(c.commission_pool * cs.commission_percent / 100, 2) as commission_amount,
  coalesce(paid.total, 0) as paid_amount
from public.contract_staff cs
join public.contracts c on c.id = cs.contract_id
join public.profiles p on p.id = cs.staff_id
left join lateral (
  select sum(cp.amount) as total
  from public.commission_payouts cp
  where cp.contract_staff_id = cs.id
) paid on true;

-- ---------------------------------------------------------------------------
-- Row Level Security: replace the old "anyone can read" rules
-- ---------------------------------------------------------------------------

-- Customers: every logged-in staff member can read and add; admin deletes.
drop policy if exists "public can read customers" on public.customers;
drop policy if exists "public can insert customers" on public.customers;
drop policy if exists "public can update customers" on public.customers;

drop policy if exists "staff read customers" on public.customers;
create policy "staff read customers"
on public.customers for select to authenticated using (true);

drop policy if exists "staff add customers" on public.customers;
create policy "staff add customers"
on public.customers for insert to authenticated with check (true);

drop policy if exists "staff update customers" on public.customers;
create policy "staff update customers"
on public.customers for update to authenticated using (true) with check (true);

drop policy if exists "admin deletes customers" on public.customers;
create policy "admin deletes customers"
on public.customers for delete to authenticated using (public.is_admin());

-- Contracts: staff see only their own; managers see all.
drop policy if exists "public can read contracts" on public.contracts;
drop policy if exists "public can insert contracts" on public.contracts;

drop policy if exists "read visible contracts" on public.contracts;
create policy "read visible contracts"
on public.contracts for select to authenticated
using (created_by = auth.uid() or public.can_view_contract(id::text));

drop policy if exists "staff create contracts" on public.contracts;
create policy "staff create contracts"
on public.contracts for insert to authenticated
with check (created_by = auth.uid() or public.is_manager());

drop policy if exists "edit own contracts" on public.contracts;
create policy "edit own contracts"
on public.contracts for update to authenticated
using (created_by = auth.uid() or public.is_manager())
with check (created_by = auth.uid() or public.is_manager());

drop policy if exists "admin deletes contracts" on public.contracts;
create policy "admin deletes contracts"
on public.contracts for delete to authenticated using (public.is_admin());

-- Payment stages: visible with the contract; finance/admin record them.
alter table public.payment_stages enable row level security;

drop policy if exists "read payment stages" on public.payment_stages;
create policy "read payment stages"
on public.payment_stages for select to authenticated
using (public.can_view_contract(contract_id::text));

drop policy if exists "managers write payment stages" on public.payment_stages;
create policy "managers write payment stages"
on public.payment_stages for all to authenticated
using (public.is_manager())
with check (public.is_manager());

-- Contract staff: each staff member sees only their own share.
alter table public.contract_staff enable row level security;

drop policy if exists "read own commission share" on public.contract_staff;
create policy "read own commission share"
on public.contract_staff for select to authenticated
using (public.is_manager() or staff_id = auth.uid());

drop policy if exists "managers write contract staff" on public.contract_staff;
create policy "managers write contract staff"
on public.contract_staff for all to authenticated
using (public.is_manager())
with check (public.is_manager());

-- Commission payouts: each staff member sees only their own.
alter table public.commission_payouts enable row level security;

drop policy if exists "read own commission payouts" on public.commission_payouts;
create policy "read own commission payouts"
on public.commission_payouts for select to authenticated
using (
  public.is_manager()
  or exists (
    select 1 from public.contract_staff cs
    where cs.id = contract_staff_id and cs.staff_id = auth.uid()
  )
);

drop policy if exists "managers write commission payouts" on public.commission_payouts;
create policy "managers write commission payouts"
on public.commission_payouts for all to authenticated
using (public.is_manager())
with check (public.is_manager());

-- ---------------------------------------------------------------------------
-- File storage (private buckets)
--   contract-files:     <contract_id>/<file>.pdf
--   payment-proofs:     <contract_id>/<stage_id>-<file>
--   commission-proofs:  <staff_id>/<payout file>
-- ---------------------------------------------------------------------------

insert into storage.buckets (id, name, public)
values
  ('contract-files', 'contract-files', false),
  ('payment-proofs', 'payment-proofs', false),
  ('commission-proofs', 'commission-proofs', false)
on conflict (id) do nothing;

drop policy if exists "read contract files" on storage.objects;
create policy "read contract files"
on storage.objects for select to authenticated
using (
  bucket_id = 'contract-files'
  and public.can_view_contract((storage.foldername(name))[1])
);

drop policy if exists "upload contract files" on storage.objects;
create policy "upload contract files"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'contract-files'
  and public.can_edit_contract((storage.foldername(name))[1])
);

drop policy if exists "replace contract files" on storage.objects;
create policy "replace contract files"
on storage.objects for update to authenticated
using (
  bucket_id = 'contract-files'
  and public.can_edit_contract((storage.foldername(name))[1])
);

drop policy if exists "read payment proofs" on storage.objects;
create policy "read payment proofs"
on storage.objects for select to authenticated
using (
  bucket_id = 'payment-proofs'
  and public.can_view_contract((storage.foldername(name))[1])
);

drop policy if exists "managers write payment proofs" on storage.objects;
create policy "managers write payment proofs"
on storage.objects for insert to authenticated
with check (bucket_id = 'payment-proofs' and public.is_manager());

drop policy if exists "managers replace payment proofs" on storage.objects;
create policy "managers replace payment proofs"
on storage.objects for update to authenticated
using (bucket_id = 'payment-proofs' and public.is_manager());

drop policy if exists "read commission proofs" on storage.objects;
create policy "read commission proofs"
on storage.objects for select to authenticated
using (
  bucket_id = 'commission-proofs'
  and (public.is_manager() or (storage.foldername(name))[1] = auth.uid()::text)
);

drop policy if exists "managers write commission proofs" on storage.objects;
create policy "managers write commission proofs"
on storage.objects for insert to authenticated
with check (bucket_id = 'commission-proofs' and public.is_manager());
