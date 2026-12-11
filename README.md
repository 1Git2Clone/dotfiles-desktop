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
| `hyprland` | Hyprland's Lua config, waybar, wofi, mako, wlogout, swaylock and hyprlock, fcitx5, the portal config, caelestia's `shell.json` and `cli.json`, the scheme's colours in `kdeglobals` (so Kirigami apps follow it), and `screenshot-ocr` |
| `apps` | Vesktop themes, qBittorrent themes, Heroic and Prism themes, MangoHud, Neovide, and the game launchers (`~/Games/umu`, `.desktop` entries) |
| `g502` | the Logitech G502 X Plus's lighting, following the palette through Solaar, and Solaar's autostart |
| `assets` | caelestia's wallpapers, the cursor themes, the Hutao-Folders icon theme and the game launchers' icons, from the private [dotfiles-assets](https://git.hu-tao.dev/hutao/dotfiles-assets) |

| Home | Roles | Switch |
|---|---|---|
| `workstation` | dotfiles-term's five, plus `apps`, `g502` and `assets` | `nix run .#switch` |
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
sudo pacman -S nautilus thunar qbittorrent heroic-games-launcher prismlauncher mangohud neovide umu-launcher vesktop-bin
# g502
sudo pacman -S solaar
# hyprland
sudo pacman -S hyprland xdg-desktop-portal-hyprland waybar mako wofi wlogout \
  swaylock hyprlock hyprpaper fcitx5 cliphist wl-clipboard tesseract tesseract-data-eng libnotify
paru -S caelestia-shell caelestia-cli
# the GTK 3 theme caelestia's GTK colours are written against
sudo pacman -S adw-gtk-theme
# the Qt side: caelestia writes qtengine's colours, Darkly is its style
paru -S qtengine darkly
# under the Hutao-Folders icons
sudo pacman -S papirus-icon-theme
# what Hyprland's autostart runs (each fails silently when missing)
sudo pacman -S gnome-keyring polkit-gnome gammastep bluez-utils trash-cli
```

On plain Arch, `wlogout`, `heroic-games-launcher`, `umu-launcher` and
`vesktop-bin` come from the AUR (Heroic as `heroic-games-launcher-bin`);
CachyOS has them in its repos.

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
- `kdeglobals` writes the colour keys into KDE's `kdeglobals`, only while a
  Hyprland session runs. It merges key by key and never links the file, since
  Plasma keeps its fonts, theme and shortcuts there too, and in Plasma
  Plasma's own scheme stays in charge;
- `g502` repaints the mouse (below);
- `vesktop` makes Vesktop re-read its themes;
- dotfiles-term's own hooks repaint kitty and tmux.

## Internal drives

Nautilus asks for an admin password to mount an internal drive (a Windows
disk), and three mistyped prompts lock the account for 10 minutes. This
system rule lets wheel users mount them without one:

```sh
sudo install -m644 data/polkit/50-mount-internal.rules /etc/polkit-1/rules.d/
```

## caelestia

The `hu-tao` scheme is in `data/caelestia-schemes`. caelestia lists schemes
only from its own package directory, so installing it is a system step, again
after a caelestia-cli or Python upgrade:

```sh
sudo cp -r data/caelestia-schemes/. "$(python3 -c 'import caelestia, os; print(os.path.join(os.path.dirname(caelestia.__file__), "data", "schemes"))')/"
```

`caelestia-reapply` runs caelestia's appliers (GTK colours and theme, Qt, the
icon theme) on the current scheme without switching it. Hyprland runs it at
every login, because a Plasma login rewrites the GTK and icon themes.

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

## Per machine

`~/.config/hypr/modules/monitors.lua` is seeded once from
`monitors.example.lua`, then it's yours to edit.

HyprCapture is a system package: set `HYPRCAPTURE_PLUGIN` (the `.so`) in the
session's environment to load it. Optionally, set `HYPRCAPTURE_HYPRLAND` to
the Hyprland release the plugin was built against.

hyprpaper and hyprlock show caelestia's current pick,
`~/.local/state/caelestia/wallpaper/current`.

## Assets

Wallpapers, cursors and folder icons are someone else's art, so they live in
the private dotfiles-assets repo, this flake's second input:

- **Wallpapers:** linked one by one into `~/Pictures/Wallpapers`, caelestia's
  `wallpaperDir`, so your own can sit beside them.
- **Cursors:** every pack with a `cursors/` folder, converted from the Windows
  files into both XCursor and Hyprland's own format. They're linked into
  `~/.local/share/icons`; Hyprland uses Hutao-Cursor (`programs.lua`), and in
  Plasma you pick it once in System Settings.
- **Folder icons:** Hutao-Folders, built from a Windows `.ico` pack. It's
  caelestia's `iconTheme`, and Papirus-Dark covers every icon it doesn't draw.
- **Game icons:** for the `apps` role's game launchers, linked into
  `~/.local/share/icons/hicolor` under each launcher's `Icon=` name. They're
  placeholders until there's real art: swap a file in dotfiles-assets.

Nix converts the packs once; nothing is installed. After a push to
dotfiles-assets, `nix flake update dotfiles-assets` picks it up.

## The G502 X Plus

Solaar holds the mouse's colours, and the lights go dark when it exits, so it
starts with the session: from `autostart.lua` in Hyprland, from an XDG
autostart entry in Plasma. `~/.config/solaar/config.yaml` is seeded once from
`data/solaar-config.yaml`, then it's Solaar's.

The `g502` hook paints the strip from the palette's primary on the left to its
tertiary on the right, so a scheme switch recolours the mouse too. It edits
Solaar's config and restarts Solaar, because Solaar's CLI can't reach the mouse
over the cable. It changes nothing when the colours are already right.

- **Zones:** along the strip, left to right, they are 3 4 8 6 7 5. On the
  right, 2 sits above and 1 below.
- **Gamma 1.8 and 75% brightness:** an LED's channels are linear light, so a
  screen's hex values come out washed white without the gamma.

The button remaps live on the mouse, in an onboard profile. To load them once:

```sh
solaar profiles G502 data/g502-profile.yaml
```

Then pick Profile 1 under Onboard Profiles in Solaar.

On Plasma, OpenRGB fights Solaar for the mouse and leaves it dark. If OpenRGB
is installed, untick the Logitech devices in its settings, and don't run its
server at boot.

## Not here

These stay with the system's package management (nixos-dotfiles on NixOS):

- the apps themselves;
- spicetify's patched Spotify;
- fonts, and the GTK and Qt themes;
- the polkit agent and the Stremio service;
- dconf settings.

## Checks

`nix flake check` builds both homes and both switch apps. It renders every
template against the palette, failing on any unknown key, and parses all of
the Hyprland Lua. To install the pre-commit hooks once per clone:

```sh
nix develop .#ci -c pre-commit install
```

CI runs the same checks on the GitHub mirror, with `ci/assets-stub` standing
in for the private dotfiles-assets, so it needs no token:

```sh
nix flake check --no-write-lock-file --override-input dotfiles-assets path:./ci/assets-stub
```

## License

MIT, see [LICENSE](LICENSE). Third-party themes keep their own licenses.
