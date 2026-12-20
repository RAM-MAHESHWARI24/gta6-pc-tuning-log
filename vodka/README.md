# VODKA (`v0.8.1` — `skuza-oss/vodka`) — 8 GB RTX 3070 Laptop Setup

Upstream repository: `https://github.com/skuza-oss/vodka` (mirror: `https://git.gtahub.st/skuza/vodka`).
Tested build: **`v0.8.1`** (`VODKA-BUILD-ID:da4549a76632-20261219050901`).

## Measured Performance on Our 8 GB RTX 3070 Laptop

Settings: Xbox Series S profile, **`1920×1200`** native 16:10 output (built-in `VI-Ultrawide`, `115` memory patches), **DLSS Quality** (`1280×800 → 1920×1200`, Preset K), **Hardware Ray Tracing ON** (DXR Tier 1.2), **DLSS `2×` Frame Generation** (built-in Streamline `v2.14.16` + `MFGUnlocker v1.7.3`) + **NVIDIA Reflex (`auto`)**.

| Session Segment | Cap / FG | Length (In-World) | Native FPS (Median / Avg / 5% Low / Max) | Shown FPS (`2×` FG) | CPU Prep Median | Median / Max Draws | Dropped Draws |
|---|---|---|---|---|---|---|---|
| **Seg 1** *(initial default cap)* | `30 fps`, FG off | `~37.5 min` (`450` × 5s) | `30.0` / `29.38` / `26.4` / `30.2` | `30.0` | `2.5 ms` | `4,810` / `11,004` | Initial startup only (`17/598` total) |
| **Seg 2** *(FG enabled live via F10)* | `30 fps`, `2×` DLSS FG | `~9.2 min` (`110` × 5s) | `28.9` / `28.55` / `25.2` / `30.5` | `~57.8` | `4.6 ms` | `6,121` / `9,693` | `0` |
| **Seg 3** *(60 fps cap + `2×` DLSS FG)* | `60 fps`, `2×` DLSS FG | `~2.8 min` (`33` × 5s) | **`28.7` / `28.80` / `26.6` / `35.9`** | **`~57.4` (up to `~71.8`)** | **`5.1 ms`** (`0.1 ms` copy-back) | `7,325` / `10,345` | **`0`** |

### Memory, VRAM, & Frame Pacing (`vram-observed.json` + `cardmem`)
- **VRAM Used (`21,600` samples):** **`6,325 MiB` median**, **`6,532 MiB` peak** (`6,543 MiB` in `cardmem`) out of `7,099–7,250 MiB` DXGI budget (**`592 MiB` minimum headroom**).
- **VRAM Pressure Events:** **`overTargetSamples = 0`**, **`maxPressureLevel = 0`** — even with **Hardware Ray Tracing ON** and **`800p → 1920×1200` DLSS Quality**.
- **RAM / Commit:** **`12,572 MiB` (`12.28 GiB`)** peak working set, **`21,181 MiB` (`20.68 GiB`)** peak commit (`31,657 MiB` free commit headroom).
- **Hitches & Jitter:** Across ~50 min of world gameplay, `0` hitches ≥ 1,000 ms (worst overall was `942.2 ms` once at initial world entry while 125 pipelines compiled). After enabling `2×` DLSS FG (`F10`), worst frame interval was **`89.2 ms`**, median frame-to-frame delta was **`0.2 ms`**, `0` OOMs, and `0` crashes.

## Setup Steps We Used
1. Extracted **`vodka-win64.zip` (`v0.8.1`)** into its own dedicated `<VODKA_DIR>\` folder (`_ All Launchers\Vodka\`) with an empty `vodka-portable.txt` beside `vodka-launcher.exe` so configs, saves, caches, and logs stay portable.
2. Launched `vodka-launcher.exe` and configured:
   - **Paths:** Game folder (`<GAME_DIR>`), `vodka.exe`, `data\`, and `cache\` inside `<VODKA_DIR>\`.
   - **Runtimes (`autoRuntimes = true`):** Launcher automatically installed `D3D12\D3D12Core.dll` (`1.620.2`), `dlss\nvngx_dlss.dll` (`310.9.16`), `streamline\` (`v2.14.16`), `mfg\MFGUnlocker.dll` (`v1.7.3.5`), and `SDL3.dll`.
   - **Settings (`launcher-config.json`):** `console = "series-s"`, `rt = "hardware"`, `skipIntro = true`, `prepareMode = "full"`, `useMfgUnlocker = true`.
3. Ran offline **Prepare Shaders (`Full` mode)**: translated `25,758 / 25,985` shaders (`227` unsupported/malformed skipped) in `~19.9 min` (`1,191,158 ms`), followed by first-launch render-phase pipeline generation (`83,489` pipelines in `~22.0 min`).
4. In-game **`F10`** (`data\7952987A\settings.ini`): set **`frame_rate = 60`**, **`frame_generation = 2x`**, **`display_mode = borderless`**, and compact **`F9`** overlay (`top-right`, `75%`).
5. Created a direct-play Desktop shortcut via `Create-Desktop-Shortcut.ps1` targeting `vodka-launcher.exe` with **`--play`** (VODKA's built-in Quick Play mode runs directly from saved `launcher-config.json` + `settings.ini` without opening the WebView GUI unless Play fails).

## Files in This Folder
- **`launcher-config.example.json`** — Sanitized portable `v0.8.1` launcher configuration (`Series S`, Hardware RT, `MFGUnlocker`, `Full` shader prep).
- **`settings.example.ini`** — Active `F10` in-game overlay settings (`frame_generation = 2x`, `frame_rate = 60`, `borderless`).
- **`Update-Vodka.ps1` / `Update-Vodka.bat`** — One-click updater querying `git.gtahub.st/skuza/vodka` (primary) and `github.com/skuza-oss/vodka` (mirror), verifying `SHA256SUMS.txt`, cleanly syncing `shader-replace\`, and preserving `launcher-config.json`, `data\`, `cache\`, runtimes, `gta6.ico`, and the update scripts.
