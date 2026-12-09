#!/bin/sh
# polaris-httpd refuses cross-origin writes (CSRF guard) but still serves non-browser
# clients and its own page. Builds the daemon natively (no device needed) and probes it.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d); trap 'kill "${pid:-0}" 2>/dev/null || true; rm -rf "$work"' EXIT
a="$here/container/astro"
python3 "$a/embed_webui.py" "$a/webui" "$work/webui.h" >/dev/null
cc -w -I"$work" -I"$a" -o "$work/httpd" "$a/polaris-httpd.c" "$a/polaris-astro.c" \
   "$a/polaris-link.c" "$a/polaris-prog.c" "$a/polaris-jog.c" -lm
port=$((20000 + $$ % 20000))
"$work/httpd" --port "$port" --lat 40 --lon -75 --no-discovery --astro "$work" \
   --site-conf "$work/site.conf" >/dev/null 2>&1 &
pid=$!
sleep 1
code() { curl -s -o /dev/null -w '%{http_code}' "$@" "http://127.0.0.1:$port/api/site"; }
fail=0
chk() { [ "$2" = "$3" ] && echo "PASS $1" || { echo "FAIL $1: got $2, want $3"; fail=1; }; }
chk "foreign-origin POST refused"  "$(code -X POST -H 'Origin: http://evil.example' -d 'lat=1&lon=1')" 403
chk "null-origin POST refused"     "$(code -X POST -H 'Origin: null' -d 'lat=1&lon=1')" 403
chk "same-origin POST allowed"     "$(code -X POST -H "Origin: http://127.0.0.1:$port" -d 'lat=1&lon=1')" 200
chk "no-Origin client allowed"     "$(code -X POST -d 'lat=1&lon=1')" 200
chk "foreign-origin GET still ok"  "$(code -H 'Origin: http://evil.example')" 200
exit $fail
