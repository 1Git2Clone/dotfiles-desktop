# Desktop apps' own config and themes, for any desktop: Discord (Vesktop),
# qBittorrent, Heroic, Prism, MangoHud, Neovide, and the hand-written game
# launchers. The themes are term-colors templates; Heroic's is picked on
# switch, Prism's once in its settings.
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
    ".config/vesktop/themes/DiscordPlus.theme.css" = "vesktop-themes-DiscordPlus.theme.css";
    ".config/heroic/themes/caelestia.css" = "heroic-caelestia.css";
    ".config/spicetify/Extensions/hutao-settings.js" = "spicetify-hutao-settings.js";
    # Settings > Appearance.
    ".local/share/PrismLauncher/themes/caelestia/theme.json" = "prism-theme.json";
  };
in
{
  options.term.browserProfiles = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [ ".config/floorp/wozr4wdp.default" ];
    description = ''
      Firefox-family profile directories, relative to $HOME, that get
      data/userChrome.css and the user.js pref that makes them read it.
      profiles.ini stays the browser's.
    '';
  };

  config = lib.mkIf config.term.roles.apps {
    term.files =
      termFiles.fromDir ../home/apps
      // lib.mergeAttrsList (
        map (p: {
          "${p}/chrome/userChrome.css".source = ../data/userChrome.css;
          "${p}/user.js".source = pkgs.writeText "user.js" ''
            user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
          '';
        }) config.term.browserProfiles
      )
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

    # Points Heroic at the themes folder and picks caelestia (the file name,
    # not the class), unless already chosen. Heroic rewrites both files while
    # it runs, and creates them on its first start.
    home.activation.heroicTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      heroic="$HOME/.config/heroic"
      if [ -f "$heroic/config.json" ] && [ -f "$heroic/store/config.json" ] \
        && ! ${pkgs.procps}/bin/pgrep -f heroic-games-launcher/app.asar >/dev/null; then
        set_json() {
          tmp="$1.tmp"
          ${pkgs.jq}/bin/jq "$2" "$1" > "$tmp" && mv "$tmp" "$1" || rm -f "$tmp"
        }
        set_json "$heroic/config.json" \
          '.defaultSettings.customThemesPath |= (if (. // "") == "" then "'"$heroic"'/themes" else . end)'
        set_json "$heroic/store/config.json" '.theme //= "caelestia.css"'
      fi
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
