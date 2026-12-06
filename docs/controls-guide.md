# Keyboard & Mouse Control Mapping Guide

## 1. Darner (`bindings.ini` with `DARNER_MNK=1` & `DARNER_MOUSE_CAPTURE=1`)

Config file location: `%LOCALAPPDATA%\darner\bindings.ini` (also customizable in-game via **`F1 → KEY BINDINGS`**).

### Mouse
| Input | Mapped Console Control | In-Game Action |
|---|---|---|
| **Move Mouse** | Right Stick (Native Raw Input) | Camera / Aim |
| **Left Click (`Mouse1`)** | **`RT`** (Right Trigger) | Shoot / Fire |
| **Right Click (`Mouse2`)** | **`LT`** (Left Trigger) | Aim |
| **Middle Click (`Mouse3`)** | **`RS`** (Right Stick Click) | Look Behind |

### Keyboard
| Key | Console Control | Typical Action |
|---|---|---|
| **`W` / `A` / `S` / `D`** | Left Stick | Move on foot; in a vehicle, **`W`** = Gas (`RT`), **`S`** = Brake/Reverse (`LT`), **`A`/`D`** = Steer |
| **`Ctrl`** | **`LS`** (Left Stick Click) | Crouch / Stealth |
| **`Shift`** or **`Enter`** | **`A`** | Sprint / Confirm |
| **`R`** or **`Backspace`** | **`B`** | Reload / Melee / Back / Cancel |
| **`Space`** | **`X`** | Jump / Climb / Handbrake |
| **`F`** | **`Y`** | Enter / Exit Vehicle |
| **`Q`** *(or `Tab`)* | **`LB`** | Menu Left Tab / Weapon Wheel / Radio Wheel |
| **`E`** | **`RB`** | Menu Right Tab / Take Cover / Secondary Action |
| **`Esc`** | **`Menu`** | Pause Menu / Map |
| **`V`** | **`View`** | Camera View / Interaction Menu |
| **`Arrow Keys`** | **D-Pad** | Phone (`Up Arrow`) / Character Switch / HUD |

### Darner Hotkeys
- **`F1`** — Darner settings menu (Graphics, Screen Effects, Key Bindings, Map Key Speed)
- **`F2`** — FPS / bottleneck advisor overlay
- **`F3`** — Performance & VRAM stats overlay
- **`F8`** — Toggle vehicle camera auto-center
- **`F9`** — Toggle mouse capture (lock for camera vs. free cursor)
- **`[` / `]`** — Decrease / increase mouse sensitivity live

---

## 2. LARP (`controls.ini` + `LARP_KEYBOARD_DRIVING=1`, Raw Input enabled by default)

Config file location: `<LARP_DIR>\controls.ini` (also customizable live in-game via **`F10 → Controls`**).

> **Important for Unified Driving Controls:** By default, LARP drives using console triggers (`X` = Gas / `RT`, `Z` = Brake / `LT`). Set **`keyboard_driving = 1`** in `controls.ini` and **`$env:LARP_KEYBOARD_DRIVING = '1'`** in `bin\launch.ps1` so **`W` = Gas** and **`S` = Brake/Reverse**—matching Darner!

| Key / Mouse | Action |
|---|---|
| **Move Mouse / `LMB` / `RMB`** | Camera / Shoot / Aim; World Map supports click = waypoint, drag = pan, wheel = zoom |
| **`W` / `A` / `S` / `D`** | Move on foot; with `keyboard_driving = 1`, **`W` = Gas**, **`S` = Brake/Reverse**, **`A`/`D` = Steer** |
| **`Shift` / `Enter`** | Sprint / Confirm |
| **`Space`** | Jump / Handbrake |
| **`R` / `Backspace`** | Reload / Cancel |
| **`F`** | Enter / Exit Vehicle |
| **`G`** | Interact |
| **`Q`** | Menu Left Tab / Weapon Wheel (`LB`) |
| **`E`** | Menu Right Tab / Cover (`RB`) |
| **`Ctrl`** | Crouch |
| **`C`** | Look Behind |
| **`V`** | Camera View |
| **`M`** | World Map |
| **`Esc` / `P`** | Menu / Pause |
| **`Arrow Keys`** | D-Pad (`Up Arrow` = Phone) |
| **`Z` / `X`** | Keyboard fallbacks for Aim / Shoot |

### LARP Hotkeys
- **`F7`** — First-person view
- **`F9`** — Performance & VRAM panel
- **`F10`** — Live settings menu (DLSS, Frame Generator [DLSS FG / FSR 3 / MVFG], Controls)
