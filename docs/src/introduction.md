# Introduction

dotfiles-desktop is the desktop half of hutao's config: a Hyprland session
with the caelestia shell, and the desktop apps' own config and themes. It sits
on top of [dotfiles-term](https://1git2clone.github.io/dotfiles-term/) and
works the same way:

- plain files linked into `$HOME` by a lean standalone home-manager;
- no packages, ever: every program comes from the system;
- any distro.

It takes dotfiles-term as its input and builds a single home from that repo's
roles and its own. home-manager keeps one generation per user, so two separate
switches would delete each other's links. On a desktop machine, this repo's
`switch` replaces dotfiles-term's. dotfiles-term's own switch and push stay for
terminal-only machines and servers.

## Roles

| Role | What it adds |
|---|---|
| `hyprland` | Hyprland's Lua config, waybar, wofi, wlogout, swaylock and hyprlock, fcitx5, the portal config, caelestia's `shell.json` and `cli.json`, the scheme's colours and the style's fonts in `kdeglobals`, GTK's fonts, and `screenshot-ocr` |
| `apps` | Vesktop themes, qBittorrent themes, Heroic and Prism themes, spicetify, MangoHud, Neovide, an mpv script, and the game launchers (`~/Games/umu`, `.desktop` entries) |
| `peripherals` | the Logitech G502 X Plus's lighting, following the palette through Solaar, and Solaar's autostart; a WirePlumber rule for the Fifine AM8T's headphone volume |
| `assets` | caelestia's wallpapers, the cursor themes, the Hutao-Folders icon theme and the game launchers' icons, from the private dotfiles-assets |

| Home | Roles | Switch |
|---|---|---|
| `workstation` | dotfiles-term's six, plus `apps`, `peripherals` and `assets` | `nix run .#switch` |
| `hyprland` | the same, plus `hyprland` | `nix run .#switch-hyprland` |

## Changing the look

The fonts and opacity of every app here are one line each in
`~/.config/term-colors/style.json`, and every colour comes from the palette or
caelestia's scheme. See [Fonts and opacity](guides/style.md) and
[Colours](guides/colours.md).
