#!/usr/bin/env python3
"""Dibuja el escudo de Cuervos: anillo azul + cuervo.

Por qué este script existe
--------------------------
El escudo antes era un SVG escrito a mano con cuatro formas sueltas (círculo,
elipse, triángulo y un trapecio). Las uniones se veían como un pajarito: pico
fino, cuerpo redondo y cola gruesa a la misma altura del lomo.

Acá la silueta se define como UN contorno (una lista de puntos) que se suaviza
con Catmull-Rom. Eso permite ajustar la postura tocando un par de números, y
garantiza que no queden costuras entre las formas.

Salidas (las dos, siempre juntas para que no se desincronicen):
    assets/branding/cuervo-icon.svg       vectorial, editable en Inkscape
    assets/branding/cuervo-icon-1024.png  fuente que usa tools/generate_icons.py

Uso (desde projects/cuervos):
    python tools/generate_crow.py

El SVG se escribe con curvas Bézier reales (no un polígono de 400 puntos), así
que se puede seguir editando a mano.
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw

# --- Identidad -------------------------------------------------------------
AZUL = (0, 50, 90)        # #00325A anillo
CUERVO = (0, 36, 63)      # #00243F azul oscuro del cuervo (más profundo que el
                          # anillo: si fuera el mismo azul, a 48 px se pierde)
ROJO = (212, 11, 30)      # #D40B1E ojo, rojo grana
NEGRO = (10, 15, 20)      # se conserva por compatibilidad de nombres
BLANCO = (255, 255, 255)

TAMANO = 1024
R_ANILLO = 512
R_INTERNO = 438
SUPER = 4                 # supersample para antialias

# Proporción del círculo interior respecto del total. La usa también
# generate_icons.py para recortar la capa monocroma (que ya no puede
# distinguir el anillo del cuervo por color, porque los dos son azules).
R_INTERNO_RATIO = R_INTERNO / TAMANO

# --- Geometría del cuervo --------------------------------------------------
# Contorno único, en sentido horario, empezando por la corona. Silueta posada,
# como el cuervo de la remera: hombro encorvado, ala plegada con la punta
# marcada y cola hacia abajo.
CUERPO = [
    (400, 288),   # corona
    (486, 300),   # nuca
    (528, 352),   # cuello
    (566, 404),   # hombro encorvado
    (616, 456),   # lomo
    (664, 512),   # espalda
    (690, 580),   # borde del ala
    (666, 642),   # punta del ala (hacia abajo)
    (702, 664),   # reentrada bajo el ala
    (700, 678),   # raíz de cola
    (802, 730),   # cola, arriba
    (846, 762),   # punta de cola
    (806, 790),   # cola, abajo
    (700, 752),   # raíz de cola, abajo
    (636, 726),   # muslo
    (556, 706),   # panza
    (466, 664),   # pecho bajo
    (420, 590),   # pecho
    (398, 500),   # garganta
    (352, 424),   # mandíbula
    (354, 350),   # frente: la cabeza baja casi vertical, para que el pico se
                  # apoye sobre ella en vez de quedar pegado como un parche
]

# El pico va aparte y como triángulo: así la punta queda filosa de verdad y no
# la redondea el suavizado del contorno. La base arranca BIEN ADENTRO de la
# cabeza (x=420), así no queda ninguna costura visible.
PICO = [(420, 300), (128, 392), (128, 412), (424, 398)]

OJO = (378, 348)
OJO_R = 18

# Patas: del cuerpo hacia abajo, debajo del centro del cuerpo.
PATAS = [
    (512, 700, 500, 842),
    (582, 690, 596, 842),
]
PATA_ANCHO = 15


# --- Curvas ----------------------------------------------------------------

def catmull_rom_puntos(puntos: list[tuple[float, float]],
                       muestras: int = 22) -> list[tuple[float, float]]:
    """Muestrea un lazo cerrado suavizado con Catmull-Rom."""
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
    """Convierte el contorno en un `path` SVG con curvas cúbicas.

    Catmull-Rom y Bézier representan la misma curva; con esto el SVG queda
    editable (19 nodos con manijas) en vez de un polígono de cientos de puntos.
    """
    n = len(puntos)
    d = [f"M {puntos[0][0]:.1f},{puntos[0][1]:.1f}"]
    for i in range(n):
        p0, p1 = puntos[(i - 1) % n], puntos[i]
        p2, p3 = puntos[(i + 1) % n], puntos[(i + 2) % n]
        # Tangentes de Catmull-Rom (escaladas 1/3 como en la conversión clásica)
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d.append(
            f"C {c1[0]:.1f},{c1[1]:.1f} {c2[0]:.1f},{c2[1]:.1f} "
            f"{p2[0]:.1f},{p2[1]:.1f}"
        )
    d.append("Z")
    return " ".join(d)


# --- Salidas ---------------------------------------------------------------

def color_hex(c: tuple[int, int, int]) -> str:
    return "#{:02X}{:02X}{:02X}".format(*c)


def escribir_svg(destino: Path) -> None:
    caminos = catmull_rom_a_bezier(CUERPO)
    lineas = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
        'viewBox="0 0 1024 1024">',
        "  <!-- Generado por tools/generate_crow.py. Editable a mano: el cuervo",
        "       es un solo path con 19 nodos. -->",
        f'  <circle cx="512" cy="512" r="{R_ANILLO}" fill="{color_hex(AZUL)}"/>',
        f'  <circle cx="512" cy="512" r="{R_INTERNO}" fill="{color_hex(BLANCO)}"/>',
        f'  <path fill="{color_hex(CUERVO)}" d="{caminos}"/>',
        "  <polygon fill=\"{}\" points=\"{}\"/>".format(
            color_hex(CUERVO), " ".join(f"{x},{y}" for (x, y) in PICO)),
        f'  <circle cx="{OJO[0]}" cy="{OJO[1]}" r="{OJO_R}" fill="{color_hex(ROJO)}"/>',
        f'  <g stroke="{color_hex(CUERVO)}" stroke-width="{PATA_ANCHO}" stroke-linecap="round">',
    ]
    for (x1, y1, x2, y2) in PATAS:
        lineas.append(f'    <line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"/>')
    lineas += ["  </g>", "</svg>", ""]
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text("\n".join(lineas), encoding="utf-8")


def dibujar(tamano: int) -> Image.Image:
    """Rasteriza el escudo con antialias (dibuja a 4x y reduce).

    Se dibuja sobre RGBA transparente: las esquinas de afuera del anillo tienen
    que quedar transparentes. Si el PNG saliera opaco, cualquier composición
    posterior (el gráfico de Play, por ejemplo) arrastraría un cuadrado blanco.
    """
    sup = tamano * SUPER
    lienzo = Image.new("RGBA", (sup, sup), (0, 0, 0, 0))
    d = ImageDraw.Draw(lienzo)

    d.ellipse([0, 0, sup - 1, sup - 1], fill=AZUL + (255,))
    escala = tamano / 1024
    cx = cy = 512 * escala * SUPER
    r = R_INTERNO * escala * SUPER
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=BLANCO + (255,))

    puntos = [(x * escala * SUPER, y * escala * SUPER)
              for (x, y) in catmull_rom_puntos(CUERPO)]
    d.polygon(puntos, fill=CUERVO + (255,))

    d.polygon([(x * escala * SUPER, y * escala * SUPER) for (x, y) in PICO],
              fill=CUERVO + (255,))

    ox, oy = OJO
    ro = OJO_R * escala * SUPER
    d.ellipse([ox * escala * SUPER - ro, oy * escala * SUPER - ro,
               ox * escala * SUPER + ro, oy * escala * SUPER + ro],
              fill=ROJO + (255,))

    for (x1, y1, x2, y2) in PATAS:
        d.line([x1 * escala * SUPER, y1 * escala * SUPER,
                x2 * escala * SUPER, y2 * escala * SUPER],
               fill=CUERVO + (255,), width=max(1, round(PATA_ANCHO * escala * SUPER)))

    return lienzo.resize((tamano, tamano), Image.LANCZOS)


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    raiz = Path(__file__).resolve().parent.parent
    branding = raiz / "assets" / "branding"

    escribir_svg(branding / "cuervo-icon.svg")
    print(f"  {(branding / 'cuervo-icon.svg').relative_to(raiz)}")

    for tamano in (1024, 512, 192, 48):
        img = dibujar(tamano)
        destino = branding / f"cuervo-icon-{tamano}.png"
        img.save(destino, "PNG", optimize=True)
        print(f"  {destino.relative_to(raiz)}  ({tamano}px)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
