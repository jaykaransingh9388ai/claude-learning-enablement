-- =============================================================================
-- Phase 2 security tests
-- =============================================================================
-- Run on a DEVELOPMENT project only (never production), after applying
-- 202612110001_phase2_security_hardening.sql. Paste the whole file into the
-- Supabase SQL Editor (or run `psql -q -t -f`). Everything runs in one transaction that
-- ends in ROLLBACK, so no test users, content or changes are kept.
--
-- Every check prints "PASS ..." as a notice; the run ends with
-- "ALL PHASE 2 SECURITY TESTS PASSED (rolling back)". The first failure stops the
-- script with "FAIL ...". Expected failures must match BOTH the exact SQLSTATE and
-- the expected error message, and section T proves the helper rejects wrong
-- outcomes, so a syntax error or unrelated error can never count as a PASS.
--
-- These tests run as the database owner and switch to anon / authenticated /
-- service_role with SET ROLE, imitating PostgREST. They do NOT exercise Supabase
-- Auth itself (sign-up e-mails, verification links, the Auth API): that is the
-- separate manual procedure in PHASE2_REVIEW.md section 10.
--
-- If jaykaransingh9388@gmail.com is already registered in the project, the tests
-- use that account (it must be verified) and allowlist it if it isn't already.
-- Every change to it is test-only and rolled back at the end.
-- =============================================================================

begin;

-- ---------------------------------------------------------------------------
-- Test helpers (in a temporary schema, rolled back at the end)
-- ---------------------------------------------------------------------------
create schema phase2_tests;
grant usage on schema phase2_tests to anon, authenticated, service_role;

create table phase2_tests.ids (name text primary key, id uuid not null);
grant select on phase2_tests.ids to anon, authenticated, service_role;
create table phase2_tests.vars (name text primary key, value text);
grant select, insert, update on phase2_tests.vars to anon, authenticated;

create function phase2_tests.id(p_name text) returns uuid language sql stable as
$$ select id from phase2_tests.ids where name = p_name $$;

-- Act as a signed-in user (or anon when p_name is null), as PostgREST would.
create function phase2_tests.login(p_name text) returns void language plpgsql as $$
begin
  if p_name is null then
    perform set_config('request.jwt.claims', '{"role":"anon"}', true);
    perform set_config('role', 'anon', true);
  else
    perform set_config('request.jwt.claims',
      json_build_object('sub', phase2_tests.id(p_name), 'role', 'authenticated')::text, true);
    perform set_config('role', 'authenticated', true);
  end if;
end;
$$;

create function phase2_tests.as_service_role() returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', '{"role":"service_role"}', true);
  perform set_config('role', 'service_role', true);
end;
$$;

create function phase2_tests.check(p_ok boolean, p_label text) returns void language plpgsql as $$
begin
  if coalesce(p_ok, false) then raise notice 'PASS  %', p_label;
  else raise exception 'FAIL  %', p_label; end if;
end;
$$;

-- Expect ONE statement to fail with an exact SQLSTATE AND an error message matching
-- p_message_like (SQL LIKE pattern). Both are required, so a syntax error, a
-- missing object, or a different failure that happens to share the SQLSTATE can
-- never be counted as a pass. A statement that succeeds is always a failure.
create function phase2_tests.fails(p_sql text, p_sqlstate text, p_message_like text, p_label text)
returns void language plpgsql as $$
declare
  v_state text;
  v_message text;
begin
  if p_sqlstate is null or p_message_like is null or p_sqlstate !~ '^[0-9A-Z]{5}$' then
    raise exception 'FAIL  %: test is mis-written (SQLSTATE and message pattern are required)', p_label;
  end if;
  begin
    execute p_sql;
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_message = message_text;
    if v_state = p_sqlstate and v_message like p_message_like then
      raise notice 'PASS  % (% %)', p_label, v_state, v_message;
      return;
    end if;
    raise exception 'FAIL  %: expected % "%", got % "%"', p_label, p_sqlstate, p_message_like, v_state, v_message;
  end;
  raise exception 'FAIL  %: expected an error, but the statement succeeded', p_label;
end;
$$;

-- Number of rows a statement affects (for RLS-filtered updates/deletes).
create function phase2_tests.affected(p_sql text) returns integer language plpgsql as $$
declare n integer;
begin
  execute p_sql;
  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on all functions in schema phase2_tests to anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- T. Self-tests of the test helpers (no false PASS is possible)
-- ---------------------------------------------------------------------------
do $$
declare
  v_msg text;
  procedure_cases text[][] := array[
    -- statement,                                   sqlstate, message pattern,                       FAIL text expected
    array['selec 1',                                '42501', 'permission denied%',                   '%expected 42501%got 42601%'],
    array['select * from public.no_such_table',     '42501', 'permission denied%',                   '%expected 42501%got 42P01%'],
    array['select 1',                               '42501', 'permission denied%',                   '%the statement succeeded%'],
    array['do $x$ begin raise exception ''unrelated'' using errcode = ''42501''; end $x$',
                                                    '42501', 'The admin role is reserved%',          '%expected 42501%got 42501 "unrelated"%'],
    array['select 1',                               null,    'x',                                    '%mis-written%'],
    array['select 1',                               '42501', null,                                   '%mis-written%']
  ];
  i integer;
