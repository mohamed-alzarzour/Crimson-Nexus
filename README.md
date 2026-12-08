# Crimson Nexus

<p align="center">
  <img src="assets/crimson-nexus-logo.png" alt="Crimson Nexus" width="120">
</p>

Dark crimson theme suite for KDE Plasma 6, SDDM, and Plymouth.

![Preview](Crimson-Nexus-Global/contents/previews/fullscreenpreview.jpg)

Includes Global Theme (floating top bar, bottom dock, left window buttons `XIA`, KSplash), live `ksystemstats` wallpaper, SDDM login, Plymouth + LUKS2 boot splash, colors, Plasma style, Aurorae 6, icons, and cursors.

## Install

```bash
./install-crimson-nexus.sh --desktop    # User-local Plasma theme
./install-crimson-nexus.sh --all        # Full install with SDDM & Plymouth (sudo)
./install-crimson-nexus.sh --uninstall
```

Select **Crimson Nexus** in *Configure Desktop and Wallpaper* for the live wallpaper, and check **Desktop and window layout** under *Global Theme* for the panels and window controls.

## Customize

Edit `crimson-nexus.json` and run `python3 scripts/configure.py` (needs Python 3, `PyQt6`, `Pillow`; optional `xcursorgen`, `qrencode`):

```bash
python3 scripts/configure.py --only wallpaper sddm boot
python3 scripts/configure.py --regen-qr --rebuild-boot
```

Individual configs: `Crimson-Nexus-SDDM/theme.conf`, `Crimson-Nexus-Boot-Splash/boot-splash.conf`, and desktop wallpaper settings.

[Mohamed Alzarzour](https://www.moha5o.me) · [MIT](LICENSE)
