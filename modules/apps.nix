# Desktop apps' own config and themes, for any desktop: Discord (Vesktop),
# qBittorrent, Heroic, Prism, MangoHud, Neovide, and the hand-written game
# launchers. The themes are term-colors templates; Heroic's and Prism's are
# picked once in each app's settings.
{
  config,
  lib,
  pkgs,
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
      }) rendered
      // {
        # spicetify-apply patches a copy of Spotify with these; caelestia's
        # theme from the dots repo its spicetify colours are written for.
        ".config/spicetify/CustomApps/marketplace".source = pkgs.fetchzip {
          url = "https://github.com/spicetify/marketplace/releases/download/v1.0.11/marketplace.zip";
          hash = "sha256-6bSL/Vo/GPAVDAO6G2fxYdiMVitG3Xxka0oD+HL0wBE=";
        };
        ".config/spicetify/Themes/caelestia/user.css".source = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/caelestia-dots/caelestia/2d55cc3a845788682404f81c5cc1faeec97a553b/spicetify/Themes/caelestia/user.css";
          hash = "sha256-qfIz6aPQf+W+kMhnWVe67q7JkQPM/kTNw1eLH2XdxJo=";
        };
      };

    # A no-op without spicetify, or before Spotify's first start.
    home.activation.spicetify = lib.hm.dag.entryAfter [ "termColors" ] ''
      run "$HOME/.local/bin/spicetify-apply" || echo "spicetify-apply failed" >&2
    '';

    term.requirements.optional = [
      "vesktop"
      "qbittorrent"
      "heroic"
      "prismlauncher"
      "mangohud"
      "neovide"
      "umu-run"
      "spicetify"
    ];
  };
}
