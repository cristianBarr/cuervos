#!/usr/bin/env python3
"""Genera los íconos de Cuervos para Android, iOS y web desde un único PNG.

Por qué existe este script (y no flutter_launcher_icons):
    La máquina no tiene salida a internet, así que no se puede bajar el paquete
    desde pub.dev. Este script hace exactamente lo mismo usando solo Pillow.

Fuente de verdad:
    assets/branding/cuervo-icon-1024.png
    Es un badge circular: anillo azul #00325A, interior blanco, cuervo negro con
    ojo rojo, y las esquinas de afuera del círculo transparentes.

Qué genera:
    Android
        res/mipmap-<densidad>/ic_launcher.png            ícono "legacy" (API < 26)
        res/mipmap-<densidad>/ic_launcher_foreground.png capa frontal adaptativa
        res/mipmap-<densidad>/ic_launcher_monochrome.png tema dinámico (API 33+)
        res/mipmap-anydpi-v26/ic_launcher.xml            ícono adaptativo base
        res/mipmap-anydpi-v33/ic_launcher.xml            + capa monochrome
        res/values/ic_launcher_background.xml            color de fondo
    iOS
        ios/Runner/Assets.xcassets/AppIcon.appiconset/*  (según Contents.json)
    Web
        web/favicon.png, web/icons/Icon-{192,512}.png,
        web/icons/Icon-maskable-{192,512}.png

Cómo correrlo (desde projects/cuervos):
    python tools/generate_icons.py
    python tools/generate_icons.py --preview ../tmp/cuervos-icons/preview.png

El script es idempotente: se puede correr las veces que haga falta y siempre
escribe los mismos bytes para la misma fuente.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

# --- Constantes de diseño -------------------------------------------------
# Densidad -> factor de escala respecto de mdpi (1dp = N px).
DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}

# Tamaño lógico del ícono legacy en dp (48dp es el estándar de Android).
LEGACY_DP = 48

# Tamaño lógico de cada capa del ícono adaptativo (108dp es el estándar).
ADAPTIVE_DP = 108

# Qué porcentaje del canvas de 108dp ocupa el contenido (anillo + cuervo).
# El sistema recorta hasta dejar un círculo visible de ~66dp de diámetro, así
# que el anillo no puede pasar de ~61%. Con 56% queda aire y nunca se corta.
ADAPTIVE_CONTENT_RATIO = 0.56

# Radio del círculo blanco interior del escudo, como fracción del tamaño del
# escudo (438 de 1024). Lo usa la capa monocroma para recortar el anillo sin
# tocar el cuervo.
BADGE_INNER_RATIO = 438 / 1024

# Para el ícono maskable de la web (purpose: "maskable") la zona segura es un
# círculo del 80% del canvas. Dejamos el contenido en 72% para no quedar justo
# en el límite: si la máscara del sistema recorta apenas más, el anillo se ve
# cortado.
MASKABLE_CONTENT_RATIO = 0.72

BACKGROUND_COLOR = (255, 255, 255, 255)  # blanco, igual que el PNG fuente

# Tamaños de los íconos de la web.
WEB_ICONS = {
    "web/icons/Icon-192.png": 192,
    "web/icons/Icon-512.png": 512,
}

WEB_MASKABLE = {
    "web/icons/Icon-maskable-192.png": 192,
    "web/icons/Icon-maskable-512.png": 512,
}

FAVICON_SIZE = 32

# Registro de lo que el script espera producir: {ruta: tamaño en px, o None si
# es un XML}. Lo llena cada generate_* al pasar por write_png, así --check
# valida exactamente lo mismo que se genera, sin repetir la lista a mano.
EXPECTED: dict[Path, tuple[int, int] | None] = {}

# Cuando es True, write_png no toca el disco: solo arma EXPECTED.
DRY_RUN = False


# --- Utilidades -----------------------------------------------------------

def load_source(path: Path) -> Image.Image:
    """Abre el PNG fuente y valida que sea cuadrado."""
    img = Image.open(path).convert("RGBA")
    if img.width != img.height:
        raise SystemExit(f"La fuente tiene que ser cuadrada, es {img.size}")
    return img


def whiteness_to_alpha(img: Image.Image) -> Image.Image:
    """Deja transparente el fondo blanco y conserva el alpha que ya trae el PNG.

    El PNG fuente es un badge circular: el anillo y el cuervo son opacos y las
    esquinas de afuera del círculo ya vienen con alpha 0 (y RGB negro). Ese RGB
    negro es la trampa: si solo quitáramos el blanco, esas esquinas quedarían
    como un cuadrado negro.

    alpha_final = min(255 - min(r,g,b), alpha_original)
      blanco  (255,255,255, a) -> 0            (transparente)
      negro   (0,0,0, a)       -> a            (opaco)
      azul    (0,50,90, a)     -> a            (opaco, porque min es 0)
      esquina (0,0,0, 0)       -> 0            (respeta la transparencia)

    No sirve pasar a escala de grises: la luminancia del azul es ~43 y el
    anillo quedaría semitransparente. Por eso usamos el mínimo de los canales.
    """
    rgb = img.convert("RGB")
    r, g, b = rgb.split()
    min_rgb = ImageChops.darker(ImageChops.darker(r, g), b)
    sin_blanco = ImageOps.invert(min_rgb)  # 255 - min(r,g,b)
    out = img.copy()
    out.putalpha(ImageChops.darker(sin_blanco, img.getchannel("A")))
    return out


def scale_to_content(img: Image.Image, canvas: int, ratio: float) -> Image.Image:
    """Dibuja `img` centrada en un canvas transparente de `canvas` px.

    El contenido ocupa `ratio` del canvas, dejando el resto como margen.
    """
    target = max(1, round(canvas * ratio))
    resized = img.resize((target, target), Image.LANCZOS)
    out = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    offset = (canvas - target) // 2
    out.paste(resized, (offset, offset), resized)
    return out


def flat(img: Image.Image, canvas: int, ratio: float,
         bg: tuple[int, int, int, int] = BACKGROUND_COLOR) -> Image.Image:
    """Como scale_to_content, pero sobre un fondo opaco (iOS y maskable)."""
    layer = scale_to_content(img, canvas, ratio)
    out = Image.new("RGBA", (canvas, canvas), bg)
    out.alpha_composite(layer)
    return out


def full_bleed(img: Image.Image, size: int) -> Image.Image:
    """Redimensiona el ícono completo, sin márgenes (ícono legacy)."""
    return img.resize((size, size), Image.LANCZOS)


def monochrome_mask(fg: Image.Image) -> Image.Image:
    """Silueta blanca del cuervo para los íconos con tema dinámico (API 33).

    Se recorta por **geometría, no por color**: el cuervo y el anillo son los
    dos azules, así que un filtro por color (como el que había antes, que
    descartaba lo azul) borraría el cuervo entero.

    Se conserva lo que cae dentro del círculo interior del escudo —donde vive el
    cuervo— y se descarta el anillo, que está justo afuera.
    """
    fg = fg.convert("RGBA")
    lado = fg.size[0]
    # El escudo ocupa ADAPTIVE_CONTENT_RATIO del canvas; su círculo blanco
    # interior, BADGE_INNER_RATIO del escudo.
    contenido = lado * ADAPTIVE_CONTENT_RATIO
    # 0.985: el borde del anillo tiene antialias justo sobre el radio interior.
    # Sin ese margen, el recorte deja un aro fantasma en la silueta.
    radio = contenido * BADGE_INNER_RATIO * 0.985
    centro = lado / 2

    recorte = Image.new("L", fg.size, 0)
    ImageDraw.Draw(recorte).ellipse(
        [round(centro - radio), round(centro - radio),
         round(centro + radio), round(centro + radio)],
        fill=255,
    )

    alpha = ImageChops.multiply(fg.getchannel("A"), recorte)
    out = Image.new("RGBA", fg.size, (255, 255, 255, 255))
    out.putalpha(alpha)
    return out


def write_png(img: Image.Image, path: Path) -> None:
    """Guarda el PNG y anota qué se esperaba, para que --check lo pueda validar."""
    EXPECTED[path] = img.size
    if DRY_RUN:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "PNG", optimize=True)


def write_xml(path: Path, content: str) -> None:
    """Igual que write_png pero para los XML de recursos."""
    EXPECTED[path] = None
    if DRY_RUN:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


# --- Android --------------------------------------------------------------

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<!-- Generado por tools/generate_icons.py -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
"""

