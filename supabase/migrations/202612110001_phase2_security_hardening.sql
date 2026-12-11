-- =============================================================================
-- Claude Learning Hub: Phase 2, security hardening
-- =============================================================================
-- Status: FOR REVIEW. Test on a development Supabase project before production.
-- Requires: 202612100001_initial_schema.sql to be applied first.
-- Rollback: supabase/rollback/202612110001_phase2_security_hardening_down.sql
--
-- Run it with the Supabase CLI (each migration runs in one transaction), or paste
-- the whole file into the SQL Editor and run it in one go. Do not add BEGIN/COMMIT.
--
-- What this migration does:
--   1. Locks the administrator role to ONE account: jaykaransingh9388@gmail.com,
--      and only after that address is verified.
--   2. Replaces Supabase's broad default table grants with explicit grants.
--   3. Stops learners writing their own progress, quiz scores and certificates:
--      those are now written only by database functions that check the rules.
--   4. Adds quiz tables, with the answer key readable by the administrator only.
--   5. Adds functions: start_lesson, complete_lesson, submit_quiz,
--      issue_certificate_if_eligible, verify_certificate, admin_list_learners.
--   6. Fixes learner names: new sign-ups store display_name (old sign-ups that
--      sent full_name are back-filled).
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 0. Pre-flight check
-- -----------------------------------------------------------------------------
do $$
begin
  if to_regclass('public.user_roles') is null or to_regclass('public.lessons') is null then
    raise exception 'Apply 202612100001_initial_schema.sql before this migration.';
  end if;
end;
$$;


-- -----------------------------------------------------------------------------
-- 1. Single administrator
-- -----------------------------------------------------------------------------
-- The one address allowed to hold the admin role. To change the administrator,
-- write a new migration that replaces this function. Nothing in the app can change it.
create or replace function public.admin_email()
returns text
language sql
immutable
set search_path = ''
as $$
  select 'jaykaransingh9388@gmail.com'::text
$$;

-- True when the given account is the verified, active administrator account.
create or replace function public.is_designated_admin(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users u
    where u.id = p_user_id
      and lower(u.email) = public.admin_email()
      and u.email_confirmed_at is not null
      and u.deleted_at is null
  );
$$;

-- Admin check used by every policy. Requires BOTH the admin role row AND the
-- account to still be the verified designated email: if either is missing,
-- the user is not an admin. Re-checked on every request, so a change takes effect
-- immediately, even while an old login token is still valid.
create or replace function public.current_user_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_roles r
    where r.user_id = (select auth.uid())
      and r.role = 'admin'
      and public.is_designated_admin(r.user_id)
  );
$$;

-- Enforced for EVERY writer (browser, service role, SQL editor): an admin row
-- may only exist for the designated account.
create or replace function public.enforce_single_admin()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.role = 'admin' and not public.is_designated_admin(new.user_id) then
    raise exception 'The admin role is reserved for the designated administrator account.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists user_roles_enforce_single_admin on public.user_roles;
create trigger user_roles_enforce_single_admin
before insert or update on public.user_roles
for each row execute function public.enforce_single_admin();

-- Gives the account the role its email allows: admin for the verified designated
-- email, learner for everyone else.
create or replace function public.sync_user_role(p_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role public.app_role;
begin
  if not exists (select 1 from auth.users where id = p_user_id) then
    return;
  end if;
  v_role := case when public.is_designated_admin(p_user_id) then 'admin' else 'learner' end;
  insert into public.user_roles (user_id, role)
  values (p_user_id, v_role)
  on conflict (user_id) do update
    set role = excluded.role
    where public.user_roles.role is distinct from excluded.role;
end;
$$;

-- Demote any account that holds admin but is not the designated, verified one.
-- (Must run before the unique index and trigger checks below.)
do $$
declare
  v_demoted integer;
begin
  update public.user_roles r
  set role = 'learner'
  where r.role = 'admin' and not public.is_designated_admin(r.user_id);
  get diagnostics v_demoted = row_count;
  if v_demoted > 0 then
    raise notice 'Phase 2: demoted % account(s) that held admin without being the designated administrator.', v_demoted;
  end if;
end;
$$;

-- At most one admin row can ever exist.
create unique index if not exists user_roles_single_admin_idx
on public.user_roles ((true)) where role = 'admin';

-- Promote the designated account now if it is already registered and verified.
do $$
begin
  perform public.sync_user_role(u.id)
  from auth.users u
  where lower(u.email) = public.admin_email();
end;
$$;

-- Sign-up: create the profile, then give the role. Reads display_name, and
-- falls back to full_name (sent by the earlier version of the app).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    left(btrim(coalesce(
      nullif(new.raw_user_meta_data ->> 'display_name', ''),
      new.raw_user_meta_data ->> 'full_name',
      ''
    )), 100)
  )
  on conflict (id) do nothing;

  insert into public.user_roles (user_id, role)
  values (new.id, 'learner')
  on conflict (user_id) do nothing;

  perform public.sync_user_role(new.id);
  return new;
