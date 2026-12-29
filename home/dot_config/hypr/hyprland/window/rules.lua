hl.window_rule({
  name = "suppress-maximize",
  suppress_event = "maximize",
  match = { class = ".*" },
})

hl.window_rule({
  name = "chromium-browser-tag",
  tag = "+chromium-browser",
  match = { class = "((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium)" },
})
hl.window_rule({
  name = "chromium-browser-tile",
  tile = true,
  match = { tag = "chromium-browser" },
})
hl.window_rule({
  name = "firefox-browser-tag",
  tag = "+firefox-browser",
  match = { class = "([fF]irefox|zen|librewolf)" },
})
hl.window_rule({
  name = "firefox-browser-tile",
  tile = true,
  match = { tag = "firefox-browser" },
})

hl.window_rule({
  name = "browser-video-detag",
  tag = "-chromium-browser",
  match = { class = "^.+-youtube\\.com__.*$|^.+-app\\.zoom\\.us__wc_home.*$|^.+-meet\\.google\\.com__.*$" },
})
hl.window_rule({
  name = "browser-pip-detag",
  tag = "-chromium-browser",
  match = { title = "Picture(-| )in(-| )[Pp]icture" },
})
hl.window_rule({
  name = "browser-share-detag",
  tag = "-chromium-browser",
  match = { title = ".*is sharing your screen.*" },
})

hl.window_rule({
  name = "noidle-tag",
  idle_inhibit = "always",
  match = { tag = "noidle" },
})
