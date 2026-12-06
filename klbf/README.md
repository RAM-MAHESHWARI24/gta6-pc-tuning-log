# KLBF — 1080p 8 GB VRAM Helper Scripts

> **Testing Status:** We configured KLBF, placed the AMD FidelityFX DLLs in `ffx-fg\`, and dry-run verified these scripts with `-PrintSettings`, **but we did not run a live gameplay benchmark on KLBF**—we moved directly to **Darner `v2026.12.04.01`** immediately afterward. These scripts are included for anyone who wants to test KLBF on an 8 GB GPU.

The bundled KLBF `Start.ps1` defaults to `OUTPUT = '1440'` (`VICTORY_RENDER_SCALE = '0.75'`), which is heavy for an 8 GB laptop GPU.

These scripts wrap KLBF's `scripts\play-nvidia.ps1` with:
- **Series S 1080p output** (`720p` internal → **DLSS to `1080p`**)
- **`VICTORY_EVICT=1` / `VICTORY_EVICT_MB=6144`** (6 GB VRAM eviction cap for 8 GB cards)
- **Optional AMD FSR 3.1 `2x` Frame Generation** (`Play-1080p-DLSS-FG.bat`; place FidelityFX DLLs in `KLBF\ffx-fg\`)
- Automatic one-time shader prep (`prepared-1080p.txt`)

## Usage
Copy `Play-1080p.ps1`, `Play-1080p-DLSS-FG.bat`, and `Play-1080p-DLSS.bat` into your `KLBF\` folder and double-click either `.bat` file.
