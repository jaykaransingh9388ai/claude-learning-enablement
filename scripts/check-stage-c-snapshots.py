#!/usr/bin/env python3
"""Claude Learning Hub: check Stage C environment snapshots (READ-ONLY; works on saved files only).

It never connects to a database. It reads the output of supabase/reports/environment_snapshot.sql,
either as exported from the Supabase SQL Editor (CSV with columns n,item,value) or as psql output
with '|' separators (psql -qAt -F '|').

Usage:
  scripts/check-stage-c-snapshots.py c1 <C1 snapshot>
  scripts/check-stage-c-snapshots.py c3 <C1 snapshot> <C3 snapshot>
Exit code 0 = all checks passed, 1 = at least one check failed, 2 = usage or unreadable file.

c1 checks (before Stage C), as in DEV_ENVIRONMENT_PLAN.md "C1 expected":
  * pgcrypto is installed AND its schema is exactly `extensions` (fails if missing or elsewhere);
  * marker present, Phase 2 absent, current_user postgres;
  * no public tables/columns/functions/policies, no trigger on auth.users, no browser grants;
  * auth counts 0, public counts "table not present";
  * auth.users has the columns the app uses;
  * the default privileges in public are one of the two documented variants (see below).

c3 checks (after Stage C): the 8 tables, the column fingerprint, the 3 functions, the 19 policies,
RLS on all, the auth.users trigger, counts 0, and the permissions:
  Variant "supabase-defaults": C1 shows Supabase's default privileges for role postgres in public
    (tables: anon and authenticated arwdDxtm; functions: anon and authenticated X). Then C3 must show
    exactly: every one of the 8 tables with anon and authenticated holding all 8 table privileges,
    and function EXECUTE as SUPABASE_DEFAULTS_FUNCS below.
  Variant "explicit-only": C1 shows no default privileges for anon/authenticated (neither tables nor
    functions). Then C3 must show exactly the migration's explicit grants (EXPLICIT_TABLES) and
    function EXECUTE as EXPLICIT_FUNCS.
  Anything else fails: a mixed default (tables but not functions, or the reverse), partial default
  privileges, any extra or missing grant, or C3 not matching the variant C1 announced.
Entries are compared as sets (sorted), so the order of entries and of grantees inside an entry,
which can depend on database collation and role OIDs, does not matter.
"""
import csv
import re
import sys

TABLES = ['certificates', 'courses', 'lesson_progress', 'lessons', 'modules', 'profiles',
          'quiz_attempts', 'user_roles']
ALL_TABLE_PRIVS = 'DELETE,INSERT,MAINTAIN,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'
SUPABASE_DEFAULTS_TABLES = {f'{t} {r} {ALL_TABLE_PRIVS}' for t in TABLES for r in ('anon', 'authenticated')}
EXPLICIT_TABLES = {
    'courses anon SELECT', 'courses authenticated SELECT',
    'modules anon SELECT', 'modules authenticated SELECT',
    'lessons anon SELECT', 'lessons authenticated SELECT',
    'profiles authenticated SELECT,UPDATE',
    'user_roles authenticated SELECT',
    'lesson_progress authenticated INSERT,SELECT,UPDATE',
    'quiz_attempts authenticated INSERT,SELECT',
    'certificates authenticated SELECT',
}
SUPABASE_DEFAULTS_FUNCS = {'current_user_is_admin anon,authenticated',
                           'handle_new_user PUBLIC,anon,authenticated',
                           'set_updated_at PUBLIC,anon,authenticated'}
EXPLICIT_FUNCS = {'current_user_is_admin anon,authenticated', 'handle_new_user PUBLIC',
                  'set_updated_at PUBLIC'}
