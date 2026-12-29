# GPM updates itself from GitHub releases, without a signature of its own

When it opens, GPM asks GitHub for the latest release and offers it; one click downloads the exe, checks it against the SHA-256 GitHub gives for that file, swaps it in and reopens. The check runs only at that moment, so ADR 0002 (no background process) stands.

live6ix-open, the model for this, also requires a manifest signed with a key kept on the maintainer's PC. The maintainer decided against that for GPM on 2026-12-29: it adds a manual step to each release and a key that, if lost, strands every installed copy. The cost is accepted: the SHA-256 comes from the same place as the exe, so it catches a broken download, not a hijacked GitHub account, and GPM relaunches itself as administrator to Apply.
