import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import '../api.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, dynamic>? _stats;
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;
  String? _error;

  static const _colors = [
    Colors.indigo, Colors.teal, Colors.orange,
    Colors.pink, Colors.green, Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _stats == null;
      _error = null;
    });
    try {
      final offset = DateTime.now().timeZoneOffset.inMinutes;
      final s = await Api.instance.dio.get('/api/statistics/dashboard',
          queryParameters: {'tzOffsetMinutes': offset});
      final h = await Api.instance.dio
          .get('/api/sessions/history', queryParameters: {'pageSize': 20});
      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(s.data);
        _history = List<Map<String, dynamic>>.from(
            (h.data as List).map((e) => Map<String, dynamic>.from(e)));
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _loading = false;
      });
    }
  }

  int _int(dynamic v) => (v as num?)?.toInt() ?? 0;

  String _two(int n) => n.toString().padLeft(2, '0');

  String _dur(int s) {
    if (s < 60) return '${s}s';
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}min' : '$m min';
  }

  String _date(String iso) {
    final d = DateTime.parse(iso).toLocal();
    return '${_two(d.day)}/${_two(d.month)} ${_two(d.hour)}:${_two(d.minute)}';
  }

  Widget _card(String label, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 4),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _barChart(List days) {
    final mins = days.map((d) => _int(d['seconds']) / 60.0).toList();
    final maxV = mins.fold<double>(0, (a, b) => a > b ? a : b);
    final labels = tr('DAYS').split(',');
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxV == 0 ? 10 : maxV * 1.2,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= days.length) return const SizedBox();
                  final wd = DateTime.parse(days[i]['date']).weekday;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(labels[wd - 1]),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < mins.length; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: mins[i],
                  width: 18,
                  color: primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _pieChart(List subjects) {
    final total = subjects.fold<int>(0, (a, s) => a + _int(s['seconds']));
    if (total == 0) return const SizedBox();
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 36,
              sectionsSpace: 2,
              sections: [
                for (var i = 0; i < subjects.length; i++)
                  PieChartSectionData(
                    value: _int(subjects[i]['seconds']).toDouble(),
                    color: _colors[i % _colors.length],
                    title: '${(_int(subjects[i]['seconds']) * 100 / total).round()}%',
                    radius: 50,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < subjects.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Container(width: 12, height: 12, color: _colors[i % _colors.length]),
                const SizedBox(width: 8),
                Expanded(child: Text(subjects[i]['name'] as String)),
                Text(_dur(_int(subjects[i]['seconds']))),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_stats == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Erreur', textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Reessayer')),
          ],
        ),
      );
    }
    final s = _stats!;
    final title = Theme.of(context).textTheme.titleMedium;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            _card("Aujourd'hui", _dur(_int(s['todaySeconds'])), Icons.today),
            _card('7 jours', _dur(_int(s['weekSeconds'])), Icons.date_range),
          ]),
          Row(children: [
            _card('Total', _dur(_int(s['totalSeconds'])), Icons.access_time),
            _card('Seances', '${_int(s['sessionsCount'])}', Icons.event_available),
          ]),
          Row(children: [
            _card('Duree moyenne', _dur(_int(s['averageSeconds'])), Icons.timelapse),
            _card('Serie', '${_int(s['streakDays'])} j', Icons.local_fire_department),
          ]),
          const SizedBox(height: 16),
          Text('7 derniers jours (minutes)', style: title),
          const SizedBox(height: 12),
          _barChart(s['last7Days'] as List),
          const SizedBox(height: 24),
          Text('Par matiere', style: title),
          const SizedBox(height: 12),
          if ((s['bySubject'] as List).isEmpty)
            const Text('Pas encore de seance validee.')
          else
            _pieChart(s['bySubject'] as List),
          const SizedBox(height: 24),
          Text('Historique', style: title),
          if (_history.isEmpty) const Text('Aucune seance pour le moment.'),
          for (final h in _history)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                h['isValid'] == true ? Icons.check_circle : Icons.cancel_outlined,
                color: h['isValid'] == true ? Colors.green : Colors.grey,
              ),
              title: Text('${h['subjectName'] ?? 'Sans matiere'} - ${h['mode']}'),
              subtitle: Text(_date(h['startedAt'])),
              trailing: Text(_dur(_int(h['elapsedSeconds']))),
            ),
        ],
      ),
    );
  }
}