end;
$$;

-- Email verified, email changed, account soft-deleted: recalculate the role.
-- Verifying the designated email promotes it. Changing it away demotes it.
create or replace function public.handle_user_updated()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.sync_user_role(new.id);
  return new;
end;
$$;

drop trigger if exists on_auth_user_updated_sync_role on auth.users;
create trigger on_auth_user_updated_sync_role
after update of email, email_confirmed_at, deleted_at on auth.users
for each row execute function public.handle_user_updated();

-- Role changes are never made from the browser, not even by the admin.
drop policy if exists "roles_admin_manage" on public.user_roles;


-- -----------------------------------------------------------------------------
-- 2. Profiles: back-fill names and constrain length
-- -----------------------------------------------------------------------------
update public.profiles p
set display_name = left(btrim(u.raw_user_meta_data ->> 'full_name'), 100)
from auth.users u
where u.id = p.id
  and p.display_name = ''
  and coalesce(btrim(u.raw_user_meta_data ->> 'full_name'), '') <> '';

alter table public.profiles
  drop constraint if exists profiles_display_name_length;
alter table public.profiles
  add constraint profiles_display_name_length check (char_length(display_name) <= 100) not valid;


-- -----------------------------------------------------------------------------
-- 3. Publication helpers (used by policies and functions)
-- -----------------------------------------------------------------------------
create or replace function public.lesson_is_published(p_lesson_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.lessons l
    join public.modules m on m.id = l.module_id
    join public.courses c on c.id = m.course_id
    where l.id = p_lesson_id
      and l.status = 'published' and m.status = 'published' and c.status = 'published'
  );
$$;


-- -----------------------------------------------------------------------------
-- 4. Quiz tables
-- -----------------------------------------------------------------------------
create table if not exists public.quizzes (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  lesson_id uuid references public.lessons(id) on delete cascade,  -- null = course-level quiz
  slug text not null,
  title text not null,
  description text not null default '',
  pass_mark integer not null default 70 check (pass_mark between 1 and 100),
  max_attempts integer check (max_attempts is null or max_attempts between 1 and 100),
  status public.content_status not null default 'draft',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (course_id, slug)
);

