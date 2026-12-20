# GTA VI File Inventory, Ownership, & Disk Space Cleanup Guide

This inventory tracks **every folder, cache, pagefile, shortcut, and registry entry** created for GTA VI across the DODI repack installation and our launcher testing (**Portheon**, **KLBF**, **Darner**, **LARP**, and **VODKA**) so space can be reclaimed cleanly once a single setup is chosen or after uninstalling.

> **Sanitization note:** Paths below use `<INSTALL_ROOT>` (e.g. `<GAME_DRIVE>:\Games\Grand Theft Auto VI`), `<LAUNCHERS_DIR>` (`<INSTALL_ROOT>\_ All Launchers`), `<DESKTOP>`, and `%LOCALAPPDATA%`. Sizes were measured directly on disk (`1 GiB = 1024 MiB`); NTFS junctions are marked so shared folders are not double-counted.

---

## 1. Space Summary (At a Glance)

| Category | Size | Files | Who Created It |
|---|---:|---:|---|
| **Base Game (`<INSTALL_ROOT>\Game\`)** | **`208.63 GiB`** | `111` | **DODI Repack** (+ `bindings.ini` written by VODKA `v0.8.1`) |
| **All Launchers (`<LAUNCHERS_DIR>\`, 9 folders)** | **`18.63 GiB`** | `196,826` | **DODI Repack** (6 folders) + **Us / Larps / Darner / VODKA** (3 folders) |
| **GTA-Specific `%LOCALAPPDATA%` (`darner\`, `portheon\`, `victory` junction)** | **`3.91 GiB`** | `94,092` | **Darner `v2026.12.18.02`** (`cache-next\`) & **Portheon** *(old `darner\cache\` `2.84 GiB` deleted)* |
| **Uninstaller & This Repo (`Uninstall\`, `gta6-pc-tuning-log\`)** | **`2.4 MB`** | `149` | **DODI Repack** & **Us** |
| **Total GTA-Specific Footprint** | **`231.17 GiB`** | **`291,178`** | — |
| **Manual Custom Pagefile (`<DATA_DRIVE>:\pagefile.sys`)** | **`24.00 GiB`** | `1` | **Us** (manually expanded Windows Virtual Memory for Portheon/Darner) |
| **Shared GPU/OS Shader Caches (`NVIDIA\DXCache`, `D3DSCache`)** | **`15.11 GiB`** | `166` | **NVIDIA Driver** & **Windows Direct3D** *(shared across ALL DX12 games)* |

---

## 2. Complete Location-by-Location Breakdown

### A. Install Root (`<INSTALL_ROOT>\`)

| Path | Size | Files | Created By | Notes / Cleanup |
|---|---:|---:|---|---|
| `Game\` | `208.63 GiB` | `111` | **DODI Repack** (+ `bindings.ini` `1.5 KB` by **VODKA `v0.8.1`**, `victory.exe` `16.0 MB` bundled) | Core Xbox Series build (`levels.rpf`, `audio.rpf`, `movies.rpf`, `game_scarlett_master.exe`, etc.). **Keep while playing.** |
| `Uninstall\` | `2.1 MB` | `6` | **DODI Repack** | Repack uninstaller (`unins000.exe`, `unins000.dat`, UI assets). |
| `gta6-pc-tuning-log\` | `0.3 MB` | `143` | **Us** | This Git documentation & helper scripts repository. |

### B. Launchers Directory (`<LAUNCHERS_DIR>\` — `18.63 GiB` Total)

| Folder | Size | Files | Created By | Breakdown / Safe to Delete? |
|---|---:|---:|---|---|
| `Vodka\` | **`12.82 GiB`** | `101,691` | **Us + VODKA `v0.8.1`** | • `cache\` (`12.64 GiB`, `101,161` files: `dstorage` `10,192.8 MB`, `pipelines` `1,908.2 MB`, `shaders` `725.0 MB`, `images` `116.6 MB`)<br>• `webview\` (`32.1 MB`, `285` files)<br>• `data\` (`2.6 MB`, `22` files — saves & `settings.ini`)<br>• Binaries, runtimes (`D3D12` `4.7 MB`, `dlss` `56.2 MB`, `streamline` `9.9 MB`, `mfg` `15.1 MB`), `shader-replace` (`6.4 MB`), `logs` (`1.6 MB`), `gta6.ico`, `Update-Vodka.*`. **Current daily driver — KEEP.** |
| `Larp\` | **`4.70 GiB`** | `94,163` | **Us + LARP `v1.1.6`** | • `cache\` (`4.45 GiB`, `93,870` files)<br>• `data\` (`2.6 MB`, `16` files — saves)<br>• Binaries, `mfg`, `dlss`, `ffx-fg`, `gta6.ico`, `Update-Larp.*`. **Safe to delete** (`4.70 GiB` freed) once sticking with VODKA. |
| `Darner\` | **`406.8 MB`** (`0.40 GiB`) | `910` | **Us + Darner (`v2026.12.04.01` → `v2026.12.18.02`)** | Git clone (`git.gtahub.st/TrustNo1/Darner`), `darner.exe` (`v2026.12.18.02`) + `darner.exe.bak` (`v2026.12.04.01`), `nvidia-sdk`, `amd-sdk`, `gta6.ico`, `Update-Darner.*`. **Safe to delete** (`0.40 GiB`) if dropping Darner. |
| `Portheon Leonida Edition\` | `284.8 MB` | `22` | **DODI Repack + Us** | `engine\` (`105.2 MB`), GUI exe, FSR DLLs added by us, `save\` (`0.3 MB`). **Safe to delete** if unused. |
| `KLBF\` | `155.8 MB` | `17` | **DODI Repack + Us** | Bundled launcher + FSR DLLs & helper scripts added by us. **Safe to delete** if unused. |
| `Americas Launcher\` | `155.6 MB` | `2` | **DODI Repack** | Unused bundled launcher. **Safe to delete.** |
| `VIctory AMD\` | `100.5 MB` | `12` | **DODI Repack** | Unused AMD-only bundled launcher. **Safe to delete.** |
| `VIctory NVIDIA\` | `16.0 MB` | `1` | **DODI Repack** | Unused bundled `victory.exe`. **Safe to delete.** |
| `foxhound\` | `10.5 MB` | `4` | **DODI Repack** | Unused bundled launcher. **Safe to delete.** |

### C. `%LOCALAPPDATA%` (Windows User AppData Local)

| Path | Size | Files | Created By | Notes / Cleanup |
|---|---:|---:|---|---|
| `%LOCALAPPDATA%\darner\` | **`3.89 GiB`** (`3,980.6 MB`) | `94,033` | **Darner `v2026.12.18.02`** *(legacy `cache\` `2.84 GiB` & `warmed\` deleted)* | • `cache-next\` (`3.45 GiB` / `3,535.4 MB`, `93,729` files: `pipelines` `2,464.2 MB`, `shaders` `740.8 MB`, `dstorage` `213.7 MB`, `images` `116.6 MB`)<br>• `logs\` (`260.6 MB`, `12` files — `rig-runs.csv` + play/preload logs)<br>• `nvidia-sdk\` (`66.6 MB`), `amd-fidelityfx\` (`28.4 MB`), `mfg-unlocker\` (`15.1 MB`)<br>• `data\` (`60.7 MB`, `21` files — Darner/Victory saves)<br>• `shader-replace\` (`13.9 MB`, `246` files — written by `v2026.12.18.02`) |
| `%LOCALAPPDATA%\victory\` | `0 B` (**Junction**) | `0` | **Darner** | **NTFS Directory Junction → `%LOCALAPPDATA%\darner`**. Uses zero extra disk space. **Remove the junction link itself (`rmdir "%LOCALAPPDATA%\victory"` in CMD) before deleting `%LOCALAPPDATA%\darner\`.** |
| `%LOCALAPPDATA%\portheon\` | `21.3 MB` | `59` | **Portheon Leonida Edition** | `settings.json`, `backups\`, `logs\`, `music.mp3`, `portheon.ico`. **Safe to delete** if dropping Portheon. |
| `%LOCALAPPDATA%\NVIDIA\DXCache\` | **`6.16 GiB`** (`6,303.6 MB`) | `106` | **NVIDIA Driver** | Driver-compiled SASS blobs across **all** DX12 games + launchers. Driver-managed; **leave alone** unless troubleshooting. |
| `%LOCALAPPDATA%\D3DSCache\` | **`8.96 GiB`** (`9,172.7 MB`) | `60` | **Windows Direct3D** | Shared Windows DirectX shader cache across **all** DX12 apps/games. Clear only via Windows **Disk Cleanup → DirectX Shader Cache** if needed. |

### D. Windows System, Desktop, & Registry Items

| Item | Size | Created By | Notes / Cleanup |
|---|---:|---|---|
| `<DATA_DRIVE>:\pagefile.sys` | **`24.00 GiB`** (`24,576 MB`) | **Us** (Windows Virtual Memory) | Added to raise commit limit (`39.2 → 57.2+ GB`) for Portheon/Darner (`C:\pagefile.sys` remains system-managed at `9.00 GiB`). VODKA `v0.8.1` peaked at `20.68 GiB` commit, so `<DATA_DRIVE>:\pagefile.sys` can be shrunk or removed once Darner/Portheon are retired. |
| `<DESKTOP>\Grand Theft Auto VI DARNER.lnk` | `1.4 KB` | **Us** (`Create-Desktop-Shortcut.ps1`) | Points to updated `Darner\Play-Darner-3070-8GB.bat` (`v2026.12.18.02` direct `darner.exe run`). |
| `<DESKTOP>\Grand Theft Auto VI LARP.lnk` | `1.3 KB` | **Us** (`Create-Desktop-Shortcut.ps1`) | Points to `Larp\series-s.cmd`. |
| `<DESKTOP>\Grand Theft Auto VI VODKA.lnk` | `1.3 KB` | **Us** (`Create-Desktop-Shortcut.ps1`) | Points to `Vodka\vodka-launcher.exe --play`. |
| `HKCU:\Software\Microsoft\DirectX\UserGpuPreferences` | `0 B` (Registry) | **Us** (`Setup-Power-And-GPU.ps1`) | `GpuPreference=2;` entries for `game_scarlett_master.exe`, `victory.exe`, `Portheon`, `KLBF`, `darner.exe`, `larp.exe`, and `Vodka\vodka.exe`. |
| NVIDIA Driver Profile (`0x001ABC0F`) | `0 B` (Driver DRS) | **LARP / Darner / VODKA** (`nv-profile`) | Sets NVIDIA shader heap to `1024–2048 MiB` (`0x40000000`) to prevent `0x887A0005` Device Lost on 8 GB GPUs. |

---

## 3. Cleanup Playbooks

### Option 1 — Keep Only VODKA `v0.8.1` + Base Game (**Reclaims `9.72 GiB` immediately, up to `33.72 GiB` with pagefile**)
1. Back up saves first if desired: `<LAUNCHERS_DIR>\Larp\data\`, `%LOCALAPPDATA%\darner\data\`, `<LAUNCHERS_DIR>\Portheon Leonida Edition\save\`.
2. Delete the 6 unused/older repack launchers (`Americas Launcher`, `foxhound`, `KLBF`, `Portheon Leonida Edition`, `VIctory AMD`, `VIctory NVIDIA`) → **`0.71 GiB`** (`723.2 MB`).
3. Delete `<LAUNCHERS_DIR>\Larp\` → **`4.70 GiB`**.
4. Delete `<LAUNCHERS_DIR>\Darner\` → **`0.40 GiB`**.
5. In **Command Prompt**, unlink the junction **first** so you don't touch unexpected targets, then delete Darner/Portheon AppData:
   ```cmd
   rmdir "%LOCALAPPDATA%\victory"
   ```
   Then delete `%LOCALAPPDATA%\darner\` (**`3.89 GiB`**) and `%LOCALAPPDATA%\portheon\` (**`21.3 MB`**).
6. Remove `<DESKTOP>\Grand Theft Auto VI DARNER.lnk` and `<DESKTOP>\Grand Theft Auto VI LARP.lnk`.
7. *(Optional)* Reclaim **`24.00 GiB`** by shrinking/removing `<DATA_DRIVE>:\pagefile.sys` in `sysdm.cpl` → Virtual Memory (keep `C:` System Managed), and/or reclaim **`~10.0 GiB`** by deleting `<LAUNCHERS_DIR>\Vodka\cache\dstorage\` (VODKA will re-decode streamed assets when played).

### Option 2 — Complete Removal (Done With GTA VI Completely — **Reclaims `~255.2 GiB`**)
1. Follow all steps in Option 1, **plus** delete `<LAUNCHERS_DIR>\Vodka\` (**`12.82 GiB`**), `<INSTALL_ROOT>\Game\` (**`208.63 GiB`**), `<INSTALL_ROOT>\Uninstall\` (`2.1 MB`), and `<DESKTOP>\Grand Theft Auto VI VODKA.lnk`.
2. Remove `<DATA_DRIVE>:\pagefile.sys` (**`24.00 GiB`**) in `sysdm.cpl` and reboot.
3. *(Optional)* Run Windows **Disk Cleanup → DirectX Shader Cache** if you also want to trim `%LOCALAPPDATA%\D3DSCache\` (`8.96 GiB`), and remove the GTA VI entries under `HKCU:\Software\Microsoft\DirectX\UserGpuPreferences`.
