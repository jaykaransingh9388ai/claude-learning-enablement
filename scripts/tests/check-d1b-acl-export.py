# Claude Learning Hub (A3): offline review of the D1b hosted ACL inventory export.
# Reads two FILES only (no database): the SQL Editor CSV export of supabase/reports/acl_inventory_all_grantees.sql,
# and the local Stage C reference (run 4, rej-base.acl.tsv, identical on both images).
# Columns: category, object, grantee, privilege, note. The export may be CSV (with a header) or TSV.
# Blocking checks (any FAIL = stop before A4; report, do not work around):
#   B1 the export has the 5 logical columns, only known categories, and at least one row (see the exception below);
#   B2 service_role is not a member of any role (no 'membership' row whose member is service_role): Q11e premise;
#   B3 PUBLIC, anon and authenticated hold exactly the reference privileges on public tables, sequences, views,
#      columns and functions (Stage C: 15 table grants, the C3 function EXECUTE, no column grants);
#   B4 no privilege held WITH GRANT OPTION by PUBLIC, anon, authenticated or service_role, anywhere;
#   B5 the public tables, sequences, views and functions listed are exactly those of the reference;
#   B6 no CREATE on schema public for PUBLIC, anon or authenticated.
# Informational (never a FAIL): every other row that differs from the local reference (postgres and
# service_role on public objects, platform roles, other schemas, default privileges, role attributes)
# is listed for review; hosted platform rows may legitimately differ from the local image.
# Usage: python3 -I scripts/tests/check-d1b-acl-export.py <export.csv|tsv> <reference.tsv>   Exit 0 = all blocking checks pass.
import csv, sys
API = {'PUBLIC', 'anon', 'authenticated'}
PUBLIC_CATS = {'table', 'sequence', 'view', 'matview', 'column', 'function'}
# The five LOGICAL columns are always required. Export-format exception (v2, documented in
# STAGE_D_A3_EXECUTION_PACKAGE.md §7): a row with FOUR physical fields is read as having an empty fifth
# column ("note") ONLY IF (a) the file starts with the 5-name header, so the export declares five columns,
# and (b) the row's category is one whose note the query can leave empty: column, default_privilege or
# role_attributes. Every other row must have exactly five fields. Every row's privilege field must also
# have the shape the query produces for its category (a privilege name, MEMBER, or role attributes). Each use of the exception is counted
# and reported under B1. Any other field count, a missing header for a 4-field row, or an unknown
# category fails B1.
HEADER = ['category', 'object', 'grantee', 'privilege', 'note']
CATS = {'schema', 'table', 'sequence', 'view', 'matview', 'column', 'function', 'default_privilege', 'membership', 'role_attributes'}
EMPTY_NOTE_OK = {'column', 'default_privilege', 'role_attributes'}
PRIVS = {'SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER', 'MAINTAIN', 'USAGE', 'CREATE',
         'EXECUTE', 'CONNECT', 'TEMPORARY', 'SET', 'ALTER SYSTEM'}
def load(path):
    text = open(path, newline='', encoding='utf-8-sig').read()
    first = text.split('\n', 1)[0]
    rows = list(csv.reader(text.splitlines(), delimiter='\t' if '\t' in first else ','))
    header = bool(rows) and [c.strip().lower() for c in rows[0]] == HEADER
    if header: rows = rows[1:]
    out, padded = [], 0
    for n, r in enumerate(rows, start=2 if header else 1):
        if not r: continue
        if len(r) == 4 and header and r[0].strip() in EMPTY_NOTE_OK:
            r = r + ['']; padded += 1
        if len(r) != 5:
            raise SystemExit(f"FAIL  B1 {path} line {n}: {len(r)} fields, expected 5 (4 is accepted only with the 5-column header, "
                             f"for categories {sorted(EMPTY_NOTE_OK)}): {r}")
        r = [c.strip() for c in r]
        if r[0] not in CATS:
            raise SystemExit(f"FAIL  B1 {path} line {n}: unknown category {r[0]!r}")
        # Shape of every row (so a shifted or missing field cannot pass as a valid row): object and grantee
        # are non-empty, and the privilege column holds what the query puts there for that category.
        ok_priv = (r[3] == 'MEMBER' if r[0] == 'membership' else r[3].startswith('super=') if r[0] == 'role_attributes'
                   else r[3] in PRIVS)
        if not (r[1] and r[2] and ok_priv):
            raise SystemExit(f"FAIL  B1 {path} line {n}: fields do not have the expected shape for category {r[0]!r}: {r}")
        out.append(tuple(r))
    return out, padded
(exp, padded), (ref, _) = load(sys.argv[1]), load(sys.argv[2])
fails = 0
def res(ok, cid, text, detail=()):
    global fails
    print(('PASS  ' if ok else 'FAIL  ') + cid + ' ' + text)
    for d in detail: print('        ' + '\t'.join(d) if isinstance(d, tuple) else '        ' + d)
    fails += not ok
res(len(exp) > 0, 'B1', f'export has rows in 5 logical columns, known categories ({len(exp)} rows; local reference {len(ref)}); '
    f'export-format exception used for {padded} row(s) (4 physical fields, empty trailing note)')
sr = [r for r in exp if r[0] == 'membership' and r[2] == 'service_role']
res(not sr, 'B2', 'service_role is a member of no role', sr)
pub = lambda rows: {r for r in rows if r[0] in PUBLIC_CATS and r[2] in API}
e3, r3 = pub(exp), pub(ref)
res(e3 == r3, 'B3', f'API-role privileges on public objects equal the Stage C reference ({len(e3)} rows; reference {len(r3)})',
    [('missing:',) + r for r in sorted(r3 - e3)] + [('extra:',) + r for r in sorted(e3 - r3)])
g = [r for r in exp if r[2] in API | {'service_role'} and 'grantable' in r[4].split()]
res(not g, 'B4', 'no grant option held by PUBLIC, anon, authenticated or service_role', g)
objs = lambda rows: {(r[0], r[1]) for r in rows if r[0] in PUBLIC_CATS - {'column'}}
e5, r5 = objs(exp), objs(ref)
res(e5 == r5, 'B5', f'public objects equal the Stage C reference ({len(e5)}; reference {len(r5)})',
    [('missing:',) + o for o in sorted(r5 - e5)] + [('extra:',) + o for o in sorted(e5 - r5)])
c = [r for r in exp if r[0] == 'schema' and r[1] == 'public' and r[2] in API and r[3] == 'CREATE']
res(not c, 'B6', 'no CREATE on schema public for PUBLIC, anon or authenticated', c)
blocking = pub(exp) | pub(ref)   # every other row, including other roles' rows on public objects, is compared below
oe, orf = set(exp) - blocking, set(ref) - blocking
print(f'INFO  all other rows (other roles on public objects, platform, other schemas, defaults, roles): {len(oe & orf)} identical, '
      f'{len(oe - orf)} only in the export, {len(orf - oe)} only in the local reference')
for r in sorted(oe - orf): print('        export only:\t' + '\t'.join(r))
for r in sorted(orf - oe): print('        reference only:\t' + '\t'.join(r))
print(f'RESULT: {"ALL BLOCKING CHECKS PASSED" if not fails else str(fails) + " BLOCKING CHECK(S) FAILED: stop before A4"}')
sys.exit(1 if fails else 0)