create table if not exists public.quiz_questions (
  id uuid primary key default gen_random_uuid(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  prompt text not null,
  question_type text not null default 'single' check (question_type in ('single', 'multiple')),
  points integer not null default 1 check (points between 1 and 100),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.quiz_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.quiz_questions(id) on delete cascade,
  label text not null,
  sort_order integer not null default 0
);

-- The answer key lives in its own table, which only the administrator can read.
create table if not exists public.quiz_answer_keys (
  question_id uuid primary key references public.quiz_questions(id) on delete cascade,
  correct_option_ids uuid[] not null check (cardinality(correct_option_ids) >= 1),
  explanation text not null default '',
  updated_at timestamptz not null default now()
);

create index if not exists quizzes_course_sort_idx on public.quizzes(course_id, sort_order);
create index if not exists quizzes_lesson_idx on public.quizzes(lesson_id);
create index if not exists quiz_questions_quiz_sort_idx on public.quiz_questions(quiz_id, sort_order);
create index if not exists quiz_options_question_sort_idx on public.quiz_options(question_id, sort_order);

drop trigger if exists quizzes_set_updated_at on public.quizzes;
create trigger quizzes_set_updated_at before update on public.quizzes
for each row execute function public.set_updated_at();
drop trigger if exists quiz_questions_set_updated_at on public.quiz_questions;
create trigger quiz_questions_set_updated_at before update on public.quiz_questions
for each row execute function public.set_updated_at();
drop trigger if exists quiz_answer_keys_set_updated_at on public.quiz_answer_keys;
create trigger quiz_answer_keys_set_updated_at before update on public.quiz_answer_keys
for each row execute function public.set_updated_at();

-- A lesson-level quiz must belong to a lesson of the same course.
create or replace function public.validate_quiz()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.lesson_id is not null and not exists (
    select 1 from public.lessons l join public.modules m on m.id = l.module_id
    where l.id = new.lesson_id and m.course_id = new.course_id
  ) then
    raise exception 'Quiz lesson must belong to the quiz''s course.' using errcode = '23514';
  end if;
  return new;
end;
$$;
drop trigger if exists quizzes_validate on public.quizzes;
create trigger quizzes_validate before insert or update on public.quizzes
for each row execute function public.validate_quiz();

-- Answer-key options must belong to the question; single-choice has exactly one.
create or replace function public.validate_answer_key()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_type text;
begin
  select question_type into v_type from public.quiz_questions where id = new.question_id;
  new.correct_option_ids := array(select distinct unnest(new.correct_option_ids));
  if exists (
    select 1 from unnest(new.correct_option_ids) as o(id)
    where not exists (select 1 from public.quiz_options q where q.id = o.id and q.question_id = new.question_id)
  ) then
    raise exception 'Answer key contains an option that does not belong to this question.' using errcode = '23514';
  end if;
  if v_type = 'single' and cardinality(new.correct_option_ids) <> 1 then
    raise exception 'A single-choice question needs exactly one correct option.' using errcode = '23514';
  end if;
  return new;
end;
$$;
drop trigger if exists quiz_answer_keys_validate on public.quiz_answer_keys;
create trigger quiz_answer_keys_validate before insert or update on public.quiz_answer_keys
for each row execute function public.validate_answer_key();

-- Deleting an option removes it from the answer key. If it was the last correct
-- option, the delete fails: update the answer key first.
create or replace function public.remove_option_from_answer_key()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  update public.quiz_answer_keys
  set correct_option_ids = array_remove(correct_option_ids, old.id)
  where question_id = old.question_id and old.id = any(correct_option_ids);
  return old;
end;
$$;
drop trigger if exists quiz_options_cleanup_answer_key on public.quiz_options;
create trigger quiz_options_cleanup_answer_key after delete on public.quiz_options
for each row execute function public.remove_option_from_answer_key();

create or replace function public.quiz_is_published(p_quiz_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.quizzes q
    join public.courses c on c.id = q.course_id
    where q.id = p_quiz_id
      and q.status = 'published' and c.status = 'published'
      and (q.lesson_id is null or public.lesson_is_published(q.lesson_id))
  );
$$;


-- -----------------------------------------------------------------------------
-- 5. Changes to existing learner-record tables
-- -----------------------------------------------------------------------------
-- quiz_id is set only by submit_quiz(). Older rows (quiz_id null) were written
-- directly by browsers, so they are kept but never count towards a certificate.
alter table public.quiz_attempts
  add column if not exists quiz_id uuid references public.quizzes(id) on delete set null;
create index if not exists quiz_attempts_user_quiz_idx on public.quiz_attempts(user_id, quiz_id, attempted_at desc);

-- Certificates keep the name and course title as they were when issued, and can be
-- revoked rather than deleted.
alter table public.certificates
  add column if not exists recipient_name text not null default '',
  add column if not exists course_title text not null default '',
  add column if not exists revoked_at timestamptz,
  add column if not exists revoked_reason text;

update public.certificates c
set recipient_name = coalesce(p.display_name, ''),
    course_title = co.title
from public.courses co, public.profiles p
where co.id = c.course_id and p.id = c.user_id
  and c.course_title = '';

do $$
declare
  v_legacy_attempts integer;
  v_progress integer;
  v_certificates integer;
begin
  select count(*) into v_legacy_attempts from public.quiz_attempts where quiz_id is null;
  select count(*) into v_progress from public.lesson_progress;
  select count(*) into v_certificates from public.certificates;
  raise notice 'Phase 2: existing rows kept: % legacy quiz attempts (ignored for certificates), % lesson progress rows, % certificates.',
    v_legacy_attempts, v_progress, v_certificates;
end;
$$;


-- -----------------------------------------------------------------------------
-- 6. Row Level Security policies
-- -----------------------------------------------------------------------------
alter table public.quizzes enable row level security;
alter table public.quiz_questions enable row level security;
alter table public.quiz_options enable row level security;
alter table public.quiz_answer_keys enable row level security;

-- Learner records: reads stay "own or admin"; direct writes are removed.
drop policy if exists "progress_insert_own" on public.lesson_progress;
drop policy if exists "progress_update_own" on public.lesson_progress;
drop policy if exists "progress_admin_read" on public.lesson_progress;     -- duplicate of progress_select_own_or_admin
drop policy if exists "quiz_insert_own" on public.quiz_attempts;
drop policy if exists "quiz_admin_read" on public.quiz_attempts;           -- duplicate of quiz_select_own_or_admin

-- Certificates: issued only by issue_certificate_if_eligible(); admin may revoke.
drop policy if exists "certificates_admin_manage" on public.certificates;
drop policy if exists "certificates_admin_revoke" on public.certificates;
create policy "certificates_admin_revoke" on public.certificates
for update to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

-- Quizzes, questions and options: public when published; admin manages.
drop policy if exists "quizzes_read_published" on public.quizzes;
create policy "quizzes_read_published" on public.quizzes
for select to anon, authenticated
using (public.quiz_is_published(id) or (select public.current_user_is_admin()));

drop policy if exists "quizzes_admin_manage" on public.quizzes;
create policy "quizzes_admin_manage" on public.quizzes
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

drop policy if exists "quiz_questions_read_published" on public.quiz_questions;
create policy "quiz_questions_read_published" on public.quiz_questions
for select to anon, authenticated
using (public.quiz_is_published(quiz_id) or (select public.current_user_is_admin()));

drop policy if exists "quiz_questions_admin_manage" on public.quiz_questions;
create policy "quiz_questions_admin_manage" on public.quiz_questions
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

drop policy if exists "quiz_options_read_published" on public.quiz_options;
create policy "quiz_options_read_published" on public.quiz_options
for select to anon, authenticated
using (
  exists (select 1 from public.quiz_questions q where q.id = question_id and public.quiz_is_published(q.quiz_id))
  or (select public.current_user_is_admin())
);

drop policy if exists "quiz_options_admin_manage" on public.quiz_options;
create policy "quiz_options_admin_manage" on public.quiz_options
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

-- Answer key: administrator only, for every operation including reading.
drop policy if exists "quiz_answer_keys_admin_only" on public.quiz_answer_keys;
create policy "quiz_answer_keys_admin_only" on public.quiz_answer_keys
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));


