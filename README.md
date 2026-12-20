# GTA VI Xbox Series Compatibility Layer — 8 GB Laptop Tuning Log & Scripts

> **Disclaimer:** This repository contains **no game files, executables, DLLs, keys, or links to copyrighted material**. It is strictly a personal engineering log, benchmark record, and collection of open-source PowerShell/Batch helper scripts documenting how we tuned community Xbox Series-to-Windows compatibility layers (**Portheon**, **Darner**, **KLBF**, **LARP**, and **VODKA**) on an **8 GB VRAM gaming laptop**.

---

## Test Rig (Generalized Specs)

| Component | Spec |
|---|---|
| **Laptop Class** | Gaming laptop (Performance/Red thermal profile enabled) |
| **CPU** | AMD Ryzen 7 6800H (8 cores / 16 threads, AVX2) |
| **GPU** | NVIDIA GeForce RTX 3070 Laptop GPU (**8 GB VRAM**, up to 150 W TGP, Driver `621.47`) |
| **RAM** | 32 GB DDR5 @ 4800 MT/s (~31.2 GB usable) |
| **Storage** | 1 TB NVMe SSD (`C:` OS + `D:` Games) |
| **Display** | 2560×1600 @ 165 Hz (16:10, HAGS enabled) |
| **OS** | Windows 11 Pro 25H2 (Build `26200`, DirectX 12 Shader Model 6.8) |

---

## Repository Structure

- **Root (General Windows Tuning & Utilities):**
  - [Pagefile-And-Windows-Tuning.md](Pagefile-And-Windows-Tuning.md) — Virtual memory pagefile fix, HAGS, thermal mode, and general prep
  - [Setup-Power-And-GPU.ps1](Setup-Power-And-GPU.ps1) — Enables High Performance power plan & locks executables to dedicated GPU
  - [Create-Desktop-Shortcut.ps1](Create-Desktop-Shortcut.ps1) — Converts `xbs_logo_480.png` to multi-size `gta6.ico` + Desktop shortcut (with optional `-Arguments`)
- **Per-Launcher Folders:**
  - [vodka/](vodka/) — **VODKA `v0.8.1`** (`skuza-oss/vodka`) 8 GB benchmarks, sanitized config/settings examples, & auto-updater
  - [darner/](darner/) — Darner `v2026.12.04.01` → `v2026.12.18.02` (`f37cfa589aff`) 8 GB launcher, auto-updater, & version comparison
  - [larp/](larp/) — LARP `v1.1.6` 8 GB `options.ini`, `controls.ini`, `nv-profile` fix, & auto-updater
  - [portheon/](portheon/) — Portheon Leonida Edition notes & sanitized 8 GB `settings.example.json`
  - [klbf/](klbf/) — KLBF 1080p DLSS + FSR 3.1 8 GB VRAM helper scripts
- **Docs & Logs:**
  - [docs/disk-space-and-file-inventory.md](docs/disk-space-and-file-inventory.md) — Complete file inventory, creator attribution, exact disk sizes, and cleanup playbooks
  - [docs/shader-and-cache-guide.md](docs/shader-and-cache-guide.md) — Deep dive into how each launcher compiles shaders/PSOs, exact folder structures, sizes, and safe cleanup
  - [docs/controls-guide.md](docs/controls-guide.md) — Full Xbox-to-Keyboard/Mouse mapping tables (Darner & LARP)
  - [logs/benchmarks-and-excerpts.md](logs/benchmarks-and-excerpts.md) — Sanitized diagnostic & benchmark log excerpts across all runs

---

## Starting Point

