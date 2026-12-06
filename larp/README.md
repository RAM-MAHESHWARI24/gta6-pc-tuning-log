# LARP (`v1.1.6` — `gamingwithhomie/larp`) — 8 GB RTX 3070 Laptop Setup

Upstream repository: `https://github.com/gamingwithhomie/larp` (Codeberg mirror: `https://codeberg.org/gamingwithhomie/larp`).

## Setup Steps We Used
1. Extracted `larp-v1.1.6-windows-nvidia-FULL.zip` into its own `Larp\` folder (kept completely separate from Darner).
2. Ran `configure.cmd` (writing `game-dir.txt` pointing to the game folder).
3. Applied our 8 GB VRAM `options.ini` (`frame_rate = 60`, `stream_budget = 2200`) and activated `controls.ini` (with `keyboard_driving = 1`) for Raw Input M&K.
4. In `bin\launch.ps1`, enabled:
   ```powershell
   $env:LARP_DISPLAY_MODE = 'borderless'   # Start in borderless fullscreen (Alt+Enter also toggles live)
   $env:LARP_KEYBOARD_DRIVING = '1'        # PC-style W = Gas, S = Brake while driving (matches Darner)
   $env:LARP_MFG_UNLOCKER = '1'            # Enables DLSS FG on RTX 30-series
   ```
5. **Required one-time crash fix (run in Administrator PowerShell):**
   ```powershell
   & "<LARP_DIR>\bin\larp.exe" nv-profile --mb 1024
   ```
   *(Fixes NVIDIA driver shader heap `-2147483645` / `Device Lost` crashes on 8 GB GPUs. Use `2048` on 12–16 GB+ GPUs.)*
6. Launched via `series-s.cmd`.

## Problems Encountered & Fixes Applied
1. **VRAM-Spill Hitches at `stream_budget = 2800`:** On an 8 GB RTX 3070, `2800 MB` still left VRAM sitting at **`7,550 / 8,192 MiB`** (`469 MiB` free), triggering `0.5–1.7 s` frame-time spikes when streaming new areas.
   - **Fix:** Lowered `stream_budget = 2200` in `options.ini`. If `F9` still shows VRAM near `7.5 GB`, set **`F10 → Texture detail = 1 level down`** (takes effect live without restarting and cuts ~75% off nearest-texture VRAM).
2. **Windowed Mode Instead of Fullscreen:** `series-s.cmd` starts in a window by default.
   - **Fix:** Added `$env:LARP_DISPLAY_MODE = 'borderless'` to `bin\launch.ps1` (you can also press **`Alt + Enter`** live in-game).
3. **Driving Used `X`/`Z` Instead of `W`/`S`:** By default, LARP keeps console trigger driving (`X` = RT/Gas, `Z` = LT/Brake), which felt different from Darner's automatic `W`/`S` driving.
   - **Fix:** Added `$env:LARP_KEYBOARD_DRIVING = '1'` in `bin\launch.ps1` and `keyboard_driving = 1` in `controls.ini` so **`W` = Gas, `S` = Brake/Reverse**, matching Darner across all launchers.

## Observed Benchmark (5-Minute Run)
- **Initial pipeline build:** `5.6–6.25 GB` RAM, `3.07 GB` VRAM (`4.95 GB` free), `52.7 °C`; cache is `~3.64 GB` (`92,034` files inside `<LARP_DIR>\cache`).
- **5-minute live gameplay (`stream_budget = 2800`, DLSS Perf `544p → 1080p` Preset M + FSR 3.1.6 `2x` FG):** **`22.0 fps` median native** (`~44 fps` FG, up to `27.4` native), **`9.2 ms` CPU preparing / `0.1 ms` copy-back** (at `7,432` draws/frame, `0` dropped draws), **`9.64 GB` RAM**.
- In-game hotkeys: **`F9`** (performance/VRAM panel), **`F10`** (live settings: DLSS, Frame Generator, Texture Detail, Controls), **`F7`** (first-person), **`Alt + Enter`** (borderless fullscreen).

## Files in This Folder
- **`options.ini`** — 8 GB VRAM Series S settings (`frame_rate = 60`, `stream_budget = 2200`)
- **`controls.ini`** — Active Raw Input Mouse & Keyboard bindings (`keyboard_driving = 1`)
- **`Update-Larp.ps1` / `Update-Larp.bat`** — One-click updater that pulls `-windows-nvidia-UPDATE.zip` from GitHub while preserving `options.ini`, `controls.ini`, `game-dir.txt`, `data\`, and `cache\`.
