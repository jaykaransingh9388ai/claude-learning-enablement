#!/usr/bin/env python3
"""Claude Learning Hub: check Stage C environment snapshots (READ-ONLY; works on saved files only).

It never connects to a database. It reads the output of supabase/reports/environment_snapshot.sql,
either as exported from the Supabase SQL Editor (CSV with columns n,item,value) or as psql output
with '|' separators (psql -qAt -F '|').

Usage:
  scripts/check-stage-c-snapshots.py c1 <C1 snapshot>
  scripts/check-stage-c-snapshots.py c3 <C1 snapshot> <C3 snapshot>
Exit code 0 = all checks passed, 1 = at least one check failed, 2 = usage or unreadable file.

Row completeness (both c1 and c3): every row of MANDATORY_ROWS must be present exactly once; a
missing row fails with "missing row: <name>", a duplicated row fails, and a row the snapshot query
does not produce fails ("unexpected row"). A row that is present with an empty value is different
from a missing row: some rows are required to be present AND empty in C1 (for example
public_tables). psql prints SQL NULL as an empty field; a SQL Editor CSV export may print it as an
empty field or as NULL/null, and all three count as empty.

c1 checks (before Stage C), as in DEV_ENVIRONMENT_PLAN.md "C1 expected":
  * pgcrypto is installed AND its schema is exactly `extensions` (fails if missing or elsewhere);
  * the Development marker identifies development project efvgqmkjscwwmosathan and this database:
    development_marker is exactly DEV_MARKER below (one row, environment development, that
    project_ref, recorded cluster identifier equal to the live one) AND is_development_marker_present
    is true; both are checked, so a file where they disagree fails;
  * Phase 2 absent, current_user postgres;
  * no public tables/columns/functions/policies, no trigger on auth.users, no browser grants;
  * auth counts 0, public counts "table not present";
  * auth.users has the columns the app uses;
  * the default privileges in public are one of the three documented variants (see below). A known
    variant is not a statement that it is safe: it only fixes which function grants C3 must show.

Default-privilege variants (role postgres, schema public, entries for anon and authenticated only;
sequence defaults are not used: the initial schema creates no sequence):
  "supabase-defaults": tables arwdDxtm and functions X for both roles (the local Supabase image).
  "explicit-only":     no table and no function entries for either role.
  "dxtm-defaults":     tables Dxtm (TRUNCATE, REFERENCES, TRIGGER, MAINTAIN) for both roles and no
                       function entries: observed on the development project at C1. Without the C2
                       restriction step these four privileges would reach every new table, and RLS
                       does not apply to them.
  Anything else fails: mixed or partial entries (e.g. tables Dxtm with function X, tables Dx only).

c3 checks (after Stage C): the same Development marker checks, the 8 tables, the column fingerprint,
the 3 functions, the 19 policies, RLS on all, the auth.users trigger, counts 0, and the permissions:
  * table grants for anon, authenticated and PUBLIC must be EXACTLY the migration's explicit grants
    (EXPLICIT_TABLES) in EVERY variant: the Stage C file ends with
    supabase/dev/02_restrict_initial_schema_privileges.sql, which removes everything else. Any
    TRUNCATE, REFERENCES, TRIGGER or MAINTAIN (or any other extra grant) fails;
  * function EXECUTE: SUPABASE_DEFAULTS_FUNCS for "supabase-defaults", EXPLICIT_FUNCS for the
    other two (the trigger functions keep PostgreSQL's built-in PUBLIC EXECUTE; a trigger function
    cannot be called directly);
  * the variant must be the same in C1 and C3.
Entries are compared as sets (sorted), so the order of entries and of grantees inside an entry,
which can depend on database collation and role OIDs, does not matter.
"""
import csv
import re
import sys

TABLES = ['certificates', 'courses', 'lesson_progress', 'lessons', 'modules', 'profiles',
          'quiz_attempts', 'user_roles']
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
DEV_REF = 'efvgqmkjscwwmosathan'
DEV_MARKER = f'environment=development; project_ref={DEV_REF}; cluster_system_identifier matches this database'
AUTH_COLS = 'deleted_at, email, email_confirmed_at, id, raw_user_meta_data'
GRANTS_ITEM = 'browser_role_table_grants'
FUNCS_ITEM = 'function_execute_grants (anon, authenticated, PUBLIC)'
# Every row supabase/reports/environment_snapshot.sql produces. All are mandatory in C1 and C3.
COUNT_TABLES = ['auth.users', 'auth.identities', 'auth.sessions', 'auth.mfa_factors',
                'public.profiles', 'public.user_roles', 'public.courses', 'public.modules', 'public.lessons',
                'public.lesson_progress', 'public.quiz_attempts', 'public.certificates',
                'public.admin_allowlist', 'public.admin_role_events', 'public.quizzes', 'public.quiz_questions',
                'public.quiz_options', 'public.quiz_answer_keys', 'storage.buckets', 'storage.objects']
