import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:provider/provider.dart';
import '../api.dart';
import '../providers/timer_provider.dart';

String _two(int n) => n.toString().padLeft(2, '0');

DateTime _due(Map<String, dynamic> t) => DateTime.parse(t['dueAt']).toLocal();

String _fmt(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)} ${_two(d.hour)}:${_two(d.minute)}';

Color _prioColor(String p) =>
    p == 'High' ? Colors.red : (p == 'Medium' ? Colors.orange : Colors.green);

String _prioLabel(String p) =>
    p == 'High' ? 'Haute' : (p == 'Medium' ? 'Moyenne' : 'Basse');

// ------------------------------------------------------------- Liste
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

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _toggle(Map<String, dynamic> t) async {
    try {
      final action = t['isDone'] == true ? 'reopen' : 'complete';
      await Api.instance.dio.post('/api/tasks/${t['id']}/$action');
      _load();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _delete(Map<String, dynamic> t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer "${t['title']}" ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await Api.instance.dio.delete('/api/tasks/${t['id']}');
      _load();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _openForm([Map<String, dynamic>? task]) async {
    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)));
    if (ok == true) _load();
  }

  Future<void> _startTask(Map<String, dynamic> t) async {
    final timer = context.read<TimerProvider>();
    await timer.load();
    if (!mounted) return;
    if (timer.hasSession) {
      _snack('Une seance est deja en cours (onglet Timer).');
      return;
    }
    final est = (t['estimatedMinutes'] as num).toInt();
    final target = est < 1 ? 1 : (est > 720 ? 720 : est);
    await timer.start(
        'Focus', t['subjectId'] as String?, target, t['id'] as String);
    if (!mounted) return;
    if (timer.hasSession) {
      Navigator.pop(context);
      widget.onStarted();
    } else {
      _snack(timer.error ?? 'Impossible de demarrer la seance.');
    }
  }

  Widget _tile(Map<String, dynamic> t) {
    final done = t['isDone'] == true;
    final overdue = t['isOverdue'] == true;
    final prio = t['priority'] as String;
    final spent = (t['spentMinutes'] as num).toInt();
    final est = (t['estimatedMinutes'] as num).toInt();
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Checkbox(value: done, onChanged: (_) => _toggle(t)),
        title: Text(t['title'] as String,
            style: TextStyle(
                decoration: done ? TextDecoration.lineThrough : null)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${t['subjectName'] ?? 'Sans matiere'} - ${_fmt(_due(t))}',
              style: TextStyle(color: overdue ? scheme.error : null),
            ),
            Row(children: [
              Icon(Icons.flag, size: 14, color: _prioColor(prio)),
              const SizedBox(width: 4),
              Text('${_prioLabel(prio)} - $spent/$est min'),
            ]),
          ],
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!done)
              IconButton(
                icon: const Icon(Icons.play_circle_fill),
                tooltip: 'Etudier',
                onPressed: () => _startTask(t),
              ),
            PopupMenuButton<String>(
              onSelected: (v) => v == 'edit' ? _openForm(t) : _delete(t),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Modifier')),
                PopupMenuItem(value: 'delete', child: Text('Supprimer')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _todoTab() {
    final open = _tasks.where((t) => t['isDone'] != true).toList();
    final late = open.where((t) => t['isOverdue'] == true).toList();
    final upcoming = open.where((t) => t['isOverdue'] != true).toList();
    final title = Theme.of(context).textTheme.titleMedium;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (late.isNotEmpty) ...[
            Text('En retard (${late.length})',
                style: title?.copyWith(
                    color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 8),
            for (final t in late) _tile(t),
            const SizedBox(height: 16),
          ],
          Text('A venir (${upcoming.length})', style: title),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            const Text('Aucune tache a venir. Appuie sur + pour en ajouter.'),
          for (final t in upcoming) _tile(t),
        ],
      ),
    );
  }

  Widget _calendarTab() {
    final day = _tasks.where((t) {
      final d = _due(t);
      return d.year == _selected.year &&
          d.month == _selected.month &&
          d.day == _selected.day;
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        CalendarDatePicker(
          initialDate: _selected,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
          onDateChanged: (d) => setState(() => _selected = d),
        ),
        Text(
          '${_two(_selected.day)}/${_two(_selected.month)}/${_selected.year} - ${day.length} tache(s)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (day.isEmpty) const Text('Rien de prevu ce jour.'),
        for (final t in day) _tile(t),
      ],
    );
  }

  Widget _doneTab() {
    final done = _tasks.where((t) => t['isDone'] == true).toList();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (done.isEmpty) const Text('Aucune tache terminee pour le moment.'),
          for (final t in done) _tile(t),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Planificateur'),
          bottom: const TabBar(tabs: [
            Tab(text: 'A faire'),
            Tab(text: 'Calendrier'),
            Tab(text: 'Terminees'),
          ]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Tache'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [_todoTab(), _calendarTab(), _doneTab()]),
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
    final t = widget.task;
    _title = TextEditingController(text: (t?['title'] as String?) ?? '');
    if (t != null) {
      final d = _due(t);
      _date = DateTime(d.year, d.month, d.day);
      _time = TimeOfDay(hour: d.hour, minute: d.minute);
      _priority = t['priority'] as String;
      _subjectId = t['subjectId'] as String?;
      _minutes = TextEditingController(text: '${t['estimatedMinutes']}');
    } else {
      final tom = DateTime.now().add(const Duration(days: 1));
      _date = DateTime(tom.year, tom.month, tom.day);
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
            (r.data as List).map((e) => Map<String, dynamic>.from(e)));
        if (!_subjects.any((s) => s['id'] == _subjectId)) _subjectId = null;
      });
    } catch (_) {}
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final due = DateTime(
        _date.year, _date.month, _date.day, _time.hour, _time.minute)
        .toUtc();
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
        await Api.instance.dio.put('/api/tasks/${widget.task!['id']}', data: body);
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

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_two(_date.day)}/${_two(_date.month)}/${_date.year}';
    final timeText = '${_two(_time.hour)}:${_two(_time.minute)}';
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.task == null ? 'Nouvelle tache' : 'Modifier la tache')),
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
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  value: _subjectId,
                  decoration: const InputDecoration(
                      labelText: 'Matiere', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem<String?>(
                        value: null, child: Text('Sans matiere')),
                    ..._subjects.map((s) => DropdownMenuItem<String?>(
                        value: s['id'] as String,
                        child: Text(s['name'] as String))),
                  ],
                  onChanged: (v) => setState(() => _subjectId = v),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(dateText),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(timeText),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Duree estimee (minutes)',
                      border: OutlineInputBorder()),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return (n == null || n < 1 || n > 720)
                        ? 'Entre 1 et 720'
                        : null;
                  },
                ),
                const SizedBox(height: 16),
                const Text('Priorite'),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Low', label: Text('Basse')),
                    ButtonSegment(value: 'Medium', label: Text('Moyenne')),
                    ButtonSegment(value: 'High', label: Text('Haute')),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (s) =>
                      setState(() => _priority = s.first),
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
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Enregistrer'),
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

