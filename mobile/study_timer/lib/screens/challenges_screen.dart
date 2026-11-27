import 'package:flutter/material.dart'
    hide
        Text,
        TextField,
        TextFormField,
        DropdownButtonFormField,
        Tab,
        NavigationDestination;
import 'package:flutter/services.dart';
import '../i18n.dart';
import '../api.dart';

const _bg = Color(0xFF0B1220);
const _surface = Color(0xFF151F30);
const _surface2 = Color(0xFF1C293B);
const _mint = Color(0xFF62E6C1);
const _muted = Color(0xFF91A1B7);
const _gold = Color(0xFFFFC857);
const _coral = Color(0xFFFF8978);

const _typeLabels = {
  'TimeGoal': 'Objectif de temps',
  'SpeedRace': 'Course de vitesse',
  'RankingBattle': 'Bataille de classement',
  'StreakChallenge': 'Serie quotidienne',
};

const _typeHints = {
  'TimeGoal': 'Atteins un objectif de minutes pendant la periode.',
  'SpeedRace': 'Le premier a atteindre l objectif gagne.',
  'RankingBattle': 'Classement selon le temps d etude total.',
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
      return Icons.bolt_rounded;
    case 'RankingBattle':
      return Icons.leaderboard_rounded;
    case 'StreakChallenge':
      return Icons.local_fire_department_rounded;
    default:
      return Icons.flag_rounded;
  }
}

Color _statusColor(String? status) {
  switch (status) {
    case 'Active':
      return _mint;
    case 'Upcoming':
      return _gold;
    case 'Ended':
      return _muted;
    default:
      return _muted;
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

String _fmtDate(String iso) {
  final d = DateTime.parse(iso).toLocal();
  return '${_two(d.day)}/${_two(d.month)}/${d.year}';
}

String _goalText(Map<String, dynamic> c) {
  final goal = c['goalMinutes'] ?? 0;
  final start = DateTime.parse(c['startDate']);
  final end = DateTime.parse(c['endDate']);
  final days = (end.difference(start).inHours / 24).ceil();

  switch (c['type']) {
    case 'SpeedRace':
      return 'Premier a atteindre $goal min';
    case 'RankingBattle':
      return 'Classement par temps d etude';
    case 'StreakChallenge':
      return 'Au moins $goal min par jour pendant $days jours';
    default:
      return 'Objectif : $goal minutes';
  }
}

BoxDecoration _panel({Color color = _surface, Color? borderColor}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(
      color: borderColor ?? Colors.white.withOpacity(0.06),
    ),
  );
}

InputDecoration _inputDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: _surface2,
    labelStyle: const TextStyle(color: _muted),
    hintStyle: const TextStyle(color: _muted),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.white.withOpacity(0.07)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: _mint, width: 1.4),
    ),
  );
}

Widget _sectionTitle(String title, String subtitle, IconData icon) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _mint.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: _mint, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  )),
              const SizedBox(height: 3),
              Text(subtitle,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                  )),
            ],
          ),
        ),
      ],
    ),
  );
}

