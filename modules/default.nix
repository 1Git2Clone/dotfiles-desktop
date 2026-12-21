# The desktop's roles, on top of dotfiles-term's: the same term.files,
# term.seeds and term.requirements, so one switch places both.
{ lib, ... }:
{
  imports = [
    ./hyprland.nix
    ./apps.nix
    ./peripherals.nix
    ./assets.nix
  ];

  options.term.roles =
    lib.genAttrs
      [
        "hyprland"
        "apps"
        "peripherals"
        "assets"
      ]
      (
        name:
        lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Whether this machine gets the ${name} role.";
        }
      );
}
