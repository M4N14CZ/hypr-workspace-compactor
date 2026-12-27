#!/usr/bin/env bash
# Checks the gap detection logic against sample workspace lists. No Hyprland needed.
set -u
dir="$(cd "$(dirname "$0")/.." && pwd)"
jqf="$dir/bin/hypr-workspace-gap.jq"
fail=0
# check NAME ACTIVE_ID WORKSPACES_JSON EXPECTED
check() {
    local name="$1" act="$2" input="$3" want="$4" got
    got=$(jq -r --argjson act "$act" -f "$jqf" <<<"$input")
    if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name: want '$want' got '$got'"; fail=1; fi
}
check "gap at start"            0 '[{"id":2,"monitor":"a"},{"id":3,"monitor":"a"}]' "1 2"
check "gap in middle"           0 '[{"id":1,"monitor":"a"},{"id":3,"monitor":"a"},{"id":4,"monitor":"a"}]' "2 3"
check "gap before far id"       0 '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"},{"id":5,"monitor":"a"}]' "3 5"
check "no gap"                  0 '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"}]' ""
check "per-monitor gaps"        0 '[{"id":1,"monitor":"a"},{"id":3,"monitor":"b"}]' ""
check "ignores special"         0 '[{"id":-99,"monitor":"a"},{"id":1,"monitor":"a"}]' ""
check "active is never source"  5 '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"},{"id":5,"monitor":"a"}]' ""
check "skips active, fills other" 5 '[{"id":1,"monitor":"a"},{"id":3,"monitor":"a"},{"id":5,"monitor":"a"}]' "2 3"
exit $fail
