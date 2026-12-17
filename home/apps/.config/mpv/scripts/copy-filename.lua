-- Shift+C copies the current file's name, without its extension.
local function copy_filename()
    local name = mp.get_property_osd("filename/no-ext")
    mp.commandv("run", "wl-copy", "--", name)
    mp.osd_message("Copied to clipboard: " .. name)
end

mp.add_key_binding("C", "copy_filename", copy_filename)
