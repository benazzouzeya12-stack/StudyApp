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
import '../providers/timer_provider.dart';

const Color _navy = Color(0xFF101B2D);
const Color _surface = Color(0xFF19273B);
const Color _surfaceLight = Color(0xFF22334A);
const Color _mint = Color(0xFF65E6C1);
const Color _gold = Color(0xFFFFC86B);
const Color _coral = Color(0xFFFF8C83);
const Color _muted = Color(0xFF9AAAC0);
const Color _blue = Color(0xFF83B9FF);

String _two(int n) => n.toString().padLeft(2, '0');

DateTime _due(Map<String, dynamic> t) => DateTime.parse(t['dueAt']).toLocal();

String _fmt(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)} ${_two(d.hour)}:${_two(d.minute)}';

Color _prioColor(String p) {
  if (p == 'High') return _coral;
  if (p == 'Medium') return _gold;
  return _mint;
}

String _prioLabel(String p) {
  if (p == 'High') return 'Haute';
  if (p == 'Medium') return 'Moyenne';
  return 'Basse';
}

class PlannerScreen extends StatefulWidget {
  final VoidCallback onStarted;
  const PlannerScreen({super.key, required this.onStarted});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;
  String? _error;
  DateTime _selected = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.instance.dio.get('/api/tasks');
      if (!mounted) return;
      setState(() {
        _tasks = List<Map<String, dynamic>>.from(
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

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Future<void> _toggle(Map<String, dynamic> task) async {
    try {
      final action = task['isDone'] == true ? 'reopen' : 'complete';
      await Api.instance.dio.post('/api/tasks/${task['id']}/$action');
      await _load();
    } catch (e) {
      if (mounted) _snack(errorMessage(e));
    }
  }

  Future<void> _delete(Map<String, dynamic> task) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text('Supprimer cette tâche ?'),
        content: Text('Voulez-vous supprimer "${task['title']}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _coral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (yes != true) return;

    try {
      await Api.instance.dio.delete('/api/tasks/${task['id']}');
      if (!mounted) return;
      _snack('Tâche supprimée');
      await _load();
    } catch (e) {
      if (mounted) _snack(errorMessage(e));
    }
  }

  Future<void> _openForm([Map<String, dynamic>? task]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    if (ok == true) _load();
  }

  Future<void> _startTask(Map<String, dynamic> task) async {
    final timer = context.read<TimerProvider>();
    await timer.load();

    if (!mounted) return;

    if (timer.hasSession) {
      _snack('Une séance est déjà en cours (onglet Timer).');
      return;
    }

    final est = (task['estimatedMinutes'] as num).toInt();
    final target = est < 1 ? 1 : (est > 720 ? 720 : est);

    await timer.start(
      'Focus',
      task['subjectId'] as String?,
      target,
      task['id'] as String,
    );

    if (!mounted) return;

    if (timer.hasSession) {
      Navigator.pop(context);
      widget.onStarted();
    } else {
      _snack(timer.error ?? 'Impossible de démarrer la séance.');
    }
  }

  Widget _sectionTitle(String title, {String? subtitle, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.045)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(color: _muted, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: _mint),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(Map<String, dynamic> task) {
    final done = task['isDone'] == true;
    final overdue = task['isOverdue'] == true;
    final priority = task['priority'] as String;
    final spent = (task['spentMinutes'] as num).toInt();
    final estimated = (task['estimatedMinutes'] as num).toInt();
    final color = _prioColor(priority);

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: overdue && !done
              ? _coral.withOpacity(0.32)
              : Colors.white.withOpacity(0.045),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _toggle(task),
              child: Container(
                width: 27,
                height: 27,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: done ? _mint : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: done ? _mint : _muted.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check, color: _navy, size: 19)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task['title'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? _muted : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(
                        Icons.book_outlined,
                        color: _blue,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${task['subjectName'] ?? 'Sans matière'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 13,
                        color: overdue && !done ? _coral : _muted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _fmt(_due(task)),
                        style: TextStyle(
                          color: overdue && !done ? _coral : _muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: [
                      _tag(
                        _prioLabel(priority),
                        color,
                        Icons.flag_rounded,
                      ),
                      _tag(
                        '$spent/$estimated min',
                        _blue,
                        Icons.timer_outlined,
                      ),
                      if (overdue && !done)
                        _tag('En retard', _coral, Icons.warning_amber_rounded),
                      if (done)
                        _tag('Terminée', _mint, Icons.check_circle_outline),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Column(
              children: [
                if (!done)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Étudier',
                    onPressed: () => _startTask(task),
                    icon: const Icon(
                      Icons.play_circle_fill_rounded,
                      color: _mint,
                      size: 27,
                    ),
                  ),
                PopupMenuButton<String>(
                  tooltip: 'Options',
                  icon: const Icon(Icons.more_vert, color: _muted),
                  color: _surfaceLight,
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openForm(task);
                    } else if (value == 'delete') {
                      _delete(task);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 9),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: _coral, size: 18),
                          SizedBox(width: 9),
                          Text('Supprimer'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.11),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _todoTab() {
    final open = _tasks.where((t) => t['isDone'] != true).toList();
    final late = open.where((t) => t['isOverdue'] == true).toList();
    final upcoming = open.where((t) => t['isOverdue'] != true).toList();
    final completed = _tasks.where((t) => t['isDone'] == true).length;

    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF203B4B), Color(0xFF19273B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _mint.withOpacity(0.16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: _gold, size: 19),
                    SizedBox(width: 8),
                    Text(
                      'YOUR STUDY PLAN',
                      style: TextStyle(
                        color: _mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Organisez vos objectifs.',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Chaque petite étape vous rapproche de la réussite.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _summaryCard(
                      'À faire',
                      '${open.length}',
                      Icons.pending_actions_rounded,
                      _gold,
                    ),
                    const SizedBox(width: 9),
                    _summaryCard(
                      'En retard',
                      '${late.length}',
                      Icons.warning_amber_rounded,
                      _coral,
                    ),
                    const SizedBox(width: 9),
                    _summaryCard(
                      'Terminées',
                      '$completed',
                      Icons.check_circle_outline,
                      _mint,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: _coral)),
            const SizedBox(height: 12),
          ],
          if (late.isNotEmpty) ...[
            _sectionTitle(
              'En retard',
              subtitle: '${late.length} tâche(s) nécessitent votre attention',
              trailing: _tag('${late.length}', _coral, Icons.warning_rounded),
            ),
            for (final task in late) _tile(task),
            const SizedBox(height: 15),
          ],
          _sectionTitle(
            'À venir',
            subtitle: '${upcoming.length} tâche(s) à réaliser',
          ),
          if (upcoming.isEmpty)
            _emptyState(
              'Tout est sous contrôle !',
              'Aucune tâche à venir. Ajoutez un nouvel objectif pour continuer.',
              Icons.task_alt_rounded,
            ),
          for (final task in upcoming) _tile(task),
        ],
      ),
    );
  }

  Widget _calendarTab() {
    final day = _tasks.where((task) {
      final d = _due(task);
      return d.year == _selected.year &&
          d.month == _selected.month &&
          d.day == _selected.day;
    }).toList();

    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 15, 18, 100),
        children: [
          _sectionTitle(
            'Votre calendrier',
            subtitle: 'Choisissez une date pour voir vos tâches',
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                      primary: _mint,
                      onPrimary: _navy,
                      surface: _surface,
                      onSurface: Colors.white,
                    ),
              ),
              child: CalendarDatePicker(
                initialDate: _selected,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
                onDateChanged: (d) => setState(() => _selected = d),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(
            '${_two(_selected.day)}/${_two(_selected.month)}/${_selected.year}',
            subtitle: '${day.length} tâche(s) programmée(s)',
            trailing: _tag(
              '${day.length}',
              _mint,
              Icons.event_available_rounded,
            ),
          ),
          if (day.isEmpty)
            _emptyState(
              'Journée libre',
              'Aucune tâche programmée pour cette date.',
              Icons.event_busy_rounded,
            ),
          for (final task in day) _tile(task),
        ],
      ),
    );
  }

  Widget _doneTab() {
    final done = _tasks.where((t) => t['isDone'] == true).toList();

    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
        children: [
          _sectionTitle(
            'Tâches terminées',
            subtitle: 'Tous vos objectifs accomplis',
          ),
          if (done.isEmpty)
            _emptyState(
              'Votre progression commence ici',
              'Les tâches que vous terminez apparaîtront dans cette section.',
              Icons.emoji_events_outlined,
            ),
          for (final task in done) _tile(task),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _navy,
        appBar: AppBar(
          backgroundColor: _navy,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 20,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Planificateur',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 2),
              Text(
                'Planifiez. Concentrez-vous. Réussissez.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Actualiser',
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, color: _mint),
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const TabBar(
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: _mint,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                labelColor: _navy,
                unselectedLabelColor: _muted,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
                tabs: [
                  Tab(
                    icon: Icon(Icons.checklist_rounded, size: 17),
                    text: 'À faire',
                  ),
                  Tab(
                    icon: Icon(Icons.calendar_month_rounded, size: 17),
                    text: 'Calendrier',
                  ),
                  Tab(
                    icon: Icon(Icons.task_alt_rounded, size: 17),
                    text: 'Terminées',
                  ),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          backgroundColor: _mint,
          foregroundColor: _navy,
          elevation: 5,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Nouvelle tâche',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _mint),
              )
            : TabBarView(
                children: [
                  _todoTab(),
                  _calendarTab(),
                  _doneTab(),
                ],
              ),
      ),
    );
  }
}

// ------------------------------------------------------- Formulaire

class TaskFormScreen extends StatefulWidget {
  final Map<String, dynamic>? task;
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _minutes;

  List<Map<String, dynamic>> _subjects = [];
  String? _subjectId;
  late DateTime _date;
  late TimeOfDay _time;
  String _priority = 'Medium';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    final task = widget.task;
    _title = TextEditingController(
      text: (task?['title'] as String?) ?? '',
    );

    if (task != null) {
      final d = _due(task);
      _date = DateTime(d.year, d.month, d.day);
      _time = TimeOfDay(hour: d.hour, minute: d.minute);
      _priority = task['priority'] as String;
      _subjectId = task['subjectId'] as String?;
      _minutes = TextEditingController(
        text: '${task['estimatedMinutes']}',
      );
    } else {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _date = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      _time = const TimeOfDay(hour: 18, minute: 0);
      _minutes = TextEditingController(text: '45');
    }

    _loadSubjects();
  }

  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    try {
      final r = await Api.instance.dio.get('/api/subjects');
      if (!mounted) return;
      setState(() {
        _subjects = List<Map<String, dynamic>>.from(
          (r.data as List).map((e) => Map<String, dynamic>.from(e)),
        );
        if (!_subjects.any((s) => s['id'] == _subjectId)) {
          _subjectId = null;
        }
      });
    } catch (_) {}
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: _mint,
                  onPrimary: _navy,
                  surface: _surface,
                  onSurface: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: _mint,
                  onPrimary: _navy,
                  surface: _surface,
                  onSurface: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (t != null) setState(() => _time = t);
  }

  Widget _fieldLabel(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, color: _mint, size: 17),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint, {IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted, fontSize: 13),
      prefixIcon: icon == null ? null : Icon(icon, color: _mint, size: 19),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _mint, width: 1.3),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final due = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    ).toUtc();

