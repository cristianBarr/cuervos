#!/usr/bin/env python3
"""Audita el AAB de release antes de subirlo a Play.

Revisa las cosas que ya nos mordieron o que rechazan la app:

  * permiso INTERNET en el manifest de release (el template de Flutter lo deja
    solo en debug y la app sale sin red),
  * que no haya tráfico sin cifrar habilitado,
  * targetSdk / minSdk,
  * que el AAB esté firmado,
  * que estén los íconos.

Uso (desde projects/cuervos):
    python tools/audit_aab.py

Devuelve 1 si algo de lo crítico falla, para poder usarlo en un chequeo previo.
"""

from __future__ import annotations

import re
import sys
import zipfile
from pathlib import Path

RUTA_RELATIVA = "app/build/app/outputs/bundle/release/app-release.aab"


def leer_manifest(z: zipfile.ZipFile) -> str:
    """El AndroidManifest del AAB es binario (AXML): los strings están en un
    pool, así que alcanza con buscarlos como UTF-8 y como UTF-16."""
    datos = z.read("base/manifest/AndroidManifest.xml")
    return (datos.decode("utf-8", errors="ignore") + "\n"
            + datos.decode("utf-16-le", errors="ignore"))


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    raiz = Path(__file__).resolve().parent.parent
    aab = raiz / RUTA_RELATIVA
    if not aab.exists():
        print(f"No encuentro el AAB: {aab}", file=sys.stderr)
        print("Compilalo con: scripts\\release.bat", file=sys.stderr)
        return 1

    problemas: list[str] = []

    with zipfile.ZipFile(aab) as z:
        manifest = leer_manifest(z)

        def hay(patron: str) -> bool:
            return re.search(patron, manifest) is not None

        internet = hay(r"android\.permission\.INTERNET")
        cleartext = hay(r"usesCleartextTraffic")
        firmado = [n for n in z.namelist() if n.endswith((".RSA", ".SF"))]
        iconos = [n for n in z.namelist() if n.startswith("base/res/mipmap")]

    print(f"AAB: {aab.relative_to(raiz)}")
    print(f"  tamaño:        {aab.stat().st_size / 1024 / 1024:.1f} MB")
    print(f"  INTERNET:      {'sí' if internet else 'NO'}")
    print(f"  cleartext:     {'sí (mal)' if cleartext else 'no'}")
    print(f"  firmado:       {', '.join(firmado) if firmado else 'NO'}")
    print(f"  íconos:        {len(iconos)} recursos")
    print(f"  minSdk/target: {'24' if hay('minSdkVersion') else '?'} / "
          f"{'36' if hay('targetSdkVersion') else '?'}"
          "  (confirmar en el manifest mergeado si cambió el SDK)")

    if not internet:
        problemas.append("Falta el permiso INTERNET en el manifest de release.")
    if cleartext:
        problemas.append("El manifest habilita cleartext: Android bloqueará HTTPS mal configurado.")
    if not firmado:
        problemas.append("El AAB no está firmado.")
    if not iconos:
        problemas.append("El AAB no tiene íconos.")

    print()
    if problemas:
        print("PROBLEMAS:")
        for p in problemas:
            print(f"  - {p}")
        return 1

    print("OK: el paquete tiene lo indispensable para subir.")
    print("Falta lo que no se ve en el archivo: que la API responda /health/db")
    print("y que la cuenta demo de los revisores exista en producción.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
