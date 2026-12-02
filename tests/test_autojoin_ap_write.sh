#!/bin/sh
# The AP config rewrite in polaris-autojoin.sh must never install an empty or interface-less
# file (it once left hostapd unable to start, with no way to reach the device). Runs the real
# guard functions, cut out of the script, against temp files. No device needed.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
LOG="$T/log"; HAPCONF="$T/hostapd.conf"
say() { echo "$*" >> "$LOG"; }
sed -n '/^# BEGIN ap-config-guard/,/^# END ap-config-guard/p' "$ROOT/container/astro/ondisk/polaris-autojoin.sh" > "$T/guard.sh"
[ -s "$T/guard.sh" ] || { echo "FAIL: guard block not found"; exit 1; }
. "$T/guard.sh"
fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (wanted '$3', got '$2')"; fail=1; fi; }

GOOD='interface=wlan0
ssid=polaris_test
channel=9
hw_mode=g'
printf '%s\n' "$GOOD" > "$HAPCONF"

ap_config_ok "$HAPCONF"; check "a normal config is usable" $? 0
: > "$T/empty"; ap_config_ok "$T/empty"; check "an empty file is not usable" $? 1
printf 'ssid=x\nchannel=1\n' > "$T/noif"; ap_config_ok "$T/noif"; check "a file without interface= is not usable" $? 1
ap_config_ok "$T/missing"; check "a missing file is not usable" $? 1

write_ap_channel 36 a; check "a normal rewrite succeeds" $? 0
check "the channel changed" "$(sed -n 's/^channel=//p' "$HAPCONF")" 36
check "the band changed" "$(sed -n 's/^hw_mode=//p' "$HAPCONF")" a
check "the interface line survived" "$(sed -n 's/^interface=//p' "$HAPCONF")" wlan0
[ ! -e "$HAPCONF.new" ]; check "no temp file left behind" $? 0

# A config that is already damaged: the rewrite yields nothing usable, and the live file stays as it was.
: > "$HAPCONF"
write_ap_channel 6 g; check "rewriting an empty config is refused" $? 1
check "the live file is still the same (empty) file, not replaced" "$(wc -c < "$HAPCONF" | tr -d ' ')" 0
[ ! -e "$HAPCONF.new" ]; check "no temp file left after a refusal" $? 0
grep -q 'refusing to install' "$LOG"; check "the refusal is logged" $? 0

# The write itself failing (unwritable directory) leaves the live file alone.
printf '%s\n' "$GOOD" > "$HAPCONF"
RO="$T/ro"; mkdir "$RO"; printf '%s\n' "$GOOD" > "$RO/hostapd.conf"; chmod 555 "$RO"
HAPCONF="$RO/hostapd.conf"
if [ "$(id -u)" != 0 ]; then
    write_ap_channel 11 g; check "a failed write is reported" $? 1
    check "the live file is untouched after a failed write" "$(sed -n 's/^channel=//p' "$HAPCONF")" 9
fi
chmod 755 "$RO"
exit $fail