begin
  for i in 1 .. array_length(procedure_cases, 1) loop
    v_msg := null;
    begin
      perform phase2_tests.fails(procedure_cases[i][1], procedure_cases[i][2], procedure_cases[i][3], 'self-test');
    exception when others then
      v_msg := sqlerrm;
    end;
    if v_msg is null or v_msg not like procedure_cases[i][4] then
      raise exception 'FAIL  T% helper self-test: expected the helper to report "%", got "%"', i, procedure_cases[i][4], coalesce(v_msg, 'a PASS');
    end if;
    raise notice 'PASS  T% helper rejects a wrong outcome (%)', i, v_msg;
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- Fixtures (as the database owner)
-- ---------------------------------------------------------------------------
do $$
declare
  v_admin uuid;
begin
  select id into v_admin from auth.users where lower(email) = public.admin_email();
  if v_admin is null then
    v_admin := '00000000-0000-4000-8000-0000000000ad';
    insert into auth.users (id, aud, role, email, email_confirmed_at, raw_user_meta_data)
    values (v_admin, 'authenticated', 'authenticated', public.admin_email(), now(), '{"display_name":"Site Admin"}');
  end if;
  insert into phase2_tests.ids values ('admin', v_admin);
  -- Admin access comes only from the UUID allowlist.
  if not exists (select 1 from public.admin_allowlist where user_id = v_admin) then
    perform public.bootstrap_admin(v_admin);
  end if;
end;
$$;

insert into phase2_tests.ids values
  ('learner_a', '00000000-0000-4000-8000-0000000000a1'),
  ('learner_b', '00000000-0000-4000-8000-0000000000b1'),
  ('impostor',  '00000000-0000-4000-8000-0000000000c1'),
  ('course',    '00000000-0000-4000-8000-00000000c001'),
  ('draft_course', '00000000-0000-4000-8000-00000000c002'),
  ('module',    '00000000-0000-4000-8000-00000000d001'),
  ('lesson1',   '00000000-0000-4000-8000-00000000e001'),
  ('lesson2',   '00000000-0000-4000-8000-00000000e002'),
  ('lesson_draft', '00000000-0000-4000-8000-00000000e003'),
  ('quiz',      '00000000-0000-4000-8000-00000000f001'),
  ('quiz_draft','00000000-0000-4000-8000-00000000f002'),
  ('q1',        '00000000-0000-4000-8000-0000000a0001'),
  ('q2',        '00000000-0000-4000-8000-0000000a0002'),
  ('q1_right',  '00000000-0000-4000-8000-0000000b0011'),
  ('q1_wrong',  '00000000-0000-4000-8000-0000000b0012'),
  ('q2_right1', '00000000-0000-4000-8000-0000000b0021'),
  ('q2_right2', '00000000-0000-4000-8000-0000000b0022'),
  ('q2_wrong',  '00000000-0000-4000-8000-0000000b0023');

-- Learner A signs up the way the previous app version did (full_name).
insert into auth.users (id, aud, role, email, email_confirmed_at, raw_user_meta_data) values
  (phase2_tests.id('learner_a'), 'authenticated', 'authenticated', 'phase2-learner-a@example.com', now(), '{"full_name":"Learner A"}'),
  (phase2_tests.id('learner_b'), 'authenticated', 'authenticated', 'phase2-learner-b@example.com', now(), '{"display_name":"Learner B"}'),
  (phase2_tests.id('impostor'),  'authenticated', 'authenticated', 'phase2-impostor@example.com', now(), '{"display_name":"Impostor"}');

insert into public.courses (id, slug, title, status) values
  (phase2_tests.id('course'), 'phase2-test-course', 'Phase 2 Test Course', 'published'),
  (phase2_tests.id('draft_course'), 'phase2-draft-course', 'Draft Course', 'draft');
insert into public.modules (id, course_id, slug, title, status) values
  (phase2_tests.id('module'), phase2_tests.id('course'), 'm1', 'Module 1', 'published');
insert into public.lessons (id, module_id, slug, title, status, content_md) values
  (phase2_tests.id('lesson1'), phase2_tests.id('module'), 'l1', 'Lesson 1', 'published', 'One'),
  (phase2_tests.id('lesson2'), phase2_tests.id('module'), 'l2', 'Lesson 2', 'published', 'Two'),
  (phase2_tests.id('lesson_draft'), phase2_tests.id('module'), 'l3', 'Draft lesson', 'draft', 'Secret');
