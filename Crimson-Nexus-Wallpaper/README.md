# Crimson Nexus Live Wallpaper (KDE Plasma 6)

A modular, hardware-integrated cyber-crimson Plasma 6 wallpaper built around the merged Crimson Kubuntu/KDE/M emblem, with live `ksystemstats` telemetry, granular per-animation controls, custom sensor slots, and automatic pause under maximized or fullscreen windows.

## Features

- **Merged Crimson Emblem Centerpiece**: Displays the recolored `m_Logo_kde` emblem (`m` + `K` + Kubuntu ring), or switches to the `M` ring only / hidden.
- **Hardware-Integrated Visuals**:
  - Concentric vector arcs (`QtQuick.Shapes`) around the center reactor displaying live **CPU**, **RAM**, and **Dual-GPU / Thermal** load.
  - Symmetrical horizontal telemetry wings integrated directly along the grid axis: **8 live CPU core bars** (`C0–C7`) + overall sensor temperatures (`CPU avg/peak, GPU1, GPU2`) on the left, and **RAM**, **GPU 1**, **GPU 2**, **Disk**, and **Network ↓/↑** bars on the right.
  - Integrated clock, date, quick summary, and OS/Kernel/Plasma line underneath.
- **Independent Modules & Non-Breaking Layout**: Turning off any module cleanly collapses and re-centers the remaining elements without empty gaps.
- **Granular Per-Animation Controls**: Every individual animation (aurora breathing, degree dial rotation, radar beacon sweep, core aura pulse, logo CPU scale pulse, bar/arc easing, clock colon blink, laser scanline speed, spark count/speed) can be toggled or tuned independently in Desktop Settings.
- **Custom Text & Extra Sensor Slots**: Add a custom footer note and up to 3 custom `ksystemstats` sensor IDs (e.g., battery, swap, load average, thermal zones) directly from `config.qml`.
- **Automatic Fullscreen / Maximized Pause**: Pauses animations (and optionally sensor polling) when a window is maximized or fullscreen.

## Manual Installation

```bash
kpackagetool6 -t Plasma/Wallpaper -i ./Crimson-Nexus-Wallpaper
```
*(To upgrade after edits: `kpackagetool6 -t Plasma/Wallpaper -u ./Crimson-Nexus-Wallpaper`)*

Or manually copy:
```bash
mkdir -p ~/.local/share/plasma/wallpapers
cp -r ./Crimson-Nexus-Wallpaper ~/.local/share/plasma/wallpapers/
```
Then right-click the desktop → **Configure Desktop and Wallpaper** → **Wallpaper Type: Crimson Nexus**.

## Configuration

The wallpaper UI (`contents/ui/config.qml`) is organized into tabs for quick customization:

- **Layout & Size**: Place and offset the **Center Reactor**, **CPU & Cores Wing**, **RAM/GPU/Net Wing**, and **Clock/OS block** across preset slots or custom X/Y percentages, scale each independently, set safe margins, and choose `1–16` CPU core bars (`0 = Auto`).
- **Logo & Backdrop**: Pick built-in emblems, hide the logo, or browse any custom `PNG/SVG/JPG/WebP` image, scale/offset/fade it, and toggle, resize, fade, or recolor the circular glow disc behind the logo (`showCoreAura`).
- **Rings**: Toggle the 72-tick degree dial, resize all rings, enable spin rotation, and assign each of the 3 concentric rings any live telemetry source (`CPU`, `RAM`, `GPU 1`, `GPU 2`, `Thermal`, `Disk`, `Network ↓/↑`, `Custom Sensors 1–3`, or `Static Arc`), width, and custom color.
- **Colors & FX / Modules & Custom**: Customize palette & text colors, pause thresholds, individual animations, telemetry widgets, `osBrandOverride`, footer text, and custom `ksystemstats` sensor slots.

All defaults live in `contents/config/main.xml` and key options can also be generated from `../crimson-nexus.json` via `../scripts/configure.py --only wallpaper`.
