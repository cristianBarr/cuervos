import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/community_repository.dart';
import '../../data/session.dart';
import '../../models/community_models.dart';
import '../auth/login_screen.dart';
import 'community_screen.dart';

/// Lista de salas de debate de la comunidad.
class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final _repo = CommunityRepository();
  List<CommunityRoom>? _rooms;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rooms = await _repo.rooms();
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _createRoom() async {
    if (!Session.instance.isLoggedIn) {
      final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (ok != true) return;
    }
    if (!mounted) return;

    final result = await showDialog<_RoomDraft>(
      context: context,
      builder: (_) => const _CreateRoomDialog(),
    );
    if (result == null) return;

    try {
      await _repo.createRoom(
        name: result.name,
        description: result.description,
        category: result.category,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SALAS')),
      body: _body(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRoom,
        backgroundColor: AppColors.grana,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Crear sala'),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('No pudimos cargar las salas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(_error!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    final rooms = _rooms ?? const <CommunityRoom>[];
    if (rooms.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Todavía no hay salas. Creá la primera: “Post partido”, “Los mejores 11”, “Elecciones”…',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        itemCount: rooms.length,
        itemBuilder: (context, index) => _RoomCard(
          room: rooms[index],
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RoomDetailScreen(room: rooms[index]),
              ),
            );
            _load();
          },
        ),
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.onTap});

  final CommunityRoom room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.azul.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.forum_outlined, color: AppColors.azul),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(room.name, style: Theme.of(context).textTheme.titleMedium),
                  if (room.description != null)
                    Text(
                      room.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 2),
                  Text(
                    '${room.category} · ${room.postsCount} mensajes',
                    style: const TextStyle(fontSize: 11, color: AppColors.textoSuave),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textoSuave),
          ],
        ),
      ),
    );
  }
}

class RoomDetailScreen extends StatefulWidget {
  const RoomDetailScreen({super.key, required this.room});

  final CommunityRoom room;

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  final _repo = CommunityRepository();
  List<CommunityPost>? _posts;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _repo.list(roomId: widget.room.id);
      if (!mounted) return;
      setState(() {
        _posts = page.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _like(CommunityPost post) async {
    if (!Session.instance.isLoggedIn) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    try {
      final result = await _repo.toggleLike(post.id);
      if (!mounted) return;
      setState(() {
        final list = _posts;
        if (list == null) return;
        final index = list.indexWhere((p) => p.id == post.id);
        if (index >= 0) {
          list[index] = post.copyWith(
            likesCount: result['likes_count'] as int? ?? post.likesCount,
            likedByMe: result['liked'] as bool? ?? !post.likedByMe,
          );
        }
      });
    } catch (_) {}
  }

  Future<void> _write() async {
    if (!Session.instance.isLoggedIn) {
      final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (ok != true) return;
    }
    if (!mounted) return;

    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Escribir en ${widget.room.name}'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText: '¿Qué querés decir?',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.length < 2) return;
              Navigator.pop(context, value);
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (text == null) return;

    try {
      await _repo.create(body: text, roomId: widget.room.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room.name.toUpperCase(),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _body(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _write,
        backgroundColor: AppColors.grana,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Escribir'),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    final posts = _posts ?? const <CommunityPost>[];
    if (posts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Nadie escribió todavía en esta sala. Arrancá vos.'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        itemCount: posts.length,
        itemBuilder: (context, index) => CommunityPostCard(
          post: posts[index],
          onLike: () => _like(posts[index]),
          onAttend: () {},
          onReport: () {},
        ),
      ),
    );
  }
}

class _RoomDraft {
  const _RoomDraft({
    required this.name,
    required this.category,
    this.description,
  });

  final String name;
  final String category;
  final String? description;
}

class _CreateRoomDialog extends StatefulWidget {
  const _CreateRoomDialog();

  @override
  State<_CreateRoomDialog> createState() => _CreateRoomDialogState();
}

class _CreateRoomDialogState extends State<_CreateRoomDialog> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _category = 'general';

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva sala'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre de la sala',
                hintText: 'Ej: Post partido vs River',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General')),
                DropdownMenuItem(value: 'partidos', child: Text('Partidos')),
                DropdownMenuItem(value: 'fichajes', child: Text('Fichajes')),
                DropdownMenuItem(value: 'torneos', child: Text('Torneos')),
                DropdownMenuItem(value: 'plantel', child: Text('Plantel')),
                DropdownMenuItem(value: 'elecciones', child: Text('Elecciones')),
              ],
              onChanged: (v) => setState(() => _category = v ?? 'general'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.length < 3) return;
            Navigator.pop(
              context,
              _RoomDraft(
                name: name,
                category: _category,
                description: _description.text.trim(),
              ),
            );
          },
          child: const Text('Crear'),
        ),
      ],
    );
  }
}
