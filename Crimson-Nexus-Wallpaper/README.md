# Crimson Nexus Wallpaper

Live `ksystemstats` Plasma 6 wallpaper (CPU cores, RAM, dual GPU, thermals, disk, network, clock) with custom logos, configurable telemetry rings, and fullscreen auto-pause.

## Install

```bash
kpackagetool6 -t Plasma/Wallpaper -i ./Crimson-Nexus-Wallpaper
# update: kpackagetool6 -t Plasma/Wallpaper -u ./Crimson-Nexus-Wallpaper
```

Then open **Configure Desktop and Wallpaper** → **Crimson Nexus**.

## Configure

All layout, logo, ring sensor, color, and animation options live in desktop wallpaper settings (`contents/ui/config.qml`), or generate from `../crimson-nexus.json`:

```bash
python3 ../scripts/configure.py --only wallpaper
```
