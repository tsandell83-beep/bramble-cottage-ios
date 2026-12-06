# Bramble Cottage (iOS)

WKWebView wrapper around the Bramble Cottage game.
Every push to `main` builds an unsigned IPA on GitHub Actions and publishes it as a Release.
Install with SideStore.

## Updating the game
1. On GitHub: **Add file → Upload files**, drop in the new `bramble-cottage.html` (same name — it overwrites), **Commit changes**.
2. Wait ~5 min for the **Actions** run to go green.
3. Download `BrambleCottage.ipa` from the newest **Release** and install it over the old one in SideStore (save data is kept).

The build wraps `bramble-cottage.html` with `ios-shell/head.html` + `ios-shell/tail.html` into `Web/index.html` automatically — don't edit `Web/` by hand.
Bump `MARKETING_VERSION` in `project.yml` if you want the visible version number to change.
