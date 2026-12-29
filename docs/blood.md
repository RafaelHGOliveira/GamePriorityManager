# Working on the Blood app

What the code and `blood --help` do not say. Verified on Blood 0.0.26, which is pre-alpha: check a line
again after an upgrade. The compiler's sources (`std`, `pkg/ui`, `docs/guide`) are the reference:
https://github.com/anomalyco/blood, tag `v0.0.26`.

## Shell

Where Blood and LLVM are installed but not on `PATH` (Git Bash):

```bash
export PATH="$LOCALAPPDATA/Programs/Blood/bin:$PATH" BLOOD_CPU=x86-64
export BLOOD_CC="C:/Users/$USERNAME/AppData/Local/Programs/LLVM-23.1.7/bin/clang.exe"
```

`BLOOD_CPU=x86-64` leaves AVX2 out, as in the released exe. `check` and `lint` do without LLVM; `test`
and `build` need it. All four can run at the same time.

## How the app fits together

- `main.blood` has the window loop, and the only code that waits for results. Everything slow is a `Job`
  on another thread: one thread runs Applies and registry reads **in the order asked**, two run
  searches for games, one the search of a folder, one the file dialog, one the icons, one the web.
- `app/jobs.blood`: `on` only asks for work, `State.take_job` hands it out, `Job.run` does it and
  `State.finish` takes the result.
- `app/app.blood` has the state, the messages, `on` and `draw`. A new dropdown is a value of `Column` and an arm
  in each `match`; a new saved setting is a field of `Settings`, a line in `Settings.of` and in
  `Settings.put`, and a control in `draw_settings`.
- `programs/` finds Ports and Emulators. `known.blood` is only the list of Known Programs, `traces.blood` has a
  function for each Trace, `shortcuts.blood` reads a `.lnk`, `manifest.blood` reads Port Manifests, and
  `programs.blood` goes from a Trace, or with `in_folder` from a folder, to the program. `library/resolve.blood`
  decides which join the list.
- A new Store goes at the end of `Store` and `STORES` in `library/game.blood` and in `Store.is_new`, and its scan
  in `stores/stores.blood`. `stores/installed.blood` has the Windows list of installed programs.
- A game added by hand goes through `State.add_game` in `app/manual.blood` and `Config.add` in
  `library/manual.blood`, whatever its kind. `State.propose` asks between two exes.
- "Search folder": `programs/search.blood` looks in a number of folders and stops, and each such step is a job.
  `app/folder.blood` asks for the next one, which is how a search is cancelled, and holds what was found until no
  load, Apply or pending edit is in the way: the load of an added game drops the pending edits.
- A removed game is kept in `removedGames`, and `library/removed.blood` decides what counts as the same game.
- Suggested Games: a scan keeps what `unidentified_games` in `programs/programs.blood` gives in `unidentifiedExes`, and
  every load picks from it which to offer (`library/suggested.blood`). Dismissed ones are in `dismissedExes`.
  The section is `app/suggested.blood`.
- The update notice is `app/update.blood`; `update/release.blood` reads GitHub's answer. Whatever needs the network is
  a `WebAsk` and goes through the `Web` service (`win/web.blood`). The version of the running exe is `version` in
  `package.blood`: Blood does not give it to the code, so `own_version` in `win/launch.blood` reads it from the exe.
- The update itself is `update/install.blood`: the download stays in memory, and one step on the web thread swaps the
  files and starts the new exe. During that step the window takes no input, and after it this process writes
  `games.json` no more. Whatever must not be cut by a restart (an edit, a job, a dialog) needs a reason in
  `State.update_wait`, or for a panel a place in `State.has_panel`. Call `take_web` after `take_job`: it looks at both
  right before the swap. To see a real exe update: "Try an update" in `docs/release.md`.
- A panel that opens from the result of a job has no `Cmds` to focus with: `State.wanted_focus`.
- Colours come from `s.palette()`. Look at new UI in both themes.

