# Changelog

[中文](CHANGELOG.md) | **English**

## v1.0.7 — 2026-11-28

### Added

- **Redesigned battery indicator**: the titlebar now shows a **battery icon** (shell + side terminal + **5 cells**), 5% of capacity per cell at 20% increments, cells are on/off only (no half-cells); the percentage is always visible; colour changes by tier: green (>=75) / yellow (50-74) / orange (25-49) / red (<25).
- **Charging animation**: while charging the 5 cells fill left to right (**800 ms per cell**) → all cells clear to an empty battery → loop. Disabled under `prefers-reduced-motion` (shows the current cell count instead).
- **Unknown state**: when the level cannot be read it shows `--` with all 5 cells red and the hint "电量待读取，请稍等。", clearly distinct from a real 0%.
- Titlebar height 56 → 72 px; chip and font sizes scaled up so the battery area is easier to read.

### Fixed

- **In 2.4G wireless mode the level was always 0% and "charging" never appeared**: the old code read `r[6]` of the `cmd 59` response, which we measured to be constant 0 and is *not* the battery level.
  - Wired and wireless now **both use `cmd 16`**: `base+25` = level (0-100), `base+26` = charging flag (1 = charging).
  - Measured on 2.4G (0xFF60): `read_battery_cmd16` returns `(36, True)`; the flag flips both ways (0↔1) in step with plugging/unplugging the charger.
  - The old claim in `docs/键盘手册.md` and in the protocol notes has been corrected.
- **Chip width used to snap**: the pill grew/shrank instantly when the hint text appeared or disappeared; it now transitions over 500 ms (`inline-grid` `0fr → 1fr`; on collapse the text is kept and only clipped, otherwise the width would collapse instantly).

### Changed: battery polling cadence (**60 s foreground / 300 s background**)

| Situation | Interval |
|---|---|
| Startup | one read 1.5 s after launch |
| Foreground (window visible) | every **60 s** |
| Background (minimized / in tray) | every **300 s** |
| Returning to foreground | **one immediate re-read**, then back to 60 s |

**Why so slow?** Three hard constraints stack up:

1. **The level itself barely moves.** This keyboard has a large battery and a small charging current; a full charge takes hours, and the firmware reports an integer percentage. Reading every 10 s instead of every 60 s shows practically the same number and just burns the channel.
2. **The HID channel is exclusive.** Battery reads and the LED preview share one `io_lock`. A battery read (`cmd 16`) holds the lock for **4.7 ms** on average (8.6 ms worst case), while the preview thread reads a whole LED frame every 33 ms and holds the lock for **25 ms** per frame (4 round trips on wireless). The preview already occupies roughly 76% of the time slice, so more frequent battery reads only increase the chance of dropping preview frames.
3. **Background windows are throttled by the browser.** Once hidden, Chromium clamps page timers to roughly once per minute. 60 s sits right on that floor and would get stretched; **300 s is far above it** and fires on time. The background UI does not need live updates anyway (the tray menu reads the latest cached value when opened).

On top of that, returning to the foreground triggers **one immediate re-read**, so what you see is the current level rather than a stale one.
## v1.0.6 — 2026-11-10

### Fixed

- **The app hung when clicking the close button** (Windows reported "stopped interacting with Windows and was closed"): introduced in v1.0.5. `on_closing` called `evaluate_js` synchronously to tell the front-end to pause, but at the moment the window is closing the WebView no longer responds, so the main thread blocked — the whole app froze after clicking ×.
  - It now only sets the back-end `paused` flag and lets the front-end pause/resume itself via the per-second poll. No more `evaluate_js` on the close path.
  - Measured: the process stays `responding=True` after closing, background CPU 0.05%.

## v1.0.5 — 2026-11-09

### Fixed

- **High CPU usage while minimized or hidden to the tray**: hiding the window did not stop the front-end 30fps polling and preview repainting, so the GPU and renderer processes kept running at full speed — around 12% on a 12-core machine. The front-end now checks two signals: a back-end `paused` flag polled once per second, plus `visibilitychange`. Both the tray and the minimized states are covered. Measured: 11.7% in the foreground → 0.03% minimized / 0.18% in the tray.
- Also fixed `drawPreview` returning early before the preview was ready, which killed the rAF loop and stopped the preview from ever repainting.

## v1.0.4 — 2026-11-09

### Fixed

- **DMLit could eat up your C: drive over time**: every launch created a new WebView2 profile folder (~22 MB) inside the system temp directory. Because the app exits via `os._exit(0)`, pywebview's cleanup never got a chance to run, so those folders were left behind in `%TEMP%`. Three days of heavy debugging left 330 folders totalling 7.26 GB.
  - The app now reuses a single fixed profile at `%LOCALAPPDATA%\DMLit\WebView2` and no longer creates temp folders.
  - Users upgrading from an older version can reclaim the space manually: in `%TEMP%`, delete folders named like `tmpXXXXXXXX` that contain an `EBWebView` folder.

## v1.0.3 — 2026-11-09

### Added

- **Per-key remapping**: full 108-key table read and write (`SET_KEY(34)` / `GET_KEY(18)`), remap any key, with categories for mouse keys, multimedia keys and lock keys
- **Performance panel**: per-thread CPU usage and HID transaction counters, refreshed every 2 seconds
- **Porting docs**: `docs/适配指南.md` (complete steps for porting to another keyboard) and `docs/键盘手册.md` (full protocol reference)

### Fixed

- Fixed flickering of the locked-state overlay when music reactive mode is turned off
- Fixed the color wheel being dragged around by the background polling data
- Removed the liquid glass effect: the SVG filter conflicted with the locked overlay and caused shaking and misalignment

## v1.0.2 — 2026-11-08

### Added

- Per-key coloring, effects grid consolidated
- New icon

### Fixed

- Frameless dragging reverted to the system title bar
- Fixed the restore-on-startup UI refill

## v1.0.1 — 2026-11-08

- Frameless window with custom title bar
- Tray residency, run at startup, real-time polling paused while minimized to tray

## v1.0.0 — 2026-11-07

- First open-source release: live color reading, firmware effects, music reactive mode, battery level, wired / 2.4G auto-detection
