# Known hazards

## Steam's menus look like Proton's splash

`hide-proton-empty-title-splash` sends floating XWayland windows with an empty
first title to a hidden workspace at opacity 0, which hides Proton's blank
splash. Steam's dropdown and context menus are the same kind of window, so the
rule leaves out class `steam`. Games run as `steam_app_<id>` and are still
caught.

## Heroic wants the file name

Heroic's theme setting is the CSS file's name, `caelestia.css`. Set to
`caelestia`, Heroic finds no file, loads no CSS, and shows a blank, washed-out
window. The class the CSS styles is the name without `.css`.

## Lua templates must parse unrendered

The Lua check parses `hypr-colours.lua` as it is in the repo. A bare
`@windowOpacity@` isn't Lua, so number keys are quoted and converted:
`tonumber("@windowOpacity@")`.

## kdeglobals is Plasma's too

The `kdeglobals` hook merges only while Hyprland runs, but the file is shared.
The colour keys stay until Plasma's own scheme is picked again. The font keys
are meant to stay: they are the system fonts in Plasma too.

## Files a GUI rewrites

fcitx5's `classicui.conf` and Heroic's settings are written by their apps. The
first is a link to the render, so a change made in fcitx5's settings window is
lost at the next render; change `style.json` instead. Heroic's settings are
merged, never linked.

## fontconfig takes XML

`fontconfig.conf` puts the font names into XML unescaped. A family name with
`&` or `<` in it breaks the file, and fontconfig ignores it with a warning.
