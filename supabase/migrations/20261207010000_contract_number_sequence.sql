-- Contract numbers are assigned by the database: FI-<year>-<NNN>.
--
-- The app used to work out the next number from the contracts it could see.
-- Staff only see their own contracts, so two people could get the same number
-- and saving failed on the unique check. The database sees every contract,
-- so it always picks a free number.
--
-- Run this whole file once in the Supabase SQL editor (or `supabase db push`).

create or replace function public.assign_contract_number()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  contract_year text;
  next_sequence integer;
begin
  if new.contract_number is not null and btrim(new.contract_number) <> '' then
    return new;
  end if;

  contract_year := extract(year from coalesce(new.contract_date, current_date))::text;

  -- One contract number at a time, so two saves at once cannot collide.
  perform pg_advisory_xact_lock(hashtext('contract_number_' || contract_year));

  select coalesce(max(substring(contract_number from '^FI-\d{4}-(\d+)$')::integer), 0) + 1
  into next_sequence
  from public.contracts
  where contract_number like 'FI-' || contract_year || '-%';

  new.contract_number := 'FI-' || contract_year || '-' || lpad(next_sequence::text, 3, '0');
  return new;
end;
$$;

drop trigger if exists contracts_assign_number on public.contracts;
create trigger contracts_assign_number
before insert on public.contracts
for each row execute function public.assign_contract_number();