- We installed the **DODI repack** *(no links provided here to avoid copyright strikes)* onto an NVMe SSD.
- **Installation time:** **~13 minutes** total.
- The install unpacked the Xbox Series X|S (`game_scarlett_master.exe`) build plus a `_ All Launchers\` folder containing **Portheon Leonida Edition**, **KLBF**, **Foxhound**, **VIctory AMD**, **VIctory NVIDIA**, and **Americas Launcher v1.9.12**.
- **Important initial observation:** Right after installation, background tasks were holding ~7.8 GB of VRAM and ~27 GB of RAM. Waiting for installation cleanup and closing heavy background apps freed **7.2 GB VRAM** and **23 GB RAM** before testing.

---

## Benchmark Summary (Measured on This 8 GB RTX 3070 Laptop)

| Launcher / Build | Profile & Upscaler | Native FPS | On-Screen FPS (with FG) | CPU Preparing / Copy-Back | VRAM Used (of 8 GB) | RAM / Commit | Notes |
|---|---|---|---|---|---|---|---|
| **Portheon** *(before pagefile fix)* | Series S, 1080p, DLSS Perf, no preload | `0.1–0.2 fps` | `0.1–0.2 fps` | 5,000–10,000 ms stalls | `5.1–6.1 GB` | `38.1 / 39.3 GB` (**OOM**) | 97 pipelines failed with `0x8007000E` |
| **Portheon** *(after pagefile + full preload)* | Series S, 1080p, DLSS Ultra Perf (`360p`), FSR 3 `2x` | `14.8–22.0 fps` | `~30–44 fps` | `38–41 ms` / `11–14.7 ms` | `7.0–7.7 GB` *(tight)* | `~21 GB` private | `79–193` dropped draws/frame |
| **Darner `v2026.12.04.01`** *(Run 1 — 4.4 min)* | Series S, DLSS Balanced (`626p`), DLSS FG `2x` (`MFGUnlocker`) + Reflex `on` | **`22.3 fps` median** (`16.2` 5% low, up to `27.2`) | **`~44.6 fps` median** (up to `56 fps`) | **`15.7–24.8 ms`** / **`3.8–6.4 ms`** | **`5.67 GB`** (**`2.35 GB` free**) | `21.3 GB` peak, `21.6 GB` min commit free | **`0` dropped draws**, `2 s` stalls, `0` OOMs |
| **Darner `v2026.12.04.01`** *(Run 2 — 15.4 min)* | Series S, DLSS Balanced (`626p`), DLSS FG `2x` + Reflex `on` | **`17.7 fps` median** (`14.0` 5% low) | **`~35.4 fps` median** | CPU-bound translation | ~`5.7 GB` | `20.5 GB` peak, `19.2 GB` min commit free | `5 s` stalls in `923 s`, `0` OOMs |
| **Darner `v2026.12.04.01`** *(Run 3 — 34.6 min)* | Series S, DLSS Performance (`540p`), DLSS FG `2x` + Reflex `on` | **`16.4 fps` median** (`14.0` 5% low) | **`~32.8 fps` median** | CPU-bound (lower res didn't raise FPS) | ~`5.7 GB` | `24.7 GB` peak, `19.8 GB` min commit free | `5 s` stalls in `2,079 s`, `0` OOMs |
| **Darner `v2026.12.18.02`** *(`f37cfa589aff`, `cache-next`, ~7.2 min)* | Series S, 1080p, DLSS Perf (`544p`, **Preset M**), RT OFF, DLSS FG `2x` (`MFGUnlocker`) + Reflex (`~39 ms` sleep) | `18.6 fps` median (`18.57` avg, `14.8` 5% low, up to `28.0`) | `~37.2 fps` median (`35.91` at exit) | **`3.7 ms`** / **`0.0 ms`** | `5,362 MB` med / `5,440 MB` peak (`5,889 MB` budget + `1,163 MB` shared) | **`11.40 GiB` peak** (`16.99 GiB` private, `51.7 GiB` min commit free) | New LARP-derived base (`GPU_UPLOAD` ON, `0` dropped draws, `265.9 ms` worst frame after load), GPU `97–100%` busy (`Preset M` + `~39 ms` Reflex sleeps) |
| **KLBF** | Series S, 1080p DLSS + FSR 3.1 `2x` (`VICTORY_EVICT_MB=6144`) | *Not live-benchmarked* | *Not live-benchmarked* | — | — | — | Configured & dry-run verified (`-PrintSettings`); moved straight to Darner |
| **LARP `v1.1.6`** *(Run 1 — ~5 min, `stream_budget=2800`)* | Series S, DLSS Perf (`544p → 1080p`, Preset M), FSR 3.1.6 `2x` FG | `22.0 fps` median (`19.7` avg, up to `27.4`) | `~44 fps` median | **`9.2 ms`** / **`0.1 ms`** | **`7.55 GB`** (`469 MiB` free) | **`9.64 GB`** working set | ~2× faster CPU & ~2× less RAM than Darner, but `0.5–1.7 s` VRAM-spill hitches |
| **LARP `v1.1.6`** *(Run 2 — ~5.7 min, `stream_budget=2200`)* | Series S, DLSS Perf (`544p`), FSR 3.1.6 `2x` FG, borderless | `20.6 fps` median (`21.9` avg, up to `32.1`) | `~41–44 fps` | **`8.6 ms`** / **`0.1 ms`** | **`7.52 GB`** (`496 MiB` free) | `10.87 GB` working set | Still pegged at 94% VRAM; `30–45 ms` frame-to-frame jitter, `538 ms` spikes |
| **LARP `v1.1.6`** *(Run 3 — `--card-budget 6144` + `texture_detail=1 level down` + `MVFG 2x` + `direct` mouse)* | Series S, DLSS Perf (`544p`), MVFG `2x`, Reflex `on` | `17.0 fps` median (`14.4` avg, `1.4` min) | `~34 fps` | `9.4 ms` / `0.1 ms` | Still VRAM-throttled | ~`10.9 GB` | Direct mouse feels great, lighting is better, **but still hits `2.3–3.3 s` stalls** (`45–94 ms` 95th% jitter) |

| **LARP `v1.1.6`** *(Run 4 — ~5.4 min, `stream_budget=2500`, `MFGUnlocker` + FSR 3 `2x` + Reflex `on`)* | Series S, DLSS Perf (`544p`), FSR 3.1.6 `2x`, Reflex `on`, `direct` mouse | `19.9 fps` median (`19.3` avg, up to `26.6`) | `~40 fps` | `10.7 ms` / `0.1 ms` *(at `8,227` draws/frame)* | 8 GB VRAM ceiling | ~`10.9 GB` | `MFGUnlocker` loaded but direct NGX DLSS-G fails (`0xbad00001`) on RTX 30-series; FSR 3 + Reflex cut normal jitter to `1.3–1.6 ms`, but `2.9–3.7 s` VRAM-spill freezes remain |
| **VODKA `v0.8.1`** *(~37.5 min default `30 fps` cap → ~9.2 min `2x` FG → ~2.8 min `60 fps` cap + `2x` FG)* | Series S, `1920×1200` (`VI-Ultrawide`), DLSS Quality (`800p`), **Hardware RT ON**, DLSS FG `2x` (`MFGUnlocker v1.7.3`) + Reflex `auto` | **`28.7 fps` median** (`28.8` avg, `26.6` 5% low, up to `35.9`) | **`~57.4 fps` median** (up to `~71.8`) | **`5.1 ms`** / **`0.1 ms`** *(at `7,325` median / `10,345` max draws)* | **`6.18 GiB` median** / **`6.39 GiB` peak** (`592 MiB` min free, **`0` pressure**) | **`12.28 GiB` peak** (`20.68 GiB` commit) | **`0` dropped draws**, `0` OOMs, `0` crashes, `0` freezes ≥ 1s (`89.2 ms` worst hitch after FG on; `0.2 ms` median frame delta) |

> **Final 8 GB Laptop Verdict:** **VODKA `v0.8.1` (`skuza-oss/vodka`, build `da4549a76632`) remains the clear #1 daily-driver on an 8 GB VRAM + 32 GB RAM RTX 30-series laptop.** It delivers **`28.7 fps` native median (`~57.4 fps` shown with `2×` DLSS FG via Streamline + `MFGUnlocker v1.7.3`)** at **`1920×1200` DLSS Quality (`800p`)** *with Hardware Ray Tracing ON*—beating **Darner `v2026.12.04.01`** (`22.3` native median, RT OFF, `626p`) by **`+29%`** and **Darner `v2026.12.18.02`** (`18.6` native median, RT OFF, `544p`) by **`+54%`**. Updating Darner from `v2026.12.04.01` → **`v2026.12.18.02`** (`cache-next`) slashed CPU prep from `15.7–24.8 ms` to **`3.7 ms`** and peak RAM from `20.5–24.7 GB` to **`11.40 GiB`**, but its default **DLSS Preset `M`** (saturating GPU to `97–100%` alongside `1,163 MB` shared-VRAM spill) and **`~39 ms` Reflex pre-tick sleeps** held native FPS to `18.6` (`~37.2` shown). See [darner/README.md](darner/README.md) for the full 3-way breakdown.

See [logs/benchmarks-and-excerpts.md](logs/benchmarks-and-excerpts.md) for sanitized excerpts from every milestone.

---

## Step-by-Step Chronicle of What We Did

### Phase 1 — Portheon Leonida Edition & Discovering the Commit-Limit Wall
1. Started with **Portheon Leonida Edition** (easiest GUI launcher in the repack; skipped `VIctory AMD` since it does not support NVIDIA).
2. Game booted at `30 fps` in menus, then collapsed to **`0.1–0.2 fps` (`5,040–10,065 ms/frame`)** in the world.
3. Log inspection revealed **two root causes**:
   - **Windows Virtual Memory Commit Limit was only `39.26 GB`** (`31.2 GB` RAM + ~`8 GB` system-managed pagefile), while the game + OS committed **`38.11 GB`**. `memguard` blocked pipeline compiles and D3D12 failed **97 pipelines** with **`0x8007000E`** (`E_OUTOFMEMORY`), causing a 10-second (`ms=10000`) stall every frame.
   - **Full shader preload had not been run** (`PreloadDone: 0`), forcing live compilation mid-frame.
4. **Fix:**
   - Expanded Windows Virtual Memory (`sysdm.cpl`) to keep `C:` System Managed and added a **24 GB initial / 32 GB max** custom pagefile on the NVMe `D:` drive, raising Commit Limit from `39.2 GB` → **`57.2 GB`**.
   - Completed Portheon's **Full Preload** (`93,553` pipelines).
   - **Result:** All `0x8007000E` errors vanished; FPS jumped from `0.1–0.2 fps` to **`17–22 native fps`** (`~36–44 fps` with **AMD FSR 3 `2x` Frame Gen**).

### Phase 2 — Windows Power, GPU Preferences, & KLBF Helper Scripts
1. Switched Windows Power Plan from `Balanced` → **High Performance** (alongside the laptop's Red/Performance thermal mode).
2. Locked all launcher & game executables to **High Performance GPU** (`GpuPreference=2` in `HKCU:\Software\Microsoft\DirectX\UserGpuPreferences`) using [Setup-Power-And-GPU.ps1](Setup-Power-And-GPU.ps1).
3. Copied AMD FidelityFX Frame Generation DLLs (`amd_fidelityfx_framegeneration_dx12.dll`, `amd_fidelityfx_loader_dx12.dll`, `amd_fidelityfx_upscaler_dx12.dll`) into Portheon and KLBF.
4. Built portable 1080p DLSS / FSR 3.1 Frame Gen scripts for **KLBF** ([klbf/](klbf/)).

### Phase 3 — Switching to Darner (`v2026.12.04.01`)
1. Cloned Darner from `https://git.gtahub.st/TrustNo1/Darner` and pulled the prebuilt `v2026.12.04.01` release binary.
2. Configured **NVIDIA Streamline v2.14.16** (DLSS), **AMD FidelityFX**, **D3D12 Agility SDK**, and created:
   - [darner/Play-Darner-8GB.bat](darner/Play-Darner-8GB.bat) — wraps Darner's `scripts\play-rig.ps1` with `-SeriesS`, `-FrameGen 2`, `-Fps 60`, `DARNER_TEXTURE_ROOM_PERCENT=70`, `DARNER_MNK=1`, `DARNER_MOUSE_CAPTURE=1`, `DARNER_SKIP_START=1`, `DARNER_SKIP_BINK=1`.
   - [darner/Update-Darner.ps1](darner/Update-Darner.ps1) + `Update-Darner.bat` — auto-detects the remote default branch (`Main`) and pulls the latest `darner.exe` with GitHub mirror fallback.
   - [Create-Desktop-Shortcut.ps1](Create-Desktop-Shortcut.ps1) — converts the game's `xbs_logo_480.png` into a 6-size (`16–256 px`) `gta6.ico` and creates a Desktop shortcut.
