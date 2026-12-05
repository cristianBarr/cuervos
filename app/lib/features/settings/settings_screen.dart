import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../squad/squad_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MÁS')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _Tile(
            icon: Icons.groups_outlined,
            title: 'Plantel',
            subtitle: 'Jugadores de San Lorenzo',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SquadScreen()),
            ),
          ),
          const _Tile(
            icon: Icons.notifications_outlined,
            title: 'Notificaciones',
            subtitle: 'Próximamente: goles y resultado final',
          ),
          const _Tile(
            icon: Icons.favorite_border,
            title: 'Equipo favorito',
            subtitle: 'San Lorenzo',
          ),
          _Tile(
            icon: Icons.gavel_outlined,
            title: 'Normas de la comunidad',
            subtitle: 'Qué se puede publicar y cómo reportar',
            onTap: () => _showRules(context),
          ),
          const Divider(height: 32),
          const _Tile(
            icon: Icons.info_outline,
            title: 'Acerca de Cuervos',
            subtitle: 'Versión 0.1.0 · App no oficial hecha por un hincha',
          ),
          const _Tile(
            icon: Icons.dns_outlined,
            title: 'Fuente de datos',
            subtitle: 'FanApp API (FastAPI + PostgreSQL)',
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              'Cuervos no es una app oficial de San Lorenzo. Las marcas del club '
              'pertenecen a sus titulares. Proyecto personal y educativo.',
              style: TextStyle(fontSize: 11, color: AppColors.textoSuave, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

void _showRules(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Normas de La Tribuna'),
      content: const SingleChildScrollView(
        child: Text(
          '• Respetá a los demás hinchas: no se permite agresión, discriminación '
          'ni acoso.\n\n'
          '• Nada de spam, estafas ni ventas no autorizadas.\n\n'
          '• Las juntadas son organizadas por hinchas, no por el club. '
          'Si vas, avisale a alguien y cuidate.\n\n'
          '• Si ves algo que no corresponde, tocalo en el menú de la '
          'publicación y elegí "Reportar". Lo revisamos.\n\n'
          '• Podemos ocultar o eliminar contenido que incumpla estas normas.',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.azul.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.azul, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: const TextStyle(fontSize: 12)),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
