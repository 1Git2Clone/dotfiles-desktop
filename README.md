# dotfiles-desktop

[![CI Icon]][CI Status]&emsp;[![Pages Icon]][Pages Status]&emsp;[![Handbook Icon]][Handbook]&emsp;[![License Icon]][License]&emsp;[![Nix Icon]][Nix]

[CI Icon]: https://github.com/1Git2Clone/dotfiles-desktop/actions/workflows/ci.yml/badge.svg
[CI Status]: https://github.com/1Git2Clone/dotfiles-desktop/actions/workflows/ci.yml
[Pages Icon]: https://github.com/1Git2Clone/dotfiles-desktop/actions/workflows/pages.yml/badge.svg
[Pages Status]: https://github.com/1Git2Clone/dotfiles-desktop/actions/workflows/pages.yml
[Handbook Icon]: https://img.shields.io/badge/docs-handbook-eb6c6c
[Handbook]: https://1git2clone.github.io/dotfiles-desktop/
[License Icon]: https://img.shields.io/badge/license-MIT-blue.svg
[License]: LICENSE
[Nix Icon]: https://img.shields.io/badge/nix-flake-5277c3.svg?logo=nixos&logoColor=white
[Nix]: flake.nix

The desktop half of hutao's config: a Hyprland session with the caelestia
shell, and the desktop apps' own config and themes. It sits on top of
[dotfiles-term](https://git.hu-tao.dev/hutao/dotfiles-term) and works the
same way:

- plain files linked into `$HOME` by a lean standalone home-manager;
- no packages, ever: every program comes from the system;
- any distro.

It builds one home from dotfiles-term's roles and its own, so on a desktop its
switch replaces dotfiles-term's.

**The [handbook](https://1git2clone.github.io/dotfiles-desktop/) has the full
documentation.**

## Roles

| Role | What it adds |
|---|---|
| `hyprland` | Hyprland's Lua config, waybar, wofi, wlogout, swaylock, hyprlock, fcitx5, caelestia's config, KDE's and GTK's colours and fonts, the fontconfig defaults |
| `apps` | Vesktop, qBittorrent, Heroic and Prism themes, spicetify, MangoHud, Neovide, an mpv script, the game launchers |
| `peripherals` | the Logitech G502 X Plus's lighting, following the palette through Solaar, and the Fifine AM8T's headphone volume |
| `assets` | wallpapers, cursors, the Hutao-Folders icons and the game icons, from the private dotfiles-assets |

## Use

```sh
nix run .#switch            # the apps, without the Hyprland session
nix run .#switch-hyprland   # the same, plus the Hyprland session
```

Both check the requirements first and ask once before replacing any file. See
[Installing](https://1git2clone.github.io/dotfiles-desktop/guides/installing.html)
for the package names and the few system steps.

## The look

Every app's font and Hyprland's opacity are one line each in
`~/.config/term-colors/style.json`, and every colour follows caelestia's
scheme. `fontSize` sizes everything outside the terminal, caelestia's shell
included, and `fontMonoSize` the terminal. No switch needed:

```json
{ "font": "Monocraft", "fontSize": 9, "fontMono": "Monocraft", "fontMonoSize": 9 }
```

See [Fonts and opacity](https://1git2clone.github.io/dotfiles-desktop/guides/style.html)
and [Colours](https://1git2clone.github.io/dotfiles-desktop/guides/colours.html).

## Checks

```sh
nix flake check --no-write-lock-file --override-input dotfiles-assets path:./ci/assets-stub
nix develop .#ci -c pre-commit install   # the same hooks as CI, once per clone
nix develop -c mdbook serve docs         # the handbook, live
```

## License

MIT, see [LICENSE](LICENSE). Third-party themes keep their own licenses.