3. **Result:** After preloading `78,694` pipelines, Darner delivered **`22.3 native fps` median (~`44.6 fps` shown via 2× DLSS FG + `MFGUnlocker` + NVIDIA Reflex `on`)**, cut CPU translation overhead **~2×**, eliminated dropped draws (`0/frame`), and freed **2.35 GB VRAM**.

### Phase 4 — Fixing Controls, Saves, & the `DARNER_REFLEX=boost` Deadlock
1. **Mouse & Keyboard Fix:** Enabled `DARNER_MNK=1` + `DARNER_MOUSE_CAPTURE=1` so raw-input mouse aiming, `bindings.ini`, and keyboard prompts load automatically. Full Xbox-to-KBM guide in [docs/controls-guide.md](docs/controls-guide.md).
2. **Save System:** Verified `XGameSave` writes cleanly (`Player` `v80`, `SettingsProfileSettings` `v3`). Story progress (`SARC0015`) only updates on an **in-game Quick Save (Up Arrow → Phone → Quick Save)**, safehouse sleep, or mission checkpoint—not on window close.
3. **Screen Effects OFF:** Disabled Vignette, Aim Vignette, Dark Screen Edges, Screen Overlay, Lens Flare, and Depth of Field in `darner-settings.txt` (`F1 → EFFECTS`).
4. **Reverted `DARNER_REFLEX=boost`:** Adding `DARNER_REFLEX=boost` caused `43.9 ms` Reflex sleeps followed by a Streamline `waitCPUFence` 500 ms timeout and hard deadlock inside `dlfg.cpp`. Removing `DARNER_REFLEX=boost` (back to default `Reflex on`) fixed it.