-- -----------------------------------------------------------------------------
-- 7. Table privileges: explicit, least privilege
-- -----------------------------------------------------------------------------
-- Supabase grants ALL on new public tables to anon and authenticated by default,
-- leaving RLS as the only barrier. Remove that, then grant only what is needed,
-- so the grants and the policies both have to allow an operation.
revoke all on
  public.profiles, public.user_roles, public.courses, public.modules, public.lessons,
  public.lesson_progress, public.quiz_attempts, public.certificates,
  public.quizzes, public.quiz_questions, public.quiz_options, public.quiz_answer_keys
from anon, authenticated;

-- Public course content (rows still filtered by the policies above).
grant select on public.courses, public.modules, public.lessons,
  public.quizzes, public.quiz_questions, public.quiz_options
to anon, authenticated;

-- Content management (policies allow only the administrator).
grant insert, update, delete on public.courses, public.modules, public.lessons,
  public.quizzes, public.quiz_questions, public.quiz_options
to authenticated;
grant select, insert, update, delete on public.quiz_answer_keys to authenticated;

-- Profiles: read (own, or all for admin); only name and avatar can be edited.
grant select on public.profiles to authenticated;
grant update (display_name, avatar_url) on public.profiles to authenticated;

-- Roles: read only.
grant select on public.user_roles to authenticated;

-- Learner records: read only. Writes go through the functions in section 8.
grant select on public.lesson_progress, public.quiz_attempts, public.certificates to authenticated;
grant update (revoked_at, revoked_reason) on public.certificates to authenticated;


