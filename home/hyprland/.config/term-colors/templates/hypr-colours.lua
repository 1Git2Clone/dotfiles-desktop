-- Read by modules/look_and_feel.lua and window_rules.lua.
return {
  active_border = { "rgba(@primary.hex@ee)", "rgba(@term5.hex@ee)" },
  inactive_border = "rgba(@outline.hex@aa)",
  shadow = "rgba(@crust.hex@ee)",
  -- From style.json, not the palette; quoted so the template parses as Lua.
  active_opacity = tonumber("@windowOpacity@"),
  inactive_opacity = tonumber("@windowOpacityInactive@"),
  terminal_opacity = "@terminalOpacity@ override @terminalOpacityInactive@ override",
}