## Tests

- App tests are in the namespace `gpm.app.app_tests`; `Running` in `app/app_tests.blood` drives the real UI
  without a window. `Running.job` and `Running.end` choose the order in which background work ends.
- `gpm.win.Registry.Memory`, `ElevatedWorker.InProcess`, `Web.Memory` and `std.sys.MemFs` are the fakes.
  `MemoryRegistry.deny` and `lock` make the registry refuse. In `MemFs` the parent folder must exist, and it has
  file ids and locks but never runs out of room or refuses a rename: `Fs.Breaking` in `app/install_tests.blood` does.
- `std.sys.Host` in a test reads real files, from `blood/`.
- Without a window `ui` measures 7.8 points for each character, and no test sees a stale frame.
- The icon test with 600 games can reach its 30 s limit when several suites run at once: run it alone.
- In `games.json`, `store` is a number (Manual is 5; Port, 6, and Emulator, 7, are only in `foundPrograms` and
  `removedGames`; Battle.net, 8, and Rockstar, 9, only in `newStoreGames`). A name there makes the app fall
  back to defaults without a word.

## The real window

It opens on the user's screen, so ask first. `scripts/drive-window.ps1` clicks, types and takes shots without
taking the focus.

An Apply there changes the user's real settings. Before driving one, make a throwaway build with both of
these changed, and commit neither:

- **CPU and I/O**: a worker that writes nothing. The real one writes to `HKLM`, at once where the PC
  elevates without a prompt, and so can `ElevatedWorker.InProcess` with the app's live registry.
- **GPU and Windowed**: `gpm.graphics.key()`, pointed at a key under `HKCU\Software\GPM-Test\`. These do not
  go through the worker: the app itself writes the real `UserGpuPreferences`, and never with a prompt.

## Language

- Text: `"${x}"` and `"$name"` interpolate; `{` needs no escape and `\{` is an error. `r#"..."#` is raw.
- There is no file embedding. Files in the repo are checked out with CRLF: normalise before comparing.
- A slice has no `.contains`; `Vec` does. `derive(Clone)` is refused, because it is automatic.
- A `priv` method stays in its file. A `priv` function or constant does not: the other files of the
  namespace can use it, and two of them cannot both have one of the same name. With neither `priv`
  nor `pub`, an item is visible to its namespace and the tests of it.
- A view of a parameter needs `.clone()` before it goes to a service.
- `catch` must cover every error the `try` can raise. `Vec.remove` and `Vec.pop` fail with `std.NotFound`.
- A service used on another thread must be `shareable`: `Fs` and `Clock` are, `Env` is not.
- COM methods are called by address, so `std.Unsafe` is the outermost `provide` of `main`.
- New Win32 functions and libraries are declared in `blood/package.blood`; then `blood pkg lock`.
- `ui.desktop` does not link on Windows.

## `ui`

- `View.on_input*` and `on_key` go to the element closed last. `on_input*` makes it a stop for
  Tab, `on_key` alone does not; `skip_silent_stop` passes the stops with nothing to press.
- Tab and `cmds.focus` skip what is scrolled out: scroll first, focus after a frame (`State.reveal`).
- `ui.DISABLED` takes the focus away: use opacity and `describe`.
- The select menu and the tooltip of `ui.kit` are cut by the list. `app/menu.blood` has layers of its own.
- Text wraps and has no ellipsis: `cut_to_fit`.
- State changed outside a message needs `State.stale`, or nothing is drawn.
- Windows can refuse a frame: present again while `sh.has_pending_submit()`.
- `ui` goes through every element of the window at each turn of the wheel, on screen or not. `app/rows.blood`
  draws only the rows in view, which works because all have the same height. The budget is 1 ms of
  work per frame with 200 rows.
- `rect_of` searches every element and is `.None` for a row that is not drawn: `row_top` for rows.
- At most 256 images.
- `describe_live_polite` does nothing on Windows: a screen reader says new text only when it gets there.
