-- Claude Learning Hub, Phase 2: Stage 2 pre-flight report (READ-ONLY: a single SELECT, changes nothing)
-- Covers PHASE2_REVIEW.md sections 6.1, 6.2 and 6.3. Learner emails are masked; only the designated admin email is shown in full.
with
u as (
  select au.id, au.email, au.email_confirmed_at, au.deleted_at, au.created_at, au.raw_user_meta_data,
         lower(au.email) = 'jaykaransingh9388@gmail.com' as is_designated,
         case when lower(au.email) = 'jaykaransingh9388@gmail.com' then au.email
              else left(split_part(au.email, '@', 1), 2) || '***@' || split_part(au.email, '@', 2) end as email_masked
  from auth.users au
),
pub as (
  select c.id as course_id, c.title as course, l.id as lesson_id
  from public.courses c
  join public.modules m on m.course_id = c.id
  join public.lessons l on l.module_id = m.id
  where c.status = 'published' and m.status = 'published' and l.status = 'published'
),
progress as (
  select u.email_masked, c.title as course, l.title as lesson, lp.status, lp.started_at, lp.completed_at,
         (l.status = 'published' and m.status = 'published' and c.status = 'published') as lesson_published,
         (lp.status = 'completed' and l.status = 'published' and m.status = 'published' and c.status = 'published') as counts_towards_certificate
  from public.lesson_progress lp
  join u on u.id = lp.user_id
  join public.lessons l on l.id = lp.lesson_id
  join public.modules m on m.id = l.module_id
  join public.courses c on c.id = m.course_id
),
candidates as (
  select u.email_masked, t.course, d.completed, t.lessons,
         exists (select 1 from public.certificates ce where ce.user_id = d.user_id and ce.course_id = d.course_id) as already_has_certificate
  from (select lp.user_id, p.course_id, count(*) as completed
        from public.lesson_progress lp join pub p on p.lesson_id = lp.lesson_id
        where lp.status = 'completed' group by 1, 2) d
  join (select course_id, course, count(*) as lessons from pub group by 1, 2) t on t.course_id = d.course_id
  join u on u.id = d.user_id
  where d.completed = t.lessons
)
select jsonb_pretty(jsonb_build_object(
  '00_report_generated_at', now(),
  '01_schema_state', jsonb_build_object(
    'initial_schema_applied', to_regclass('public.user_roles') is not null and to_regclass('public.lessons') is not null,
    'phase2_objects_already_present', to_regclass('public.admin_allowlist') is not null or to_regclass('public.quizzes') is not null,
    'triggers_on_auth_users', (select coalesce(jsonb_agg(tgname::text order by tgname), '[]'::jsonb)
                               from pg_trigger where tgrelid = 'auth.users'::regclass and not tgisinternal),
    'cli_migration_history_present', to_regclass('supabase_migrations.schema_migrations') is not null,
    'postgres_version', current_setting('server_version')),
  '02_P1_designated_admin_account', (select coalesce(jsonb_agg(jsonb_build_object(
        'user_uuid', u.id, 'email', u.email, 'verified', u.email_confirmed_at is not null,
        'email_confirmed_at', u.email_confirmed_at, 'deleted_at', u.deleted_at, 'role', r.role)), '[]'::jsonb)
      from u left join public.user_roles r on r.user_id = u.id where u.is_designated),
  '03_P2_accounts_holding_admin_now', (select coalesce(jsonb_agg(jsonb_build_object(
        'user_uuid', u.id, 'email', u.email_masked, 'is_designated_email', u.is_designated,
        'verified', u.email_confirmed_at is not null)), '[]'::jsonb)
      from public.user_roles r join u on u.id = r.user_id where r.role = 'admin'),
  '04_users', jsonb_build_object(
    'total', (select count(*) from u),
    'verified', (select count(*) from u where email_confirmed_at is not null),
    'unverified', (select count(*) from u where email_confirmed_at is null),
    'soft_deleted', (select count(*) from u where deleted_at is not null),
    'without_profile', (select count(*) from u where not exists (select 1 from public.profiles p where p.id = u.id)),
    'without_role_row', (select count(*) from u where not exists (select 1 from public.user_roles r where r.user_id = u.id)),
    'roles', (select coalesce(jsonb_object_agg(role, n), '{}'::jsonb) from (select role::text, count(*) as n from public.user_roles group by 1) x)),
  '05_P4_browser_role_table_privileges', (select coalesce(jsonb_object_agg(k, v), '{}'::jsonb) from (
      select grantee || ' on ' || table_name as k, string_agg(privilege_type, ', ' order by privilege_type) as v
      from information_schema.role_table_grants
      where table_schema = 'public' and grantee in ('anon', 'authenticated') group by grantee, table_name) g),
  '06_content', jsonb_build_object(
    'courses', (select count(*) from public.courses), 'published_courses', (select count(*) from public.courses where status = 'published'),
    'modules', (select count(*) from public.modules), 'lessons', (select count(*) from public.lessons),
    'published_lessons_in_published_courses', (select count(*) from pub)),
  '07_L1_learner_records_summary', jsonb_build_object(
    'lesson_progress_all', (select count(*) from public.lesson_progress),
    'lesson_progress_completed', (select count(*) from public.lesson_progress where status = 'completed'),
    'progress_rows_that_will_count_towards_certificates', (select count(*) from progress where counts_towards_certificate),
    'quiz_attempts_all_self_reported', (select count(*) from public.quiz_attempts),
    'certificates', (select count(*) from public.certificates)),
  '08_L2_progress_rows_first_100', (select coalesce(jsonb_agg(to_jsonb(p) order by p.email_masked, p.course, p.lesson), '[]'::jsonb)
      from (select * from progress order by email_masked, course, lesson limit 100) p),
  '09_L3_quiz_attempts_first_100', (select coalesce(jsonb_agg(to_jsonb(a) order by a.attempted_at), '[]'::jsonb) from (
      select u.email_masked, qa.assessment_key, qa.score, qa.passed, qa.attempted_at, false as counts_towards_certificate
      from public.quiz_attempts qa join u on u.id = qa.user_id order by qa.attempted_at limit 100) a),
  '10_L4_certificates_first_100', (select coalesce(jsonb_agg(to_jsonb(c) order by c.issued_at), '[]'::jsonb) from (
      select u.email_masked, co.title as course, ce.certificate_code, ce.issued_at
      from public.certificates ce join u on u.id = ce.user_id join public.courses co on co.id = ce.course_id
      order by ce.issued_at limit 100) c),
  '11_L5_legacy_progress_that_would_earn_a_certificate', (select coalesce(jsonb_agg(to_jsonb(c)), '[]'::jsonb) from candidates c),
  '12_profiles', jsonb_build_object(
    'total', (select count(*) from public.profiles),
    'empty_display_name', (select count(*) from public.profiles where display_name = ''),
    'empty_name_fillable_from_full_name', (select count(*) from public.profiles p join u on u.id = p.id
        where p.display_name = '' and coalesce(btrim(u.raw_user_meta_data ->> 'full_name'), '') <> ''
          and char_length(btrim(u.raw_user_meta_data ->> 'full_name')) <= 100)),
  '13_N1_names_longer_than_100', (select coalesce(jsonb_agg(jsonb_build_object(
        'profile_id', p.id, 'email', u.email_masked, 'length', char_length(p.display_name))), '[]'::jsonb)
      from public.profiles p join u on u.id = p.id where char_length(p.display_name) > 100),
  '14_N2_empty_name_with_full_name_over_100', (select coalesce(jsonb_agg(jsonb_build_object(
        'profile_id', p.id, 'email', u.email_masked,
        'full_name_length', char_length(btrim(u.raw_user_meta_data ->> 'full_name')))), '[]'::jsonb)
      from public.profiles p join u on u.id = p.id
      where p.display_name = '' and char_length(btrim(coalesce(u.raw_user_meta_data ->> 'full_name', ''))) > 100)
)) as report;
