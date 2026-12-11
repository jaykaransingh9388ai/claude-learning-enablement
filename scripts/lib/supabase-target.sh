# shellcheck shell=bash
# Claude Learning Hub: shared helpers for identifying which database a connection string points at.
# Sourced by scripts/supabase-backup.sh and scripts/supabase-restore-verify.sh. Tested by
# scripts/tests/test-supabase-target.sh.
#
# A Supabase project reference is exactly 20 lowercase letters (for example the production
# project's). The reference is taken ONLY from the part of the connection string that decides
# which project you reach:
#   direct connection:  postgresql://postgres:<pw>@db.<ref>.supabase.co:5432/postgres   -> host
#   session pooler:     postgresql://postgres.<ref>:<pw>@aws-<n>-<region>.pooler.supabase.com:5432/postgres -> user name
# Anything else (transaction pooler port 6543, IP addresses, custom domains, other databases,
# a reference that is not exactly 20 lowercase letters) is rejected: the scripts fail closed.

clh_err() { printf 'ERROR: %s\n' "$*" >&2; }

# clh_valid_ref REF -> 0 if REF is exactly 20 lowercase letters
clh_valid_ref() { [[ "$1" =~ ^[a-z]{20}$ ]]; }

# clh_parse_url URL
# On success sets CLH_KIND (direct|session-pooler|local), CLH_REF, CLH_USER, CLH_HOST, CLH_PORT, CLH_DB.
# The password is never stored or printed. On failure prints the reason and returns 1.
clh_parse_url() {
  local url="$1" rest userinfo hostpart hostport path query
  CLH_KIND="" CLH_REF="" CLH_USER="" CLH_HOST="" CLH_PORT="" CLH_DB=""
  if [[ ! "$url" =~ ^postgres(ql)?:// ]]; then clh_err "not a postgres:// or postgresql:// connection string"; return 1; fi
  rest="${url#*://}"
  if [[ "$rest" != *@* ]]; then clh_err "connection string has no user@host part"; return 1; fi
  userinfo="${rest%@*}"            # everything before the LAST @ (a password may contain @)
  hostpart="${rest##*@}"           # everything after the last @
  CLH_USER="${userinfo%%:*}"
  if [[ "$hostpart" == */* ]]; then hostport="${hostpart%%/*}"; path="${hostpart#*/}"; else hostport="$hostpart"; path=""; fi
  query=""; [[ "$path" == *\?* ]] && query="${path#*\?}"
  CLH_DB="${path%%\?*}"
  if [[ "$hostport" == \[* ]]; then clh_err "IPv6 literal hosts are not accepted"; return 1; fi
  CLH_HOST="${hostport%%:*}"
  if [[ "$hostport" == *:* ]]; then CLH_PORT="${hostport#*:}"; else CLH_PORT=5432; fi
  CLH_HOST="${CLH_HOST,,}"
  if [[ ! "$CLH_PORT" =~ ^[0-9]+$ ]]; then clh_err "port is not a number"; return 1; fi
  if [[ "$CLH_DB" != "postgres" ]]; then clh_err "database must be 'postgres' (got '${CLH_DB:-none}')"; return 1; fi
  if [[ "$query" == *host=* || "$query" == *hostaddr=* || "$query" == *user=* || "$query" == *port=* || "$query" == *dbname=* || "$query" == *service=* ]]; then
    clh_err "connection parameters that override host, user, port, database or service are not accepted"; return 1
  fi

  if [[ "$CLH_HOST" =~ ^db\.([a-z0-9]+)\.supabase\.co$ ]]; then
    CLH_KIND="direct"; CLH_REF="${BASH_REMATCH[1]}"
    if [[ "$CLH_USER" != "postgres" ]]; then clh_err "direct connections must use user 'postgres' (got '$CLH_USER')"; return 1; fi
  elif [[ "$CLH_HOST" =~ ^aws-[0-9]+-[a-z0-9-]+\.pooler\.supabase\.com$ ]]; then
    CLH_KIND="session-pooler"
    if [[ ! "$CLH_USER" =~ ^postgres\.([a-z0-9]+)$ ]]; then clh_err "pooler connections must use user 'postgres.<project-ref>' (got '$CLH_USER')"; return 1; fi
    CLH_REF="${BASH_REMATCH[1]}"
  elif [[ "${CLH_ALLOW_LOCAL_TEST_TARGET:-0}" == "1" && ( "$CLH_HOST" == "127.0.0.1" || "$CLH_HOST" == "localhost" ) ]]; then
    CLH_KIND="local"; CLH_REF="local-test"; return 0
  else
    clh_err "unrecognised host '$CLH_HOST': only db.<ref>.supabase.co and aws-N-<region>.pooler.supabase.com are accepted"; return 1
  fi

  if ! clh_valid_ref "$CLH_REF"; then clh_err "project reference in the connection string is not exactly 20 lowercase letters"; return 1; fi
  if [[ "$CLH_PORT" == "6543" ]]; then clh_err "port 6543 is the transaction pooler; pg_dump needs the session pooler or direct connection (5432)"; return 1; fi
  if [[ "$CLH_PORT" != "5432" ]]; then clh_err "port must be 5432 (got $CLH_PORT)"; return 1; fi
  return 0
}

# clh_is_local_url URL -> 0 only for postgres URLs whose host is 127.0.0.1 or localhost (restore targets)
clh_is_local_url() {
  local rest hostpart host
  [[ "$1" =~ ^postgres(ql)?:// ]] || return 1
  rest="${1#*://}"; [[ "$rest" == *@* ]] || return 1
  hostpart="${rest##*@}"; host="${hostpart%%/*}"; host="${host%%:*}"; host="${host,,}"
  [[ "$1" == *\?*host=* || "$1" == *\?*hostaddr=* ]] && return 1
  [[ "$host" == "127.0.0.1" || "$host" == "localhost" ]]
}
