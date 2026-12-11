# Fonts and opacity

Every font and opacity this repo sets comes from one file,
`~/.config/term-colors/style.json`, which dotfiles-term seeds and you edit in
place. Its keys and how it works are on dotfiles-term's
[Fonts, opacity and colours](https://1git2clone.github.io/dotfiles-term/guides/style.html)
page. A change shows up within a second, with no switch.

For example, Monocraft everywhere:

```json
{
  "font": "Monocraft",
  "fontSize": 10,
  "fontMono": "Monocraft",
  "fontMonoSize": 9
}
```

Keys you leave out keep the repo's defaults.

## What each key reaches

| Key | Where |
|---|---|
| `font` | waybar, mako, wlogout, swaylock, hyprlock, fcitx5's popup, the Vesktop themes, Spotify, Qt (qtengine's `config.json`), hyprqt6engine, caelestia's shell (every family but `mono`), GTK (`font-name`, `document-font-name`), KDE (`kdeglobals`), and fontconfig's `sans-serif` and `system-ui` |
| `fontSize` | everything outside the terminal: mako, hyprlock, fcitx5, Qt, hyprqt6engine, GTK, KDE, Discord (its root size, in points, which its whole UI scales from), and caelestia's shell, whose own scale becomes `fontSize / 10` |
| `fontMono` | kitty, Ghostty, caelestia's `mono`, Vesktop's code blocks, GTK's `monospace-font-name`, KDE's fixed font, and fontconfig's `monospace` |
| `fontMonoSize` | kitty and Ghostty |
| `fontAntialias` | Ghostty (kitty always smooths), and every app drawing the two chosen fonts through fontconfig (Qt, the shell, Electron); GTK's `font-antialiasing` and KDE's `XftAntialias`, which are for all fonts |
| `windowOpacity`, `windowOpacityInactive` | Hyprland's focused and unfocused windows |
| `terminalOpacity`, `terminalOpacityInactive` | Hyprland's rule for kitty, Ghostty and the floating terminal |

fontconfig's defaults, which dotfiles-term's kitty role writes, reach further
than the list: Qt apps through qtengine,
which only ever asks for "Sans Serif" and "Monospace"; Neovide; and any app
that names no font of its own.

## How each app is reached

- **A rendered file** for most: the template in
  `home/<role>/.config/term-colors/templates/` has `@font@` where the name
  goes, and the app's config path links to the render.
- **Merged** where the file is another program's too: `hooks.d/fonts` sets
  GTK's fonts with `gsettings`, Qt's in qtengine's `config.json` (which
  caelestia rewrites with 12 pt on every scheme switch, before the hook runs),
  and only the font keys in caelestia's `shell.json`. `hooks.d/kdeglobals` merges KDE's font keys along
  with its colour keys.
- **Hyprland's Lua** reads `hypr-colours.lua`, rendered with the opacity keys.

The hooks run after every render, so Hyprland reloads, mako reloads, waybar
restyles and the shell reloads `shell.json` on its own. kitty re-reads its
config on `USR1`. GTK and Qt apps that are already open may need a restart to
change font.

## Not reached

- **MangoHud** takes a path to a font file, not a family name. Its template
  keeps a fixed path.
- **Zen** (caelestia-tab) sets its own fonts.
- **Spotify** gets the family, not the size, through the `hutao-settings.js`
  extension, and only at its next start: `hooks.d/spicetify` re-applies
  spicetify after a style change.
