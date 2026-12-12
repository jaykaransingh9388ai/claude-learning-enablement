# Claude Learning Hub: parser-only syntax check of SQL files (libpg_query, the PostgreSQL 17 parser, via
# the pglast package). NO database is started or contacted. It checks the SQL grammar of every statement
# and the PL/pgSQL structure of every DO block. It does NOT check names, types, privileges or behaviour.
# Usage: python3 -m venv /tmp/v && /tmp/v/bin/pip install pglast==8.9
#        /tmp/v/bin/python -I scripts/tests/parse-check-sql.py <file.sql>...
import sys, pglast
from pglast import parser
bad = 0
for path in sys.argv[1:]:
    sql = open(path).read()
    try:
        stmts = parser.parse_sql(sql)
    except Exception as e:
        print(f"SQL-PARSE-ERROR {path}: {e}"); bad += 1; continue
    ndo = 0
    for raw in stmts:
        node = raw.stmt
        if type(node).__name__ == 'DoStmt':
            ndo += 1
            body = [a.arg.sval for a in node.args if a.defname == 'as'][0]
            fn = "create function pg_temp.f() returns void language plpgsql as $chk$" + body + "$chk$;"
            try:
                parser.parse_plpgsql_json(fn)
            except Exception as e:
                print(f"PLPGSQL-PARSE-ERROR {path} (DO block {ndo}): {e}"); bad += 1
    print(f"OK {path}: {len(stmts)} statements, {ndo} DO blocks")
sys.exit(1 if bad else 0)
