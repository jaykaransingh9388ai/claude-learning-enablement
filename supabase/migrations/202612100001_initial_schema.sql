-- Claude Learning Hub: initial production-minded schema
-- Apply with Supabase CLI migrations. Review in a non-production project first.

create extension if not exists pgcrypto;

create type public.app_role as enum ('learner', 'admin');
create type public.content_status as enum ('draft', 'published', 'archived');

-- Public learner profile. Authentication credentials remain in auth.users.
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role public.app_role not null default 'learner',
  created_at timestamptz not null default now()
);

create table public.courses (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  description text not null default '',
  cover_image_url text,
  status public.content_status not null default 'draft',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.modules (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.courses(id) on delete cascade,
  slug text not null,
  title text not null,
  description text not null default '',
  sort_order integer not null default 0,
  status public.content_status not null default 'draft',
  unique(course_id, slug)
);

create table public.lessons (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  slug text not null,
  title text not null,
  summary text not null default '',
  content_md text not null default '',
  estimated_minutes integer not null default 5 check (estimated_minutes between 1 and 240),
  sort_order integer not null default 0,
  status public.content_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(module_id, slug)
);

create table public.lesson_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  status text not null default 'not_started'
    check (status in ('not_started', 'in_progress', 'completed')),
  started_at timestamptz,
  completed_at timestamptz,
  last_viewed_at timestamptz not null default now(),
  primary key (user_id, lesson_id),
  check ((status <> 'completed') or completed_at is not null)
);

create table public.quiz_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id uuid references public.lessons(id) on delete set null,
  assessment_key text not null,
  score integer not null check (score between 0 and 100),
  passed boolean not null default false,
  answers jsonb not null default '{}'::jsonb,
  attempted_at timestamptz not null default now()
);

create table public.certificates (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete restrict,
  certificate_code text not null unique,
  issued_at timestamptz not null default now(),
  unique(user_id, course_id)
);

create index modules_course_sort_idx on public.modules(course_id, sort_order);
create index lessons_module_sort_idx on public.lessons(module_id, sort_order);
create index lesson_progress_user_status_idx on public.lesson_progress(user_id, status);
create index quiz_attempts_user_date_idx on public.quiz_attempts(user_id, attempted_at desc);
create index certificates_user_idx on public.certificates(user_id);

-- Keep updated_at current.
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at before update on public.profiles
for each row execute function public.set_updated_at();
create trigger courses_set_updated_at before update on public.courses
for each row execute function public.set_updated_at();
create trigger lessons_set_updated_at before update on public.lessons
for each row execute function public.set_updated_at();

-- Create a profile and default learner role after a successful Auth signup.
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

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Role helper. Security definer avoids recursive RLS evaluation on user_roles.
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

revoke all on function public.current_user_is_admin() from public;
grant execute on function public.current_user_is_admin() to anon, authenticated;

-- Enable RLS on every application table.
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.courses enable row level security;
alter table public.modules enable row level security;
alter table public.lessons enable row level security;
alter table public.lesson_progress enable row level security;
alter table public.quiz_attempts enable row level security;
alter table public.certificates enable row level security;

-- Profiles: users see/update their own profile; admins can inspect profiles.
create policy "profiles_select_self_or_admin" on public.profiles
for select to authenticated
using (id = (select auth.uid()) or (select public.current_user_is_admin()));

create policy "profiles_update_self_or_admin" on public.profiles
for update to authenticated
using (id = (select auth.uid()) or (select public.current_user_is_admin()))
with check (id = (select auth.uid()) or (select public.current_user_is_admin()));

-- Role records are readable by the owner and admin; role changes are admin-only.
create policy "roles_select_self_or_admin" on public.user_roles
for select to authenticated
using (user_id = (select auth.uid()) or (select public.current_user_is_admin()));

create policy "roles_admin_manage" on public.user_roles
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

-- Published course structure is public; only admins can manage content.
create policy "courses_read_published" on public.courses
for select to anon, authenticated
using (status = 'published' or (select public.current_user_is_admin()));

create policy "courses_admin_manage" on public.courses
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

create policy "modules_read_published" on public.modules
for select to anon, authenticated
using (
  (status = 'published' and exists (
    select 1 from public.courses c
    where c.id = course_id and c.status = 'published'
  ))
  or (select public.current_user_is_admin())
);

create policy "modules_admin_manage" on public.modules
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

create policy "lessons_read_published" on public.lessons
for select to anon, authenticated
using (
  (status = 'published' and exists (
    select 1
    from public.modules m join public.courses c on c.id = m.course_id
    where m.id = module_id and m.status = 'published' and c.status = 'published'
  ))
  or (select public.current_user_is_admin())
);

create policy "lessons_admin_manage" on public.lessons
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

-- Learners can only access their own progress and attempts.
create policy "progress_select_own_or_admin" on public.lesson_progress
for select to authenticated
using (user_id = (select auth.uid()) or (select public.current_user_is_admin()));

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

create policy "quiz_select_own_or_admin" on public.quiz_attempts
for select to authenticated
using (user_id = (select auth.uid()) or (select public.current_user_is_admin()));

create policy "quiz_insert_own" on public.quiz_attempts
for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "quiz_admin_read" on public.quiz_attempts
for select to authenticated
using ((select public.current_user_is_admin()));

create policy "certificates_read_own_or_admin" on public.certificates
for select to authenticated
using (user_id = (select auth.uid()) or (select public.current_user_is_admin()));

create policy "certificates_admin_manage" on public.certificates
for all to authenticated
using ((select public.current_user_is_admin()))
with check ((select public.current_user_is_admin()));

-- Grant only the table privileges required by the browser client.
grant select on public.courses, public.modules, public.lessons to anon, authenticated;
grant select, update on public.profiles to authenticated;
grant select on public.user_roles to authenticated;
grant select, insert, update on public.lesson_progress to authenticated;
grant select, insert on public.quiz_attempts to authenticated;
grant select on public.certificates to authenticated;

-- IMPORTANT: Create the first admin only after a real account has registered and
-- its email is verified. Replace the UUID with that account's auth.users.id.
-- Run this manually in Supabase SQL Editor as project owner:
-- update public.user_roles
-- set role = 'admin'
-- where user_id = 'REPLACE-WITH-VERIFIED-USER-UUID';
