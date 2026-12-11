-- Claude Learning Hub, Phase 2: display-name back-fill preview (READ-ONLY: a single SELECT, changes nothing)
-- Run BEFORE the migration. One row per profile whose display_name is empty, showing exactly
-- what section 2 of the migration will do to it. Names themselves are not shown, only lengths.
--
-- The migration sets display_name = btrim(full_name) only when display_name = '' and
-- 1 <= char_length(btrim(full_name)) <= 100. Nothing is ever truncated: a longer name is
-- skipped and left empty. btrim() removes leading and trailing spaces only.
select
  p.id as profile_id,
  case when lower(u.email) = 'jaykaransingh9388@gmail.com' then u.email
       else left(split_part(u.email, '@', 1), 2) || '***@' || split_part(u.email, '@', 2) end as email_masked,
  (u.raw_user_meta_data ? 'full_name') as has_full_name_metadata,
  char_length(u.raw_user_meta_data ->> 'full_name') as full_name_length,
  char_length(btrim(u.raw_user_meta_data ->> 'full_name')) as length_after_trim,
  coalesce(btrim(u.raw_user_meta_data ->> 'full_name') <> (u.raw_user_meta_data ->> 'full_name'), false)
    as trim_removes_outer_spaces,
  case
    when coalesce(btrim(u.raw_user_meta_data ->> 'full_name'), '') = '' then 'stays empty (no full_name)'
    when char_length(btrim(u.raw_user_meta_data ->> 'full_name')) > 100 then 'stays empty (over 100 characters, NOT truncated)'
    else 'will be filled with the complete full_name'
  end as migration_action
from public.profiles p
join auth.users u on u.id = p.id
where p.display_name = ''
order by migration_action, email_masked;
