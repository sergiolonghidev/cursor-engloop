#!/usr/bin/env bash
# Ask before irreversible / high-blast shell commands.
set -euo pipefail
input="$(cat)"
ENGLOOP_SHELL_INPUT="$input" python3 - <<'PY'
import json, os, re

raw = os.environ.get("ENGLOOP_SHELL_INPUT") or ""
try:
    data = json.loads(raw) if raw.strip() else {}
except json.JSONDecodeError:
    print(json.dumps({"permission": "allow"}))
    raise SystemExit(0)

cmd = data.get("command") or ""
reasons = []

force_push = bool(
    re.search(r"\bgit\b.*\bpush\b", cmd, re.I)
    and (
        re.search(r"(^|[\s])(-f|--force|--force-with-lease)([\s]|$)", cmd)
        or re.search(r"\spush\s+[^\n]*\s\+[A-Za-z0-9._/-]+", cmd)
    )
)
if force_push:
    reasons.append("Force-push detected. Confirm before rewriting remote history.")

if re.search(
    r"(^|[;&|\s])rm\b[^\n]*(-[^\s]*[rR]|--recursive).*( -[^\s]*f|--force)"
    r"|(^|[;&|\s])rm\b[^\n]*(-[^\s]*f|--force).*( -[^\s]*[rR]|--recursive)",
    cmd,
):
    reasons.append("Recursive delete (rm -rf). Confirm paths before continuing.")

if re.search(r"\bdrop\s+(database|table)\b", cmd, re.I) or re.search(
    r"\b(kubectl\s+delete|terraform\s+destroy)\b", cmd, re.I
):
    reasons.append("Destructive infra/data command. Confirm before continuing.")

if reasons:
    msg = " ".join(reasons)
    print(
        json.dumps(
            {
                "permission": "ask",
                "user_message": msg,
                "agent_message": msg
                + " Pause unless the user already approved irreversible work.",
            }
        )
    )
else:
    print(json.dumps({"permission": "allow"}))
PY
