**GPM — Game Priority Manager** {version}

GPM v2 is the same app rewritten in [Blood](https://github.com/anomalyco/blood) as one small native exe, without the .NET runtime that made v1 140 MB. Download `GPM.exe` and run it — nothing to install.

| | |
|---|---|
| Size | {size} |
| SHA256 | `{sha256}` |

**Requirements:** 64-bit Windows and a graphics card and driver with Direct3D 12. AVX2 is not needed. On a PC without Direct3D 12, stay on [v1.2.0](https://github.com/{repository}/releases/tag/v1.2.0).

**Coming from v2.0.0:** v2.0.0 cannot update itself, so replace it by hand, this once. Close GPM, put `GPM.exe` in the same folder, delete `GPM-v2.0.0.exe` and keep the `games.json` next to it: your games, exe choices and settings are there. A shortcut to the old exe has to be made again. From v2.1.0 on, GPM asks GitHub for a newer version each time it opens, and updates only when you click: [Updates](https://github.com/{repository}/blob/{version}/README.md#updates).

**Coming from v1.2.0:** put the new exe in the same folder as the old one. Your Manual Games, exe choices and settings are in `games.json`, which GPM keeps next to its exe, or in `%APPDATA%\GPM` when it cannot write to that folder. Both versions read the same file, so you can go back by running the old exe again.

**New since v1.2.0:** Other Overrides also have the GPU and Windowed Optimizations choices.

**Not tested by hand yet:**
- Finding games from Epic, GOG, EA and Ubisoft. Only Steam was tried with a real library. If a game is missing or has the wrong exe, please open an issue; "+ Add game" works for any exe.
- Accepting and declining the Windows elevation prompt (UAC). The app was used on a PC that elevates without asking; automated tests cover both answers with a simulated prompt.

**Note:** the exe is unsigned, so SmartScreen/antivirus may warn on first
run. Exactly what GPM writes to the registry: [Safety notes](https://github.com/{repository}/blob/{version}/README.md#safety-notes).