insert into public.quizzes (id, course_id, slug, title, status, pass_mark) values
  (phase2_tests.id('quiz'), phase2_tests.id('course'), 'final', 'Final quiz', 'published', 70),
  (phase2_tests.id('quiz_draft'), phase2_tests.id('course'), 'draft-quiz', 'Draft quiz', 'draft', 70);
insert into public.quiz_questions (id, quiz_id, prompt, question_type, sort_order) values
  (phase2_tests.id('q1'), phase2_tests.id('quiz'), 'Pick the right one', 'single', 1),
  (phase2_tests.id('q2'), phase2_tests.id('quiz'), 'Pick both right ones', 'multiple', 2);
insert into public.quiz_options (id, question_id, label) values
  (phase2_tests.id('q1_right'), phase2_tests.id('q1'), 'Right'),
  (phase2_tests.id('q1_wrong'), phase2_tests.id('q1'), 'Wrong'),
  (phase2_tests.id('q2_right1'), phase2_tests.id('q2'), 'Right 1'),
  (phase2_tests.id('q2_right2'), phase2_tests.id('q2'), 'Right 2'),
  (phase2_tests.id('q2_wrong'), phase2_tests.id('q2'), 'Wrong');
insert into public.quiz_answer_keys (question_id, correct_option_ids, explanation) values
  (phase2_tests.id('q1'), array[phase2_tests.id('q1_right')], 'Because it is right.'),
  (phase2_tests.id('q2'), array[phase2_tests.id('q2_right1'), phase2_tests.id('q2_right2')], 'Both are right.');

-- ---------------------------------------------------------------------------
-- A. Single administrator (as the database owner)
-- ---------------------------------------------------------------------------
select phase2_tests.check(
  (select count(*) from public.admin_allowlist) = 1
  and (select user_id from public.admin_allowlist) = phase2_tests.id('admin')
  and (select role from public.user_roles where user_id = phase2_tests.id('admin')) = 'admin',
  'A1 the allowlisted UUID is the only administrator, mirrored in user_roles');
select phase2_tests.check(
  (select count(*) from public.user_roles where role = 'admin') = 1,
  'A2 exactly one admin row exists in user_roles');
select phase2_tests.check(
  (select bool_and(role = 'learner') from public.user_roles
   where user_id in (phase2_tests.id('learner_a'), phase2_tests.id('learner_b'), phase2_tests.id('impostor'))),
  'A3 new sign-ups get the learner role');
select phase2_tests.check(
  (select display_name from public.profiles where id = phase2_tests.id('learner_a')) = 'Learner A',
  'A4 sign-up name sent as full_name is stored as display_name');

select phase2_tests.fails(
  format('update public.user_roles set role = ''admin'' where user_id = %L', phase2_tests.id('impostor')),
  '42501', 'The admin role is reserved for the allowlisted administrator account.', 'A5 even the database owner cannot set admin in user_roles for a non-allowlisted account');
-- A6: the DELETE and the INSERT are separate steps, each checked on its own.
select phase2_tests.check(
  phase2_tests.affected(format('delete from public.user_roles where user_id = %L', phase2_tests.id('impostor'))) = 1,
  'A6a setup: the owner may delete a non-admin role row (1 row deleted)');
select phase2_tests.fails(
  format('insert into public.user_roles (user_id, role) values (%L, ''admin'')', phase2_tests.id('impostor')),
  '42501', 'The admin role is reserved for the allowlisted administrator account.',
  'A6b inserting an admin row for a non-allowlisted account is refused by the guard trigger');
select phase2_tests.check(
  (select count(*) from public.user_roles where user_id = phase2_tests.id('impostor')) = 0,
  'A6c the refused insert left no row behind');
select phase2_tests.check(
  phase2_tests.affected(format('insert into public.user_roles (user_id, role) values (%L, ''learner'')', phase2_tests.id('impostor'))) = 1,
  'A6d restore: the learner row can be re-inserted (1 row)');
select phase2_tests.fails(
  format('insert into public.admin_allowlist (user_id) values (%L)', phase2_tests.id('impostor')),
  '42501', 'Only the verified designated administrator account can be allowlisted.', 'A7 another account cannot be added to the allowlist directly');
select phase2_tests.fails(
  format('select public.bootstrap_admin(%L)', phase2_tests.id('impostor')),
  '42501', 'Account % is not the verified designated administrator email.', 'A8 bootstrap_admin refuses an account that is not the verified designated email');

-- An email match alone never grants admin: the UUID must be allowlisted.
select public.revoke_admin(phase2_tests.id('admin'), 'phase 2 test');
select phase2_tests.check(
  (select count(*) from public.admin_allowlist) = 0
  and (select role from public.user_roles where user_id = phase2_tests.id('admin')) = 'learner',
  'A9 revoke_admin removes admin');
select phase2_tests.login('admin');
select phase2_tests.check(not public.current_user_is_admin(),
  'A10 the designated, verified email WITHOUT an allowlisted UUID is not admin');
