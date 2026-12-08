# Crimson Nexus SDDM

Dark crimson SDDM login theme for Qt 6 (Wayland & X11) with idle ambient clock (`10s`) and blackout (`60s`).

![Preview](assets/crimson-nexus-preview.png)

## Install

```bash
sudo cp -r Crimson-Nexus-SDDM /usr/share/sddm/themes/
```

Set `Current=Crimson-Nexus-SDDM` in `/etc/sddm.conf.d/kde_settings.conf` (or select it in System Settings → *Login Screen (SDDM)*).

## Test & Keys

```bash
sddm-greeter-qt6 --test-mode --theme "$PWD/Crimson-Nexus-SDDM"
```

- `Enter`: submit / next field
- `F3`: toggle FX

## Config

Edit `theme.conf` (owner info, logo, QR, timeouts, colors), or regenerate from `../crimson-nexus.json` with `python3 ../scripts/configure.py --only sddm`.
