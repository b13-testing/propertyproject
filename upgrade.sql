-- Run after v1 schema. Tenant links are created by landlord for an existing verified auth user.
create table if not exists public.tenant_links(owner uuid not null references auth.users(id), tenant_id uuid not null references public.records(id) on delete cascade, user_id uuid not null references auth.users(id), primary key(owner,tenant_id,user_id));
alter table public.tenant_links enable row level security;
revoke all on public.tenant_links from anon, authenticated;
create or replace function public.link_tenant(p_tenant uuid,p_email text) returns void language plpgsql security definer set search_path='' as $$
declare target uuid; begin
 if not exists(select 1 from public.records where id=p_tenant and owner=auth.uid() and kind='Tenants' and lower(data->>'email')=lower(p_email)) then raise exception 'Tenant not found'; end if;
 select id into target from auth.users where lower(email)=lower(p_email) and email_confirmed_at is not null;
 if target is null then raise exception 'Tenant must first register and verify email'; end if;
 insert into public.tenant_links values(auth.uid(),p_tenant,target) on conflict do nothing;
end $$;
create or replace function public.unlink_tenant(p_tenant uuid) returns void language sql security definer set search_path='' as $$ delete from public.tenant_links where owner=auth.uid() and tenant_id=p_tenant $$;
create or replace function public.tenant_records() returns table(id uuid,kind text,data jsonb) language sql stable security definer set search_path='' as $$
 with t as (select r.* from public.records r join public.tenant_links l on l.tenant_id=r.id and l.owner=r.owner where l.user_id=auth.uid() and r.kind='Tenants'),
 leases as (select r.* from public.records r join t on r.owner=t.owner and r.data->>'tenant'=t.id::text where r.kind='Leases'),
 charges as (select r.* from public.records r join leases l on r.owner=l.owner and r.data->>'lease'=l.id::text where r.kind='Charges'),
 units as (select distinct r.* from public.records r join leases l on r.owner=l.owner and r.id::text=l.data->>'unit' where r.kind='Units')
 select t.id,t.kind,jsonb_build_object('name',t.data->>'name') from t union all
 select l.id,l.kind,l.data from leases l union all select c.id,c.kind,c.data from charges c union all
 select r.id,r.kind,r.data from public.records r join charges c on r.owner=c.owner and r.data->>'charge'=c.id::text where r.kind='Payments' union all
 select u.id,u.kind,jsonb_build_object('name',u.data->>'name','property',u.data->>'property') from units u union all
 select distinct r.id,r.kind,jsonb_build_object('name',r.data->>'name') from public.records r join units u on r.owner=u.owner and r.id::text=u.data->>'property' where r.kind='Properties'
$$;
revoke all on function public.link_tenant(uuid,text),public.unlink_tenant(uuid),public.tenant_records() from public,anon;
grant execute on function public.link_tenant(uuid,text),public.unlink_tenant(uuid),public.tenant_records() to authenticated;
