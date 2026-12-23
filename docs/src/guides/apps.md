# Apps

The `apps` role holds config and themes for apps that run on any desktop. The
themes are templates, so they follow the scheme and the style.

## Vesktop

The caelestia, BasicBackground and DiscordPlus themes are rendered into
`~/.config/vesktop/themes/`, and `hooks.d/vesktop` makes a running Vesktop
re-read them. Pick one once in Vesktop's settings.

## Heroic

The caelestia theme is rendered to `~/.config/heroic/themes/caelestia.css`.
Each switch points Heroic's Custom Themes Path at that folder and selects
`caelestia.css`, unless you have picked another theme. It is skipped while
Heroic runs, since Heroic rewrites its settings, and before Heroic's first
start, which creates them. The theme follows a scheme switch the next time
Heroic starts.

## Prism Launcher

The caelestia theme is rendered to
`~/.local/share/PrismLauncher/themes/caelestia/`. Pick it once under
Settings > Appearance.

## Spotify

spicetify patches a copy of Spotify with caelestia's theme and the
Marketplace app, and its `hutao-settings.js` extension sets the style's
font. A switch runs `~/.local/bin/spicetify-apply` after the colours render,
and so does `hooks.d/spicetify` after a style change; `~/.local/bin/spotify` starts the patched copy. It does
nothing before Spotify's first start. Restart Spotify after a switch to see a
change.

## Games

`~/Games/umu` holds hand-written launchers that run games through umu, with
`.desktop` entries and icons from the `assets` role. MangoHud's config is a
template, so its colours follow the scheme.

## Browsers

Every Firefox-family profile (Firefox, Floorp, Zen, LibreWolf), found from
each browser's `profiles.ini` on every switch, gets `chrome/userChrome.css`
(it hides the sidebar's header row) and, appended to its `user.js`, the pref
that makes the browser read it. `browser-chrome-apply` does it; run it by
hand after making a new profile. A profile's own `userChrome.css` is moved
aside to `userChrome.css.pre-dotfiles-desktop`, never overwritten.

CaelestiaFox and caelestia-tab colour the browser through native messaging
helpers. On NixOS, nixos-dotfiles builds the browsers with both registered;
elsewhere run `caelestia-tab install` once.

## mpv

`scripts/copy-filename.lua` binds Shift+C to copy the current file's name,
without its extension, through `wl-copy`.
