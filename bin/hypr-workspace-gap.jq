# Input: array of workspaces from `hyprctl -j workspaces`.
# $act: id of the active workspace. It is never used as a source to move from.
# Output: "<gap_id> <source_id>" for the first gap on any monitor, or nothing.
[.[] | select(.id > 0)] as $all
| ($all | map(.id)) as $taken
| [ $all | group_by(.monitor)[] | sort_by(.id) | map(.id) ] as $per_mon
| first(
    $per_mon[] as $ids
    | reduce range(0; $ids | length) as $i (null;
        if . != null then .
        else ((if $i == 0 then 0 else $ids[$i - 1] end) + 1) as $gap
             | if $ids[$i] != $gap and $ids[$i] != $act and (($taken | index($gap)) == null)
               then {gap: $gap, src: $ids[$i]} else null end
        end)
    | select(. != null)
    | "\(.gap) \(.src)"
  ) // empty
