#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="desktop"

usage() {
    cat <<'EOF'
Usage: ./install-crimson-nexus.sh [OPTION]

Options:
  --desktop     Install & apply KDE Plasma 6 desktop components (default)
  --all         Install desktop suite + SDDM login & Plymouth boot splash (uses sudo)
  --uninstall   Remove Crimson Nexus packages and restore Breeze defaults
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --desktop)
            MODE="desktop"
            shift
            ;;
        --all)
            MODE="all"
            shift
            ;;
        --uninstall)
            MODE="uninstall"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

uninstall_all() {
    echo "Removing Crimson Nexus desktop packages..."
    rm -f "$HOME/.local/share/color-schemes/CrimsonNexus.colors"
    rm -rf "$HOME/.local/share/aurorae/themes/Crimson-Nexus-Aurorae"
    rm -rf "$HOME/.local/share/plasma/desktoptheme/Crimson-Nexus"
    rm -rf "$HOME/.local/share/icons/Crimson-Nexus-Icons"
    rm -rf "$HOME/.local/share/icons/Crimson-Nexus-Cursors" "$HOME/.icons/Crimson-Nexus-Cursors"

    if kpackagetool6 -t Plasma/Wallpaper --list 2>/dev/null | grep -qx "Crimson-Nexus-Wallpaper"; then
        kpackagetool6 -t Plasma/Wallpaper -r "Crimson-Nexus-Wallpaper" || true
    fi
    if kpackagetool6 -t Plasma/LookAndFeel --list 2>/dev/null | grep -qx "Crimson-Nexus-Global"; then
        kpackagetool6 -t Plasma/LookAndFeel -r "Crimson-Nexus-Global" || true
    fi

    rm -f "$HOME/.cache/plasma_theme_Crimson-Nexus"*.kcache "$HOME/.cache/icon-cache.kcache"

    echo "Restoring Breeze defaults..."
    plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
    plasma-apply-desktoptheme breeze-dark >/dev/null 2>&1 || true
    plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true
    /usr/lib/x86_64-linux-gnu/libexec/plasma-changeicons breeze-dark >/dev/null 2>&1 || true
    /usr/lib/x86_64-linux-gnu/libexec/plasma-apply-aurorae Breeze >/dev/null 2>&1 || true
    kwriteconfig6 --file "$HOME/.config/ksplashrc" --group KSplash --key Theme "org.kde.breeze.desktop" 2>/dev/null || true
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
    kbuildsycoca6 --noincremental 2>/dev/null || true

    echo "Desktop components removed."
    echo "If installed system-wide, remove SDDM/Plymouth manually with:"
    echo "  sudo rm -rf /usr/share/sddm/themes/Crimson-Nexus-SDDM /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash"
}

if [[ "$MODE" == "uninstall" ]]; then
    uninstall_all
    exit 0
fi

echo "[1/6] Installing Color Scheme (CrimsonNexus)..."
mkdir -p "$HOME/.local/share/color-schemes"
cp "$ROOT_DIR/Crimson-Nexus-Colors/CrimsonNexus.colors" "$HOME/.local/share/color-schemes/CrimsonNexus.colors"

echo "[2/6] Installing Window Decorations (Crimson-Nexus-Aurorae)..."
mkdir -p "$HOME/.local/share/aurorae/themes"
rm -rf "$HOME/.local/share/aurorae/themes/Crimson-Nexus-Aurorae"
cp -r "$ROOT_DIR/Crimson-Nexus-Aurorae" "$HOME/.local/share/aurorae/themes/Crimson-Nexus-Aurorae"

echo "[3/6] Installing Plasma Desktop Style (Crimson-Nexus)..."
mkdir -p "$HOME/.local/share/plasma/desktoptheme"
rm -rf "$HOME/.local/share/plasma/desktoptheme/Crimson-Nexus"
cp -r "$ROOT_DIR/Crimson-Nexus-Plasma" "$HOME/.local/share/plasma/desktoptheme/Crimson-Nexus"

echo "[4/6] Installing Icon Theme (Crimson-Nexus-Icons)..."
mkdir -p "$HOME/.local/share/icons"
rm -rf "$HOME/.local/share/icons/Crimson-Nexus-Icons"
cp -r "$ROOT_DIR/Crimson-Nexus-Icons" "$HOME/.local/share/icons/Crimson-Nexus-Icons"

