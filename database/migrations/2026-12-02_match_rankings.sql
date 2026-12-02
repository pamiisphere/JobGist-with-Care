-- Family ranking of mutual matches (ground truth for matching / fit summary evaluation, Objective 2).
-- After a mutual match, a family compares up to 4 caregivers (shown in random order) and ranks them 1..n,
-- then picks 1-3 reasons for their first choice.
create table if not exists public.match_rankings (
  id            uuid primary key default gen_random_uuid(),
  family_id     uuid not null references public.profiles(id) on delete cascade,
  job_post_id   uuid references public.job_posts(id) on delete cascade,
  -- [{caregiver_id, match_id, family_rank, system_rank, fit_score, distance_km, summary_model}]
  items         jsonb not null,
  shown_order   text[] not null,            -- caregiver ids in the (shuffled) order the family saw
  top_reasons   text[] not null default '{}', -- e.g. 'tag:bedridden', 'distance', 'wage', 'experience', 'profile'
  created_at    timestamptz not null default now()
);

create index if not exists match_rankings_family_idx on public.match_rankings (family_id, created_at desc);

alter table public.match_rankings enable row level security;

grant select, insert on public.match_rankings to authenticated;
-- schema.sql revokes default privileges, so the backend (service_role) needs an explicit grant
grant all on public.match_rankings to service_role;

drop policy if exists "match_rankings: insert own" on public.match_rankings;
create policy "match_rankings: insert own" on public.match_rankings
  for insert to authenticated with check (family_id = auth.uid());

drop policy if exists "match_rankings: read own" on public.match_rankings;
create policy "match_rankings: read own" on public.match_rankings
  for select to authenticated using (family_id = auth.uid());
