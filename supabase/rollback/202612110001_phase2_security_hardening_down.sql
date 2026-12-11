-- =============================================================================
-- ROLLBACK for 202612110001_phase2_security_hardening.sql
-- =============================================================================
-- Returns the database schema to exactly how 202612100001_initial_schema.sql
-- left it. Kept outside supabase/migrations so the CLI never runs it by accident.
--
-- BEFORE RUNNING: take a backup (Dashboard → Database → Backups, or pg_dump).
--
-- PERMANENT DATA LOSS on rollback:
--   * the admin allowlist and the admin_role_events audit log (tables are dropped;
--     export admin_role_events first if you want to keep the history)
--   * every quiz, question, option and answer key (tables are dropped)
--   * quiz_attempts.quiz_id links (attempts are kept, but no longer tied to a quiz)
--   * certificates' recipient_name, course_title and revocation details
-- KEPT: the current administrator stays admin. Their user_roles row is still
--   'admin', which is what the pre-Phase-2 schema uses.
-- NOT undone (deliberately):
--   * accounts demoted from admin by Phase 2 stay learners
--   * display names back-filled from full_name stay filled in
--   * progress rows, attempts and certificates created through the Phase 2
--     functions stay (they are valid rows under the old schema)
--
-- The file has its own BEGIN/COMMIT, so it is all-or-nothing: if any statement
-- fails, nothing is changed. Run the whole file (SQL Editor, or `psql -f`, without -1).
-- =============================================================================

begin;

-- 1. Triggers, admin allowlist and quiz tables
drop trigger if exists on_auth_user_updated_check_admin on auth.users;
drop trigger if exists on_auth_user_updated_sync_role on auth.users;  -- name used by an earlier draft
drop trigger if exists user_roles_enforce_single_admin on public.user_roles;

-- Dropping the table does not fire its delete trigger, so user_roles keeps the
-- current admin's 'admin' row.
drop table if exists public.admin_allowlist;
drop table if exists public.admin_role_events;

alter table public.quiz_attempts drop column if exists quiz_id;  -- also drops quiz_attempts_user_quiz_idx
drop table if exists public.quiz_answer_keys;
drop table if exists public.quiz_options;
drop table if exists public.quiz_questions;
drop table if exists public.quizzes;

alter table public.certificates
  drop column if exists recipient_name,
  drop column if exists course_title,
  drop column if exists revoked_at,
  drop column if exists revoked_reason;

drop index if exists public.user_roles_single_admin_idx;
alter table public.profiles drop constraint if exists profiles_display_name_length;

-- 2. Policies: remove Phase 2's, restore the originals
drop policy if exists "certificates_admin_revoke" on public.certificates;

create policy "roles_admin_manage" on public.user_roles
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

create policy "progress_insert_own" on public.lesson_progress
for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "progress_update_own" on public.lesson_progress
for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "progress_admin_read" on public.lesson_progress
for select to authenticated
using ((select public.current_user_is_admin()));

create policy "quiz_insert_own" on public.quiz_attempts
for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "quiz_admin_read" on public.quiz_attempts
for select to authenticated
using ((select public.current_user_is_admin()));

create policy "certificates_admin_manage" on public.certificates
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

-- 3. Functions: drop Phase 2's, restore the originals
drop function if exists public.admin_list_learners();
drop function if exists public.verify_certificate(text);
drop function if exists public.submit_quiz(uuid, jsonb);
drop function if exists public.complete_lesson(uuid);
drop function if exists public.issue_certificate_if_eligible(uuid);
drop function if exists public.start_lesson(uuid);
drop function if exists public.quiz_is_published(uuid);
drop function if exists public.remove_option_from_answer_key();
drop function if exists public.validate_answer_key();
drop function if exists public.validate_quiz();
drop function if exists public.lesson_is_published(uuid);
drop function if exists public.handle_user_updated();
drop function if exists public.revoke_admin(uuid, text);
drop function if exists public.bootstrap_admin(uuid);
drop function if exists public.mirror_admin_allowlist();
drop function if exists public.validate_admin_allowlist();
drop function if exists public.sync_user_role(uuid);  -- name used by an earlier draft
drop function if exists public.enforce_single_admin();

create or replace function public.current_user_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role = 'admin'
  );
$$;

drop function if exists public.is_designated_admin(uuid);
drop function if exists public.admin_email();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''));

  insert into public.user_roles (user_id, role)
  values (new.id, 'learner');

  return new;
end;
$$;

-- 4. Privileges: back to the pre-Phase-2 state (Supabase's default ALL grants).
revoke update (display_name, avatar_url) on public.profiles from authenticated;
grant all on
  public.profiles, public.user_roles, public.courses, public.modules, public.lessons,
  public.lesson_progress, public.quiz_attempts, public.certificates
to anon, authenticated;

grant execute on function public.handle_new_user(), public.set_updated_at() to public, anon, authenticated;
revoke all on function public.current_user_is_admin() from public;
grant execute on function public.current_user_is_admin() to anon, authenticated;

-- 5. If Phase 2 was applied with the Supabase CLI, forget it in the migration
--    history so `supabase db push` would apply it again.
do $$
begin
  if to_regclass('supabase_migrations.schema_migrations') is not null then
    delete from supabase_migrations.schema_migrations where version = '202612110001';
  end if;
end;
$$;

commit;
