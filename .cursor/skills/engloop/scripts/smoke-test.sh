#!/usr/bin/env bash
# Smoke tests for gate scripts and risky-shell hook.
set -euo pipefail
SCRIPTS="$(cd "$(dirname "$0")" && pwd)"
HOOKS="$(cd "$SCRIPTS/../../../hooks" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export ENGLOOP_STATE_DIR="$TMP/engloop"
mkdir -p "$ENGLOOP_STATE_DIR"
STATE="$ENGLOOP_STATE_DIR/state.json"

"$SCRIPTS/status.sh" --set-playbook feature --set-goal "a" >/dev/null
"$SCRIPTS/record-gate.sh" security pass "ok" >/dev/null
"$SCRIPTS/record-gate.sh" quality pass "ok" >/dev/null
ready="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["readyToOpenPr"])')"
[[ "$ready" == "True" ]] || { echo "fail: readyToOpenPr after both pass"; exit 1; }

"$SCRIPTS/status.sh" --set-playbook feature --set-goal "b" >/dev/null
sec="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["gates"]["security"]["status"])')"
[[ "$sec" == "pending" ]] || { echo "fail: gates not reset on new goal"; exit 1; }
ready="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["readyToOpenPr"])')"
[[ "$ready" == "False" ]] || { echo "fail: readyToOpenPr not cleared"; exit 1; }

"$SCRIPTS/record-gate.sh" security fail "x" >/dev/null
ready="$(python3 -c 'import json;print(json.load(open("'"$STATE"'"))["readyToOpenPr"])')"
[[ "$ready" == "False" ]] || { echo "fail: ready false after security fail"; exit 1; }

ask="$(echo '{"command":"git push -f origin main"}' | "$HOOKS/risky-shell.sh")"
echo "$ask" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d.get("permission")=="ask", d'

allow="$(echo '{"command":"ls -la"}' | "$HOOKS/risky-shell.sh")"
echo "$allow" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d.get("permission")=="allow", d'

echo "smoke-test ok"
