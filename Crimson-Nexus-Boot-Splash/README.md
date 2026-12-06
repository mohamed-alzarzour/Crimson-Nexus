# Crimson Nexus Boot Splash (Plymouth + LUKS2)

A cyber-crimson Plymouth boot splash & encrypted disk (LUKS2) passphrase prompt designed to pair seamlessly with the **Crimson Nexus** SDDM theme.

## Features

- **Crimson MOHA5o Emblem**: Brushed metallic silver `m` + `K` badge inside a crimson gear ring with `M O H A 5 o` wordmark
- **60-Frame Orbital Reactor Core**: Smooth rotating degree dial, counter-rotating segmented crimson arcs, radar sweep, and sonar pulse
- **30-Frame Segmented Progress Bar**: Glowing crimson plasma sweep with `KERNEL INITIALIZING`, `VOLUME UNLOCKED // MOUNTING ROOTFS`, and shutdown states
- **Custom LUKS2 Password Prompt**: 45° chamfered dark-crimson glass card (`00 // LUKS2 KERNEL DECRYPTION GATE`) with glowing crimson password bullets and blinking terminal cursor
- **Smooth Intro Zoom-In & Corner Telemetry**: Scales dynamically for `1366×768`, `1920×1080`, and other screen resolutions

## Installation (Ubuntu / Kubuntu / Debian)

```bash
sudo cp -r Crimson-Nexus-Boot-Splash /usr/share/plymouth/themes/
sudo update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
  /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash/Crimson-Nexus-Boot-Splash.plymouth 150
sudo update-alternatives --set default.plymouth \
  /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash/Crimson-Nexus-Boot-Splash.plymouth
sudo update-initramfs -u
```

## Configuration

Toggle badge, footer, scanline, and progress bar flags directly in `boot-splash.conf` / `Crimson-Nexus-Boot-Splash.script`, or regenerate PNG assets (`emblem.png`, `hud-topleft.png`, `hud-footer.png`) from `../crimson-nexus.json` using:

```bash
python3 ../scripts/configure.py --only boot --rebuild-boot
```

---
**Author:** Eng. Mohamed Alzarzour ([moha5o.me](https://www.moha5o.me))