MANDATORY_ROWS = ['snapshot_taken_at', 'server_version', 'current_user (SQL Editor runs as postgres)',
                  'is_development_marker_present', 'phase2_applied', 'cli_migration_history', 'extensions',
                  'public_tables', 'public_columns_fingerprint', 'public_columns',
                  'auth_users_columns_used_by_app', 'triggers_on_auth_users', 'public_functions', 'policies',
                  'rls_disabled_tables', GRANTS_ITEM, FUNCS_ITEM, 'default_privileges_in_public',
                  'storage_buckets', 'development_marker'] + ['counts_' + t for t in COUNT_TABLES]
MANDATORY_C1 = MANDATORY_C3 = MANDATORY_ROWS
EMPTY = ('', 'NULL', 'null')
MISSING = object()   # marker for "row not present", never equal to any string


def load(path):
    try:
        text = open(path, newline='', encoding='utf-8-sig').read()
    except OSError as e:
        print(f'cannot read {path}: {e}', file=sys.stderr)
        sys.exit(2)
    pairs = []
    lines = [l for l in text.splitlines() if l.strip()]
    if lines and re.match(r'^\d+\|', lines[0]):
        for l in lines:
            parts = l.split('|', 2)
            if len(parts) == 3:
                pairs.append((parts[1], parts[2]))
    else:
        for r in csv.reader(lines):
            if len(r) >= 3 and r[0] != 'n':
                pairs.append((r[1], r[2]))
    if not any(k in MANDATORY_ROWS for k, _ in pairs):
        print(f'{path}: not an environment_snapshot.sql output (no known row)', file=sys.stderr)
        sys.exit(2)
    rows, problems = {}, []
    for k, v in pairs:
        if k in rows:
            problems.append(f'{path}: duplicated row: {k}')
        rows[k] = v
    for k in rows:
        if k not in MANDATORY_ROWS:
            problems.append(f'{path}: unexpected row (not produced by environment_snapshot.sql): {k}')
    for k in MANDATORY_ROWS:
        if k not in rows:
            problems.append(f'{path}: missing row: {k}')
    return rows, problems


def get(rows, key):
    """Value of a row, or MISSING if the row is absent (absence is reported by load())."""
    return rows.get(key, MISSING)


def is_empty(v):
    return v is not MISSING and v in EMPTY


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
    val = get(rows, 'extensions')
    exts = [e for e in ('' if val is MISSING else val).split('; ') if e.startswith('pgcrypto ')]
    if not exts:
        return None
    m = re.match(r'^pgcrypto \S+ in (\S+)$', exts[0])
    return m.group(1) if m else '?'


def default_variant(rows):
    """Classify default_privileges_in_public for role postgres: supabase-defaults, explicit-only,
    dxtm-defaults or None (unknown: fails)."""
    val = get(rows, 'default_privileges_in_public')
    if val is MISSING:
        return None
    val = val or 'none'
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
    if r == {'anon': 'Dxtm', 'authenticated': 'Dxtm'} and not f:
        return 'dxtm-defaults'
    return None


def check_marker(rows, fails):
    """The Stage B marker must name development project DEV_REF and match this database's cluster."""
    d, p = get(rows, 'development_marker'), get(rows, 'is_development_marker_present')
    if d is not MISSING and d != DEV_MARKER:
        fails.append(f'development_marker is {d!r}, expected {DEV_MARKER!r}')
    if p is not MISSING and p != 'true':
        fails.append(f'is_development_marker_present is {p!r}, expected \'true\' (marker for {DEV_REF} on this database)')


