"""Generators for all Crimson Nexus theme components driven by crimson-nexus.json."""
import base64
import gzip
import json
import math
import os
import re
import shutil
import struct
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from PIL import Image, ImageDraw, ImageFont
from PyQt6.QtGui import QGuiApplication, QImage


def _rgb_tuple(hex_color: str) -> tuple[int, int, int]:
    h = hex_color.lstrip("#")
    if len(h) == 3:
        h = "".join(ch * 2 for ch in h)
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def _rgb_str(hex_color: str) -> str:
    r, g, b = _rgb_tuple(hex_color)
    return f"{r},{g},{b}"


def _mix_hex(c1: str, c2: str, t: float) -> str:
    r1, g1, b1 = _rgb_tuple(c1)
    r2, g2, b2 = _rgb_tuple(c2)
    r = max(0, min(255, round(r1 + (r2 - r1) * t)))
    g = max(0, min(255, round(g1 + (g2 - g1) * t)))
    b = max(0, min(255, round(b1 + (b2 - b1) * t)))
    return f"#{r:02x}{g:02x}{b:02x}"


def _write_text(path: str, text: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def _resolve_asset(root: str, rel_or_abs: str) -> str:
    if os.path.isabs(rel_or_abs):
        return rel_or_abs
    return os.path.join(root, rel_or_abs)


def build_colors(cfg: dict, root: str) -> str:
    c = cfg["colors"]
    win = _rgb_str(c["window_bg"])
    win_alt = _rgb_str(_mix_hex(c["window_bg"], c["text_primary"], 0.04))
    view = _rgb_str(c["view_bg"])
    view_alt = _rgb_str(_mix_hex(c["view_bg"], c["text_primary"], 0.03))
    btn = _rgb_str(c["button_bg"])
    btn_alt = _rgb_str(_mix_hex(c["button_bg"], "#000000", 0.25))
    tip = _rgb_str(c["tooltip_bg"])
    tip_alt = _rgb_str(_mix_hex(c["tooltip_bg"], c["text_primary"], 0.05))
    acc = _rgb_str(c["accent"])
    soft = _rgb_str(c["accent_soft"])
    sel = _rgb_str(c["selection_bg"])
    fg = _rgb_str(c["text_primary"])
    fg_dim = _rgb_str(c["text_secondary"])

    content = f"""[ColorEffects:Disabled]
Color=36,24,29
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=0

[ColorEffects:Inactive]
ChangeSelectionColor=false
Color=72,50,57
ColorAmount=0.025
ColorEffect=0
ContrastAmount=0.1
ContrastEffect=0
Enable=true
IntensityAmount=0
IntensityEffect=0

[Colors:Button]
BackgroundAlternate={btn_alt}
BackgroundNormal={btn}
DecorationFocus={acc}
DecorationHover={soft}
ForegroundActive={soft}
ForegroundInactive={fg_dim}
ForegroundLink={soft}
ForegroundNegative=255,59,92
ForegroundNeutral=229,150,94
ForegroundNormal={fg}
ForegroundPositive=99,201,155
ForegroundVisited=184,107,130

[Colors:Complementary]
BackgroundAlternate={win_alt}
BackgroundNormal={view}
DecorationFocus={acc}
DecorationHover={soft}
ForegroundActive={soft}
ForegroundInactive={fg_dim}
ForegroundLink={soft}
ForegroundNegative=255,59,92
ForegroundNeutral=229,150,94
ForegroundNormal={fg}
ForegroundPositive=99,201,155
ForegroundVisited=184,107,130

[Colors:Header]
BackgroundAlternate={btn_alt}
BackgroundNormal={win}
DecorationFocus={acc}
DecorationHover={soft}
ForegroundActive={soft}
ForegroundInactive={fg_dim}
ForegroundLink={soft}
ForegroundNegative=255,59,92
ForegroundNeutral=229,150,94
ForegroundNormal={fg}
ForegroundPositive=99,201,155
ForegroundVisited=184,107,130

[Colors:Header][Inactive]
BackgroundAlternate=16,10,13
BackgroundNormal={view}
DecorationFocus=160,36,58
DecorationHover=200,48,72
ForegroundActive=212,68,92
ForegroundInactive=138,112,120
ForegroundLink=212,96,116
ForegroundNegative=212,62,88
ForegroundNeutral=196,132,88
ForegroundNormal=206,188,194
ForegroundPositive=88,168,132
ForegroundVisited=156,94,114

[Colors:Selection]
BackgroundAlternate={acc}
BackgroundNormal={sel}
DecorationFocus={soft}
DecorationHover={acc}
ForegroundActive=255,255,255
ForegroundInactive={fg}
ForegroundLink=255,204,170
ForegroundNegative=255,180,190
ForegroundNeutral=255,214,170
ForegroundNormal=253,247,248
ForegroundPositive=186,245,216
ForegroundVisited=224,196,206

[Colors:Tooltip]
BackgroundAlternate={tip_alt}
BackgroundNormal={tip}
DecorationFocus={acc}
DecorationHover={soft}
ForegroundActive={soft}
ForegroundInactive={fg_dim}
ForegroundLink={soft}
ForegroundNegative=255,59,92
ForegroundNeutral=229,150,94
ForegroundNormal={fg}
ForegroundPositive=99,201,155
ForegroundVisited=184,107,130

[Colors:View]
BackgroundAlternate={view_alt}
BackgroundNormal={view}
DecorationFocus={acc}
DecorationHover={soft}
ForegroundActive={soft}
ForegroundInactive={fg_dim}
ForegroundLink={soft}
ForegroundNegative=255,59,92
ForegroundNeutral=229,150,94
ForegroundNormal={fg}
ForegroundPositive=99,201,155
ForegroundVisited=184,107,130

[Colors:Window]
BackgroundAlternate={win_alt}
BackgroundNormal={win}
DecorationFocus={acc}
DecorationHover={soft}
ForegroundActive={soft}
ForegroundInactive={fg_dim}
ForegroundLink={soft}
ForegroundNegative=255,59,92
ForegroundNeutral=229,150,94
ForegroundNormal={fg}
ForegroundPositive=99,201,155
ForegroundVisited=184,107,130

[General]
ColorScheme=CrimsonNexus
Name=Crimson Nexus
shadeSortColumn=true

[KDE]
contrast=4

[WM]
activeBackground=11,6,8
activeBlend={acc}
activeForeground={fg}
inactiveBackground=13,9,11
inactiveBlend=13,9,11
inactiveForeground=158,130,138
"""
    out_path = os.path.join(root, "Crimson-Nexus-Colors", "CrimsonNexus.colors")
    _write_text(out_path, content)
    return out_path


def build_cursors(cfg: dict, root: str) -> None:
    out_dir = os.path.join(root, "Crimson-Nexus-Cursors")
    cur_dir = os.path.join(out_dir, "cursors")
    breeze_dir = "/usr/share/icons/breeze_cursors/cursors"
    sizes = [24, 32, 40, 48, 64]

    acc = cfg["colors"]["accent"]
    soft = cfg["colors"]["accent_soft"]
    rose = cfg["colors"]["accent_rose"]
    fg = cfg["colors"]["text_primary"]
    style = cfg["desktop"].get("cursor_arrow_style", "oxygen").lower()

    defs = f"""
    <defs>
      <linearGradient id="obsGrad" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="#261118"/>
        <stop offset="55%" stop-color="#11070b"/>
        <stop offset="100%" stop-color="#050204"/>
      </linearGradient>
    </defs>
    """

    if style == "breeze":
        hx, hy = 4, 4
        arrow_path = "M 4.5,3.2 L 4.5,21.6 L 9.0,17.3 L 12.6,24.2 L 15.1,23.0 L 11.4,16.1 L 16.9,15.7 Z"
        bevel = ""
        edge_lines = f'<line x1="5.0" y1="4.0" x2="5.0" y2="19.8" stroke="{fg}" stroke-opacity="0.72" stroke-width="0.65" stroke-linecap="round"/><line x1="5.0" y1="4.0" x2="15.2" y2="14.9" stroke="{fg}" stroke-opacity="0.45" stroke-width="0.55" stroke-linecap="round"/>'
        badge_xy = (22, 22)
        spin_xy = (21.5, 21.5)
    else:
        hx, hy = 7, 1
        arrow_path = "M 6.8,1.0 L 6.8,22.6 C 9.8,23.5 13.0,24.8 15.8,26.8 L 18.8,26.6 Q 19.6,22.2 20.6,19.4 Q 22.3,17.7 23.6,16.0 Z"
        bevel = f'<path d="M 7.5,2.7 L 7.5,21.7 C 8.6,22.0 9.6,22.3 10.5,22.7 L 10.5,6.2 Z" fill="{fg}" fill-opacity="0.24"/>'
        edge_lines = f'<line x1="7.3" y1="2.1" x2="7.3" y2="21.5" stroke="{fg}" stroke-opacity="0.65" stroke-width="0.65" stroke-linecap="round"/><line x1="7.4" y1="2.0" x2="22.1" y2="15.4" stroke="{rose}" stroke-opacity="0.48" stroke-width="0.55" stroke-linecap="round"/>'
        badge_xy = (24, 24)
        spin_xy = (23.0, 23.0)

    def ptr_body(transform: str = "") -> str:
        tr = f' transform="{transform}"' if transform else ""
        return (
            f'<g{tr}>'
            f'<path d="{arrow_path}" fill="none" stroke="#000000" stroke-opacity="0.6" stroke-width="2.5" stroke-linejoin="round"/>'
            f'<path d="{arrow_path}" fill="none" stroke="{acc}" stroke-opacity="0.32" stroke-width="2.0" stroke-linejoin="round"/>'
            f'<path d="{arrow_path}" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/>'
            f'{bevel}{edge_lines}</g>'
        )

    def wrap_svg(body: str, sz: int) -> bytes:
        return f'<svg xmlns="http://www.w3.org/2000/svg" width="{sz}" height="{sz}" viewBox="0 0 32 32">{defs}{body}</svg>'.encode("utf-8")

    def badge(cx: float, cy: float, r: float, fill: str, stroke: str, glyph: str) -> str:
        return f'<circle cx="{cx}" cy="{cy}" r="{r+1.0}" fill="#000000" fill-opacity="0.5"/><circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="1.15"/>{glyph}'

    def ring_frame(cx: float, cy: float, radius: float, frame_idx: int) -> str:
        deg1 = frame_idx * 15
        deg2 = -frame_idx * 30
        ticks = []
        for i in range(12):
            a = math.radians(i * 30)
            x1, y1 = cx + math.cos(a) * (radius + 1.1), cy + math.sin(a) * (radius + 1.1)
            x2, y2 = cx + math.cos(a) * (radius + 2.2), cy + math.sin(a) * (radius + 2.2)
            ticks.append(f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" stroke="{soft}" stroke-opacity="{0.55 if i % 3 == 0 else 0.24}" stroke-width="0.75"/>')

        def arc_p(r: float, sdeg: float, span: float) -> str:
            a0, a1 = math.radians(sdeg), math.radians(sdeg + span)
            return f"M {cx+math.cos(a0)*r:.2f},{cy+math.sin(a0)*r:.2f} A {r:.2f},{r:.2f} 0 {1 if span > 180 else 0} 1 {cx+math.cos(a1)*r:.2f},{cy+math.sin(a1)*r:.2f}"

        atip = math.radians(deg1 + 145)
        tx, ty = cx + math.cos(atip) * radius, cy + math.sin(atip) * radius
        return (
            f'<circle cx="{cx}" cy="{cy}" r="{radius+2.6}" fill="#080406" fill-opacity="0.88" stroke="#3b151e" stroke-width="0.8"/>'
            + "".join(ticks)
            + f'<circle cx="{cx}" cy="{cy}" r="{radius}" fill="none" stroke="#451822" stroke-width="1.5"/>'
            + f'<path d="{arc_p(radius, deg1, 145)}" fill="none" stroke="{acc}" stroke-width="2.0" stroke-linecap="round"/>'
            + f'<path d="{arc_p(radius*0.62, deg2, 110)}" fill="none" stroke="{rose}" stroke-width="1.35" stroke-linecap="round"/>'
            + f'<circle cx="{tx:.2f}" cy="{ty:.2f}" r="1.25" fill="#ffffff"/>'
        )

    def dbl_arrow(horiz: bool = False, rot: float = 0.0) -> str:
        s = (
            "M 3.2,16 L 9.2,11.2 L 9.2,14.2 L 22.8,14.2 L 22.8,11.2 L 28.8,16 L 22.8,20.8 L 22.8,17.8 L 9.2,17.8 L 9.2,20.8 Z"
            if horiz
            else "M 16,3.2 L 20.8,9.2 L 17.8,9.2 L 17.8,22.8 L 20.8,22.8 L 16,28.8 L 11.2,22.8 L 14.2,22.8 L 14.2,9.2 L 11.2,9.2 Z"
        )
        tr = f' transform="rotate({rot} 16 16)"' if rot else ""
        return f'<g{tr}><path d="{s}" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.3" stroke-linejoin="round"/><path d="{s}" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/><circle cx="16" cy="16" r="1.2" fill="{fg}"/></g>'

    def split_arr(horiz: bool = True) -> str:
        tr = '' if horiz else ' transform="rotate(90 16 16)"'
        return (
            f'<g{tr}><rect x="14.5" y="4" width="3" height="24" rx="1" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.0"/>'
            f'<path d="M 12.2,16 L 5.0,16 M 8.5,12.2 L 4.5,16 L 8.5,19.8 M 19.8,16 L 27.0,16 M 23.5,12.2 L 27.5,16 L 23.5,19.8" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>'
            f'<path d="M 12.2,16 L 5.0,16 M 8.5,12.2 L 4.5,16 L 8.5,19.8 M 19.8,16 L 27.0,16 M 23.5,12.2 L 27.5,16 L 23.5,19.8" fill="none" stroke="{acc}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></g>'
        )

    def edge_rsz(rot: float) -> str:
        return f'<g transform="rotate({rot} 16 16)"><line x1="6" y1="6.5" x2="26" y2="6.5" stroke="#000" stroke-opacity="0.55" stroke-width="3" stroke-linecap="round"/><line x1="6" y1="6.5" x2="26" y2="6.5" stroke="{acc}" stroke-width="1.8" stroke-linecap="round"/><path d="M 16,10.5 L 21.5,17.2 L 18,17.2 L 18,25.5 L 14,25.5 L 14,17.2 L 10.5,17.2 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.15" stroke-linejoin="round"/></g>'

    def corner_rsz(rot: float) -> str:
        return f'<g transform="rotate({rot} 16 16)"><path d="M 6.5,18 L 6.5,6.5 L 18,6.5" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/><path d="M 6.5,18 L 6.5,6.5 L 18,6.5" fill="none" stroke="{acc}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><path d="M 11.5,11.5 L 19.8,12.8 L 17.5,15.1 L 24.5,22.1 L 22.1,24.5 L 15.1,17.5 L 12.8,19.8 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.15" stroke-linejoin="round"/></g>'

    def single_arr(rot: float) -> str:
        return f'<g transform="rotate({rot} 16 16)"><path d="M 16,4.2 L 22.5,12.2 L 18.4,12.2 L 18.4,26.5 L 13.6,26.5 L 13.6,12.2 L 9.5,12.2 Z" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.4" stroke-linejoin="round"/><path d="M 16,4.2 L 22.5,12.2 L 18.4,12.2 L 18.4,26.5 L 13.6,26.5 L 13.6,12.2 L 9.5,12.2 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.25" stroke-linejoin="round"/></g>'

    hand_ptr = f'<path d="M 13.5,3.5 C 12.2,3.5 11.4,4.4 11.4,5.7 L 11.4,14.5 L 9.2,12.6 C 8.2,11.8 6.8,12.0 6.1,13.0 C 5.5,13.9 5.8,15.1 6.7,15.9 L 11.8,21.5 C 12.9,22.8 14.3,24.5 16.5,24.5 L 21.8,24.5 C 24.2,24.5 25.5,22.5 25.5,19.5 L 25.5,13.6 C 25.5,12.3 24.5,11.5 23.4,11.5 C 22.7,11.5 22.1,11.8 21.8,12.3 C 21.5,11.2 20.6,10.5 19.5,10.5 C 18.7,10.5 18.0,10.9 17.6,11.5 C 17.3,10.4 16.4,9.8 15.6,9.8 L 15.6,5.7 C 15.6,4.4 14.8,3.5 13.5,3.5 Z" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.5" stroke-linejoin="round"/><path d="M 13.5,3.5 C 12.2,3.5 11.4,4.4 11.4,5.7 L 11.4,14.5 L 9.2,12.6 C 8.2,11.8 6.8,12.0 6.1,13.0 C 5.5,13.9 5.8,15.1 6.7,15.9 L 11.8,21.5 C 12.9,22.8 14.3,24.5 16.5,24.5 L 21.8,24.5 C 24.2,24.5 25.5,22.5 25.5,19.5 L 25.5,13.6 C 25.5,12.3 24.5,11.5 23.4,11.5 C 22.7,11.5 22.1,11.8 21.8,12.3 C 21.5,11.2 20.6,10.5 19.5,10.5 C 18.7,10.5 18.0,10.9 17.6,11.5 C 17.3,10.4 16.4,9.8 15.6,9.8 L 15.6,5.7 C 15.6,4.4 14.8,3.5 13.5,3.5 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.25" stroke-linejoin="round"/><line x1="13.5" y1="5" x2="13.5" y2="8.5" stroke="{fg}" stroke-opacity="0.7" stroke-width="0.7" stroke-linecap="round"/><line x1="16.2" y1="15" x2="16.2" y2="20" stroke="{soft}" stroke-opacity="0.45" stroke-width="0.75" stroke-linecap="round"/><line x1="19" y1="15" x2="19" y2="20" stroke="{soft}" stroke-opacity="0.45" stroke-width="0.75" stroke-linecap="round"/><line x1="21.8" y1="15.4" x2="21.8" y2="20" stroke="{soft}" stroke-opacity="0.45" stroke-width="0.75" stroke-linecap="round"/>'
    open_hand = f'<path d="M 10.5,8.5 C 9.4,8.5 8.6,9.3 8.6,10.5 L 8.6,15.5 L 7.0,14.2 C 6.1,13.5 4.9,13.7 4.4,14.5 C 3.9,15.3 4.2,16.4 5.0,17.2 L 10.2,23.2 C 11.4,24.6 13.0,25.5 15.5,25.5 L 21.0,25.5 C 23.8,25.5 25.5,23.4 25.5,20.2 L 25.5,11.2 C 25.5,10.0 24.7,9.2 23.6,9.2 C 22.6,9.2 21.8,10.0 21.8,11.0 L 21.8,14.0 L 21.8,8.5 C 21.8,7.3 21.0,6.5 19.9,6.5 C 18.8,6.5 18.0,7.3 18.0,8.5 L 18.0,13.5 L 18.0,7.2 C 18.0,6.0 17.2,5.2 16.1,5.2 C 15.0,5.2 14.2,6.0 14.2,7.2 L 14.2,13.5 L 14.2,9.2 C 14.2,8.0 13.4,7.2 12.3,7.2 C 11.2,7.2 10.5,8.0 10.5,8.5 Z" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.3" stroke-linejoin="round"/><path d="M 10.5,8.5 C 9.4,8.5 8.6,9.3 8.6,10.5 L 8.6,15.5 L 7.0,14.2 C 6.1,13.5 4.9,13.7 4.4,14.5 C 3.9,15.3 4.2,16.4 5.0,17.2 L 10.2,23.2 C 11.4,24.6 13.0,25.5 15.5,25.5 L 21.0,25.5 C 23.8,25.5 25.5,23.4 25.5,20.2 L 25.5,11.2 C 25.5,10.0 24.7,9.2 23.6,9.2 C 22.6,9.2 21.8,10.0 21.8,11.0 L 21.8,14.0 L 21.8,8.5 C 21.8,7.3 21.0,6.5 19.9,6.5 C 18.8,6.5 18.0,7.3 18.0,8.5 L 18.0,13.5 L 18.0,7.2 C 18.0,6.0 17.2,5.2 16.1,5.2 C 15.0,5.2 14.2,6.0 14.2,7.2 L 14.2,13.5 L 14.2,9.2 C 14.2,8.0 13.4,7.2 12.3,7.2 C 11.2,7.2 10.5,8.0 10.5,8.5 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/>'
    closed_hand = f'<path d="M 10.5,11.8 C 9.4,11.8 8.6,12.6 8.6,13.8 L 8.6,17.5 L 6.8,16.2 C 5.9,15.6 4.8,15.9 4.4,16.8 C 4.0,17.6 4.4,18.7 5.2,19.4 L 10.2,24.0 C 11.3,25.0 13.0,25.6 15.5,25.6 L 21.0,25.6 C 23.8,25.6 25.5,23.6 25.5,20.4 L 25.5,14.0 C 25.5,12.5 24.4,11.6 23.2,11.6 C 22.4,11.6 21.8,12.0 21.4,12.5 C 21.0,11.4 20.0,10.8 18.8,10.8 C 18.0,10.8 17.3,11.2 16.9,11.8 C 16.4,10.8 15.4,10.4 14.4,10.4 C 13.4,10.4 12.6,10.9 12.2,11.8 Z" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.3" stroke-linejoin="round"/><path d="M 10.5,11.8 C 9.4,11.8 8.6,12.6 8.6,13.8 L 8.6,17.5 L 6.8,16.2 C 5.9,15.6 4.8,15.9 4.4,16.8 C 4.0,17.6 4.4,18.7 5.2,19.4 L 10.2,24.0 C 11.3,25.0 13.0,25.6 15.5,25.6 L 21.0,25.6 C 23.8,25.6 25.5,23.6 25.5,20.4 L 25.5,14.0 C 25.5,12.5 24.4,11.6 23.2,11.6 C 22.4,11.6 21.8,12.0 21.4,12.5 C 21.0,11.4 20.0,10.8 18.8,10.8 C 18.0,10.8 17.3,11.2 16.9,11.8 C 16.4,10.8 15.4,10.4 14.4,10.4 C 13.4,10.4 12.6,10.9 12.2,11.8 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/>'
    ibeam = f'<path d="M 11.5,6.5 L 20.5,6.5 M 16,6.5 L 16,25.5 M 11.5,25.5 L 20.5,25.5" fill="none" stroke="#000" stroke-opacity="0.7" stroke-width="3.2" stroke-linecap="round"/><path d="M 11.5,6.5 L 20.5,6.5 M 11.5,25.5 L 20.5,25.5" fill="none" stroke="{acc}" stroke-width="1.8" stroke-linecap="round"/><line x1="16" y1="6.5" x2="16" y2="25.5" stroke="{fg}" stroke-width="1.5" stroke-linecap="round"/><circle cx="16" cy="16" r="1.2" fill="{acc}"/>'
    prohibit = f'<circle cx="16" cy="16" r="10.5" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.6"/><circle cx="16" cy="16" r="9.6" fill="#0d0609" fill-opacity="0.92" stroke="{acc}" stroke-width="2.2"/><line x1="9.5" y1="9.5" x2="22.5" y2="22.5" stroke="{acc}" stroke-width="2.2" stroke-linecap="round"/>'
    cross = f'<circle cx="16" cy="16" r="7.5" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2"/><circle cx="16" cy="16" r="7.5" fill="none" stroke="{acc}" stroke-width="1" stroke-opacity="0.8"/><path d="M 16,4.5 L 16,12.5 M 16,19.5 L 16,27.5 M 4.5,16 L 12.5,16 M 19.5,16 L 27.5,16" fill="none" stroke="#000" stroke-opacity="0.65" stroke-width="2.6" stroke-linecap="round"/><path d="M 16,4.5 L 16,12.5 M 16,19.5 L 16,27.5 M 4.5,16 L 12.5,16 M 19.5,16 L 27.5,16" fill="none" stroke="{fg}" stroke-width="1.25" stroke-linecap="round"/><circle cx="16" cy="16" r="1.6" fill="{acc}"/>'
    fleur = f'<path d="M 16,3.2 L 20,7.8 L 17.4,7.8 L 17.4,14.6 L 24.2,14.6 L 24.2,12.0 L 28.8,16 L 24.2,20.0 L 24.2,17.4 L 17.4,17.4 L 17.4,24.2 L 20,24.2 L 16,28.8 L 12.0,24.2 L 14.6,24.2 L 14.6,17.4 L 7.8,17.4 L 7.8,20.0 L 3.2,16 L 7.8,12.0 L 7.8,14.6 L 14.6,14.6 L 14.6,7.8 L 12.0,7.8 Z" fill="none" stroke="#000" stroke-opacity="0.55" stroke-width="2.2" stroke-linejoin="round"/><path d="M 16,3.2 L 20,7.8 L 17.4,7.8 L 17.4,14.6 L 24.2,14.6 L 24.2,12.0 L 28.8,16 L 24.2,20.0 L 24.2,17.4 L 17.4,17.4 L 17.4,24.2 L 20,24.2 L 16,28.8 L 12.0,24.2 L 14.6,24.2 L 14.6,17.4 L 7.8,17.4 L 7.8,20.0 L 3.2,16 L 7.8,12.0 L 7.8,14.6 L 14.6,14.6 L 14.6,7.8 L 12.0,7.8 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.15" stroke-linejoin="round"/><circle cx="16" cy="16" r="1.5" fill="{fg}"/>'
    zoom_base = f'<line x1="18.2" y1="18.2" x2="26.8" y2="26.8" stroke="#000" stroke-opacity="0.6" stroke-width="3.6" stroke-linecap="round"/><line x1="18.2" y1="18.2" x2="26.8" y2="26.8" stroke="{acc}" stroke-width="2.2" stroke-linecap="round"/><circle cx="13" cy="13" r="8.2" fill="#0d0609" fill-opacity="0.92" stroke="{acc}" stroke-width="1.45"/>'

    bx, by = badge_xy
    specs = {
        "default": (hx, hy, [(ptr_body(), 50)]),
        "right_ptr": (32 - hx, hy, [(ptr_body("translate(32,0) scale(-1,1)"), 50)]),
        "center_ptr": (16, 4, [(single_arr(0), 50)]),
        "pointer": (14, 4, [(hand_ptr, 50)]),
        "openhand": (16, 15, [(open_hand, 50)]),
        "dnd-move": (16, 15, [(closed_hand, 50)]),
        "text": (16, 16, [(ibeam, 50)]),
        "vertical-text": (16, 16, [(f'<g transform="rotate(90 16 16)">{ibeam}</g>', 50)]),
        "crosshair": (16, 16, [(cross, 50)]),
        "cell": (16, 16, [(f'<path d="M 13.5,5.5 L 18.5,5.5 L 18.5,13.5 L 26.5,13.5 L 26.5,18.5 L 18.5,18.5 L 18.5,26.5 L 13.5,26.5 L 13.5,18.5 L 5.5,18.5 L 5.5,13.5 L 13.5,13.5 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2"/>', 50)]),
        "fleur": (16, 16, [(fleur, 50)]),
        "all-scroll": (16, 16, [(fleur, 50)]),
        "size_ver": (16, 16, [(dbl_arrow(False, 0), 50)]),
        "size_hor": (16, 16, [(dbl_arrow(True, 0), 50)]),
        "size_fdiag": (16, 16, [(dbl_arrow(False, -45), 50)]),
        "size_bdiag": (16, 16, [(dbl_arrow(False, 45), 50)]),
        "col-resize": (16, 16, [(split_arr(True), 50)]),
        "row-resize": (16, 16, [(split_arr(False), 50)]),
        "top_side": (16, 6, [(edge_rsz(0), 50)]),
        "right_side": (26, 16, [(edge_rsz(90), 50)]),
        "bottom_side": (16, 26, [(edge_rsz(180), 50)]),
        "left_side": (6, 16, [(edge_rsz(270), 50)]),
        "top_left_corner": (7, 7, [(corner_rsz(0), 50)]),
        "top_right_corner": (25, 7, [(corner_rsz(90), 50)]),
        "bottom_right_corner": (25, 25, [(corner_rsz(180), 50)]),
        "bottom_left_corner": (7, 25, [(corner_rsz(270), 50)]),
        "up-arrow": (16, 4, [(single_arr(0), 50)]),
        "right-arrow": (28, 16, [(single_arr(90), 50)]),
        "down-arrow": (16, 28, [(single_arr(180), 50)]),
        "left-arrow": (4, 16, [(single_arr(270), 50)]),
        "not-allowed": (16, 16, [(prohibit, 50)]),
        "no-drop": (hx, hy, [(ptr_body() + '<g transform="translate(15,15) scale(0.48)">' + prohibit + '</g>', 50)]),
        "dnd-no-drop": (16, 15, [(closed_hand + '<g transform="translate(14,14) scale(0.48)">' + prohibit + '</g>', 50)]),
        "copy": (hx, hy, [(ptr_body() + badge(bx, by, 5.2, "#121d18", "#59c79b", f'<path d="M {bx},{by-2.6} L {bx},{by+2.6} M {bx-2.6},{by} L {bx+2.6},{by}" stroke="{fg}" stroke-width="1.45" stroke-linecap="round"/>'), 50)]),
        "alias": (hx, hy, [(ptr_body() + badge(bx, by, 5.2, "#160b10", acc, f'<path d="M {bx-2.4},{by+1.8} Q {bx-2},{by-1.8} {bx+2},{by-1.8} M {bx+0.3},{by-3.3} L {bx+2.4},{by-1.8} L {bx+0.3},{by-0.2}" fill="none" stroke="{fg}" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round"/>'), 50)]),
        "help": (hx, hy, [(ptr_body() + badge(bx, by, 5.2, "#160b10", acc, f'<path d="M {bx-1.5},{by-1.4} C {bx-1.5},{by-2.8} {bx+1.5},{by-2.8} {bx+1.5},{by-1.4} C {bx+1.5},{by-0.2} {bx},{by-0.1} {bx},{by+1.0}" fill="none" stroke="{fg}" stroke-width="1.3" stroke-linecap="round"/><circle cx="{bx}" cy="{by+2.4}" r="0.75" fill="{soft}"/>'), 50)]),
        "context-menu": (hx, hy, [(ptr_body() + badge(bx, by, 5.2, "#160b10", acc, f'<path d="M {bx-2.4},{by-1.7} L {bx+2.4},{by-1.7} M {bx-2.4},{by} L {bx+2.4},{by} M {bx-2.4},{by+1.7} L {bx+2.4},{by+1.7}" stroke="{fg}" stroke-width="1.15" stroke-linecap="round"/>'), 50)]),
        "zoom-in": (13, 13, [(zoom_base + f'<path d="M 13,9.6 L 13,16.4 M 9.6,13 L 16.4,13" stroke="{fg}" stroke-width="1.5" stroke-linecap="round"/>', 50)]),
        "zoom-out": (13, 13, [(zoom_base + f'<line x1="9.6" y1="13" x2="16.4" y2="13" stroke="{fg}" stroke-width="1.5" stroke-linecap="round"/>', 50)]),
        "color-picker": (5, 27, [(f'<path d="M 5.5,26.5 L 8.2,20.5 L 18.5,10.2 L 21.8,13.5 L 11.5,23.8 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/><path d="M 17.5,8.2 L 20.5,5.2 C 21.7,4 23.7,4 24.9,5.2 L 26.8,7.1 C 28,8.3 28,10.3 26.8,11.5 L 23.8,14.5 Z" fill="{acc}" stroke="{fg}" stroke-width="0.9"/>', 50)]),
        "pencil": (5, 27, [(f'<path d="M 5.2,26.8 L 7.4,20.4 L 22,5.8 L 26.2,10 L 11.6,24.6 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/><line x1="20" y1="7.8" x2="24.2" y2="12" stroke="{fg}" stroke-width="1"/>', 50)]),
        "draft": (5, 27, [(f'<path d="M 5.2,26.8 L 8.8,19 L 22.5,5.3 L 26.7,9.5 L 13,23.2 Z" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.2" stroke-linejoin="round"/>', 50)]),
        "wayland-cursor": (16, 16, [(f'<circle cx="16" cy="16" r="8.5" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.5"/><circle cx="16" cy="16" r="2.8" fill="{fg}"/>', 50)]),
        "x-cursor": (16, 16, [(f'<path d="M 7,7 L 25,25 M 25,7 L 7,25" stroke="#000" stroke-opacity="0.55" stroke-width="4.2" stroke-linecap="round"/><path d="M 7,7 L 25,25 M 25,7 L 7,25" stroke="{acc}" stroke-width="2.4" stroke-linecap="round"/>', 50)]),
        "pirate": (16, 16, [(f'<circle cx="16" cy="14" r="7.5" fill="url(#obsGrad)" stroke="{acc}" stroke-width="1.3"/><circle cx="13.2" cy="13.2" r="1.5" fill="{acc}"/><circle cx="18.8" cy="13.2" r="1.5" fill="{acc}"/><path d="M 10,24.5 L 22,24.5" stroke="{fg}" stroke-width="1.6" stroke-linecap="round"/>', 50)]),
        "watch": (16, 16, [(ring_frame(16, 16, 9.2, i), 35) for i in range(24)]),
        "progress": (hx, hy, [(ptr_body() + ring_frame(spin_xy[0], spin_xy[1], 5.2, i), 35) for i in range(24)]),
    }

    os.makedirs(cur_dir, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for name, (xh, yh, frames) in specs.items():
            cfg_lines = []
            for sz in sizes:
                xhot = round(xh * sz / 32.0)
                yhot = round(yh * sz / 32.0)
                for f_idx, (body, delay) in enumerate(frames):
                    png_p = os.path.join(tmp, f"{name}_{sz}_{f_idx}.png")
                    im = QImage.fromData(wrap_svg(body, sz), "SVG")
                    assert not im.isNull(), f"SVG rasterize failed: {name}"
                    im.save(png_p, "PNG")
                    cfg_lines.append(f"{sz} {xhot} {yhot} {png_p} {delay}" if len(frames) > 1 else f"{sz} {xhot} {yhot} {png_p}")
            cfg_p = os.path.join(tmp, f"{name}.cfg")
            _write_text(cfg_p, "\n".join(cfg_lines) + "\n")
            subprocess.run(["xcursorgen", cfg_p, os.path.join(cur_dir, name)], check=True)

    if os.path.isdir(breeze_dir):
        for fn in sorted(os.listdir(breeze_dir)):
            src = os.path.join(breeze_dir, fn)
            dst = os.path.join(cur_dir, fn)
            if os.path.islink(src) and not os.path.lexists(dst):
                os.symlink(os.readlink(src), dst)
    for k, v in {
        "wait": "watch", "arrow": "default", "left_ptr": "default", "hand1": "pointer",
        "hand2": "pointer", "pointing_hand": "pointer", "ibeam": "text",
        "left_ptr_watch": "progress", "half-busy": "progress", "size_all": "fleur",
        "grab": "openhand", "grabbing": "dnd-move", "closedhand": "dnd-move",
        "forbidden": "no-drop", "crossed_circle": "not-allowed", "dnd-copy": "copy",
        "link": "alias", "move": "dnd-move",
    }.items():
        dst = os.path.join(cur_dir, k)
        if not os.path.lexists(dst):
            os.symlink(v, dst)

    _write_text(os.path.join(out_dir, "index.theme"), "[Icon Theme]\nName=Crimson Nexus Cursors\nComment=Cyber-crimson obsidian mouse cursors for Crimson Nexus\nInherits=breeze_cursors,hicolor\n")
    _write_text(os.path.join(out_dir, "cursor.theme"), "[Icon Theme]\nInherits=Crimson-Nexus-Cursors\n")


def build_aurorae(cfg: dict, root: str) -> None:
    out_dir = os.path.join(root, "Crimson-Nexus-Aurorae")
    c = cfg["colors"]
    d = cfg["desktop"]
    acc = c["accent"]
    soft = c["accent_soft"]
    fg = c["text_primary"]
    fg_dim = c["text_secondary"]
    btn_sz = int(d.get("aurorae_button_size", 15))
    btn_gap = 8 if btn_sz <= 15 else 9
    btn_top = 2 if btn_sz <= 15 else 1
    left_btns = d.get("aurorae_left_buttons", "XIA")
    right_btns = d.get("aurorae_right_buttons", "")

    def btn_svg(t1, b1, t2, b2, t3, b3, ina, dea, ra, rh, gh, gp, active_glyph=False) -> str:
        states = [
            ("active-center", 2, t1, b1, ra, gh if active_glyph else ""),
            ("hover-center", 26, t2, b2, rh, gh),
            ("pressed-center", 50, t3, b3, rh, gp),
            ("inactive-center", 74, ina, ina, "#2e1920", ""),
            ("deactivated-center", 98, dea, dea, "#26141a", ""),
        ]
        defs, groups = [], []
        for sid, ox, c1, c2, rim, glyph in states:
            gid = f"g_{sid.replace('-', '_')}"
            defs.append(f'<linearGradient id="{gid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="{c1}"/><stop offset="100%" stop-color="{c2}"/></linearGradient>')
            cx, cy = ox + 10, 12
            glow = f'<circle cx="{cx}" cy="{cy}" r="9.3" fill="none" stroke="{rim}" stroke-opacity="0.45" stroke-width="0.9"/>' if sid in ("hover-center", "pressed-center") else ""
            ig = f'<g transform="translate({cx},{cy})">{glyph}</g>' if glyph else ""
            groups.append(
                f'<g id="{sid}"><rect x="{ox}" y="2" width="20" height="20" fill="#000" fill-opacity="0"/>{glow}'
                f'<circle cx="{cx}" cy="{cy}" r="8.2" fill="url(#{gid})" stroke="{rim}" stroke-width="0.85"/>'
                f'<path d="M {cx-4.8},{cy-4.0} A 6.4,6.4 0 0 1 {cx+4.8},{cy-4.0}" fill="none" stroke="#fff" stroke-opacity="0.24" stroke-width="0.85" stroke-linecap="round"/>'
                f'{ig}</g>'
            )
        return '<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="120" height="24" viewBox="0 0 120 24">\n<defs>' + "".join(defs) + "</defs>\n" + "\n".join(groups) + "\n</svg>\n"

    defs = []
    parts = ['<rect id="hint-stretch-borders" x="0" y="-12" width="4" height="4" fill="#00ff00"/>']
    for prefix, ox, active in [("decoration-", 0, True), ("decoration-inactive-", 200, False)]:
        bg = "#0d070a" if active else "#0e0a0c"
        bg_op = "0.98" if active else "0.96"
        border = acc if active else "#592634"
        border_op = "0.92" if active else "0.60"
        glint = soft if active else "#6e3242"
        glint_op = "0.28" if active else "0.10"
        bw = 1.6
        sh0, sh1 = ("0.42", "0.16") if active else ("0.22", "0.08")
        gs, ga0 = (_mix_hex(acc, "#000000", 0.08), "0.24") if active else ("#000000", "0.12")
        p = prefix.replace("-", "_")

        def rstops():
            return f'<stop offset="33.33%" stop-color="{gs}" stop-opacity="{ga0}"/><stop offset="48%" stop-color="#000" stop-opacity="{sh0}"/><stop offset="76%" stop-color="#000" stop-opacity="{sh1}"/><stop offset="100%" stop-color="#000" stop-opacity="0"/>'

        def lstops():
            return f'<stop offset="0%" stop-color="{gs}" stop-opacity="{ga0}"/><stop offset="22%" stop-color="#000" stop-opacity="{sh0}"/><stop offset="64%" stop-color="#000" stop-opacity="{sh1}"/><stop offset="100%" stop-color="#000" stop-opacity="0"/>'

        x0, x1, x2, x3 = ox, ox + 28, ox + 148, ox + 176
        lx, rx = ox + 18, ox + 158
        ty, y1, y2, by, y3 = 18, 48, 128, 138, 156
        R, Ri = 9.0, 9.0 - bw
        defs.append(
            f'<linearGradient id="{p}sh_t" x1="0" y1="1" x2="0" y2="0">{lstops()}</linearGradient>'
            f'<linearGradient id="{p}sh_b" x1="0" y1="0" x2="0" y2="1">{lstops()}</linearGradient>'
            f'<linearGradient id="{p}sh_l" x1="1" y1="0" x2="0" y2="0">{lstops()}</linearGradient>'
            f'<linearGradient id="{p}sh_r" x1="0" y1="0" x2="1" y2="0">{lstops()}</linearGradient>'
            f'<radialGradient id="{p}sh_tl" gradientUnits="userSpaceOnUse" cx="{lx+R}" cy="{ty+R}" r="27" fx="{lx+R}" fy="{ty+R}">{rstops()}</radialGradient>'
            f'<radialGradient id="{p}sh_tr" gradientUnits="userSpaceOnUse" cx="{rx-R}" cy="{ty+R}" r="27" fx="{rx-R}" fy="{ty+R}">{rstops()}</radialGradient>'
            f'<radialGradient id="{p}sh_bl" gradientUnits="userSpaceOnUse" cx="{lx+R}" cy="{by-R}" r="27" fx="{lx+R}" fy="{by-R}">{rstops()}</radialGradient>'
            f'<radialGradient id="{p}sh_br" gradientUnits="userSpaceOnUse" cx="{rx-R}" cy="{by-R}" r="27" fx="{rx-R}" fy="{by-R}">{rstops()}</radialGradient>'
        )
        parts.extend([
            f'<g id="{prefix}topleft"><rect x="{x0}" y="0" width="28" height="48" fill="#000" fill-opacity="0"/><path d="M {x0},{ty+R} L {x0},0 L {lx+R},0 L {lx+R},{ty} A {R},{R} 0 0 0 {lx},{ty+R} Z" fill="url(#{p}sh_tl)"/><rect x="{lx+R}" y="0" width="{x1-(lx+R)}" height="{ty}" fill="url(#{p}sh_t)"/><rect x="{x0}" y="{ty+R}" width="{lx-x0}" height="{y1-(ty+R)}" fill="url(#{p}sh_l)"/><path d="M {lx},{y1} L {lx},{ty+R} A {R},{R} 0 0 1 {lx+R},{ty} L {x1},{ty} L {x1},{y1} Z" fill="{bg}" fill-opacity="{bg_op}"/><path d="M {lx},{y1} L {lx},{ty+R} A {R},{R} 0 0 1 {lx+R},{ty} L {x1},{ty} L {x1},{ty+bw} L {lx+R},{ty+bw} A {Ri},{Ri} 0 0 0 {lx+bw},{ty+R} L {lx+bw},{y1} Z" fill="{border}" fill-opacity="{border_op}"/><rect x="{lx+bw}" y="{ty+bw}" width="{x1-(lx+bw)}" height="0.8" fill="{glint}" fill-opacity="{glint_op}"/></g>',
            f'<g id="{prefix}top"><rect x="{x1}" y="0" width="120" height="48" fill="#000" fill-opacity="0"/><rect x="{x1}" y="0" width="120" height="{ty}" fill="url(#{p}sh_t)"/><rect x="{x1}" y="{ty}" width="120" height="{y1-ty}" fill="{bg}" fill-opacity="{bg_op}"/><rect x="{x1}" y="{ty}" width="120" height="{bw}" fill="{border}" fill-opacity="{border_op}"/><rect x="{x1}" y="{ty+bw}" width="120" height="0.8" fill="{glint}" fill-opacity="{glint_op}"/></g>',
            f'<g id="{prefix}topright"><rect x="{x2}" y="0" width="28" height="48" fill="#000" fill-opacity="0"/><path d="M {rx-R},{ty} L {rx-R},0 L {x3},0 L {x3},{ty+R} L {rx},{ty+R} A {R},{R} 0 0 0 {rx-R},{ty} Z" fill="url(#{p}sh_tr)"/><rect x="{x2}" y="0" width="{(rx-R)-x2}" height="{ty}" fill="url(#{p}sh_t)"/><rect x="{rx}" y="{ty+R}" width="{x3-rx}" height="{y1-(ty+R)}" fill="url(#{p}sh_r)"/><path d="M {x2},{y1} L {x2},{ty} L {rx-R},{ty} A {R},{R} 0 0 1 {rx},{ty+R} L {rx},{y1} Z" fill="{bg}" fill-opacity="{bg_op}"/><path d="M {x2},{ty} L {rx-R},{ty} A {R},{R} 0 0 1 {rx},{ty+R} L {rx},{y1} L {rx-bw},{y1} L {rx-bw},{ty+R} A {Ri},{Ri} 0 0 0 {rx-R},{ty+bw} L {x2},{ty+bw} Z" fill="{border}" fill-opacity="{border_op}"/><rect x="{x2}" y="{ty+bw}" width="{(rx-bw)-x2}" height="0.8" fill="{glint}" fill-opacity="{glint_op}"/></g>',
            f'<g id="{prefix}left"><rect x="{x0}" y="{y1}" width="28" height="80" fill="#000" fill-opacity="0"/><rect x="{x0}" y="{y1}" width="{lx-x0}" height="80" fill="url(#{p}sh_l)"/><rect x="{lx}" y="{y1}" width="{x1-lx}" height="80" fill="{bg}" fill-opacity="{bg_op}"/><rect x="{lx}" y="{y1}" width="{bw}" height="80" fill="{border}" fill-opacity="{border_op}"/></g>',
            f'<rect id="{prefix}center" x="{x1}" y="{y1}" width="120" height="80" fill="{bg}" fill-opacity="{bg_op}"/>',
            f'<g id="{prefix}right"><rect x="{x2}" y="{y1}" width="28" height="80" fill="#000" fill-opacity="0"/><rect x="{rx}" y="{y1}" width="{x3-rx}" height="80" fill="url(#{p}sh_r)"/><rect x="{x2}" y="{y1}" width="{rx-x2}" height="80" fill="{bg}" fill-opacity="{bg_op}"/><rect x="{rx-bw}" y="{y1}" width="{bw}" height="80" fill="{border}" fill-opacity="{border_op}"/></g>',
            f'<g id="{prefix}bottomleft"><rect x="{x0}" y="{y2}" width="28" height="28" fill="#000" fill-opacity="0"/><path d="M {x0},{by-R} L {lx},{by-R} A {R},{R} 0 0 0 {lx+R},{by} L {lx+R},{y3} L {x0},{y3} Z" fill="url(#{p}sh_bl)"/><rect x="{x0}" y="{y2}" width="{lx-x0}" height="{(by-R)-y2}" fill="url(#{p}sh_l)"/><rect x="{lx+R}" y="{by}" width="{x1-(lx+R)}" height="{y3-by}" fill="url(#{p}sh_b)"/><path d="M {lx},{y2} L {lx},{by-R} A {R},{R} 0 0 0 {lx+R},{by} L {x1},{by} L {x1},{y2} Z" fill="{bg}" fill-opacity="{bg_op}"/><path d="M {lx},{y2} L {lx},{by-R} A {R},{R} 0 0 0 {lx+R},{by} L {x1},{by} L {x1},{by-bw} L {lx+R},{by-bw} A {Ri},{Ri} 0 0 1 {lx+bw},{by-R} L {lx+bw},{y2} Z" fill="{border}" fill-opacity="{border_op}"/></g>',
            f'<g id="{prefix}bottom"><rect x="{x1}" y="{y2}" width="120" height="28" fill="#000" fill-opacity="0"/><rect x="{x1}" y="{by}" width="120" height="{y3-by}" fill="url(#{p}sh_b)"/><rect x="{x1}" y="{y2}" width="120" height="{by-y2}" fill="{bg}" fill-opacity="{bg_op}"/><rect x="{x1}" y="{by-bw}" width="120" height="{bw}" fill="{border}" fill-opacity="{border_op}"/></g>',
            f'<g id="{prefix}bottomright"><rect x="{x2}" y="{y2}" width="28" height="28" fill="#000" fill-opacity="0"/><path d="M {rx-R},{by} A {R},{R} 0 0 0 {rx},{by-R} L {x3},{by-R} L {x3},{y3} L {rx-R},{y3} Z" fill="url(#{p}sh_br)"/><rect x="{rx}" y="{y2}" width="{x3-rx}" height="{(by-R)-y2}" fill="url(#{p}sh_r)"/><rect x="{x2}" y="{by}" width="{(rx-R)-x2}" height="{y3-by}" fill="url(#{p}sh_b)"/><path d="M {x2},{y2} L {x2},{by} L {rx-R},{by} A {R},{R} 0 0 0 {rx},{by-R} L {rx},{y2} Z" fill="{bg}" fill-opacity="{bg_op}"/><path d="M {x2},{by} L {rx-R},{by} A {R},{R} 0 0 0 {rx},{by-R} L {rx},{y2} L {rx-bw},{y2} L {rx-bw},{by-R} A {Ri},{Ri} 0 0 1 {rx-R},{by-bw} L {x2},{by-bw} Z" fill="{border}" fill-opacity="{border_op}"/></g>',
        ])

    mx0, mx1, mx2, mlx, mrx, mty, my1, my2, mby, mR = 400, 428, 548, 418, 558, 18, 48, 128, 138, 9.0
    parts.extend([
        f'<g id="mask-topleft"><rect x="{mx0}" y="0" width="28" height="48" fill="#000" fill-opacity="0"/><path d="M {mlx},{my1} L {mlx},{mty+mR} A {mR},{mR} 0 0 1 {mlx+mR},{mty} L {mx1},{mty} L {mx1},{my1} Z" fill="#000"/></g>',
        f'<g id="mask-top"><rect x="{mx1}" y="0" width="120" height="48" fill="#000" fill-opacity="0"/><rect x="{mx1}" y="{mty}" width="120" height="{my1-mty}" fill="#000"/></g>',
        f'<g id="mask-topright"><rect x="{mx2}" y="0" width="28" height="48" fill="#000" fill-opacity="0"/><path d="M {mx2},{my1} L {mx2},{mty} L {mrx-mR},{mty} A {mR},{mR} 0 0 1 {mrx},{mty+mR} L {mrx},{my1} Z" fill="#000"/></g>',
        f'<g id="mask-left"><rect x="{mx0}" y="{my1}" width="28" height="80" fill="#000" fill-opacity="0"/><rect x="{mlx}" y="{my1}" width="{mx1-mlx}" height="80" fill="#000"/></g>',
        f'<rect id="mask-center" x="{mx1}" y="{my1}" width="120" height="80" fill="#000"/>',
        f'<g id="mask-right"><rect x="{mx2}" y="{my1}" width="28" height="80" fill="#000" fill-opacity="0"/><rect x="{mx2}" y="{my1}" width="{mrx-mx2}" height="80" fill="#000"/></g>',
        f'<g id="mask-bottomleft"><rect x="{mx0}" y="{my2}" width="28" height="28" fill="#000" fill-opacity="0"/><path d="M {mlx},{my2} L {mlx},{mby-mR} A {mR},{mR} 0 0 0 {mlx+mR},{mby} L {mx1},{mby} L {mx1},{my2} Z" fill="#000"/></g>',
        f'<g id="mask-bottom"><rect x="{mx1}" y="{my2}" width="120" height="28" fill="#000" fill-opacity="0"/><rect x="{mx1}" y="{my2}" width="120" height="{mby-my2}" fill="#000"/></g>',
        f'<g id="mask-bottomright"><rect x="{mx2}" y="{my2}" width="28" height="28" fill="#000" fill-opacity="0"/><path d="M {mx2},{my2} L {mx2},{mby} L {mrx-mR},{mby} A {mR},{mR} 0 0 0 {mrx},{mby-mR} L {mrx},{my2} Z" fill="#000"/></g>',
    ])

    _write_text(os.path.join(out_dir, "decoration.svg"), '<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="600" height="165" viewBox="0 0 600 165">\n<defs>' + "".join(defs) + "</defs>\n" + "\n".join(parts) + "\n</svg>\n")

    xg = '<path d="M -3.1,-3.1 L 3.1,3.1 M 3.1,-3.1 L -3.1,3.1" stroke="#180509" stroke-width="1.85" stroke-linecap="round"/>'
    mxg = '<path d="M -3.2,-3.2 L 0.2,-3.2 L -3.2,0.2 Z M 3.2,3.2 L -0.2,3.2 L 3.2,-0.2 Z" fill="#170a0f"/>'
    rsg = '<rect x="-2.8" y="-2.8" width="5.6" height="5.6" rx="0.9" fill="none" stroke="#170a0f" stroke-width="1.6"/>'
    mng = f'<line x1="-3.6" y1="0" x2="3.6" y2="0" stroke="{fg}" stroke-width="1.9" stroke-linecap="round"/>'
    _write_text(os.path.join(out_dir, "close.svg"), btn_svg(_mix_hex(acc, "#fff", 0.08), _mix_hex(acc, "#000", 0.28), _mix_hex(acc, "#fff", 0.22), _mix_hex(acc, "#000", 0.14), _mix_hex(acc, "#000", 0.35), _mix_hex(acc, "#000", 0.55), "#4f242d", "#3d1c23", soft, soft, xg, xg))
    _write_text(os.path.join(out_dir, "maximize.svg"), btn_svg("#f5eef0", "#cab3b9", "#ffffff", "#e5d2d7", "#c2aab0", "#9c828a", "#524146", "#3f3236", "#ffffff", soft, mxg, mxg))
    _write_text(os.path.join(out_dir, "restore.svg"), btn_svg("#f5eef0", "#cab3b9", "#ffffff", "#e5d2d7", "#c2aab0", "#9c828a", "#524146", "#3f3236", "#ffffff", soft, rsg, rsg))
    _write_text(os.path.join(out_dir, "minimize.svg"), btn_svg("#7a5661", "#4f363e", "#9c6b79", "#694550", "#543941", "#38242a", "#402d33", "#322328", "#ad8591", soft, mng, mng))
    for fn, gl in [
        ("alldesktops.svg", f'<circle cx="0" cy="0" r="2.4" fill="{soft}"/>'),
        ("keepabove.svg", f'<path d="M -2.9,1.3 L 0,-2 L 2.9,1.3" fill="none" stroke="{fg}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'),
        ("keepbelow.svg", f'<path d="M -2.9,-1.3 L 0,2 L 2.9,-1.3" fill="none" stroke="{fg}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>'),
        ("shade.svg", f'<path d="M -2.9,-1.8 L 2.9,-1.8 M -2.2,1.6 L 0,-0.4 L 2.2,1.6" fill="none" stroke="{fg}" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/>'),
        ("help.svg", f'<path d="M -1.7,-1.8 C -1.7,-3.4 1.9,-3.4 1.9,-1.5 C 1.9,-0.2 0,0 0,1.2" fill="none" stroke="{fg}" stroke-width="1.5" stroke-linecap="round"/><circle cx="0" cy="2.9" r="0.9" fill="{soft}"/>'),
    ]:
        _write_text(os.path.join(out_dir, fn), btn_svg("#361c24", "#211015", "#542834", "#361821", "#29131a", "#1a0b10", "#2a1a20", "#221419", "#7a3c4c", acc, gl, gl, True))

    _write_text(os.path.join(out_dir, "Crimson-Nexus-Auroraerc"), (
        f"[General]\nActiveTextColor={_rgb_str(fg)}\nInactiveTextColor=158,130,138\n"
        f"TitleAlignment=Center\nTitleVerticalAlignment=Center\nUseTextShadow=false\n"
        f"LeftButtons={left_btns}\nRightButtons={right_btns}\nShadow=true\nAnimation=1\n\n"
        f"[Layout]\nBorderLeft=3\nBorderRight=3\nBorderBottom=4\n"
        f"TitleEdgeTop=6\nTitleEdgeBottom=6\nTitleEdgeLeft=11\nTitleEdgeRight=11\n"
        f"TitleBorderLeft=6\nTitleBorderRight=6\nTitleHeight=18\n"
        f"ButtonWidth={btn_sz}\nButtonHeight={btn_sz}\nButtonSpacing={btn_gap}\n"
        f"ButtonMarginTop={btn_top}\nButtonMarginLeft=4\nExplicitButtonSpacer=0\n"
        f"PaddingTop=18\nPaddingBottom=18\nPaddingLeft=18\nPaddingRight=18\n"
        f"TitleEdgeTopMaximized=6\nTitleEdgeBottomMaximized=6\nTitleEdgeLeftMaximized=8\nTitleEdgeRightMaximized=8\n"
    ))
    _write_text(os.path.join(out_dir, "metadata.json"), json.dumps({
        "KPlugin": {
            "Authors": [{"Name": cfg["identity"]["owner_name"]}],
            "Category": "", "Dependencies": [], "EnabledByDefault": True,
            "Id": "Crimson-Nexus-Aurorae", "License": "MIT", "Name": "Crimson Nexus", "Version": "1.1"
        }
    }, indent=2) + "\n")
    _write_text(os.path.join(out_dir, "metadata.desktop"), (
        f"[Desktop Entry]\nName=Crimson Nexus\nComment=Cyber-crimson obsidian Aurorae 6 window decoration\n"
        f"X-KDE-PluginInfo-Name=Crimson-Nexus-Aurorae\nX-KDE-PluginInfo-Author={cfg['identity']['owner_name']}\n"
        f"X-KDE-PluginInfo-Version=1.1\nX-KDE-PluginInfo-License=MIT\nX-KDE-PluginInfo-EnabledByDefault=true\n"
    ))


def build_plasma(cfg: dict, root: str, colors_path: str) -> None:
    out_dir = os.path.join(root, "Crimson-Nexus-Plasma")
    def_theme = "/usr/share/plasma/desktoptheme/default"
    acc = cfg["colors"]["accent"]
    soft = cfg["colors"]["accent_soft"]
    rose = cfg["colors"]["accent_rose"]
    fg = cfg["colors"]["text_primary"]
    sb_sz = max(3, min(10, int(cfg["desktop"].get("scrollbar_size", 4))))
    logo_path = _resolve_asset(root, cfg["assets"]["center_emblem"])

    def write_svgz(rel: str, txt: str) -> None:
        p = os.path.join(out_dir, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with gzip.open(p, "wb") as f:
            f.write(txt.encode("utf-8"))

    _write_text(os.path.join(out_dir, "metadata.json"), json.dumps({
        "KPlugin": {
            "Authors": [{"Name": cfg["identity"]["owner_name"]}],
            "Category": "", "Description": "Crimson Nexus Plasma 6 obsidian & cyber-crimson desktop style",
            "EnabledByDefault": True, "Id": "Crimson-Nexus", "License": "MIT",
            "Name": "Crimson Nexus", "Version": "1.0"
        },
        "X-Plasma-API": "5.0"
    }, indent=2) + "\n")
    _write_text(os.path.join(out_dir, "plasmarc"), (
        "[Wallpaper]\ndefaultWallpaperTheme=Crimson-Nexus-Wallpaper\ndefaultFileSuffix=.png\n"
        "defaultWidth=1920\ndefaultHeight=1080\n\n[ContrastEffect]\nenabled=true\n"
        "contrast=0.25\nintensity=0.7\nsaturation=1.15\n\n[AdaptiveTransparency]\nenabled=true\n"
    ))
    with open(colors_path, encoding="utf-8") as f:
        _write_text(os.path.join(out_dir, "colors"), f.read())

    if os.path.isdir(def_theme):
        for rel, bop, fop in [("dialogs/background.svgz", 0.58, 0.92), ("widgets/panel-background.svgz", 0.48, 0.90), ("widgets/tooltip.svgz", 0.55, 0.93)]:
            raw = gzip.open(os.path.join(def_theme, rel), "rb").read().decode("utf-8")
            raw = raw.replace("opacity:0.85;fill:currentColor", f"opacity:{fop:.2f};fill:currentColor")
            for eid in ("path1337", "path1671", "path1785", "path1902"):
                m = re.search(rf'(<path\b(?:(?!/>).)*id="{eid}"(?:(?!/>).)*/>)', raw, flags=re.DOTALL)
                if m:
                    tag = m.group(1)
                    nt = re.sub(r'style="[^"]*"', f'style="opacity:{bop:.2f};fill:{acc}"', tag)
                    nt = nt.replace('class="ColorScheme-Background"', "").replace('fill="currentColor"', f'fill="{acc}"')
                    raw = raw.replace(tag, nt, 1)
            for cid, dp in {
                "topleft": "M 0,6 H 1 C 1,2.6 2.6,1 6,1 V 0 C 2,0 0,2 0,6 Z",
                "topright": "M 0,0 V 1 C 3.4,1 5,2.6 5,6 H 6 C 6,2 4,0 0,0 Z",
                "bottomleft": "M 6,6 V 5 C 2.6,5 1,3.4 1,0 H 0 C 0,4 2,6 6,6 Z",
                "bottomright": "M 0,6 V 5 C 3.4,5 5,3.4 5,0 H 6 C 6,4 4,6 0,6 Z",
            }.items():
                idx = raw.find(f'id="{cid}"')
                end_g = raw.find("</g>", idx)
                raw = raw[:end_g] + f'\n      <path d="{dp}" style="opacity:{bop:.2f};fill:{acc}" id="{cid}_rim" />' + raw[end_g:]
            write_svgz(rel, raw)

    def sb_slice(pref: str, ox: int, oy: int, fc: str, fop: str, rc: str, rop: str) -> str:
        x0, x1, x2 = ox, ox + 2, ox + 4
        y0, y1, y2 = oy, oy + 2, oy + 4
        cf, rf = f'fill="{fc}" fill-opacity="{fop}"', f'fill="{rc}" fill-opacity="{rop}"'
        return "\n".join([
            f'<g id="{pref}-topleft"><rect x="{x0}" y="{y0}" width="2" height="2" fill="none"/><path d="M {x1},{y0} A 2,2 0 0 0 {x0},{y1} L {x1},{y1} Z" {cf}/><path d="M {x1},{y0} A 2,2 0 0 0 {x0},{y1} L {x0+0.7},{y1} A 1.3,1.3 0 0 1 {x1},{y0+0.7} Z" {rf}/></g>',
            f'<g id="{pref}-top"><rect x="{x1}" y="{y0}" width="2" height="2" {cf}/><rect x="{x1}" y="{y0}" width="2" height="0.7" {rf}/></g>',
            f'<g id="{pref}-topright"><rect x="{x2}" y="{y0}" width="2" height="2" fill="none"/><path d="M {x2},{y0} L {x2},{y1} L {x2+2},{y1} A 2,2 0 0 0 {x2},{y0} Z" {cf}/><path d="M {x2},{y0} V {y0+0.7} A 1.3,1.3 0 0 1 {x2+1.3},{y1} H {x2+2} A 2,2 0 0 0 {x2},{y0} Z" {rf}/></g>',
            f'<g id="{pref}-left"><rect x="{x0}" y="{y1}" width="2" height="2" {cf}/><rect x="{x0}" y="{y1}" width="0.7" height="2" {rf}/></g>',
            f'<g id="{pref}-center"><rect x="{x1}" y="{y1}" width="2" height="2" {cf}/></g>',
            f'<g id="{pref}-right"><rect x="{x2}" y="{y1}" width="2" height="2" {cf}/><rect x="{x2+1.3}" y="{y1}" width="0.7" height="2" {rf}/></g>',
            f'<g id="{pref}-bottomleft"><rect x="{x0}" y="{y2}" width="2" height="2" fill="none"/><path d="M {x0},{y2} A 2,2 0 0 0 {x1},{y2+2} L {x1},{y2} Z" {cf}/><path d="M {x0},{y2} H {x0+0.7} A 1.3,1.3 0 0 0 {x1},{y2+1.3} V {y2+2} A 2,2 0 0 1 {x0},{y2} Z" {rf}/></g>',
            f'<g id="{pref}-bottom"><rect x="{x1}" y="{y2}" width="2" height="2" {cf}/><rect x="{x1}" y="{y2+1.3}" width="2" height="0.7" {rf}/></g>',
            f'<g id="{pref}-bottomright"><rect x="{x2}" y="{y2}" width="2" height="2" fill="none"/><path d="M {x2},{y2} L {x2},{y2+2} A 2,2 0 0 0 {x2+2},{y2} Z" {cf}/><path d="M {x2},{y2+1.3} V {y2+2} A 2,2 0 0 0 {x2+2},{y2} H {x2+1.3} A 1.3,1.3 0 0 1 {x2},{y2+1.3} Z" {rf}/></g>',
            f'<rect id="{pref}-hint-left-inset" x="{ox-4}" y="{y1}" width="4" height="2" fill="#f0f" fill-opacity="0.5"/>',
            f'<rect id="{pref}-hint-right-inset" x="{ox+6}" y="{y1}" width="4" height="2" fill="#f0f" fill-opacity="0.5"/>',
            f'<rect id="{pref}-hint-top-inset" x="{x1}" y="{oy-4}" width="2" height="4" fill="#f0f" fill-opacity="0.5"/>',
            f'<rect id="{pref}-hint-bottom-inset" x="{x1}" y="{oy+6}" width="2" height="4" fill="#f0f" fill-opacity="0.5"/>',
        ])

    sb_svg = (
        f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 44 44">'
        f'<defs><style id="current-color-scheme" type="text/css">.ColorScheme-Text{{color:{fg};}}.ColorScheme-Highlight{{color:{acc};}}</style></defs>'
        f'<rect id="hint-tile-center" x="0" y="0" width="2" height="2" fill="#4e9a06"/>'
        f'<rect id="hint-scrollbar-size" x="4" y="0" width="{sb_sz}" height="{sb_sz}" fill="#ff0000"/>'
        + sb_slice("slider", 6, 10, _mix_hex(acc, "#000000", 0.48), "0.55", soft, "0.68")
        + sb_slice("mouseover-slider", 6, 30, acc, "0.88", rose, "0.90")
        + sb_slice("background-vertical", 26, 10, "#10080c", "0.45", acc, "0.25")
        + sb_slice("background-horizontal", 26, 30, "#10080c", "0.45", acc, "0.25")
        + "</svg>\n"
    )
    write_svgz("widgets/scrollbar.svgz", sb_svg)

    b64 = base64.b64encode(open(logo_path, "rb").read()).decode("ascii")
    write_svgz("icons/start.svgz", (
        f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 80 34" width="80" height="34">'
        f'<defs><style type="text/css" id="current-color-scheme">.ColorScheme-Text{{color:{fg};}}</style></defs>'
        f'<g id="16-16-start-here-kde"><rect width="16" height="16" fill="none"/><image width="16" height="16" preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{b64}"/></g>'
        f'<g id="22-22-start-here-kde" transform="translate(18,0)"><rect width="22" height="22" fill="none"/><image x="1" y="1" width="20" height="20" preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{b64}"/></g>'
        f'<g id="start-here-kde" transform="translate(44,0)"><rect width="32" height="32" fill="none"/><image x="1" y="1" width="30" height="30" preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{b64}"/></g></svg>\n'
    ))


def build_icons(cfg: dict, root: str) -> None:
    out_dir = os.path.join(root, "Crimson-Nexus-Icons")
    c = cfg["colors"]
    acc, soft, rose, fg = c["accent"], c["accent_soft"], c["accent_rose"], c["text_primary"]
    logo_path = _resolve_asset(root, cfg["assets"]["center_emblem"])

    _write_text(os.path.join(out_dir, "index.theme"), (
        "[Icon Theme]\nName=Crimson Nexus Icons\n"
        "Comment=Cyber-crimson obsidian folders and places inheriting YAMIS / Breeze Dark\n"
        "Inherits=YAMIS,breeze-dark,breeze,hicolor\nDisplayDepth=32\nFollowsColorScheme=true\n"
        "Example=folder\nKDE-Extensions=.svg\n\nDirectories=places/16,places/scalable,apps/scalable\n\n"
        "[places/16]\nContext=Places\nSize=16\nMinSize=8\nMaxSize=24\nType=Scalable\n\n"
        "[places/scalable]\nContext=Places\nSize=64\nMinSize=25\nMaxSize=512\nType=Scalable\n\n"
        "[apps/scalable]\nContext=Applications\nSize=64\nMinSize=16\nMaxSize=512\nType=Scalable\n"
    ))

    def f_svg(emblem: str) -> str:
        return (
            f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">'
            f'<defs><linearGradient id="fFront" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#1c0b12"/><stop offset="100%" stop-color="#0d0609"/></linearGradient></defs>'
            f'<rect x="6" y="51" width="52" height="5" rx="2.5" fill="#000" fill-opacity="0.45"/>'
            f'<path d="M 8,11 C 6.3,11 5,12.3 5,14 L 5,25 L 59,25 L 59,18 C 59,16.3 57.7,15 56,15 L 31,15 L 26.2,11.6 C 25.4,11.2 24.6,11 23.6,11 Z" fill="#2b121b" stroke="{acc}" stroke-opacity="0.55" stroke-width="1"/>'
            f'<path d="M 8.5,13.5 L 23.8,13.5" stroke="{acc}" stroke-width="1.6" stroke-linecap="round"/>'
            f'<rect x="9" y="17.5" width="46" height="4" rx="1.2" fill="{fg}" fill-opacity="0.14"/>'
            f'<rect x="5" y="19" width="54" height="35" rx="4.5" fill="url(#fFront)" stroke="{acc}" stroke-opacity="0.82" stroke-width="1.2"/>'
            f'<line x1="9" y1="20.2" x2="55" y2="20.2" stroke="{rose}" stroke-opacity="0.42" stroke-width="0.9" stroke-linecap="round"/>'
            f'<path d="M 9,50.5 L 15,50.5 M 49,50.5 L 55,50.5" stroke="{acc}" stroke-opacity="0.48" stroke-width="1.1" stroke-linecap="round"/>'
            f'{emblem}</svg>\n'
        )

    glyphs = {
        "folder": f'<path d="M 27,36.5 L 32,32 L 37,36.5 L 32,41 Z" fill="none" stroke="{soft}" stroke-opacity="0.55" stroke-width="1.3"/><circle cx="32" cy="36.5" r="1.4" fill="{acc}"/>',
        "folder-home": f'<path d="M 24.5,36.5 L 32,29.8 L 39.5,36.5 M 26.8,35.2 L 26.8,42.5 L 30.3,42.5 L 30.3,38.2 L 33.7,38.2 L 33.7,42.5 L 37.2,42.5 L 37.2,35.2" fill="none" stroke="{fg}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>',
        "folder-desktop": f'<rect x="24" y="30.5" width="16" height="11" rx="1.6" fill="none" stroke="{fg}" stroke-width="1.5"/><line x1="29" y1="44" x2="35" y2="44" stroke="{acc}" stroke-width="1.8" stroke-linecap="round"/><line x1="26.5" y1="33.5" x2="32.5" y2="33.5" stroke="{soft}" stroke-width="1.3" stroke-linecap="round"/>',
        "folder-documents": f'<path d="M 26.5,29.5 L 34,29.5 L 37.5,33 L 37.5,43.5 L 26.5,43.5 Z" fill="none" stroke="{fg}" stroke-width="1.5" stroke-linejoin="round"/><line x1="29" y1="35.5" x2="35" y2="35.5" stroke="{soft}" stroke-width="1.3" stroke-linecap="round"/><line x1="29" y1="39.2" x2="35" y2="39.2" stroke="{soft}" stroke-width="1.3" stroke-linecap="round"/>',
        "folder-downloads": f'<path d="M 32,30 L 32,39.5 M 28,35.8 L 32,40 L 36,35.8 M 25.5,43 L 38.5,43" fill="none" stroke="{fg}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/><circle cx="32" cy="30" r="1.1" fill="{acc}"/>',
        "folder-music": f'<path d="M 29,41 L 29,31.5 L 37.5,29.8 L 37.5,39.2" fill="none" stroke="{fg}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/><circle cx="27.2" cy="41.5" r="2.2" fill="{acc}"/><circle cx="35.7" cy="39.8" r="2.2" fill="{acc}"/>',
        "folder-pictures": f'<rect x="24.2" y="30.5" width="15.6" height="12" rx="1.6" fill="none" stroke="{fg}" stroke-width="1.5"/><path d="M 25.5,40.5 L 29.8,35.8 L 33.2,39.2 L 35.8,36.8 L 38.8,40.5" fill="none" stroke="{soft}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="35.5" cy="33.8" r="1.4" fill="{acc}"/>',
        "folder-videos": f'<rect x="24" y="30.5" width="16" height="12" rx="1.6" fill="none" stroke="{fg}" stroke-width="1.5"/><polygon points="30.2,33.6 30.2,39.4 35.6,36.5" fill="{acc}"/>',
        "folder-templates": f'<path d="M 26,42.5 L 38,42.5 L 38,30.5 Z" fill="none" stroke="{fg}" stroke-width="1.5" stroke-linejoin="round"/><path d="M 30.5,39.5 L 35,39.5 L 35,35 Z" fill="{acc}"/>',
        "folder-publicshare": f'<circle cx="36" cy="32.5" r="2" fill="{acc}"/><circle cx="27.5" cy="36.5" r="2" fill="{fg}"/><circle cx="36" cy="40.5" r="2" fill="{acc}"/><path d="M 29.3,35.6 L 34.2,33.3 M 29.3,37.4 L 34.2,39.7" stroke="{fg}" stroke-width="1.4"/>',
        "folder-development": f'<path d="M 28.5,33 L 24.8,36.5 L 28.5,40 M 35.5,33 L 39.2,36.5 L 35.5,40 M 33.2,31.8 L 30.8,41.2" fill="none" stroke="{fg}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>',
        "folder-network": f'<circle cx="32" cy="36.5" r="6.5" fill="none" stroke="{fg}" stroke-width="1.4"/><ellipse cx="32" cy="36.5" rx="2.8" ry="6.5" fill="none" stroke="{soft}" stroke-width="1.2"/><line x1="25.5" y1="36.5" x2="38.5" y2="36.5" stroke="{soft}" stroke-width="1.2"/>',
        "folder-recent": f'<circle cx="32" cy="36.5" r="6.2" fill="none" stroke="{fg}" stroke-width="1.5"/><path d="M 32,33 L 32,36.8 L 34.8,38.4" fill="none" stroke="{acc}" stroke-width="1.6" stroke-linecap="round"/>',
        "folder-locked": f'<rect x="27.2" y="35.5" width="9.6" height="7.5" rx="1.2" fill="none" stroke="{fg}" stroke-width="1.5"/><path d="M 29.2,35.5 L 29.2,33.2 A 2.8,2.8 0 0 1 34.8,33.2 L 34.8,35.5" fill="none" stroke="{acc}" stroke-width="1.5"/>',
        "folder-favorites": f'<polygon points="32,30.2 33.9,34.1 38.2,34.7 35.1,37.7 35.8,42 32,40 28.2,42 28.9,37.7 25.8,34.7 30.1,34.1" fill="{acc}" stroke="{fg}" stroke-width="0.9" stroke-linejoin="round"/>',
    }
    aliases = {
        "folder": ["inode-directory", "folder-grey", "folder-red"], "folder-home": ["user-home"],
        "folder-desktop": ["user-desktop"], "folder-downloads": ["folder-download"],
        "folder-publicshare": ["folder-public"], "folder-development": ["folder-git", "folder-script", "folder-scripts", "folder-projects"],
        "folder-network": ["folder-remote", "network-workgroup"], "folder-recent": ["folder-open-recent"],
        "folder-locked": ["folder-root"], "folder-favorites": ["folder-bookmark", "folder-important", "user-bookmarks"],
    }
    for nm, gl in glyphs.items():
        txt = f_svg(gl)
        _write_text(os.path.join(out_dir, f"places/scalable/{nm}.svg"), txt)
        for al in aliases.get(nm, []):
            _write_text(os.path.join(out_dir, f"places/scalable/{al}.svg"), txt)

    trash = f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="16" y="16" width="32" height="40" rx="4" fill="#13090d" stroke="{acc}" stroke-width="1.4"/><path d="M 12,16 L 52,16 M 24,11 L 40,11" stroke="{fg}" stroke-width="2" stroke-linecap="round"/><line x1="25" y1="24" x2="25" y2="48" stroke="{soft}" stroke-opacity="0.6" stroke-width="1.8" stroke-linecap="round"/><line x1="32" y1="24" x2="32" y2="48" stroke="{soft}" stroke-opacity="0.6" stroke-width="1.8" stroke-linecap="round"/><line x1="39" y1="24" x2="39" y2="48" stroke="{soft}" stroke-opacity="0.6" stroke-width="1.8" stroke-linecap="round"/></svg>\n'
    _write_text(os.path.join(out_dir, "places/scalable/user-trash.svg"), trash)
    _write_text(os.path.join(out_dir, "places/scalable/user-trash-full.svg"), trash.replace("</svg>", f'<circle cx="44" cy="20" r="4.5" fill="{acc}" stroke="{fg}" stroke-width="1.2"/></svg>'))
    _write_text(os.path.join(out_dir, "places/scalable/computer.svg"), f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="7" y="11" width="50" height="35" rx="4" fill="#11080c" stroke="{acc}" stroke-width="1.5"/><rect x="11" y="15" width="42" height="27" rx="2" fill="#080406"/><circle cx="32" cy="28.5" r="8.5" fill="none" stroke="{acc}" stroke-width="1.6"/><circle cx="32" cy="28.5" r="3" fill="{fg}"/><path d="M 24,46 L 22,52 L 42,52 L 40,46" fill="#231018" stroke="{acc}" stroke-width="1.2"/><line x1="18" y1="53" x2="46" y2="53" stroke="{fg}" stroke-width="2" stroke-linecap="round"/></svg>\n')
    _write_text(os.path.join(out_dir, "places/scalable/drive-harddisk.svg"), f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect x="13" y="8" width="38" height="48" rx="4.5" fill="#13090d" stroke="{acc}" stroke-width="1.4"/><circle cx="32" cy="27" r="11" fill="none" stroke="{soft}" stroke-opacity="0.7" stroke-width="1.5"/><circle cx="32" cy="27" r="3.2" fill="{fg}"/><rect x="19" y="45" width="26" height="4" rx="2" fill="#1e0f15"/><rect x="19" y="45" width="16" height="4" rx="2" fill="{acc}"/></svg>\n')

    s16 = {
        "folder": f'<path class="ColorScheme-Text" fill="currentColor" d="M 2,3 C 1.4,3 1,3.4 1,4 L 1,12 C 1,12.6 1.4,13 2,13 L 14,13 C 14.6,13 15,12.6 15,12 L 15,5 C 15,4.4 14.6,4 14,4 L 8,4 L 6.5,3 Z M 2,5 L 14,5 L 14,12 L 2,12 Z"/><rect class="ColorScheme-Highlight" fill="{acc}" x="2" y="4.2" width="5" height="0.9"/>',
        "user-home": '<path class="ColorScheme-Text" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" d="M 2,8 L 8,2.5 L 14,8 M 3.5,7 L 3.5,13.5 L 6.5,13.5 L 6.5,9.5 L 9.5,9.5 L 9.5,13.5 L 12.5,13.5 L 12.5,7"/>',
        "user-desktop": f'<rect class="ColorScheme-Text" x="1.5" y="2.5" width="13" height="9.5" rx="1.2" fill="none" stroke="currentColor" stroke-width="1.3"/><line x1="5" y1="14" x2="11" y2="14" stroke="{acc}" stroke-width="1.6" stroke-linecap="round"/>',
        "folder-documents": f'<path class="ColorScheme-Text" fill="none" stroke="currentColor" stroke-width="1.3" d="M 3.5,2 L 10,2 L 12.5,4.5 L 12.5,14 L 3.5,14 Z"/><line x1="5.5" y1="7.5" x2="10.5" y2="7.5" stroke="{acc}" stroke-width="1.2"/><line x1="5.5" y1="10.5" x2="10.5" y2="10.5" stroke="{acc}" stroke-width="1.2"/>',
        "folder-downloads": f'<path class="ColorScheme-Text" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" d="M 8,2.5 L 8,10.5 M 4.8,7.5 L 8,10.8 L 11.2,7.5"/><line x1="3" y1="13.5" x2="13" y2="13.5" stroke="{acc}" stroke-width="1.6" stroke-linecap="round"/>',
        "folder-music": f'<path class="ColorScheme-Text" fill="none" stroke="currentColor" stroke-width="1.4" d="M 5.5,11.5 L 5.5,3.5 L 12.5,2.2 L 12.5,10"/><circle cx="4.2" cy="12" r="1.8" fill="{acc}"/><circle cx="11.2" cy="10.5" r="1.8" fill="{acc}"/>',
        "folder-pictures": f'<rect class="ColorScheme-Text" x="2" y="2.5" width="12" height="11" rx="1.2" fill="none" stroke="currentColor" stroke-width="1.3"/><path d="M 3.2,11.5 L 6.5,8 L 9,10.5 L 11,8.8 L 13,11.5" fill="none" stroke="{acc}" stroke-width="1.3"/><circle cx="11" cy="5.5" r="1.1" fill="{acc}"/>',
        "folder-videos": f'<rect class="ColorScheme-Text" x="2" y="2.5" width="12" height="11" rx="1.2" fill="none" stroke="currentColor" stroke-width="1.3"/><polygon points="6.5,5.5 6.5,10.5 11,8" fill="{acc}"/>',
        "user-trash": f'<path class="ColorScheme-Text" fill="none" stroke="currentColor" stroke-width="1.3" d="M 3.5,4 L 12.5,4 L 11.8,14 L 4.2,14 Z M 2,4 L 14,4 M 6,2 L 10,2"/><line x1="6.8" y1="6.8" x2="6.8" y2="11.5" stroke="{acc}" stroke-width="1.2"/><line x1="9.2" y1="6.8" x2="9.2" y2="11.5" stroke="{acc}" stroke-width="1.2"/>',
        "folder-network": f'<circle class="ColorScheme-Text" cx="8" cy="8" r="5.5" fill="none" stroke="currentColor" stroke-width="1.3"/><ellipse cx="8" cy="8" rx="2.3" ry="5.5" fill="none" stroke="{acc}" stroke-width="1.1"/><line x1="2.5" y1="8" x2="13.5" y2="8" stroke="{acc}" stroke-width="1.1"/>',
    }
    for nm, inner in s16.items():
        t16 = f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16"><defs><style id="current-color-scheme" type="text/css">.ColorScheme-Text{{color:{fg};}}.ColorScheme-Highlight{{color:{acc};}}</style></defs>{inner}</svg>\n'
        _write_text(os.path.join(out_dir, f"places/16/{nm}.svg"), t16)
        extra = {"folder": "inode-directory", "folder-downloads": "folder-download", "user-home": "folder-home", "user-desktop": "folder-desktop"}.get(nm)
        if extra:
            _write_text(os.path.join(out_dir, f"places/16/{extra}.svg"), t16)

    b64 = base64.b64encode(open(logo_path, "rb").read()).decode("ascii")
    start_svg = f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64" viewBox="0 0 64 64"><image x="2" y="2" width="60" height="60" preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{b64}"/></svg>\n'
    for sn in ["start-here", "start-here-kde", "start-here-kubuntu", "distributor-logo", "distributor-logo-kubuntu"]:
        _write_text(os.path.join(out_dir, f"apps/scalable/{sn}.svg"), start_svg)


def _generate_qr_svg(url: str, fg_hex: str, out_svg: str) -> None:
    subprocess.run(["qrencode", "-t", "SVG", "-m", "1", "-l", "M", "--foreground=" + fg_hex.lstrip("#"), "--background=00000000", "-o", out_svg, url], check=True)


def build_sddm(cfg: dict, root: str, regen_qr: bool = False) -> None:
    sddm_dir = os.path.join(root, "Crimson-Nexus-SDDM")
    ident, col, s = cfg["identity"], cfg["colors"], cfg["sddm"]
    owner_logo_src = _resolve_asset(root, cfg["assets"]["owner_logo"])
    owner_logo_dst = os.path.join(sddm_dir, "assets", os.path.basename(owner_logo_src))
    if os.path.abspath(owner_logo_src) != os.path.abspath(owner_logo_dst):
        shutil.copy2(owner_logo_src, owner_logo_dst)

    qr_rel = cfg["assets"]["qr_svg"]
    qr_src = _resolve_asset(root, qr_rel)
    qr_dst = os.path.join(sddm_dir, "assets", os.path.basename(qr_src))
    if regen_qr and shutil.which("qrencode"):
        qr_dst = os.path.join(sddm_dir, "assets", "custom-qr.svg")
        _generate_qr_svg(ident["qr_url"], col["text_primary"], qr_dst)
    elif os.path.abspath(qr_src) != os.path.abspath(qr_dst) and os.path.isfile(qr_src):
        shutil.copy2(qr_src, qr_dst)

    qr_conf = f"assets/{os.path.basename(qr_dst)}"
    logo_conf = f"assets/{os.path.basename(owner_logo_dst)}"

    def b(v: bool) -> str:
        return "true" if v else "false"

    _write_text(os.path.join(sddm_dir, "theme.conf"), (
        f"[General]\n"
        f"OwnerName={ident['owner_name']}\n"
        f"OwnerTitle={ident['owner_title']}\n"
        f"WebsiteUrl={ident['website_url']}\n"
        f"OwnerLogo={logo_conf}\n"
        f"QrImage={qr_conf}\n"
        f"ShowOwnerBadge={b(ident['show_owner_badge'])}\n"
        f"ShowQR={b(ident['show_qr'])}\n"
        f"ShowTelemetryStrip={b(s['show_telemetry_strip'])}\n"
        f"ShowOrbitRings={b(s['show_orbit_rings'])}\n"
        f"ShowScanlines={b(s['show_scanlines'])}\n"
        f"Clock24Hour={b(s['clock_24h'])}\n"
        f"EnableEffects={b(s['enable_effects'])}\n"
        f"IdleClockSeconds={int(s['idle_clock_seconds'])}\n"
        f"ScreenSaverSeconds={int(s['screensaver_seconds'])}\n"
        f"IdleHintText={s['idle_hint_text']}\n"
        f"AwaitingText={s['awaiting_text']}\n"
        f"AccentColor={col['accent']}\n"
        f"AccentSecondary={col['accent_soft']}\n"
    ))


def build_wallpaper(cfg: dict, root: str) -> None:
    xml_path = os.path.join(root, "Crimson-Nexus-Wallpaper", "contents", "config", "main.xml")
    w = cfg["wallpaper"]
    c = cfg["colors"]
    custom_logo = w.get("custom_logo_path", "").strip()
    logo_style = 3 if custom_logo else int(w.get("logo_style", 0))
    updates = {
        "osBrandOverride": w["os_brand_override"],
        "customLogoPath": custom_logo,
        "logoStyle": str(logo_style),
        "showCoreAura": "true" if w.get("show_core_aura", True) else "false",
        "leftMarginPx": str(int(w["left_margin_px"])),
        "rightMarginPx": str(int(w["right_margin_px"])),
        "centerSlot": str(int(w.get("center_slot", 0))),
        "wing1Slot": str(int(w.get("wing1_slot", 0))),
        "wing2Slot": str(int(w.get("wing2_slot", 1))),
        "clockSlot": str(int(w.get("clock_slot", 0))),
        "ring1Metric": str(int(w.get("ring1_metric", 0))),
        "ring2Metric": str(int(w.get("ring2_metric", 1))),
        "ring3Metric": str(int(w.get("ring3_metric", 2))),
        "cpuCoreBarsCount": str(int(w.get("cpu_core_bars_count", 8))),
        "accentColor": c["accent"],
        "textPrimaryColor": c["text_primary"],
        "textSecondaryColor": c["text_secondary"],
    }
    raw = open(xml_path, encoding="utf-8").read()
    for key, val in updates.items():
        esc = val.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        raw = re.sub(rf'(<entry\s+name="{key}"[^>]*><default>).*?(</default></entry>)', rf'\g<1>{esc}\g<2>', raw)
    _write_text(xml_path, raw)


def _find_font(bold: bool = False) -> ImageFont.ImageFont:
    candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationMono-Bold.ttf" if bold else "/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf",
    ]
    for p in candidates:
        if os.path.isfile(p):
            return ImageFont.truetype(p, 13 if bold else 11)
    return ImageFont.load_default()


def build_boot_splash(cfg: dict, root: str, rebuild_images: bool = False) -> None:
    bdir = os.path.join(root, "Crimson-Nexus-Boot-Splash")
    ident, col, bs = cfg["identity"], cfg["colors"], cfg["boot_splash"]
    owner_logo = _resolve_asset(root, cfg["assets"]["owner_logo"])
    emblem_src = _resolve_asset(root, cfg["assets"]["center_emblem"])

    def b(v: bool) -> str:
        return "true" if v else "false"

    _write_text(os.path.join(bdir, "boot-splash.conf"), (
        f"[BootSplash]\nOwnerName={ident['owner_name']}\nOwnerTitle={ident['owner_title']}\n"
        f"WebsiteUrl={ident['website_url']}\nFooterText={ident['footer_text']}\n"
        f"OwnerLogo={cfg['assets']['owner_logo']}\nCenterEmblem={cfg['assets']['center_emblem']}\n"
        f"ShowOwnerBadge={b(bs['show_owner_badge'])}\nShowQR={b(ident['show_qr'])}\n"
        f"ShowFooter={b(bs['show_footer'])}\nShowScanline={b(bs['show_scanline'])}\n"
        f"ShowProgressBar={b(bs['show_progress_bar'])}\nAccentColor={col['accent']}\nAccentSecondary={col['accent_soft']}\n"
    ))

    script_path = os.path.join(bdir, "Crimson-Nexus-Boot-Splash.script")
    script_txt = open(script_path, encoding="utf-8").read()
    for name, flag in [
        ("SHOW_OWNER_BADGE", 1 if bs["show_owner_badge"] else 0),
        ("SHOW_FOOTER", 1 if bs["show_footer"] else 0),
        ("SHOW_SCANLINE", 1 if bs["show_scanline"] else 0),
        ("SHOW_PROGRESS_BAR", 1 if bs["show_progress_bar"] else 0),
    ]:
        script_txt = re.sub(rf"^{name}\s*=\s*\d+;", f"{name} = {flag};", script_txt, flags=re.MULTILINE)
    _write_text(script_path, script_txt)

    if not rebuild_images:
        return

    acc_rgb = _rgb_tuple(col["accent"])
    soft_rgb = _rgb_tuple(col["accent_soft"])
    fg_rgb = _rgb_tuple(col["text_primary"])
    sec_rgb = _rgb_tuple(col["text_secondary"])

    # Update emblem.png preserving 260x246 center frame
    emb = Image.open(emblem_src).convert("RGBA")
    emb.thumbnail((250, 240), Image.Resampling.LANCZOS)
    emb_canvas = Image.new("RGBA", (260, 246), (0, 0, 0, 0))
    emb_canvas.alpha_composite(emb, ((260 - emb.width) // 2, (246 - emb.height) // 2))
    emb_canvas.save(os.path.join(bdir, "emblem.png"))

    # Rebuild hud-topleft.png (376x94)
    tl = Image.new("RGBA", (376, 94), (0, 0, 0, 0))
    dr = ImageDraw.Draw(tl)
    ol = Image.open(owner_logo).convert("RGBA")
    ol.thumbnail((42, 42), Image.Resampling.LANCZOS)
    tl.alpha_composite(ol, (2, (94 - ol.height) // 2))

    f_bold = _find_font(True)
    f_reg = _find_font(False)
    tx = 56
    dr.text((tx, 21), ident["owner_name"], font=f_bold, fill=fg_rgb + (255,))
    dr.text((tx, 41), ident["owner_title"], font=f_reg, fill=sec_rgb + (255,))
    dr.text((tx, 58), ident["website_url"], font=f_reg, fill=soft_rgb + (255,))

    if ident["show_qr"] and shutil.which("qrencode"):
        dr.line([(260, 24), (260, 68)], fill=(65, 28, 36, 220), width=1)
        qx, qy, qs = 276, 1, 92
        dr.rectangle([qx, qy, qx + qs, qy + qs], fill=(14, 7, 10, 245))
        with tempfile.NamedTemporaryFile(suffix=".png") as tf:
            subprocess.run(["qrencode", "-t", "PNG", "-s", "3", "-m", "1", "-l", "M", "--foreground=" + col["text_primary"].lstrip("#"), "--background=0e070a", "-o", tf.name, ident["qr_url"]], check=True)
            qr_im = Image.open(tf.name).convert("RGBA").resize((84, 84), Image.Resampling.NEAREST)
            tl.alpha_composite(qr_im, (qx + 4, qy + 4))
        for cx0, cy0, dx, dy in [(qx, qy, 1, 1), (qx + qs, qy, -1, 1), (qx, qy + qs, 1, -1), (qx + qs, qy + qs, -1, -1)]:
            dr.line([(cx0, cy0), (cx0 + dx * 8, cy0)], fill=acc_rgb + (255,), width=2)
            dr.line([(cx0, cy0), (cx0, cy0 + dy * 8)], fill=acc_rgb + (255,), width=2)
    tl.save(os.path.join(bdir, "hud-topleft.png"))

    # Rebuild hud-footer.png (340x24)
    ft = Image.new("RGBA", (340, 24), (0, 0, 0, 0))
    fdr = ImageDraw.Draw(ft)
    bb = fdr.textbbox((0, 0), ident["footer_text"], font=f_reg)
    tw = bb[2] - bb[0]
    fdr.text(((340 - tw) // 2, 5), ident["footer_text"], font=f_reg, fill=sec_rgb + (210,))
    ft.save(os.path.join(bdir, "hud-footer.png"))


def build_global(cfg: dict, root: str) -> None:
    gdir = os.path.join(root, "Crimson-Nexus-Global")
    c, d = cfg["colors"], cfg["desktop"]
    emblem_src = _resolve_asset(root, cfg["assets"]["center_emblem"])
    splash_img = os.path.join(gdir, "contents", "splash", "images", "m-logo-kde-crimson.png")
    os.makedirs(os.path.dirname(splash_img), exist_ok=True)
    shutil.copy2(emblem_src, splash_img)

    def b(v: bool) -> str:
        return "true" if v else "false"

    _write_text(os.path.join(gdir, "contents", "splash", "SplashConfig.qml"), (
        f"import QtQuick\n\nQtObject {{\n"
        f'    property string titleText: "{d["splash_title"]}"\n'
        f'    property string logoSource: "images/m-logo-kde-crimson.png"\n'
        f'    property color backgroundColor: "#050305"\n'
        f'    property color accentColor: "{c["accent"]}"\n'
        f'    property color accentSecondary: "{c["accent_soft"]}"\n'
        f'    property color textColor: "{c["text_secondary"]}"\n'
        f'    property bool showGrid: {b(d["splash_show_grid"])}\n'
        f'    property bool showOrbitRings: {b(d["splash_show_orbit_rings"])}\n'
        f'    property bool showProgressBar: {b(d["splash_show_progress_bar"])}\n'
        f'    property int logoSize: {int(d["splash_logo_size"])}\n'
        f"}}\n"
    ))
    _write_text(os.path.join(gdir, "contents", "defaults"), (
        f"[kdeglobals][KDE]\nwidgetStyle=Breeze\n\n"
        f"[kdeglobals][General]\nColorScheme=CrimsonNexus\n\n"
        f"[kdeglobals][Icons]\nTheme=Crimson-Nexus-Icons\n\n"
        f"[plasmarc][Theme]\nname=Crimson-Nexus\n\n"
        f"[Wallpaper]\ndefaultWallpaperTheme=Crimson-Nexus-Wallpaper\n\n"
        f"[kcminputrc][Mouse]\ncursorTheme=Crimson-Nexus-Cursors\n\n"
        f"[kwinrc][WindowSwitcher]\nLayoutName=org.kde.breeze.desktop\n\n"
        f"[kwinrc][DesktopSwitcher]\nLayoutName=org.kde.breeze.desktop\n\n"
        f"[kwinrc][org.kde.kdecoration2]\nlibrary=org.kde.kwin.aurorae.v2\n"
        f"theme=__aurorae__svg__Crimson-Nexus-Aurorae\n"
        f"ButtonsOnLeft={d['aurorae_left_buttons']}\nButtonsOnRight={d['aurorae_right_buttons']}\n\n"
        f"[KSplash]\nTheme=Crimson-Nexus-Global\n"
    ))

    # Refresh previews cleanly
    app = QGuiApplication.instance() or QGuiApplication([])
    out_prev = os.path.join(gdir, "contents", "previews")
    os.makedirs(out_prev, exist_ok=True)
    acc_rgba = _rgb_tuple(c["accent"])
    soft_rgba = _rgb_tuple(c["accent_soft"])

    W, H = 1280, 720
    bg = Image.new("RGBA", (W, H), (5, 3, 5, 255))
    draw = ImageDraw.Draw(bg)
    for x in range(0, W, 48):
        draw.line([(x, 0), (x, H)], fill=acc_rgba + (18,), width=1)
    for y in range(0, H, 48):
        draw.line([(0, y), (W, y)], fill=acc_rgba + (18,), width=1)

    cx, cy = 640, 340
    for r, col in [(170, acc_rgba + (70,)), (150, soft_rgba + (120,)), (132, acc_rgba + (160,))]:
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=col, width=2)
    logo = Image.open(emblem_src).convert("RGBA").resize((190, 190), Image.Resampling.LANCZOS)
    bg.alpha_composite(logo, (cx - 95, cy - 95))

    # Floating Top Bar (Kickoff, Global Menu, Clock, System Tray)
    tb_w, tb_h = 590, 32
    tb_x, tb_y = (W - tb_w) // 2, 12
    draw.rounded_rectangle([tb_x - 3, tb_y - 2, tb_x + tb_w + 3, tb_y + tb_h + 5], radius=12, fill=(0, 0, 0, 110))
    draw.rounded_rectangle([tb_x, tb_y, tb_x + tb_w, tb_y + tb_h], radius=10, fill=(14, 9, 12, 236), outline=acc_rgba + (155,), width=1)
    bg.alpha_composite(logo.resize((20, 20), Image.Resampling.LANCZOS), (tb_x + 12, tb_y + 6))
    f_bar = _find_font(False)
    draw.text((tb_x + 56, tb_y + 9), "File   Edit   View", font=f_bar, fill=_rgb_tuple(c["text_secondary"]) + (220,))
    draw.text((tb_x + 266, tb_y + 9), "05:50 AM", font=f_bar, fill=_rgb_tuple(c["text_primary"]) + (248,))
    for ti in range(4):
        tx = tb_x + tb_w - 76 + ti * 16
        draw.ellipse([tx, tb_y + 12, tx + 7, tb_y + 19], fill=acc_rgba + (210,) if ti % 2 == 0 else soft_rgba + (190,))

    # Active Window
    wx, wy, ww, wh = 260, 126, 760, 446
    draw.rounded_rectangle([wx - 4, wy - 4, wx + ww + 4, wy + wh + 6], radius=14, fill=(0, 0, 0, 120))
    draw.rounded_rectangle([wx, wy, wx + ww, wy + wh], radius=10, fill=(14, 9, 12, 248), outline=acc_rgba + (210,), width=2)
    draw.rounded_rectangle([wx + 165, wy + 44, wx + ww - 8, wy + wh - 8], radius=6, fill=(11, 7, 9, 255))
    draw.ellipse([wx + 16, wy + 13, wx + 28, wy + 25], fill=acc_rgba + (255,))
    draw.ellipse([wx + 36, wy + 13, wx + 48, wy + 25], fill=(244, 238, 240, 255))
    draw.ellipse([wx + 56, wy + 13, wx + 68, wy + 25], fill=(122, 86, 97, 255))
    draw.rounded_rectangle([wx + 12, wy + 54, wx + 152, wy + 80], radius=5, fill=_rgb_tuple(c["selection_bg"]) + (220,))
    draw.rounded_rectangle([wx + ww - 16, wy + 68, wx + ww - 12, wy + 204], radius=2, fill=acc_rgba + (190,))

    icons_dir = os.path.join(root, "Crimson-Nexus-Icons", "places", "scalable")
    for idx, fn in enumerate(["folder-home.svg", "folder-desktop.svg", "folder-documents.svg", "folder-downloads.svg", "folder-pictures.svg", "folder-development.svg"]):
        qim = QImage(os.path.join(icons_dir, fn))
        with tempfile.NamedTemporaryFile(suffix=".png") as tf:
            qim.save(tf.name)
            fim = Image.open(tf.name).convert("RGBA").resize((68, 68), Image.Resampling.LANCZOS)
            bg.alpha_composite(fim, (wx + 225 + (idx % 3) * 165, wy + 96 + (idx // 3) * 136))

    cfile = os.path.join(root, "Crimson-Nexus-Cursors", "cursors", "default")
    if os.path.isfile(cfile):
        cdata = open(cfile, "rb").read()
        _, chdr, _, cntoc = struct.unpack_from("<4sIII", cdata, 0)
        for i in range(cntoc):
            t, _, pos = struct.unpack_from("<III", cdata, chdr + i * 12)
            if t == 0xfffd0002:
                _, _, _, _, cw, ch, _, _, _ = struct.unpack_from("<9I", cdata, pos)
                if cw == 48:
                    cim = Image.frombytes("RGBA", (cw, ch), cdata[pos + 36:pos + 36 + cw * ch * 4], "raw", "BGRA")
                    bg.alpha_composite(cim, (wx + 465, wy + 178))
                    break

    # Centered Floating Bottom Dock
    dk_w, dk_h = 264, 52
    dk_x, dk_y = (W - dk_w) // 2, H - dk_h - 12
    draw.rounded_rectangle([dk_x - 4, dk_y - 3, dk_x + dk_w + 4, dk_y + dk_h + 6], radius=16, fill=(0, 0, 0, 120))
    draw.rounded_rectangle([dk_x, dk_y, dk_x + dk_w, dk_y + dk_h], radius=14, fill=(14, 9, 12, 238), outline=acc_rgba + (165,), width=1)
    for di, fn in enumerate(["folder-development.svg", "folder-home.svg", "folder-network.svg", "computer.svg"]):
        qim = QImage(os.path.join(icons_dir, fn))
        with tempfile.NamedTemporaryFile(suffix=".png") as tf:
            qim.save(tf.name)
            fim = Image.open(tf.name).convert("RGBA").resize((32, 32), Image.Resampling.LANCZOS)
            ix = dk_x + 28 + di * 58
            bg.alpha_composite(fim, (ix, dk_y + 10))
            if di == 1:
                draw.line([(ix + 6, dk_y + dk_h - 4), (ix + 26, dk_y + dk_h - 4)], fill=acc_rgba + (245,), width=2)

    bg.convert("RGB").save(os.path.join(out_prev, "fullscreenpreview.jpg"), "JPEG", quality=92)
    bg.resize((400, 225), Image.Resampling.LANCZOS).save(os.path.join(out_prev, "preview.png"), "PNG")
