# dotfiles-assets, empty

CI's stand-in for the private dotfiles-assets repo, so this public one builds
without a token:

```sh
nix flake check --override-input dotfiles-assets path:./ci/assets-stub
```

The assets role skips every folder that is missing here: no wallpapers,
cursors or folder icons, and the rest of the home is built as it is.
