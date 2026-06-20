-- WhenWorks Supabase Auth + RLS setup
-- Run this in Supabase SQL Editor after backing up your current tables.

-- 1) Add ownership to polls.
alter table public.polls
  add column if not exists owner_id uuid references auth.users(id) on delete set null;

-- 2) Enable Row Level Security.
alter table public.polls enable row level security;
alter table public.votes enable row level security;

-- 3) Remove older policies with these names if you re-run this script.
drop policy if exists "polls are readable with code" on public.polls;
drop policy if exists "authenticated admins can create polls" on public.polls;
drop policy if exists "poll owners can update polls" on public.polls;
drop policy if exists "poll owners can delete polls" on public.polls;
drop policy if exists "votes are readable for app results" on public.votes;
drop policy if exists "anyone can submit votes for existing polls" on public.votes;
drop policy if exists "anyone can update their named vote for existing polls" on public.votes;

-- 4) Poll policies.
-- The app uses a share code, so poll rows must be readable by people with the code.
-- Note: RLS cannot prove that someone "knows the code"; it only sees the resulting query.
create policy "polls are readable with code"
on public.polls
for select
to anon, authenticated
using (true);

-- Only logged-in admins can create polls, and the owner_id must be their own auth user id.
create policy "authenticated admins can create polls"
on public.polls
for insert
to authenticated
with check (owner_id = auth.uid());

-- Only the creator can modify/delete their polls.
create policy "poll owners can update polls"
on public.polls
for update
to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

create policy "poll owners can delete polls"
on public.polls
for delete
to authenticated
using (owner_id = auth.uid());

-- 5) Vote policies.
-- This keeps the current simple app behavior: anyone with the code can submit/update a response.
-- For a small scheduling poll, that may be acceptable.
create policy "votes are readable for app results"
on public.votes
for select
to anon, authenticated
using (
  exists (
    select 1 from public.polls p
    where p.code = votes.poll_code
  )
);

create policy "anyone can submit votes for existing polls"
on public.votes
for insert
to anon, authenticated
with check (
  exists (
    select 1 from public.polls p
    where p.code = votes.poll_code
  )
);

create policy "anyone can update their named vote for existing polls"
on public.votes
for update
to anon, authenticated
using (
  exists (
    select 1 from public.polls p
    where p.code = votes.poll_code
  )
)
with check (
  exists (
    select 1 from public.polls p
    where p.code = votes.poll_code
  )
);

-- 6) Recommended unique constraint for vote upsert.
-- Skip this if you already have an equivalent unique constraint.
do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'votes_poll_code_voter_name_key'
  ) then
    alter table public.votes
      add constraint votes_poll_code_voter_name_key unique (poll_code, voter_name);
  end if;
end $$;
