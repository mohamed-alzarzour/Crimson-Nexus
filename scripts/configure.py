#!/usr/bin/env python3
"""Apply crimson-nexus.json configuration across selected Crimson Nexus components."""
import argparse
import json
import os
import sys
from PyQt6.QtGui import QGuiApplication

from theme_builders import (
    build_aurorae,
    build_boot_splash,
    build_colors,
    build_cursors,
    build_global,
    build_icons,
    build_plasma,
    build_sddm,
    build_wallpaper,
)


def main() -> int:
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    parser = argparse.ArgumentParser(description="Configure and rebuild Crimson Nexus theme components")
    parser.add_argument("--config", default=os.path.join(root, "crimson-nexus.json"))
    parser.add_argument(
        "--only",
        nargs="+",
        default=["all"],
        choices=["all", "colors", "cursors", "aurorae", "plasma", "icons", "sddm", "wallpaper", "boot", "global"],
    )
    parser.add_argument("--regen-qr", action="store_true", help="Regenerate SDDM QR SVG from identity.qr_url")
    parser.add_argument("--rebuild-boot", action="store_true", help="Rebuild Boot Splash HUD and emblem PNGs")
    args = parser.parse_args()

    with open(args.config, encoding="utf-8") as f:
        cfg = json.load(f)

    targets = set(args.only)
    if "all" in targets:
        targets = {"colors", "cursors", "aurorae", "plasma", "icons", "sddm", "wallpaper", "boot", "global"}

    app = QGuiApplication(sys.argv)
    colors_path = os.path.join(root, "Crimson-Nexus-Colors", "CrimsonNexus.colors")

    if "colors" in targets or "plasma" in targets:
        colors_path = build_colors(cfg, root)
        print("Updated Colors")
    if "cursors" in targets:
        build_cursors(cfg, root)
        print("Rebuilt Cursors")
    if "aurorae" in targets:
        build_aurorae(cfg, root)
        print("Rebuilt Aurorae")
    if "icons" in targets:
        build_icons(cfg, root)
        print("Rebuilt Icons")
    if "plasma" in targets:
        build_plasma(cfg, root, colors_path)
        print("Rebuilt Plasma Style")
    if "sddm" in targets:
        build_sddm(cfg, root, regen_qr=args.regen_qr)
        print("Updated SDDM")
    if "wallpaper" in targets:
        build_wallpaper(cfg, root)
        print("Updated Wallpaper defaults")
    if "boot" in targets:
        rebuild_imgs = bool(args.rebuild_boot or cfg["boot_splash"].get("rebuild_images", False))
        build_boot_splash(cfg, root, rebuild_images=rebuild_imgs)
        print("Updated Boot Splash" + (" (rebuilt PNGs)" if rebuild_imgs else ""))
    if "global" in targets:
        build_global(cfg, root)
        print("Updated Global Theme & Previews")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
