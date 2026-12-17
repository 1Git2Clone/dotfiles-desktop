local M = {}

function M.setup(programs)
  -- programs.lua owns these; autostart.lua's setcursor reads the same two, so
  -- a theme swap is one edit there rather than five literals across two files.
  hl.env("XCURSOR_THEME", programs.cursor_theme)
  hl.env("XCURSOR_SIZE", tostring(programs.cursor_size))
  hl.env("HYPRCURSOR_THEME", programs.cursor_theme)
  hl.env("HYPRCURSOR_SIZE", tostring(programs.cursor_size))

  hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
  hl.env("QT_QPA_PLATFORM", "wayland")
  -- caelestia writes ~/.config/qtengine on every scheme switch; NixOS set
  -- this system-wide, here only the Hyprland session does (qtengine, AUR).
  hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
  hl.env("SDL_VIDEODRIVER", "wayland")
  hl.env("CLUTTER_BACKEND", "wayland")
  hl.env("MOZ_ENABLE_WAYLAND", "1")
  hl.env("NIXOS_OZONE_WL", "1")
  hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
  hl.env("QT_STYLE_OVERRIDE", "adwaita")
  hl.env("XDG_DATA_DIRS", programs.xdg_data_dirs)

  -- The session starts without ~/.local/bin, where the binds' scripts live
  -- (autoclicker.sh, screenshot-ocr). Guarded: a reload re-runs this.
  local bin = os.getenv("HOME") .. "/.local/bin"
  local path = os.getenv("PATH") or ""
  if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then
    hl.env("PATH", bin .. ":" .. path)
  end
end

return M