// =========================================================
// CHALLENGES LIST
// =========================================================

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({super.key});

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  String _filter = 'All';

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
          (r.data as List).map((e) => Map<String, dynamic>.from(e)),
        );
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

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: _surface2,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _create() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateChallengeScreen()),
    );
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
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Rejoindre un challenge',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(color: Colors.white, letterSpacing: 2),
          decoration: _inputDecoration('Code', hint: 'ABC123'),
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
            child: const Text('Rejoindre'),
          ),
        ],
      ),
    );
    c.dispose();

    if (code == null || code.isEmpty) return;

    try {
      await Api.instance.dio.post(
        '/api/challenges/join-by-code',
        data: {'code': code},
      );
      _snack('Tu as rejoint le challenge !');
      _load();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Widget _hero() {
    final active = _items.where((e) => e['status'] == 'Active').length;
    final participants = _items.fold<int>(
      0,
      (sum, e) => sum + ((e['participantsCount'] ?? 0) as num).toInt(),
    );

    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF20434A), Color(0xFF172C40), Color(0xFF172236)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _mint.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: _mint.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: _mint.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(Icons.emoji_events_rounded,
                    color: _mint, size: 28),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: _mint.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: _mint, size: 15),
                    SizedBox(width: 5),
                    Text('STUDY TOGETHER',
                        style: TextStyle(
                          color: _mint,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Ready for a challenge?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Defie-toi, depasse tes limites et progresse avec tes amis.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 21),
          Row(
            children: [
              _heroStat(Icons.bolt_rounded, '$active', 'Actifs', _mint),
              const SizedBox(width: 25),
              _heroStat(Icons.flag_rounded, '${_items.length}', 'Challenges',
                  Colors.white),
              const SizedBox(width: 25),
              _heroStat(Icons.people_alt_rounded, '$participants',
                  'Participants', _gold),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 15),
              const SizedBox(width: 5),
              Text(value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  )),
            ],
          ),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool filled = true,
  }) {
    return Expanded(
      child: filled
          ? FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: FilledButton.styleFrom(
                backgroundColor: _mint,
                foregroundColor: _bg,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: _mint,
                side: BorderSide(color: _mint.withOpacity(0.5)),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
    );
  }

  Widget _filterChips() {
    final filters = [
      ('All', 'Tous'),
      ('Active', 'En cours'),
      ('Upcoming', 'A venir'),
      ('Ended', 'Termines'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = _filter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f.$2),
              selected: selected,
              onSelected: (_) => setState(() => _filter = f.$1),
              backgroundColor: _surface,
              selectedColor: _mint,
              labelStyle: TextStyle(
                color: selected ? _bg : _muted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
              side: BorderSide(
                color: selected ? _mint : Colors.white.withOpacity(0.07),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _challengeCard(Map<String, dynamic> c) {
    final type = c['type'] as String? ?? '';
    final status = c['status'] as String? ?? '';
    final title = c['title'] as String? ?? 'Challenge';
    final count = c['participantsCount'] ?? 0;
    final color = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: _panel(),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChallengeDetailScreen(
                  id: c['id'] as String,
                  title: title,
                ),
              ),
            );
            _load();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 53,
                      height: 53,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _mint.withOpacity(0.20),
                            _mint.withOpacity(0.06),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Icon(_typeIcon(type), color: _mint, size: 26),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _typeLabels[type] ?? type,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _statusLabels[status] ?? status,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: _bg.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.people_alt_rounded,
                          color: _mint, size: 17),
                      const SizedBox(width: 7),
                      Text(
                        '$count participant(s)',
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                      const Spacer(),
                      const Text(
                        'Voir details',
                        style: TextStyle(
                            color: _mint,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          color: _mint, size: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 35),
      decoration: _panel(),
      child: const Column(
        children: [
          Icon(Icons.emoji_events_outlined, color: _mint, size: 48),
          SizedBox(height: 15),
          Text('Aucun challenge pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800)),
          SizedBox(height: 7),
          Text('Cree-en un ou rejoins-en un avec un code.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'All'
        ? _items
        : _items.where((e) => e['status'] == _filter).toList();

    return Container(
      color: _bg,
      child: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: _mint))
                : RefreshIndicator(
                    color: _mint,
                    backgroundColor: _surface,
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                      children: [
                        const Text('Challenges',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 5),
                        const Text('Defie-toi et progresse avec les autres.',
                            style: TextStyle(color: _muted, fontSize: 12)),
                        const SizedBox(height: 20),
                        _hero(),
                        const SizedBox(height: 17),
                        Row(
                          children: [
                            _actionButton(
                              label: 'Creer un defi',
                              icon: Icons.add_rounded,
                              onPressed: _create,
                            ),
                            const SizedBox(width: 10),
                            _actionButton(
                              label: 'Rejoindre',
                              icon: Icons.key_rounded,
                              onPressed: _joinByCode,
                              filled: false,
                            ),
                          ],
                        ),
                        const SizedBox(height: 27),
                        _sectionTitle(
                          'Explorer les challenges',
                          'Choisis ton prochain objectif',
                          Icons.explore_rounded,
                        ),
                        _filterChips(),
                        const SizedBox(height: 16),
                        if (_error != null)
                          Container(
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: _panel(),
                            child: Column(
                              children: [
                                Text(_error!,
                                    style: const TextStyle(color: _coral)),
                                TextButton.icon(
                                  onPressed: _load,
                                  icon: const Icon(Icons.refresh, color: _mint),
                                  label: const Text('Reessayer',
                                      style: TextStyle(color: _mint)),
                                ),
                              ],
                            ),
                          ),
                        if (filtered.isEmpty && _error == null) _emptyState(),
                        for (final c in filtered) _challengeCard(c),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// =========================================================
// CREATE CHALLENGE
// =========================================================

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

  Widget _typeOption(String key) {
    final selected = _type == key;
    return GestureDetector(
      onTap: () => setState(() => _type = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF193B3D) : _surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected
                ? _mint.withOpacity(0.65)
                : Colors.white.withOpacity(0.06),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: selected ? _mint.withOpacity(0.15) : _surface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_typeIcon(key),
                  color: selected ? _mint : _muted, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(_typeLabels[key]!,
                  style: TextStyle(
                    color: selected ? Colors.white : _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  )),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? _mint : _muted,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Nouveau challenge',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            children: [
              Container(
                padding: const EdgeInsets.all(21),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF20434A), Color(0xFF172C40)],
                  ),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.emoji_events_rounded, color: _mint, size: 37),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lance ton defi !',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18)),
                          SizedBox(height: 5),
                          Text('Fixe un objectif et invite tes amis.',
                              style: TextStyle(color: _muted, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              _sectionTitle('Nom du challenge', 'Choisis un titre motivant',
                  Icons.edit_rounded),
              TextFormField(
                controller: _title,
                style: const TextStyle(color: Colors.white),
                decoration:
                    _inputDecoration('Titre', hint: 'Ex: Study Week Challenge'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Champ obligatoire'
                    : null,
              ),
              const SizedBox(height: 25),
              _sectionTitle('Type de challenge', 'Choisis ton mode de defi',
                  Icons.category_rounded),
              ..._typeLabels.keys.map((key) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _typeOption(key),
                  )),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _mint.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: _mint.withOpacity(0.10)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded,
                        color: _mint, size: 19),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_typeHints[_type]!,
                          style: const TextStyle(
                              color: _muted, fontSize: 12, height: 1.5)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              _sectionTitle('Objectif', 'Definis le nombre de minutes',
                  Icons.flag_rounded),
              TextFormField(
                controller: _goal,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration(
                  _type == 'StreakChallenge'
                      ? 'Minutes minimum par jour'
                      : 'Objectif (minutes)',
                ),
                validator: (v) => _intIn(v, 1, 100000),
              ),
              const SizedBox(height: 25),
              _sectionTitle('Duree', 'Combien de jours va durer le challenge ?',
                  Icons.calendar_month_rounded),
              TextFormField(
                controller: _days,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Duree (jours)'),
                validator: (v) => _intIn(v, 1, 365),
              ),
              const SizedBox(height: 23),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _coral)),
                ),
              FilledButton(
                onPressed: _busy ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: _mint,
                  foregroundColor: _bg,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _busy
                    ? const SizedBox(
                        height: 21,
                        width: 21,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: _bg),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded),
                          SizedBox(width: 8),
                          Text('Creer le challenge',
                              style: TextStyle(fontWeight: FontWeight.w900)),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================
// CHALLENGE DETAILS AND RANKING
// =========================================================

class ChallengeDetailScreen extends StatefulWidget {
  final String id;
  final String title;

  const ChallengeDetailScreen({
    super.key,
    required this.id,
    required this.title,
  });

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
        _ranking = List<Map<String, dynamic>>.from(
          (r.data['ranking'] as List).map((e) => Map<String, dynamic>.from(e)),
        );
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
        return _gold;
      case 2:
        return const Color(0xFFB9C5D3);
      case 3:
        return const Color(0xFFCD8B62);
      default:
        return _surface2;
    }
  }

  Widget _header(Map<String, dynamic> c) {
    final type = c['type'] as String? ?? '';
    final status = c['status'] as String? ?? '';
    final code = c['code'] as String? ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF20434A), Color(0xFF172C40)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _mint.withOpacity(0.17)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _mint.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(_typeIcon(type), color: _mint, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(_typeLabels[type] ?? type,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor(status).withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_statusLabels[status] ?? status,
                    style: TextStyle(
                        color: _statusColor(status),
                        fontWeight: FontWeight.w800,
                        fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 21),
          Text(_goalText(c),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: _mint, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Du ${_fmtDate(c['startDate'])} au ${_fmtDate(c['endDate'])}',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.fromLTRB(13, 7, 5, 7),
            decoration: BoxDecoration(
              color: _bg.withOpacity(0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.key_rounded, color: _mint, size: 18),
                const SizedBox(width: 9),
                const Text('Code : ',
                    style: TextStyle(color: _muted, fontSize: 12)),
                Expanded(
                  child: SelectableText(code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                        fontSize: 16,
                      )),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, color: _mint, size: 19),
                  tooltip: 'Copier',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code copie')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _podium() {
    if (_ranking.isEmpty) return const SizedBox.shrink();

    final top = _ranking.take(3).toList();
    final ordered = <Map<String, dynamic>>[];
    if (top.length >= 2) ordered.add(top[1]);
    if (top.isNotEmpty) ordered.add(top[0]);
    if (top.length >= 3) ordered.add(top[2]);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 15),
      decoration: _panel(),
      child: Column(
        children: [
          const Text('TOP PERFORMERS',
              style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: ordered.map((r) {
              final rank = (r['rank'] as num).toInt();
              final username = r['username'] as String? ?? 'Participant';
              final color = _medal(rank);
              final height = rank == 1 ? 90.0 : 68.0;
              return Expanded(
                child: Column(
                  children: [
                    Icon(
                      rank == 1
                          ? Icons.workspace_premium_rounded
                          : Icons.person_rounded,
                      color: color,
                      size: rank == 1 ? 32 : 26,
                    ),
                    const SizedBox(height: 7),
                    Text(username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: rank == 1 ? _gold : Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Container(
                      height: height,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.16),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(13)),
                        border: Border.all(color: color.withOpacity(0.35)),
                      ),
                      child: Center(
                        child: Text('$rank',
                            style: TextStyle(
                                color: color,
                                fontSize: 25,
                                fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _row(Map<String, dynamic> r) {
    final isMe = r['isMe'] == true;
    final rank = (r['rank'] as num).toInt();
    final progress = (r['progress'] as num).toDouble().clamp(0.0, 1.0);
    final isStreak = _challenge!['type'] == 'StreakChallenge';
    final finished = r['finishedAt'] != null;
    final username = r['username'] as String? ?? 'Participant';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFF19383A) : _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isMe ? _mint.withOpacity(0.4) : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: _medal(rank).withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: _medal(rank).withOpacity(0.5)),
            ),
            child: Center(
              child: Text('$rank',
                  style: TextStyle(
                      color: _medal(rank),
                      fontWeight: FontWeight.w900,
                      fontSize: 15)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isMe ? '$username (moi)' : username,
                    style: TextStyle(
                      color: isMe ? _mint : Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    )),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: _surface2,
                    color: _mint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isStreak ? '${r['days']} j' : '${r['minutes']} min',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12),
              ),
              if (finished)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child:
                      Icon(Icons.emoji_events_rounded, size: 17, color: _gold),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _mint))
          : RefreshIndicator(
              color: _mint,
              backgroundColor: _surface,
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                children: [
                  if (_error != null)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: _panel(),
                      child:
                          Text(_error!, style: const TextStyle(color: _coral)),
                    ),
                  if (_challenge != null) ...[
                    _header(_challenge!),
                    const SizedBox(height: 22),
                    _sectionTitle('Podium', 'Les meilleurs participants',
                        Icons.workspace_premium_rounded),
                    _podium(),
                    const SizedBox(height: 23),
                    Row(
                      children: [
                        const Icon(Icons.leaderboard_rounded,
                            color: _mint, size: 21),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Text('Classement',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900)),
                        ),
                        Text('${_ranking.length} participant(s)',
                            style:
                                const TextStyle(color: _muted, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 13),
                    if (_ranking.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: _panel(),
                        child: const Column(
                          children: [
                            Icon(Icons.groups_rounded, color: _mint, size: 38),
                            SizedBox(height: 10),
                            Text('Pas encore de classement',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                            SizedBox(height: 5),
                            Text('Invite tes amis a participer !',
                                style: TextStyle(color: _muted, fontSize: 11)),
                          ],
                        ),
                      ),
                    for (final r in _ranking) _row(r),
                  ],
                ],
              ),
            ),
    );
  }
}
