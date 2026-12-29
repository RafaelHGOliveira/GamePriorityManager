# GPM reaches GitHub through WinHTTP, not Blood's `http`

Both ways were built into the same app on 2026-12-29 (Blood 0.0.26, plain x86-64, update notice included), and both read the latest release and downloaded a release exe through its redirect:

| | Size of the exe | More than without the notice (2,920,960) |
|---|---|---|
| WinHTTP | 2,987,520 bytes | 66,560 |
| Blood's `http`, over its own TLS | 4,377,088 bytes | 1,456,128 |

WinHTTP is chosen: being small is why v2 exists, and it is also the more reliable one. Windows keeps its TLS and certificates up to date and gives it the user's proxy, while Blood calls its own TLS pre-alpha, unaudited and not for production, and its client has no proxy setting. The cost is that this part of GPM runs only on Windows, as the rest does.
