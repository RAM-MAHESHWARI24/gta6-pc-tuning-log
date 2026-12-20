# Sanitized Benchmark & Diagnostic Log Excerpts

*(Usernames, hostnames, and local drive paths have been generalized to `<USER>` and `<GAME_DIR>`.)*

---

## 1. Portheon — Before Pagefile Fix (`0.1–0.2 fps`, `0x8007000E` OOM)

Windows Commit Limit was `39.26 GB` (`31.19 GB` RAM + ~`8 GB` pagefile) while `Committed Bytes` hit `38.11 GB`. D3D12 failed 97 pipelines and every frame stalled for 10 seconds waiting on a failed screen pass:

```text
WARN victory_gpu::memguard: memory guard: a compile is put off ... free_physical_mb=9017 free_commit_mb=2014 reason="the commit left would fall under its floor"
WARN victory_gpu::pipeline::refused: pipeline failures: 97 host pipelines failed (7 compute 0x8007000e; 14 graphics 0x8007000e; 76 mesh 0x8007000e)
INFO victory_gpu::pipeline::make: a pass over the screen was waited for ... ms=10000 made=false frame=1030
INFO victory_gpu::host: 0.2 fps, 5044.4 ms/frame (8.8 preparing ... 0.0 on the GPU)
```

---

## 2. Portheon — After Pagefile (`57.2 GB` Commit) + Full Preload (`93,553` Pipelines) + FSR 3 `2x`

Settings: Series S, 1080p, `Quality: 0`, `DLSS Ultra Performance` (`640x360` internal), AMD FSR 3 `2x` Frame Generation, `60 fps` cap:

```text
INFO victory_gpu::streamline::fsr: FSR 3 frame generation: our swap chain is FidelityFX's frame interpolation swap chain width=1920 height=1080
INFO victory_gpu::host: 21.4 fps, 46.8 ms/frame (35.9 preparing: copies 16.4 ms 38.1 MB, textures 3.7 ms 33.5 MB; 2.9 on the GPU; 10.9 copying back 1.3 MB), 2881 draws/frame, dropped 123 draws
INFO victory_gpu::host: 22.0 fps, 45.5 ms/frame (36.5 preparing: copies 16.3 ms 40.9 MB, textures 2.7 ms 33.9 MB; 1.5 on the GPU; 10.8 copying back 1.3 MB), 3942 draws/frame, dropped 104 draws
INFO victory_gpu::host: memory now: committed 21473 MB, the card's own 6244 MB in use of a budget of 7136 MB, the PC's shared with the card 6847 MB in use
```

- **Observation:** Even at `360p` internal (`DLSS Ultra Performance`), CPU translation (`preparing` + `copying back` ≈ `47–55 ms`) capped native FPS at `15–22 fps` (`~30–44 fps` with FSR 3 `2x`), while VRAM sat near `7.0–7.7 GB / 8 GB`.

---

## 3. Darner `v2026.12.04.01` — All 3 Logged Runs (`rig-runs.csv`)

Settings: Series S, `1440` target, `DLSS Frame Generation 2x` (via `MFGUnlocker`) + `NVIDIA Reflex (on)`, `DARNER_TEXTURE_ROOM_PERCENT=70`, `78,694` pipelines preloaded.

### Full `rig-runs.csv` Summary Table

| Run | Length (In-Game) | DLSS Mode | Native Median FPS | 5% Low FPS | Shown FPS (`2x` FG) | Stalls (<10 fps) | Peak Game RAM | Lowest Commit Free | OOMs |
|---|---|---|---|---|---|---|---|---|---|
| **Run 1** (`191948`) | `261 s` (4.4 min) | `Balanced` (`626p`) | **`22.3 fps`** | `16.2 fps` | **`~44.6 fps`** (up to `56`) | `2 s` | `21.3 GB` | `21.6 GB` (of `57.2 GB`) | `0` |
| **Run 2** (`200432`) | `923 s` (15.4 min) | `Balanced` (`626p`) | **`17.7 fps`** | `14.0 fps` | **`~35.4 fps`** | `5 s` | `20.5 GB` | `19.2 GB` (of `57.2 GB`) | `0` |
| **Run 3** (`204049`) | **`2,079 s` (34.6 min)** | `Performance` (`540p`) | **`16.4 fps`** | `14.0 fps` | **`~32.8 fps`** | `5 s` | `24.7 GB` | `19.8 GB` (of `57.2 GB`) | `0` |

