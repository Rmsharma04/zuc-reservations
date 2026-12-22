-- ZUC reservations schema. Run once in Supabase → SQL Editor.
-- Data is only reachable through PIN-checked functions; the table itself is closed to the public key.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table private.settings (key text primary key, value text not null);
insert into private.settings values ('pin', 'SET_YOUR_PIN');   -- change PIN later: update private.settings set value='1234' where key='pin';

create table public.reservations (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  res_date date not null,
  guest_name text not null,
  veg_pax int not null default 0 check (veg_pax >= 0),
  nonveg_pax int not null default 0 check (nonveg_pax >= 0),
  meal text not null default 'Dinner' check (meal in ('Lunch','Dinner')),
  res_time text,
  mobile text,
  advance numeric not null default 0,
  status text not null default 'Confirmed' check (status in ('Confirmed','Pending','Cancelled')),
  notes text
);
alter table public.reservations enable row level security;
revoke all on public.reservations from anon, authenticated;

create or replace function private.check_pin(p text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p is null or p <> (select value from private.settings where key='pin') then
    raise exception 'Invalid PIN' using errcode = '28000';
  end if;
end $$;

create or replace function public.zuc_list(p_pin text)
returns setof public.reservations
language plpgsql security definer set search_path = '' as $$
begin
  perform private.check_pin(p_pin);
  return query select * from public.reservations order by res_date, created_at;
end $$;

create or replace function public.zuc_save(p_pin text, p jsonb)
returns public.reservations
language plpgsql security definer set search_path = '' as $$
declare r public.reservations;
begin
  perform private.check_pin(p_pin);
  if (p->>'id') is null then
    insert into public.reservations (res_date, guest_name, veg_pax, nonveg_pax, meal, res_time, mobile, advance, status, notes)
    values ((p->>'res_date')::date, p->>'guest_name', coalesce((p->>'veg_pax')::int,0), coalesce((p->>'nonveg_pax')::int,0),
            coalesce(p->>'meal','Dinner'), p->>'res_time', p->>'mobile', coalesce((p->>'advance')::numeric,0),
            coalesce(p->>'status','Confirmed'), p->>'notes')
    returning * into r;
  else
    update public.reservations set
      res_date=(p->>'res_date')::date, guest_name=p->>'guest_name',
      veg_pax=coalesce((p->>'veg_pax')::int,0), nonveg_pax=coalesce((p->>'nonveg_pax')::int,0),
      meal=coalesce(p->>'meal','Dinner'), res_time=p->>'res_time', mobile=p->>'mobile',
      advance=coalesce((p->>'advance')::numeric,0), status=coalesce(p->>'status','Confirmed'), notes=p->>'notes'
    where id=(p->>'id')::bigint returning * into r;
  end if;
  return r;
end $$;

create or replace function public.zuc_delete(p_pin text, p_id bigint)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform private.check_pin(p_pin);
  delete from public.reservations where id = p_id;
end $$;

revoke execute on function public.zuc_list(text), public.zuc_save(text, jsonb), public.zuc_delete(text, bigint) from public;
grant execute on function public.zuc_list(text), public.zuc_save(text, jsonb), public.zuc_delete(text, bigint) to anon, authenticated;
revoke execute on function private.check_pin(text) from public;
