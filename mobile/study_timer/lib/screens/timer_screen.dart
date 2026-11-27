import 'package:flutter/material.dart'
    hide
        Text,
        TextField,
        TextFormField,
        DropdownButtonFormField,
        Tab,
        NavigationDestination;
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

  static const Color _bg = Color(0xFF080F1E);
  static const Color _card = Color(0xFF111D30);
  static const Color _mint = Color(0xFF35E0C1);
  static const Color _coral = Color(0xFFFF806D);
  static const Color _white = Color(0xFFF7FAFC);
  static const Color _muted = Color(0xFF8795AA);

  static const int _workSeconds = 25 * 60;
  static const int _cycleSeconds = 30 * 60;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<TimerProvider>().load(),
    );
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _fmt(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    return h > 0 ? '$h:${_two(m)}:${_two(sec)}' : '${_two(m)}:${_two(sec)}';
  }

  Widget _panel(
      {required Widget child, EdgeInsets padding = const EdgeInsets.all(20)}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: _white,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _addSubject() async {
    final c = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        title: const Text(
          'Nouvelle matière',
          style: TextStyle(color: _white),
        ),
        content: TextField(
          controller: c,
          autofocus: true,
          style: const TextStyle(color: _white),
          decoration: InputDecoration(
            labelText: 'Nom',
            labelStyle: const TextStyle(color: _muted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _mint),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: _muted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _mint,
              foregroundColor: _bg,
            ),
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty || !mounted) return;

    final id = await context.read<TimerProvider>().addSubject(name);
    if (id != null && mounted) {
      setState(() => _subjectId = id);
    }
  }

  Future<void> _checkBadges() async {
    try {
      final r = await Api.instance.dio.post(
        '/api/achievements/check',
        queryParameters: {
          'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
        },
      );

      final list = r.data as List;
      if (list.isEmpty || !mounted) return;

      final text =
          list.map((b) => '${b['name']} (+${b['xpReward']} XP)').join(', ');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _card,
          content: Text('Nouveau badge : $text'),
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (_) {}
  }

  Future<void> _stop() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _card,
        title: const Text(
          'Terminer la séance ?',
          style: TextStyle(color: _white),
        ),
        content: const Text(
          'Une séance de moins d’1 minute n’est pas comptée.',
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continuer', style: TextStyle(color: _muted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _coral,
              foregroundColor: _bg,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Terminer'),
          ),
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

    return Container(
      color: _bg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: _mint.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.timer_rounded,
                          color: _mint,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Study Timer',
                              style: TextStyle(
                                color: _white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Stay focused. Reach your goals.',
                              style: TextStyle(
                                color: _muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: _coral,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  if (t.pendingCount > 0) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_off, color: Colors.orange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '${t.pendingCount} action(s) en attente de synchronisation',
                              style: const TextStyle(color: _white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  t.hasSession ? _active(t) : _setup(t),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _setup(TimerProvider t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (t.lastResult != null) ...[
          _resultCard(t),
          const SizedBox(height: 20),
        ],
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionLabel('CHOOSE YOUR MODE'),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: _bg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _modeButton('Focus', Icons.center_focus_strong),
                    _modeButton('Pomodoro', Icons.hourglass_bottom),
                    _modeButton('Stopwatch', Icons.timer),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              if (_mode == 'Focus') ...[
                _sectionLabel('SESSION DURATION'),
                Wrap(
                  spacing: 9,
                  runSpacing: 10,
                  children: [1, 15, 25, 45, 60, 90].map((m) {
                    final selected = _target == m;
                    return ChoiceChip(
                      label: Text('$m min'),
                      selected: selected,
                      showCheckmark: false,
                      backgroundColor: _bg,
                      selectedColor: _mint,
                      labelStyle: TextStyle(
                        color: selected ? _bg : _muted,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color:
                            selected ? _mint : Colors.white.withOpacity(0.08),
                      ),
                      onSelected: (_) => setState(() => _target = m),
                    );
                  }).toList(),
                ),
              ] else if (_mode == 'Pomodoro') ...[
                const Icon(
                  Icons.hourglass_bottom_rounded,
                  color: _mint,
                  size: 35,
                ),
                const SizedBox(height: 10),
                const Text(
                  '25 min de travail, puis 5 min de pause.',
                  style: TextStyle(color: _muted, height: 1.5),
                ),
              ] else ...[
                const Icon(
                  Icons.timer_outlined,
                  color: _mint,
                  size: 35,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Chronomètre libre, sans objectif.',
                  style: TextStyle(color: _muted, height: 1.5),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionLabel('YOUR SUBJECT'),
              DropdownButtonFormField<String?>(
                value: _subjectId,
                dropdownColor: _card,
                style: const TextStyle(color: _white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.menu_book_rounded, color: _mint),
                  labelText: 'Matière',
                  labelStyle: const TextStyle(color: _muted),
                  filled: true,
                  fillColor: _bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Sans matière'),
                  ),
                  ...t.subjects.map(
                    (s) => DropdownMenuItem<String?>(
                      value: s['id'] as String,
                      child: Text(s['name'] as String),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _subjectId = v),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addSubject,
                  icon: const Icon(Icons.add_circle_outline, color: _mint),
                  label: const Text(
                    'Nouvelle matière',
                    style: TextStyle(color: _mint),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (t.error != null) ...[
          Text(
            t.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _coral),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 58,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _mint,
              foregroundColor: _bg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: t.busy
                ? null
                : () => t.start(
                      _mode,
                      _subjectId,
                      _mode == 'Focus' ? _target : null,
                    ),
            icon: const Icon(Icons.play_arrow_rounded, size: 25),
            label: Text(
              t.busy ? 'Chargement...' : 'Start focusing',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _modeButton(String mode, IconData icon) {
    final selected = _mode == mode;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? _mint : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? _bg : _muted,
              ),
              const SizedBox(height: 6),
              Text(
                mode == 'Stopwatch' ? 'Chrono' : mode,
                style: TextStyle(
                  color: selected ? _bg : _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultCard(TimerProvider t) {
    final r = t.lastResult!;
    final valid = r['isValid'] == true;
    final minutes = ((r['elapsedSeconds'] as num?)?.toInt() ?? 0) ~/ 60;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: (valid ? _mint : _coral).withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: (valid ? _mint : _coral).withOpacity(0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            valid ? Icons.check_circle_rounded : Icons.info_rounded,
            color: valid ? _mint : _coral,
            size: 27,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valid ? 'Séance validée !' : 'Séance non comptée',
                  style: const TextStyle(
                    color: _white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  valid
                      ? '$minutes min étudiées (+$minutes XP)'
                      : 'Il faut au moins 1 minute pour compter.',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: t.clearResult,
            icon: const Icon(Icons.close, color: _muted),
          ),
        ],
      ),
    );
  }

  Widget _active(TimerProvider t) {
    final s = t.session!;
    final mode = s['mode'] as String;
    final elapsed = t.elapsedSeconds;

    String big = _fmt(elapsed);
    final label = s['subjectName'] ?? 'Sans matière';
    double? progress;
    String? hint;
    bool working = true;

    if (mode == 'Focus' && s['targetMinutes'] != null) {
      final target = (s['targetMinutes'] as int) * 60;
      progress = (elapsed / target).clamp(0.0, 1.0);
      hint = elapsed >= target
          ? 'Objectif atteint !'
          : 'Objectif : ${s['targetMinutes']} min';
    } else if (mode == 'Pomodoro') {
      final pos = elapsed % _cycleSeconds;
      working = pos < _workSeconds;
      final left = working ? _workSeconds - pos : _cycleSeconds - pos;
      big = _fmt(left);
      progress = working
          ? pos / _workSeconds
          : (pos - _workSeconds) / (_cycleSeconds - _workSeconds);
      hint = working
          ? 'Travail · Cycle ${elapsed ~/ _cycleSeconds + 1}'
          : 'Pause bien méritée';
    }

    final accent = mode == 'Pomodoro' && !working ? _coral : _mint;

    return Column(
      children: [
        _panel(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      mode.toUpperCase(),
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.white.withOpacity(0.07),
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _bg.withOpacity(0.55),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.04),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          t.isPaused
                              ? Icons.pause_rounded
                              : Icons.hourglass_top_rounded,
                          color: accent,
                          size: 25,
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          child: Text(
                            big,
                            style: TextStyle(
                              color: t.isPaused ? _muted : _white,
                              fontSize: 43,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t.isPaused ? 'PAUSED' : 'STAY FOCUSED',
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (hint != null)
                Text(
                  hint,
                  style: TextStyle(
                    color: accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (mode == 'Pomodoro') ...[
                const SizedBox(height: 10),
                Text(
                  'Temps total : ${_fmt(elapsed)}',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (t.error != null) ...[
          Text(
            t.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _coral),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _mint.withOpacity(0.13),
                    foregroundColor: _mint,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  onPressed: t.busy ? null : (t.isPaused ? t.resume : t.pause),
                  icon: Icon(
                    t.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  ),
                  label: Text(
                    t.isPaused ? 'Reprendre' : 'Pause',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _coral,
                    foregroundColor: _bg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  onPressed: t.busy ? null : _stop,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text(
                    'Terminer',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
