# GPM is ported from C#/WPF to Blood, which is official since v2.0.0

GPM is being rewritten in Blood to ship a small native exe with no bundled .NET runtime (the self-contained WPF build of v1.2.0 is 146 MB), and because a real project is a good way to exercise the language. When the two goals conflict, a working app wins. Staying on WPF was the safe alternative; it was rejected because WPF supports neither trimming nor AOT, so the size cannot come down.

The cost is accepted on purpose: Blood is pre-alpha with no compatibility promise and experimental Windows support, so its version is pinned (0.0.26) and upgraded only when a bug blocks us, in a commit of its own. The UI keeps today's layout and wording but not the Fluent look.

The C# app remains the official version, taking fixes only, until the port does everything v1.2.0 does; then it is removed rather than maintained in parallel. Scope is parity, nothing new, so any difference in behaviour is a bug in the port, measured against the C# code on `main`, which has fixes made after the v1.2.0 tag. ADRs 0001-0004 apply unchanged, and `games.json` keeps its location and format so users keep their Manual Games and exe choices, and can go back.

A prototype decides whether this goes ahead. The port is abandoned if any of these fails on Windows: a smooth list of about 200 games, working select and search, exe icons in the list, registry reads and writes, or launching the Elevated Worker through UAC. It passed on 2026-12-28, on a PC that elevates without prompting; the prompt itself and declining it are left to the manual smoke test.

Since 2026-12-29 the Blood app is the official version, released as v2.0.0 on the maintainer's order, before the manual smoke test. On the same day the maintainer had the C# app archived: v1 gets no more fixes, its code left the repository for v2.1.0, and the tag `csharp-final` keeps its last state, with the fixes that v1.2.0 does not have. The v1.2.0 download stays, for PCs without Direct3D 12.
