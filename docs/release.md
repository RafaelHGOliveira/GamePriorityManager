# Release procedure

The tag decides what is published. `.github/workflows/release.yml` builds, tests, and creates the
GitHub Release with `GPM.exe`, its size and its SHA-256. The exe has that name in every release from
v2.1.0 on, capitals included: installed copies look for it to update (v2.0.0 has `GPM-v2.0.0.exe`).

| Tag | Published as |
|---|---|
| `v2.0.0` and later | release |
| the same, with `-beta` or `-beta.N` | pre-release |
| `v0.*`, `v1.*` | refused: the C# app is archived, its code is at the tag `csharp-final` |

## 0. Known Programs

Before the rehearsal, update the Known Programs list, `blood/programs/known.blood`: the Ports and
Emulators GPM recognises by their exe.

1. Look for new Ports: `gh search code --filename recomplauncher.json "start" --limit 100 --json repository,path`
   (a project's Port Manifest), and for new Emulators in their projects' releases.
2. Confirm each exe from the project's own source (the CMake `add_executable` or `OUTPUT_NAME`, the Cargo
   `[[bin]]`, the packaging script) or from the archive listing of a release zip under 50 MB, listed with
   `python -I -m zipfile -l`, never extracted or run. Confirm the one that runs the game, not the launcher.
   Check the Port Manifest's `start.program` and `start.opens`.
3. Record the source (file and line, or release tag) and the date in `docs/known-programs.md`, which has a row
   for each entry of the list. Leave out what you cannot confirm, and say in the release text which ones are
   missing. Do not guess an exe name.

## 1. Rehearse

A manual run does everything except creating the release, and cannot write to the repository:

```powershell
gh workflow run release.yml --ref <branch> -f version=<tag> -f rehearsal=true
gh run watch
gh run download <run id> -n release-<tag> -D rehearsal
```

The download has `GPM.exe` and `release-notes.md`, the text of the release. Read it, and compare the
SHA-256 in it with `Get-FileHash rehearsal/GPM.exe`. Check the capitals of the name with
`Get-ChildItem rehearsal`: Windows opens `gpm.exe` too, but the update does not find it on GitHub.

Always pass both `--ref` and `rehearsal=true`. Without `--ref`, GitHub runs the workflow of `main`
and builds the code there. A branch from before rehearsals existed has a workflow that
**publishes**; with `rehearsal=true` it refuses the unknown input instead.

The release is built again from the tag. The exe has come out byte for byte equal: the CI build, the
rehearsal and the release of v2.0.0 have the same SHA-256, so compare them. Do not count on it for a
build made on another PC.

The text is `.github/release-notes/blood.md`.

## 2. Test by hand

`docs/manual-smoke-test.md` needs a person with admin rights and a real UAC prompt; no agent can
run it. Run it on the rehearsed exe, and commit the filled-in checklist.

v2.0.0 was released on the maintainer's order before this test was done: they had used the app, on a
PC that elevates without a prompt. The release text says what was not tested.

### Try an update

Before a release that changes the update, let one real build update to another without publishing anything.
A normal build only accepts GitHub over TLS and has no setting for that, so this needs throwaway builds, from a
copy of the repository:

1. In `blood/win/web.blood` of the copy set `WINHTTP_FLAG_SECURE` to `0` and `HTTPS_PORT` to `8787`, and in
   `http_get` put `"127.0.0.1"` for `host` in `utf8_to_utf16_nul(host)`. **Never commit this**: a release with it
   could not update any more. A test fails on the first two.
2. Build it twice, with `version` in `blood/package.blood` at `2.1.0` and then at `2.2.0`:
   `scripts/build-blood.ps1 -Out C:\gpm-update\2.1.0.exe`, and the same with `2.2.0`.
3. `python -I scripts/serve-update.py C:\gpm-update\2.2.0.exe 2.2.0` answers like GitHub, on this PC only. With
   `slow`, `wrong` or `cut` at the end the download takes 15 s, is damaged, or stops halfway.
4. Copy `2.1.0.exe` as `GPM.exe` to a folder of its own, open it and press Update. All there is to look at is in
   part 9 of `docs/manual-smoke-test.md`.

This leaves out what only a published release shows: TLS, GitHub's redirect to the file, and SmartScreen.

## 3. Publish

**A published release reaches every user at once.** Each GPM from v2.1.0 on asks GitHub for the latest
release when it opens, and offers it. Only a pre-release is not offered.

**Never remove, rename or replace the exe of a published release.** The update downloads that file and
checks it against the SHA-256 GitHub's API gives for it (`digest`), so without the exe nobody can
update, and a replaced one breaks the update for whoever is downloading it and no longer matches the
release text. Fix a bad release with a higher version: GPM never offers the same version again, or an
older one.

Only when the maintainer orders the tag. Find the last one with `git tag --sort=-v:refname`.

1. `version` in `blood/package.blood` must be the tag's `X.Y.Z`: Windows shows it in the exe's properties, and
   GPM compares it with the latest release. An exe with a lower one would offer itself as an update for ever.
   A beta has the same three numbers as its release, so it does not offer that one.
2. Tag the commit that was tested, on `main`: `git tag <tag> <commit>`, then `git push origin <tag>`.
3. Follow it with `gh run watch`, then check with `gh release view <tag> --json isPrerelease,assets,body`
   that `GPM.exe` is there, that its `digest` is the SHA-256 in the text, and that a beta says it is a
   pre-release.

A manual run with `rehearsal=false` publishes too, but only from the tag itself (`--ref <tag>`), for
when the run of the push failed. Once the release has its exe, the workflow refuses to publish it again.

Antivirus vendors may flag new unsigned exes. The release text says so and links to what GPM writes.
