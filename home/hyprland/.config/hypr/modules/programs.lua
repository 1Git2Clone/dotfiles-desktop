local home = os.getenv("HOME") or "~"
-- The session's own first (NixOS keeps everything there), else the FHS ones.
local xdg_data_dirs = home
  .. "/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:"
  .. (os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share")

-- The default terminal: Super+Q, and floating on Ctrl+Alt+T.
local terminal = "ghostty"

return {
  terminal = terminal,
  -- Kitty and Ghostty both take --class=. Ghostty's must be a valid GTK
  -- application ID, which needs a dot. window_rules.lua floats this class.
  floating_terminal = terminal .. " --class=term.floating",
  -- Super+Return keeps kitty.
  terminal_alt = "kitty",
  file_manager = "nautilus -w",
  menu = "export XDG_DATA_DIRS=" .. xdg_data_dirs .. " && wofi --show drun",
  xdg_data_dirs = xdg_data_dirs,
  -- By name, because a rebuild restarts the shell with it too
  -- (home/apps/caelestia.nix), through `hyprctl eval`.
  -- Log the selected Qt Quick backend so the Vulkan trial is observable.
  shell = "QSG_RHI_BACKEND=vulkan QSG_INFO=1 QT_QPA_PLATFORMTHEME=hyprqt6engine XDG_DATA_DIRS="
    .. xdg_data_dirs
    .. " caelestia shell -d",
  cursor_theme = "Hutao-Cursor",
  cursor_size = 24,
}
