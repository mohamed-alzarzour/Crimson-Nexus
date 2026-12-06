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

All visual, animation, margin, OS label (`osBrandOverride`), and custom center logo (`customLogoPath`) defaults are declared in `contents/config/main.xml`, editable via Desktop Settings (`contents/ui/config.qml`), or generated from `../crimson-nexus.json` via `../scripts/configure.py --only wallpaper`.
