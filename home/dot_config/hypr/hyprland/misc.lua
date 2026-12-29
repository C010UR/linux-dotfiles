local c = require("hyprland.scheme")

hl.config({
  misc = {
    vrr = 2,

    disable_hyprland_logo = true,
    force_default_wallpaper = 0,

    allow_session_lock_restore = true,
    middle_click_paste = false,
    initial_workspace_tracking = 1,
    initial_workspace_token_timeout = 90,
    focus_on_activate = false,
    session_lock_xray = true,

    mouse_move_enables_dpms = true,
    key_press_enables_dpms = true,

    background_color = c.rgb(c.surfaceContainer),
  },

  debug = {
    error_position = 1,
  },

  render = {
    cm_auto_hdr = 0,
    send_content_type = false,
  },
})