> **Key Takeaway (Run 2 vs. Run 3):** Dropping DLSS from `Balanced` (`626p`) to `Performance` (`540p`) did **not** increase native FPS (`17.7` → `16.4` median over a 35-minute open-world session). That confirms the bottleneck on an 8C/16T laptop CPU is **CPU D3D12 command/resource translation**, not GPU pixel shading—so `DLSS Balanced` gives noticeably sharper visuals for free.

### Run 1 Log Excerpt & `play-rig.ps1 -Summary`

```text
INFO darner_gpu::streamline: NVIDIA Reflex (on): 0 sleeps (0.00 ms/sleep), sim-to-GPU 73.64 ms (GPU active 28.00 ms)
INFO darner_gpu::streamline: DLSS Frame Generation: 28 presents with it on, 0 off, 56 frames shown by it (status 0x0)
INFO darner_gpu::host: 27.2 fps, 36.7 ms/frame (15.7 preparing: copies 6.0 ms 14.9 MB, textures 0.0 ms 1.2 MB; 0.0 on the GPU; 3.8 copying back 0.3 MB), 1415 draws/frame, dropped 0 draws
```

```text
Run: darner-play-20261205-191948.log
  settings  series-s 1440, DLSS balanced, frame generation 2x, pipeline workers layer's, texture room 70 %
  length    5:52, of it 261 s in the game (not menus or loading screens)
  rendered  median 22.3 fps, slowest 5 % 16.2 fps, 2 s under 10 fps (pipelines being made or streaming)
  memory    1 memory-pressure warnings, 0 out-of-memory errors, lowest commit free 52.5 GB
  [OK  ] it was closed
```

- **GPU / VRAM during run:** `5,669 MiB / 8,192 MiB` VRAM used (**`2,350 MiB` free**), `78%` GPU load, `120.75 W`, `74.2 °C`.

---

## 4. Darner — The `DARNER_REFLEX=boost` Deadlock (Reverted)

Enabling `DARNER_REFLEX=boost` alongside `MFGUnlocker` caused `43.9 ms` Reflex sleeps and a Streamline `waitCPUFence` 500 ms timeout deadlock:

```text
INFO darner_gpu::streamline: NVIDIA Reflex (boost): 21 sleeps (43.90 ms/sleep), sim-to-GPU 59.15 ms (GPU active 44.94 ms)
WARN streamline: d3d12.cpp:1427[waitCPUFence] Wait on gpu fence timed out after 500ms value 36763
WARN streamline: dlfg.cpp:437[operator ()] CPU pacer is skipping the frame (6127, 0) because of timeout.
WARN darner_gpu::stall: no frame shown for 19.0 s ... (one thread near 3000 ms spins; none busy: every thread waits)
```

Removing `DARNER_REFLEX=boost` returned Reflex to its stable default `on` (`0 sleeps`).

---

## 5. LARP `v1.1.6` — Pipeline Build & 5-Minute Gameplay Run (`22.0` Native / `~44` FG Median)

Settings: Series S, `frame_rate = 60`, `stream_budget = 2800`, Raw Input M&K (`controls.ini`), `DLSS Performance` (`960×544 → 1920×1080`, Preset M), **AMD FSR 3.1.6 `2x` Frame Generation**:

```text
console        Xbox Series S
prompts        Keyboard key caps: hook placed
dlss           DLSS: feature made render=960x544 output=1920x1080 perf_quality=0 preset="M" flags=0x4b
dlss           FSR frame generation: on, 1 generated to each frame of the title (2x) generated_each=1
dlss           FSR frame generation: context made picture=1920x1080 format 28 render=960x544 flags=0x8 version=3.1.6 card_memory_mb=89
```

