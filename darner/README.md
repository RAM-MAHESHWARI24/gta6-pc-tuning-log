# Darner (`v2026.12.04.01`) — 8 GB RTX 3070 Laptop Setup

Upstream repository: `https://git.gtahub.st/TrustNo1/Darner` (mirror: `https://github.com/tyr0nsur/Darner`).

## Measured Performance on Our 8 GB RTX 3070 Laptop
- **Native FPS:** `22.3 fps` median (`16.2 fps` slowest 5%, up to `27.2 fps`)
- **On-Screen FPS (with 2× DLSS FG via `MFGUnlocker`):** **`~44.6 fps` median** (up to `56 fps`)
- **Latency:** `NVIDIA Reflex (on)` active (`73.6–76.6 ms` sim-to-GPU)
- **VRAM Used:** `5.67 GB / 8 GB` (**`2.35 GB` free**)
- **CPU Overhead:** `15.7–24.8 ms` preparing, `3.8–6.4 ms` copy-back (**~2× faster than Portheon**)
- **Stalls & Stability:** `0` dropped draws, `0` OOM errors, only `2 s` under `10 fps` across `261 s` of gameplay

## Files in This Folder
- **`Play-Darner-8GB.bat`** — Drop into your `Darner\` folder (edit `DARNER_GAME_DIR` on line 7 if your game is elsewhere). Launches `scripts\play-rig.ps1` with Series S, DLSS Performance (or Balanced), 2× Frame Gen, 60 fps cap, 70% VRAM texture budget, M&K enabled, and fast boot (`DARNER_SKIP_START=1`, `DARNER_SKIP_BINK=1`).
- **`Update-Darner.ps1` / `Update-Darner.bat`** — Auto-detects the remote default branch (`Main`), pulls repo updates, and downloads the newest `darner.exe` from `git.gtahub.st` with GitHub mirror fallback.
- **`darner-settings.example.txt`** — Copy to `%LOCALAPPDATA%\darner\darner-settings.txt` for M&K, fast boot, and all 6 Screen Effects disabled (`F1 → EFFECTS`).

## Important Gotcha Learned
- **Do NOT set `DARNER_REFLEX=boost`** when using `MFGUnlocker` + DLSS Frame Gen on RTX 30-series: it caused `43.9 ms` Reflex sleeps and a Streamline `waitCPUFence` 500 ms timeout deadlock in `dlfg.cpp`. Leave Reflex on its default `on` mode.
