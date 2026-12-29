# GPM manual smoke test — YYYY-MM-DD

> **Status: NOT YET RUN.** For the Blood app (v2) and its probe. It needs a person with admin rights
> at a real Windows desktop: a real UAC prompt, a mouse, a keyboard and eyes. No agent can run it.
> Fill it in, then commit it. Tick a box only when what follows "**See:**" is what happened; write
> anything else in "Findings".

| | |
|---|---|
| Tester, date | |
| Exe, SHA-256 | |
| Commit it was built from | |
| Windows version, display scaling, graphics card | |
| `ConsentPromptBehaviorAdmin` where part 3 ran | |

Parts 1 to 9 can be done on different days, but in order: some use what an earlier one left.
Use the probe and its copies for every Apply. Leave the rows of your own games as they are.

## Part 0: Prepare

**Files.** Take the exe from a release rehearsal ([release.md](release.md)) and the probe from the
`gpm-blood` artifact of the `ci` run of the same commit, or build both (README, "Build & test").

```powershell
$dir = 'C:\gpm-test'                      # any folder you can write to; keep this window open
New-Item -ItemType Directory $dir, "$dir\a", "$dir\b", "$dir\backup"
Copy-Item <downloaded exe> "$dir\gpm.exe"
Copy-Item <downloaded probe> "$dir\gpm-probe.exe"
Copy-Item "$dir\gpm-probe.exe" "$dir\other-probe.exe"
Copy-Item "$dir\gpm-probe.exe" "$dir\a\game.exe"
Copy-Item "$dir\gpm-probe.exe" "$dir\b\game.exe"
Get-FileHash "$dir\gpm.exe"               # must be the SHA-256 in release-notes.md
```

**Backup.** To compare with at the end, and to go back to if something goes wrong:

```powershell
$ifeo = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
$gpu  = 'HKCU\Software\Microsoft\DirectX\UserGpuPreferences'
reg export $ifeo "$dir\backup\ifeo.reg"
reg export $gpu "$dir\backup\gpu.reg"     # an error here only means that there are none yet
Copy-Item "$env:APPDATA\GPM" "$dir\backup\appdata" -Recurse -ErrorAction SilentlyContinue
```

**UAC.** Find out whether this PC asks at all:

```powershell
reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System /v ConsentPromptBehaviorAdmin
```

With `0x0` Windows elevates administrators **silently**: accepting and declining cannot be tested
here. Do part 3 where the prompt appears: another PC, a virtual machine with Direct3D 12, or a
standard account on this PC. The other parts can stay here. The default of Windows is `0x5`.

- [ ] Known where part 3 will run, and written in the table above

## Part 1: First start and finding games

- [ ] Start `gpm.exe` by double click. **See:** the window opens with GPM's icon in the title bar and
      the taskbar, and no console window. SmartScreen may warn first, because the exe is unsigned.
- [ ] Look at the first seconds. **See:** "Scanning stores..." at the bottom, then your installed games
      sorted by name, each with its icon, Store and exe.
- [ ] Compare with the Stores themselves. **See:** no game missing, and no tool, runtime or
      redistributable listed as a game. Write which Stores are installed here: `__`
- [ ] Look for your ports and emulators, and for the Battle.net games. **See:** one row for each port ("Port") and
      emulator ("Emulator"), on the exe that runs the game and not its launcher, and one for each installed edition
      of a Battle.net game, without the Battle.net client. Installed here: `__`
- [ ] Look in the folder. **See:** `games.json` next to `gpm.exe`.
- [ ] Close and start again. **See:** the list at once, without "Scanning stores...".
- [ ] Press Rescan. **See:** "Scanning stores..." again, Rescan faded until it ends, the same list.
- [ ] Type part of a name in the search. **See:** only the names with it. Clear it: all of them again.
- [ ] Settings: turn on "Beta sources (EA, Ubisoft, Rockstar)", then Rescan. **See:** games of these Stores
      if they are installed, otherwise the same list and no error. EA/Ubisoft/Rockstar installed here: yes / no
- [ ] If there is "Suggested games" below the list, open it. **See:** games that Windows recognised and that are not
      in the list, each with its path. Dismiss one: it stays away after a Rescan and a restart. Add another: it is in
      the list with the Store "Manual" and an x. Without any left the section is gone. None here: write "none".
- [ ] Close the window. **See:** `Get-Process gpm*` lists nothing, and there is no tray icon.

## Part 2: The exe dialog, with a real mouse

