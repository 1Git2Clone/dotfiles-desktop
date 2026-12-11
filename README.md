# dotfiles-desktop

The desktop half of hutao's config: a Hyprland session with the caelestia
shell, and the desktop apps' own config and themes. It sits on top of
[dotfiles-term](https://git.hu-tao.dev/hutao/dotfiles-term) and works the
same way:

- plain files linked into `$HOME` by a lean standalone home-manager;
- no packages, ever: every program comes from the system;
- any distro.

It takes dotfiles-term as its one input and builds a single home from that
repo's roles and its own. home-manager keeps one generation per user, so two
separate switches would delete each other's links. On a desktop machine, this
repo's `switch` replaces dotfiles-term's. dotfiles-term's own switch and push
stay for terminal-only machines and servers.

## Roles

| Role | What it adds |
|---|---|
| `hyprland` | Hyprland's Lua config, waybar, wofi, mako, wlogout, swaylock and hyprlock, fcitx5, the portal config, caelestia's `shell.json` and `cli.json`, `kdeglobals` (so Kirigami apps follow the scheme), and `screenshot-ocr` |
| `apps` | Vesktop themes, qBittorrent themes, Heroic and Prism themes, MangoHud, Neovide, and the game launchers (`~/Games/umu`, `.desktop` entries) |

| Home | Roles | Switch |
|---|---|---|
| `workstation` | dotfiles-term's five, plus `apps` | `nix run .#switch` |
| `hyprland` | the same, plus `hyprland` | `nix run .#switch-hyprland` |

Both switches are dotfiles-term's: they check requirements, list the files
they would replace and ask once, then activate. See dotfiles-term's README
for details.

## Requirements

The lists are command names, so they hold on any distro. To print them:

```sh
nix eval --raw .#homeConfigurations.hyprland.config.term.requirementsText
```

They include dotfiles-term's, which its README covers. `hyprctl` is the only
required one, and only for the `hyprland` role; the rest are optional.

### Arch / CachyOS

The only package names maintained:

```sh
# apps
sudo pacman -S qbittorrent heroic-games-launcher-bin prismlauncher mangohud neovide umu-launcher vesktop-bin
# hyprland
sudo pacman -S hyprland xdg-desktop-portal-hyprland waybar mako wofi wlogout \
  swaylock hyprlock hyprpaper fcitx5 cliphist wl-clipboard tesseract tesseract-data-eng libnotify
paru -S caelestia-shell caelestia-cli
# what Hyprland's autostart runs (each fails silently when missing)
sudo pacman -S gnome-keyring polkit-gnome gammastep bluez-utils solaar trash-cli
```

On plain Arch, `wlogout`, `heroic-games-launcher-bin`, `umu-launcher` and
`vesktop-bin` come from the AUR; CachyOS has them in its repos.

## Colours

Every colour is a template rendered by dotfiles-term's `term-colors-apply`
from the live palette. That palette is caelestia's scheme when caelestia runs,
and `~/.config/term-colors/scheme.json` otherwise.

Templates live in `home/<role>/.config/term-colors/templates/`. Each app's
config path links to the rendered file in `~/.local/state/term-colors/`. A
template can use three forms of a key:

| Form | Renders as | Example use |
|---|---|---|
| `@key@` | `#rrggbb` | most configs |
| `@key.hex@` | `rrggbb` | Hyprland's and swaylock's appended alpha, MangoHud |
| `@key.rgb@` | `r,g,b` | CSS `rgba()`, `kdeglobals` |

A caelestia scheme switch runs `caelestia-theme-hook` (its `postHook`). The
hook re-renders everything and runs the `hooks.d` scripts:

- `desktop` reloads waybar, mako and every running Hyprland;
- `vesktop` makes Vesktop re-read its themes;
- dotfiles-term's own hooks repaint kitty and tmux.

## Per machine

`~/.config/hypr/modules/monitors.lua` is seeded once from
`monitors.example.lua`, then it's yours to edit.

HyprCapture is a system package: set `HYPRCAPTURE_PLUGIN` (the `.so`) in the
session's environment to load it. Optionally, set `HYPRCAPTURE_HYPRLAND` to
the Hyprland release the plugin was built against.

Wallpapers aren't in this repo. hyprpaper and hyprlock show caelestia's
current pick, `~/.local/state/caelestia/wallpaper/current`.

## Not here

These stay with the system's package management (nixos-dotfiles on NixOS):

- the apps themselves;
- spicetify's patched Spotify;
- fonts, and the GTK, Qt, icon and cursor themes;
- the polkit agent and the Stremio service;
- dconf settings.

## Checks

`nix flake check` builds both homes and both switch apps. It renders every
template against the palette, failing on any unknown key, and parses all of
the Hyprland Lua. To install the pre-commit hooks once per clone:

```sh
nix develop .#ci -c pre-commit install
```

CI runs the same checks on the GitHub mirror.

## License

MIT, see [LICENSE](LICENSE). Third-party themes keep their own licenses.
