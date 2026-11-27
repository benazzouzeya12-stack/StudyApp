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

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  static const Color navy = Color(0xFF101C2C);
  static const Color navyLight = Color(0xFF192A3D);
  static const Color mint = Color(0xFF55E6C1);
  static const Color muted = Color(0xFF91A4B7);
  static const Color panel = Color(0xFF1B2B3D);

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
    final tz = {
      'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
    };

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final c = await Api.instance.dio.post(
        '/api/achievements/check',
        queryParameters: tz,
      );

      final fresh = c.data as List;

      final r = await Api.instance.dio.get(
        '/api/achievements',
        queryParameters: tz,
      );

      await auth.refreshProfile();

      if (!mounted) return;

      setState(() {
        _items = List<Map<String, dynamic>>.from(
          (r.data as List).map(
            (e) => Map<String, dynamic>.from(e),
          ),
        );
        _loading = false;
        _error = null;
      });

      if (fresh.isNotEmpty) {
        final text =
            fresh.map((b) => '${b['name']} (+${b['xpReward']} XP)').join(', ');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF203B3A),
            behavior: SnackBarBehavior.floating,
            content: Text('Nouveau badge : $text'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = errorMessage(e);
        _loading = false;
      });
    }
  }

  Widget _levelCard(Map<String, dynamic> user) {
    final xp = ((user['xp'] ?? 0) as num).toInt();
    final level = ((user['level'] ?? 1) as num).toInt();
    final inLevel = xp % 100;
    final progress = inLevel / 100;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF203B4B),
            Color(0xFF172C3D),
            Color(0xFF142538),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: mint.withOpacity(0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 20,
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
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: mint.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: mint,
                  size: 29,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR LEVEL',
                      style: TextStyle(
                        color: mint.withOpacity(0.9),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Niveau $level',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.stars_rounded,
                color: Color(0xFFFFD166),
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progression du niveau',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Text(
                '$inLevel / 100 XP',
                style: const TextStyle(
                  color: mint,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: Colors.white.withOpacity(0.10),
              valueColor: const AlwaysStoppedAnimation<Color>(mint),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: Color(0xFFFFD166),
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '$xp XP au total',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                '${100 - inLevel} XP pour le niveau ${level + 1}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(Map<String, dynamic> b) {
    final earned = b['earned'] == true;
    final requiredValue = ((b['requiredValue'] ?? 1) as num).toInt();
    final current = ((b['current'] ?? 0) as num).toInt();
    final safeRequired = requiredValue <= 0 ? 1 : requiredValue;
    final progress = (current / safeRequired).clamp(0.0, 1.0);
    final code = b['code']?.toString() ?? '';
    final icon = _icons[code] ?? Icons.military_tech_rounded;
    final xpReward = b['xpReward'] ?? 0;
    final name = b['name']?.toString() ?? 'Badge';
    final description = b['description']?.toString() ?? '';
    final unit = _units[code] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              earned ? mint.withOpacity(0.30) : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: earned
                  ? mint.withOpacity(0.15)
                  : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: earned
                    ? mint.withOpacity(0.25)
                    : Colors.white.withOpacity(0.05),
              ),
            ),
            child: Icon(
              icon,
              color: earned ? mint : muted,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          color: earned ? Colors.white : Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (earned)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: mint,
                        size: 19,
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 13),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: earned ? 1 : progress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      earned ? mint : const Color(0xFF4D8190),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        earned
                            ? 'Obtenu ! (+$xpReward XP)'
                            : '${current > safeRequired ? safeRequired : current} / $safeRequired $unit',
                        style: TextStyle(
                          color: earned ? mint : muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!earned)
                      Text(
                        '+$xpReward XP',
                        style: const TextStyle(
                          color: Color(0xFFFFD166),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 24),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: mint.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: mint, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: muted,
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

  Widget _errorCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3A252B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.redAccent.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: _load,
            icon: const Icon(
              Icons.refresh_rounded,
              color: mint,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: mint,
        ),
      );
    }

    if (user == null) {
      return const Center(
        child: Text(
          'Utilisateur introuvable',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final earnedCount = _items.where((b) => b['earned'] == true).length;
    final totalCount = _items.length;
    final lockedCount = totalCount - earnedCount;

    return Container(
      color: navy,
      child: RefreshIndicator(
        color: mint,
        backgroundColor: navyLight,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Achievements',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Chaque effort mérite une récompense.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: mint.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: mint,
                    size: 25,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _levelCard(user),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    '$earnedCount',
                    'Obtenus',
                    Icons.check_circle_outline_rounded,
                    mint,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    '$lockedCount',
                    'À débloquer',
                    Icons.lock_outline_rounded,
                    const Color(0xFFFFD166),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    '$totalCount',
                    'Total',
                    Icons.military_tech_rounded,
                    const Color(0xFF8FA9FF),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 18),
              _errorCard(),
            ],
            _sectionHeader(
              'Collection de badges',
              'Continue à étudier pour débloquer les récompenses.',
              Icons.workspace_premium_rounded,
            ),
            if (_items.isEmpty && _error == null)
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      color: muted,
                      size: 42,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Aucun badge disponible',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Reviens après ta prochaine session !',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            for (final b in _items) _badge(b),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: _load,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: mint,
                  size: 18,
                ),
                label: const Text(
                  'Actualiser les badges',
                  style: TextStyle(
                    color: mint,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
