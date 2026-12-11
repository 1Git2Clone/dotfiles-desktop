# Someone else's art, from the private dotfiles-assets repo: caelestia's
# wallpapers, the cursor themes, the Hutao-Folders icon theme and the game
# launchers' icons. Nix converts
# the Windows packs once (pkgs/); the results are linked like any other file,
# and nothing is installed.
#
# Each part is skipped when its folder is missing, so CI can build every home
# against an empty stand-in for the repo (ci/assets-stub) and needs no token.
{
  config,
  lib,
  pkgs,
  assets,
  ...
}:
let
  root = assets + "/assets/third-party";
  exists = name: builtins.pathExists (root + "/${name}");

  # caelestia's wallpaperDir (data/caelestia-shell.json). File by file, so a
  # wallpaper of your own can sit beside them.
  wallpapers = lib.optionalAttrs (exists "Wallpapers") (
    lib.mapAttrs' (name: _: {
      name = "Pictures/Wallpapers/${name}";
      value.source = root + "/Wallpapers/${name}";
    }) (lib.filterAttrs (_: type: type == "regular") (builtins.readDir (root + "/Wallpapers")))
  );

  # Every pack with a cursors/ folder; programs.lua picks Hutao-Cursor.
  cursors =
    lib.mapAttrs'
      (name: package: {
        name = ".local/share/icons/${name}";
        value.source = "${package}/share/icons/${name}";
      })
      (
        # callPackage adds override and overrideDerivation beside the themes.
        lib.filterAttrs (_: lib.isDerivation) (
          pkgs.callPackage ../pkgs/cursors.nix { thirdParty = assets; }
        )
      );

  # caelestia's iconTheme (cli.json). Papirus-Dark underneath, from the system.
  icons = lib.optionalAttrs (exists "Hutao-Folders") (
    let
      package = pkgs.callPackage ../pkgs/hutao-folder-icons.nix { thirdParty = assets; };
    in
    {
      ".local/share/icons/${package.themeName}".source = "${package}/share/icons/${package.themeName}";
    }
  );

  # The game launchers' icons (apps role), under the exact Icon= name, where
  # plain hicolor lookup finds them in any toolkit.
  appIcons = lib.optionalAttrs (exists "app-icons") (
    lib.mapAttrs'
      (name: _: {
        name = ".local/share/icons/hicolor/scalable/apps/${name}";
        value.source = root + "/app-icons/${name}";
      })
      (
        lib.filterAttrs (
          name: type: type == "regular" && (lib.hasSuffix ".svg" name || lib.hasSuffix ".png" name)
        ) (builtins.readDir (root + "/app-icons"))
      )
  );
in
{
  config = lib.mkIf config.term.roles.assets {
    term.files = wallpapers // cursors // icons // appIcons;
  };
}
