# LystVault - device capture (PUBLIC repo)

This folder is its own small **public** GitHub repository (`lystvault-capture`). Its only
purpose is to hand the learner a capture link and collect `deviceinfo.txt`.

**ONLY these files belong in this repo:**

- `index.html` - capture page shared with the learner (GitHub Pages, branch `main`, root)
- `deviceinfo.exe`, `Capture Device.bat` - capture tool (generic, contains no secrets)
- `devices/` - the generated `deviceinfo.txt` files from learners
- `devices.db` - SQLite device registry (table `devices(fp, uuid, macs, label, added_at, raw)`; `raw` keeps
  the full `deviceinfo.txt` inventory)
- `README_GITHUB.md` - this file

**NEVER push the LystVault project here:** no `builder/`, `src/`, `dist/`, `Player.exe`
packages, `content/*.lvid`, `license.txt`, license keys, profiles or passwords. Those stay
offline on the admin PC. The builder's `Publish Capture Page.bat` only stages the whitelist
above from `share/`; the rest of `D:\CTF\LystVault` is outside this git repo.

## Publish / update

Double-click `Publish Capture Page.bat` in `D:\CTF\LystVault` (asks for GitHub browser
login the first time). It regenerates `share/` from `builder\bin\deviceinfo.exe`, creates the
public repo if needed, pushes, enables Pages and prints the link:

`https://<github-user>.github.io/lystvault-capture/`

After that, the link only changes when you update the page/tool. Re-running the .bat pushes
updates.

Each run of the .bat also merges every `share\devices\*.txt` into `share\devices.db`
(SQLite, table `devices`) and commits it. The builder itself also records the device into
`share\devices.db` every time a package is built (label = output folder name). Manual use:

```powershell
python builder\devices_db.py add received_deviceinfo.txt "learner-name"
python builder\devices_db.py list
```

## Learner flow

1. Learner opens the link -> copies the PowerShell command and pastes it (or downloads the
   two generated files and double-clicks `Capture Device.bat`).
2. `deviceinfo.txt` (MACS / UUID / FP, 3 lines) is generated on their Desktop.
3. Learner sends it back, or - if you added them as a collaborator on this public repo -
   uploads it to `devices/` on GitHub (the page shows that upload link when hosted on
   github.io). You can also drop a received file into `share\devices\<name>.txt` and
   double-click `Publish Capture Page.bat` to commit it.
4. In the builder (`Start Builder.bat`): Device info file -> Browse ->
   `share\devices\<name>.txt`.

Note: `devices/` is public, so each committed `deviceinfo.txt` exposes that PC's UUID and
MACs. If you prefer, keep the received files off GitHub and only use the link for capture.

The page builds the copy-paste PowerShell command from its own address, so it must be opened
from the hosted http(s) link (not as a local file) for step 1. Step 2 (Generate buttons) works
everywhere.
