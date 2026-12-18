#!/bin/sh
set -eu
root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
export BAIDU_SKILL_CACHE="$tmp/cache with spaces" PANT_CONFIG_DIR="$tmp/config"
pan="$root/skills/baidu-netdisk/scripts/pan.sh"
sh -n "$pan"
# Ensure an installed copy in PATH cannot mask a bad cache in the tamper test.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
sh "$pan" install | grep -F v5.0.1
sh "$pan" install | grep -F v5.0.1
bin=$(find "$tmp" -type f -name pant | head -1)
test -n "$bin"
printf x >> "$bin"
if sh "$pan" install > "$tmp/report" 2>&1; then exit 1; fi
grep -F 'Invalid cached pant' "$tmp/report"
rm -f "$tmp/report" "$bin"
