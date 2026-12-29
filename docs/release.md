# Release procedure

The tag decides what is published. `.github/workflows/release.yml` builds, tests, and creates the
GitHub Release with `GPM-<tag>.exe`, its size and its SHA-256.

| Tag | App | Published as |
|---|---|---|
| `vX.Y.Z` | C# (`src/`), self-contained single file, about 140 MB | release |
| `vX.Y.Z-beta`, `vX.Y.Z-beta.N` | Blood (`blood/`), pinned Blood, no AVX2, about 2.6 MB | pre-release |

Do not push `v2.0.0` while the C# code is here: a tag without `-beta` publishes the C# app.

## 1. Rehearse

A manual run does everything except creating the release, and cannot write to the repository:

```powershell
gh workflow run release.yml --ref <branch> -f version=v2.0.0-beta -f rehearsal=true
gh run watch
gh run download <run id> -n release-v2.0.0-beta -D rehearsal
```

The download has the exe and `release-notes.md`, the text of the release. Read it, and compare the
SHA-256 in it with `Get-FileHash` of the exe.

Always pass both `--ref` and `rehearsal=true`. Without `--ref`, GitHub runs the workflow of the
default branch. If that one is still from before rehearsals existed, it **publishes**; with
`rehearsal=true` it refuses the unknown input instead.

The release is built again from the tag, and two builds of the same commit are not byte for byte
equal: the published exe has another SHA-256 than the rehearsed one.

The texts are in `.github/release-notes/`: `csharp.md` and `blood.md`.

## 2. Test by hand

`docs/manual-smoke-test.md` needs a person with admin rights and a real UAC prompt; no agent can
run it. For a beta, run it on the rehearsed exe, and commit the filled-in checklist.

## 3. Publish

Only when the maintainer orders the tag. Find the last one with `git tag --sort=-v:refname`.

1. For a beta, `version` in `blood/package.blood` must be the tag's `X.Y.Z`: Windows shows it in the
   exe's properties.
2. Tag the commit that was tested: `git tag <tag> <commit>`, then `git push origin <tag>`.
   A beta is tagged on the Blood branch, not on `main`.
3. Follow it with `gh run watch`, then check with `gh release view <tag>` that the exe is there and
   that a beta says it is a pre-release.

A manual run with `rehearsal=false` publishes too. A beta only accepts it from its own tag
(`--ref <tag>`), for when the run of the push failed. For a C# version whose tag does not exist,
GitHub creates it on the default branch, whatever `--ref` was built: push the tag instead.

Antivirus vendors may flag new unsigned exes. The release text says so and links to what GPM writes.
