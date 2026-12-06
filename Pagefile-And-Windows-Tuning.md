# General Windows & System Tuning (Applies to All Launchers)

These system-level changes fixed the biggest bottlenecks before tuning individual launchers on an **8 GB RTX 3070 Laptop + 32 GB RAM**.

---

## 1. Increase Windows Pagefile (Mandatory for 32 GB RAM)
- **Why:** Compatibility layers like Portheon and Darner commit **27–38 GB+** of virtual memory during world loading and pipeline compilation. On a 32 GB PC with Windows' default ~6–8 GB pagefile (`~37–39 GB` total commit limit), Direct3D 12 fails pipeline creation with **`0x8007000E`** (`E_OUTOFMEMORY`), causing `0.1–0.2 fps` (5–10 second) stalls.
- **Steps:**
  1. Press `Win + R` → type `sysdm.cpl` → Enter.
  2. **Advanced** tab → **Performance: Settings** → **Advanced** tab → **Virtual memory: Change...**
  3. Uncheck **"Automatically manage paging file size for all drives"**.
  4. Keep **`C:`** as **System managed size**.
  5. Select your **NVMe game drive (e.g., `D:`)** → **Custom size**:
     - **Initial size (MB):** `24576` (24 GB) — or `32768` (32 GB)
     - **Maximum size (MB):** `32768` (32 GB)
  6. **Important:** Click **`Set`** and verify the drive list shows `24576 - 32768`, then click **OK → OK → Restart Windows**.
- **Result on our rig:** Commit limit jumped from **39.26 GB → 57.19 GB**, eliminating every `0x8007000E` and `memguard` error.

---

## 2. Power Plan, Thermal Mode, & Dedicated GPU Preference
- **Laptop Thermal Profile:** Switch to **Performance / Turbo** mode (e.g., `Fn + Q` → Red LED on Legion laptops) while plugged into AC power so the GPU unlocks full wattage (120–150 W instead of ~110 W).
- **Windows Power Plan & GPU Preference:** Run [Setup-Power-And-GPU.ps1](Setup-Power-And-GPU.ps1) to switch Windows from `Balanced` to **High Performance** and lock all launcher/game executables to **High Performance GPU** (`GpuPreference=2`).
- **Hardware-Accelerated GPU Scheduling (HAGS):** Ensure it is **ON** (`Settings → System → Display → Graphics → Default graphics settings`). Required for Frame Generation.

---

## 3. Run Normally (Not as Administrator)
- Launch games normally (not elevated) so NVIDIA stores its `DXCache` in the standard user profile.
- The **only** command that needs an Administrator PowerShell is LARP's one-time NVIDIA driver heap profile fix (`bin\larp.exe nv-profile --mb 1024`).

---

## 4. Desktop Shortcut with Official Box-Art Icon
- Run [Create-Desktop-Shortcut.ps1](Create-Desktop-Shortcut.ps1) to convert the game folder's `xbs_logo_480.png` into a crisp 6-resolution (`16–256 px`) `gta6.ico` and create a Desktop `.lnk` shortcut pointing to your preferred launcher script.