reset role;
select public.bootstrap_admin(phase2_tests.id('admin'));
select phase2_tests.check(
  (select role from public.user_roles where user_id = phase2_tests.id('admin')) = 'admin',
  'A11 bootstrap_admin(uuid) by the database owner grants admin');

-- Un-verifying the email removes admin automatically, and it does not come back by itself.
update auth.users set email_confirmed_at = null where id = phase2_tests.id('admin');
select phase2_tests.check(
  (select count(*) from public.admin_allowlist) = 0
  and (select role from public.user_roles where user_id = phase2_tests.id('admin')) = 'learner',
  'A12 an unverified email removes the account from the allowlist');
update auth.users set email_confirmed_at = now() where id = phase2_tests.id('admin');
select phase2_tests.check(
  (select role from public.user_roles where user_id = phase2_tests.id('admin')) = 'learner',
  'A13 re-verifying does NOT restore admin automatically');
select public.bootstrap_admin(phase2_tests.id('admin'));

-- Moving the designated address to a different account does not move admin.
insert into phase2_tests.vars values ('admin_email', (select email from auth.users where id = phase2_tests.id('admin')));
update auth.users set email = 'phase2-moved-away@example.com' where id = phase2_tests.id('admin');
select phase2_tests.check(
  (select role from public.user_roles where user_id = phase2_tests.id('admin')) = 'learner'
  and (select count(*) from public.admin_allowlist) = 0,
  'A14 changing the admin account''s email removes admin');
update auth.users set email = public.admin_email() where id = phase2_tests.id('impostor');
select phase2_tests.login('impostor');
select phase2_tests.check(not public.current_user_is_admin(),
  'A15 another account that takes over the designated address is NOT admin');
reset role;
select phase2_tests.check(
  (select role from public.user_roles where user_id = phase2_tests.id('impostor')) = 'learner',
  'A16 ...and its role stays learner');
update auth.users set email = 'phase2-impostor@example.com' where id = phase2_tests.id('impostor');
update auth.users set email = (select value from phase2_tests.vars where name = 'admin_email') where id = phase2_tests.id('admin');
select public.bootstrap_admin(phase2_tests.id('admin'));
select phase2_tests.check(
  (select count(*) from public.admin_role_events
   where user_id = phase2_tests.id('admin') and event in ('granted', 'revoked', 'revoked_automatically')) >= 5,
  'A17 every grant and revocation is recorded in admin_role_events');

-- Defence in depth: switch the guard triggers off and forge both the allowlist row
-- and the role row for another account. The email safety check still refuses it.
alter table public.user_roles disable trigger user_roles_enforce_single_admin;
alter table public.admin_allowlist disable trigger user;
update public.user_roles set role = 'learner' where user_id = phase2_tests.id('admin');
update public.admin_allowlist set user_id = phase2_tests.id('impostor');
update public.user_roles set role = 'admin' where user_id = phase2_tests.id('impostor');
select phase2_tests.login('impostor');
select phase2_tests.check(not public.current_user_is_admin(), 'A18 forged allowlist + role rows are not recognised as admin');
select phase2_tests.fails(
  'insert into public.courses (slug, title) values (''forged'', ''Forged'')',
  '42501', 'new row violates row-level security policy for table "courses"', 'A19 forged rows cannot write content');
select phase2_tests.check(
  (select count(*) from public.lessons where id = phase2_tests.id('lesson_draft')) = 0,
  'A20 forged rows cannot read draft content');
reset role;
update public.user_roles set role = 'learner' where user_id = phase2_tests.id('impostor');
update public.admin_allowlist set user_id = phase2_tests.id('admin');
update public.user_roles set role = 'admin' where user_id = phase2_tests.id('admin');
alter table public.admin_allowlist enable trigger user;
alter table public.user_roles enable trigger user_roles_enforce_single_admin;

-- The server key (service_role) cannot change who is admin either.
select phase2_tests.as_service_role();
select phase2_tests.fails(
  format('select public.bootstrap_admin(%L)', phase2_tests.id('impostor')),
  '42501', 'permission denied for function bootstrap_admin', 'A21 service_role cannot call bootstrap_admin');
select phase2_tests.fails(
  format('select public.revoke_admin(%L)', phase2_tests.id('admin')),
  '42501', 'permission denied for function revoke_admin', 'A22 service_role cannot call revoke_admin');
select phase2_tests.fails(
  format('insert into public.admin_allowlist (user_id) values (%L)', phase2_tests.id('impostor')),
  '42501', 'permission denied for table admin_allowlist', 'A23 service_role cannot write the allowlist');
reset role;

-- ---------------------------------------------------------------------------
-- B. Anonymous visitor
-- ---------------------------------------------------------------------------
select phase2_tests.login(null);
select phase2_tests.check(
  (select count(*) from public.courses where id in (phase2_tests.id('course'), phase2_tests.id('draft_course'))) = 1,
  'B1 anon sees published courses only');