- [ ] Click "+ Add game". **See:** the Windows file dialog in front of GPM, showing only folders and
      `.exe` files ("Programs (*.exe)").
- [ ] Click on GPM behind the dialog, and wait 10 seconds. **See:** GPM takes no input, but does not turn
      white or say "Not Responding".
- [ ] Drag the dialog around over GPM. **See:** no trails of it stay on GPM's window.
- [ ] Press Cancel; open it again and close it with its X. **See:** nothing added, no message, and
      "+ Add game" still works.
- [ ] Double click `gpm-probe.exe` in it. **See:** a row "gpm-probe" with the Store "Manual" and an x.
- [ ] Add `other-probe.exe`, `a\game.exe` and `b\game.exe` too, by selecting and pressing Open.
      **See:** two rows "game", each with a link and a warning triangle next to the exe.
- [ ] Hold the mouse on the link, then on the triangle. **See:** the explanation of each, whole and inside
      the window; it goes away when the mouse leaves.
- [ ] Press "Verify exe" on a row that has it. **See:** the dialog opens in that game's folder. Pick an
      exe. The button goes away and the row shows that exe, also after a Rescan and after a restart.
      No row has the button: write "none".
- [ ] Add the launcher of a Port that is not in the list yet. **See:** a panel with its name, the keyboard on
      "Use <game exe>", readable in both themes. Escape adds nothing. Again, and Enter: one row, with the
      Store "Port". Add the launcher and press Enter again: "... is already in the list" at the bottom.
- [ ] Press the x of that Port. **See:** it goes away, also after a Rescan and after a restart. Add its game exe:
      it is back.
- [ ] Press the x of one "game" row. **See:** it goes away and the other one loses its link. Add it again.
- [ ] Click "Search folder". **See:** the Windows dialog in front of GPM, showing only folders. Cancel it: no
      message. Open it again and pick `C:\gpm-test`. **See:** "No Port or Emulator found in ...".
- [ ] Copy the folder of a Port that is in the list to `C:\gpm-test\copy`, and search `C:\gpm-test`. **See:** a panel
      with both folders, the one in the list marked, readable in both themes. Escape adds nothing. Again, and
      pick the copy: two rows, each with a link. Remove the copy with its x.
- [ ] Search a whole drive. **See:** the count of folders goes up at the bottom, and the list scrolls and a dropdown
      opens meanwhile. Press "Cancel search". **See:** "Search cancelled, nothing was added", at once.

## Part 3: Apply, where the UAC prompt appears

If this is another PC, do part 0 there and add the four exes in GPM first.
To look at the registry (no admin needed):

```powershell
reg query "$ifeo\gpm-probe.exe" /s
reg query $gpu /v "$dir\gpm-probe.exe"
```

**Graphics Preferences alone**

- [ ] gpm-probe: GPU "High performance". **See:** a dot at the end of the row, "1 pending" at the bottom.
- [ ] Press Discard. **See:** "Windows default" again, "0 pending". Pick "High performance" again.
- [ ] Press Apply. **See:** **no UAC prompt**, "0 pending", no dot, and `GpuPreference=2;` in the registry.
- [ ] Open Windows Settings, System, Display, Graphics. **See:** gpm-probe with high performance.

**Declined**

- [ ] gpm-probe: CPU "High" and GPU "Power saving". **See:** "2 pending".
- [ ] Press Apply and look at the prompt before answering. **See:** one prompt, for the GPM exe.
- [ ] Answer No. **See:** "Apply cancelled — GPU changes were applied, CPU/I-O changes are still pending";
      "1 pending"; CPU still shows High with the dot. In the registry: `GpuPreference=1;`, and
      nothing for `gpm-probe.exe` in the first query.
- [ ] Press Apply again, answer No. **See:** only "Apply cancelled".

**Accepted**

- [ ] Settings: turn on "Show I/O column". gpm-probe: I/O "High". Give one of the "game" rows CPU
      "Below Normal". **See:** the other "game" row changes with it, and "2 pending".
- [ ] Press Apply, answer Yes. **See:** **one** prompt for both, "0 pending", no message. In the registry:
      `CpuPriorityClass` 0x3 and `IoPriority` 0x3 for gpm-probe, `CpuPriorityClass` 0x5 for `game.exe`.
- [ ] While the prompt of a next Apply is open, wait 10 seconds before answering. **See:** behind it, GPM
      does not say "Not Responding".
- [ ] Look at the processes after an Apply. **See:** only one `gpm.exe`, and in Task Manager, Details, the
      column "Elevated" says No for it.

