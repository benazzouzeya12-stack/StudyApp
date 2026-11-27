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

  static const Color _bg = Color(0xFF080F1E);
  static const Color _card = Color(0xFF111D30);
  static const Color _mint = Color(0xFF35E0C1);
  static const Color _coral = Color(0xFFFF806D);
  static const Color _white = Color(0xFFF7FAFC);
  static const Color _muted = Color(0xFF8795AA);

  static const List<Color> _colors = [
    Color(0xFF35E0C1),
    Color(0xFF6C8CFF),
    Color(0xFFFF806D),
    Color(0xFFFFC66D),
    Color(0xFFB58AFF),
    Color(0xFF53C99B),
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

      final s = await Api.instance.dio.get(
        '/api/statistics/dashboard',
        queryParameters: {'tzOffsetMinutes': offset},
      );

      final h = await Api.instance.dio.get(
        '/api/sessions/history',
        queryParameters: {'pageSize': 20},
      );

      if (!mounted) return;

      setState(() {
        _stats = Map<String, dynamic>.from(s.data);
        _history = List<Map<String, dynamic>>.from(
          (h.data as List).map(
            (e) => Map<String, dynamic>.from(e),
          ),
        );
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

  Widget _panel({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withOpacity(0.055),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _mint.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.analytics_rounded,
            color: _mint,
            size: 26,
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Statistics',
                style: TextStyle(
                  color: _white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Track your progress and improve.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _load,
          icon: const Icon(
            Icons.refresh_rounded,
            color: _mint,
          ),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    Color accent,
    String subtitle,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.055),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                Icon(
                  Icons.trending_up_rounded,
                  color: accent.withOpacity(0.65),
                  size: 19,
                ),
              ],
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  color: _white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                color: accent,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: _mint, size: 21),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barChart(List days) {
    if (days.isEmpty) {
      return const Center(
        child: Text(
          'No activity yet.',
          style: TextStyle(color: _muted),
        ),
      );
    }

    final mins = days
        .map((d) => _int(d['seconds']) / 60.0)
        .toList();

    final maxV = mins.fold<double>(
      0,
      (a, b) => a > b ? a : b,
    );

    final labels = tr('DAYS').split(',');

    return SizedBox(
      height: 190,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxV == 0 ? 10 : maxV * 1.25,
          minY: 0,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxV > 0 ? maxV / 4 : 2,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Colors.white.withOpacity(0.055),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => const Color(0xFF25344A),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.round()} min',
                  const TextStyle(
                    color: _white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();

                  if (i < 0 || i >= days.length) {
                    return const SizedBox();
                  }

                  final wd = DateTime.parse(
                    days[i]['date'],
                  ).weekday;

                  final label = wd - 1 < labels.length
                      ? labels[wd - 1].trim()
                      : '';

                  return Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < mins.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: mins[i],
                    width: 19,
                    color: _mint,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(7),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxV == 0 ? 10 : maxV * 1.25,
                      color: Colors.white.withOpacity(0.035),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _pieChart(List subjects) {
    final total = subjects.fold<int>(
      0,
      (a, s) => a + _int(s['seconds']),
    );

    if (total == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Text(
            'No validated sessions yet.',
            style: TextStyle(color: _muted),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 185,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 43,
              sectionsSpace: 3,
              sections: [
                for (var i = 0; i < subjects.length; i++)
                  PieChartSectionData(
                    value: _int(subjects[i]['seconds']).toDouble(),
                    color: _colors[i % _colors.length],
                    title: '${(_int(subjects[i]['seconds']) * 100 / total).round()}%',
                    radius: 54,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        for (var i = 0; i < subjects.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: _colors[i % _colors.length],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    subjects[i]['name'] as String,
                    style: const TextStyle(
                      color: _white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  _dur(_int(subjects[i]['seconds'])),
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _historyItem(Map<String, dynamic> h, int index) {
    final valid = h['isValid'] == true;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: (valid ? _mint : _coral).withOpacity(0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                valid
                    ? Icons.check_circle_rounded
                    : Icons.cancel_outlined,
                color: valid ? _mint : _coral,
                size: 20,
              ),
            ),
            if (index != _history.length - 1)
              Container(
                width: 1,
                height: 43,
                color: Colors.white.withOpacity(0.08),
              ),
          ],
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${h['subjectName'] ?? 'Sans matiere'}',
                  style: const TextStyle(
                    color: _white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${h['mode']}  •  ${_date(h['startedAt'])}',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 13,
                      color: valid ? _mint : _muted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _dur(_int(h['elapsedSeconds'])),
                      style: TextStyle(
                        color: valid ? _mint : _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      valid ? 'Validated' : 'Not counted',
                      style: TextStyle(
                        color: valid ? _mint : _coral,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _mint),
      );
    }

    if (_stats == null) {
      return Container(
        color: _bg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: _coral,
                  size: 45,
                ),
                const SizedBox(height: 15),
                Text(
                  _error ?? 'Une erreur est survenue',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _white),
                ),
                const SizedBox(height: 15),
                FilledButton(
                  onPressed: _load,
                  style: FilledButton.styleFrom(
                    backgroundColor: _mint,
                    foregroundColor: _bg,
                  ),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final s = _stats!;
    final subjects = s['bySubject'] as List;
    final days = s['last7Days'] as List;

    return Container(
      color: _bg,
      child: SafeArea(
        child: RefreshIndicator(
          color: _mint,
          backgroundColor: _card,
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 35),
            children: [
              _header(),

              const SizedBox(height: 27),

              const Text(
                'OVERVIEW',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  _statCard(
                    "Today's Study",
                    _dur(_int(s['todaySeconds'])),
                    Icons.today_rounded,
                    _mint,
                    'Daily progress',
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    'Last 7 Days',
                    _dur(_int(s['weekSeconds'])),
                    Icons.date_range_rounded,
                    const Color(0xFF6C8CFF),
                    'Weekly activity',
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  _statCard(
                    'Total Time',
                    _dur(_int(s['totalSeconds'])),
                    Icons.timer_rounded,
                    const Color(0xFFFFC66D),
                    'All your sessions',
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    'Sessions',
                    '${_int(s['sessionsCount'])}',
                    Icons.event_available_rounded,
                    const Color(0xFFB58AFF),
                    'Study sessions',
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  _statCard(
                    'Average',
                    _dur(_int(s['averageSeconds'])),
                    Icons.timelapse_rounded,
                    const Color(0xFF53C99B),
                    'Per session',
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    'Study Streak',
                    '${_int(s['streakDays'])} days',
                    Icons.local_fire_department_rounded,
                    _coral,
                    'Keep it going!',
                  ),
                ],
              ),

              const SizedBox(height: 30),

              _sectionTitle(
                'Weekly Activity',
                'Your study time over the last 7 days',
                Icons.bar_chart_rounded,
              ),

              _panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dur(_int(s['weekSeconds'])),
                      style: const TextStyle(
                        color: _mint,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Total study time this week',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _barChart(days),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              _sectionTitle(
                'Study Distribution',
                'Time spent on each subject',
                Icons.pie_chart_rounded,
              ),

              _panel(
                child: subjects.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(15),
                        child: Center(
                          child: Text(
                            'Pas encore de séance validée.',
                            style: TextStyle(color: _muted),
                          ),
                        ),
                      )
                    : _pieChart(subjects),
              ),

              const SizedBox(height: 28),

              _sectionTitle(
                'Recent Sessions',
                'Your latest study activities',
                Icons.history_rounded,
              ),

              _panel(
                child: _history.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(15),
                          child: Text(
                            'Aucune séance pour le moment.',
                            style: TextStyle(color: _muted),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < _history.length; i++)
                            _historyItem(_history[i], i),
                        ],
                      ),
              ),

              const SizedBox(height: 25),

              Center(
                child: Text(
                  'KEEP GOING. EVERY MINUTE COUNTS.',
                  style: TextStyle(
                    color: _muted.withOpacity(0.7),
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