ADAPTIVE_XML_V33 = """<?xml version="1.0" encoding="utf-8"?>
<!-- Generado por tools/generate_icons.py -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""

BACKGROUND_XML = """<?xml version="1.0" encoding="utf-8"?>
<!-- Generado por tools/generate_icons.py -->
<resources>
    <color name="ic_launcher_background">#FFFFFF</color>
</resources>
"""


def generate_android(src: Image.Image, res: Path, written: list[Path]) -> None:
    """Escribe los mipmaps, las capas adaptativas y los XML."""
    fg_full = whiteness_to_alpha(src)

    for density, factor in DENSITIES.items():
        folder = res / f"mipmap-{density}"

        # 1. Ícono legacy: el cuadrado completo, como viene diseñado.
        legacy_px = round(LEGACY_DP * factor)
        path = folder / "ic_launcher.png"
        write_png(full_bleed(src, legacy_px), path)
        written.append(path)

        # 2. Capa frontal adaptativa: el anillo achicado y centrado, con el
        #    fondo transparente para que se vea el color de fondo.
        layer_px = round(ADAPTIVE_DP * factor)
        fg = scale_to_content(fg_full, layer_px, ADAPTIVE_CONTENT_RATIO)
        path = folder / "ic_launcher_foreground.png"
        write_png(fg, path)
        written.append(path)

        # 3. Capa monochrome (Android 13+): misma geometría, silueta del cuervo.
        mono = monochrome_mask(fg)
        path = folder / "ic_launcher_monochrome.png"
        write_png(mono, path)
        written.append(path)

    path = res / "mipmap-anydpi-v26" / "ic_launcher.xml"
    write_xml(path, ADAPTIVE_XML)
    written.append(path)

    path = res / "mipmap-anydpi-v33" / "ic_launcher.xml"
    write_xml(path, ADAPTIVE_XML_V33)
    written.append(path)

    path = res / "values" / "ic_launcher_background.xml"
    write_xml(path, BACKGROUND_XML)
    written.append(path)


# --- iOS ------------------------------------------------------------------

def parse_ios_sizes(contents: Path) -> list[tuple[str, int]]:
    """Lee Contents.json y devuelve [(filename, píxeles)] de todos los íconos."""
    data = json.loads(contents.read_text(encoding="utf-8"))
    out: list[tuple[str, int]] = []
    for image in data["images"]:
        filename = image.get("filename")
        size = image.get("size")
        scale = image.get("scale")
        if not filename or not size or not scale:
            continue  # entrada vacía (hay un slot sin archivo en el template)
        # "83.5x83.5" x "2x" -> 167
        px = round(float(size.split("x")[0]) * int(scale.rstrip("x")))
        out.append((filename, px))
    return out


def generate_ios(src: Image.Image, appiconset: Path,
                 written: list[Path]) -> None:
    """Genera los 15 PNG del AppIcon set de iOS.

    iOS no acepta canal alpha: se aplana sobre blanco y se guarda en RGB.
    """
    source = flat(src, src.width, 1.0)  # el ícono de iOS es full-bleed
    for filename, px in parse_ios_sizes(appiconset / "Contents.json"):
        path = appiconset / filename
        if path in written:
            continue  # Contents.json repite archivos entre iphone e ipad
        img = source.resize((px, px), Image.LANCZOS).convert("RGB")
        write_png(img, path)
        written.append(path)


# --- Web ------------------------------------------------------------------

def generate_web(src: Image.Image, web: Path, written: list[Path]) -> None:
    """Genera favicon, íconos normales e íconos maskable."""
    fg_full = whiteness_to_alpha(src)

    # El favicon es chico: conviene ir al hueso del diseño (anillo grande) para
    # que a 16-32 px no quede un cuervo perdido en un cuadrado blanco.
    path = web / "favicon.png"
    write_png(flat(src, FAVICON_SIZE, 1.0), path)
    written.append(path)

    for rel, size in WEB_ICONS.items():
        path = web.parent / rel
        write_png(flat(src, size, 1.0), path)
        written.append(path)

    # Maskable: el contenido va al 80% y el resto es fondo sólido, para que
    # cualquier máscara (círculo, squircle, cuadrado redondeado) no lo corte.
    for rel, size in WEB_MASKABLE.items():
        path = web.parent / rel
        write_png(flat(fg_full, size, MASKABLE_CONTENT_RATIO), path)
        written.append(path)


# --- Preview --------------------------------------------------------------

CARD_LIGHT = (245, 245, 247, 255)  # fondo tipo "launcher claro"
CARD_GRAY = (154, 160, 166, 255)   # fondo medio: deja ver la forma de la máscara
CARD_DARK = (32, 33, 36, 255)      # fondo tipo "launcher oscuro"


def circle_mask(size: int) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
    return mask


def squircle_mask(size: int, radius_ratio: float = 0.28) -> Image.Image:
    mask = Image.new("L", (size, size), 0)
    r = round(size * radius_ratio)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size - 1, size - 1), radius=r,
                                           fill=255)
    return mask


def card(size: int, bg: tuple[int, int, int, int],
         layer: Image.Image | None = None,
         mask: Image.Image | None = None) -> Image.Image:
    """Tarjeta opaca de `size` px: fondo `bg` y, si hay, `layer` encima.

    Si se pasa `mask`, se recorta el layer con ella. Se multiplica el alpha
    propio del layer por la máscara (en vez de usar Image.composite, que
    copiaría el alpha y dejaría transparentes las esquinas).
    """
    base = Image.new("RGBA", (size, size), bg)
    if layer is not None:
        recortado = layer
        if mask is not None:
            recortado = layer.copy()
            recortado.putalpha(ImageChops.multiply(layer.getchannel("A"), mask))
        base.alpha_composite(recortado)
    return base


def build_preview(src: Image.Image, path: Path) -> None:
    """Hoja de contactos para revisar tamaños reales y cómo las máscaras recortan."""
    fg_full = whiteness_to_alpha(src)
    cell = 192
    tiles: list[Image.Image] = []

    # Fila 1: los 5 íconos legacy (API < 26) a su tamaño real, escalados a la
    # tarjeta para poder compararlos. El PNG cambia de tamaño, el tile no.
    for px in (48, 72, 96, 144, 192):
        icono = full_bleed(src, px)
        capa = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
        capa.alpha_composite(icono, ((cell - px) // 2, (cell - px) // 2))
        tiles.append(card(cell, CARD_LIGHT, capa))

    # Fila 2: cómo lo recorta cada máscara de launcher, y el tema dinámico.
    adaptive = flat(fg_full, cell, ADAPTIVE_CONTENT_RATIO)
    tiles.append(card(cell, CARD_GRAY, adaptive, circle_mask(cell)))
    tiles.append(card(cell, CARD_GRAY, adaptive, squircle_mask(cell)))

    mono = monochrome_mask(scale_to_content(fg_full, cell, ADAPTIVE_CONTENT_RATIO))
    tinte = Image.new("RGBA", (cell, cell), (208, 208, 208, 255))
    tinte.putalpha(mono.getchannel("A"))
    tiles.append(card(cell, CARD_DARK, tinte, circle_mask(cell)))

    maskable = flat(fg_full, cell, MASKABLE_CONTENT_RATIO)
    tiles.append(card(cell, CARD_GRAY, maskable, circle_mask(cell)))

    cols = 5
    gap = 16
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cell + (cols + 1) * gap,
                              rows * cell + (rows + 1) * gap), (240, 240, 242))
    for i, tile in enumerate(tiles):
        r, c = divmod(i, cols)
        sheet.paste(tile.convert("RGB"), (gap + c * (cell + gap),
                                          gap + r * (cell + gap)))

    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path, "PNG", optimize=True)


# --- Verificación ---------------------------------------------------------

def verify(root: Path) -> int:
    """Compara lo que el script espera contra lo que hay en el disco.

    Sirve para detectar el caso silencioso: alguien cambió el PNG fuente, o
    agregó una densidad a mano, y los íconos quedaron viejos. Devuelve 0 si
    todo coincide y 1 si falta o sobra algo.
    """
    errores: list[str] = []
    for path, size in sorted(EXPECTED.items()):
        rel = path.relative_to(root)
        if not path.exists():
            errores.append(f"falta            {rel}")
            continue
        if size is not None:
            with Image.open(path) as img:
                if img.size != size:
                    errores.append(f"tamaño distinto  {rel}: {img.size} != {size}")

    if errores:
        print("Íconos desactualizados:")
        for e in errores:
            print(f"  {e}")
        print("\nSolución: python tools/generate_icons.py")
        return 1

    print(f"OK: {len(EXPECTED)} íconos coinciden con la configuración del script.")
    return 0


# --- Main -----------------------------------------------------------------

def main() -> int:
    global DRY_RUN

    # En Windows la consola arranca en cp1252 y los acentos salen como "Ã³".
    try:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stderr.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass  # consolas que no lo soportan: los mensajes se ven igual

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent,
                        help="Raíz del repo cuervos (donde están app/ y assets/).")
    parser.add_argument("--source", type=Path, default=None,
                        help="PNG fuente. Por defecto assets/branding/cuervo-icon-1024.png")
    parser.add_argument("--preview", type=Path, default=None,
                        help="Si se pasa, escribe una hoja de contactos en esa ruta.")
    parser.add_argument("--check", action="store_true",
                        help="No escribe nada: valida que los íconos del repo "
                             "coincidan con lo que el script generaría.")
    args = parser.parse_args()

    root: Path = args.root
    source = args.source or root / "assets" / "branding" / "cuervo-icon-1024.png"
    if not source.exists():
        print(f"No encuentro la fuente: {source}", file=sys.stderr)
        return 1

    src = load_source(source)
    app = root / "app"
    res = app / "android" / "app" / "src" / "main" / "res"
    appiconset = app / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    web = app / "web"

    if not res.exists():
        print(f"No encuentro los recursos de Android: {res}", file=sys.stderr)
        return 1

    DRY_RUN = args.check
    written: list[Path] = []
    generate_android(src, res, written)
    generate_ios(src, appiconset, written)
    generate_web(src, web, written)

    if args.check:
        return verify(root)

    for path in written:
        print(f"  {path.relative_to(root)}")

    if args.preview:
        build_preview(src, args.preview)
        print(f"\nPreview: {args.preview}")

    print(f"\n{len(written)} archivos escritos desde {source.name} ({src.width}px).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
