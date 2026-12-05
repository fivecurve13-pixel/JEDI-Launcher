# JEDI Launcher

A Windows desktop game library with purple accents, game artwork, favorites, search, and recently played.

## Download

Download **JEDI-Launcher-1.1.0.zip** from [Releases](https://github.com/fivecurve13-pixel/JEDI-Launcher/releases/latest), extract it, and double-click **JEDI Launcher.cmd**. Run **Create Desktop Shortcut.cmd** to add the purple JEDI desktop icon.

Requires Windows 10/11 and Windows PowerShell 5.1 (included with Windows). No administrator access required. Use a writable folder.

## Your library

Choose **Add Game** to add an installed executable or shortcut. Right-click a card to change artwork or remove a custom entry. Removing an entry does not delete game files. Click a heart for Favorites.

No games, game assets, licenses, or saves are included. The launcher does not install or convert console games.

## Updates

Click **Check for Updates** in the sidebar. The updater checks this repository's `update.json`, asks before installing, validates the SHA-256 checksum and package file list, then restarts the launcher. It preserves `library.json`, `preferences.json`, artwork, and games. Replaced launcher files are backed up under `update-backups`.

People using the original launcher must download version 1.1.0 once to get the update button. This version checks when the button is clicked; it does not silently install updates.

## Publishing a new version

Update launcher code and `version.txt`, then run `Build-Release.ps1`. Create a GitHub release using the matching `vX.Y.Z` tag and upload the generated ZIP. After the release is live, commit the generated `update.json` to `main`. Keep the repository and release filenames consistent so existing installations can find updates.
