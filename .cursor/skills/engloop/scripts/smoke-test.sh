#!/usr/bin/env bash
# Smoke tests for gate scripts and risky-shell hook.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
SCRIPTS="$ROOT/.cursor/skills/engloop/scripts"
HOOKS="$ROOT/.cursor/hooks"
STATE="$ROOT/.cursor/engloop/state.json"
rm -f "$STATE"

"$SCRIPTS/status.sh" --set-playbook feature --set-goal "a" >/dev/null
"$SCRIPTS/record-gate.sh" security pass "ok" >/dev/null
"$SCRIPTS/record-gate.sh" quality pass "ok" >/dev/null
ready="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["readyToOpenPr"])')"
[[ "$ready" == "True" ]] || { echo "fail: readyToOpenPr after both pass"; exit 1; }

# New goal must reset gates
"$SCRIPTS/status.sh" --set-playbook feature --set-goal "b" >/dev/null
sec="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["gates"]["security"]["status"])')"
[[ "$sec" == "pending" ]] || { echo "fail: gates not reset on new goal"; exit 1; }
ready="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["readyToOpenPr"])')"
[[ "$ready" == "False" ]] || { echo "fail: readyToOpenPr not cleared"; exit 1; }

# record-gate updates readyToOpenPr on disk
"$SCRIPTS/record-gate.sh" security fail "x" >/dev/null
ready="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["readyToOpenPr"])')"
[[ "$ready" == "False" ]] || { echo "fail: ready false after security fail"; exit 1; }

ask="$(echo '{"command":"git push -f origin main"}' | "$HOOKS/risky-shell.sh")"
echo "$ask" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d.get("permission")=="ask", d'

allow="$(echo '{"command":"ls -la"}' | "$HOOKS/risky-shell.sh")"
echo "$allow" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d.get("permission")=="allow", d'

rm -f "$STATE"
echo "smoke-test ok"
