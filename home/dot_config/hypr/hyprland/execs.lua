local v = require("hyprland.vars")

hl.on("hyprland.start", function()
  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")

  hl.exec_cmd("noctalia --daemon")

  hl.exec_cmd("udiskie")

  hl.exec_cmd("trash-empty 30")

  hl.exec_cmd("hyprctl setcursor " .. v.cursorTheme .. " " .. tostring(v.cursorSize))
  hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme '" .. v.cursorTheme .. "'")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size " .. tostring(v.cursorSize))

  hl.exec_cmd("mpris-proxy")

  v.apply_persisted_state()
  hl.exec_cmd(v.get_config_path() .. "/scripts/watch-resume.sh")
end)

hl.on("config.reloaded", function()
  v.apply_persisted_state()
end)
