# Darner (`v2026.12.04.01` → `v2026.12.18.02`) — 8 GB RTX 3070 Laptop Setup

Upstream repository: `https://git.gtahub.st/TrustNo1/Darner` (mirror: `https://github.com/tyr0nsur/Darner`).

## Version Comparison (`v2026.12.04.01` vs. `v2026.12.18.02` vs. VODKA `v0.8.1`)

| Metric (8 GB RTX 3070 Laptop) | **Darner `v2026.12.04.01`** *(legacy `cache\`)* | **Darner `v2026.12.18.02`** *(`f37cfa589aff`, `cache-next\`)* | **VODKA `v0.8.1`** *(`da4549a76632`)* |
|---|---|---|---|
| **Profile & Resolution** | Series S, `1440` target (`Balanced` `626p`) | Series S, `1080p` (`Performance` `960×544`) | Series S, `1920×1200` (`Quality` `1280×800`, `VI-Ultrawide`) |
| **Ray Tracing** | OFF | OFF (`DARNER_MENU_RT=off` on ≤ 8 GB) | **ON** (Hardware DXR Tier 1.2) |
| **DLSS Preset & FG (`MFGUnlocker`)** | Streamline `2×` DLSS FG + Reflex `on` | Preset **`M`**, Streamline `v2.14.16` `2×` DLSS FG + Reflex (`~39 ms` sleeps) | Preset **`K`**, Streamline `v2.14.16` `2×` DLSS FG + Reflex `auto` (sleep skipped) |
| **Native FPS (Median / Avg / Max)** | `22.3` / — / `27.2` *(Run 1, 4.4 min)* | `18.6` / `18.57` / `28.0` *(7.2 min)* | **`28.7`** / **`28.80`** / **`35.9`** *(`60 cap + 2× FG`)* |
| **Shown FPS (`2×` DLSS FG)** | `~44.6 fps` median (up to `56`) | `~37.2 fps` median (`35.91` at exit) | **`~57.4 fps` median** (up to `~71.8`) |
| **CPU Prep Median** | `15.7–24.8 ms` (`3.8–6.4 ms` copy-back) | **`3.7 ms`** (`0.0 ms` copy-back) | `5.1 ms` (`0.1 ms` copy-back) |
| **VRAM Used** | `5.67 GiB` (`2.35 GiB` free) | `5,362 MB` med / `5,440 MB` peak (`5,889 MB` budget + `1,163 MB` shared) | `6,325 MiB` med / `6,532 MiB` peak (`7,099–7,250 MiB` budget, `0` pressure) |
| **Peak RAM / Private** | `20.5–24.7 GB` working set | **`11.40 GiB`** RAM / `16.99 GiB` private | `12.28 GiB` RAM / `20.68 GiB` commit |
| **Cache Layout** | `%LOCALAPPDATA%\darner\cache\` (`2.84 GiB`, 10 packed PSOs) | `%LOCALAPPDATA%\darner\cache-next\` (`3.45 GiB`, `93,729` files) | `<VODKA_DIR>\cache\` (`12.64 GiB`, `101,161` files incl. `10 GB` `dstorage`) |

### Key Takeaways From Updating `v2026.12.04.01` → `v2026.12.18.02`
1. **Huge CPU & RAM wins:** Moving onto the LARP-derived `cache-next` base cut Darner's CPU prep from `15.7–24.8 ms` → **`3.7 ms`** and peak RAM from `20.5–24.7 GB` → **`11.40 GiB`**, enabled `GPU_UPLOAD` (ReBAR), and prevented multi-second hitches (`265.9 ms` worst in-world frame after initial load).
2. **Why `v2026.12.18.02` was slower in FPS (`18.6` vs. `22.3` on old Darner and `28.7` on VODKA):**
   - `DARNER_DLSS_PRESET` defaults to **`M`** (heavier transformer preset, pushing GPU busy to `97–100%` alongside `1,163 MB` shared-RAM spill) instead of VODKA's **`K`**.
   - `Reflex` slept **`~39.3 ms` per tick** with `MFGUnlocker` active (`36.8–39.3 ms` avg, up to `47.8 ms`), whereas VODKA `v0.8.1` (`LARP_SL_REFLEX_SLEEP=auto`) skips Reflex pre-tick sleeps under `MFGUnlocker`.
   - *(Tip to test on `v2026.12.18.02`: setting `DARNER_DLSS_PRESET=K` and `DARNER_REFLEX_SLEEP=0` matches VODKA's defaults.)*
3. **Cache migration:** `v2026.12.18.02` switches from `%LOCALAPPDATA%\darner\cache\` (`known-*.bin`) to `%LOCALAPPDATA%\darner\cache-next\` (`created-*.bin`). First boot compiled `74,983` pipelines in `26.6 min` (`1,594,869 ms`) with `0` OOMs (`51.7 GiB` min commit free), after which the old `cache\` (`2.84 GiB`) could be deleted safely.
4. **Launcher script change:** Upstream `v2026.12.18.02` removed `scripts\play-rig.ps1`; [Play-Darner-8GB.bat](Play-Darner-8GB.bat) now invokes `target\release\darner.exe run ... --console series-s --execute` directly with `DARNER_FSR_PATH` and `DARNER_DLSS_PATH` updated.

## Files in This Folder
- **`Play-Darner-8GB.bat`** — Updated direct-run launcher for `v2026.12.18.02+` (Series S, DLSS Performance, Streamline `2×` DLSS FG + `MFGUnlocker`, `60 fps` cap, direct M&K, fast boot).
- **`Update-Darner.ps1` / `Update-Darner.bat`** — Auto-detects the remote default branch (`Main`), pulls repo updates, and downloads the newest `darner.exe` from `git.gtahub.st` with GitHub mirror fallback.
- **`darner-settings.example.txt`** — Copy to `%LOCALAPPDATA%\darner\darner-settings.txt` for M&K, fast boot, and all 6 Screen Effects disabled (`F1 → EFFECTS`).

## Important Gotcha Learned
- **Do NOT set `DARNER_REFLEX=boost`** when using `MFGUnlocker` + DLSS Frame Gen on RTX 30-series: on `v2026.12.04.01` it caused `43.9 ms` Reflex sleeps and a Streamline `waitCPUFence` 500 ms timeout deadlock in `dlfg.cpp`. Leave Reflex on its default `on` mode.
