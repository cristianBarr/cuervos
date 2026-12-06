#!/usr/bin/env python3
"""Genera los assets que pide Google Play y que no salen de la app.

La app ya tiene sus íconos (tools/generate_icons.py) y su escudo
(tools/generate_crow.py). Play además pide, en la ficha de la tienda:

  * Ícono de la ficha: 512x512, PNG, opaco.
  * Gráfico destacado (feature graphic): 1024x500, sin transparencia.

Tipografía: Roboto Condensed Bold para el nombre (condensada, deportiva) y
Roboto para el resto. Es la familia que la app usa por defecto en Android, así
que la ficha y la app se ven de la misma familia. Las fuentes están en
assets/fonts con su licencia (Apache 2.0).

Uso (desde projects/cuervos):
    python tools/generate_store_assets.py
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

# --- Identidad -------------------------------------------------------------
AZUL = (0, 50, 90)        # #00325A
GRANA = (212, 11, 30)     # #D40B1E
BLANCO = (255, 255, 255)
GRIS = (198, 210, 220)

FEATURE_SIZE = (1024, 500)
PLAY_ICON_SIZE = 512


def cargar_fuente(raiz: Path, archivo: str, tamano: int) -> ImageFont.FreeTypeFont:
    """Carga una fuente de assets/fonts. Si falta, avisa y usa la de Pillow."""
    ruta = raiz / "assets" / "fonts" / archivo
    if ruta.exists():
        return ImageFont.truetype(str(ruta), tamano)
    print(f"Aviso: falta {ruta}, uso la fuente de Pillow.", file=sys.stderr)
    return ImageFont.load_default(tamano)


def escribir_con_tracking(dibujo: ImageDraw.ImageDraw, xy: tuple[int, int],
                          texto: str, fuente: ImageFont.FreeTypeFont,
                          relleno: tuple[int, int, int], tracking: int = 0) -> int:
    """Escribe texto con espaciado extra entre letras (tracking).

    Pillow no tiene letter-spacing, así que se dibuja letra por letra. Devuelve
    el ancho total, para poder alinear lo que venga abajo.
    """
    x, y = xy
    for i, letra in enumerate(texto):
        if letra != " ":
            dibujo.text((x, y), letra, font=fuente, fill=relleno)
        avance = fuente.getbbox(letra)[2] - fuente.getbbox(letra)[0] if letra != " " else 0
        x += avance + tracking
        if i == len(texto) - 1:
            x -= tracking
    return x - xy[0]


def recortar_a_contenido(img: Image.Image) -> Image.Image:
    """Recorta el margen transparente del PNG para aprovechar el espacio."""
    caja = img.getchannel("A").getbbox()
    return img.crop(caja) if caja else img


def build_feature_graphic(raiz: Path, escudo: Image.Image) -> Image.Image:
    """Gráfico destacado 1024x500.

    Sobre el fondo azul el cuervo va en BLANCO: el navy del ícono se perdería
    contra el azul. Se usa el alfa de la silueta como máscara para pintarlo.
    """
    ancho, alto = FEATURE_SIZE
    img = Image.new("RGB", FEATURE_SIZE, AZUL)
    dibujo = ImageDraw.Draw(img)

    # Franja grana al pie: el acento de la paleta sin recargar el fondo.
    franja = 12
    dibujo.rectangle((0, alto - franja, ancho, alto), fill=GRANA)

    # Cuervo blanco a la izquierda.
    con = recortar_a_contenido(escudo)
    alto_cuervo = 300
    ancho_cuervo = round(con.width / con.height * alto_cuervo)
    silueta = con.resize((ancho_cuervo, alto_cuervo), Image.LANCZOS)
    x_cuervo = 64
    y_cuervo = (alto - franja - alto_cuervo) // 2
    blanco = Image.new("RGB", silueta.size, BLANCO)
    img.paste(blanco, (x_cuervo, y_cuervo), silueta)

    # Bloque de texto.
    x_texto = x_cuervo + ancho_cuervo + 52
    fuente_titulo = cargar_fuente(raiz, "RobotoCondensed-Bold.ttf", 118)
    fuente_club = cargar_fuente(raiz, "Roboto-Medium.ttf", 33)
    fuente_tag = cargar_fuente(raiz, "Roboto-Medium.ttf", 25)

    # Nominar: condensado, con tracking negativo (apretado, como un escudo).
    y = 96
    escribir_con_tracking(dibujo, (x_texto, y), "CUERVOS", fuente_titulo,
                          BLANCO, tracking=-3)

    # Regla grana corta, separa el nombre del club.
    y = 224
    dibujo.rectangle((x_texto + 3, y, x_texto + 104, y + 6), fill=GRANA)

    y = 250
    escribir_con_tracking(dibujo, (x_texto, y), "SAN LORENZO", fuente_club,
                          GRANA, tracking=5)

    y = 314
    escribir_con_tracking(dibujo, (x_texto, y), "PARTIDOS · TABLA · NOTICIAS",
                          fuente_tag, GRIS, tracking=1.5)
    y += 36
    escribir_con_tracking(dibujo, (x_texto, y), "LA TRIBUNA · JUNTADAS",
                          fuente_tag, GRIS, tracking=1.5)

    return img


def build_play_icon(escudo: Image.Image) -> Image.Image:
    """Ícono de la ficha: 512x512, cuervo sobre blanco, opaco (sin alpha)."""
    fondo = Image.new("RGB", (PLAY_ICON_SIZE, PLAY_ICON_SIZE), BLANCO)
    con = recortar_a_contenido(escudo)
    objetivo = round(PLAY_ICON_SIZE * 0.92)
    ancho = round(con.width / con.height * objetivo)
    silueta = con.resize((ancho, objetivo), Image.LANCZOS)
    fondo.paste(silueta, ((PLAY_ICON_SIZE - ancho) // 2,
                          (PLAY_ICON_SIZE - objetivo) // 2), silueta)
    return fondo


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    raiz = Path(__file__).resolve().parent.parent
    fuente = raiz / "assets" / "branding" / "cuervo-icon-1024.png"
    if not fuente.exists():
        print(f"No encuentro el escudo: {fuente}", file=sys.stderr)
        return 1

    escudo = Image.open(fuente).convert("RGBA")
    salida = raiz / "store"
    salida.mkdir(parents=True, exist_ok=True)

    feature = build_feature_graphic(raiz, escudo)
    ruta_feature = salida / "feature-graphic-1024x500.png"
    feature.save(ruta_feature, "PNG", optimize=True)
    print(f"  {ruta_feature.relative_to(raiz)}  ({feature.size[0]}x{feature.size[1]})")

    icono = build_play_icon(escudo)
    ruta_icono = salida / "play-icon-512.png"
    icono.save(ruta_icono, "PNG", optimize=True)
    print(f"  {ruta_icono.relative_to(raiz)}  ({icono.size[0]}x{icono.size[1]})")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