- **Initial pipeline build (`~20,400` → `0` remaining):** `5.64–6.25 GB` RAM, `3.07 GB` VRAM, `52.7 °C`, cache grew to `~3.64 GB` (`92,034` files inside `<LARP_DIR>\cache`).
- **5-Minute Live Gameplay (`59` five-second intervals ≈ `295 s`):**
  - **Native FPS:** **`22.0 fps` median** (`19.7` avg, max **`27.4 fps`**) → **`~44 fps` median** (`~54.8` peak) with FSR 3.1.6 `2x` FG.
  - **CPU Translation Overhead:** **`9.2 ms` median preparing** (`6.5–18.6 ms`), **`0.1 ms` copy-back**, pushing **`7,432` draws/frame** with **`0` dropped draws**.
  - **Memory:** **`9.64 GB` working set** (`17.47 GB` private) — less than half of Darner's RAM footprint!
  - **VRAM Bottleneck Identified:** **`7,550 MiB / 8,192 MiB`** VRAM (`469 MiB` free, `95%` GPU load, `78 °C`, `117.4 W`), causing occasional `500–1,768 ms` VRAM-spill hitches (`3.9–11.6 fps` dips). Lowered `stream_budget` to **`2200`** in `options.ini` for the next run.

```text
INFO larp_gpu::host: 23.2 fps, 43.2 ms/frame (8.1 ms preparing: copies 0.0 ms 0.3 MB; 0.0 ms on the GPU; 0.2 ms copying back 0.0 MB), 7603 draws/frame; dropped per frame: 0 without a host pipeline (0 being made), 0 indirect executions
INFO larp_gpu::host: 22.8 fps, 43.9 ms/frame (8.5 ms preparing: copies 0.0 ms 0.2 MB; 0.0 ms on the GPU; 0.1 ms copying back 0.0 MB), 7426 draws/frame; dropped per frame: 0 without a host pipeline (0 being made), 0 indirect executions
INFO larp_gpu::host: 3.9 fps, 259.7 ms/frame (10.1 ms preparing: copies 0.0 ms 0.3 MB; 0.0 ms on the GPU; 0.1 ms copying back 0.0 MB), 7397 draws/frame; dropped per frame: 0 without a host pipeline (0 being made), 0 indirect executions
```

### LARP Run 2 (`stream_budget=2200`, `345 s`) & Run 3 (`--card-budget 6144` + `texture_detail=1 level down` + `MVFG 2x` + `LARP_MOUSE_CAMERA=direct`, `80 s`)

| Run | Settings | Native FPS (Median / Avg / Max) | CPU Preparing | VRAM Used (of 8 GB) | Worst Hitch / Frame-to-Frame Jitter |
|---|---|---|---|---|---|
| **Run 1** (`295 s`) | `stream_budget=2800`, FSR 3 `2x` | `22.0 / 19.7 / 27.4` | `9.2 ms` | `7,550 MiB` (`469 MiB` free) | `1,768 ms` hitch; `2.7–5.4 ms` median jitter |
| **Run 2** (`345 s`) | `stream_budget=2200`, FSR 3 `2x`, borderless | `20.6 / 21.9 / 32.1` | `8.6 ms` | `7,523 MiB` (`496 MiB` free) | `538 ms` hitch; `7.0–7.9 ms` median / `30–45 ms` 95th% jitter |
| **Run 3** (`80 s`) | `--card-budget 6144`, `stream_budget=2200`, `texture_detail=1 level down`, MVFG `2x`, Reflex `on`, `direct` mouse | `17.0 / 14.4 / 23.5` (`1.4` min) | `9.4 ms` | Still VRAM-throttled (`7,606 MiB` prior) | **`2,265–3,287 ms` freezes**; `7–18 ms` median / `45–94 ms` 95th% jitter |
| **Run 4** (`325 s`) | `stream_budget=2500`, `MFGUnlocker` (`winmm.dll`) → FSR 3.1.6 `2x`, Reflex `on`, `direct` mouse | `19.9 / 19.3 / 26.6` (`1.1` min, `8,227` draws) | `10.7 ms` | 8 GB ceiling (`GPU_UPLOAD` / `BAR1 8192 MiB` active) | Direct NGX DLSS-G failed (`0xbad00001`); FSR 3 + Reflex cut normal jitter to `1.3–1.6 ms`, but **`2,924–3,705 ms` freezes** persisted |

