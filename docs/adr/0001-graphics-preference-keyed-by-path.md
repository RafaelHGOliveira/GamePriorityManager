# Graphics Preference is keyed by exe path, Priority Override by exe filename

Windows stores Priority Overrides in IFEO (path-blind, keyed by filename, HKLM, needs elevation) and Graphics Preferences in `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` (keyed by full exe path, no elevation). GPM mirrors each store's real keying instead of forcing one model on both, so Linked Rows share a Priority Override but each has its own Graphics Preference. Graphics Preferences are written by the unelevated app itself, never by the elevated worker: under over-the-shoulder UAC elevation the worker runs as a different account, and its HKCU would be the wrong hive.

Other Overrides have a name and no path, so v1.2.0 gave them no Graphics Preference. The Blood app does, at the maintainer's request (2026-12-29): the path comes from the Graphics Preferences already in Windows, or from the user, who shows the exe once.
