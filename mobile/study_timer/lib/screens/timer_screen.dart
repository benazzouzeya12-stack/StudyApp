import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../providers/auth_provider.dart';
import '../providers/timer_provider.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});
  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  String _mode = 'Focus';
  String? _subjectId;
  int _target = 25;

  static const _workSeconds = 25 * 60;
  static const _cycleSeconds = 30 * 60; // 25 min travail + 5 min pause

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<TimerProvider>().load());
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _fmt(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    return h > 0 ? '$h:${_two(m)}:${_two(sec)}' : '${_two(m)}:${_two(sec)}';
  }

  Future<void> _addSubject() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle matiere'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Ajouter')),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    final id = await context.read<TimerProvider>().addSubject(name);
    if (id != null) setState(() => _subjectId = id);
  }

  Future<void> _checkBadges() async {
    try {
      final r = await Api.instance.dio.post('/api/achievements/check',
          queryParameters: {
            'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes
          });
      final list = r.data as List;
      if (list.isEmpty || !mounted) return;
      final text =
          list.map((b) => '${b['name']} (+${b['xpReward']} XP)').join(', ');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Nouveau badge : $text'),
          duration: const Duration(seconds: 5)));
    } catch (_) {}
  }

  Future<void> _stop() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terminer la seance ?'),
        content: const Text('Une seance de moins d\'1 minute n\'est pas comptee.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Continuer')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Terminer')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final t = context.read<TimerProvider>();
    final auth = context.read<AuthProvider>();
    await t.stop();
    await _checkBadges();
    await auth.refreshProfile();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TimerProvider>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (t.pendingCount > 0)
                  Card(
                    color: Colors.orange.withOpacity(0.15),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.cloud_off, color: Colors.orange),
                      title: Text('${t.pendingCount} action(s) en attente de synchronisation'),
                    ),
                  ),
                t.hasSession ? _active(t) : _setup(t),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _setup(TimerProvider t) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (t.lastResult != null) _resultCard(t),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Focus', label: Text('Focus'), icon: Icon(Icons.center_focus_strong)),
            ButtonSegment(value: 'Pomodoro', label: Text('Pomodoro'), icon: Icon(Icons.hourglass_bottom)),
            ButtonSegment(value: 'Stopwatch', label: Text('Chrono'), icon: Icon(Icons.timer)),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 20),
        if (_mode == 'Focus') ...[
          const Text('Duree cible (minutes)'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [1, 15, 25, 45, 60, 90]
                .map((m) => ChoiceChip(
                      label: Text('$m'),
                      selected: _target == m,
                      onSelected: (_) => setState(() => _target = m),
                    ))
                .toList(),
          ),
        ] else if (_mode == 'Pomodoro')
          const Text('25 min de travail, puis 5 min de pause (en boucle).')
        else
          const Text('Chronometre libre, sans objectif.'),
        const SizedBox(height: 20),
        DropdownButtonFormField<String?>(
          value: _subjectId,
          decoration: const InputDecoration(
              labelText: 'Matiere', border: OutlineInputBorder()),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('Sans matiere')),
            ...t.subjects.map((s) => DropdownMenuItem<String?>(
                value: s['id'] as String, child: Text(s['name'] as String))),
          ],
          onChanged: (v) => setState(() => _subjectId = v),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _addSubject,
            icon: const Icon(Icons.add),
            label: const Text('Nouvelle matiere'),
          ),
        ),
        const SizedBox(height: 12),
        if (t.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(t.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error)),
          ),
        FilledButton.icon(
          onPressed: t.busy
              ? null
              : () => t.start(_mode, _subjectId, _mode == 'Focus' ? _target : null),
          icon: const Icon(Icons.play_arrow),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Demarrer'),
          ),
        ),
      ],
    );
  }

  Widget _resultCard(TimerProvider t) {
    final r = t.lastResult!;
    final valid = r['isValid'] == true;
    final minutes = ((r['elapsedSeconds'] as num?)?.toInt() ?? 0) ~/ 60;
    return Card(
      color: valid ? Colors.green.withOpacity(0.15) : Colors.orange.withOpacity(0.15),
      child: ListTile(
        leading: Icon(valid ? Icons.check_circle : Icons.info,
            color: valid ? Colors.green : Colors.orange),
        title: Text(valid ? 'Seance validee !' : 'Seance non comptee'),
        subtitle: Text(valid
            ? '$minutes min etudiees (+$minutes XP)'
            : 'Il faut au moins 1 minute pour compter.'),
        trailing: IconButton(
            icon: const Icon(Icons.close), onPressed: t.clearResult),
      ),
    );
  }

  Widget _active(TimerProvider t) {
    final s = t.session!;
    final mode = s['mode'] as String;
    final elapsed = t.elapsedSeconds;
    final scheme = Theme.of(context).colorScheme;

    String big = _fmt(elapsed);
    String label = s['subjectName'] ?? 'Sans matiere';
    double? progress;
    String? hint;

    if (mode == 'Focus' && s['targetMinutes'] != null) {
      final target = (s['targetMinutes'] as int) * 60;
      progress = (elapsed / target).clamp(0.0, 1.0);
      hint = elapsed >= target
          ? 'Objectif atteint !'
          : 'Objectif: ${s['targetMinutes']} min';
    } else if (mode == 'Pomodoro') {
      final pos = elapsed % _cycleSeconds;
      final working = pos < _workSeconds;
      final left = working ? _workSeconds - pos : _cycleSeconds - pos;
      big = _fmt(left);
      progress = working ? pos / _workSeconds : (pos - _workSeconds) / (_cycleSeconds - _workSeconds);
      hint = working
          ? 'Travail (cycle ${elapsed ~/ _cycleSeconds + 1})'
          : 'Pause';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(mode, textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium),
        Text(label, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        Text(big,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: t.isPaused ? scheme.outline : scheme.primary)),
        if (t.isPaused)
          const Text('EN PAUSE', textAlign: TextAlign.center),
        if (hint != null) ...[
          const SizedBox(height: 8),
          Text(hint, textAlign: TextAlign.center),
        ],
        if (progress != null) ...[
          const SizedBox(height: 16),
          LinearProgressIndicator(value: progress, minHeight: 8),
        ],
        if (mode == 'Pomodoro')
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('Total: ${_fmt(elapsed)}', textAlign: TextAlign.center),
          ),
        const SizedBox(height: 32),
        if (t.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(t.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error)),
          ),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: t.busy ? null : (t.isPaused ? t.resume : t.pause),
                icon: Icon(t.isPaused ? Icons.play_arrow : Icons.pause),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(t.isPaused ? 'Reprendre' : 'Pause'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: scheme.error),
                onPressed: t.busy ? null : _stop,
                icon: const Icon(Icons.stop),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Terminer'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}