```text
INFO  larp_gpu::host: card memory the CPU maps supported=true way="GPU_UPLOAD"
INFO  larp::mods: MFG Unlocker loaded path=<LARP_DIR>\mfg\winmm.dll
ERROR larp_gpu::dlssfg: DLSS frame generation: the feature could not be made; the title's frames are presented as they are result=0xbad00001
INFO  larp_gpu::dlssfg: FSR frame generation: on, 1 generated to each frame of the title (2x)
INFO  larp_gpu::host: times between presents over 73 frames: shortest 43.4 ms, median 48.1, 95th percentile 55.8, 99th 64.4, longest 3705.0; change from one to the next: median 1.5 ms, 95th percentile 9.5, largest 3645.3
```

- **Conclusion:** `LARP_MOUSE_CAMERA=direct` fixed the mouse feel and LARP's lighting looks great, **but on an 8 GB VRAM laptop GPU, Darner `v2026.12.04.01` (`5.67–6.33 GB` VRAM, `1.7–2.35 GB` free, smooth 2× DLSS FG) is clearly the smoother daily driver** until LARP's 8 GB VRAM management improves or Darner merges LARP's shaders (`issue #693`).

---

## 6. VODKA `v0.8.1` (`VODKA-BUILD-ID:da4549a76632-20261219050901`) — ~50-Min Session (`28.7` Native / `~57.4` FG, RT ON)

Settings: Series S, `1920×1200` (built-in `VI-Ultrawide`), **DLSS Quality** (`1280×800 → 1920×1200`, Preset K), **Hardware Ray Tracing ON** (DXR Tier 1.2), **DLSS Frame Generation `2×`** (Streamline `v2.14.16` + `MFGUnlocker v1.7.3`) + **NVIDIA Reflex (`auto`)**.

- **Offline Shader Prep (`Full`, 12 workers):** `25,758 / 25,985` shaders prepared (`25,752` newly translated, `227` skipped) in `1,191,158 ms` (~`19.9 min`).
- **First-Launch Pipeline Build:** `83,489` pipelines made (`82,086` queued, `4,203` skipped with blob) in `1,317,134 ms` (~`22.0 min`).

### Segmented World Gameplay Summary (`598` Five-Second Samples ≥ 500 Draws ≈ `49.8 min`)

| Segment | `frame_rate` / FG | Duration | Native FPS (Min / 5% Low / Median / Avg / Max) | Shown FPS (`2×` FG) | CPU Prep Median | Median / Max Draws | Dropped Draws |
|---|---|---|---|---|---|---|---|
| **Seg 1** | `30` (default), `off` | `~37.5 min` (`450` samples) | `3.0` / `26.4` / `30.0` / `29.38` / `30.2` | `30.0` | `2.5 ms` | `4,810` / `11,004` | Startup only (`17/598` overall) |
| **Seg 2** | `30`, `2×` DLSS FG | `~9.2 min` (`110` samples) | `22.3` / `25.2` / `28.9` / `28.55` / `30.5` | `~57.8` | `4.6 ms` | `6,121` / `9,693` | `0` |
| **Seg 3** | `60`, `2×` DLSS FG | `~2.8 min` (`33` samples) | `25.3` / `26.6` / **`28.7`** / **`28.80`** / **`35.9`** | **`~57.4`** (up to `~71.8`) | **`5.1 ms`** (`0.1 ms` copy-back) | `7,325` / `10,345` | **`0`** |

- **VRAM & System Memory (`vram-observed.json` across `21,600` samples + `cardmem`):**
  - **VRAM:** **`6,325 MiB` median**, **`6,532 MiB` peak** (`6,543 MiB` peak in `cardmem`) out of `7,099–7,250 MiB` DXGI budget (**`592 MiB` min headroom**, **`overTargetSamples = 0`**, **`maxPressureLevel = 0`**).
  - **RAM / Commit:** **`12,572 MiB` (`12.28 GiB`)** peak working set, **`21,181 MiB` (`20.68 GiB`)** peak commit (`31,657 MiB` free commit).
