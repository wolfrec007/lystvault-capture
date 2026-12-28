# LystVault - device capture (PUBLIC repo)

Small public GitHub repository (`lystvault-capture`) that registers learners' PCs for
LystVault. **Only capture files live here** - no LystVault sources, packages, license keys,
videos, profiles or passwords.

## Learner flow

1. Open https://wolfrec007.github.io/lystvault-capture/
2. Click **Download Capture Device.bat** and double-click it.
3. The bat downloads `deviceinfo.exe`, captures this PC (UUID, fingerprint + full
   hardware/OS inventory), saves `deviceinfo.txt` on the Desktop and opens the page with
   the captured data in the URL fragment.
4. The page (browser only) adds browser info, checks the UUID/fingerprint and posts the
   capture to the public relay topic `lystvault-capture-7f3c9a1e5b2d4c68` on the public ntfy instances in
   `RELAYS` (adminforge.de, then hostux.net as fallback; ntfy.sh itself blocks browser posts).
   On success it downloads a `LystVault-Registration-<PCNAME>.txt` receipt to the browser's
   Downloads folder containing the PC name, UUID, fingerprint, date/time and the full
   captured info (hardware inventory + browser info).
5. A GitHub Action runs `sync_devices.py` every 5 minutes, validates each capture and
   upserts the row into `devices.db` (commit `Register device`).

If the page shows a failure, run the bat again or send the `deviceinfo.txt` from the
learner's Desktop; it can also be dropped into `devices/` and synced locally with
`python sync_devices.py`.

## Files

- `index.html` - simple one-button capture page (GitHub Pages, branch `main`, root)
- `Capture Device.bat`, `deviceinfo.exe` - the only tool the learner runs
- `.gitattributes` - keeps the bat CRLF and exe/db binary in git
- `sync_devices.py` - relay -> `devices.db` merge (stdlib only)
- `.github/workflows/sync-devices.yml` - runs the merge every 5 minutes
- `devices.db` - SQLite registry: `devices(fp PRIMARY KEY, uuid, macs, label, added_at, raw)`;
  `raw` holds the full `deviceinfo.txt` plus `BROWSER_*` lines
- `devices/` - optional manual `deviceinfo.txt` drops
- `README_GITHUB.md` - this file

## Notes

- Everything in this repo and on the relay is public: UUID, MACs, PC name, Windows user
  name, printer/volume labels, disk/BIOS serials, browser info.
- No tokens or write credentials are stored in this repo; the repo only needs the
  workflow's built-in `GITHUB_TOKEN` (`contents: write`) to commit `devices.db`.
- GitHub disables scheduled workflows after 60 days without repository activity; a new
  registration or any push re-enables it (or run `gh workflow run sync-devices.yml`).
- Relay messages stay cached ~12 hours (large bodies become attachments cached ~3 hours),
  so normally the next 5-minute run picks them up. Run `python sync_devices.py` manually
  to merge immediately.
