-- The plugin comes from the system, which says where through the session's
-- environment: HYPRCAPTURE_PLUGIN (the .so) and, when it is built against one
-- release, HYPRCAPTURE_HYPRLAND -- a reload can land in the previous release's
-- running process. Unset: no plugin. Hyprland loads registered plugins after
-- parsing, then parses again with their Lua API available.
-- Or hyprpm loaded it (autostart.lua's `hyprpm reload`), the way on other
-- distributions; its reload re-parses this with the plugin present.
local plugin = os.getenv("HYPRCAPTURE_PLUGIN")
-- Built by hand against the system's Hyprland headers and installed with
-- `cmake --install build --prefix ~/.local` (README), no hyprpm.
if not plugin then
  local built = os.getenv("HOME") .. "/.local/lib/libhyprcapture.so"
  local f = io.open(built)
  if f then
    f:close()
    plugin = built
  end
end
local release = os.getenv("HYPRCAPTURE_HYPRLAND")
if plugin and not (release and hl.version() ~= release) then
  hl.plugin.load(plugin)
end
if not hl.plugin.hyprcapture then
  return
end

hl.config({
  plugin = {
    hyprcapture = {
      -- Window mode renders windows when the overlay opens; region mode renders a
      -- clicked window at click time, after the overlay took focus (Discord's GIFs
      -- had paused). shortcut: back to "region" once HyprCapture fixes that upstream.
      default_mode = "window",
      fullscreen_scope = "current",
      fusion_mode = true,
      window_background = "transparent",
      window_border = "keep",
      window_shadow = "keep",
      allow_quick = true,
      save = true,
      clipboard = true,
      show_thumbnail = true,
      -- The thumbnail overlay already says it was taken.
      screenshot_notification = false,
      save_dir = "$XDG_PICTURES_DIR/Screenshots",
      record_save_dir = "$XDG_VIDEOS_DIR/Screenrecords",
    },
  },
})
