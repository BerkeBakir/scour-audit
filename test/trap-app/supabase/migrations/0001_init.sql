-- Core schema for Notes

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null unique,
  role text not null default 'user',
  credits integer not null default 3,
  created_at timestamptz not null default now()
);

create table public.notes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  content text not null default '',
  archived boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id),
  amount numeric(10, 2) not null,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table public.reset_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  token text not null,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.notes enable row level security;

create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = id);

create policy "notes_select" on public.notes
  for select using (true);

create policy "notes_insert_own" on public.notes
  for insert with check (auth.uid() = owner_id);

create policy "notes_update_own" on public.notes
  for update using (auth.uid() = owner_id);

insert into storage.buckets (id, name, public)
values ('attachments', 'attachments', true);
