local compat = require("hyprland.window.compat")

local M = {}

local SPECIAL = "dolphin"
local SPECIAL_NAME = "special:" .. SPECIAL
local CLASS = "org.kde.dolphin"

local LAUNCH_CMD = "app2unit -t scope -- dolphin"
local LAUNCH_TIMEOUT = 8000

local MAIN_TITLE = "^(.* (—|–|-) Dolphin|Dolphin|/.*)$"
local DIALOG_MAX_SIZE = "(monitor_w*0.75) (monitor_h*0.8)"

local launching = false

local ALLOWED_CLASSES = {
  [CLASS] = true,
}

function M.allow(class)
  if class and class ~= "" then
    ALLOWED_CLASSES[class] = true
  end
end

local function dialog_rule(name, title, size)
  hl.window_rule({
    name = "dolphin-" .. name,
    match = { class = CLASS, title = title },
    float = true,
    center = true,
    size = size,
    suppress_event = "maximize fullscreen",
  })
end

hl.window_rule({
  name = "dolphin-scratchpad",
  workspace = SPECIAL_NAME,
  match = { class = CLASS },
  float = true,
  center = true,
  suppress_event = "maximize fullscreen",
})

hl.window_rule({
  name = "dolphin-scratchpad-main",
  match = { class = CLASS, title = MAIN_TITLE },
  float = true,
  center = true,
  size = "(monitor_w*0.65) (monitor_h*0.7)",
})

hl.window_rule({
  name = "dolphin-dialogs",
  match = { class = CLASS, title = "negative:" .. MAIN_TITLE },
  float = true,
  center = true,
  max_size = DIALOG_MAX_SIZE,
  suppress_event = "maximize fullscreen",
})

dialog_rule("pattern-input", "^(Select|Unselect)$", "500 260")
dialog_rule("rename-tab", "^Rename Tab$", "500 240")
dialog_rule("hide-item", "^Hide this (File|Folder)\\?$", "560 300")
dialog_rule("change-file-type", "^Change File Type$", "620 360")

dialog_rule("rename-item", "^Rename Item$", "540 300")
dialog_rule("rename-items", "^Rename Items$", "720 500")

dialog_rule("confirmation", "^Confirmation$", "620 380")
dialog_rule("delete-confirmation", "^(Delete Permanently|Move to Trash)$", "720 480")
dialog_rule(
  "admin-warning",
  "^(How to Administrate|Risks of Acting as an Administrator)$",
  "680 480"
)

dialog_rule(
  "file-conflict",
  "^(File Already Exists|Folder Already Exists|Already Exists as Folder)$",
  "860 640"
)

dialog_rule("properties", "^Properties for .*", "840 680")
dialog_rule("open-with", "^(Open With|Choose Application|Choose Application for .*)$", "800 600")
dialog_rule("new-file", "^(Create New .*|Create Symlink|Create link to URL)$", "660 480")
dialog_rule("new-file-error", "^Sorry$", "540 320")

dialog_rule("settings", "^Configure$", "1060 780")
dialog_rule("shortcuts", "^Configure Keyboard Shortcuts$", "900 700")
dialog_rule("view-display", "^View Display Style$", "740 600")
dialog_rule("view-progress", "^Applying View Properties$", "500 240")

dialog_rule("bookmarks", "^(Edit Bookmarks|Add Places Entry|Edit Places Entry)$", "760 580")
dialog_rule(
  "new-stuff",
  "^(Download New Services.*|Get Hot New Stuff.*|Download New .*)$",
  "900 700"
)

dialog_rule(
  "auth",
  "^(Server Authentication|Authentication Dialog|Retry Authentication|SSL)$",
  "680 440"
)
dialog_rule("ssl-info", "^KDE SSL Information$", "800 640")
dialog_rule(
  "permissions",
  "^(Advanced Permissions|Edit ACL Entry|Advanced Options for .*)$",
  "740 560"
)

dialog_rule(
  "progress",
  "^(Progress Dialog|Copying.*|Moving.*|Deleting.*|Renaming.*|Creating directory.*"
    .. "|Examining.*|Transferring.*|Mounting.*|Unmounting.*)$",
  "740 360"
)
dialog_rule("system-config", "^Updating System Configuration$", "500 220")

dialog_rule(
  "file-picker",
  "^(Open|Open File|Open Files|Open Folder|Open Folders|Select File|Select Files"
    .. "|Select Folder|Select Folders|Library)$",
  "900 700"
)

local function dolphin_windows()
  return hl.get_windows({ class = CLASS })
end

local function special_visible()
  local workspace = hl.get_active_special_workspace()
  return workspace ~= nil and workspace.name == SPECIAL_NAME
end

local function on_special(window)
  local workspace = window.workspace
  return workspace ~= nil and workspace.name == SPECIAL_NAME
end

local function reveal()
  if #dolphin_windows() == 0 then
    return
  end

  hl.dispatch(hl.dsp.focus({ workspace = SPECIAL_NAME }))
end

local function launch()
  if launching then
    return
  end

  launching = true
  hl.dispatch(hl.dsp.exec_cmd(LAUNCH_CMD))

  compat.after(LAUNCH_TIMEOUT, function()
    launching = false
  end)
end

function M.toggle()
  local windows = dolphin_windows()

  if #windows == 0 then
    launch()
    return
  end

  if special_visible() then
    hl.dispatch(hl.dsp.workspace.toggle_special(SPECIAL))
    return
  end

  for _, window in ipairs(windows) do
    if not on_special(window) then
      hl.dispatch(hl.dsp.window.move({
        workspace = SPECIAL_NAME,
        window = compat.address(window),
      }))
    end
  end

  hl.dispatch(hl.dsp.focus({ workspace = SPECIAL_NAME }))
end

local function eject_to_normal(window)
  if not on_special(window) then
    return
  end

  local target = hl.get_active_workspace()
  if not target or not target.id or target.id < 1 then
    return
  end

  local addr = compat.address(window)
  hl.dispatch(hl.dsp.window.move({
    workspace = tostring(target.id),
    window = addr,
  }))

  if special_visible() then
    hl.dispatch(hl.dsp.workspace.toggle_special(SPECIAL))
  end

  hl.dispatch(hl.dsp.focus({ window = addr }))
end

hl.on("window.open", function(window)
  if not window then
    return
  end

  if window.class == CLASS then
    launching = false

    compat.after(1, reveal)
    compat.after(250, reveal)
    return
  end

  if on_special(window) and not ALLOWED_CLASSES[window.class] then
    compat.after(1, function()
      eject_to_normal(window)
    end)
  end
end)

M.special = SPECIAL_NAME

o = o or {}
o.dolphin = M

return M
