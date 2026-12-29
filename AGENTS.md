# GPM (Game Priority Manager)

Windows app that sets per-exe CPU/IO priority via the registry (IFEO `PerfOptions`). Two versions of the same app, sharing `games.json`:
- v2, in Blood (official since v2.0.0): `blood/` (app, tests next to the code) and `blood-probe/` (standalone effectiveness probe).
- v1, in C#/WPF (previous version, only fixes if any, to be removed, see `docs/adr/0005-port-to-blood.md`): `GamePriorityManager.sln` — `GPM.Core` (logic), `GPM.App` (WPF UI), `GPM.Probe` (the same probe), `GPM.Core.Tests` (xUnit).

## Build/test: Blood
- Blood is pinned to 0.0.26 and needs LLVM. `scripts/setup-blood.ps1 -Dir <folder>` downloads both and prints the lines that put them in the shell.
- On a machine that never built it, first `blood pkg fetch`, from `blood/`: it downloads the packages.
- `scripts/check-blood.ps1` type-checks and lints app and probe; zero findings is the norm. `git config core.hooksPath .githooks`, once per clone, runs it before each commit that touches them.
- `blood test --frozen` from `blood/` or `blood-probe/` (`-k NAME` for some). It passes even when `main()` does not compile: run the check too.
- `scripts/build-blood.ps1` builds `publish/blood/gpm.exe`; `-Out <exe>` puts it elsewhere, `-Probe` builds the probe.
- Before writing `.blood` code or opening the real window, read `docs/blood.md`: how the app fits together, the test harness, and what Blood and its `ui` do unexpectedly.

## Build/test: C#
- `dotnet --list-sdks` - verify the SDK (not just runtimes) is present before assuming `dotnet build`/`test` work; targets `net10.0-windows`.
- `dotnet build GamePriorityManager.sln -c Release`
- `dotnet test tests/GPM.Core.Tests -c Release --no-build`
- Registry tests run without admin: unique key per test class under `HKCU\Software\GPM-Test\...`, deleted on Dispose.

## Gotchas
- `GPM.Core.Registry` is a namespace in this codebase, so an unqualified `Registry.CurrentUser` inside `GPM.Core.*` resolves to that sibling namespace instead of `Microsoft.Win32.Registry` (CS0234). Always fully-qualify: `Microsoft.Win32.Registry.CurrentUser`.
- `git worktree remove` under `.worktrees/` can fail with "Device or resource busy" after `dotnet build`/`test` — leftover MSBuild node-reuse `dotnet.exe` server processes hold locks in that worktree's `bin`/`obj`. Check `Get-CimInstance Win32_Process` for stale `dotnet.exe` before assuming it's stuck.
- `games.json` sits next to the exe (fallback `%APPDATA%\GPM`) and caches detected games **and their resolved `ExePath`**; rescan or delete it to force a fresh resolve.
- See a change in the real C# app (or the user asks to open it): `scripts/smoke.ps1` after a Release build. It relaunches the app and prints window state plus any `.NET Runtime` crash stack.
- `Strings.Designer.cs` is regenerated from `Strings.resx` by the build; edit only the `.resx`.
- Never background a whole-filesystem `find /` on this machine — it can run indefinitely and locks whatever directory it's currently traversing, which can later block unrelated `git worktree remove`/deletes. Use Glob instead.

## Domain invariants
- CPU priority dwords: Idle=1, BelowNormal=5, Normal=2, AboveNormal=6, High=3. **Realtime (4) is forbidden everywhere.** IO: 0-3 (Very Low/Low/Normal/High).
- Registry writes touch ONLY two things — never any other value or key:
  - `CpuPriorityClass`/`IoPriority` under `<exe>\PerfOptions` (IFEO, HKLM, elevated worker).
  - The `GpuPreference`/`SwapEffectUpgradeEnable` tokens inside the `<full exe path>` value of `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` (unelevated, written by the app itself, never by the worker). Every other token and value in there is preserved; "default" removes the token. See `docs/adr/0001-graphics-preference-keyed-by-path.md`.
- Priority overrides are keyed by lowercase exe filename (IFEO is path-blind); Graphics Preferences are keyed by full exe path. Vocabulary: `GLOSSARY.md`.
- UI: Blood's `ui` in v2; WPF-UI in v1 (`FluentWindow`, `SystemThemeWatcher` for OS dark/light). No tray, no background process.

## Conventions
- Commits: conventional prefixes (`feat:`/`test:`/`chore:`), never a `Co-Authored-By` trailer.
- Release: `docs/release.md`.

## Agent skills

### Issue tracker

Local markdown under `.scratch/<feature>/` (spec + one file per ticket). See `docs/agents/issue-tracker.md`. `docs/superpowers/` is the frozen MVP history, not a work queue.

### Triage labels

Default vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) as a `Status:` line. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` + `docs/adr/` at the root. See `docs/agents/domain.md`.