EXPECTED_POLICIES = {
    'certificates.certificates_admin_manage ALL authenticated',
    'certificates.certificates_read_own_or_admin SELECT authenticated',
    'courses.courses_admin_manage ALL authenticated',
    'courses.courses_read_published SELECT anon,authenticated',
    'lesson_progress.progress_admin_read SELECT authenticated',
    'lesson_progress.progress_insert_own INSERT authenticated',
    'lesson_progress.progress_select_own_or_admin SELECT authenticated',
    'lesson_progress.progress_update_own UPDATE authenticated',
    'lessons.lessons_admin_manage ALL authenticated',
    'lessons.lessons_read_published SELECT anon,authenticated',
    'modules.modules_admin_manage ALL authenticated',
    'modules.modules_read_published SELECT anon,authenticated',
    'profiles.profiles_select_self_or_admin SELECT authenticated',
    'profiles.profiles_update_self_or_admin UPDATE authenticated',
    'quiz_attempts.quiz_admin_read SELECT authenticated',
    'quiz_attempts.quiz_insert_own INSERT authenticated',
    'quiz_attempts.quiz_select_own_or_admin SELECT authenticated',
    'user_roles.roles_admin_manage ALL authenticated',
    'user_roles.roles_select_self_or_admin SELECT authenticated',
}
FINGERPRINT = '81ee7a17a76a7263fa911120a32ab1ae'
AUTH_COLS = 'deleted_at, email, email_confirmed_at, id, raw_user_meta_data'
GRANTS_ITEM = 'browser_role_table_grants'
FUNCS_ITEM = 'function_execute_grants (anon, authenticated, PUBLIC)'


def load(path):
    try:
        text = open(path, newline='', encoding='utf-8-sig').read()
    except OSError as e:
        print(f'cannot read {path}: {e}', file=sys.stderr)
        sys.exit(2)
    rows = {}
    lines = [l for l in text.splitlines() if l.strip()]
    if lines and re.match(r'^\d+\|', lines[0]):
        for l in lines:
            parts = l.split('|', 2)
            if len(parts) == 3:
                rows[parts[1]] = parts[2]
    else:
        for r in csv.reader(lines):
            if len(r) >= 3 and r[0] != 'n':
                rows[r[1]] = r[2]
    if 'is_development_marker_present' not in rows:
        print(f'{path}: not an environment_snapshot.sql output', file=sys.stderr)
        sys.exit(2)
    return rows


def entries(value):
    """'a; b; c' -> set of entries with grantee lists inside each entry sorted."""
    if value in (None, '', 'none'):
        return set()
    out = set()
    for e in value.split('; '):
        parts = e.split(' ')
        if len(parts) >= 2 and ',' in parts[-1] and parts[-1].replace(',', '').replace('_', '').isalnum():
            parts[-1] = ','.join(sorted(parts[-1].split(','), key=lambda g: (g != 'PUBLIC', g)))
        out.add(' '.join(parts))
    return out


def pgcrypto_schema(rows):
    exts = [e for e in (rows.get('extensions') or '').split('; ') if e.startswith('pgcrypto ')]
    if not exts:
        return None
    m = re.match(r'^pgcrypto \S+ in (\S+)$', exts[0])
    return m.group(1) if m else '?'


def default_variant(rows):
    """Classify default_privileges_in_public for role postgres: supabase-defaults, explicit-only or None."""
    val = rows.get('default_privileges_in_public') or 'none'
    acl = {}
    for e in ([] if val == 'none' else val.split('; ')):
        m = re.match(r'^(\S+) (\S): (.*)$', e)
        if m and m.group(1) == 'postgres':
            acl[m.group(2)] = {a.split('=')[0]: a.split('=')[1].split('/')[0] for a in m.group(3).split(',') if '=' in a}
    def api(kind):
        return {k: v for k, v in acl.get(kind, {}).items() if k in ('anon', 'authenticated')}
    r, f = api('r'), api('f')
    if r == {'anon': 'arwdDxtm', 'authenticated': 'arwdDxtm'} and f == {'anon': 'X', 'authenticated': 'X'}:
        return 'supabase-defaults'
    if not r and not f:
        return 'explicit-only'
    return None


