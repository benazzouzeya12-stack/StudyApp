import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:flutter/services.dart';
import '../api.dart';

const _typeLabels = {
  'TimeGoal': 'Objectif de temps',
  'SpeedRace': 'Course de vitesse',
  'RankingBattle': 'Bataille de classement',
  'StreakChallenge': 'Serie quotidienne',
};
const _typeHints = {
  'TimeGoal': 'Atteins un objectif de minutes pendant la periode.',
  'SpeedRace': 'Le premier a atteindre l\'objectif gagne.',
  'RankingBattle': 'Classement selon le temps d\'etude total.',
  'StreakChallenge': 'Etudie au moins X minutes chaque jour.',
};
const _statusLabels = {
  'Upcoming': 'A venir',
  'Active': 'En cours',
  'Ended': 'Termine',
};

IconData _typeIcon(String t) {
  switch (t) {
    case 'SpeedRace':
      return Icons.flash_on;
    case 'RankingBattle':
      return Icons.leaderboard;
    case 'StreakChallenge':
      return Icons.local_fire_department;
    default:
      return Icons.flag;
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

String _fmtDate(String iso) {
  final d = DateTime.parse(iso).toLocal();
  return '${_two(d.day)}/${_two(d.month)}/${d.year}';
}

String _goalText(Map<String, dynamic> c) {
  final goal = c['goalMinutes'];
  final days = (DateTime.parse(c['endDate'])
              .difference(DateTime.parse(c['startDate'])).inHours /
          24)
      .ceil();
  switch (c['type']) {
    case 'SpeedRace':
      return 'Premier a atteindre $goal min';
    case 'RankingBattle':
      return 'Classement par temps d\'etude';
    case 'StreakChallenge':
      return 'Au moins $goal min par jour pendant $days jours';
    default:
      return 'Objectif: $goal min';
  }
}

// ---------------------------------------------------------------- Liste
class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});
  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.instance.dio.get('/api/challenges');
      if (!mounted) return;
      setState(() {
        _items = List<Map<String, dynamic>>.from(
            (r.data as List).map((e) => Map<String, dynamic>.from(e)));
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _loading = false;
      });
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _create() async {
    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => const CreateChallengeScreen()));
    if (ok == true) {
      _snack('Challenge cree !');
      _load();
    }
  }

  Future<void> _joinByCode() async {
    final c = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rejoindre un challenge'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Code (6 caracteres)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Rejoindre')),
        ],
      ),
    );
    if (code == null || code.isEmpty) return;
    try {
      await Api.instance.dio
          .post('/api/challenges/join-by-code', data: {'code': code});
      _snack('Tu as rejoint le challenge !');
      _load();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _create,
                  icon: const Icon(Icons.add),
                  label: const Text('Creer'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _joinByCode,
                  icon: const Icon(Icons.login),
                  label: const Text('Rejoindre'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_error != null)
                        Text(_error!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                      if (_error == null && _items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 48),
                          child: Text(
                            'Aucun challenge pour le moment.\nCree-en un ou rejoins-en avec un code.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      for (final c in _items)
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                                child: Icon(_typeIcon(c['type'] as String))),
                            title: Text(c['title'] as String),
                            subtitle: Text(
                                '${_typeLabels[c['type']]} - ${_statusLabels[c['status']]}\n'
                                '${c['participantsCount']} participant(s)'),
                            isThreeLine: true,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => ChallengeDetailScreen(
                                          id: c['id'] as String,
                                          title: c['title'] as String)));
                              _load();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Creation
class CreateChallengeScreen extends StatefulWidget {
  const CreateChallengeScreen({super.key});
  @override
  State<CreateChallengeScreen> createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _goal = TextEditingController(text: '300');
  final _days = TextEditingController(text: '7');
  String _type = 'TimeGoal';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _goal.dispose();
    _days.dispose();
    super.dispose();
  }

  String? _intIn(String? v, int min, int max) {
    final n = int.tryParse(v ?? '');
    if (n == null || n < min || n > max) return 'Entre $min et $max';
    return null;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final start = DateTime.now().toUtc();
      final end = start.add(Duration(days: int.parse(_days.text)));
      await Api.instance.dio.post('/api/challenges', data: {
        'title': _title.text.trim(),
        'type': _type,
        'goalMinutes': int.parse(_goal.text),
        'startDate': start.toIso8601String(),
        'endDate': end.toIso8601String(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau challenge')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                      labelText: 'Titre', border: OutlineInputBorder()),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(
                      labelText: 'Type', border: OutlineInputBorder()),
                  items: _typeLabels.entries
                      .map((e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(_typeHints[_type]!,
                      style: Theme.of(context).textTheme.bodySmall),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _goal,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                      labelText: _type == 'StreakChallenge'
                          ? 'Minutes minimum par jour'
                          : 'Objectif (minutes)',
                      border: const OutlineInputBorder()),
                  validator: (v) => _intIn(v, 1, 100000),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _days,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Duree (jours)',
                      border: OutlineInputBorder()),
                  validator: (v) => _intIn(v, 1, 365),
                ),
                const SizedBox(height: 20),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Creer le challenge'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------- Detail + classement
class ChallengeDetailScreen extends StatefulWidget {
  final String id;
  final String title;
  const ChallengeDetailScreen({super.key, required this.id, required this.title});
  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  Map<String, dynamic>? _challenge;
  List<Map<String, dynamic>> _ranking = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r =
          await Api.instance.dio.get('/api/challenges/${widget.id}/ranking');
      if (!mounted) return;
      setState(() {
        _challenge = Map<String, dynamic>.from(r.data['challenge']);
        _ranking = List<Map<String, dynamic>>.from((r.data['ranking'] as List)
            .map((e) => Map<String, dynamic>.from(e)));
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _loading = false;
      });
    }
  }

  Color _medal(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.blueGrey.shade300;
      case 3:
        return Colors.brown.shade300;
      default:
        return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }

  Widget _header(Map<String, dynamic> c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(_typeIcon(c['type'] as String)),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(_typeLabels[c['type']]!,
                      style: Theme.of(context).textTheme.titleMedium)),
              Chip(label: Text(_statusLabels[c['status']]!)),
            ]),
            Text(_goalText(c)),
            const SizedBox(height: 4),
            Text(
                'Du ${_fmtDate(c['startDate'])} au ${_fmtDate(c['endDate'])}'),
            const SizedBox(height: 8),
            Row(children: [
              const Text('Code: '),
              SelectableText(c['code'] as String,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, letterSpacing: 2)),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                tooltip: 'Copier',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: c['code'] as String));
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code copie')));
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _row(Map<String, dynamic> r) {
    final isMe = r['isMe'] == true;
    final rank = r['rank'] as int;
    final progress = (r['progress'] as num).toDouble();
    final isStreak = _challenge!['type'] == 'StreakChallenge';
    final finished = r['finishedAt'] != null;
    return Card(
      color: isMe ? Theme.of(context).colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _medal(rank),
              child: Text('$rank',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isMe ? '${r['username']} (moi)' : r['username'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: progress, minHeight: 6),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(isStreak ? '${r['days']} j' : '${r['minutes']} min',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                if (finished)
                  const Icon(Icons.emoji_events, size: 16, color: Colors.amber),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null)
                    Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  if (_challenge != null) ...[
                    _header(_challenge!),
                    const SizedBox(height: 16),
                    Text('Classement',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    for (final r in _ranking) _row(r),
                  ],
                ],
              ),
            ),
    );
  }
}

