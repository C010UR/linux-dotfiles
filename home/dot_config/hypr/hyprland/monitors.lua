local LAPTOP = "eDP-1"

local laptop_on = {
  output = LAPTOP,
  position = "0x0",
  scale = 1.25,
  disabled = false,
}

local laptop_off = {
  output = LAPTOP,
  disabled = true,
}

local external = {
  output = "desc:LG Electronics LG ULTRAFINE 508NTABKV160",
  mode = "3840x2160@60",
  position = "0x0",
  scale = 1.25,
  disabled = false,
}

local function external_enabled()
  for _, mon in ipairs(hl.get_monitors()) do
    local name = mon.name or ""
    if name ~= LAPTOP and name ~= "FALLBACK" and not name:match("^HEADLESS") then
      return true
    end
  end
  return false
end

local function laptop_enabled()
  for _, mon in ipairs(hl.get_monitors({ all = true })) do
    if mon.name == LAPTOP then
      return mon.enabled
    end
  end
  return false
end

local function laptop_current_mode()
  for _, mon in ipairs(hl.get_monitors({ all = true })) do
    if mon.name == LAPTOP then
      local width, height, hz = mon.width, mon.height, mon.refresh_rate
      if width and height and hz and width > 0 and height > 0 and hz > 0 then
        return string.format("%dx%d@%d", width, height, math.floor(hz + 0.5))
      end
    end
  end
  return nil
end

local function reconcile()
  if external_enabled() then
    if laptop_enabled() then
      hl.monitor(laptop_off)
    end
  elseif not laptop_enabled() then
    hl.monitor(laptop_on)
  end
end

hl.monitor({
  output = LAPTOP,
  position = "0x0",
  scale = 1.25,
  disabled = external_enabled(),
  mode = laptop_current_mode(),
})
hl.monitor(external)

local pending = false
local function reconcile_soon()
  if pending then
    return
  end
  pending = true
  local timer = hl.timer(function()
    pending = false
    reconcile()
  end, { timeout = 1200, type = "oneshot" })
  timer:set_enabled(true)
end

hl.on("hyprland.start", reconcile_soon)
hl.on("config.reloaded", reconcile_soon)
hl.on("monitor.added", reconcile_soon)
hl.on("monitor.removed", reconcile_soon)
hl.on("monitor.layout_changed", reconcile_soon)

return { reconcile = reconcile }
