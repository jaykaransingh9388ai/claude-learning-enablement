-- Stage D rollback, part 50: refuse unless there is NO application data and no account.
-- The Phase 2 rollback permanently deletes the admin allowlist, the admin audit log (admin_role_events),
-- every quiz, question, option and answer key, the quiz link of attempts and the certificate snapshot
-- and revocation columns. This Stage D rollback is only for an empty development database (straight
-- after Stage D, before any sign-up or content). Rolling back with data needs its own reviewed plan
-- (export of the audit log first). Nothing is deleted or changed by this part.
do $$
declare
  v_t text;
  v_rows bigint;
  v_problems text[] := '{}';
begin
  select count(*) into v_rows from auth.users;
  if v_rows <> 0 then v_problems := v_problems || ('auth.users: ' || v_rows); end if;
  foreach v_t in array array['admin_allowlist', 'admin_role_events', 'certificates', 'courses', 'lesson_progress', 'lessons',
                             'modules', 'profiles', 'quiz_answer_keys', 'quiz_attempts', 'quiz_options', 'quiz_questions',
                             'quizzes', 'user_roles'] loop
    execute format('select count(*) from public.%I', v_t) into v_rows;
    if v_rows <> 0 then v_problems := v_problems || ('public.' || v_t || ': ' || v_rows); end if;
  end loop;
  if cardinality(v_problems) > 0 then
    raise exception 'STOP (rollback data check): rows exist, and this rollback is only for an empty database: %. Nothing was committed.',
      array_to_string(v_problems, ', ');
  end if;
  raise notice 'ROLLBACK DATA CHECK PASSED: no account and no row in any of the 14 application tables.';
end;
$$;