### Phase 5 — Setting Up LARP (`v1.1.6`) for Side-by-Side Comparison
1. Darner's own roadmap (`issue #693`) highlighted **`larp`** for lower RAM/commit usage and replacement shaders, and PortWatch listed `gamingwithhomie/larp` (CNF) near the top (~`25.8 fps`, `12 GB RAM`).
2. Installed **`larp-v1.1.6-windows-nvidia-FULL.zip`** into a separate `Larp\` folder so Darner stays untouched:
   - Configured `options.ini` (`frame_rate = 60`, `stream_budget = 2800` for 8 GB VRAM).
   - Enabled `LARP_MFG_UNLOCKER = '1'` in `bin\launch.ps1` and activated `controls.ini` for out-of-the-box Raw Input M&K.
   - Copied existing saves into `Larp\data\7952987A`.
   - Applied the required 8 GB NVIDIA heap crash fix via Administrator PowerShell: `bin\larp.exe nv-profile --mb 1024`.
   - Built [larp/Update-Larp.ps1](larp/Update-Larp.ps1) + `Update-Larp.bat` to auto-update via GitHub `-UPDATE.zip` while preserving `options.ini`, `controls.ini`, `data\`, and `cache\`.

### Phase 6 — Switching to VODKA (`v0.8.1`)
1. Installed **`vodka-win64.zip` (`v0.8.1`, `VODKA-BUILD-ID:da4549a76632-20261219050901`)** into its own portable `_ All Launchers\Vodka\` folder (`vodka-portable.txt`), with automatic runtime downloads (`D3D12 1.620.2`, `DLSS 310.9.16`, `Streamline v2.14.16`, `MFGUnlocker v1.7.3.5`, `SDL3`).
2. Ran offline **Prepare Shaders (`Full` mode)**: `25,758 / 25,985` shaders in `~19.9 min`, followed by first-launch pipeline compilation (`83,489` pipelines in `~22.0 min`).
3. Played ~50 minutes across initial default (`30 fps`, FG off), `2×` DLSS FG at `30 fps` cap, and **`60 fps` cap + `2×` DLSS FG** at `1920×1200` DLSS Quality (`800p`) with **Hardware Ray Tracing ON** (`F10` → `frame_rate = 60`, `frame_generation = 2x`, `display_mode = borderless`).
4. Added [vodka/Update-Vodka.ps1](vodka/Update-Vodka.ps1) + `Update-Vodka.bat` (checks `git.gtahub.st/skuza/vodka` primary + `github.com/skuza-oss/vodka` fallback, verifies `SHA256SUMS.txt`) and a custom-icon Desktop shortcut targeting `vodka-launcher.exe --play` (direct play using saved settings without opening the WebView GUI).
5. **Result:** **`28.7 fps` native median (`~57.4 fps` shown, up to `~71.8 fps`)**, **`5.1 ms` CPU prep**, **`6.18 GiB` median / `6.39 GiB` peak VRAM (`0` pressure samples)**, **`12.28 GiB` peak RAM**, and **`0` multi-second hitches**.

### Phase 7 — Updating Darner (`v2026.12.04.01` → `v2026.12.18.02`, `f37cfa589aff`)
1. Ran `Update-Darner.bat`, upgrading `darner.exe` to **`v2026.12.18.02`** (the new LARP-derived base using `%LOCALAPPDATA%\darner\cache-next\`).
2. Updated [darner/Play-Darner-8GB.bat](darner/Play-Darner-8GB.bat) to call `darner.exe run ... --console series-s --execute` directly (since upstream removed `scripts\play-rig.ps1`), with `DARNER_DLSS_PATH`, `DARNER_STREAMLINE_DIR`, `DARNER_FSR_PATH`, and `DARNER_MFG_UNLOCKER=1`.
3. On first start, Darner auto-set the `2048 MiB` NVIDIA shader heap (`0x80000000`), built `74,983` pipelines in `~26.6 min` (`1,594,869 ms`) into `cache-next\` (`3.45 GiB`, `93,729` files), and safely retired the old `%LOCALAPPDATA%\darner\cache\` (`2.84 GiB`).
4. **Result vs. `v2026.12.04.01` & VODKA `v0.8.1`:** CPU prep dropped **4–6×** (`15.7–24.8 ms` → **`3.7 ms`**) and RAM halved (`20.5–24.7 GB` → **`11.40 GiB`**), with `0` multi-second hitches (`265.9 ms` max in-world). However, default **DLSS Preset `M`** (`97–100%` GPU busy + `1,163 MB` shared VRAM) and **`~39 ms` Reflex sleeps** held native FPS at **`18.6` (`~37.2` FG)**, behind both `v2026.12.04.01` (`22.3` / `~44.6`) and **VODKA `v0.8.1`** (`28.7` / `~57.4` with RT ON).

---

## Mistakes We Made & Lessons Learned

1. **Skipping the Pagefile Fix at First:** Trying to tweak in-launcher settings (`Quality: 0`, `MemoryScale: 0.85`) could not bypass a `39.2 GB` Windows commit limit. Increasing the pagefile to raise Commit Limit to `57+ GB` was mandatory.
2. **Forgetting to Click `Set` in Windows Virtual Memory:** After typing `24576 / 32768` on `D:`, clicking `OK` without clicking **`Set`** first did not save `d:\pagefile.sys` in the registry (`PagingFiles`). Always verify the drive row updates before rebooting.
3. **Editing `settings.json` While Portheon Was Open:** Live GUI launchers overwrite their JSON config on exit—always close the launcher before editing config files.
4. **Running `DARNER_REFLEX=boost` with `MFGUnlocker`:** Forced `43.9 ms` Reflex sleeps and triggered a `waitCPUFence` 500 ms timeout + deadlock in `dlfg.cpp`. Stick to default Reflex `on`.
5. **Running Without `DARNER_MNK=1`:** Left Darner in controller-fallback mode (`I/J/K/L` camera, no mouse look, `Z/C` triggers).
6. **Expecting Auto-Save on Window Close:** Closing the game window loses unsaved world progress—always trigger an in-game Quick Save or checkpoint first.
7. **Hardcoding `main` in `Update-Darner.ps1`:** When `git.gtahub.st/TrustNo1/Darner` renamed `main` → `Main`, `git pull` broke until we added dynamic `git ls-remote --symref origin HEAD` detection.
8. **Running `larp.exe nv-profile --mb 1024` Without Admin:** Fails with `NvAPI_DRS_SetSetting failed (-137)` unless run from an **Administrator** PowerShell.
9. **LARP `stream_budget = 2800` Still Spilling 8 GB VRAM:** Left only `469 MiB` free (`7,550 / 8,192 MiB`), causing `0.5–1.7 s` frame-time hitches during streaming. Lowering `stream_budget = 2200` in `options.ini` (and optionally `F10 → Texture detail = 1 level down` live) gives safe VRAM headroom.
10. **LARP Launching Windowed & Using `X`/`Z` for Driving:** By default LARP starts windowed and uses console trigger keys (`X` = Gas, `Z` = Brake) in vehicles. Adding `$env:LARP_DISPLAY_MODE = 'borderless'` and `$env:LARP_KEYBOARD_DRIVING = '1'` in `bin\launch.ps1` (plus `keyboard_driving = 1` in `controls.ini`) fixes both so LARP launches borderless fullscreen and drives with **`W`/`S`** just like Darner.
11. **Extracting VODKA Loose Inside `_ All Launchers\`:** Extracting `vodka-win64.zip` directly into `_ All Launchers\` instead of `_ All Launchers\Vodka\` mixed VODKA's 13 subfolders (`cache`, `data`, `D3D12`, `dlss`, `streamline`, `mfg`, `shader-replace`, `scripts`, `logs`, `webview`, `licenses`, `linux`, `ultrawide`) at the root. Moving all 13 folders into `_ All Launchers\Vodka\` and updating `launcher-config.json` + `UserGpuPreferences` kept the `12.64 GB` cache and saves intact.
12. **Leaving VODKA's Default `30 fps` Cap & Skipping `vodka-launcher.exe --play`:** VODKA starts with `frame_rate = title (30)` and `frame_generation = off` in `settings.ini` until changed in `F10`, and running `vodka.exe` directly bypasses `launcher-config.json`. Setting `frame_rate = 60` + `frame_generation = 2x` in `F10` and pointing the Desktop shortcut to `vodka-launcher.exe --play` launches directly into the game with all launcher settings applied.

---

## Cache Locations & Disk Usage

See [docs/shader-and-cache-guide.md](docs/shader-and-cache-guide.md) for the full technical breakdown of how each launcher translates Xbox shaders, packed vs. per-file pipeline caches, and safe cleanup instructions.

| Launcher | Cache Path | Observed Size & File Count | Subfolder Breakdown | Notes |
|---|---|---|---|---|
| **Darner (`v2026.12.18.02`)** *(new `cache-next`)* | `%LOCALAPPDATA%\darner\cache-next` | **`3.45 GiB`** (`93,729` files) | `pipelines`: `74,536` (`2,464.2 MB`) · `shaders`: `19,186` (`740.8 MB`) · `dstorage`: `2` (`213.7 MB`) · `images`: `5` (`116.6 MB`) | Legacy `cache\` (`2.84 GiB`) removed; `%LOCALAPPDATA%\victory` junction kept clean |
| **Portheon & KLBF** *(legacy)* | `%LOCALAPPDATA%\victory\cache` *(junction → `darner\cache`)* | *Removed (`0 B`)* | Would rebuild `cache\` only if Portheon/KLBF is launched again | Junction points to `darner\`; `darner\cache-next` is separate |
| **LARP (`v1.1.6`)** | `<LARP_DIR>\cache` | **`~3.64 GB`** (`92,034` files) | `pipelines`: **`73,231`** files (`2,759.8 MB`) · `shaders`: `18,796` (`850.2 MB`) · `images`: `5` (`116.6 MB`) | Self-contained on game SSD (`D:`); keeps RAM ~`6 GB` |
| **VODKA (`v0.8.1`)** | `<VODKA_DIR>\cache` | **`12.64 GB`** (`101,161` files) | `dstorage`: `2` files (`10,192.8 MB`) · `pipelines`: `74,958` (`1,908.2 MB`) · `shaders`: `26,196` (`725.0 MB`) · `images`: `5` (`116.6 MB`) | Self-contained on `D:`; persistent ZLIB DirectStorage cache cuts load/streaming stalls |
| **NVIDIA DXCache** *(shared)* | `%LOCALAPPDATA%\NVIDIA\DXCache` | **`3.65 GB`** (`96` files) | Driver-compiled SASS blobs | Shared across all DX12 games & launchers |

---

## What We're Planning Next

- [x] Finish **LARP `v1.1.6`** initial pipeline compilation and run 4 tuning passes → confirmed **Darner** beat LARP `v1.1.6` on 8 GB VRAM.
- [x] Benchmark **VODKA `v0.8.1`** (`skuza-oss/vodka`) → confirmed **VODKA `v0.8.1`** beats both Darner and LARP `v1.1.6` on 8 GB VRAM (`28.7` native / `~57.4` FG FPS, Hardware RT ON, `0` VRAM pressure).
- [ ] Track future **VODKA** releases via [vodka/Update-Vodka.bat](vodka/Update-Vodka.bat) and **Darner** updates via [darner/Update-Darner.bat](darner/Update-Darner.bat).
- [ ] Clean up unused `<LARP_DIR>\cache` (`~3.64 GB`) once sticking with **VODKA `v0.8.1`** as the daily driver.