echo "[5/6] Installing Cursor Theme (Crimson-Nexus-Cursors)..."
rm -rf "$HOME/.local/share/icons/Crimson-Nexus-Cursors"
cp -r "$ROOT_DIR/Crimson-Nexus-Cursors" "$HOME/.local/share/icons/Crimson-Nexus-Cursors"
mkdir -p "$HOME/.icons"
rm -rf "$HOME/.icons/Crimson-Nexus-Cursors"
ln -s "$HOME/.local/share/icons/Crimson-Nexus-Cursors" "$HOME/.icons/Crimson-Nexus-Cursors"

echo "[6/6] Installing Wallpaper & Global Theme (KPackage)..."
if kpackagetool6 -t Plasma/Wallpaper --list 2>/dev/null | grep -qx "Crimson-Nexus-Wallpaper"; then
    kpackagetool6 -t Plasma/Wallpaper -u "$ROOT_DIR/Crimson-Nexus-Wallpaper"
else
    kpackagetool6 -t Plasma/Wallpaper -i "$ROOT_DIR/Crimson-Nexus-Wallpaper"
fi

if kpackagetool6 -t Plasma/LookAndFeel --list 2>/dev/null | grep -qx "Crimson-Nexus-Global"; then
    kpackagetool6 -t Plasma/LookAndFeel -u "$ROOT_DIR/Crimson-Nexus-Global"
else
    kpackagetool6 -t Plasma/LookAndFeel -i "$ROOT_DIR/Crimson-Nexus-Global"
fi

echo "Clearing cached theme SVGs & QML cache and applying Crimson Nexus to active KDE Plasma 6 session..."
rm -f "$HOME/.cache/plasma_theme_Crimson-Nexus"*.kcache "$HOME/.cache/icon-cache.kcache"
rm -rf "$HOME/.cache/plasmashell/qmlcache"

plasma-apply-colorscheme CrimsonNexus
plasma-apply-desktoptheme breeze-dark >/dev/null 2>&1 || true
plasma-apply-desktoptheme Crimson-Nexus
plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true
plasma-apply-cursortheme Crimson-Nexus-Cursors
/usr/lib/x86_64-linux-gnu/libexec/plasma-changeicons Crimson-Nexus-Icons
/usr/lib/x86_64-linux-gnu/libexec/plasma-apply-aurorae Breeze >/dev/null 2>&1 || true
kwriteconfig6 --file "$HOME/.config/kwinrc" --group org.kde.kdecoration2 --key library "org.kde.kwin.aurorae.v2"
/usr/lib/x86_64-linux-gnu/libexec/plasma-apply-aurorae __aurorae__svg__Crimson-Nexus-Aurorae
kwriteconfig6 --file "$HOME/.config/ksplashrc" --group KSplash --key Engine "KSplashQML"
kwriteconfig6 --file "$HOME/.config/ksplashrc" --group KSplash --key Theme "Crimson-Nexus-Global"
qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
kbuildsycoca6 --noincremental 2>/dev/null || true
systemctl --user restart plasma-plasmashell.service 2>/dev/null || true

if [[ "$MODE" == "all" ]]; then
    echo ""
    echo "[System] Installing SDDM Theme & Plymouth Boot Splash (sudo)..."
    sudo rm -rf /usr/share/sddm/themes/Crimson-Nexus-SDDM
    sudo cp -r "$ROOT_DIR/Crimson-Nexus-SDDM" /usr/share/sddm/themes/Crimson-Nexus-SDDM
    sudo mkdir -p /etc/sddm.conf.d
    printf '[Theme]\nCurrent=Crimson-Nexus-SDDM\nCursorTheme=Crimson-Nexus-Cursors\n' | sudo tee /etc/sddm.conf.d/crimson-nexus.conf >/dev/null

    sudo rm -rf /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash
    sudo cp -r "$ROOT_DIR/Crimson-Nexus-Boot-Splash" /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash
    sudo update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
        /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash/Crimson-Nexus-Boot-Splash.plymouth 150
    sudo update-alternatives --set default.plymouth \
        /usr/share/plymouth/themes/Crimson-Nexus-Boot-Splash/Crimson-Nexus-Boot-Splash.plymouth
    sudo update-initramfs -u
fi

echo ""
echo "Crimson Nexus installation ($MODE) complete."
if [[ "$MODE" == "desktop" ]]; then
    echo "Run './install-crimson-nexus.sh --all' to also install SDDM & Plymouth system-wide."
fi
