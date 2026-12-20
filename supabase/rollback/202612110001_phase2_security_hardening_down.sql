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

-- 0. Report what this rollback will discard (read-only; nothing changes here).
do $$
declare
  v_count bigint;
  item record;
begin
  for item in
    select * from (values
      ('public.admin_allowlist',   'select count(*) from public.admin_allowlist',   'admin allowlist row(s) (the admin keeps admin through user_roles)'),
      ('public.admin_role_events', 'select count(*) from public.admin_role_events', 'admin audit-log event(s) (export them first to keep the history)'),
      ('public.quizzes',           'select count(*) from public.quizzes',           'quiz(zes)'),
      ('public.quiz_questions',    'select count(*) from public.quiz_questions',    'quiz question(s)'),
      ('public.quiz_answer_keys',  'select count(*) from public.quiz_answer_keys',  'answer key(s)')
    ) as v(tbl, q, label)
  loop
    if to_regclass(item.tbl) is not null then
      execute item.q into v_count;
      raise notice 'Rollback will permanently delete % %.', v_count, item.label;
    end if;
  end loop;

  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'quiz_attempts' and column_name = 'quiz_id') then
    execute 'select count(*) from public.quiz_attempts where quiz_id is not null' into v_count;
    raise notice 'Rollback keeps % database-scored quiz attempt(s) but removes their link to a quiz.', v_count;
  end if;
  if exists (select 1 from information_schema.columns
             where table_schema = 'public' and table_name = 'certificates' and column_name = 'revoked_at') then
    execute 'select count(*) from public.certificates where revoked_at is not null' into v_count;
    if v_count > 0 then
      raise notice 'WARNING: % revoked certificate(s) will lose their revocation and show as VALID again. Note them before continuing.', v_count;
    end if;
  end if;
end;
$$;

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

-- 6. Self-check: every Phase 2 object is gone and every original policy is back.
--    If anything is wrong, raise an error so that the WHOLE rollback is undone.
do $$
declare
  v_problems text[] := '{}';
  v_name text;
begin
  foreach v_name in array array['public.admin_allowlist', 'public.admin_role_events', 'public.quizzes',
                                'public.quiz_questions', 'public.quiz_options', 'public.quiz_answer_keys',
                                'public.user_roles_single_admin_idx', 'public.admin_allowlist_single_row_idx',
                                'public.quiz_attempts_user_quiz_idx']
  loop
    if to_regclass(v_name) is not null then v_problems := v_problems || ('still exists: ' || v_name); end if;
  end loop;

  foreach v_name in array array['admin_email', 'is_designated_admin', 'validate_admin_allowlist', 'mirror_admin_allowlist',
                                'enforce_single_admin', 'bootstrap_admin', 'revoke_admin', 'handle_user_updated',
                                'sync_user_role', 'lesson_is_published', 'quiz_is_published', 'validate_quiz',
                                'validate_answer_key', 'remove_option_from_answer_key', 'start_lesson', 'complete_lesson',
                                'issue_certificate_if_eligible', 'submit_quiz', 'verify_certificate', 'admin_list_learners']
  loop
    if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
               where n.nspname = 'public' and p.proname = v_name) then
      v_problems := v_problems || ('function still exists: ' || v_name);
    end if;
  end loop;

  if exists (select 1 from pg_trigger
             where not tgisinternal
               and tgname in ('on_auth_user_updated_check_admin', 'on_auth_user_updated_sync_role',
                              'user_roles_enforce_single_admin', 'admin_allowlist_validate', 'admin_allowlist_mirror',
                              'quizzes_set_updated_at', 'quiz_questions_set_updated_at', 'quiz_answer_keys_set_updated_at',
                              'quizzes_validate', 'quiz_answer_keys_validate', 'quiz_options_cleanup_answer_key')) then
    v_problems := v_problems || 'a Phase 2 trigger still exists'::text;
  end if;

  if exists (select 1 from information_schema.columns
             where table_schema = 'public'
               and ((table_name = 'quiz_attempts' and column_name = 'quiz_id')
                 or (table_name = 'certificates' and column_name in ('recipient_name', 'course_title', 'revoked_at', 'revoked_reason')))) then
    v_problems := v_problems || 'a Phase 2 column still exists'::text;
  end if;

  if exists (select 1 from pg_constraint where conname = 'profiles_display_name_length') then
    v_problems := v_problems || 'constraint profiles_display_name_length still exists'::text;
  end if;

  if exists (select 1 from pg_policies where schemaname = 'public' and policyname = 'certificates_admin_revoke') then
    v_problems := v_problems || 'policy certificates_admin_revoke still exists'::text;
  end if;
  foreach v_name in array array['roles_admin_manage', 'progress_insert_own', 'progress_update_own', 'progress_admin_read',
                                'quiz_insert_own', 'quiz_admin_read', 'certificates_admin_manage']
  loop
    if not exists (select 1 from pg_policies where schemaname = 'public' and policyname = v_name) then
      v_problems := v_problems || ('original policy missing: ' || v_name);
    end if;
  end loop;

  if pg_get_functiondef('public.current_user_is_admin()'::regprocedure) like '%admin_allowlist%' then
    v_problems := v_problems || 'current_user_is_admin() was not restored'::text;
  end if;

  if cardinality(v_problems) > 0 then
    raise exception 'Rollback self-check failed, so nothing was changed: %', array_to_string(v_problems, '; ');
  end if;
  raise notice 'Rollback self-check passed: all Phase 2 objects removed, original policies and functions restored.';
end;
$$;

commit;
