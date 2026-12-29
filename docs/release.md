# Release procedure

The tag decides what is published. `.github/workflows/release.yml` builds, tests, and creates the
GitHub Release with `GPM-<tag>.exe`, its size and its SHA-256.

| Tag | App | Published as |
|---|---|---|
| `v2.0.0` and later | Blood (`blood/`), pinned Blood, no AVX2, about 2.6 MB | release |
| `v0.*`, `v1.*` | C# (`src/`), self-contained single file, about 140 MB | release |
| either, with `-beta` or `-beta.N` | the same app | pre-release |

A `v1` release made after `v2.0.0` may take the "Latest" mark from it: check, and give it back with
`gh release edit <v2 tag> --latest`.

## 0. Known Programs

Before the rehearsal, update the Known Programs list under `blood/`: the Ports and Emulators GPM
recognises by their exe.

1. Look for new Ports: `gh search code --filename recomplauncher.json "start" --limit 100 --json repository,path`
   (a project's Port Manifest), and for new Emulators in their projects' releases.
2. Confirm each exe from the project's own source (the CMake `add_executable` or `OUTPUT_NAME`, the Cargo
   `[[bin]]`, the packaging script) or from the archive listing of a release zip under 50 MB, listed with
   `python -I -m zipfile -l`, never extracted or run. Confirm the one that runs the game, not the launcher.
   Check the Port Manifest's `start.program` and `start.opens`.
3. Record the source (file and line, or release tag) and the date. Leave out what you cannot confirm, and
   say in the release text which ones are missing. Do not guess an exe name.

## 1. Rehearse

A manual run does everything except creating the release, and cannot write to the repository:

```powershell
gh workflow run release.yml --ref <branch> -f version=<tag> -f rehearsal=true
gh run watch
gh run download <run id> -n release-<tag> -D rehearsal
```

The download has the exe and `release-notes.md`, the text of the release. Read it, and compare the
SHA-256 in it with `Get-FileHash` of the exe.

Always pass both `--ref` and `rehearsal=true`. Without `--ref`, GitHub runs the workflow of `main`
and builds the code there. A branch from before rehearsals existed has a workflow that
**publishes**; with `rehearsal=true` it refuses the unknown input instead.

The release is built again from the tag. For the Blood app the exe has come out byte for byte equal: the
CI build, the rehearsal and the release of v2.0.0 have the same SHA-256, so compare them. Do not count
on it for a build made on another PC, nor for the C# app.

The texts are in `.github/release-notes/`: `csharp.md` and `blood.md`.

## 2. Test by hand

`docs/manual-smoke-test.md` needs a person with admin rights and a real UAC prompt; no agent can
run it. Run it on the rehearsed exe, and commit the filled-in checklist.

v2.0.0 was released on the maintainer's order before this test was done: they had used the app, on a
PC that elevates without a prompt. The release text says what was not tested.

## 3. Publish

Only when the maintainer orders the tag. Find the last one with `git tag --sort=-v:refname`.

1. For the Blood app, `version` in `blood/package.blood` must be the tag's `X.Y.Z`: Windows shows it in the
   exe's properties.
2. Tag the commit that was tested: `git tag <tag> <commit>`, then `git push origin <tag>`.
   Both apps are tagged on `main`.
3. Follow it with `gh run watch`, then check with `gh release view <tag>` that the exe is there and
   that a beta says it is a pre-release.

A manual run with `rehearsal=false` publishes too, but only from the tag itself (`--ref <tag>`), for
when the run of the push failed.

Antivirus vendors may flag new unsigned exes. The release text says so and links to what GPM writes.