- **Hitches & Frame Pacing:** `0` hitches ≥ 1,000 ms across the whole run (single worst was `942.2 ms` on initial world entry while `125` pipelines compiled). After enabling `2×` DLSS FG (`145` present blocks), worst hitch was **`89.2 ms`**, median frame-to-frame delta was **`0.2 ms`**, `0` OOMs, and `crashes.log` stayed empty.

### Sanitized `launcher.log` & `RTXMFG` Excerpts (`v0.8.1`)

```text
INFO vodka: vodka build version="0.8.1" build="VODKA-BUILD-ID:da4549a76632-20261219050901;"
INFO vodka::mods: ultrawide on res=1920x1200 patching=true toggled=false hosted=true
timing       wall_ms=1191158 scan_ms=24632 dedup_ms=109 enqueue_ms=42 shader_worker_ms=2061433 pipeline_worker_ms=11899114 workers=12 mode=Full history_ms=0
prepared     25758/25985 shaders (0 cached, 25752 newly translated, 25758 pipelines, 227 skipped)
INFO larp_gpu::pipeline::make: pipelines: startup queue drained, switching to steady workers made=83489 skipped_with_blob=4203 manifest_skipped=0 kept_compute=2682 kept_preloaded=7748
INFO larp_gpu::streamline: MFG Unlocker: DLL loaded path=<VODKA_DIR>\mfg\MFGUnlocker.dll
INFO larp_gpu::streamline: Streamline: on; DLSS frame generation and Reflex go through it, the swap chain is its proxy
INFO larp_gpu::dlssfg: DLSS frame generation: running status=0x0 presented_each=2 most_generated=5 hudless=true
INFO larp_gpu::host: 28.7 fps, 34.8 ms/frame (4.8 ms preparing: copies 0.5 ms 1.1 MB; 0.0 ms on the GPU; 0.1 ms copying back 0.0 MB), 7325 draws/frame; dropped per frame: 0 without a host pipeline (0 being made), 0 indirect executions
INFO larp_gpu::host: 35.9 fps, 27.9 ms/frame (4.9 ms preparing: copies 0.2 ms 0.5 MB; 0.0 ms on the GPU; 0.1 ms copying back 0.0 MB), 3304 draws/frame; dropped per frame: 0 without a host pipeline (0 being made), 0 indirect executions
INFO larp_gpu::cardmem: ... ram_mb=8102 committed_mb=20659 pc_ram_free_mb=10947 pc_commit_free_mb=32145 ... card_mb=6523 budget_mb=7164 target_mb=6940 ... over_target_samples=0 at_budget_samples=0 min_headroom_mb=603 ... refused=0
```

- **Conclusion:** **VODKA `v0.8.1`** runs **Hardware Ray Tracing ON** + **`1920×1200` DLSS Quality** + working **Streamline `2×` DLSS FG (`MFGUnlocker v1.7.3`)** inside 8 GB VRAM with **`0` pressure events**, **`0` multi-second hitches**, and **`5.1 ms` CPU prep**—making it the strongest daily driver on this 8 GB RTX 3070 laptop.

---

## 7. Darner `v2026.12.18.02` (`commit f37cfa589aff`, `cache-next`) vs. Old Darner & VODKA `v0.8.1`

Settings: Series S, `1920×1080`, DLSS Performance (`960×544 → 1920×1080`, default **Preset M**), **RT OFF** (`DARNER_MENU_RT=off` on ≤ 8 GB), Streamline `v2.14.16` `2×` DLSS FG (`MFGUnlocker v1.7.3`) + Reflex (`on`), `DARNER_TEXTURE_ROOM_PERCENT=70`, `GPU_UPLOAD` ON.

