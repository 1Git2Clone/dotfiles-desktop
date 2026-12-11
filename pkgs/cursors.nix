# Every cursor theme in dotfiles-assets, by directory name. A directory with a
# cursors/ in it is a theme; anything else there is left alone. The packs are
# someone else's art, which is why they live in that separate private repo.
#
# Adding a pointer is dropping a folder there: nothing names a theme twice, so
# there is no list to forget. Without the repo (CI's empty stand-in), there
# are no themes rather than an error.
{
  lib,
  callPackage,
  thirdParty,
}:
let
  roots = builtins.filter builtins.pathExists [ (thirdParty + "/assets/third-party") ];

  themesIn =
    root:
    lib.mapAttrs (name: _: root + "/${name}") (
      lib.filterAttrs (
        name: type: type == "directory" && builtins.pathExists (root + "/${name}/cursors")
      ) (builtins.readDir root)
    );
in
lib.mapAttrs (name: src: callPackage ./cursor-theme.nix { } { inherit name src; }) (
  lib.foldl' (acc: root: acc // themesIn root) { } roots
)
