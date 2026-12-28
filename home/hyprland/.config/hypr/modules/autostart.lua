local M = {}

function M.setup(programs)
  hl.on("hyprland.start", function()
    -- xdg-desktop-portal has Requisite=graphical-session.target, which refuses
    -- to start rather than pulling the target in. NixOS skips starting it for
    -- us because XDG_CURRENT_DESKTOP names Hyprland, whose sessions normally
    -- do it themselves under uwsm. Without this there is no ScreenCast portal
    -- and screen sharing silently does nothing.
    hl.exec_cmd(
      "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
        .. " && systemctl --user start nixos-fake-graphical-session.target"
    )

    -- A tmux server outlives Hyprland restarts and keeps the dead instance's
    -- signature, so its hooks' hyprctl calls (shell-notify dismiss) all fail.
    hl.exec_cmd('tmux set-environment -g HYPRLAND_INSTANCE_SIGNATURE "$HYPRLAND_INSTANCE_SIGNATURE"')

    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    -- A Wayland copy lives in the app it came from; this takes it over so it
    -- outlives the app (closing a terminal emptied the clipboard).
    hl.exec_cmd("wl-clip-persist --clipboard regular")

    hl.exec_cmd("trash-empty 30")

    -- The two gsettings calls that sat here died with "No schemas installed"
    -- on every login: nothing in either profile ships
    -- org.gnome.desktop.interface's schema. Nothing needs them now either --
    -- Hyprland draws the pointer from the hyprcursor theme, and GTK reads
    -- gtk-cursor-theme-name out of the settings.ini stylix writes.
    hl.exec_cmd("hyprctl setcursor " .. programs.cursor_theme .. " " .. programs.cursor_size)

    hl.exec_cmd("/usr/lib/geoclue-2.0/demos/agent")
    hl.exec_cmd("sleep 1 && gammastep")

    hl.exec_cmd("mpris-proxy")

    -- The mouse's per-key colours and DPI live in Solaar, not on the mouse:
    -- they go dark the moment it exits.
    hl.exec_cmd("solaar --window=hide")

    hl.exec_cmd("caelestia resizer -d")
    -- Plasma rewrites the GTK theme and icon theme at its login; take them back.
    hl.exec_cmd("caelestia-reapply")
    -- Plugins hyprpm built (HyprCapture), where nothing sets HYPRCAPTURE_PLUGIN.
    if not os.getenv("HYPRCAPTURE_PLUGIN") then
      hl.exec_cmd("command -v hyprpm >/dev/null && hyprpm reload -n")
    end
    hl.exec_cmd(programs.shell)

    hl.exec_cmd("fcitx5")

    -- The last minute of every monitor, for Super+Alt+R.
    hl.exec_cmd("clip-replay")

    -- USB plug/unplug notifications.
    hl.exec_cmd("usb-notify")
  end)
end

return M