- **First-Launch Pipeline Build (`cache-next`):** `74,983` compiles (`0` put off, `51.7 GiB` min commit free) in `26.6 min` (`1,594,869 ms`, `83,012` queued).
- **In-World Gameplay (`86` five-second samples ≥ 500 draws ≈ `7.2 min`):**
  - **Native FPS:** `18.6` median (`18.57` avg, `14.8` 5% low, `13.9` min, `21.8` 95th%ile, `28.0` max) → **`~37.2 fps` shown** (`35.91` in `RTXMFG` status at exit).
  - **CPU Prep & Draws:** **`3.7 ms` median** (`0.0 ms` copy-back), `2,498` median / `6,059` max draws/frame, **`0` dropped draws**.
  - **Memory:** **`5,362 MB` median / `5,440 MB` peak VRAM** (`5,889 MB` budget + `1,163 MB` shared PC memory); **`11.40 GiB` (`11,677 MB`) peak RAM** / **`16.99 GiB` (`17,393 MB`) peak private**.
  - **GPU / Reflex Bottleneck Identified:** `card about 97–100% busy` with **Preset `M`**, `1,163 MB` shared-memory spill, and **`Reflex` sleeping `36.8–39.3 ms` per tick** (`47.8 ms` max) alongside `MFGUnlocker`. Worst frame after initial load was `265.9 ms` (`2.4 ms` median frame-to-frame delta).

### 3-Way Comparison (8 GB RTX 3070 Laptop)

| Metric | **Darner `v2026.12.04.01`** *(Run 1)* | **Darner `v2026.12.18.02`** *(`f37cfa589aff`)* | **VODKA `v0.8.1`** *(`60 cap + 2× FG`)* |
|---|---|---|---|
| **Resolution / Upscaler** | `1440` target, DLSS Balanced (`626p`) | `1080p`, DLSS Perf (`544p`, **Preset M**) | **`1920×1200`**, DLSS Quality (**`800p`**, **Preset K**) |
| **Ray Tracing** | OFF | OFF | **ON** (Hardware DXR Tier 1.2) |
| **Native FPS (Med / Max)** | `22.3` / `27.2` | `18.6` / `28.0` | **`28.7`** / **`35.9`** |
| **Shown FPS (`2×` DLSS FG)** | `~44.6` | `~37.2` | **`~57.4`** (up to `~71.8`) |
| **CPU Prep Median** | `15.7–24.8 ms` | **`3.7 ms`** | `5.1 ms` |
| **Peak RAM / Private** | `21.3 GB` RAM | **`11.40 GiB` RAM** (`16.99 GiB` private) | `12.28 GiB` RAM (`20.68 GiB` commit) |
| **VRAM Used** | `5.67 GiB` | `5.31 GiB` peak (`+1.14 GiB` shared) | `6.39 GiB` peak (`0` pressure events) |

### Sanitized `darner-play` Excerpts (`v2026.12.18.02`)

```text
darner         build v2026.12.18.02 (release line not named by the build), commit f37cfa589aff
INFO darner_gpu::host: card memory the CPU maps supported=true way="GPU_UPLOAD"
INFO darner_gpu::rt_mode: ray tracing: off by default on AMD RX 6000 cards ... and cards of 8 GB or less
INFO darner_gpu::dlss: DLSS: feature made render=960x544 output=1920x1080 perf_quality=0 preset="M" flags=0x4b
INFO darner_gpu::pipeline::make: pipelines: the title's render phases are built ... queued_at_its_start=83012 ms=1594869
INFO darner_gpu::host: 17.7 fps, 56.5 ms/frame (3.8 ms preparing: copies 0.1 ms 0.3 MB; 0.0 ms on the GPU; 0.0 ms copying back 0.0 MB), 5146 draws/frame; dropped per frame: 0 without a host pipeline (0 being made), 3 indirect executions; the card about 99% busy
INFO darner_gpu::host:   card memory, the system's count: the card's own in use 5424 MB of a budget of 5889 MB, the PC's shared with the card in use 1163 MB of 15202 MB
INFO darner_gpu::reflex:   Reflex: 91 sleeps before a game tick since the last line, 39.3 ms on average, the longest 47.8 ms
INFO darner_gpu::heartbeat: heartbeat: last 60 s: 18.9 fps average, 1% low 13.4 fps, 810 frames over 50 ms (longest 86 ms); card memory 5416 of 5377 MB; private 16947 MB
```
