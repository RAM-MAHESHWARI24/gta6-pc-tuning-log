# LARP (`v1.1.6` — `gamingwithhomie/larp`) — 8 GB RTX 3070 Laptop Setup

Upstream repository: `https://github.com/gamingwithhomie/larp` (Codeberg mirror: `https://codeberg.org/gamingwithhomie/larp`).

## Setup Steps We Used
1. Extracted `larp-v1.1.6-windows-nvidia-FULL.zip` into its own `Larp\` folder (kept completely separate from Darner).
2. Ran `configure.cmd` (writing `game-dir.txt` pointing to the game folder).
3. Applied our 8 GB VRAM `options.ini` (`frame_rate = 60`, `stream_budget = 2200`) and activated `controls.ini` (with `keyboard_driving = 1`) for Raw Input M&K.
4. In `bin\launch.ps1`, enabled:
   ```powershell
   $env:LARP_DISPLAY_MODE = 'borderless'   # Start in borderless fullscreen (Alt+Enter also toggles live)
   $env:LARP_MOUSE_CAMERA = 'direct'       # True 1:1 PC mouse camera (removes analog-stick feel)
   $env:LARP_KEYBOARD_DRIVING = '1'        # PC-style W = Gas, S = Brake while driving (matches Darner)
   $env:LARP_MFG_UNLOCKER = '1'            # Enables DLSS FG on RTX 30-series
   ```
   And passed **`--card-budget 6144`** alongside `--console series-s` so LARP's allocator stays inside 6 GB VRAM on an 8 GB card.
5. **Required one-time crash fix (run in Administrator PowerShell):**
   ```powershell
   & "<LARP_DIR>\bin\larp.exe" nv-profile --mb 1024
   ```
   *(Fixes NVIDIA driver shader heap `-2147483645` / `Device Lost` crashes on 8 GB GPUs. Use `2048` on 12–16 GB+ GPUs.)*
6. Launched via `series-s.cmd`.

## Problems Encountered & Fixes Applied
1. **VRAM-Spill Hitches at `stream_budget = 2800` & `2200`:** On an 8 GB RTX 3070, even `stream_budget = 2200` + `Texture detail = 1 level down` still left VRAM pegged at **`7,523–7,606 / 8,192 MiB`** (`413–496 MiB` free), causing `30–69 ms` frame-to-frame jitter and `0.5–13.9 s` VRAM-spill stalls.
   - **Fix:** Added **`--card-budget 6144`** to `larp.exe run` in `bin\launch.ps1` (alongside `stream_budget = 2200` in `options.ini`) so LARP's GPU memory allocator budgets for 6 GB VRAM instead of filling all 8 GB.
2. **Floaty Mouse Camera:** Default LARP mouse input emulates an analog thumbstick.
   - **Fix:** Added `$env:LARP_MOUSE_CAMERA = 'direct'` in `bin\launch.ps1` for true 1:1 PC mouse look.
3. **Windowed Mode Instead of Fullscreen:** `series-s.cmd` starts in a window by default.
   - **Fix:** Added `$env:LARP_DISPLAY_MODE = 'borderless'` to `bin\launch.ps1` (you can also press **`Alt + Enter`** live in-game).
4. **Driving (`X`/`Z`) & Menu Tabs (`Tab`/`Q`) Felt Different From Darner:**
   - **Fix:** Added `$env:LARP_KEYBOARD_DRIVING = '1'` + `keyboard_driving = 1` so **`W` = Gas, `S` = Brake**, and mapped **`LB = Q` / `RB = E`** (`weapon_wheel = Q`, `cover = E`, `interact = G`) across both Darner and LARP so menus switch tabs with **`Q` (left) / `E` (right)**.
5. **`MFGUnlocker` DLSS 2× FG Fails on RTX 30-Series (`0xbad00001`):**
   - Copying `MFGUnlocker.dll` as `Larp\mfg\winmm.dll` loads cleanly (`MFG Unlocker loaded`), **but** LARP calls NVIDIA NGX (`nvngx_dlssg.dll`) directly instead of Streamline (`sl.interposer.dll`), which returns `0xbad00001` (`FeatureNotSupported`) on RTX 30-series GPUs.
   - **Workaround:** On RTX 30-series in LARP, use **`F10 → Frame generator → fsr`** (AMD FSR 3.1.6 `2x` works natively and tightens normal frame-to-frame jitter to `1.3–1.6 ms` with `Reflex = on`). Use **Darner** (Streamline `v2.14.16`) if you want working `MFGUnlocker` DLSS 2× FG on an RTX 30-series card.

## Observed Benchmarks & 8 GB VRAM Verdict
- **Hardware note:** Resizable BAR (`GPU_UPLOAD`, `BAR1 = 8192 MiB`) was confirmed active in `play.log` (`supported=true way="GPU_UPLOAD"`).
- **Initial pipeline build:** `5.6–6.25 GB` RAM, `3.07 GB` VRAM (`4.95 GB` free), `52.7 °C`; cache is `~3.64 GB` (`92,034` files inside `<LARP_DIR>\cache`).
- **Run 1 (`295 s`, `stream_budget = 2800`, FSR 3 `2x`):** `22.0` median native (`~44` FG), `9.2 ms` CPU preparing, `9.64 GB` RAM, **`7.55 / 8.0 GB` VRAM**, `0.5–1.7 s` hitches.
- **Run 2 (`345 s`, `stream_budget = 2200`, FSR 3 `2x`):** `20.6` median / `21.9` avg native (up to `32.1`), `8.6 ms` CPU preparing, **`7.52 / 8.0 GB` VRAM**, `30–45 ms` frame-to-frame jitter.
- **Run 3 (`80 s`, `--card-budget 6144` + `stream_budget = 2200` + `texture_detail = 1 level down` + `MVFG 2x` + `LARP_MOUSE_CAMERA=direct`):** Mouse feels great and lighting is noticeably good, **but native FPS fell to `17.0` median (`14.4` avg) with `2.3–3.3 s` streaming freezes**.
- **Run 4 (`325 s`, `stream_budget = 2500`, `MFGUnlocker` + FSR 3.1.6 `2x` + Reflex `on`):** `19.9` median / `19.3` avg native (up to `26.6`, `8,227` draws/frame). Direct NGX DLSS-G failed with `0xbad00001`; switching to FSR 3 `2x` + Reflex `on` cut normal jitter to `1.3–1.6 ms`, but `2.9–3.7 s` VRAM-spill freezes persisted.
- **Verdict for 8 GB VRAM RTX 30-Series:** LARP `v1.1.6` shines on **12 GB+ VRAM** or **RTX 40/50-series** cards (great lighting, `~10 GB` RAM, `~9 ms` CPU, native DLSS-G), **but on an 8 GB RTX 3070 Laptop, Darner (`5.67–6.33 GB` VRAM, working DLSS 2× FG via Streamline, zero multi-second freezes) is much smoother overall.**
- In-game hotkeys: **`F9`** (performance/VRAM panel), **`F10`** (live settings: DLSS, Frame Generator, Texture Detail, Controls), **`F7`** (first-person), **`Alt + Enter`** (borderless fullscreen).

## Files in This Folder
- **`options.ini`** — 8 GB VRAM Series S settings (`frame_rate = 60`, `stream_budget = 2200`)
- **`controls.ini`** — Active Raw Input Mouse & Keyboard bindings (`keyboard_driving = 1`)
- **`Update-Larp.ps1` / `Update-Larp.bat`** — One-click updater that pulls `-windows-nvidia-UPDATE.zip` from GitHub while preserving `options.ini`, `controls.ini`, `game-dir.txt`, `data\`, and `cache\`.
