-- JAMUNITED 2027 parent commitment responses
-- Parent access is restricted to athlete records linked through artistic_guardian_access.
-- Staff access is limited to active admin/coach accounts.
create table if not exists public.artistic_jamunited_2027_commitments (
  id uuid primary key default gen_random_uuid(),
  athlete_id uuid not null references public.artistic_athlete_profiles(id) on delete cascade,
  parent_guardian_name text not null,
  parent_guardian_email text not null,
  parent_guardian_phone text,
  participation_interest text not null check (participation_interest in ('yes','no')),
  confirms_training_commitment boolean not null default false,
  confirms_jan23_availability boolean not null default false,
  acknowledges_selection_criteria boolean not null default false,
  parent_comments text,
  submitted_by uuid not null references auth.users(id),
  submitted_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (athlete_id)
);
alter table public.artistic_jamunited_2027_commitments enable row level security;
grant select, insert, update on public.artistic_jamunited_2027_commitments to authenticated;
drop policy if exists "JamUnited guardian read linked athlete commitment" on public.artistic_jamunited_2027_commitments;
create policy "JamUnited guardian read linked athlete commitment"
on public.artistic_jamunited_2027_commitments for select to authenticated
using (exists (select 1 from public.artistic_guardian_access ga where ga.athlete_id = artistic_jamunited_2027_commitments.athlete_id and ga.guardian_user_id = (select auth.uid()) and ga.access_status = 'active'));
drop policy if exists "JamUnited guardian submit linked athlete commitment" on public.artistic_jamunited_2027_commitments;
create policy "JamUnited guardian submit linked athlete commitment"
on public.artistic_jamunited_2027_commitments for insert to authenticated
with check (submitted_by = (select auth.uid()) and exists (select 1 from public.artistic_guardian_access ga where ga.athlete_id = artistic_jamunited_2027_commitments.athlete_id and ga.guardian_user_id = (select auth.uid()) and ga.access_status = 'active'));
drop policy if exists "JamUnited guardian update linked athlete commitment" on public.artistic_jamunited_2027_commitments;
create policy "JamUnited guardian update linked athlete commitment"
on public.artistic_jamunited_2027_commitments for update to authenticated
using (exists (select 1 from public.artistic_guardian_access ga where ga.athlete_id = artistic_jamunited_2027_commitments.athlete_id and ga.guardian_user_id = (select auth.uid()) and ga.access_status = 'active'))
with check (submitted_by = (select auth.uid()) and exists (select 1 from public.artistic_guardian_access ga where ga.athlete_id = artistic_jamunited_2027_commitments.athlete_id and ga.guardian_user_id = (select auth.uid()) and ga.access_status = 'active'));
drop policy if exists "JamUnited staff manage commitments" on public.artistic_jamunited_2027_commitments;
create policy "JamUnited staff manage commitments"
on public.artistic_jamunited_2027_commitments for all to authenticated
using (exists (select 1 from public.artistic_portal_staff s where s.user_id = (select auth.uid()) and s.is_active = true and s.role in ('admin','coach')))
with check (exists (select 1 from public.artistic_portal_staff s where s.user_id = (select auth.uid()) and s.is_active = true and s.role in ('admin','coach')));