select phase2_tests.check(
  (select count(*) from public.lessons where module_id = phase2_tests.id('module')) = 2,
  'B2 anon sees published lessons, not drafts');
select phase2_tests.check(
  (select count(*) from public.quizzes where course_id = phase2_tests.id('course')) = 1
  and (select count(*) from public.quiz_options o join public.quiz_questions q on q.id = o.question_id
       where q.quiz_id = phase2_tests.id('quiz')) = 5,
  'B3 anon sees the published quiz with its questions and options');
select phase2_tests.fails('select * from public.quiz_answer_keys',
  '42501', 'permission denied for table quiz_answer_keys', 'B4 anon cannot read the answer key');
select phase2_tests.fails('select * from public.profiles',
  '42501', 'permission denied for table profiles', 'B5 anon cannot read profiles');
select phase2_tests.fails('select * from public.lesson_progress',
  '42501', 'permission denied for table lesson_progress', 'B6 anon cannot read progress');
select phase2_tests.fails('insert into public.courses (slug, title) values (''x'', ''x'')',
  '42501', 'permission denied for table courses', 'B7 anon cannot write content');
select phase2_tests.fails(format('select public.complete_lesson(%L)', phase2_tests.id('lesson1')),
  '42501', 'permission denied for function complete_lesson', 'B8 anon cannot call learner functions');
select phase2_tests.fails('select * from public.admin_list_learners()',
  '42501', 'permission denied for function admin_list_learners', 'B9 anon cannot call admin functions');
select phase2_tests.fails(format('select public.revoke_admin(%L)', phase2_tests.id('admin')),
  '42501', 'permission denied for function revoke_admin', 'B10 anon cannot call revoke_admin');
select phase2_tests.fails('select public.admin_email()',
  '42501', 'permission denied for function admin_email', 'B11 admin email is not exposed as an RPC');
select phase2_tests.fails(format('select public.bootstrap_admin(%L)', phase2_tests.id('impostor')),
  '42501', 'permission denied for function bootstrap_admin', 'B12 anon cannot call bootstrap_admin');
select phase2_tests.fails('select * from public.admin_allowlist',
  '42501', 'permission denied for table admin_allowlist', 'B13 anon cannot read the allowlist');
reset role;

-- ---------------------------------------------------------------------------
-- C. Learner A: direct writes are blocked
-- ---------------------------------------------------------------------------
select phase2_tests.login('learner_a');
select phase2_tests.check(not public.current_user_is_admin(), 'C1 learner is not admin');
select phase2_tests.fails(
  format('update public.user_roles set role = ''admin'' where user_id = %L', phase2_tests.id('learner_a')),
  '42501', 'permission denied for table user_roles', 'C2 learner cannot change own role');
select phase2_tests.fails(
  format('insert into public.lesson_progress (user_id, lesson_id, status, completed_at) values (%L, %L, ''completed'', now())',
         phase2_tests.id('learner_a'), phase2_tests.id('lesson1')),
  '42501', 'permission denied for table lesson_progress', 'C3 learner cannot write progress directly');
select phase2_tests.fails(
  format('insert into public.quiz_attempts (user_id, assessment_key, score, passed) values (%L, ''x'', 100, true)', phase2_tests.id('learner_a')),
  '42501', 'permission denied for table quiz_attempts', 'C4 learner cannot record a quiz score directly');
select phase2_tests.fails(
  format('insert into public.certificates (user_id, course_id, certificate_code) values (%L, %L, ''FAKE'')',
         phase2_tests.id('learner_a'), phase2_tests.id('course')),
  '42501', 'permission denied for table certificates', 'C5 learner cannot create a certificate');
select phase2_tests.check(
  (select count(*) from public.quiz_answer_keys) = 0, 'C6 learner sees no answer-key rows');
select phase2_tests.check(
  phase2_tests.affected(format('update public.profiles set display_name = ''Learner A2'' where id = %L', phase2_tests.id('learner_a'))) = 1,
  'C7 learner can edit own display name');
select phase2_tests.check(
  phase2_tests.affected(format('update public.profiles set display_name = ''Hacked'' where id = %L', phase2_tests.id('learner_b'))) = 0,
  'C8 learner cannot edit another profile');
select phase2_tests.fails(
  format('update public.profiles set created_at = now() where id = %L', phase2_tests.id('learner_a')),
  '42501', 'permission denied for table profiles', 'C9 learner can only edit name and avatar columns');
select phase2_tests.fails(
  format('select public.complete_lesson(%L)', phase2_tests.id('lesson_draft')),
  'P0002', 'Lesson not found.', 'C10 cannot complete a draft lesson');
select phase2_tests.fails(
  format('select public.submit_quiz(%L, ''{}'')', phase2_tests.id('quiz_draft')),
  'P0002', 'Quiz not found.', 'C11 cannot submit a draft quiz');
