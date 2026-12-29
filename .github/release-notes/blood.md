**GPM — Game Priority Manager** {version}

A beta of GPM v2: the same app rewritten in [Blood](https://github.com/anomalyco/blood) as one small native exe, without the .NET runtime. Download `GPM-{version}.exe` and run it — nothing to install. For the stable version, take the release marked "Latest".

| | |
|---|---|
| Size | {size} |
| SHA256 | `{sha256}` |

**Requirements:** 64-bit Windows and a graphics card and driver with Direct3D 12. AVX2 is not needed.

**Coming from v1.2.0:** put the new exe in the same folder as the old one. Your Manual Games, exe choices and settings are in `games.json`, which GPM keeps next to its exe, or in `%APPDATA%\GPM` when it cannot write to that folder. Both versions read the same file, so you can go back by running the old exe again.

**New since v1.2.0:** Other Overrides also have the GPU and Windowed Optimizations choices.

**Not tested on real installs:** finding games from Epic, GOG, EA and Ubisoft. Only Steam was tried with a real library. If a game is missing or has the wrong exe, please open an issue; "+ Add game" works for any exe.

**Note:** the exe is unsigned, so SmartScreen/antivirus may warn on first
run. Exactly what GPM writes to the registry: [Safety notes](https://github.com/{repository}/blob/{version}/README.md#safety-notes).
