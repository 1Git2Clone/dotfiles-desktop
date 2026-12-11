-- The plugin comes from the system, which says where through the session's
-- environment: HYPRCAPTURE_PLUGIN (the .so) and, when it is built against one
-- release, HYPRCAPTURE_HYPRLAND -- a reload can land in the previous release's
-- running process. Unset: no plugin. Hyprland loads registered plugins after
-- parsing, then parses again with their Lua API available.
local plugin = os.getenv("HYPRCAPTURE_PLUGIN")
local release = os.getenv("HYPRCAPTURE_HYPRLAND")
if not plugin or (release and hl.version() ~= release) then
  return
end
hl.plugin.load(plugin)
if not hl.plugin.hyprcapture then
  return
end

hl.config({
  plugin = {
    hyprcapture = {
      default_mode = "region",
      fullscreen_scope = "current",
      fusion_mode = true,
      window_background = "transparent",
      window_border = "keep",
      window_shadow = "keep",
      allow_quick = true,
      save = true,
      clipboard = true,
      show_thumbnail = true,
      save_dir = "$XDG_PICTURES_DIR/Screenshots",
      record_save_dir = "$XDG_VIDEOS_DIR/Screenrecords",
    },
  },
})