select phase2_tests.fails(
  format('select public.submit_quiz(%L, %L)', phase2_tests.id('quiz'),
         json_build_object(phase2_tests.id('q1'), json_build_array(phase2_tests.id('q2_right1')))),
  '22023', 'Answers include an option that is not part of the question.', 'C12 cannot answer with an option from another question');
select phase2_tests.fails(
  format('select public.submit_quiz(%L, %L)', phase2_tests.id('quiz'),
         json_build_object(gen_random_uuid(), json_build_array(phase2_tests.id('q1_right')))),
  '22023', 'Answers include a question that is not part of this quiz.', 'C13 cannot answer a question outside the quiz');
select phase2_tests.fails(
  format('select * from public.admin_list_learners()'),
  '42501', 'Administrator access required.', 'C14 learner cannot list learners');
select phase2_tests.fails(
  format('select public.bootstrap_admin(%L)', phase2_tests.id('learner_a')),
  '42501', 'permission denied for function bootstrap_admin', 'C15 learner cannot call bootstrap_admin');
select phase2_tests.fails(
  format('insert into public.admin_allowlist (user_id) values (%L)', phase2_tests.id('learner_a')),
  '42501', 'permission denied for table admin_allowlist', 'C16 learner cannot write the allowlist');
select phase2_tests.check(
  (select count(*) from public.admin_allowlist) = 0 and (select count(*) from public.admin_role_events) = 0,
  'C17 learner sees no allowlist or admin-event rows');

-- ---------------------------------------------------------------------------
-- D. Learner A: the legitimate path to a certificate
-- ---------------------------------------------------------------------------
insert into phase2_tests.vars values ('r', (select public.start_lesson(phase2_tests.id('lesson1')))::text);
select phase2_tests.check(
  (select status from public.lesson_progress where user_id = phase2_tests.id('learner_a') and lesson_id = phase2_tests.id('lesson1')) = 'in_progress',
  'D1 start_lesson records in_progress');

update phase2_tests.vars set value = (select public.submit_quiz(phase2_tests.id('quiz'),
  json_build_object(phase2_tests.id('q1'), json_build_array(phase2_tests.id('q1_right')),
                    phase2_tests.id('q2'), json_build_array(phase2_tests.id('q2_right1')))::jsonb))::text
where name = 'r';
select phase2_tests.check(
  (select (value::jsonb ->> 'score')::int = 50 and (value::jsonb ->> 'passed')::boolean = false
          and value::jsonb -> 'results' = 'null'::jsonb
   from phase2_tests.vars where name = 'r'),
  'D2 partly-correct quiz scores 50, fails, and does not reveal answers');

update phase2_tests.vars set value = (select public.issue_certificate_if_eligible(phase2_tests.id('course')))::text where name = 'r';
select phase2_tests.check(
  (select (value::jsonb ->> 'eligible')::boolean = false from phase2_tests.vars where name = 'r'),
  'D3 no certificate before completing the course');

update phase2_tests.vars set value = (select public.complete_lesson(phase2_tests.id('lesson1')))::text where name = 'r';
update phase2_tests.vars set value = (select public.complete_lesson(phase2_tests.id('lesson2')))::text where name = 'r';
select phase2_tests.check(
  (select (value::jsonb -> 'course' ->> 'eligible')::boolean = false
          and (value::jsonb -> 'course' ->> 'lessons_completed')::int = 2
   from phase2_tests.vars where name = 'r'),
  'D4 all lessons completed but quiz not passed: still no certificate');

update phase2_tests.vars set value = (select public.submit_quiz(phase2_tests.id('quiz'),
  json_build_object(phase2_tests.id('q1'), json_build_array(phase2_tests.id('q1_right')),
                    phase2_tests.id('q2'), json_build_array(phase2_tests.id('q2_right2'), phase2_tests.id('q2_right1')))::jsonb))::text
where name = 'r';
select phase2_tests.check(
  (select (value::jsonb ->> 'score')::int = 100 and (value::jsonb ->> 'passed')::boolean
          and jsonb_array_length(value::jsonb -> 'results') = 2
          and (value::jsonb -> 'course' ->> 'eligible')::boolean
          and value::jsonb -> 'course' -> 'certificate' ->> 'certificate_code' like 'CLH-%'
   from phase2_tests.vars where name = 'r'),
  'D5 passing the quiz scores 100, shows answers, and issues a certificate');
insert into phase2_tests.vars values ('code', (select value::jsonb -> 'course' -> 'certificate' ->> 'certificate_code' from phase2_tests.vars where name = 'r'));

select phase2_tests.check(
  (select recipient_name = 'Learner A2' and course_title = 'Phase 2 Test Course'
   from public.certificates where user_id = phase2_tests.id('learner_a')),
  'D6 certificate records learner name and course title');
