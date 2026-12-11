// The few Spotify settings Nix owns. This one lives in Spotify's own local
// storage rather than a prefs file, so it is re-set on every launch; the rest
// of Settings stays the GUI's. Rendered by term-colors-apply, for the font.
(function hutaoFont() {
  const style = document.createElement("style");
  // style.json's font over caelestia's theme; a change applies at Spotify's
  // next start (hooks.d/spicetify re-applies).
  style.textContent = `body, body * { font-family: "@font@", sans-serif !important; }`;
  document.head.appendChild(style);
})();
(async function hutaoSettings() {
  while (!Spicetify?.Platform?.LocalStorageAPI) await new Promise((r) => setTimeout(r, 100));
  // "Show the now-playing panel on click of play"
  Spicetify.Platform.LocalStorageAPI.setItem("toggleNowPlayingView", false);
})();
