# Installing

```sh
nix run .#switch            # the apps, without the Hyprland session
nix run .#switch-hyprland   # the same, plus the Hyprland session
```

Both switches are dotfiles-term's: they check requirements, list the files
they would replace and ask once, then activate. See dotfiles-term's
[Workstation](https://1git2clone.github.io/dotfiles-term/guides/workstation.html)
page.

## Requirements

The lists are command names, so they hold on any distro. To print them:

```sh
nix eval --raw .#homeConfigurations.hyprland.config.term.requirementsText
```

They include dotfiles-term's. `hyprctl` is the only required one, and only for
the `hyprland` role; the rest are optional.

### Arch / CachyOS

The only package names maintained:

```sh
# apps
sudo pacman -S nautilus thunar qbittorrent heroic-games-launcher prismlauncher mangohud neovide umu-launcher vesktop-bin
paru -S spicetify-cli
# peripherals
sudo pacman -S solaar
# hyprland
sudo pacman -S hyprland xdg-desktop-portal-hyprland waybar wofi wlogout \
  swaylock hyprlock hyprpaper fcitx5 cliphist hyprpicker wl-clipboard tesseract tesseract-data-eng libnotify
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

## Per machine

- `~/.config/hypr/modules/monitors.lua` is seeded once from
  `monitors.example.lua`, then it's yours to edit.
- `~/.config/caelestia/shell.json` is seeded once, then it's the shell's: its
  settings window saves there. Only its font families follow `style.json`.
- `~/.config/solaar/config.yaml` is seeded once, then it's Solaar's.

## Internal drives

Nautilus asks for an admin password to mount an internal drive (a Windows
disk), and three mistyped prompts lock the account for 10 minutes. This
system rule lets wheel users mount them without one:

```sh
sudo install -m644 data/polkit/50-mount-internal.rules /etc/polkit-1/rules.d/
```

A Windows disk that wasn't shut down cleanly still refuses to mount read-write.
Run `chkdsk C: /f` from Windows, with Fast Startup off.

## From another flake

`lib.mkHome` builds a home of any roles, with extra modules and the
importer's own nixpkgs. nixos-dotfiles uses it to add its user packages to
the same generation:

```nix
home = dotfiles-desktop.lib.mkHome {
  roles = dotfiles-desktop.lib.termRoles ++ [ "hyprland" "apps" ];
  modules = [ ./home ];
  inherit pkgs;
};
switch = dotfiles-desktop.lib.mkSwitch "switch" home;
```

## Not here

These stay with the system's package management (nixos-dotfiles on NixOS):

- the apps themselves, and the fonts `style.json` names;
- spicetify's patched Spotify;
- the GTK and Qt themes;
- the polkit agent and the Stremio service;
- dconf settings, besides GTK's three fonts.