update phase2_tests.vars set value = (select public.issue_certificate_if_eligible(phase2_tests.id('course')))::text where name = 'r';
select phase2_tests.check(
  (select value::jsonb -> 'certificate' ->> 'certificate_code' = (select value from phase2_tests.vars where name = 'code')
   from phase2_tests.vars where name = 'r')
  and (select count(*) from public.certificates where user_id = phase2_tests.id('learner_a')) = 1,
  'D7 certificate is not issued twice');
select phase2_tests.check(
  phase2_tests.affected(format('update public.certificates set revoked_at = now() where user_id = %L', phase2_tests.id('learner_a'))) = 0,
  'D8 learner cannot revoke (or otherwise edit) a certificate');
reset role;

-- ---------------------------------------------------------------------------
-- E. Learner B: cannot see learner A's records
-- ---------------------------------------------------------------------------
select phase2_tests.login('learner_b');
select phase2_tests.check(
  (select count(*) from public.lesson_progress) = 0
  and (select count(*) from public.quiz_attempts) = 0
  and (select count(*) from public.certificates) = 0
  and (select count(*) from public.profiles) = 1
  and (select count(*) from public.user_roles) = 1,
  'E1 learner B sees only their own records');
reset role;

-- ---------------------------------------------------------------------------
-- F. Public certificate verification
-- ---------------------------------------------------------------------------
select phase2_tests.login(null);
select phase2_tests.check(
  (select is_valid and recipient_name = 'Learner A2'
   from public.verify_certificate(lower((select value from phase2_tests.vars where name = 'code')))),
  'F1 anyone can verify a certificate by code (case-insensitive)');
select phase2_tests.check(
  (select count(*) from public.verify_certificate('CLH-0000000000000000')) = 0,
  'F2 unknown code returns nothing');
reset role;

-- ---------------------------------------------------------------------------
-- G. Administrator
-- ---------------------------------------------------------------------------
select phase2_tests.login('admin');
select phase2_tests.check(public.current_user_is_admin(), 'G1 designated admin is recognised');
select phase2_tests.check(
  (select count(*) from public.lessons where id = phase2_tests.id('lesson_draft')) = 1
  and (select count(*) from public.courses where id = phase2_tests.id('draft_course')) = 1,
  'G2 admin can read draft content');
select phase2_tests.check(
  (select count(*) from public.quiz_answer_keys where question_id in (phase2_tests.id('q1'), phase2_tests.id('q2'))) = 2,
  'G3 admin can read the answer key');
select phase2_tests.check(
  phase2_tests.affected('insert into public.courses (slug, title) values (''phase2-admin-made'', ''Admin made'')') = 1
  and phase2_tests.affected(format('update public.lessons set title = ''Lesson 1 (edited)'' where id = %L', phase2_tests.id('lesson1'))) = 1,
  'G4 admin can create and edit content');
select phase2_tests.check(
  (select email = 'phase2-learner-a@example.com' and lessons_completed = 2 and quizzes_passed = 1 and certificates = 1
   from public.admin_list_learners() where user_id = phase2_tests.id('learner_a')),
  'G5 admin_list_learners returns emails and progress');
select phase2_tests.check(
  (select count(*) from public.lesson_progress where user_id = phase2_tests.id('learner_a')) = 2,
  'G6 admin can read learner progress');
select phase2_tests.fails(
  format('update public.user_roles set role = ''admin'' where user_id = %L', phase2_tests.id('learner_b')),
  '42501', 'permission denied for table user_roles', 'G7 admin cannot grant admin to anyone from the app');
select phase2_tests.fails(
  format('update public.user_roles set role = ''learner'' where user_id = %L', phase2_tests.id('admin')),
  '42501', 'permission denied for table user_roles', 'G8 admin cannot remove own admin role from the app');
select phase2_tests.fails(
  format('delete from public.admin_allowlist where user_id = %L', phase2_tests.id('admin')),
  '42501', 'permission denied for table admin_allowlist', 'G8b admin cannot edit the allowlist from the app');
select phase2_tests.fails(
  format('select public.revoke_admin(%L)', phase2_tests.id('admin')),
  '42501', 'permission denied for function revoke_admin', 'G8c admin cannot call revoke_admin from the app');
select phase2_tests.check(
  (select count(*) from public.admin_allowlist) = 1 and (select count(*) from public.admin_role_events) >= 1,
  'G8d admin can read the allowlist and the admin-event log');
select phase2_tests.fails(
  format('insert into public.certificates (user_id, course_id, certificate_code) values (%L, %L, ''CLH-MANUAL'')',
         phase2_tests.id('learner_b'), phase2_tests.id('course')),
  '42501', 'permission denied for table certificates', 'G9 admin cannot hand-issue certificates (only earned ones exist)');
