-- Instant fullscreen switch: cycling from a fullscreen window to the next one
-- (ALT + TAB) hands fullscreen over at once.
--
-- Loaded by a dofile line in ~/.config/hypr/bindings.lua.
--
-- Left to Hyprland (misc:on_focus_under_fullscreen = 1, Omarchy's default),
-- the old window visibly shrinks to its tile and the new one grows out of its
-- tile; the app that left fullscreen is not told so, the one that took over is
-- told "maximized", and on a scrolling workspace fullscreen does not move at
-- all. This script does the switch itself: animations are off for the moment
-- of the switch and both windows get their fullscreen state set outright.

local M = {}

-- Keys that go to the next and to the previous window. Omarchy's defaults;
-- add your own keys here if you cycle windows with other ones.
M.next_keys = { "ALT + TAB" }
M.previous_keys = { "ALT + SHIFT + TAB" }

-- Animations stay off this long after a switch, in milliseconds: long enough
-- for the switch and anything that reacts to it to be laid out.
M.animations_off_ms = 120

local NONE = 0

local animations_off = 0 -- switches whose pause has not ended yet
local animations_before = nil

local function without_animations(action)
  if animations_off == 0 then
    animations_before = hl.get_config("animations.enabled")
  end
  if animations_before == false then
    action()
    return
  end

  animations_off = animations_off + 1
  hl.config({ animations = { enabled = false } })
  local ok, err = pcall(action)
  hl.timer(function()
    animations_off = animations_off - 1
    if animations_off == 0 then
      hl.config({ animations = { enabled = animations_before } })
    end
  end, { type = "oneshot", timeout = M.animations_off_ms })
  if not ok then
    error(err, 0)
  end
end

local function cycle(next)
  local from = hl.get_active_window()
  if not from or from.fullscreen == NONE then
    hl.dispatch(hl.dsp.window.cycle_next({ next = next }))
    return
  end

  -- Two states per window: the one Hyprland lays it out by and the one the
  -- app is told. Both move to the next window as they are.
  local internal, client = from.fullscreen, from.fullscreen_client
  without_animations(function()
    hl.dispatch(hl.dsp.window.cycle_next({ next = next }))
    local to = hl.get_active_window()
    if to and to.address ~= from.address then
      hl.dispatch(hl.dsp.window.fullscreen_state({ internal = NONE, client = NONE, window = from }))
      hl.dispatch(hl.dsp.window.fullscreen_state({ internal = internal, client = client, window = to }))
    end
  end)
end

function M.next()
  cycle(true)
end

function M.previous()
  cycle(false)
end

-- Reachable from outside: hyprctl dispatch 'o.instant_fullscreen_switch.next'.
-- The keybindings menu runs a binding through these expressions.
o.instant_fullscreen_switch = M
o.bind_expressions[M.next] = "o.instant_fullscreen_switch.next"
o.bind_expressions[M.previous] = "o.instant_fullscreen_switch.previous"

-- Same pairs as Omarchy's defaults, which these replace: forward raises the
-- window it lands on, backward lowers the one it leaves (they matter for
-- floating windows).
for _, keys in ipairs(M.next_keys) do
  hl.unbind(keys)
  o.bind(keys, "Focus on next window", M.next)
  o.bind(keys, "Reveal active window on top", hl.dsp.window.bring_to_top())
end
for _, keys in ipairs(M.previous_keys) do
  hl.unbind(keys)
  o.bind(keys, "Reveal active window on top", hl.dsp.window.alter_zorder({ mode = "bottom" }))
  o.bind(keys, "Focus on previous window", M.previous)
end

return M
