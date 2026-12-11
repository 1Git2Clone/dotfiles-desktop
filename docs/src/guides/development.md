# Development

## Checks

`nix flake check` builds both homes and both switch apps. It also:

- renders every template against the palette and the style, failing on any
  unknown key;
- runs the hooks that edit files they don't own (`g502`, `kdeglobals`,
  `fonts`) against fixtures, and checks they keep everything else;
- parses all of the Hyprland Lua, templates included.

To install the pre-commit hooks once per clone:

```sh
nix develop .#ci -c pre-commit install
```

## CI

Forgejo has no runner, so CI runs on the GitHub mirror, with `ci/assets-stub`
standing in for the private dotfiles-assets:

```sh
nix flake check --no-write-lock-file --override-input dotfiles-assets path:./ci/assets-stub
```

`.github/workflows/pages.yml` builds this handbook with mdBook and publishes
it to GitHub Pages, on every push to `docs/`. To write it with live reload:

```sh
nix develop -c mdbook serve docs
```

## Working on both repos

dotfiles-term is a locked input. To try a change to it before pushing, point
the checks or a switch at your clone:

```sh
nix flake check --override-input dotfiles-term path:../dotfiles-term
nix run --override-input dotfiles-term path:../dotfiles-term .#switch-hyprland
```

After pushing dotfiles-term, `nix flake update dotfiles-term` here. The
pre-commit hooks refuse a lock file with a local input.