def check_c1(rows, fails):
    s = pgcrypto_schema(rows)
    if s is None:
        fails.append('pgcrypto is NOT installed (required in schema extensions)')
    elif s != 'extensions':
        fails.append(f'pgcrypto is installed in schema {s}, not extensions')
    want = {'is_development_marker_present': 'true', 'phase2_applied': 'false',
            'current_user (SQL Editor runs as postgres)': 'postgres',
            'triggers_on_auth_users': 'none', 'public_functions': 'none', 'policies': 'none',
            'rls_disabled_tables': 'none', GRANTS_ITEM: 'none', FUNCS_ITEM: 'none',
            'auth_users_columns_used_by_app': AUTH_COLS}
    for k, v in want.items():
        if rows.get(k) != v:
            fails.append(f'{k} is {rows.get(k)!r}, expected {v!r}')
    for k in ('public_tables', 'public_columns', 'public_columns_fingerprint'):
        if rows.get(k) not in ('', None):
            fails.append(f'{k} is not empty')
    for k, v in rows.items():
        if k.startswith('counts_auth.') and v != '0':
            fails.append(f'{k} is {v}, expected 0')
        if k.startswith('counts_public.') and v != 'table not present':
            fails.append(f'{k} is {v}, expected table not present')
    if default_variant(rows) is None:
        fails.append('default_privileges_in_public is neither the Supabase defaults nor absent for anon/authenticated: '
                     + repr(rows.get('default_privileges_in_public')))


def check_c3(c1, c3, fails):
    want = {'is_development_marker_present': 'true', 'phase2_applied': 'false',
            'public_tables': ', '.join(TABLES), 'public_columns_fingerprint': FINGERPRINT,
            'triggers_on_auth_users': 'on_auth_user_created -> handle_new_user',
            'public_functions': 'current_user_is_admin(); handle_new_user(); set_updated_at()',
            'rls_disabled_tables': 'none'}
    for k, v in want.items():
        if c3.get(k) != v:
            fails.append(f'{k} is {c3.get(k)!r}, expected {v!r}')
    pol = entries(c3.get('policies'))
    if pol != EXPECTED_POLICIES:
        fails.append(f'policies differ: missing {sorted(EXPECTED_POLICIES - pol)}, unexpected {sorted(pol - EXPECTED_POLICIES)}')
    for t in TABLES:
        if c3.get(f'counts_public.{t}') != '0':
            fails.append(f'counts_public.{t} is {c3.get("counts_public." + t)!r}, expected 0')
    for k, v in c3.items():
        if k.startswith('counts_auth.') and v != '0':
            fails.append(f'{k} is {v}, expected 0')
    variant = default_variant(c1)
    if variant is None:
        fails.append('C1 default privileges are not one of the two documented variants; C3 permissions cannot be accepted')
        return None
    if default_variant(c3) != variant:
        fails.append(f'default privileges changed between C1 ({variant}) and C3 ({default_variant(c3)})')
    tables_exp, funcs_exp = ((SUPABASE_DEFAULTS_TABLES, SUPABASE_DEFAULTS_FUNCS) if variant == 'supabase-defaults'
                             else (EXPLICIT_TABLES, EXPLICIT_FUNCS))
    g = entries(c3.get(GRANTS_ITEM))
    if g != tables_exp:
        fails.append(f'{GRANTS_ITEM} does not match variant {variant}: missing {sorted(tables_exp - g)}, unexpected {sorted(g - tables_exp)}')
    f = entries(c3.get(FUNCS_ITEM))
    if f != funcs_exp:
        fails.append(f'function EXECUTE grants do not match variant {variant}: missing {sorted(funcs_exp - f)}, unexpected {sorted(f - funcs_exp)}')
    return variant


def main(argv):
    if len(argv) == 3 and argv[1] == 'c1':
        fails = []
        c1 = load(argv[2])
        check_c1(c1, fails)
        ok = f'C1 OK (pgcrypto in extensions; default privileges: {default_variant(c1)})'
    elif len(argv) == 4 and argv[1] == 'c3':
        fails = []
        variant = check_c3(load(argv[2]), load(argv[3]), fails)
        ok = f'C3 OK (permissions: variant {variant})'
    else:
        print(__doc__.split('\n\n')[1], file=sys.stderr)
        return 2
    for x in fails:
        print('FAIL: ' + x)
    print(ok if not fails else f'{len(fails)} check(s) failed')
    return 0 if not fails else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