**Back to Default**

- [ ] `game.exe`: CPU "Default", Apply, Yes. **See:** `reg query "$ifeo\game.exe"` finds nothing: the key
      itself is gone.
- [ ] Add a token that is not GPM's, with
      `reg add $gpu /v "$dir\gpm-probe.exe" /d "AutoHDREnable=1;GpuPreference=1;" /f`. Press Rescan, set
      gpm-probe's GPU to "Windows default" and Apply. **See:** `AutoHDREnable=1;` alone is left.
      Afterwards: `reg delete $gpu /v "$dir\gpm-probe.exe" /f`, and Rescan.

## Part 4: Does Windows honour it?

On any PC where gpm-probe has CPU High and I/O High applied (part 3, or apply them here now).

- [ ] Confirm the registry first: `reg query "$ifeo\gpm-probe.exe" /s`. **See:** `CpuPriorityClass` 0x3 and
      `IoPriority` 0x3. Without this the next step proves nothing.
- [ ] Close any open probe: priorities are given when a process starts. Start `gpm-probe.exe` anew by
      double click. **See:** `CPU priority class: High`. Write the I/O line: `IO priority: __`
- [ ] While it waits for Enter, look at it in Task Manager, Details, "Base priority". **See:** High.
- [ ] Set CPU "Below Normal" and I/O "Very Low", Apply, start the probe anew. **See:** `BelowNormal`, and
      `IO priority: 0`. This tells whether I/O works at all, whatever High does. Printed: `__`
- [ ] Set both to Default, Apply, start the probe anew. **See:** `Normal` and `IO priority: 2`.

**I/O High: honoured (3) / not honoured (2)** — circle one.

If it is not honoured, the option goes away:

1. `blood/app/io.blood`: take `"High"` out of `IO_LABELS` and `.Some(3)` out of `IO_CHOICES`; both
   arrays get length 4.
2. `blood/app/io_tests.blood`: in "each row shows the I/O priority Windows has now" the value 3 now
   shows as `""`; in "each I/O option writes its value" the pair `(4, 3)` goes away. Then fix
   whatever other test still picks option 4.
3. `README.md`: the priority table, and the paragraph that says it is not confirmed.
4. Run the tests, rehearse again, and repeat this part with the new exe.

If it is honoured, only the paragraph in the README changes.

## Part 5: Other Overrides and their GPU

- [ ] other-probe: CPU "Above Normal", Apply. Then press its x. **See:** the row goes away; "Other
      overrides" at the bottom counts one more than before.
- [ ] Click "Other overrides". **See:** it opens, with `other-probe.exe`, an "i" in a circle, CPU "Above
      Normal", and a button "Find exe..." in the GPU column.
- [ ] Hold the mouse on the "i". **See:** "GPM created this override but the game is no longer detected.
      Safe to clean up."
- [ ] Press "Find exe..." and pick `gpm-probe.exe`, the wrong one. **See:** "That is not other-probe.exe:
      gpm-probe.exe", and the button is still there.
- [ ] Press it again and pick `other-probe.exe`. **See:** the message goes away and the button becomes a
      dropdown with "Windows default". Nothing is pending.
- [ ] Hold the mouse on `other-probe.exe`. **See:** "GPU settings are for" and the whole path you picked.
- [ ] Pick "High performance". **See:** the dot on that row, "1 pending". Apply. **See:** no UAC prompt, and
      `GpuPreference=2;` in `reg query $gpu /v "$dir\other-probe.exe"`.
- [ ] Restart GPM and open the section. **See:** the GPU still shows "High performance": Windows now knows
      where the exe is, so GPM does not ask again.
- [ ] Settings: "Show windowed optimizations column". **See:** the same row has that dropdown too. Pick
      "On", Apply. **See:** no prompt, and `SwapEffectUpgradeEnable=1;` next to `GpuPreference=2;`.
- [ ] Set its GPU and Windowed back to Default and Apply. **See:** the value is gone from the registry.
      CPU still shows "Above Normal".
- [ ] Set its CPU to Default and Apply. **See:** one prompt (where there are prompts), and
      `reg query "$ifeo\other-probe.exe"` finds nothing. After a Rescan the row is gone.

**More rows than fit.** In PowerShell **as administrator**:

```powershell
$k = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
1..6 | ForEach-Object { New-Item "$k\gpm-test-$_.exe\PerfOptions" -Force | New-ItemProperty -Name CpuPriorityClass -Value 2 }
```

