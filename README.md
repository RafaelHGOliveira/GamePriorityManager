# GPM — Game Priority Manager

A Windows desktop app that sets **per-executable CPU and I/O priority** for your
games, so a background process can't starve the game you're actually playing.
It works by writing Windows' [Image File Execution Options (IFEO)](https://learn.microsoft.com/en-us/windows-hardware/drivers/debugger/image-file-execution-options)
`PerfOptions` keys — the same mechanism the OS itself uses — so the priority is
applied by Windows every time the exe launches, with **no background process, no
tray icon, and nothing running while you game.**

GPM finds your installed games by itself (Steam, Epic, GOG, Battle.net, EA, Ubisoft,
Rockstar), and also **native PC ports made by fans and emulators**, which no store
lists. You pick a priority per game from a simple list, and GPM applies it with a
single elevation prompt. It can also pick the GPU each game runs on.

## Download

Get the [latest release](https://github.com/Rafaelh9siX/GamePriorityManager/releases/latest):
`GPM.exe`, one native exe of about 3 MB, written in
[Blood](https://github.com/anomalyco/blood), with nothing to install.

### Requirements

- 64-bit Windows, with a graphics card and driver that support **Direct3D 12**.
  Without it GPM cannot open its window, and says so.
- AVX2 is not needed.

### Updates

From v2.1.0 on, **GPM contacts GitHub each time it opens**, once, to ask for the
latest release of this repository. There is no setting to turn that off. It uses no
account and sends nothing about you or your games; as with any download, GitHub sees
your IP address. Without internet, GPM opens as usual.

If there is a newer version, GPM says so and links to what changed. It downloads and
installs it only when you click, and checks the file against the SHA-256 that GitHub
gives for it. Then GPM restarts as the new version, in the same folder and with the same
file name, so shortcuts keep working. Your `games.json` stays as it is. With changes you
have not applied, or while GPM is busy, it says what to do first. If GPM cannot write to
its own folder, it gives you only the link. If anything goes wrong, the version you have
stays, and GPM says why.

If the PC loses power in the instant when the files change places, the folder can be left
without `GPM.exe`. Both versions are there, whole: rename `GPM.exe.gpm-<numbers>.new` (the
new one) or `.old` (the one you had) to `GPM.exe`.

**v2.0.0 does not have this**: replace it by hand, once. Close GPM, put the new
`GPM.exe` in the same folder, delete `GPM-v2.0.0.exe` and keep the `games.json` next
to it. A shortcut to the old exe has to be made again.

### The old version (v1)

The first GPM was written in C# / WPF and carries the .NET runtime, about 140 MB.
It is archived and gets no more fixes. Take
[v1.2.0](https://github.com/Rafaelh9siX/GamePriorityManager/releases/tag/v1.2.0) only
for a PC without Direct3D 12. Its code is at the tag
[`csharp-final`](https://github.com/Rafaelh9siX/GamePriorityManager/tree/csharp-final).

### Moving from v1.2.0 to v2, and back

Put the new exe **in the same folder** as the old one. Your Manual Games, exe
choices, settings and the record of what GPM changed are in `games.json`, which
both versions keep next to their exe, or in `%APPDATA%\GPM` when they cannot
write to that folder. Both read and write the same format, so to go back you only
run the old exe again. ⚙ in v1 and **Settings** in v2 show where the file is.

The priorities themselves are in Windows, not in GPM: they stay whichever version
you use, or if you delete both.

### What was not tested by hand

- Steam was tried with a real library, and Battle.net with one game (World of
  Warcraft). Finding games from **Epic, GOG, EA, Ubisoft and Rockstar** was tested
  with made-up data, never with a real installation of those stores. If a game is
  missing there or has the wrong exe, use **+ Add game**, and please open an issue.
- Four **ports** were found on a real PC. The other ports, and all the **emulators**,
  are recognised by the exe names in their projects' own sources, and were not tried
  installed.
- **The elevation prompt (UAC)**: the app was used on a PC that elevates without
  asking. Accepting and declining were tested only with a simulated prompt.

## How it works

### Finding games

GPM reads what the stores leave on the PC: their own files, and Windows' list of
installed programs. Ports and emulators are in no store, so for them it follows what
Windows already knows, and does not search your drives by itself:

- the exes that Windows' Game Mode recognised as games;
- the exes that have a setting in Windows' Graphics page;
- the shortcuts on the desktop and in the Start menu.

A program found that way joins the list when GPM knows it (the list is in
[`known.blood`](blood/programs/known.blood) and grows with each release) or when its
folder has a `recomplauncher.json`, which many ports bring. Something else that Windows
recognised as a game is only suggested, below the list. **Search folder** looks for
ports and emulators in a folder you pick. All of this only reads, and stays on your PC.

The priority of an emulator reaches every game it runs: Windows sees one exe.

### Setting the priority

Windows lets you attach performance options to any executable via a registry key
under:

```
HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\<exe>\PerfOptions
```

GPM writes **only** two values there — `CpuPriorityClass` and `IoPriority` — for
the exes you choose. Because IFEO is keyed by the *filename* (path-blind), the
override follows the game regardless of where it's installed. Windows reads
these values on process start, so once set, GPM does not need to run.

Writing under `HKLM` requires administrator rights, so GPM launches a short-lived
elevated worker (`--apply`) only at the moment you apply changes — the main UI
runs unelevated.

### Priority values

| CPU class     | Value | | I/O priority | Value |
|---------------|-------|-|--------------|-------|
| Idle          | 1     | | Very Low     | 0     |
| Below Normal  | 5     | | Low          | 1     |
| Normal        | 2     | | Normal       | 2     |
| Above Normal  | 6     | | High         | 3     |
| High          | 3     | | | |

> **Realtime (CPU value 4) is deliberately unsupported** — it can starve system
> processes and destabilize Windows.

## Features

- **Automatic game detection** across Steam, Epic Games, GOG, Battle.net, EA app,
  Ubisoft Connect and Rockstar (the last three are best-effort, and off until you turn
  them on).
- **Ports and emulators** — native PC ports such as Ship of Harkinian or Zelda 64:
  Recompiled, and emulators such as RPCS3, PCSX2 or Dolphin, join the list by themselves.
  Remove one and it stays away.
- **Suggested games** — what Windows recognised as a game and GPM cannot identify, to
  add or dismiss.
- **Search folder** — finds ports and emulators in any folder, and asks which copy you
  use when there are several.
- **Executable resolution** — finds the real game exe (not the launcher/crash
  handler) using a known-games list plus heuristics, and asks you when unsure.
- **Manual games** — add any exe by hand for titles the scanner misses. Pick the
  launcher of a port, and GPM offers the exe that runs the game.
- **Updates with one click** — see [Updates](#updates).
- **Per-game CPU + I/O priority** chosen from a plain dropdown.
- **Per-game GPU and windowed optimizations** — the same setting as Windows'
  Graphics page, applied without elevation.
- **Other overrides** — see and clean up priorities set for exes that are not in
  the list, whoever set them, and set their GPU.
- **Single elevation prompt** — changes are batched and applied by one short-lived
  elevated worker; nothing stays resident.
- **Light and dark** — follows the Windows theme, or stays on the one you pick.

## Project layout

| Folder | What it is |
|---|---|
| `blood/` | The whole app, with its tests next to the code. |
| `blood-probe/` | Standalone tool that prints a process's *effective* CPU/IO priority — used to verify Windows actually honors the overrides. |
| `scripts/` | Building and packaging. |
| `docs/` | Release procedure, manual smoke test and decision records (`adr/`). |

## Build & test

Registry tests run without admin: they use keys of their own under
`HKCU\Software\GPM-Test\...` and delete them.

Requires, on 64-bit Windows:

- **Blood 0.0.26**, exactly: Blood is pre-alpha and other versions may not build GPM.
- **LLVM** (`clang.exe` and `lld-link.exe`). Every build so far used 23.1.7.
- The **MSVC libraries and the Windows SDK**, from Visual Studio or its Build
  Tools ("Desktop development with C++").

`scripts/setup-blood.ps1` downloads the first two into a folder, checks their
SHA-256 and prints the two lines that make the current shell use them. It needs
PowerShell 7.4+ and [`zstd`](https://github.com/facebook/zstd/releases) on
`PATH`, and installs nothing.

```powershell
./scripts/setup-blood.ps1 -Dir <folder>   # then run the lines it prints
$env:BLOOD_CPU = 'x86-64'                 # no AVX2, as in the released exe

cd blood
blood pkg fetch
blood test --frozen
cd ..

./scripts/build-blood.ps1                 # publish/blood/gpm.exe
./scripts/build-blood.ps1 -Probe          # publish/blood/gpm-probe.exe
```

## Building a release

See [`docs/release.md`](docs/release.md). A GitHub Actions workflow builds, tests
and publishes from a version tag, and `-beta` at the end makes it a pre-release.
Run by hand it only rehearses, and keeps what it would publish as an artifact.

The exes are unsigned and write to `HKLM`, so SmartScreen or an antivirus may
flag them. Each release lists the SHA-256 of its exe.

## Verifying it actually works

Setting a registry value is one thing; getting Windows to *honor* it is another.
The probe exists to confirm the effect: give its exe an override and it prints the
real, effective CPU and I/O priority of its own process. See
[`docs/manual-smoke-test.md`](docs/manual-smoke-test.md) for the test, by a person
with admin rights, of the whole app on a real machine.

Whether Windows honors an I/O priority of **High** set this way is not confirmed
yet; that test settles it.

## Safety notes

GPM writes exactly two things in the registry — never any other value or key:

- `CpuPriorityClass` and `IoPriority` under an exe's IFEO `PerfOptions` subkey
  (HKLM), keyed by the lowercase exe filename. Applying these prompts for
  elevation (UAC); removing an override deletes exactly those values, and the
  keys that this leaves empty.
- The `GpuPreference` and `SwapEffectUpgradeEnable` tokens inside the exe's
  full-path value in `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` (the
  same setting as Windows' Graphics settings page). Written without elevation;
  every other token there is left untouched.

The elevated worker is short-lived and runs only when you apply CPU/IO changes.
It checks every change again itself, and refuses the whole batch if one is not
allowed.

## Support

<a href="https://buymeacoffee.com/rafaelh9six"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" height="42"></a>
<a href="https://ko-fi.com/rafaelh9six"><img src="https://storage.ko-fi.com/cdn/kofi2.png?v=3" alt="Support me on Ko-fi" height="42"></a>

## License

Copyright © 2026 Rafael H. G. Oliveira. Licensed under the
[PolyForm Noncommercial License 1.0.0](LICENSE) — you may use, modify, and
distribute this software for **noncommercial purposes** only. Commercial use
requires a separate license from the author.
