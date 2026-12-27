# hypr-workspace-compactor

Keeps Hyprland's numbered workspaces contiguous. When a workspace empties, every
higher-numbered workspace shifts down to fill the gap, so you never sit on
workspace 4 with 1 to 3 missing.

Before:  `[2] [3] [4]`, workspace 2 becomes empty
After:   `[2] [3]`, the old 3 and 4 slide down

## How it works

1. Listens on Hyprland's event socket (`socket2`) for `destroyworkspace` events.
2. On each event, finds the first gap in the numbered workspaces per monitor.
3. Moves the windows from the next workspace above the gap down into it, silently.
4. Repeats until there are no gaps. If you were looking at the moved workspace, focus follows it.

It also runs one pass at startup, so a gap that existed before launch is closed.

## Idle rule

A workspace is only moved down if it has been idle for at least 10 minutes.
This applies to gaps at the bottom of a monitor. Gaps sitting between two
workspaces close at once. The active workspace is never moved. Set
`HYPR_COMPACT_IDLE_SECONDS` to change the window. Workspaces that exist at
login count as just used, so a fresh login does not reshuffle them.

## Requirements

- Hyprland with the Lua config (`hl.dsp.window.move` dispatch syntax). The
  dispatch strings in `bin/hypr-compact-workspaces` use that form. For the
  legacy hyprlang config, change the two `hyprctl dispatch` lines to
  `movetoworkspacesilent` and `workspace`.
- `jq`, `socat`, `flock` (util-linux)

## Install

```sh
git clone https://github.com/M4N14CZ/hypr-workspace-compactor
cd hypr-workspace-compactor
./install.sh
```

Then start it at login. With the Lua config:

```lua
hl.exec_cmd("sh -c 'exec $HOME/.local/bin/hypr-compact-workspaces'")
```

Or with hyprlang:

```
exec-once = ~/.local/bin/hypr-compact-workspaces
```

## Logs

Activity is logged to `${XDG_STATE_HOME:-~/.local/state}/hypr-compact-workspaces.log`.

## Tests

```sh
./test/gap_test.sh
```

The tests cover the gap detection logic only. They do not need a running Hyprland.

## Limitations

- Only numbered workspaces are compacted. Named and special workspaces are left alone.
- Windows are moved, not the workspace itself, so per-workspace settings do not travel with them.

## License

MIT, see [LICENSE](LICENSE).
