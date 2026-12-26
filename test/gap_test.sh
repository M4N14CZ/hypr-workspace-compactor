#!/usr/bin/env bash
# Checks the gap detection logic against sample workspace lists. No Hyprland needed.
set -u
dir="$(cd "$(dirname "$0")/.." && pwd)"
jqf="$dir/bin/hypr-workspace-gap.jq"
fail=0
check() {
    local name="$1" input="$2" want="$3" got
    got=$(jq -r -f "$jqf" <<<"$input")
    if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name: want '$want' got '$got'"; fail=1; fi
}
check "gap at start"        '[{"id":2,"monitor":"a"},{"id":3,"monitor":"a"}]' "1 2"
check "gap in middle"      '[{"id":1,"monitor":"a"},{"id":3,"monitor":"a"},{"id":4,"monitor":"a"}]' "2 3"
check "gap before far id"  '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"},{"id":5,"monitor":"a"}]' "3 5"
check "no gap"             '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"}]' ""
check "per-monitor gaps"   '[{"id":1,"monitor":"a"},{"id":3,"monitor":"b"}]' ""
check "ignores special"    '[{"id":-99,"monitor":"a"},{"id":1,"monitor":"a"}]' ""
exit $fail
