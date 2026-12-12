# Claude Learning Hub (T-1): top-level transaction structure of files that must end in ROLLBACK.
# Parser only (libpg_query, the PostgreSQL 17 parser, via pglast). NO database is started or contacted.
# Passes a file only if its top level has exactly two transaction statements: BEGIN as the first statement
# and ROLLBACK as the last. Any other COMMIT, END, ROLLBACK, SAVEPOINT or START TRANSACTION fails it.
# This covers what the builder's line-based check cannot: a top-level "end;" (a synonym for COMMIT)
# looks the same, line by line, as the "end;" that closes a PL/pgSQL block inside a DO body.
# With --only-do, every statement between BEGIN and ROLLBACK must also be a DO block (stage-d-verify).
# Usage: /tmp/v/bin/python -I scripts/tests/check-txn-structure.py [--only-do] <file.sql>...
import sys, collections
from pglast import parser
args = sys.argv[1:]; only_do = '--only-do' in args; files = [a for a in args if a != '--only-do']
bad = 0
for path in files:
    stmts = [r.stmt for r in parser.parse_sql(open(path).read())]
    kinds = [type(s).__name__ for s in stmts]
    tx = [(i, s.kind.name) for i, s in enumerate(stmts) if kinds[i] == 'TransactionStmt']
    ok = len(tx) == 2 and tx[0] == (0, 'TRANS_STMT_BEGIN') and tx[1] == (len(stmts) - 1, 'TRANS_STMT_ROLLBACK')
    if only_do: ok = ok and len(stmts) > 2 and set(kinds[1:-1]) == {'DoStmt'}
    print(f"{'OK ' if ok else 'BAD'} {path.split('/')[-1]}: {len(stmts)} top-level statements; transaction statements {tx}; "
          f"kinds {dict(collections.Counter(kinds))}{' (only DO blocks between BEGIN and ROLLBACK required)' if only_do else ''}")
    bad += not ok
sys.exit(1 if bad else 0)
