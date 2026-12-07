# Database setup (Supabase)

The `migrations/` folder holds every database change, in order. Run each new
file once.

## Apply Phase 1

1. Open the Supabase dashboard → **SQL Editor** → **New query**.
2. Paste all of `migrations/20261206000000_phase1_roles_payments_commissions.sql`
   and click **Run**. It is safe to run again if something fails halfway.

The migration:

- adds staff profiles with a role (`admin`, `finance`, `staff`)
- replaces the old "anyone can read" rules: you must log in to see any data
- adds the contract PDF, total commission, payment stages, commission shares
  and commission payouts
- creates three private file buckets: `contract-files`, `payment-proofs`,
  `commission-proofs`

## Apply the contract PIC change

Paste all of `migrations/20261207000000_contract_pic.sql` into the SQL Editor
and click **Run**. It adds the PIC (staff member in charge) to contracts and
lets the PIC see their contracts.

## Apply the contract number change

Paste all of `migrations/20261207010000_contract_number_sequence.sql` into the
SQL Editor and click **Run**. New contracts then get their number
(`FI-2026-001`, `FI-2026-002`, ...) from the database, so two people can never
get the same one.

## Create staff accounts

1. **Authentication → Sign In / Providers**: turn off **Allow new users to sign
   up**, so only you can create accounts.
2. **Authentication → Users → Add user → Create new user**: enter the staff
   member's email and a password, and tick **Auto Confirm User**.
3. Every new user starts as `staff`. To make someone admin or finance, run in
   the SQL Editor:

```sql
update public.profiles
set role = 'admin', full_name = 'Wilson', department = 'Management'
where id = (select id from auth.users where email = 'name@company.com');
```

## Who can see what

| | Admin | Finance | Staff |
|---|---|---|---|
| Customers | all | all | all |
| Contracts | all | all | only ones they created, are PIC of, or are assigned to |
| Payment stages | edit | edit | view, for their contracts |
| Commission | edit | edit | only their own share and payouts |
| Change roles | yes | no | no |
| Delete customers/contracts | yes | no | no |
