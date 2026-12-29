hl.config({
  general = {
    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
  },

  misc = {
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    close_special_on_empty = true,
  },

  cursor = {
    hide_on_key_press = true,
  },
})

hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")
end)