-- -----------------------------------------------------------------------------
-- 8. Learner and admin functions (called from the app with supabase.rpc)
-- -----------------------------------------------------------------------------
-- Mark a published lesson as started (never downgrades a completed lesson).
create or replace function public.start_lesson(p_lesson_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_row public.lesson_progress;
begin
  if v_user is null then
    raise exception 'Sign in to track progress.' using errcode = '28000';
  end if;
  if not public.lesson_is_published(p_lesson_id) then
    raise exception 'Lesson not found.' using errcode = 'P0002';
  end if;
  insert into public.lesson_progress as lp (user_id, lesson_id, status, started_at, last_viewed_at)
  values (v_user, p_lesson_id, 'in_progress', now(), now())
  on conflict (user_id, lesson_id) do update
    set last_viewed_at = now(),
        started_at = coalesce(lp.started_at, now()),
        status = case when lp.status = 'completed' then 'completed' else 'in_progress' end
  returning * into v_row;
  return to_jsonb(v_row);
end;
$$;

-- Course eligibility and certificate issuing for the signed-in learner.
-- Eligible when the course is published, has at least one published lesson, every
-- published lesson is completed, and every published quiz has been passed.
create or replace function public.issue_certificate_if_eligible(p_course_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_lessons_total integer;
  v_lessons_done integer;
  v_quizzes_total integer;
  v_quizzes_passed integer;
  v_cert public.certificates;
begin
  if v_user is null then
    raise exception 'Sign in to earn certificates.' using errcode = '28000';
  end if;
  if not exists (select 1 from public.courses where id = p_course_id and status = 'published') then
    raise exception 'Course not found.' using errcode = 'P0002';
  end if;

  select count(*), count(lp.lesson_id)
  into v_lessons_total, v_lessons_done
  from public.lessons l
  join public.modules m on m.id = l.module_id
  left join public.lesson_progress lp
    on lp.lesson_id = l.id and lp.user_id = v_user and lp.status = 'completed'
  where m.course_id = p_course_id and l.status = 'published' and m.status = 'published';

  select count(*),
         count(*) filter (where exists (
           select 1 from public.quiz_attempts a
           where a.user_id = v_user and a.quiz_id = q.id and a.passed
         ))
  into v_quizzes_total, v_quizzes_passed
  from public.quizzes q
  where q.course_id = p_course_id and public.quiz_is_published(q.id);

  if v_lessons_total = 0 or v_lessons_done < v_lessons_total or v_quizzes_passed < v_quizzes_total then
    select * into v_cert from public.certificates where user_id = v_user and course_id = p_course_id;
    return jsonb_build_object(
      'eligible', false,
      'lessons_total', v_lessons_total, 'lessons_completed', v_lessons_done,
      'quizzes_total', v_quizzes_total, 'quizzes_passed', v_quizzes_passed,
      'certificate', case when v_cert.id is null then null else to_jsonb(v_cert) end
    );
  end if;

  insert into public.certificates (user_id, course_id, certificate_code, recipient_name, course_title)
  select v_user, c.id,
         'CLH-' || upper(substr(md5(gen_random_uuid()::text), 1, 16)),
         coalesce((select nullif(display_name, '') from public.profiles where id = v_user), 'Learner'),
         c.title
  from public.courses c where c.id = p_course_id
  on conflict (user_id, course_id) do nothing;

  -- An existing certificate (including a revoked one) is returned, never re-issued.
  select * into v_cert from public.certificates where user_id = v_user and course_id = p_course_id;
  return jsonb_build_object(
    'eligible', true,
    'lessons_total', v_lessons_total, 'lessons_completed', v_lessons_done,
    'quizzes_total', v_quizzes_total, 'quizzes_passed', v_quizzes_passed,
    'certificate', to_jsonb(v_cert)
  );
end;
$$;

-- Mark a published lesson complete, then check for a course certificate.
create or replace function public.complete_lesson(p_lesson_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_course uuid;
  v_row public.lesson_progress;
begin
  if v_user is null then
    raise exception 'Sign in to track progress.' using errcode = '28000';
  end if;
  if not public.lesson_is_published(p_lesson_id) then
    raise exception 'Lesson not found.' using errcode = 'P0002';
  end if;
  insert into public.lesson_progress as lp (user_id, lesson_id, status, started_at, completed_at, last_viewed_at)
  values (v_user, p_lesson_id, 'completed', now(), now(), now())
  on conflict (user_id, lesson_id) do update
    set status = 'completed',
        started_at = coalesce(lp.started_at, now()),
        completed_at = coalesce(lp.completed_at, now()),
        last_viewed_at = now()
  returning * into v_row;

  select m.course_id into v_course
  from public.lessons l join public.modules m on m.id = l.module_id where l.id = p_lesson_id;

  return jsonb_build_object(
    'progress', to_jsonb(v_row),
    'course', public.issue_certificate_if_eligible(v_course)
  );
end;
$$;

-- Score a quiz in the database. p_answers: {"<question_id>": ["<option_id>", ...], ...}
-- Correct answers and explanations are returned only when the attempt passes,
-- so failed attempts cannot be used to work out the answer key.
create or replace function public.submit_quiz(p_quiz_id uuid, p_answers jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_quiz public.quizzes;
  v_attempts integer;
  v_recent integer;
  v_total integer := 0;
  v_earned integer := 0;
  v_score integer;
  v_passed boolean;
  v_results jsonb := '[]'::jsonb;
  v_clean jsonb := '{}'::jsonb;
  v_selected uuid[];
  v_correct boolean;
  v_attempt_id uuid;
  v_course jsonb;
  q record;
begin
  if v_user is null then
    raise exception 'Sign in to take quizzes.' using errcode = '28000';
  end if;
  if not public.quiz_is_published(p_quiz_id) then
    raise exception 'Quiz not found.' using errcode = 'P0002';
  end if;
  if p_answers is null or jsonb_typeof(p_answers) <> 'object' then
    raise exception 'Answers must be a JSON object.' using errcode = '22023';
  end if;
  if exists (
    select 1 from jsonb_object_keys(p_answers) as k(key)
    where not exists (select 1 from public.quiz_questions qq where qq.quiz_id = p_quiz_id and qq.id::text = k.key)
  ) then
    raise exception 'Answers include a question that is not part of this quiz.' using errcode = '22023';
  end if;

  select * into v_quiz from public.quizzes where id = p_quiz_id;

  -- One submission at a time per learner and quiz, so attempt limits hold.
  perform pg_advisory_xact_lock(hashtextextended(v_user::text || ':' || p_quiz_id::text, 0));

  select count(*), count(*) filter (where attempted_at > now() - interval '1 hour')
  into v_attempts, v_recent
  from public.quiz_attempts where user_id = v_user and quiz_id = p_quiz_id;

  if v_quiz.max_attempts is not null and v_attempts >= v_quiz.max_attempts then
    raise exception 'No attempts remaining for this quiz.' using errcode = 'P0001';
  end if;
  if v_recent >= 10 then
    raise exception 'Too many attempts. Please try again later.' using errcode = 'P0001';
  end if;

  for q in
    select qq.id, qq.points, ak.correct_option_ids, ak.explanation
    from public.quiz_questions qq
    left join public.quiz_answer_keys ak on ak.question_id = qq.id
    where qq.quiz_id = p_quiz_id
    order by qq.sort_order, qq.id
  loop
    if q.correct_option_ids is null then
      raise exception 'This quiz is not ready yet.' using errcode = 'P0001';
    end if;

    v_selected := '{}';
    if p_answers ? q.id::text then
      if jsonb_typeof(p_answers -> q.id::text) <> 'array' then
        raise exception 'Each answer must be a list of option ids.' using errcode = '22023';
      end if;
      select coalesce(array_agg(distinct e.value::uuid), '{}')
      into v_selected
      from jsonb_array_elements_text(p_answers -> q.id::text) as e(value);
      if exists (
        select 1 from unnest(v_selected) as s(id)
        where not exists (select 1 from public.quiz_options o where o.id = s.id and o.question_id = q.id)
      ) then
        raise exception 'Answers include an option that is not part of the question.' using errcode = '22023';
      end if;
    end if;

    -- Correct only if exactly the correct options were chosen.
    v_correct := v_selected @> q.correct_option_ids and v_selected <@ q.correct_option_ids;
    v_total := v_total + q.points;
    if v_correct then v_earned := v_earned + q.points; end if;

    v_clean := v_clean || jsonb_build_object(q.id::text, to_jsonb(v_selected));
    v_results := v_results || jsonb_build_array(jsonb_build_object(
      'question_id', q.id, 'correct', v_correct,
      'correct_option_ids', to_jsonb(q.correct_option_ids), 'explanation', q.explanation));
  end loop;

  if v_total = 0 then
    raise exception 'This quiz is not ready yet.' using errcode = 'P0001';
  end if;

  v_score := floor(v_earned * 100.0 / v_total);
  v_passed := v_score >= v_quiz.pass_mark;

  insert into public.quiz_attempts (user_id, lesson_id, quiz_id, assessment_key, score, passed, answers)
  values (v_user, v_quiz.lesson_id, p_quiz_id, p_quiz_id::text, v_score, v_passed, v_clean)
  returning id into v_attempt_id;

  if v_passed then
    v_course := public.issue_certificate_if_eligible(v_quiz.course_id);
  end if;

  return jsonb_build_object(
    'attempt_id', v_attempt_id,
    'score', v_score,
    'passed', v_passed,
    'pass_mark', v_quiz.pass_mark,
    'attempts_used', v_attempts + 1,
    'max_attempts', v_quiz.max_attempts,
    'results', case when v_passed then v_results else null end,
    'course', v_course
  );
end;
$$;

-- Public certificate check by code. Returns only what is printed on the certificate.
create or replace function public.verify_certificate(p_code text)
returns table (
  certificate_code text,
  recipient_name text,
  course_title text,
  issued_at timestamptz,
  is_valid boolean,
  revoked_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select c.certificate_code, c.recipient_name, c.course_title, c.issued_at,
         c.revoked_at is null, c.revoked_at
  from public.certificates c
  where c.certificate_code = upper(btrim(p_code));
$$;

-- Administrator report: learners with email addresses and progress counts.
-- auth.users is not reachable from the browser, so this function reads it after
-- checking that the caller is the administrator.
create or replace function public.admin_list_learners()
returns table (
  user_id uuid,
  email text,
  display_name text,
  role public.app_role,
  email_confirmed_at timestamptz,
  created_at timestamptz,
  last_sign_in_at timestamptz,
  lessons_completed bigint,
  quizzes_passed bigint,
  certificates bigint
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.current_user_is_admin() then
    raise exception 'Administrator access required.' using errcode = '42501';
  end if;
  return query
  select u.id, u.email::text, coalesce(p.display_name, ''), coalesce(r.role, 'learner'::public.app_role),
         u.email_confirmed_at, u.created_at, u.last_sign_in_at,
         (select count(*) from public.lesson_progress lp where lp.user_id = u.id and lp.status = 'completed'),
         (select count(distinct a.quiz_id) from public.quiz_attempts a where a.user_id = u.id and a.passed and a.quiz_id is not null),
         (select count(*) from public.certificates c where c.user_id = u.id and c.revoked_at is null)
  from auth.users u
  left join public.profiles p on p.id = u.id
  left join public.user_roles r on r.user_id = u.id
  where u.deleted_at is null
  order by u.created_at desc;
end;
$$;


-- -----------------------------------------------------------------------------
-- 9. Function privileges
-- -----------------------------------------------------------------------------
-- PostgreSQL and Supabase let everyone execute new functions by default, and
-- PostgREST exposes public functions as /rpc endpoints. Lock them all down,
-- then open only the ones the app should call.
revoke execute on function
  public.admin_email(),
  public.is_designated_admin(uuid),
  public.current_user_is_admin(),
  public.enforce_single_admin(),
  public.sync_user_role(uuid),
  public.handle_new_user(),
  public.handle_user_updated(),
  public.set_updated_at(),
  public.lesson_is_published(uuid),
  public.quiz_is_published(uuid),
  public.validate_quiz(),
  public.validate_answer_key(),
  public.remove_option_from_answer_key(),
  public.start_lesson(uuid),
  public.complete_lesson(uuid),
  public.issue_certificate_if_eligible(uuid),
  public.submit_quiz(uuid, jsonb),
  public.verify_certificate(text),
  public.admin_list_learners()
from public, anon, authenticated;

-- Used inside the policies, so policy checks need it (returns booleans only).
grant execute on function
  public.current_user_is_admin(),
  public.lesson_is_published(uuid),
  public.quiz_is_published(uuid)
to anon, authenticated;

grant execute on function public.verify_certificate(text) to anon, authenticated;

grant execute on function
  public.start_lesson(uuid),
  public.complete_lesson(uuid),
  public.issue_certificate_if_eligible(uuid),
  public.submit_quiz(uuid, jsonb),
  public.admin_list_learners()
to authenticated;
