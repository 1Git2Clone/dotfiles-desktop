-- The terminals' opacity is style.json's (templates/hypr-colours.lua); the
-- literal is the fallback for when that file is not rendered yet.
local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
local ok, style = pcall(dofile, state .. "/term-colors/hypr-colours.lua")
local terminal_opacity = ok and style.terminal_opacity or "0.95 override 0.9 override"

hl.window_rule({ name = "centerfloat-float", match = { tag = "centerfloat" }, float = true })
hl.window_rule({ name = "centerfloat-center", match = { tag = "centerfloat" }, center = true })
hl.window_rule({
  name = "centerfloat-size",
  match = { tag = "centerfloat" },
  size = { "monitor_w*0.6", "monitor_h*0.6" },
})

hl.window_rule({
  name = "tag-centerfloat-files",
  match = { class = [[^(Thunar|org\.gnome\.Nautilus)$]] },
  tag = "+centerfloat",
})
hl.window_rule({
  name = "tag-centerfloat-floorp-save",
  match = { class = "^(floorp)$", title = "^[Ss]ave.+" },
  tag = "+centerfloat",
})
hl.window_rule({
  name = "tag-centerfloat-discord-portal",
  match = { class = "^(xdg-desktop-portal-gtk)$", title = [[^blob:https://discord\.com/.+]] },
  tag = "+centerfloat",
})
hl.window_rule({
  name = "tag-centerfloat-open-files",
  match = { class = "^(xdg-desktop-portal-gtk)$", title = "Open Files" },
  tag = "+centerfloat",
})
hl.window_rule({
  name = "tag-centerfloat-fcitx5",
  match = { class = "^(org.fcitx.fcitx5-config-qt)$" },
  tag = "+centerfloat",
})

hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
  name = "hide-proton-empty-title-splash",
  -- xwayland pins this to Wine/Proton: GTK's untitled modals (the portal's
  -- "replace this file?") are native Wayland, and hiding one hangs the save.
  -- Steam's own menus start untitled too; its games are steam_app_<id>.
  match = { initial_title = "^$", float = true, xwayland = true, class = "negative:^steam$" },
  workspace = "special:hiddenwindows silent",
  no_focus = true,
  no_anim = true,
  opacity = "0",
})
hl.window_rule({
  name = "fix-xwayland-drags",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = true,
})

hl.window_rule({
  name = "vesktop-rules",
  match = { class = "^([Vv]esktop)$" },
  float = true,
  center = true,
  size = { "monitor_w*0.8", "monitor_h*0.8" },
})

hl.window_rule({
  name = "pavucontrol-rules",
  -- GTK4's pavucontrol (6.x) uses its app ID as the class, not "pavucontrol".
  match = { class = [[^(org\.pulseaudio\.pavucontrol)$]] },
  float = true,
  center = true,
  size = { "monitor_w*0.75", "monitor_h*0.75" },
})

hl.window_rule({
  name = "showmethekey-overlay",
  -- A plain GTK window, not a layer surface, so it overlays only by rule.
  match = { class = [[^(one\.alynx\.showmethekey)$]], title = "^(Floating Window - Show Me The Key)$" },
  float = true,
  pin = true,
  no_initial_focus = true,
  move = { "1500", "20" },
})

hl.window_rule({
  name = "terminal",
  match = { class = [[^([Kk]itty|com\.mitchellh\.ghostty)$]] },
  -- Focused, then unfocused. override: absolute, not times active_opacity.
  opacity = terminal_opacity,
  -- The wallpaper through a terminal stays sharp.
  no_blur = true,
})

hl.window_rule({
  name = "browser",
  match = { class = [[^(floorp|firefox|zen|zen-beta|app\.zen_browser\.zen|google-chrome)$]] },
  -- override: a bare 1 multiplies active_opacity/inactive_opacity instead.
  opacity = "1 override 1 override",
})

hl.window_rule({
  name = "roblox-studio",
  -- explorer.exe is Wine's virtual desktop, used to log in (Vinegar's virtual_desktop).
  match = { class = [[^(robloxstudiobeta\.exe|explorer\.exe)$]] },
  opacity = "1 override 1 override",
})

hl.window_rule({
  name = "floating-terminal",
  match = { class = [[^(term\.floating)$]] },
  float = true,
  center = true,
  size = { "monitor_w*0.7", "monitor_h*0.7" },
  opacity = terminal_opacity,
  no_blur = true,
})

hl.window_rule({
  name = "fullscreen",
  match = { fullscreen = true },
  opacity = "1 override",
})
