-- Run this in the Supabase SQL editor.
create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null default 'Other',
  district text not null,
  payment integer not null default 0,
  payment_type text not null default 'Daily Cash',
  meals_provided boolean not null default false,
  transport_provided boolean not null default false,
  job_date text not null default 'Today',
  is_urgent boolean not null default false,
  contact_number text not null,
  description text not null,
  created_at timestamptz not null default now()
);

alter table public.jobs
  add column if not exists category text not null default 'Other',
  add column if not exists district text,
  add column if not exists payment integer,
  add column if not exists payment_type text not null default 'Daily Cash',
  add column if not exists meals_provided boolean not null default false,
  add column if not exists transport_provided boolean not null default false,
  add column if not exists job_date text,
  add column if not exists is_urgent boolean not null default false,
  add column if not exists contact_number text,
  add column if not exists description text,
  add column if not exists created_at timestamptz not null default now();

alter table public.jobs enable row level security;

create policy if not exists "Public can read jobs"
  on public.jobs
  for select
  to anon, authenticated
  using (true);
