# Known Programs: where each exe comes from

One row for each entry of `blood/programs/known.blood`, updated before each release (`docs/release.md`, step 0).
Paths are relative to the folder of the program. "Zip" is the list of files in a release zip, which was not
extracted or run. The date is when the source was read; one in the source is its own.

| Name | Exe that runs the game | Exe the user opens | Source | Date |
|---|---|---|---|---|
| GTA VI (LarpMoreBetter) | `larp.exe` | `larp-launcher.exe` | https://github.com/larp-more-better/larp-more-better: zip of `v0.9.1` (only the launcher: its setup makes the other); `docs/releases.md` L7; `launcher/apps/larp-launcher/src/launch.rs` L281-283 | 2026-12-29 |
| GTA VI (LarpMoreBetter), up to about v0.8 | `bin\larp.exe` | `larp-launcher.exe` | The same project: `launcher/recomplauncher.json` (`start.program`, 2026-12-20); `apps/larp/Cargo.toml` L14-15; `launch.rs` L808 (2026-12-26) | 2026-12-29 |
| GTA VI (Vodka Continued) | `vodka-continued.exe` | `vodka-continued-launcher.exe` | https://github.com/vodka-continued-build/vodka-continued: `README.md` L51 (2026-12-27) | 2026-12-29 |
| GTA VI (Darner) | `darner.exe` | `darner.exe` | The project's Radicle repository: `apps/darner/Cargo.toml` (`name = "darner"`) | 2026-12-29 |
| Bloodborne (Supermedo) | `bin\bb-probe.exe`; in Seamless co-op `bin\bb-probe-seamless.exe`, which has no row | `Bloodborne.exe` or `Play Bloodborne.exe` | https://github.com/Supermedo/bloodborne_pc: zip of `windows-v1.9.9`; `launcher/bbport_display.py` L179-182; `launcher/bbport_benchmark.py` L229; `README.md` L154 | 2026-12-29 |
| Bloodborne (Lantern Engine) | `engine\out\bb-probe.exe` | `Lantern Engine.exe`, `Bloodborne Launcher.exe` or `Bloodborne.exe` | https://github.com/Awakenchan/LanternEngine: zip of `v0.9.43`; `README.md` L14-15 (2026-11-04); `launcher/windows/LanternLauncher/Core/Paths.cs` L7-9 and L136; `engine/start/main.cpp` L813 (2026-12-07) | 2026-12-29 |
| Ocarina of Time (Ship of Harkinian) | `soh.exe` | `soh.exe` | https://github.com/HarbourMasters/Shipwright: zip of `9.3.3`; `soh/CMakeLists.txt` L109 and L240 | 2026-12-29 |
| Majora's Mask (2 Ship 2 Harkinian) | `2ship.exe` | `2ship.exe` | https://github.com/HarbourMasters/2ship2harkinian: zip of `5.0.1` (2026-08-25) | 2026-12-29 |
| Majora's Mask (Zelda 64: Recompiled) | `Zelda64Recompiled.exe` | `Zelda64Recompiled.exe` | https://github.com/Zelda64Recomp/Zelda64Recomp: zip of `v1.2.2` (2025-08-27) | 2026-12-29 |
| Star Fox 64 (Starship) | `Starship.exe` | `Starship.exe` | https://github.com/HarbourMasters/Starship: zip of `v2.0.0` (2025-05-25); `.github/workflows/main.yml` L65 | 2026-12-29 |
| Mario Kart 64 (SpaghettiKart) | `Spaghettify.exe` | `Spaghettify.exe` | https://github.com/HarbourMasters/SpaghettiKart: zip of `1.0.0` (2026-02-25) | 2026-12-29 |
| Twilight Princess (Dusklight) | `dusklight.exe` | `dusklight.exe` | https://github.com/TwilitRealm/dusklight: zip of `v2.0.4` (2026-12-18); `CMakeLists.txt` L374 | 2026-12-29 |
| Sonic Unleashed (Unleashed Recompiled) | `UnleashedRecomp.exe` | `UnleashedRecomp.exe` | https://github.com/hedge-dev/UnleashedRecomp: zip of `v1.0.3` (2025-04-03); `UnleashedRecomp/CMakeLists.txt` L289 | 2026-12-29 |
| shadPS4 | `shadPS4.exe` | `shadPS4.exe` | https://github.com/shadps4-emu/shadPS4: zip of `v.0.22.0` (2026-12-23) | 2026-12-29 |
| RPCS3 | `rpcs3.exe` | `rpcs3.exe` | https://github.com/RPCS3/rpcs3: `.ci/deploy-windows-clang.sh` L19-20; `CMakeLists.txt` L10 and L133 | 2026-12-29 |
| PCSX2 | `pcsx2-qt.exe` | `pcsx2-qt.exe` | https://github.com/PCSX2/pcsx2: `pcsx2-qt/CMakeLists.txt` L7 (2026-11-07) | 2026-12-29 |
| DuckStation | `duckstation-qt-x64-ReleaseLTCG.exe` | `duckstation-qt-x64-ReleaseLTCG.exe` | https://github.com/stenzek/duckstation: zip of `latest`, `duckstation-windows-x64-release.zip` | 2026-12-29 |
| PPSSPP | `PPSSPPWindows64.exe` | `PPSSPPWindows64.exe` | https://github.com/hrydgard/ppsspp: zip of `v2.0.2` (2026-12-22) | 2026-12-29 |
| Dolphin | `Dolphin.exe` | `Dolphin.exe` | https://github.com/dolphin-emu/dolphin: `Source/Core/DolphinQt/CMakeLists.txt` L666-668 (2026-12-26) | 2026-12-29 |
| Cemu | `Cemu.exe` | `Cemu.exe` | https://github.com/cemu-project/Cemu: zip of `v2.6` (2025-02-06) | 2026-12-29 |
| Ryujinx | `Ryujinx.exe` | `Ryujinx.exe` | https://git.ryujinx.app/projects/Ryubing, where the project goes on: zip of `1.4.0`, `ryujinx-1.4.0-win_x64.zip` | 2026-12-29 |
| xemu | `xemu.exe` | `xemu.exe` | https://github.com/xemu-project/xemu: zip of `v0.8.141` (2026-12-15) | 2026-12-29 |
| Xenia | `xenia.exe` | `xenia.exe` | https://github.com/xenia-project/xenia: `.appveyor.yml` L51 and L59 (2022-01-30). Not Xenia Canary, which is another project | 2026-12-29 |
| RetroArch | `retroarch.exe` | `retroarch.exe` | https://github.com/libretro/RetroArch: `Makefile.win` L1 (2026-12-21); `pkg/msvc/packaging/package-arm64.ps1` L42 | 2026-12-29 |