select phase2_tests.check(
  phase2_tests.affected(format('update public.certificates set revoked_at = now(), revoked_reason = ''test'' where user_id = %L', phase2_tests.id('learner_a'))) = 1,
  'G10 admin can revoke a certificate');
reset role;

select phase2_tests.login(null);
select phase2_tests.check(
  (select not is_valid from public.verify_certificate((select value from phase2_tests.vars where name = 'code'))),
  'G11 revoked certificate shows as not valid');
reset role;

-- ---------------------------------------------------------------------------
-- H. Content integrity
-- ---------------------------------------------------------------------------
select phase2_tests.fails(
  format('insert into public.quiz_answer_keys (question_id, correct_option_ids) values (%L, array[%L]::uuid[])',
         gen_random_uuid(), phase2_tests.id('q1_right')),
  '23503', 'Answer key refers to a question that does not exist.', 'H1 answer key must reference an existing question');
select phase2_tests.fails(
  format('update public.quiz_answer_keys set correct_option_ids = array[%L, %L]::uuid[] where question_id = %L',
         phase2_tests.id('q1_right'), phase2_tests.id('q1_wrong'), phase2_tests.id('q1')),
  '23514', 'A single-choice question needs exactly one correct option.', 'H2 single-choice question cannot have two correct options');
select phase2_tests.fails(
  format('update public.quiz_answer_keys set correct_option_ids = array[%L]::uuid[] where question_id = %L',
         phase2_tests.id('q2_wrong'), phase2_tests.id('q1')),
  '23514', 'Answer key contains an option that does not belong to this question.', 'H3 answer key cannot use another question''s option');
select phase2_tests.fails(
  format('insert into public.quizzes (course_id, lesson_id, slug, title) values (%L, %L, ''mismatch'', ''x'')',
         phase2_tests.id('draft_course'), phase2_tests.id('lesson1')),
  '23514', 'Quiz lesson must belong to the quiz''s course.', 'H4 lesson quiz must belong to the same course');

-- ---------------------------------------------------------------------------
-- P. Profile name limit (NOT VALID constraint) and existing long names
-- ---------------------------------------------------------------------------
-- Simulate a name that was saved before Phase 2 (when there was no limit):
-- remove the constraint, store a 150-character name, re-add it exactly as the
-- migration does. All of this is rolled back at the end.
alter table public.profiles drop constraint profiles_display_name_length;
update public.profiles set display_name = repeat('x', 150) where id = phase2_tests.id('learner_b');
alter table public.profiles
  add constraint profiles_display_name_length check (char_length(display_name) <= 100) not valid;

select phase2_tests.check(
  (select char_length(display_name) from public.profiles where id = phase2_tests.id('learner_b')) = 150,
  'P1 adding the NOT VALID limit keeps an existing long name unchanged');
select phase2_tests.fails(
  format('update public.profiles set avatar_url = ''https://example.com/a.png'' where id = %L', phase2_tests.id('learner_b')),
  '23514', 'new row for relation "profiles" violates check constraint "profiles_display_name_length"',
  'P2 any later update of that row (even of another column) is refused while the name is too long');
select phase2_tests.fails(
  'alter table public.profiles validate constraint profiles_display_name_length',
  '23514', 'check constraint "profiles_display_name_length" of relation "profiles" is violated by some row',
  'P3 the limit cannot be validated while a long name exists');
select phase2_tests.check(
  phase2_tests.affected(format('update public.profiles set display_name = ''Learner B'', avatar_url = ''https://example.com/a.png'' where id = %L', phase2_tests.id('learner_b'))) = 1,
  'P4 the row can be updated once the name is shortened');
-- P5 depends on the project's data: it only runs when no OTHER profile has a long name.
do $$
declare
  v_long integer;
begin
  select count(*) into v_long from public.profiles where char_length(display_name) > 100;
  if v_long > 0 then
    raise notice 'SKIP  P5 this project has % existing profile name(s) longer than 100 characters, so the limit cannot be validated yet (expected; see PHASE2_REVIEW.md section 6)', v_long;
  else
    alter table public.profiles validate constraint profiles_display_name_length;
    perform phase2_tests.check(
      (select convalidated from pg_constraint where conname = 'profiles_display_name_length'),
      'P5 with no long names left, the limit can be validated');
  end if;
end;
$$;
insert into auth.users (id, aud, role, email, email_confirmed_at, raw_user_meta_data)
values ('00000000-0000-4000-8000-0000000000d1', 'authenticated', 'authenticated', 'phase2-longname@example.com', now(),
        json_build_object('display_name', repeat('y', 150))::jsonb);
select phase2_tests.check(
  (select char_length(display_name) from public.profiles where id = '00000000-0000-4000-8000-0000000000d1') = 100,
  'P6 a new sign-up with a 150-character name is stored at 100 characters (sign-up is not blocked)');

do $$ begin raise notice 'ALL PHASE 2 SECURITY TESTS PASSED (rolling back)'; end $$;

rollback;
