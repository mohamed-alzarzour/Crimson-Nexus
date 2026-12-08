# Crimson Nexus Boot Splash

Plymouth boot splash and LUKS2 password prompt for Ubuntu / Kubuntu / Debian.

## Install

```bash
sudo cp -r Crimson-Nexus-Boot-Splash /usr/share/plymouth/themes/
sudo update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
  /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash/Crimson-Nexus-Boot-Splash.plymouth 150
sudo update-alternatives --set default.plymouth \
  /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash/Crimson-Nexus-Boot-Splash.plymouth
sudo update-initramfs -u
```

## Config

Edit `boot-splash.conf`, or rebuild PNG assets from `../crimson-nexus.json`:

```bash
python3 ../scripts/configure.py --only boot --rebuild-boot
```
