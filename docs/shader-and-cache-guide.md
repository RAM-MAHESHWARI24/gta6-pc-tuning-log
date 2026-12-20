# Shader & Pipeline Compilation Guide (How Each Launcher Builds & Stores Caches)

Xbox Series X|S builds ship with console-compiled **AMD RDNA 2 / Xbox DXIL shaders and Pipeline State Objects (PSOs)**. Before a Windows PC GPU (like an NVIDIA RTX 3070) can render a single frame, the compatibility layer has to:

1. **Translate** the Xbox shader bytecode into standard PC **DirectX 12 DXIL** (`shaders/`).
2. **Assemble** D3D12 graphics, compute, and mesh **Pipeline State Objects (PSOs)** (`pipelines/`).
3. **Hand them to your GPU driver** (NVIDIA/AMD), which compiles DXIL into native GPU machine code (NVIDIA **SASS**) and stores it in the driver cache (`%LOCALAPPDATA%\NVIDIA\DXCache`).

Because GTA VI contains **~75,000–93,000+ pipelines**, *how* and *where* each launcher compiles and stores these files directly determines your **first-boot wait time, RAM usage, SSD space, and in-game stutter**.

---

## Side-by-Side Comparison (Measured on This 8 GB RTX 3070 Laptop)

| Launcher | Compilation Method | Cache Location | Exact Subfolder Breakdown (Measured) | Total Cache Size & File Count | RAM During Compile / Play | Shared With Others? |
|---|---|---|---|---|---|---|
| **Portheon Leonida Edition** *(Victory-based)* | Manual **Full Preload** button in GUI (`93,553` pipelines) before play; otherwise compiles mid-frame (causes heavy stutter / OOM if pagefile is small) | `%LOCALAPPDATA%\victory\cache\` *(NTFS Junction → `darner\cache` once Darner is installed)* | Shares `shaders/`, `pipelines/`, `images/` with Darner | **`2.79 GB`** (`26,233` files) | High (`21–38 GB` commit if unpreloaded; `~21 GB` after preload) | **Yes** — junctioned to `darner` |
| **Darner (`v2026.12.04.01`)** | Automatic **dedicated preloader** (`darner-preload-*.log`, `78,694` pipelines) before entering the world | `%LOCALAPPDATA%\darner\cache\` | • `pipelines\`: **10 packed library files** (`1,283.5 MB`)<br>• `shaders\`: `26,192` files (`985.6 MB`)<br>• `images\`: `30` files (`587.0 MB`)<br>• `cpu-mirrors\`: `0` files (`0 MB`) | **`2.79 GB`** (`26,233` files) | `18.3–24.7 GB` peak working set during play | **Yes** — `%LOCALAPPDATA%\victory` points here |
| **KLBF** *(Victory-based)* | One-time **shader prep pass** before gameplay (tracked by `prepared-1080p.txt` in our helper script) | `%LOCALAPPDATA%\victory\cache\` | Same Victory layout (`shaders/`, `pipelines/`, `images/`) | Shares the `2.79 GB` Victory/Darner cache | Similar to Portheon | **Yes** — uses `%LOCALAPPDATA%\victory` |
| **LARP (`v1.1.6`)** | **Asynchronous background compilation** on first launch while the game sits at the start screen (~385–500 pipelines/min on 8C/16T) | `<LARP_DIR>\cache\` *(portable, stays on your game drive!)* | • `pipelines\`: **`73,231` individual files** (`2,759.8 MB`)<br>• `shaders\`: `18,796` files (`850.2 MB`)<br>• `images\`: `5` files (`116.6 MB`)<br>• `dstorage\`: `2` files (`0 MB`) | **`~3.64 GB`** (`92,034` files) | **Very low:** `5.6–6.3 GB` RAM and `~3.1 GB` VRAM during compile | **No** — 100% isolated inside `Larp\` |
| **VODKA (`v0.8.1`)** | Offline **`prepare-shaders` (`Full`)** (`25,758/25,985` in ~20 min) + first-launch render-phase PSO build (`83,489` in ~22 min) | `<VODKA_DIR>\cache\` *(portable with `vodka-portable.txt`)* | • `dstorage\`: `2` files (`10,192.8 MB`)<br>• `pipelines\`: `74,958` files (`1,908.2 MB`)<br>• `shaders\`: `26,196` files (`725.0 MB`)<br>• `images\`: `5` files (`116.6 MB`) | **`12.64 GB`** (`101,161` files) | `~8.0–12.3 GiB` RAM during play (`~6.2–6.4 GiB` VRAM) | **No** — 100% isolated inside `Vodka\` |
| **NVIDIA Driver (`DXCache`)** | Automatic driver-level DXIL → SASS compilation whenever any launcher calls `CreatePipelineState` | `%LOCALAPPDATA%\NVIDIA\DXCache\` | `96` binary driver cache blobs | **`3.65 GB`** (`96` files) | Managed by NVIDIA driver | **Yes** — shared across all DX12 games & launchers |

> **Total combined disk footprint** when keeping Portheon/Darner + LARP + VODKA + NVIDIA DXCache installed simultaneously: **~22.7 GB** (`~6.44 GB` on `C:` + `~16.28 GB` on `D:`).

---

## Architectural Differences: Why Darner Uses 10 Pipeline Files vs. LARP's 73,231

### 1. Darner / Portheon / KLBF (Packed Pipeline Libraries)
- Darner packs compiled D3D12 pipelines into **10 large library files** (`1,283.5 MB` total in `cache\pipelines\`).
- **Pros:**
  - Very friendly to the Windows filesystem (only `26,233` total files across the whole cache).
  - Fast sequential reads on startup (`~4–5 minutes` to warm/preload on NVMe).
  - Deleting or backing up the cache is instant.
- **Cons:**
  - Keeps large pipeline & resource heaps mapped in memory, leading to **`18–25 GB` RAM / `33–50+ GB` Windows commit usage** (which is why expanding the Windows pagefile to `57+ GB` commit limit is mandatory on 32 GB systems).
  - Stored on `C:` (`%LOCALAPPDATA%`) by default, consuming OS drive space.

### 2. LARP & VODKA (One-File-Per-Pipeline Disk Cache + Persistent DirectStorage)
- Both LARP and VODKA store each compiled pipeline as its **own individual file on disk** (`73,231` files in LARP; `74,958` files / `1,908.2 MB` in VODKA `v0.8.1`), plus translated shaders (`~26,196` files / `725.0 MB` in VODKA).
- **VODKA `v0.8.1` additions:** Adds an offline **`prepare-shaders` (`Full`)** pass (`25,758/25,985` shaders in `~19.9 min`), a persistent ZLIB **`dstorage\`** decode store (`10,192.8 MB` across `2` files on `D:` so streamed assets decompress once), a **driver `DXCache` working-set trimmer** (`drivercache`), and verified per-profile shader keys (`v0.8.1` keeps 100% of `v0.8.0` translations warm).
- **Pros:**
  - **Much lower RAM usage than Darner/Victory** (`~5.6–6.3 GB` on LARP, `~8–12.3 GiB` on VODKA vs. `20–25 GB` on Darner) because pipelines don't sit in huge monolithic in-memory heaps.
  - **Portable & OS-drive friendly:** everything stays inside `<LARP_DIR>\cache\` or `<VODKA_DIR>\cache\` on `D:`, keeping `C:` clean.
  - Never collides with Darner or Portheon configs/caches.
- **Cons:**
  - **~92,000–101,000+ small files** on disk (`~12.64 GB` total on VODKA including the `10.0 GB` DirectStorage store): antivirus real-time scanning (Windows Defender) can slow down compilation and deletion unless excluded or on a fast NVMe SSD.
  - First-time full build takes **~42 minutes** on VODKA (`~20 min` offline `prepare-shaders` + `~22 min` first-launch render-phase PSOs) or **~60–80 minutes** on LARP. Once built, subsequent launches reuse the disk cache immediately.

---

## Important Gotcha: The `victory` → `darner` NTFS Junction

When Darner installs/runs on a machine that previously ran Portheon or KLBF, it creates a **Windows NTFS Directory Junction**:

```text
%LOCALAPPDATA%\victory  --->  %LOCALAPPDATA%\darner
```

What this means in practice:
- **No duplicate disk space:** Even though Windows Explorer shows both `%LOCALAPPDATA%\victory` (`2.79 GB`) and `%LOCALAPPDATA%\darner` (`2.79 GB`), they are the **exact same folder on disk** (`2.79 GB` total, NOT `5.58 GB`).
- **Careful when cleaning up:** If you delete files *inside* `%LOCALAPPDATA%\victory\cache`, you are also deleting Darner's cache! To safely remove the junction without touching Darner's files, remove only the junction link itself (`rmdir "%LOCALAPPDATA%\victory"` in Command Prompt—never `rm -rf`).

---

## When Do Shaders Have to Rebuild?

| Event | Rebuilds Launcher `shaders/` & `pipelines/`? | Rebuilds NVIDIA `DXCache`? |
|---|---|---|
| Normal game relaunch | **No** (loads from disk) | **No** |
| Changing DLSS mode or Frame Gen | **No** (at most a tiny `images/` entry) | **No** |
| Updating **NVIDIA GPU Driver** | **No** (launcher DXIL stays valid) | **Yes** (driver recompiles SASS; much faster than a full first-time build) |
| Updating **Darner** or **LARP** with shader translator changes | **Sometimes** (launcher checks `translator.txt` / version hash and rebuilds changed shaders) | **Partial** |
| Switching from **Darner** to **LARP** | **Yes** (separate cache formats & folders) | **Partial** |

---

## Safe Cleanup Guide (After You Pick Your Daily Driver)

Once you've benchmarked and chosen a single launcher to keep:
- **If keeping VODKA (removing LARP / Darner):** Delete `<LARP_DIR>\cache\` (`~3.64 GB` on `D:`) and/or `%LOCALAPPDATA%\darner\cache\` (`2.79 GB` on `C:`, keeping `data\` if you need backup saves). Note that deleting `<VODKA_DIR>\cache\dstorage\` reclaims `~10 GB` on `D:` at the cost of re-decoding streamed assets during play.
- **If keeping Darner (removing LARP / VODKA):** Delete `<LARP_DIR>\cache\` (`~3.64 GB`) and `<VODKA_DIR>\cache\` (`12.64 GB`) on `D:`.
- **Leave `%LOCALAPPDATA%\NVIDIA\DXCache\` alone:** Windows and the NVIDIA driver manage its size automatically, and deleting it will force all your DX12 games to recompile shaders on next launch.
