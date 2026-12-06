#!/usr/bin/env python3
"""Dibuja el cuervo de Cuervos: silueta con las alas desplegadas.

Historia corta
--------------
La primera versión era un SVG hecho a mano con cuatro formas sueltas (círculo,
elipse, triángulo, trapecio): salía un pajarito. La segunda fue un contorno de
20 puntos pensado a mano: mejor, pero todavía un ave posada y bastante tiesa.

Esta versión toma la **forma** de un cuervo real en pose de aterrizaje (alas
desplegadas, cola abierta, patas adelante), que es la imagen que se asocia a los
cuervos de San Lorenzo. El contorno se trazó una vez desde una referencia, se
simplificó a ~66 puntos y quedó como dato en:

    assets/branding/cuervo-contorno.json

Así el dibujo es reproducible y editable: se cambian puntos del JSON o se
reemplaza el archivo por otro contorno y se regenera todo.

> Nota legal: el contorno es una silueta simplificada inspirada en una
> ilustración de referencia, no una copia del archivo original. Para publicar
> conviene que un diseñador lo redibuje sobre esta base.

Salidas:
    assets/branding/cuervo-icon.svg       vectorial (path Bézier), editable
    assets/branding/cuervo-icon-1024.png  fuente de tools/generate_icons.py

Uso (desde projects/cuervos):
    python tools/generate_crow.py
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

# --- Identidad -------------------------------------------------------------
NAVY = (0, 36, 63)        # #00243F cuerpo del cuervo (azul oscuro)
GRANA = (212, 11, 30)     # #D40B1E ojo, rojo grana de San Lorenzo
BLANCO = (255, 255, 255)  # versión de una sola tinta para fondos oscuros

# Posición del ojo, en coordenadas del contorno. Va dentro de la cabeza,
# apenas atrás y arriba de la base del pico (medido sobre la silueta: a esa
# altura la cabeza va de y=539 a y=612).
OJO = (808, 570)
OJO_R = 13

TAMANO = 1024
SUPER = 4                 # supersample: se dibuja a 4x y se reduce

# Margen del contorno dentro del lienzo (760 de 1024) y centrado. Deja aire
# alrededor para que el ícono no quede pegado al borde.
CONTENIDO = 760


# --- Contorno --------------------------------------------------------------

def cargar_contorno(ruta: Path) -> list[tuple[float, float]]:
    """Lee los puntos del contorno (lista de pares [x, y])."""
    datos = json.loads(ruta.read_text(encoding="utf-8"))
    return [(float(x), float(y)) for x, y in datos]


def catmull_rom_puntos(puntos: list[tuple[float, float]],
                       muestras: int = 12) -> list[tuple[float, float]]:
    """Suaviza el contorno (Catmull-Rom) para que no se vean los segmentos."""
    n = len(puntos)
    salida: list[tuple[float, float]] = []
    for i in range(n):
        p0, p1 = puntos[(i - 1) % n], puntos[i]
        p2, p3 = puntos[(i + 1) % n], puntos[(i + 2) % n]
        for s in range(muestras):
            t = s / muestras
            t2, t3 = t * t, t * t * t
            x = 0.5 * (2 * p1[0] + (-p0[0] + p2[0]) * t
                       + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2
                       + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * (2 * p1[1] + (-p0[1] + p2[1]) * t
                       + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2
                       + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            salida.append((x, y))
    return salida


def catmull_rom_a_bezier(puntos: list[tuple[float, float]]) -> str:
    """El mismo contorno como `path` SVG con curvas cúbicas (editable)."""
    n = len(puntos)
    d = [f"M {puntos[0][0]:.1f},{puntos[0][1]:.1f}"]
    for i in range(n):
        p0, p1 = puntos[(i - 1) % n], puntos[i]
        p2, p3 = puntos[(i + 1) % n], puntos[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d.append(f"C {c1[0]:.1f},{c1[1]:.1f} {c2[0]:.1f},{c2[1]:.1f} "
                 f"{p2[0]:.1f},{p2[1]:.1f}")
    d.append("Z")
    return " ".join(d)


# --- Salidas ---------------------------------------------------------------

def color_hex(c: tuple[int, int, int]) -> str:
    return "#{:02X}{:02X}{:02X}".format(*c)


def escribir_svg(destino: Path, puntos: list[tuple[float, float]]) -> None:
    caminos = catmull_rom_a_bezier(puntos)
    lineas = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
        'viewBox="0 0 1024 1024">',
        "  <!-- Generado por tools/generate_crow.py a partir de",
        "       assets/branding/cuervo-contorno.json. Editable. -->",
        f'  <path fill="{color_hex(NAVY)}" d="{caminos}"/>',
        f'  <circle cx="{OJO[0]}" cy="{OJO[1]}" r="{OJO_R}" '
        f'fill="{color_hex(GRANA)}"/>',
        "</svg>",
        "",
    ]
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text("\n".join(lineas), encoding="utf-8")


def normalizar(puntos: list[tuple[float, float]]) -> list[tuple[float, float]]:
    """Centra el contorno en 1024 y lo escala para que ocupe CONTENIDO px."""
    xs = [p[0] for p in puntos]
    ys = [p[1] for p in puntos]
    minx, maxx, miny, maxy = min(xs), max(xs), min(ys), max(ys)
    escala = CONTENIDO / max(maxx - minx, maxy - miny)
    dx = (TAMANO - (maxx - minx) * escala) / 2 - minx * escala
    dy = (TAMANO - (maxy - miny) * escala) / 2 - miny * escala
    return [(x * escala + dx, y * escala + dy) for (x, y) in puntos]


def dibujar(puntos: list[tuple[float, float]], tamano: int,
            color: tuple[int, int, int] = NAVY,
            ojo: tuple[int, int, int] = GRANA) -> Image.Image:
    """Rasteriza el cuervo sobre RGBA transparente (sin anillo).

    Fondo transparente a propósito: el color de atrás lo pone la capa de fondo
    del ícono adaptativo (blanco) y, en la web o en la ficha, el que corresponda.

    `color` permite sacar la versión blanca que usa la app en la barra azul,
    donde el navy no se vería.
    """
    sup = tamano * SUPER
    lienzo = Image.new("RGBA", (sup, sup), (0, 0, 0, 0))
    d = ImageDraw.Draw(lienzo)
    escala = tamano / TAMANO

    suaves = catmull_rom_puntos(normalizar(puntos))
    d.polygon([(x * escala * SUPER, y * escala * SUPER) for (x, y) in suaves],
              fill=color + (255,))

    ox, oy = OJO
    ro = OJO_R * escala * SUPER
    d.ellipse([ox * escala * SUPER - ro, oy * escala * SUPER - ro,
               ox * escala * SUPER + ro, oy * escala * SUPER + ro],
              fill=ojo + (255,))

    return lienzo.resize((tamano, tamano), Image.LANCZOS)


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    raiz = Path(__file__).resolve().parent.parent
    branding = raiz / "assets" / "branding"
    fuente = branding / "cuervo-contorno.json"
    if not fuente.exists():
        print(f"No encuentro el contorno: {fuente}", file=sys.stderr)
        return 1

    puntos = cargar_contorno(fuente)
    escribir_svg(branding / "cuervo-icon.svg", normalizar(puntos))
    print(f"  {(branding / 'cuervo-icon.svg').relative_to(raiz)}")

    for tamano in (1024, 512, 192, 48):
        img = dibujar(puntos, tamano)
        destino = branding / f"cuervo-icon-{tamano}.png"
        img.save(destino, "PNG", optimize=True)
        print(f"  {destino.relative_to(raiz)}  ({tamano}px)")

    # Versión blanca de una sola tinta: es la que va en la barra azul de la app
    # (el navy se perdería contra el fondo) y en cualquier superficie oscura.
    blanco = dibujar(puntos, 256, color=BLANCO, ojo=BLANCO)
    destino = branding / "cuervo-blanco-256.png"
    blanco.save(destino, "PNG", optimize=True)
    print(f"  {destino.relative_to(raiz)}  (256px, blanco)")

    # Copia DENTRO de la app. Flutter no puede bundlear archivos de afuera del
    # proyecto, y el proyecto es app/. Se genera acá para que las dos copias
    # salgan siempre del mismo contorno y no se desincronicen.
    copia = raiz / "app" / "assets" / "branding" / "cuervo-blanco-256.png"
    copia.parent.mkdir(parents=True, exist_ok=True)
    blanco.save(copia, "PNG", optimize=True)
    print(f"  {copia.relative_to(raiz)}  (copia para la app)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
