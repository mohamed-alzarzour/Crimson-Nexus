# Crimson Nexus — SDDM Theme (Qt 6)

A high-precision, kinetic cyber-crimson SDDM login theme designed for Qt 6 / Wayland & X11 Linux desktops.

![Crimson Nexus Preview](assets/crimson-nexus-preview.png)

## Features

- **Kinetic Zoom & Ambient Idle Clock**:
  - Staggered intro zoom-in & lock-on sequence (`stageBack` / `OutBack` easing)
  - **Automatic Idle Clock Focus**: after 10 seconds without mouse/keyboard input, the login panel smoothly hides and the Orbital Reactor Clock glides to the center of the screen and zooms in (`1.18×`); moving the mouse or pressing any key smoothly returns everything to login layout
  - **QR Scan Mode**: hovering the QR badge dims the cursor by >90% and hides the solid OS pointer so phone cameras can scan cleanly without cursor obstruction
  - Hyper-zoom transition on login success & shock-recoil zoom on failed authentication
  - Idle blackout screen saver after 60 seconds of inactivity
- **Precision Orbital Reactor & Telemetry**:
  - Concentric vector rings built with `QtQuick.Shapes` (72-tick degree dial, counter-rotating segmented arcs, real-time 60s progress arc, and radar sweep)
  - Live `HH:MM:SS` digital clock with ISO week/day-of-year metrics (`W## // D###`)
  - Real-time animated `Canvas` oscilloscope waveform & 28-segment seconds bar
  - Dual orthogonal laser scanners with live coordinate readouts, counter-scrolling edge vernier scales, and trailing spring cursor reticle with click shockwave ripples
- **Cyber-Auth Deck**:
  - 45° chamfered glass container with outer corner brackets and an orbiting perimeter photon spark
  - Rotating user monogram emblem, focus-animated inputs, password reveal toggle (`[SHOW]`/`[HIDE]`), session selector, and multi-stage PAM verification indicator
- **Configurable via `theme.conf`**:
  - Customize `OwnerName`, `OwnerTitle`, `WebsiteUrl`, `ShowQR`, `Clock24Hour`, `EnableEffects`, `AccentColor`, and `AccentSecondary`

## Installation

1. Copy the theme directory to SDDM's system themes folder:
   ```bash
   sudo cp -r Crimson-Nexus-SDDM /usr/share/sddm/themes/
   ```
2. Select **Crimson Nexus** in KDE System Settings (`Login Screen (SDDM)`), or set it in `/etc/sddm.conf.d/kde_settings.conf`:
   ```ini
   [Theme]
   Current=Crimson-Nexus-SDDM
   ```

## Preview / Test Mode

```bash
sddm-greeter-qt6 --test-mode --theme "$PWD/Crimson-Nexus-SDDM"
```

## Keyboard Shortcuts

- `Enter` — Submit credentials / move to password field
- `F3` — Toggle animations & FX

## Configuration

Customize identity text, logos (`OwnerLogo`, `QrImage`), visibility toggles (`ShowOwnerBadge`, `ShowQR`, `ShowTelemetryStrip`, `ShowOrbitRings`, `ShowScanlines`), timeouts (`IdleClockSeconds`, `ScreenSaverSeconds`), and accent colors directly in `theme.conf`, or generate them from `../crimson-nexus.json` with `../scripts/configure.py --only sddm` (`--regen-qr` to rebuild QR SVG via `qrencode`).

---
**Author:** Eng. Mohamed Alzarzour ([moha5o.me](https://www.moha5o.me))  
**License:** MIT
