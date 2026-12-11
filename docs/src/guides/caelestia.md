# caelestia and Hyprland

The `hyprland` role is a Hyprland session (Lua config, in
`home/hyprland/.config/hypr/`) with the caelestia shell as its bar, launcher
and lock screen. caelestia's CLI applies the scheme to GTK, Qt and the icon
theme; term-colors does kitty, Hyprland and Discord instead, so those appliers
are off in `cli.json`.

`caelestia-reapply` runs caelestia's appliers (GTK colours and theme, Qt, the
icon theme) on the current scheme without switching it. Hyprland runs it at
every login, because a Plasma login rewrites the GTK and icon themes.

## Qt

`QT_QPA_PLATFORMTHEME=qtengine` (in `env.lua`) makes Qt apps take caelestia's
colours, which it writes to `~/.config/qtengine`, with Darkly as the style.
qtengine asks fontconfig for "Sans Serif" and "Monospace", which the style's
fontconfig file answers.

## Screenshots

The screenshot keys use HyprCapture, a Hyprland plugin, and caelestia's own
`screenshot` and `record` when it isn't loaded. Off NixOS, build it against
the installed Hyprland's headers (no hyprpm, no Hyprland clone), with the
release tag matching your Hyprland, and again after a Hyprland upgrade:

```sh
git clone --depth 1 --branch v0.7.0-v0.57.2 https://github.com/gfhdhytghd/HyprCapture
cd HyprCapture
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DHYPRCAPTURE_GAINMAP_HEIC=OFF
cmake --build build -j"$(nproc)"
cmake --install build --prefix ~/.local
```

`capture.lua` loads `~/.local/lib/libhyprcapture.so` when `HYPRCAPTURE_PLUGIN`
doesn't name another.

## Terminals

Super+Q opens Ghostty, Super+Return kitty (`programs.lua`), and Ctrl+Alt+T a
floating kitty. Both come from dotfiles-term's roles with the same font and
colours, and neither blurs what shows through it. Neovim and tmux's status
bar leave their background unpainted, since Ghostty draws a painted one as a
second translucent layer, darker than the window.

## Wallpaper

hyprpaper and hyprlock show caelestia's current pick,
`~/.local/state/caelestia/wallpaper/current`.

## Window rules

`modules/window_rules.lua` holds the floating dialogs, the opacity of
terminals and browsers, and two XWayland workarounds. See
[Known hazards](../architecture/hazards.md) for why Steam is excluded from one
of them.
