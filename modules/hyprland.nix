# A Hyprland session with the caelestia shell: the compositor's config, the
# bar, launcher, notifications, lock and logout screens, the input method,
# and caelestia's own config. Colours are term-colors templates, so a scheme
# switch in caelestia recolours all of it (bin/caelestia-theme-hook).
{
  config,
  lib,
  pkgs,
  termFiles,
  termSrc,
  ...
}:
let
  home = config.home.homeDirectory;

  # The app's path -> the template it is rendered from.
  rendered = {
    ".config/mako/config" = "mako-config";
    ".config/swaylock/config" = "swaylock-config";
    ".config/waybar/config.jsonc" = "waybar-config.jsonc";
    ".config/waybar/style.css" = "waybar-style.css";
    ".config/wlogout/style.css" = "wlogout-style.css";
    ".config/wofi/style.css" = "wofi-style.css";
    ".config/hypr/hyprlock.conf" = "hyprlock.conf";
    ".config/hypr/hyprqt6engine.conf" = "hyprqt6engine.conf";
    ".config/fcitx5/conf/classicui.conf" = "fcitx5-classicui.conf";
    # What "sans-serif" and "monospace" mean: GTK, Qt (qtengine asks for
    # those two) and every app that names no font of its own.
    ".config/fontconfig/conf.d/50-term-style.conf" = "fontconfig.conf";
    # kdeglobals is merged, not linked: hooks.d/kdeglobals. So are GTK's
    # fonts and caelestia's shell.json: hooks.d/fonts.
  };

  shellJson =
    let
      vendored = lib.importJSON ../data/caelestia-shell.json;
    in
    lib.recursiveUpdate vendored {
      # This map replaces upstream's defaults. Preserve its game-mode options
      # while keeping windows round inside the shell's frame.
      utilities.gameMode.options = {
        "animations:enabled" = 0;
        "decoration:shadow:enabled" = 0;
        "decoration:blur:enabled" = 0;
        "general:gaps_in" = 0;
        "general:gaps_out" = 0;
        "general:border_size" = 1;
        "decoration:rounding" = vendored.border.rounding;
        "general:allow_tearing" = 1;
      };
      # The families are style.json's, merged in by hooks.d/fonts.
      # The lock screen draws its clock at 7x headline.large; 32 overflows.
      appearance.font.headline.large.size = 24;
    };

  # The CLI's own config. `caelestia record` hardcodes --sound to the
  # speakers, so the mic is added here, merged onto one track. Off are the
  # appliers term-colors does instead (kitty, Hyprland, Discord).
  cliJson = {
    record.extraArgs = [
      "-a"
      "default_output|default_input"
    ];
    theme = {
      enableTerm = false;
      enableHypr = false;
      enableDiscord = false;
      iconTheme = "Hutao-Folders";
      postHook = "${home}/.local/bin/caelestia-theme-hook";
    };
  };

  json = name: value: (pkgs.formats.json { }).generate name value;
in
{
  config = lib.mkIf config.term.roles.hyprland {
    term.files =
      termFiles.fromDir ../home/hyprland
      // lib.mapAttrs (_: name: {
        source = config.lib.file.mkOutOfStoreSymlink "${home}/.local/state/term-colors/${name}";
      }) rendered
      // {
        ".config/caelestia/cli.json".source = json "cli.json" cliJson;
      };

    # Written once, then the machine's or caelestia's own.
    term.seeds = {
      # The shell saves its settings window's changes here, so it is written
      # once and then the shell's own.
      ".config/caelestia/shell.json" = json "shell.json" shellJson;
      # Per machine: edit it after the first switch.
      ".config/hypr/modules/monitors.lua" = ../home/hyprland/.config/hypr/modules/monitors.example.lua;
      # caelestia writes these, but after Hyprland first reads its config.
      ".config/caelestia/hypr-user.conf" = pkgs.writeText "hypr-user.conf" "";
      ".config/caelestia/hypr-vars.conf" = pkgs.writeText "hypr-vars.conf" "";
      # The palette until caelestia first switches a scheme.
      ".local/state/caelestia/scheme.json" = "${termSrc}/palette/scheme.json";
    };

    term.requirements = {
      required = [ "hyprctl" ];
      optional = [
        "caelestia"
        "waybar"
        "makoctl"
        "wofi"
        "wlogout"
        "swaylock"
        "hyprlock"
        "hyprpaper"
        "fcitx5"
        "cliphist"
        "wl-paste"
        "tesseract"
        "notify-send"
      ];
    };
  };
}
