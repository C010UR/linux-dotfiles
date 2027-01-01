local compat = require("hyprland.window.compat")

local M = {}
local gaps_saved = nil
local aspect_on = false

hl.window_rule({
  name = "hypr-transparent",
  opacity = "0.97 0.94",
  match = { tag = "hypr-transparent" },
})

local function active()
  return hl.get_active_window()
end

function M.toggle_transparency()
  local window = active()
  if not window then
    return
  end

  local on = false
  for _, tag in ipairs(window.tags or {}) do
    if tag == "hypr-transparent" then
      on = true
    end
  end

  hl.dispatch(hl.dsp.window.tag({
    tag = (on and "-" or "+") .. "hypr-transparent",
    window = compat.address(window),
  }))
end

local function read_gaps(option, fallback)
  local value = hl.get_config(option)

  if type(value) == "table" then
    return {
      top = value.top or fallback.top,
      right = value.right or fallback.right,
      bottom = value.bottom or fallback.bottom,
      left = value.left or fallback.left,
    }
  end

  if type(value) == "number" then
    return { top = value, right = value, bottom = value, left = value }
  end

  return fallback
end

local function read_int(option, fallback)
  local value = hl.get_config(option)
  return type(value) == "number" and value or fallback
end

function M.toggle_gaps()
  local gaps_in = read_gaps("general.gaps_in", { top = 2, right = 2, bottom = 2, left = 2 })
  local gaps_out = read_gaps("general.gaps_out", { top = 5, right = 5, bottom = 5, left = 7 })
  local border = read_int("general.border_size", 2)

  if gaps_in.top + gaps_out.top + border > 0 then
    gaps_saved = { gaps_in = gaps_in, gaps_out = gaps_out, border = border }
    hl.config({ general = { gaps_in = 0, gaps_out = 0, border_size = 0 } })
  else
    local saved = gaps_saved or {
      gaps_in = { top = 2, right = 2, bottom = 2, left = 2 },
      gaps_out = { top = 5, right = 5, bottom = 5, left = 7 },
      border = 2,
    }
    hl.config({
      general = {
        gaps_in = saved.gaps_in.top,
        gaps_out = saved.gaps_out,
        border_size = saved.border,
      },
    })
  end
end

function M.toggle_aspect()
  aspect_on = not aspect_on
  hl.config({
    layout = {
      single_window_aspect_ratio = aspect_on and { 1, 1 } or { 0, 0 },
    },
  })
end

function M.pop_window(width, height)
  local window = active()
  if not window then
    return
  end

  local addr = compat.address(window)

  if window.pinned then
    hl.dispatch(hl.dsp.window.pin({ window = addr }))
    hl.dispatch(hl.dsp.window.float({ window = addr, action = "off" }))
    hl.dispatch(hl.dsp.window.tag({ window = addr, tag = "-pop" }))
  else
    if not window.floating then
      hl.dispatch(hl.dsp.window.float({ window = addr, action = "on" }))
    end
    hl.dispatch(hl.dsp.window.resize({
      window = addr,
      x = width or 1300,
      y = height or 900,
      relative = false,
    }))
    hl.dispatch(hl.dsp.window.center({ window = addr }))
    hl.dispatch(hl.dsp.window.pin({ window = addr }))
    hl.dispatch(hl.dsp.window.alter_zorder({ window = addr, mode = "top" }))
    hl.dispatch(hl.dsp.window.tag({ window = addr, tag = "+pop" }))
  end
end

hl.on("window.move_to_workspace", function(window)
  if not window then
    return
  end

  local popped = false
  for _, tag in ipairs(window.tags or {}) do
    if tag == "pop" then
      popped = true
    end
  end

  if not popped then
    return
  end

  compat.after(1, function()
    hl.dispatch(hl.dsp.window.center({ window = compat.address(window) }))
  end)
end)

o = o or {}
o.window_tools = M

return M
