# Coding standards (review)

Judgement calls a reviewer checks on the diff. Mechanical rules live in tests/CI (`scripts/check-blood.ps1`). Names are of the Blood app; the rules hold for the C# one too.

- **A write changes what the user changed, and nothing else.** The rest follows the registry as it is when written, not as it was when read: another program may have changed it since, or it may be a value GPM does not understand and shows as Default. The same goes for `games.json`: `Config.update` reads it again before each change.
- **What is shown came from Windows.** No code takes for granted that Windows has nothing for a path or an exe; it reads. A comment that explains why a read is not needed is a finding.
- **Off-thread work stays pure.** `Job.run` returns a `Done`. It never touches `State` nor writes `games.json`, which the UI loop may save at any moment: what it needs is passed in the `Job`, and `State.finish` applies the result.
- **A result can arrive after anything.** For each new `Job`, the diff shows what happens when a load, an Apply or an edit comes between asking and `State.finish`, with a test for each order that can occur. A load replaces `rows`, `others` and `changes`: a position kept across one is wrong, so keep the name or the path.
- **Apply's outcome is the re-read registry.** Anything decided after the Elevated Worker returns (still pending, managed exes, status text) comes from re-reading the registry, never from its report alone. `docs/adr/0004-apply-trusts-the-registry.md`.
- **Registry reads tolerate the real hive.** Enumerating HKLM keys skips what the current user can't read, and never fails the whole listing.
- **A failure is said.** A message never replaces that of another failure, and never claims that nothing was written.
- **New code is called by the app.** The lint rule for this, `unwired_export`, is off because it also flags the element ids the tests use. A new function that only tests call is a finding, unless it is there to help them.

v1 (C#) only: any change to `_rows` is followed by `VisibleRows.Refresh()`.
