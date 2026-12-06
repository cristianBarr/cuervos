import 'package:flutter/material.dart';

/// Barra superior de la app: título y la marca del cuervo a la derecha.
///
/// Por qué la marca va a la derecha y no a la izquierda:
/// en las pantallas de detalle (noticia, sala, login) la izquierda la ocupa la
/// flecha de volver, y ahí el cuervo quedaría pisado. A la derecha aparece
/// siempre, en todas las pantallas, y no compite con nada.
///
/// Por qué usa una versión blanca del escudo: la barra es #00325A y el cuervo
/// del ícono es #00243F; sin el blanco se perdería contra el fondo.
class CuervosAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CuervosAppBar(this.title, {super.key, this.actions = const []});

  /// Título que se muestra a la izquierda (ej. 'PARTIDOS').
  final String title;

  /// Acciones propias de la pantalla. La marca se agrega siempre al final.
  final List<Widget> actions;

  /// Alto de la barra: el de Material (56). El borde grana del tema se dibuja
  /// encima, no suma altura, así que no hay que tocar este valor.
  static const double alto = kToolbarHeight;

  @override
  Size get preferredSize => const Size.fromHeight(alto);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        ...actions,
        const Padding(
          padding: EdgeInsets.only(left: 6, right: 14),
          child: Center(child: MarcaCuervo()),
        ),
      ],
    );
  }
}

/// El cuervo blanco, solo. Sirve también fuera de la barra.
class MarcaCuervo extends StatelessWidget {
  const MarcaCuervo({super.key, this.alto = 28});

  final double alto;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/branding/cuervo-blanco-256.png',
      height: alto,
      // Etiqueta para lectores de pantalla: es decorativo pero identifica la app.
      semanticLabel: 'Cuervos',
    );
  }
}
