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
| **NVIDIA Driver (`DXCache`)** | Automatic driver-level DXIL → SASS compilation whenever any launcher calls `CreatePipelineState` | `%LOCALAPPDATA%\NVIDIA\DXCache\` | `96` binary driver cache blobs | **`3.65 GB`** (`96` files) | Managed by NVIDIA driver | **Yes** — shared across all DX12 games & launchers |

> **Total combined disk footprint** when keeping Portheon/Darner + LARP + NVIDIA DXCache installed simultaneously: **~10.1 GB** (`~6.44 GB` on `C:` + `~3.64 GB` on `D:`).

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

### 2. LARP (One-File-Per-Pipeline Disk Cache)
- LARP stores each compiled pipeline as its **own individual file on disk** (`73,231` files in `<LARP_DIR>\cache\pipelines\`, totaling `2,759.8 MB`), plus `18,796` shader files (`850.2 MB`).
- **Pros:**
  - **Dramatically lower RAM usage** (`~5.6–6.3 GB` RAM during compilation vs. `20+ GB` on Victory/Darner) because pipelines don't all sit in huge monolithic in-memory heaps.
  - **Portable & OS-drive friendly:** everything stays inside `<LARP_DIR>\cache\` on your game SSD (`D:`), keeping `C:` clean.
  - Never collides with Darner or Portheon configs/caches.
- **Cons:**
  - **~92,000+ small files** on disk: antivirus real-time scanning (Windows Defender) can slow down compilation and deletion unless `<LARP_DIR>\cache` is excluded or you're on a fast NVMe SSD.
  - First-time background pipeline build takes **~60–80 minutes** on an 8C/16T laptop CPU (watching `play.log.err` tick down `N being made` to `0`). Once built, subsequent launches reuse the disk cache immediately.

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
- **If keeping Darner (removing LARP):** Delete `<LARP_DIR>\cache\` to immediately reclaim **`~3.64 GB`** on `D:`.
- **If keeping LARP (removing Darner/Portheon):** Delete `%LOCALAPPDATA%\darner\cache\` to immediately reclaim **`2.79 GB`** on `C:` (keep `%LOCALAPPDATA%\darner\data\` if you still need your backup saves!).
- **Leave `%LOCALAPPDATA%\NVIDIA\DXCache\` alone:** Windows and the NVIDIA driver manage its size automatically, and deleting it will force all your DX12 games to recompile shaders on next launch.
