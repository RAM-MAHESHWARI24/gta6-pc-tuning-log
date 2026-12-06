# Portheon Leonida Edition — Experience & 8 GB Settings

Portheon was the **first launcher** we tested out of the bundled repack launchers.

## Measured Results on RTX 3070 Laptop (8 GB VRAM)
- **Before pagefile fix:** `0.1–0.2 fps` (`5,040–10,065 ms/frame`), 97 failed pipelines (`0x8007000E`), `memguard` floor blocks.
- **After pagefile (`57.2 GB` commit) + Full Preload (`93,553` pipelines) + AMD FSR 3 `2x`:**
  - **Native FPS:** `14.8–22.0 fps` (`45.5–67.4 ms/frame`)
  - **On-Screen FPS (FSR 3 `2x`):** `~30–44 fps`
  - **CPU Overhead:** `38–41 ms` preparing + `11–14.7 ms` copy-back
  - **VRAM:** `7.0–7.7 GB / 8 GB` (very tight; `79–193` dropped draws/frame)

## Useful Portheon Hotkeys
- **`F1`** — Live settings menu
- **`F2`** — FPS bottleneck indicator
- **`F3`** — Stats overlay
- **`F8` / `F7`** — Free VRAM mid-session

## Notes
- To enable AMD FSR 3 `2x` Frame Gen locally without downloading, copy AMD's FidelityFX DX12 DLLs into `Portheon Leonida Edition\engine\fidelityfx\`.
- Always close `Portheon Leonida Edition.exe` before manually editing `%LOCALAPPDATA%\Portheon\settings.json`.
- See `settings.example.json` for our final working 8 GB configuration.
