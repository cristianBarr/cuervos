import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/community_repository.dart';
import '../../data/session.dart';
import '../../models/community_models.dart';
import '../../widgets/sponsor_banner.dart';
import '../auth/login_screen.dart';
import 'rooms_screen.dart';
import '../../widgets/cuervos_app_bar.dart';

String planLabel(String? plan) => switch (plan) {
      'fiesta' => 'Fiesta',
      'cine' => 'Cine',
      'futbol' => 'Fútbol',
      'videojuegos' => 'Videojuegos',
      _ => 'Otro plan',
    };

IconData planIcon(String? plan) => switch (plan) {
      'fiesta' => Icons.celebration_outlined,
      'cine' => Icons.movie_outlined,
      'futbol' => Icons.sports_soccer,
      'videojuegos' => Icons.sports_esports_outlined,
      _ => Icons.event_outlined,
    };

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _repo = CommunityRepository();
  final _sponsors = SponsorRepository();

  List<CommunityPost>? _posts;
  Sponsor? _sponsor;
  String? _error;
  bool _loading = true;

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
      final page = await _repo.list();
      final sponsor = await _sponsors.active();
      if (!mounted) return;
      setState(() {
        _posts = page.items;
        _sponsor = sponsor;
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

  Future<bool> _requireLogin() async {
    if (Session.instance.isLoggedIn) return true;
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    if (ok == true && mounted) setState(() {});
    return ok == true;
  }

  Future<void> _like(CommunityPost post) async {
    if (!await _requireLogin()) return;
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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _attend(CommunityPost post) async {
    if (!await _requireLogin()) return;
    try {
      final result = await _repo.toggleAttend(post.id);
      if (!mounted) return;
      setState(() {
        final list = _posts;
        if (list == null) return;
        final index = list.indexWhere((p) => p.id == post.id);
        if (index >= 0) {
          list[index] = post.copyWith(
            attendeesCount:
                result['attendees_count'] as int? ?? post.attendeesCount,
            attending: result['attending'] as bool? ?? !post.attending,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _report(CommunityPost post) async {
    if (!await _requireLogin()) return;
    if (!mounted) return;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reportar publicación'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 300,
          decoration: const InputDecoration(
            hintText: 'Contanos por qué (spam, agresión, etc.)',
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
              final text = controller.text.trim();
              if (text.length < 5) return;
              Navigator.pop(context, text);
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (reason == null) return;
    try {
      await _repo.report(post.id, reason);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gracias. Vamos a revisarlo.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _compose() async {
    if (!await _requireLogin()) return;
    if (!mounted) return;
    final result = await showModalBottomSheet<_ComposeResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _Composer(),
    );
    if (result == null) return;

    try {
      await _repo.create(
        body: result.body,
        kind: result.isJuntada ? 'juntada' : 'general',
        plan: result.isJuntada ? result.plan : null,
        place: result.isJuntada ? result.place : null,
        scheduledAt: result.isJuntada ? result.scheduledAt : null,
        requirements: result.isJuntada ? result.requirements : null,
        contribution: result.isJuntada ? result.contribution : null,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final logged = Session.instance.isLoggedIn;

    return Scaffold(
      appBar: CuervosAppBar(
        'LA TRIBUNA',
        actions: [
          IconButton(
            tooltip: 'Salas de debate',
            icon: const Icon(Icons.forum_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RoomsScreen()),
            ),
          ),
          IconButton(
            tooltip: logged ? 'Mi cuenta' : 'Ingresar',
            icon: Icon(logged ? Icons.account_circle : Icons.login),
            onPressed: () async {
              await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _compose,
        backgroundColor: AppColors.grana,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.campaign),
        label: const Text('Publicar'),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.forum_outlined, size: 48, color: AppColors.textoSuave),
              const SizedBox(height: 12),
              Text('No pudimos cargar La Tribuna',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(_error!, style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    final posts = _posts ?? const <CommunityPost>[];
    if (posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Icon(Icons.forum_outlined, size: 56, color: AppColors.textoSuave),
            SizedBox(height: 12),
            Center(child: Text('Todavía nadie escribió. Arrancá vos.')),
          ],
        ),
      );
    }

    final sponsorIndex = posts.length < 2 ? posts.length : 2;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        itemCount: posts.length + (_sponsor != null ? 1 : 0),
        itemBuilder: (context, index) {
          // Copia local del auspiciante: el campo puede cambiar entre el
          // chequeo y el uso, y con `!` eso explotaba.
          final sponsor = _sponsor;
          if (sponsor != null && index == sponsorIndex) {
            return SponsorBanner(sponsor: sponsor);
          }
          final postIndex =
              (sponsor != null && index > sponsorIndex) ? index - 1 : index;
          if (postIndex >= posts.length) return const SizedBox.shrink();
          final post = posts[postIndex];
          return CommunityPostCard(
            post: post,
            onLike: () => _like(post),
            onAttend: () => _attend(post),
            onReport: () => _report(post),
          );
        },
      ),
    );
  }
}

class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onAttend,
    required this.onReport,
  });

  final CommunityPost post;
  final VoidCallback onLike;
  final VoidCallback onAttend;
  final VoidCallback onReport;

  String get _timeAgo {
    final diff = DateTime.now().difference(post.createdAt);
    if (diff.inMinutes < 1) return 'ahora';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'hace ${diff.inHours} h';
    return '${post.createdAt.day}/${post.createdAt.month}';
  }

  String? get _when {
    final d = post.scheduledAt;
    if (d == null) return null;
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$day/$month · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    // Copias locales: al ser `final` el compilador las promueve dentro del if y
    // no hace falta el `!`, que revienta si el valor es nulo.
    final cuando = _when;
    final aporte = post.contribution;
    final lugar = post.place;
    final requisitos = post.requirements;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.azul.withValues(alpha: 0.12),
                child: Text(
                  post.authorName.isNotEmpty
                      ? post.authorName[0].toUpperCase()
                      : 'C',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.azul,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorName,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(_timeAgo, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              if (post.isJuntada)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.grana.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'JUNTADA CUERVA',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.grana,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(post.body,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4)),
          if (post.isJuntada) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _Chip(icon: planIcon(post.plan), label: planLabel(post.plan)),
                if (cuando != null)
                  _Chip(icon: Icons.schedule, label: cuando),

                if (aporte != null)
                  _Chip(icon: Icons.payments_outlined, label: aporte),
              ],
            ),
            if (lugar != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.place_outlined,
                      size: 14, color: AppColors.textoSuave),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(lugar,
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
              ),
            ],
            if (requisitos != null) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.checklist_outlined,
                      size: 14, color: AppColors.textoSuave),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      requisitos,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              TextButton.icon(
                onPressed: onLike,
                icon: Icon(
                  post.likedByMe ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: post.likedByMe ? AppColors.grana : AppColors.textoSuave,
                ),
                label: Text(
                  '${post.likesCount} ¡Vamos!',
                  style: TextStyle(
                    fontSize: 12,
                    color: post.likedByMe ? AppColors.grana : AppColors.textoSuave,
                  ),
                ),
              ),
              const Spacer(),
              if (post.isJuntada)
                FilledButton.tonalIcon(
                  onPressed: onAttend,
                  icon: Icon(
                    post.attending
                        ? Icons.check_circle
                        : Icons.group_add_outlined,
                    size: 16,
                  ),
                  label: Text('${post.attendeesCount} Me sumo'),
                ),
              PopupMenuButton<String>(
                tooltip: 'Opciones',
                onSelected: (value) {
                  if (value == 'report') onReport();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'report',
                    child: Text('Reportar'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.azul.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.azul),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.azul,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComposeResult {
  const _ComposeResult({
    required this.body,
    required this.isJuntada,
    this.plan,
    this.place,
    this.scheduledAt,
    this.requirements,
    this.contribution,
  });

  final String body;
  final bool isJuntada;
  final String? plan;
  final String? place;
  final DateTime? scheduledAt;
  final String? requirements;
  final String? contribution;
}

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _body = TextEditingController();
  final _place = TextEditingController();
  final _requirements = TextEditingController();
  final _contribution = TextEditingController();

  bool _isJuntada = false;
  String _plan = 'fiesta';
  DateTime? _scheduled;
  String? _error;

  @override
  void dispose() {
    _body.dispose();
    _place.dispose();
    _requirements.dispose();
    _contribution.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduled ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Fecha de la juntada',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _scheduled ?? DateTime(now.year, now.month, now.day, 20),
      ),
      helpText: 'Hora de la juntada',
    );
    if (time == null || !mounted) return;

    setState(() {
      _scheduled = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _submit() {
    final text = _body.text.trim();
    if (text.length < 2) return;

    if (_isJuntada) {
      if (_place.text.trim().isEmpty) {
        setState(() => _error = 'Poné la dirección de la juntada.');
        return;
      }
      if (_scheduled == null) {
        setState(() => _error = 'Elegí fecha y hora.');
        return;
      }
    }

    Navigator.of(context).pop(
      _ComposeResult(
        body: text,
        isJuntada: _isJuntada,
        plan: _plan,
        place: _place.text.trim(),
        scheduledAt: _scheduled,
        requirements: _requirements.text.trim(),
        contribution: _contribution.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final when = _scheduled;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Publicar en La Tribuna',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _body,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                hintText: '¿Qué está pasando, Cuervo?',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isJuntada,
              onChanged: (v) => setState(() => _isJuntada = v),
              title: const Text('Es una Juntada Cuerva'),
              subtitle: const Text('Fiesta, cine, fútbol, videojuegos…'),
            ),
            if (_isJuntada) ...[
              DropdownButtonFormField<String>(
                initialValue: _plan,
                decoration: const InputDecoration(
                  labelText: 'Tipo de plan',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'fiesta', child: Text('Fiesta')),
                  DropdownMenuItem(value: 'cine', child: Text('Cine')),
                  DropdownMenuItem(value: 'futbol', child: Text('Fútbol')),
                  DropdownMenuItem(value: 'videojuegos', child: Text('Videojuegos')),
                  DropdownMenuItem(value: 'otro', child: Text('Otro plan')),
                ],
                onChanged: (v) => setState(() => _plan = v ?? 'fiesta'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _place,
                decoration: const InputDecoration(
                  labelText: 'Dirección / lugar',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickDateTime,
                icon: const Icon(Icons.schedule),
                label: Text(
                  when == null
                      ? 'Elegir fecha y hora'
                      : '${when.day}/${when.month} · '
                          '${when.hour.toString().padLeft(2, '0')}:'
                          '${when.minute.toString().padLeft(2, '0')}',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _requirements,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Requisitos para asistir',
                  hintText: 'Ej: llevar camiseta, algo para compartir…',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _contribution,
                decoration: const InputDecoration(
                  labelText: 'Contribución (opcional)',
                  hintText: 'Ej: \$5.000 para la entrada, o "Gratis"',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Publicar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
