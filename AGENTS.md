# GPM (Game Priority Manager)

Windows app that sets per-exe CPU/IO priority via the registry (IFEO `PerfOptions`), written in Blood: `blood/` (app, tests next to the code) and `blood-probe/` (standalone effectiveness probe).

The previous version, in C#/WPF, is archived: its code is at the tag `csharp-final` (`docs/adr/0005-port-to-blood.md`). `games.json` must stay readable by v1.2.0 and v2.0.0.

## Build/test
- Blood is pinned to 0.0.26 and needs LLVM. `scripts/setup-blood.ps1 -Dir <folder>` downloads both and prints the lines that put them in the shell.
- On a machine that never built it, first `blood pkg fetch`, from `blood/`: it downloads the packages.
- `scripts/check-blood.ps1` type-checks and lints app and probe; zero findings is the norm. `git config core.hooksPath .githooks`, once per clone, runs it before each commit that touches them.
- `blood test --frozen` from `blood/` or `blood-probe/` (`-k NAME` for some). It passes even when `main()` does not compile: run the check too.
- `scripts/build-blood.ps1` builds `publish/blood/gpm.exe`; `-Out <exe>` puts it elsewhere, `-Probe` builds the probe.
- Before writing `.blood` code or opening the real window, read `docs/blood.md`: how the app fits together, the test harness, and what Blood and its `ui` do unexpectedly.

## Gotchas
- `games.json` sits next to the exe (fallback `%APPDATA%\GPM`) and caches detected games **and their resolved `ExePath`**; rescan or delete it to force a fresh resolve.
- Never background a whole-filesystem `find /` on this machine — it can run indefinitely and locks whatever directory it's currently traversing, which can later block unrelated `git worktree remove`/deletes. Use Glob instead.

## Domain invariants
- CPU priority dwords: Idle=1, BelowNormal=5, Normal=2, AboveNormal=6, High=3. **Realtime (4) is forbidden everywhere.** IO: 0-3 (Very Low/Low/Normal/High).
- Registry writes touch ONLY two things — never any other value or key:
  - `CpuPriorityClass`/`IoPriority` under `<exe>\PerfOptions` (IFEO, HKLM, elevated worker).
  - The `GpuPreference`/`SwapEffectUpgradeEnable` tokens inside the `<full exe path>` value of `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` (unelevated, written by the app itself, never by the worker). Every other token and value in there is preserved; "default" removes the token. See `docs/adr/0001-graphics-preference-keyed-by-path.md`.
- Priority overrides are keyed by lowercase exe filename (IFEO is path-blind); Graphics Preferences are keyed by full exe path. Vocabulary: `GLOSSARY.md`.
- UI: Blood's `ui`. No tray, no background process.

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
