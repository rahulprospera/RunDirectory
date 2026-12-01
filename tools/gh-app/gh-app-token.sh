#!/bin/bash
# gh-app-token.sh -- prints an installation token for the hpml-agents-ci GitHub App (valid 1h; cached, renewed at 50 min).
# Use: export GH_TOKEN=$(~/.config/hpml-gh-app/gh-app-token.sh)
set -euo pipefail
D=${HPML_GH_APP_DIR:-$HOME/.config/hpml-gh-app}; C=$D/token.cache
if [ -f "$C" ] && [ $(( $(date +%s) - $(python3 -I -c "import os,sys;print(int(os.path.getmtime(sys.argv[1])))" "$C") )) -lt 3000 ]; then cat "$C"; exit 0; fi
ID=$(python3 -I -c "import json,sys;print(json.load(open(sys.argv[1]))['id'])" "$D/app.json" 2>/dev/null || echo 6014727)
b64() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
now=$(date +%s); h=$(printf '{"alg":"RS256","typ":"JWT"}' | b64)
p=$(printf '{"iat":%d,"exp":%d,"iss":"%s"}' $((now-60)) $((now+540)) "$ID" | b64)
s=$(printf '%s.%s' "$h" "$p" | openssl dgst -sha256 -sign "$D/app.pem" -binary | b64); JWT="$h.$p.$s"
api() { curl -sf -H "Authorization: Bearer $JWT" -H "Accept: application/vnd.github+json" "$@"; }
INST=$(api https://api.github.com/app/installations | python3 -I -c "import json,sys;print(json.load(sys.stdin)[0]['id'])")
umask 077; api -X POST "https://api.github.com/app/installations/$INST/access_tokens" | python3 -I -c "import json,sys;print(json.load(sys.stdin)['token'])" > "$C.tmp"; mv "$C.tmp" "$C"; cat "$C"
