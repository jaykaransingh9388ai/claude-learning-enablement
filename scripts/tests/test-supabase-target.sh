#!/usr/bin/env bash
# Unit tests for scripts/lib/supabase-target.sh (no network, no database).
set -u
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../lib/supabase-target.sh
source "$here/../lib/supabase-target.sh"
pass=0; fail=0
REF=abcdefghijklmnopqrst
ok()  { if clh_parse_url "$2" 2>/dev/null && [[ "$CLH_REF" == "$3" && "$CLH_KIND" == "$4" ]]; then pass=$((pass+1)); echo "PASS  $1"; else fail=$((fail+1)); echo "FAIL  $1 (got ref='$CLH_REF' kind='$CLH_KIND')"; fi; }
bad() { if clh_parse_url "$2" 2>/dev/null; then fail=$((fail+1)); echo "FAIL  $1 (accepted, ref='$CLH_REF')"; else pass=$((pass+1)); echo "PASS  $1"; fi; }
lok() { if clh_is_local_url "$2"; then pass=$((pass+1)); echo "PASS  $1"; else fail=$((fail+1)); echo "FAIL  $1"; fi; }
lbad(){ if clh_is_local_url "$2"; then fail=$((fail+1)); echo "FAIL  $1"; else pass=$((pass+1)); echo "PASS  $1"; fi; }

ok  "session pooler: ref from user name"           "postgresql://postgres.$REF:pw@aws-0-eu-west-2.pooler.supabase.com:5432/postgres" "$REF" session-pooler
ok  "session pooler aws-1, postgres:// scheme"     "postgres://postgres.$REF:pw@aws-1-us-east-1.pooler.supabase.com:5432/postgres?sslmode=require" "$REF" session-pooler
ok  "direct: ref from host"                        "postgresql://postgres:pw@db.$REF.supabase.co:5432/postgres" "$REF" direct
ok  "default port 5432 when omitted"               "postgresql://postgres:pw@db.$REF.supabase.co/postgres" "$REF" direct
ok  "password containing @ : / ?"                  "postgresql://postgres.$REF:p@ss:w/rd?x@aws-0-eu-west-2.pooler.supabase.com:5432/postgres" "$REF" session-pooler
ok  "upper-case host is normalised"                "postgresql://postgres:pw@DB.$REF.SUPABASE.CO:5432/postgres" "$REF" direct
bad "transaction pooler port 6543"                 "postgresql://postgres.$REF:pw@aws-0-eu-west-2.pooler.supabase.com:6543/postgres"
bad "other port"                                   "postgresql://postgres:pw@db.$REF.supabase.co:6544/postgres"
bad "ref too short (19)"                           "postgresql://postgres:pw@db.abcdefghijklmnopqrs.supabase.co:5432/postgres"
bad "ref too long (21)"                            "postgresql://postgres:pw@db.abcdefghijklmnopqrstu.supabase.co:5432/postgres"
bad "ref with digits"                              "postgresql://postgres:pw@db.abcdefghijklmnopqrs1.supabase.co:5432/postgres"
bad "pooler with plain postgres user (no ref)"     "postgresql://postgres:pw@aws-0-eu-west-2.pooler.supabase.com:5432/postgres"
bad "direct with pooler-style user"                "postgresql://postgres.$REF:pw@db.$REF.supabase.co:5432/postgres"
bad "look-alike domain"                            "postgresql://postgres:pw@db.$REF.supabase.co.evil.example:5432/postgres"
bad "look-alike pooler domain"                     "postgresql://postgres.$REF:pw@aws-0-eu.pooler.supabase.com.evil.example:5432/postgres"
bad "ref only in the password"                     "postgresql://postgres:$REF@10.0.0.5:5432/postgres"
bad "IP address host"                              "postgresql://postgres:pw@10.0.0.5:5432/postgres"
bad "IPv6 literal"                                 "postgresql://postgres:pw@[::1]:5432/postgres"
bad "database other than postgres"                 "postgresql://postgres:pw@db.$REF.supabase.co:5432/other"
bad "host override in query string"                "postgresql://postgres:pw@db.$REF.supabase.co:5432/postgres?host=10.0.0.5"
bad "user override in query string"                "postgresql://postgres.$REF:pw@aws-0-eu-west-2.pooler.supabase.com:5432/postgres?sslmode=require&user=postgres.zzzzzzzzzzzzzzzzzzzz"
bad "not a postgres URL"                           "https://db.$REF.supabase.co"
bad "localhost without test flag"                  "postgresql://postgres:pw@127.0.0.1:54322/postgres"
CLH_ALLOW_LOCAL_TEST_TARGET=1 ok "localhost with explicit test flag" "postgresql://postgres:pw@127.0.0.1:54322/postgres" local-test local
CLH_ALLOW_LOCAL_TEST_TARGET=1 bad "test flag does not admit remote hosts" "postgresql://postgres:pw@10.0.0.5:5432/postgres"
lok  "restore target 127.0.0.1 is local"           "postgresql://postgres:postgres@127.0.0.1:54322/postgres"
lok  "restore target localhost is local"           "postgresql://postgres:postgres@localhost:54322/postgres"
lbad "restore target pooler is not local"          "postgresql://postgres.$REF:pw@aws-0-eu-west-2.pooler.supabase.com:5432/postgres"
lbad "restore target with localhost only in password" "postgresql://postgres:x@127.0.0.1@db.$REF.supabase.co:5432/postgres"
lbad "restore target with host override"           "postgresql://postgres:pw@127.0.0.1:54322/postgres?host=db.$REF.supabase.co"
echo "$pass passed, $fail failed"
[[ $fail -eq 0 ]]
