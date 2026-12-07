-- Contract PIC: the staff member in charge of a contract.
-- The PIC can see the contract, like staff assigned for commission.
--
-- Run this whole file once in the Supabase SQL editor (or `supabase db push`).

alter table public.contracts
  add column if not exists pic_id uuid references public.profiles (id) on delete set null;

create index if not exists contracts_pic_idx on public.contracts (pic_id);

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
      where c.id::text = target_contract
        and (c.created_by = auth.uid() or c.pic_id = auth.uid())
    )
    or exists (
      select 1 from public.contract_staff cs
      where cs.contract_id::text = target_contract and cs.staff_id = auth.uid()
    );
$$;
