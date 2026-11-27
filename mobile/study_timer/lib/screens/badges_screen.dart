import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../providers/auth_provider.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});
  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  static const _icons = {
    'FIRST_STEP': Icons.directions_walk,
    'FOCUS_MASTER': Icons.center_focus_strong,
    'NIGHT_OWL': Icons.nightlight_round,
    'CONSISTENCY': Icons.local_fire_department,
    'STUDY_CHAMPION': Icons.emoji_events,
  };
  static const _units = {
    'FIRST_STEP': 'seance(s)',
    'FOCUS_MASTER': 'min',
    'NIGHT_OWL': 'seance(s) de nuit',
    'CONSISTENCY': 'jour(s)',
    'STUDY_CHAMPION': 'min',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    final tz = {'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes};
    try {
      // attribue d'abord les badges merites
      final c = await Api.instance.dio
          .post('/api/achievements/check', queryParameters: tz);
      final fresh = c.data as List;
      final r = await Api.instance.dio
          .get('/api/achievements', queryParameters: tz);
      await auth.refreshProfile();
      if (!mounted) return;
      setState(() {
        _items = List<Map<String, dynamic>>.from(
            (r.data as List).map((e) => Map<String, dynamic>.from(e)));
        _loading = false;
        _error = null;
      });
      if (fresh.isNotEmpty) {
        final text = fresh.map((b) => '${b['name']} (+${b['xpReward']} XP)').join(', ');
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Nouveau badge : $text')));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _loading = false;
      });
    }
  }

  Widget _levelCard(Map<String, dynamic> u) {
    final xp = (u['xp'] as num).toInt();
    final level = (u['level'] as num).toInt();
    final inLevel = xp % 100;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Niveau $level',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: inLevel / 100, minHeight: 10),
            const SizedBox(height: 6),
            Text('$xp XP au total - ${100 - inLevel} XP pour le niveau ${level + 1}'),
          ],
        ),
      ),
    );
  }

  Widget _badge(Map<String, dynamic> b) {
    final earned = b['earned'] == true;
    final required = (b['requiredValue'] as num).toInt();
    final current = (b['current'] as num).toInt();
    final progress = (current / required).clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: earned ? Colors.amber : scheme.surfaceContainerHighest,
          child: Icon(_icons[b['code']] ?? Icons.military_tech,
              color: earned ? Colors.white : scheme.outline),
        ),
        title: Text(b['name'] as String,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(b['description'] as String),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: progress, minHeight: 6),
            const SizedBox(height: 2),
            Text(earned
                ? 'Obtenu ! (+${b['xpReward']} XP)'
                : '${current > required ? required : current} / $required ${_units[b['code']] ?? ''}'),
          ],
        ),
        isThreeLine: true,
        trailing: earned
            ? const Icon(Icons.check_circle, color: Colors.green)
            : Text('+${b['xpReward']} XP'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    if (_loading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _levelCard(user),
          const SizedBox(height: 16),
          Text('Badges', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          for (final b in _items) _badge(b),
        ],
      ),
    );
  }
}

