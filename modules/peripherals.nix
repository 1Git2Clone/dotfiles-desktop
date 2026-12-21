# The devices on this desk. The Fifine AM8T mic: a WirePlumber rule that
# makes its headphone volume work (wireplumber.conf.d/51-fifine-am8t.conf).
#
# The Logitech G502 X Plus, through Solaar: its lighting follows the palette,
# primary to tertiary along the strip (hooks.d/g502), and Solaar starts with
# the session, since the mouse goes dark the moment Solaar exits. Hyprland
# starts it from autostart.lua; Plasma from the XDG autostart entry.
#
# The button remaps are not here: they are an onboard profile, stored on the
# mouse and loaded once from data/g502-profile.yaml.
{
  config,
  lib,
  termFiles,
  ...
}:
{
  config = lib.mkIf config.term.roles.peripherals {
    term.files = termFiles.fromDir ../home/peripherals;

    # Solaar's own state: written once, then Solaar rewrites it as it runs
    # (battery, DPI, cookies). The hook keeps only the lighting in step.
    term.seeds.".config/solaar/config.yaml" = ../data/solaar-config.yaml;

    term.requirements.optional = [
      "solaar"
      "pgrep"
      "systemd-run"
      "wireplumber"
    ];
  };
}