def check_c1(rows, fails):
    check_marker(rows, fails)
    s = pgcrypto_schema(rows)
    if s is None:
        fails.append('pgcrypto is NOT installed (required in schema extensions)')
    elif s != 'extensions':
        fails.append(f'pgcrypto is installed in schema {s}, not extensions')
    want = {'phase2_applied': 'false',
            'current_user (SQL Editor runs as postgres)': 'postgres',
            'triggers_on_auth_users': 'none', 'public_functions': 'none', 'policies': 'none',
            'rls_disabled_tables': 'none', GRANTS_ITEM: 'none', FUNCS_ITEM: 'none',
            'auth_users_columns_used_by_app': AUTH_COLS}
    for k, v in want.items():
        got = get(rows, k)
        if got is not MISSING and got != v:
            fails.append(f'{k} is {got!r}, expected {v!r}')
    for k in ('public_tables', 'public_columns', 'public_columns_fingerprint'):
        got = get(rows, k)
        if got is not MISSING and not is_empty(got):
            fails.append(f'{k} is present but not empty: {got[:80]!r}')
    for t in COUNT_TABLES:
        got = get(rows, 'counts_' + t)
        if got is MISSING:
            continue
        if t.startswith('auth.') and got != '0':
            fails.append(f'counts_{t} is {got!r}, expected 0')
        if t.startswith('public.') and got != 'table not present':
            fails.append(f'counts_{t} is {got!r}, expected table not present')
    if get(rows, 'default_privileges_in_public') is not MISSING and default_variant(rows) is None:
        fails.append('default_privileges_in_public is not one of the documented variants (supabase-defaults, explicit-only, dxtm-defaults): '
                     + repr(rows.get('default_privileges_in_public')))


def check_c3(c1, c3, fails):
    check_marker(c3, fails)
    want = {'phase2_applied': 'false',
            'public_tables': ', '.join(TABLES), 'public_columns_fingerprint': FINGERPRINT,
            'triggers_on_auth_users': 'on_auth_user_created -> handle_new_user',
            'public_functions': 'current_user_is_admin(); handle_new_user(); set_updated_at()',
            'rls_disabled_tables': 'none'}
    for k, v in want.items():
        got = get(c3, k)
        if got is not MISSING and got != v:
            fails.append(f'{k} is {got!r}, expected {v!r}')
    pol = entries(c3.get('policies'))
    if pol != EXPECTED_POLICIES:
        fails.append(f'policies differ: missing {sorted(EXPECTED_POLICIES - pol)}, unexpected {sorted(pol - EXPECTED_POLICIES)}')
    for t in COUNT_TABLES:
        got = get(c3, 'counts_' + t)
        if got is MISSING or t.startswith('storage.'):
            continue
        if t.startswith('auth.') or t[len('public.'):] in TABLES:
            if got != '0':
                fails.append(f'counts_{t} is {got!r}, expected 0')
        elif got != 'table not present':
            fails.append(f'counts_{t} is {got!r}, expected table not present')
    if get(c1, 'default_privileges_in_public') is MISSING or get(c3, 'default_privileges_in_public') is MISSING:
        fails.append('permissions cannot be checked: default_privileges_in_public is missing from C1 or C3')
        return None
    variant = default_variant(c1)
    if variant is None:
        fails.append('C1 default privileges are not one of the two documented variants; C3 permissions cannot be accepted')
        return None
    if default_variant(c3) != variant:
        fails.append(f'default privileges changed between C1 ({variant}) and C3 ({default_variant(c3)})')
    tables_exp = EXPLICIT_TABLES   # every variant: the C2 restriction step leaves only the explicit grants
    funcs_exp = SUPABASE_DEFAULTS_FUNCS if variant == 'supabase-defaults' else EXPLICIT_FUNCS
    if get(c3, GRANTS_ITEM) is MISSING or get(c3, FUNCS_ITEM) is MISSING:
        fails.append('permissions cannot be checked: a grant row is missing from C3')
        return None
    g = entries(c3.get(GRANTS_ITEM))
    if g != tables_exp:
        fails.append(f'{GRANTS_ITEM} does not match variant {variant}: missing {sorted(tables_exp - g)}, unexpected {sorted(g - tables_exp)}')
    f = entries(c3.get(FUNCS_ITEM))
    if f != funcs_exp:
        fails.append(f'function EXECUTE grants do not match variant {variant}: missing {sorted(funcs_exp - f)}, unexpected {sorted(f - funcs_exp)}')
    return variant


def main(argv):
    if len(argv) == 3 and argv[1] == 'c1':
        c1, fails = load(argv[2])
        check_c1(c1, fails)
        v = default_variant(c1)
        ok = f'C1 OK (pgcrypto in extensions; default privileges: {v})'
        if v == 'dxtm-defaults':
            ok += ('\nNOTE: dxtm-defaults gives anon and authenticated TRUNCATE, REFERENCES, TRIGGER and MAINTAIN'
                   ' on new public tables. C2 is safe only with the Stage C file that ends with'
                   ' 02_restrict_initial_schema_privileges.sql; C3 must then show only the explicit grants.')
    elif len(argv) == 4 and argv[1] == 'c3':
        c1, f1 = load(argv[2])
        c3, f3 = load(argv[3])
        fails = f1 + f3
        variant = check_c3(c1, c3, fails)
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