- [ ] Rescan and open the section. **See:** the six `gpm-test-N.exe`, **without** the "i", because GPM did not
      make them; four rows at a time, with a scroll bar. Keep them for parts 6 and 7.

## Part 6: By keyboard alone

Put the mouse away. In every step, **see** at all times which control has the focus.

- [ ] **Main window.** Start GPM and press Tab again and again. **See:** the focus goes through search,
      Settings, Rescan, "+ Add game", "Search folder", then in each row on screen Verify exe, x, CPU, I/O,
      GPU, Windowed (those it has), then "Other overrides", Discard, Apply, and starts over. It never disappears.
      Shift+Tab goes the other way.
- [ ] **Search.** Type a name, clear it. **See:** the list follows, and the focus stays in the field.
- [ ] **List.** On a CPU dropdown, hold Down. **See:** the focus goes row by row in the same column to the
      last game, and the list scrolls with it. Up goes back to the first. The same in the GPU column.
- [ ] **Dropdown.** Press Enter (and, another time, Space) on one. **See:** it opens on the current option.
      Up and Down move; typing `h` goes to High; Enter picks and the focus is back on the dropdown.
      Open it again, move, press Escape. **See:** nothing changed.
- [ ] **Last row.** Open the dropdown of the last row on screen. **See:** all its options inside the window.
- [ ] **Settings.** Open it with Enter. **See:** the focus on the current theme. Tab goes through the three
      themes and the three checkboxes and stays inside the panel; Space changes a checkbox, Enter a
      theme, at once. Escape closes it, and the focus is back on Settings.
- [ ] **Exe dialog.** Enter on "+ Add game", type `C:\gpm-test\other-probe.exe`, Enter. **See:** the row
      appears, and Tab works in GPM without a click. Open it again, Escape. **See:** nothing changed.
- [ ] **Verify exe and x.** Reach both with Tab. Enter on Verify exe opens the dialog (Escape leaves it).
      Enter on the x of "other-probe" removes the row.
- [ ] **Other Overrides.** Enter opens the section; Tab goes into its rows; Down goes to the last one,
      scrolling. Enter on "Find exe..." opens the dialog; Escape leaves it. Enter on the header closes.
- [ ] **Suggested games**, if there are any. Enter opens the section; Tab goes to "Add" and "Dismiss"; Up and Down go
      through the rows. Enter on "Dismiss". **See:** the focus on the next one, or on "Other overrides" after the last.
- [ ] **Discard and Apply.** Change gpm-probe's GPU, reach Discard, Enter. **See:** "0 pending". Change it
      again, reach Apply, Enter. **See:** applied, and the focus still on Apply. Put it back the same way.
- [ ] **UAC prompt** (where it appears). Apply a CPU change and answer No with the keyboard. **See:** GPM
      in front again, and Tab goes on from Apply. Discard.

## Part 7: Looks

### Every screen in both themes

Turn on all three checkboxes in Settings. For each screen look for text or symbols that are hard to
read, borders that cannot be seen, text over text, and anything cut or outside the window. Tick when it
is fine.

| Screen | How to get it | Dark | Light |
|---|---|---|---|
| Main window | Settings, theme `dark`, then `light` | [ ] | [ ] |
| Title bar | the same; it changes with the rest | [ ] | [ ] |
| Row under the mouse, button under the mouse, button held down | mouse | [ ] | [ ] |
| Focus on search, a button, a dropdown, a checkbox | Tab | [ ] | [ ] |
| Pending dot, count, Apply button | change a GPU, then Discard | [ ] | [ ] |
| Link and triangle, and their explanations | the "game" rows | [ ] | [ ] |
| Emulator's "i", and its explanation | the row of an Emulator, if one is installed | [ ] | [ ] |
| Debugger mark, which must not look like the triangle | see below | [ ] | [ ] |
| Verify exe, x | a row that has them | [ ] | [ ] |
| Name that is cut | a long name, or a narrower window | [ ] | [ ] |
| Open dropdown: CPU, I/O, GPU, Windowed; the chosen option, and the one under the mouse | click | [ ] | [ ] |
| Settings panel, checkboxes on and off, the path at the bottom | Settings | [ ] | [ ] |
| Other Overrides, closed and open, "Find exe...", the "i" | part 5 | [ ] | [ ] |
| Suggested games, closed and open, "Add", "Dismiss" | the section, if there is one | [ ] | [ ] |
| Panel with the copies of a program | "Search folder" with two copies, see part 2 | [ ] | [ ] |
| Message at the bottom | "Find exe..." with the wrong exe, or a declined Apply | [ ] | [ ] |
| Search that finds nothing | type `zzzz` | [ ] | [ ] |
| Scroll bars | both lists | [ ] | [ ] |

