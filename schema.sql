create table public.records (
 id uuid primary key,
 owner uuid not null default auth.uid() references auth.users(id),
 kind text not null check (kind in ('Properties','Units','Tenants','Leases','Charges','Payments','Deposits','Maintenance','Expenses')),
 data jsonb not null check (jsonb_typeof(data) = 'object')
);
alter table public.records enable row level security;
create policy own_records on public.records for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
revoke all on public.records from anon;
grant select, insert, update, delete on public.records to authenticated;
create index records_owner_kind on public.records(owner,kind);
create unique index unique_charge on public.records(owner,(data->>'lease'),(data->>'month')) where kind='Charges';
