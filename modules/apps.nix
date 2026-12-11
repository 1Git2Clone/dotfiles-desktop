# Desktop apps' own config and themes, for any desktop: Discord (Vesktop),
# qBittorrent, Heroic, Prism, MangoHud, Neovide, and the hand-written game
# launchers. The themes are term-colors templates; Heroic's and Prism's are
# picked once in each app's settings.
{
  config,
  lib,
  termFiles,
  ...
}:
let
  home = config.home.homeDirectory;

  rendered = {
    ".config/MangoHud/MangoHud.conf" = "MangoHud-MangoHud.conf";
    ".config/vesktop/themes/BasicBackground.theme.css" = "vesktop-themes-BasicBackground.theme.css";
    ".config/vesktop/themes/caelestia.theme.css" = "vesktop-themes-caelestia.theme.css";
    # Settings > General > Custom Themes Path: ~/.config/heroic/themes.
    ".config/heroic/themes/caelestia.css" = "heroic-caelestia.css";
    # Settings > Appearance.
    ".local/share/PrismLauncher/themes/caelestia/theme.json" = "prism-theme.json";
  };
in
{
  config = lib.mkIf config.term.roles.apps {
    term.files =
      termFiles.fromDir ../home/apps
      // lib.mapAttrs (_: name: {
        source = config.lib.file.mkOutOfStoreSymlink "${home}/.local/state/term-colors/${name}";
      }) rendered;

    term.requirements.optional = [
      "vesktop"
      "qbittorrent"
      "heroic"
      "prismlauncher"
      "mangohud"
      "neovide"
      "umu-run"
    ];
  };
}
