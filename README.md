# omarchy-instant-fullscreen-switch

Cycling from a fullscreen window to the next one (Alt + Tab) hands fullscreen
over at once in Omarchy.

- Without it, the fullscreen window visibly shrinks to its tile and the next
  one grows out of its tile on every switch.
- Without it, the app that left fullscreen is not told so, and the one that
  took over is told it is maximized, so it keeps its toolbars.
- Without it, on a scrolling workspace fullscreen does not move to the next
  window at all.
- Works on tiled, scrolling and floating workspaces, forward and backward.
- Needs Omarchy with the Lua Hyprland config. Made and tested on Hyprland
  0.56.2.

## Install

```bash
git clone https://github.com/praxis-dev/omarchy-instant-fullscreen-switch ~/.local/share/omarchy-instant-fullscreen-switch
```

Add this line to `~/.config/hypr/bindings.lua`:

```lua
dofile(os.getenv("HOME") .. "/.local/share/omarchy-instant-fullscreen-switch/instant-fullscreen-switch.lua")
```

Then apply and check:

```bash
hyprctl reload && hyprctl configerrors
```

## Uninstall

Remove the line and run `hyprctl reload`.

## Settings

At the top of `instant-fullscreen-switch.lua`:

- `M.next_keys`, `M.previous_keys`: the keys that go to the next and to the
  previous window. Omarchy's defaults, Alt + Tab and Alt + Shift + Tab.
- `M.animations_off_ms`: how long animations stay off after a switch, in
  milliseconds.

To cycle with other keys, add them to the lists, or bind the functions
yourself after the `dofile` line:

```lua
o.bind("SUPER + D", "Focus on next window", o.instant_fullscreen_switch.next)
o.bind("SUPER + E", "Focus on previous window", o.instant_fullscreen_switch.previous)
```

## How it works

Omarchy sets `misc:on_focus_under_fullscreen = 1`: when focus moves to a
window under a fullscreen one, Hyprland takes fullscreen from the old window
and gives it to the new one, as two animated layout changes.

The script replaces the cycle keys with a function. From a fullscreen window
it turns animations off, moves the focus, sets the old window to "not
fullscreen" and the new one to the state the old one had, and turns animations
back on 120 ms later. From a window that is not fullscreen it only moves the
focus, as before.

Hyprland keeps two fullscreen states per window: the one it lays the window
out by and the one it tells the app. Both are carried over, so a window held
below the bar by
[omarchy-bar-always-visible](https://github.com/praxis-dev/omarchy-bar-always-visible)
hands over the same way.

Moving focus with the arrow keys or the mouse still goes through Hyprland's
own takeover.

## License

MIT
