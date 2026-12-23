-- ZUC reservations schema (applied to Supabase project zuc-reservations).
create table public.reservations (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  res_date date not null,
  guest_name text not null,
  veg_pax int not null default 0 check (veg_pax >= 0),
  nonveg_pax int not null default 0 check (nonveg_pax >= 0),
  meal text not null default 'Dinner',
  res_time text,
  mobile text,
  advance numeric not null default 0,
  status text not null default 'Pending' check (status in ('Paid','Pending','Walk-in','Cancelled')),
  notes text
);
alter table public.reservations enable row level security;
revoke all on public.reservations from anon, authenticated;
-- Access goes through the functions zuc_list(), zuc_save(jsonb), zuc_delete(bigint) (security definer).

-- Added later: booking source
alter table public.reservations add column source text
  check (source in ('Regular','WhatsApp','Word of mouth','Ads','Others'));