    final body = {
      'title': _title.text.trim(),
      'subjectId': _subjectId,
      'dueAt': due.toIso8601String(),
      'estimatedMinutes': int.parse(_minutes.text),
      'priority': _priority,
    };

    try {
      if (widget.task == null) {
        await Api.instance.dio.post('/api/tasks', data: body);
      } else {
        await Api.instance.dio.put(
          '/api/tasks/${widget.task!['id']}',
          data: body,
        );
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _busy = false;
      });
    }
  }

  Widget _dateTimeButton({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: _mint, size: 17),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText = '${_two(_date.day)}/${_two(_date.month)}/${_date.year}';
    final timeText = '${_two(_time.hour)}:${_two(_time.minute)}';

    return Scaffold(
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        surfaceTintColor: Colors.transparent,
        title: Text(
          widget.task == null ? 'Nouvelle tâche' : 'Modifier la tâche',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            children: [
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF203B4B), _surface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _mint.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.edit_calendar_rounded,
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
                            'Un nouvel objectif',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Organisez votre prochaine séance.',
                            style: TextStyle(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _fieldLabel('Titre de la tâche', Icons.title_rounded),
              TextFormField(
                controller: _title,
                style: const TextStyle(color: Colors.white),
                decoration: _decoration(
                  'Ex : Réviser le chapitre 3',
                  icon: Icons.edit_note_rounded,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ce champ est obligatoire'
                    : null,
              ),
              const SizedBox(height: 21),
              _fieldLabel('Matière', Icons.menu_book_rounded),
              DropdownButtonFormField<String?>(
                value: _subjectId,
                dropdownColor: _surfaceLight,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _decoration('Choisir une matière'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Sans matière'),
                  ),
                  ..._subjects.map(
                    (s) => DropdownMenuItem<String?>(
                      value: s['id'] as String,
                      child: Text(s['name'] as String),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _subjectId = v),
              ),
              const SizedBox(height: 21),
              _fieldLabel('Date et heure', Icons.schedule_rounded),
              Row(
                children: [
                  _dateTimeButton(
                    label: 'Date',
                    value: dateText,
                    icon: Icons.calendar_month_rounded,
                    onTap: _pickDate,
                  ),
                  const SizedBox(width: 11),
                  _dateTimeButton(
                    label: 'Heure',
                    value: timeText,
                    icon: Icons.access_time_rounded,
                    onTap: _pickTime,
                  ),
                ],
              ),
              const SizedBox(height: 21),
              _fieldLabel('Durée estimée', Icons.timer_outlined),
              TextFormField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _decoration(
                  'Ex : 45',
                  icon: Icons.hourglass_bottom_rounded,
                ),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n == null || n < 1 || n > 720)
                      ? 'Entrez une durée entre 1 et 720 minutes'
                      : null;
                },
              ),
              const SizedBox(height: 21),
              _fieldLabel('Priorité', Icons.flag_rounded),
              Row(
                children: [
                  _priorityButton('Low', 'Basse', _mint),
                  const SizedBox(width: 8),
                  _priorityButton('Medium', 'Moyenne', _gold),
                  const SizedBox(width: 8),
                  _priorityButton('High', 'Haute', _coral),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: _coral.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: _coral, fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _mint,
                    foregroundColor: _navy,
                    disabledBackgroundColor: _muted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _busy
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _navy,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(
                    _busy ? 'Enregistrement...' : 'Enregistrer la tâche',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priorityButton(String value, String label, Color color) {
    final selected = _priority == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.16) : _surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? color : Colors.white.withOpacity(0.05),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: color,
                size: 18,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? color : _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
