# Assets

Wallpapers, cursors and folder icons are someone else's art, so they live in
the private dotfiles-assets repo, under `assets/`. It is this flake's second
input.

- **Wallpapers:** linked one by one into `~/Pictures/Wallpapers`, caelestia's
  `wallpaperDir`, so your own can sit beside them.
- **Cursors:** every pack with a `cursors/` folder, converted from the Windows
  files into both XCursor and Hyprland's own format. They're linked into
  `~/.local/share/icons`; Hyprland uses Hutao-Cursor (`programs.lua`), and in
  Plasma you pick it once in System Settings.
- **Folder icons:** Hutao-Folders, built from a Windows `.ico` pack. It's
  caelestia's `iconTheme`, and Papirus-Dark covers every icon it doesn't draw.
- **Game icons:** for the `apps` role's game launchers, linked into
  `~/.local/share/icons/hicolor` under each launcher's `Icon=` name.

Nix converts the packs once; nothing is installed. After a push to
dotfiles-assets, `nix flake update dotfiles-assets` picks it up.

CI has no access to the private repo: `ci/assets-stub` stands in for it, so
the `assets` role builds nothing there.