For the Debugger mark, as administrator. **Do not start any `game.exe` until it is removed.** Rescan
after each line:

```powershell
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\game.exe" /v Debugger /d "C:\gpm-test\gpm-probe.exe"
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\game.exe" /f
```

The second line deletes the whole key. If `game.exe` is already in part 0's backup, skip this screen.

### Windows changes its theme while GPM is open

Windows: Settings, Personalization, Colors, "Choose your default app mode".

- [ ] GPM on `auto`. Change Windows to the other mode, without touching GPM. **See:** within about two
      seconds all of GPM changes, title bar included, with no part left in the old colours.
- [ ] The same with a dropdown open, then with the Settings panel open. **See:** they stay open and change.
- [ ] GPM on `dark`, Windows to light. **See:** GPM stays dark. On `light`, Windows to dark: stays light.
- [ ] Restart GPM in each of the three. **See:** it opens in the right colours, without a flash of the other.

### Scroll bars

The list needs more games than fit: make the window lower if it does not have them.

- [ ] Look. **See:** a bar at the right of the list, easy to notice, as tall as the part of the list that
      shows. Search for something with few results. **See:** the bar goes away; clear it: it is back.
- [ ] Turn the wheel over the list, then over the bar. **See:** both scroll, the thumb follows, and no row is
      blank or late. The same with two fingers on a touchpad, if there is one.
- [ ] Take the thumb with the mouse and drag to the end and back, also with the mouse leaving the window.
      **See:** easy to take; the list follows; it stops when the button is released.
- [ ] Click on the empty part of the bar. **See:** nothing happens. That is as intended for now; write whether
      it bothers you.
- [ ] The same in "Other overrides" with the six test rows. **See:** its bar moves only its own list.

### Size

- [ ] Drag each border and corner, smaller and larger, also with the list scrolled to its end. **See:** rows
      down to the bottom while dragging. The bar and the cut names catch up when you let go.
- [ ] Maximise and restore. **See:** the window filled, nothing left over from before.
- [ ] Make it narrower until names are cut. **See:** they end in "…"; with the mouse on one, the whole name.
- [ ] Display scaling at 150% (Windows: System, Display), restart GPM. **See:** sharp text, "…" where the room
      really ends, nothing on top of anything else.
- [ ] Click an opened dropdown's options on the last row, and outside it. **See:** the first picks, the
      second closes it and changes nothing.

## Part 8: From v1.2.0 to v2, and back

