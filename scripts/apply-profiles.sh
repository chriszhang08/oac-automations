#!/usr/bin/env bash
# Saves every profiles/*.json to an agent server, then reports whether each one
# resolves (no dangling MCP server or secret references).
#
#   AGENT_SERVER_URL=http://127.0.0.1:8000 [SESSION_API_KEY=...] scripts/apply-profiles.sh
#
# SESSION_API_KEY is sent as X-Session-API-Key when set; a server started with
# no key accepts calls without it.
#
# Saving overwrites a profile of the same name, so this is safe to re-run.
set -euo pipefail
: "${AGENT_SERVER_URL:?set AGENT_SERVER_URL}"
auth=()
[ -n "${SESSION_API_KEY:-}" ] && auth=(-H "X-Session-API-Key: $SESSION_API_KEY")
cd "$(dirname "$0")/../profiles"
status=0
for f in *.json; do
  name="${f%.json}"
  code=$(curl -sS -o /dev/null -w '%{http_code}' -X POST \
    ${auth[@]+"${auth[@]}"} -H 'Content-Type: application/json' \
    --data @"$f" "$AGENT_SERVER_URL/api/agent-profiles/$name")
  case "$code" in 200|201) ;; *) echo "FAILED save $name: HTTP $code" >&2; status=1; continue ;; esac
  curl -sS -X POST ${auth[@]+"${auth[@]}"} -H 'Content-Type: application/json' \
    --data '{}' "$AGENT_SERVER_URL/api/agent-profiles/$name/materialize" |
    python3 -c '
import json, sys
n = sys.argv[1]
d = json.load(sys.stdin)
bad = d.get("dangling_mcp_server_refs") or []
if d.get("valid") is not True or bad:
    print("INVALID", n, "dangling MCP servers:", bad, file=sys.stderr)
    sys.exit(1)
print("ok", n, "mcp=%s" % d.get("resolved_mcp_config_keys"), "secrets=%s" % d.get("secret_refs"))
' "$name" || status=1
done
exit $status
