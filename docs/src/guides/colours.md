# Colours

Every colour is a template rendered by dotfiles-term's `term-colors-apply`
from the live palette. That palette is caelestia's scheme when caelestia runs,
and `~/.config/term-colors/scheme.json` otherwise.

Templates live in `home/<role>/.config/term-colors/templates/`. Each app's
config path links to the rendered file in `~/.local/state/term-colors/`. A
template can use three forms of a colour key, and the style's keys:

| Form | Renders as | Example use |
|---|---|---|
| `@key@` | `#rrggbb` | most configs |
| `@key.hex@` | `rrggbb` | Hyprland's and swaylock's appended alpha, MangoHud |
| `@key.rgb@` | `r,g,b` | CSS `rgba()`, `kdeglobals` |
| `@font@`, `@windowOpacity@`, ... | the style's value | [Fonts and opacity](style.md) |

## Hooks

A caelestia scheme switch runs `caelestia-theme-hook` (its `postHook`). The
hook re-renders everything and runs the `hooks.d` scripts, as does every
change to the palette or style:

- `desktop` reloads waybar, mako and every running Hyprland;
- `kdeglobals` writes the colour and font keys into KDE's `kdeglobals`, only
  while a Hyprland session runs. It merges key by key and never links the
  file, since Plasma keeps its theme and shortcuts there too;
- `fonts` sets GTK's fonts and caelestia's font families;
- `g502` repaints the mouse ([The G502 X Plus](g502.md));
- `vesktop` makes Vesktop re-read its themes;
- dotfiles-term's own hooks repaint kitty and tmux.

## The hu-tao scheme

The `hu-tao` scheme is in `data/caelestia-schemes`. caelestia lists schemes
only from its own package directory, so installing it is a system step, again
after a caelestia-cli or Python upgrade:

```sh
sudo cp -r data/caelestia-schemes/. "$(python3 -c 'import caelestia, os; print(os.path.join(os.path.dirname(caelestia.__file__), "data", "schemes"))')/"
```