Use the released `GPM-v1.2.0.exe` ([releases](https://github.com/Rafaelh9siX/GamePriorityManager/releases)).
Never have both open at once: each writes `games.json`.

- [ ] Put it in a new folder, `C:\gpm-test\move`, and start it. Theme `dark`, I/O column on, windowed column
      on, Beta sources on. Add `gpm-probe.exe` by hand. Verify an exe if a row asks for it. Give gpm-probe
      CPU "Above Normal" and GPU "High performance", Apply. Close it.
- [ ] Copy `games.json` to the backup folder. Put the v2 exe in the same folder and start it. **See:** the
      list at once, without a scan; dark; the I/O and Windowed columns; Beta sources on; "gpm-probe" with
      "Above Normal" and "High performance"; the verified exe, without the button.
- [ ] In v2: theme `light`, add `other-probe.exe`, remove "gpm-probe". **See:** its override becomes one of the
      Other Overrides, with the "i": v2 knows that v1.2.0 made it.
- [ ] Give other-probe CPU "Idle", Apply, close v2. Start v1.2.0. **See:** light; "other-probe" with "Idle" and
      no "gpm-probe"; the same columns, verified exe and games; `gpm-probe.exe` in its Other overrides as
      left behind.
- [ ] In v1.2.0: set the CPU of both exes back to Default, Apply, close. Start v2. **See:** "Default" for
      other-probe, and no `gpm-probe.exe` in Other Overrides. Its GPU is still set, with no row to show
      it: add `gpm-probe.exe` again. **See:** "High performance". Set it to "Windows default", Apply.
- [ ] **Folder that cannot be written.** As administrator, copy both exes to `C:\Program Files\gpm-test`. Start
      each from there, normally. **See:** in both, Settings shows `%APPDATA%\GPM\games.json` as the path; a
      Manual Game added in one is in the other; no `games.json` in `Program Files`.

## Part 9: Update

With the two throwaway builds and the server of "Try an update" in [release.md](release.md). Nothing here needs an
Apply. Before each step without "again": server on, `2.1.0.exe` copied as `GPM.exe` to an empty folder, and a game
added by hand. "What's new" opens a page that GitHub does not have, because no such release exists.

- [ ] Open `GPM.exe`, server with `slow`. **See:** below the list "GPM 2.2.0 is available. This is 2.1.0.", with "Update",
      "What's new" and "Close". No other button moved when it came.
- [ ] Look at the notice, and at the steps below, in both themes. **See:** all of it easy to read, also the faded
      button and the text of a failure. Dark: `__` Light: `__`
- [ ] Press Update. **See:** the percentage goes up for about 15 s, and meanwhile the list scrolls, the search works
      and a dropdown opens. Then "Restarting as GPM 2.2.0...", the window closes and a new one opens in front.
- [ ] Look at the new one. **See:** no notice, the same theme and list, "2.2.0" in the properties of `GPM.exe`, and after
      a few seconds only `GPM.exe` and `games.json` in the folder.
- [ ] Pick a CPU for the game, do not Apply. **See:** "To update, Apply or Discard your changes.", and the faded button
      does nothing. Discard. **See:** the button is back.
- [ ] Press Update and pick a CPU while it downloads. **See:** at the end no restart, the change is still there, and
      "GPM 2.2.0 is downloaded. To restart, Apply or Discard your changes." Discard, press "Restart". **See:** 2.2.0.
- [ ] Press Update and leave Settings open until the download ends. **See:** Settings stays open. Close it and press
      "Restart".
- [ ] Press Update and close GPM while it downloads. **See:** it closes at once, and the folder has no new file.
      Open it again: still 2.1.0, and the update works.
- [ ] Server with `wrong`, then with `cut`: press Update. **See:** each time "GPM 2.2.0 was not installed: the download is
      damaged. Try again. This is still 2.1.0.", and GPM goes on. End the server and press Update. **See:** another reason.
- [ ] By keyboard: Tab to Update, Enter. **See:** the focus stays on the button while it downloads. With a screen reader
      (Windows+Ctrl+Enter), the button says "downloading", or why it is unavailable.
- [ ] Open `GPM.exe` twice and press Update in one. **See:** 2.2.0 opens. Press it in the other. **See:** "another window of
      GPM already updated it". Close that one, and open GPM again. **See:** only `GPM.exe` and `games.json` in the folder.
- [ ] Copy `2.1.0.exe` to `C:\Program Files\gpm-test\GPM.exe`, as administrator, and open it normally. **See:** no Update
      button, only "What's new" and why. Nothing new in the folder.

After the release that follows, open the one before it and update. **See:** the same, now from GitHub. SmartScreen
or the antivirus said: `__`

## Part 10: Clean up

- [ ] In GPM, set everything of the probes back to Default and Apply.
- [ ] Remove the test keys and the copies in `Program Files`, as administrator:

  ```powershell
  1..6 | ForEach-Object { Remove-Item "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\gpm-test-$_.exe" -Recurse }
  Remove-Item 'C:\Program Files\gpm-test' -Recurse
  ```

- [ ] Compare the registry with the backup, in the window of part 0. **See:** no output from the last two
      lines. Anything listed was changed by this test, or by Windows or another program meanwhile: find
      out which, and write it below.

  ```powershell
  reg export $ifeo "$dir\after-ifeo.reg"; reg export $gpu "$dir\after-gpu.reg"
  Compare-Object (Get-Content "$dir\backup\ifeo.reg") (Get-Content "$dir\after-ifeo.reg")
  Compare-Object (Get-Content "$dir\backup\gpu.reg") (Get-Content "$dir\after-gpu.reg")
  ```

- [ ] Put `%APPDATA%\GPM` back as it was (`$dir\backup\appdata`; if that does not exist, the folder was not
      there before). Then delete `C:\gpm-test` and `C:\gpm-update`.

## Not covered by this test

- Stores that are not installed where it ran. Epic, GOG, EA, Ubisoft and Rockstar were never tried on real
  installs: if one of them is installed here, say so in part 1.
- Emulators and ports that are not installed where it ran.
- A PC without Direct3D 12, where GPM should say why it cannot open.
- A processor without AVX2.
- Whether a game really runs on the chosen GPU: GPM only tells Windows.

## Findings

_(What was not as described, with the part and step. For each: fixed and tested again, or accepted by the
maintainer.)_
