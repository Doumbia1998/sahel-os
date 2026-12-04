#!/usr/bin/env python3
"""Génère les images de Sahel OS (logo, fond d'écran, écran de démarrage).

Usage : python3 artwork/generate.py
Besoin : Pillow (paquet Debian « python3-pil »).
Les images produites sont copiées dans config/includes.chroot/.
Modifiez les couleurs ci-dessous pour changer l'identité visuelle.
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
INC = ROOT / "config" / "includes.chroot"

# Palette « Sahel » : ciel du soir, soleil et dunes de sable
NUIT = (15, 23, 42)
INDIGO = (30, 27, 75)
TERRE = (124, 45, 18)
ORANGE = (249, 115, 22)
SOLEIL = (253, 230, 138)
SABLE = (245, 158, 11)
SABLE_FONCE = (180, 83, 9)


def degrade_vertical(w, h, couleurs):
    """Dégradé vertical passant par plusieurs couleurs (de haut en bas)."""
    img = Image.new("RGB", (1, h))
    n = len(couleurs) - 1
    for y in range(h):
        t = y / max(h - 1, 1) * n
        i = min(int(t), n - 1)
        f = t - i
        c1, c2 = couleurs[i], couleurs[i + 1]
        img.putpixel((0, y), tuple(int(a + (b - a) * f) for a, b in zip(c1, c2)))
    return img.resize((w, h))


def dune(draw, w, h, base, amplitude, phase, couleur, periode=1.0):
    """Dessine une dune : une vague douce qui remplit le bas de l'image."""
    pts = []
    for i in range(0, 201):
        x = w * i / 200
        y = base - amplitude * math.sin(math.pi * (i / 200) * periode + phase)
        pts.append((x, y))
    pts += [(w, h), (0, h)]
    draw.polygon(pts, fill=couleur)


def dessiner_scene(img, soleil_rayon, soleil_y, dunes_y):
    """Soleil couchant au-dessus de deux dunes."""
    w, h = img.size
    d = ImageDraw.Draw(img)
    cx = w / 2
    d.ellipse([cx - soleil_rayon, soleil_y - soleil_rayon, cx + soleil_rayon, soleil_y + soleil_rayon], fill=SOLEIL)
    dune(d, w, h, dunes_y, h * 0.07, 0.3, SABLE, periode=1.2)
    dune(d, w, h, dunes_y + h * 0.12, h * 0.06, 2.2, SABLE_FONCE, periode=1.0)


def logo(taille):
    f = 4  # sur-échantillonnage pour des bords lisses
    S = taille * f
    fond = degrade_vertical(S, S, [INDIGO, TERRE, ORANGE]).convert("RGBA")
    dessiner_scene(fond, S * 0.2, S * 0.5, S * 0.68)
    masque = Image.new("L", (S, S), 0)
    ImageDraw.Draw(masque).rounded_rectangle([0, 0, S - 1, S - 1], radius=int(S * 0.22), fill=255)
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    img.paste(fond, (0, 0), masque)
    return img.resize((taille, taille), Image.LANCZOS)


def fond_ecran(w, h):
    img = degrade_vertical(w, h, [NUIT, INDIGO, TERRE, ORANGE]).convert("RGBA")
    # Halo du soleil
    halo = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    r = h * 0.35
    ImageDraw.Draw(halo).ellipse([w / 2 - r, h * 0.62 - r, w / 2 + r, h * 0.62 + r], fill=SABLE + (140,))
    halo = halo.filter(ImageFilter.GaussianBlur(h // 10))
    img = Image.alpha_composite(img, halo)
    dessiner_scene(img, h * 0.11, h * 0.62, h * 0.74)
    return img.convert("RGB")


def sauver(img, chemin):
    chemin = INC / chemin
    chemin.parent.mkdir(parents=True, exist_ok=True)
    img.save(chemin, optimize=True)
    print("écrit :", chemin.relative_to(ROOT))


if __name__ == "__main__":
    for t in (16, 22, 24, 32, 48, 64, 128, 256):
        sauver(logo(t), f"usr/share/icons/hicolor/{t}x{t}/apps/sahel-os.png")
    sauver(logo(256), "usr/share/pixmaps/sahel-os.png")
    sauver(logo(256), "usr/share/sahel-os/logo.png")
    # Fond d'écran (format « wallpaper package » de KDE)
    for w, h in ((1920, 1080), (2560, 1440), (3840, 2160)):
        sauver(fond_ecran(w, h), f"usr/share/wallpapers/SahelOS/contents/images/{w}x{h}.png")
    sauver(fond_ecran(400, 225), "usr/share/wallpapers/SahelOS/contents/screenshot.png")
    # Écran de démarrage Plymouth
    sauver(logo(160), "usr/share/plymouth/themes/sahel-os/logo.png")
    # Installateur Calamares
    sauver(logo(128), "etc/calamares/branding/sahel-os/logo.png")
    sauver(fond_ecran(800, 440), "etc/calamares/branding/sahel-os/welcome.png")
    sauver(fond_ecran(800, 440), "etc/calamares/branding/sahel-os/slide1.png")
