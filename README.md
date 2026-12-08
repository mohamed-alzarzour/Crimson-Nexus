<p align="center">
  <img src="assets/crimson-nexus-logo.png" alt="Crimson Nexus Logo" width="140">
</p>

<h1 align="center">Crimson Nexus</h1>

<p align="center">
  <strong>KDE Plasma 6 Complete Theme Suite</strong><br>
  A unified cyber-crimson theme ecosystem built for KDE Plasma 6 (Qt 6, Wayland &amp; X11) and Linux systems using SDDM + Plymouth.
</p>

![Crimson Nexus Preview](Crimson-Nexus-Global/contents/previews/fullscreenpreview.jpg)

## Included Modules

| Module | Description | Config Entry |
| :--- | :--- | :--- |
| `Crimson-Nexus-Global` | Look-and-Feel package, KSplash & Floating Top Bar + Dock layout | `contents/splash/SplashConfig.qml`, `contents/layouts/` |
| `Crimson-Nexus-SDDM` | Kinetic SDDM login theme (Qt 6 / Theme-API 2.0) | `theme.conf` |
| `Crimson-Nexus-Boot-Splash` | Plymouth boot splash & LUKS2 passphrase prompt | `boot-splash.conf` |
| `Crimson-Nexus-Wallpaper` | Hardware-integrated live telemetry Plasma 6 wallpaper | `contents/config/main.xml`, `contents/ui/config.qml` |
| `Crimson-Nexus-Colors` | Obsidian-crimson system color scheme (`CrimsonNexus`) | `CrimsonNexus.colors` |
| `Crimson-Nexus-Plasma` | Plasma shell style (panels, tooltips, slim scrollbars) | `metadata.json` |
| `Crimson-Nexus-Aurorae` | Aurorae 6 window decorations & orb titlebar controls | `Crimson-Nexus-Auroraerc` |
| `Crimson-Nexus-Icons` | Dark crimson place/category SVG icon set | `index.theme` |
| `Crimson-Nexus-Cursors` | High-precision crimson X11/Wayland cursor theme | `crimson-nexus.json` (`scripts/configure.py`) |

## Requirements

- **Desktop runtime**: KDE Plasma 6 (`kpackagetool6`, `plasma-apply-*`, `kwriteconfig6`, `qdbus6`), Qt 6
- **Rebuilding / customization (`scripts/configure.py`)**: Python 3, `PyQt6`, `Pillow`, plus optional `xcursorgen` (cursors) and `qrencode` (QR SVG/PNG regeneration)

## Desktop & Window Layout

When selecting **Crimson Nexus** in **System Settings → Global Theme** with **Desktop and window layout** checked, Plasma applies:

- **Floating Top Bar** (`34px`, centered, auto-hide, fit-content): Application Launcher (`Kickoff`), Global Menu (`AppMenu`), Centered Digital Clock, and System Tray.
- **Floating Bottom Dock** (`56px`, centered, auto-hide, translucent, fit-content): Icon-Only Task Manager (`Konsole`, `Dolphin`, default Browser, `System Settings`).
- **Window Controls**: Left-aligned `Close · Minimize · Maximize` (`ButtonsOnLeft=XIA`) defined in `Crimson-Nexus-Global/contents/defaults`.

## Installation

### Desktop Components Only (User-local, no `sudo`)

```bash
./install-crimson-nexus.sh --desktop
```
*(Same as running `./install-crimson-nexus.sh` with no flags.)*

Then select **Crimson Nexus** in **Configure Desktop and Wallpaper** if you want to enable the live telemetry wallpaper.

### Full System Install (Desktop + SDDM + Plymouth Boot Splash)

```bash
./install-crimson-nexus.sh --all
```

### Uninstall (Restore Breeze Defaults)

```bash
./install-crimson-nexus.sh --uninstall
```

## Centralized Configuration

Edit [crimson-nexus.json](crimson-nexus.json) to customize owner badge details, logos/emblems, palette hex colors, wallpaper margins/OS brand, Aurorae button layout/size, scrollbar size, and KSplash defaults — then regenerate every package cleanly:

```bash
python3 scripts/configure.py
```

Targeted rebuild flags:
- `--only colors cursors aurorae plasma icons sddm wallpaper boot global` — update only chosen modules
- `--regen-qr` — regenerate the SDDM QR SVG from `identity.qr_url` (requires `qrencode`)
- `--rebuild-boot` — regenerate Boot Splash HUD & emblem PNG assets (`emblem.png`, `hud-topleft.png`, `hud-footer.png`)

Each component can also be tuned independently through its native config file listed in the table above.

---
**Author:** Eng. Mohamed Alzarzour ([moha5o.me](https://www.moha5o.me))  
**License:** [MIT](LICENSE)
