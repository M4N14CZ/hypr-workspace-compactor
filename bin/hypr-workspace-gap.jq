# Input: array of workspaces from `hyprctl -j workspaces`.
# $active: [id] of the active workspace. It is never moved from.
# $recent: ids used within the idle window. A recently used workspace is kept
#          only when the gap it would fill is at the bottom of the monitor.
#          Gaps sitting between two workspaces always close at once.
# Output: "<gap_id> <source_id>" for the first gap on any monitor, or nothing.
[.[] | select(.id > 0)] as $all
| ($all | map(.id)) as $taken
| [ $all | group_by(.monitor)[] | sort_by(.id) | map(.id) ] as $per_mon
| first(
    $per_mon[] as $ids
    | reduce range(0; $ids | length) as $i (null;
        if . != null then .
        else $ids[$i] as $src
             | ((if $i == 0 then 0 else $ids[$i - 1] end) + 1) as $gap
             | ($i == 0) as $bottom
             | (($active | index($src)) != null or (($recent | index($src)) != null and $bottom)) as $keep
             | if $src != $gap and (($taken | index($gap)) == null) and ($keep | not)
               then {gap: $gap, src: $src} else null end
        end)
    | select(. != null)
    | "\(.gap) \(.src)"
  ) // empty
