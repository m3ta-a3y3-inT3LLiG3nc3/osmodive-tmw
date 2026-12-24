#!/bin/zsh
# Read-only MetaOS wiring and health diagnostic for OsmoDive (osmodive-tmw).
# Prints status lines without exposing secrets or API keys. Exits non-zero if critical checks fail.
set -u

FAILURES=0

pass() { printf "PASS  %-28s %s\n" "$1" "$2"; }
warn() { printf "WARN  %-28s %s\n" "$1" "$2"; }
fail() { printf "FAIL  %-28s %s\n" "$1" "$2"; FAILURES=$((FAILURES + 1)); }

echo "=== OsmoDive MetaOS Status Check ==="

# 1. MetaOS preflight
PREFLIGHT_OUT=$(/opt/homebrew/bin/python3 -B "$HOME/.m3ta-os/preflight/metaos_preflight.py" audit --app antigravity 2>&1)
PREFLIGHT_RC=$?
if [ "$PREFLIGHT_RC" -eq 0 ] && echo "$PREFLIGHT_OUT" | grep -q "OVERALL PASS"; then
  pass "metaos-preflight" "OVERALL PASS (antigravity)"
else
  fail "metaos-preflight" "exit=$PREFLIGHT_RC"
fi

# 2. Loopback services
check_http() {
  local name="$1" url="$2" accept="${3:-200}"
  local code
  code=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 3 "$url" 2>/dev/null || echo "000")
  if [[ "$code" == $~accept ]]; then
    pass "$name" "HTTP $code ($url)"
  else
    fail "$name" "HTTP $code ($url)"
  fi
}

check_http "omlx-server" "http://127.0.0.1:8000/v1/models" "200"
check_http "qu3bii-brain" "http://127.0.0.1:9700/health" "200"
check_http "qbas" "http://127.0.0.1:8765/health" "200"
check_http "openfuse-inbox" "http://127.0.0.1:8797/approvals-inbox" "(200|301|302|307|308)"

# 3. Installed app, Parakeet MLX, safe defaults (no AI key/address values printed)
if [ -d "/Applications/OsmoDive.app" ]; then
  APP_VER=$(defaults read /Applications/OsmoDive.app/Contents/Info CFBundleShortVersionString 2>/dev/null || echo "unknown")
  if codesign --verify --strict /Applications/OsmoDive.app >/dev/null 2>&1; then
    SIGN="codesign ok"
  else
    SIGN="codesign WARN"
  fi
  PID=$(pgrep -f '^/Applications/OsmoDive\.app/Contents/MacOS/Dive' | head -n 1 || true)
  if [ -n "$PID" ]; then
    pass "osmodive-app" "v$APP_VER ($SIGN, pid=$PID)"
  else
    warn "osmodive-app" "v$APP_VER ($SIGN, not running)"
  fi
else
  warn "osmodive-app" "not installed at /Applications/OsmoDive.app"
fi

if [ -x "$HOME/Library/Application Support/Dive/speech/bin/python" ]; then
  pass "parakeet-mlx" "venv python present"
else
  warn "parakeet-mlx" "not installed at ~/Library/Application Support/Dive/speech"
fi

ANALYTICS_VAL=$(defaults read local.skydive-lab.dive analytics 2>/dev/null || echo "unset")
ASKS_VAL=$(defaults read local.skydive-lab.dive asks 2>/dev/null || echo "unset")
if [ "$ANALYTICS_VAL" = "0" ] || [ "$ANALYTICS_VAL" = "unset" ]; then
  pass "pref-analytics" "analytics=$ANALYTICS_VAL"
else
  warn "pref-analytics" "analytics=$ANALYTICS_VAL (expected 0)"
fi
if [ "$ASKS_VAL" = "1" ]; then
  pass "pref-asks" "asks=$ASKS_VAL"
else
  warn "pref-asks" "asks=$ASKS_VAL (expected 1)"
fi

# 4. MetaOS wiring
if python3 -c 'import json,sys,os; d=json.load(open(os.path.expanduser("~/.m3ta-os/registry/agents.v2.json"))); sys.exit(0 if "osmodive" in d.get("runtimes",{}) else 1)' 2>/dev/null; then
  pass "registry-agents-v2" "runtimes.osmodive registered"
else
  fail "registry-agents-v2" "runtimes.osmodive missing"
fi

if [ -f "$HOME/M3TA-Vault/10-Projects/osmodive/CONTEXT.md" ]; then
  pass "vault-context" "10-Projects/osmodive/CONTEXT.md present"
else
  fail "vault-context" "10-Projects/osmodive/CONTEXT.md missing"
fi

if [ -f "$HOME/.agents/skills/osmodive-gesture-driver/SKILL.md" ]; then
  pass "skill-gesture-driver" "SKILL.md present"
else
  fail "skill-gesture-driver" "SKILL.md missing"
fi

echo "=== Summary: $FAILURES failure(s) ==="
exit "$FAILURES"
