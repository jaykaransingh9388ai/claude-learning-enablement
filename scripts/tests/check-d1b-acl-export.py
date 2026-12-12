# Claude Learning Hub (A3): offline review of the D1b hosted ACL inventory export.
# Reads two FILES only (no database): the SQL Editor CSV export of supabase/reports/acl_inventory_all_grantees.sql,
# and the local Stage C reference (run 4, rej-base.acl.tsv, identical on both images).
# Columns: category, object, grantee, privilege, note. The export may be CSV (with a header) or TSV.
# Blocking checks (any FAIL = stop before A4; report, do not work around):
#   B1 the export has the 5 expected columns and at least one row;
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
def load(path):
    text = open(path, newline='', encoding='utf-8-sig').read()
    first = text.split('\n', 1)[0]
    rows = list(csv.reader(text.splitlines(), delimiter='\t' if '\t' in first else ','))
    if rows and [c.strip().lower() for c in rows[0]] == ['category', 'object', 'grantee', 'privilege', 'note']:
        rows = rows[1:]
    out = []
    for r in rows:
        if not r: continue
        if len(r) == 4: r = r + ['']          # an empty trailing note may be dropped
        if len(r) != 5: raise SystemExit(f"FAIL  B1 {path}: a row has {len(r)} columns, expected 5: {r}")
        out.append(tuple(c.strip() for c in r))
    return out
exp, ref = load(sys.argv[1]), load(sys.argv[2])
fails = 0
def res(ok, cid, text, detail=()):
    global fails
    print(('PASS  ' if ok else 'FAIL  ') + cid + ' ' + text)
    for d in detail: print('        ' + '\t'.join(d) if isinstance(d, tuple) else '        ' + d)
    fails += not ok
res(len(exp) > 0, 'B1', f'export has rows in 5 columns ({len(exp)} rows; local reference {len(ref)})')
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
