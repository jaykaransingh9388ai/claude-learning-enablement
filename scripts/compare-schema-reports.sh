#!/usr/bin/env bash
# Claude Learning Hub: compare two outputs of supabase/reports/schema_comparison.sql.
# Accepts tab-separated files from psql, or CSV files exported from the Supabase SQL Editor.
# Prints every object that exists on one side only, or whose definition differs.
#   INFO  lines: categories managed by Supabase that may legitimately differ between projects
#               (extension versions; privileges on the auth, storage and extensions schemas).
#   DIFF  lines: everything else. Exit code 1 if there is at least one DIFF line, else 0.
# Usage: scripts/compare-schema-reports.sh <reportA> <reportB>
set -euo pipefail
[[ $# -eq 2 && -f "$1" && -f "$2" ]] || { echo "usage: $0 <reportA> <reportB>" >&2; exit 2; }
norm() { # to sorted "category<TAB>object<TAB>definition", whitespace collapsed
  python3 -I - "$1" <<'PY'
import csv, re, sys
path = sys.argv[1]
with open(path, newline='', encoding='utf-8') as f:
    text = f.read()
rows = []
first = text.split('\n', 1)[0]
if '\t' in first:
    for line in text.splitlines():
        if line.strip():
            parts = line.split('\t')
            rows.append((parts + ['', '', ''])[:3])
else:
    for r in csv.reader(text.splitlines()):
        if r and r[0] != 'category':
            rows.append((r + ['', '', ''])[:3])
for c, o, d in sorted(rows):
    print('\t'.join([c, o, re.sub(r'\s+', ' ', d).strip()]))
PY
}
a="$(mktemp)"; b="$(mktemp)"; trap 'rm -f "$a" "$b"' EXIT
norm "$1" > "$a"; norm "$2" > "$b"
python3 -I - "$a" "$b" "$1" "$2" <<'PY'
import sys
def load(p):
    d = {}
    for line in open(p, encoding='utf-8'):
        c, o, df = line.rstrip('\n').split('\t')
        d[(c, o)] = df
    return d
A, B = load(sys.argv[1]), load(sys.argv[2])
def platform(c, o):
    return c == 'extension' or (c == 'schema_privilege' and o in ('auth', 'storage', 'extensions'))
diffs = 0
for k in sorted(set(A) | set(B)):
    a, b = A.get(k), B.get(k)
    if a == b:
        continue
    tag = 'INFO' if platform(*k) else 'DIFF'
    diffs += tag == 'DIFF'
    if a is None:   print(f"{tag}  only in B   {k[0]} {k[1]}: {b}")
    elif b is None: print(f"{tag}  only in A   {k[0]} {k[1]}: {a}")
    else:           print(f"{tag}  changed     {k[0]} {k[1]}\n        A: {a}\n        B: {b}")
print(f"{len(A)} objects in A ({sys.argv[3]}), {len(B)} in B ({sys.argv[4]}), {diffs} DIFF")
sys.exit(1 if diffs else 0)
PY
