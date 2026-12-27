#!/usr/bin/env bash
# Checks the gap detection logic against sample workspace lists. No Hyprland needed.
set -u
dir="$(cd "$(dirname "$0")/.." && pwd)"
jqf="$dir/bin/hypr-workspace-gap.jq"
fail=0
# check NAME ACTIVE_JSON RECENT_JSON WORKSPACES_JSON EXPECTED
check() {
    local name="$1" active="$2" recent="$3" input="$4" want="$5" got
    got=$(jq -r --argjson active "$active" --argjson recent "$recent" -f "$jqf" <<<"$input")
    if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name: want '$want' got '$got'"; fail=1; fi
}
check "gap at start"                '[]' '[]' '[{"id":2,"monitor":"a"},{"id":3,"monitor":"a"}]' "1 2"
check "gap in middle"               '[]' '[]' '[{"id":1,"monitor":"a"},{"id":3,"monitor":"a"},{"id":4,"monitor":"a"}]' "2 3"
check "gap before far id"           '[]' '[]' '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"},{"id":5,"monitor":"a"}]' "3 5"
check "no gap"                      '[]' '[]' '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"}]' ""
check "per-monitor gaps"            '[]' '[]' '[{"id":1,"monitor":"a"},{"id":3,"monitor":"b"}]' ""
check "ignores special"             '[]' '[]' '[{"id":-99,"monitor":"a"},{"id":1,"monitor":"a"}]' ""
check "active is never source"      '[5]' '[]' '[{"id":1,"monitor":"a"},{"id":2,"monitor":"a"},{"id":5,"monitor":"a"}]' ""
check "skips active, fills other"   '[5]' '[]' '[{"id":1,"monitor":"a"},{"id":3,"monitor":"a"},{"id":5,"monitor":"a"}]' "2 3"
check "recent bottom gap is kept"   '[]' '[2]' '[{"id":2,"monitor":"a"},{"id":3,"monitor":"a"}]' ""
check "idle bottom gap is moved"    '[]' '[]' '[{"id":2,"monitor":"a"},{"id":3,"monitor":"a"}]' "1 2"
check "gap between moves at once"   '[]' '[1,4]' '[{"id":1,"monitor":"a"},{"id":4,"monitor":"a"}]' "2 4"
check "recent top gap between moves" '[1]' '[3]' '[{"id":1,"monitor":"a"},{"id":3,"monitor":"a"}]' "2 3"
exit $fail
