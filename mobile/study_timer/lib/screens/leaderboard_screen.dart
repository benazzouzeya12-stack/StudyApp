import 'package:flutter/material.dart'
    hide
        Text,
        TextField,
        TextFormField,
        DropdownButtonFormField,
        Tab,
        NavigationDestination;
import '../i18n.dart';
import '../api.dart';

const Color _bg = Color(0xFF0B1220);
const Color _surface = Color(0xFF151F30);
const Color _surface2 = Color(0xFF1C293B);
const Color _mint = Color(0xFF62E6C1);
const Color _muted = Color(0xFF91A1B7);
const Color _gold = Color(0xFFFFC857);

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _period = 'weekly';
  List<Map<String, dynamic>> _top = [];
  Map<String, dynamic>? _me;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    try {
      final r = await Api.instance.dio.get(
        '/api/leaderboard/$_period',
        queryParameters: {
          'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
        },
      );

      if (!mounted) return;

      final topData = r.data['top'] as List? ?? [];
      final meData = r.data['me'];

      setState(() {
        _top = topData.map((e) => Map<String, dynamic>.from(e)).toList();

        _me = meData is Map ? Map<String, dynamic>.from(meData) : null;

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

  String _dur(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return h > 0 ? '${h}h ${m}min' : '$m min';
  }

  int _number(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Color _medal(int rank) {
    switch (rank) {
      case 1:
        return _gold;
      case 2:
        return const Color(0xFFB8C4D3);
      case 3:
        return const Color(0xFFCD8D65);
      default:
        return _surface2;
    }
  }

  IconData _medalIcon(int rank) {
    switch (rank) {
      case 1:
        return Icons.emoji_events_rounded;
      case 2:
        return Icons.workspace_premium_rounded;
      case 3:
        return Icons.military_tech_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  String get _periodLabel {
    switch (_period) {
      case 'monthly':
        return 'Ce mois';
      case 'all':
        return 'Tout le temps';
      default:
        return 'Cette semaine';
    }
  }

  void _changePeriod(String period) {
    if (_period == period) return;

    setState(() {
      _period = period;
    });

    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Classement',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded, color: _mint),
            tooltip: 'Actualiser',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildPeriodSelector(),
          if (_me != null && !_loading) _buildMyRank(),
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B3543),
            Color(0xFF142638),
            Color(0xFF172235),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _mint.withOpacity(0.18),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: _gold,
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'STUDY CHAMPIONS',
                      style: TextStyle(
                        color: _mint.withOpacity(0.95),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Qui est le\\nmeilleur étudiant ?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Découvre les meilleurs et dépasse tes limites.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 82,
            width: 82,
            decoration: BoxDecoration(
              color: _gold.withOpacity(0.10),
              shape: BoxShape.circle,
              border: Border.all(
                color: _gold.withOpacity(0.25),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: _gold,
              size: 43,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    final periods = [
      {'value': 'weekly', 'label': 'Semaine'},
      {'value': 'monthly', 'label': 'Mois'},
      {'value': 'all', 'label': 'Général'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: periods.map((period) {
          final selected = _period == period['value'];

          return Expanded(
            child: GestureDetector(
              onTap: () => _changePeriod(period['value']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? _mint : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  period['label']!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? _bg : _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMyRank() {
    final rank = _number(_me?['rank']);
    final minutes = _number(_me?['minutes']);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _mint.withOpacity(0.17),
            _mint.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _mint.withOpacity(0.28),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: _mint.withOpacity(0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_pin_circle_rounded,
              color: _mint,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TON CLASSEMENT',
                  style: TextStyle(
                    color: _mint,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  rank > 0 ? 'Ta position : #$rank' : 'Pas encore classé',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _dur(minutes),
                style: const TextStyle(
                  color: _mint,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Temps étudié',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: _mint),
      );
    }

    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: _error != null
          ? _buildError()
          : _top.isEmpty
              ? _buildEmpty()
              : _buildRanking(),
    );
  }

  Widget _buildError() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 90),
        Icon(
          Icons.cloud_off_rounded,
          size: 55,
          color: Colors.redAccent.withOpacity(0.8),
        ),
        const SizedBox(height: 16),
        const Text(
          'Impossible de charger le classement',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Réessayer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _mint,
              foregroundColor: _bg,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 85),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 120),
          height: 80,
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Icon(
            Icons.leaderboard_rounded,
            color: _mint,
            size: 38,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Le classement est vide',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Personne n’a encore étudié sur ${_periodLabel.toLowerCase()}.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _muted,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Sois le premier à apparaître ici ! 🚀',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _mint,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildRanking() {
    final podiumUsers = _top.take(3).toList();
    final remainingUsers = _top.skip(3).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 28),
      children: [
        Row(
          children: [
            const Text(
              'TOP PERFORMERS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: _mint.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_top.length} étudiants',
                style: const TextStyle(
                  color: _mint,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _buildPodium(podiumUsers),
        if (remainingUsers.isNotEmpty) ...[
          const SizedBox(height: 28),
          const Text(
            'LE CLASSEMENT',
            style: TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          ...remainingUsers.map(_buildRankCard),
        ],
      ],
    );
  }

  Widget _buildPodium(List<Map<String, dynamic>> users) {
    if (users.isEmpty) return const SizedBox.shrink();

    final first = users.isNotEmpty ? users[0] : null;
    final second = users.length > 1 ? users[1] : null;
    final third = users.length > 2 ? users[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (second != null) Expanded(child: _buildPodiumItem(second, 2, 92)),
        if (first != null) Expanded(child: _buildPodiumItem(first, 1, 125)),
        if (third != null) Expanded(child: _buildPodiumItem(third, 3, 78)),
      ],
    );
  }

  Widget _buildPodiumItem(
    Map<String, dynamic> user,
    int rank,
    double height,
  ) {
    final color = _medal(rank);
    final username = user['username']?.toString() ?? 'Étudiant';
    final minutes = _number(user['minutes']);
    final isMe = user['isMe'] == true;

    return Column(
      children: [
        Icon(
          _medalIcon(rank),
          color: color,
          size: rank == 1 ? 29 : 23,
        ),
        const SizedBox(height: 8),
        Container(
          height: rank == 1 ? 64 : 52,
          width: rank == 1 ? 64 : 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.13),
            border: Border.all(
              color: color,
              width: rank == 1 ? 3 : 2,
            ),
          ),
          child: Center(
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : '?',
              style: TextStyle(
                color: color,
                fontSize: rank == 1 ? 25 : 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isMe ? '$username (moi)' : username,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isMe ? _mint : Colors.white,
            fontSize: rank == 1 ? 12 : 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _dur(minutes),
          style: const TextStyle(
            color: _muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(13),
            ),
            border: Border.all(
              color: color.withOpacity(0.35),
            ),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                color: color,
                fontSize: rank == 1 ? 25 : 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRankCard(Map<String, dynamic> user) {
    final rank = _number(user['rank']);
    final level = _number(user['level']);
    final minutes = _number(user['minutes']);
    final username = user['username']?.toString() ?? 'Étudiant';
    final isMe = user['isMe'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFF183A3A) : _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color:
              isMe ? _mint.withOpacity(0.45) : Colors.white.withOpacity(0.045),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: _surface2,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? '$username (moi)' : username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isMe ? _mint : Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      color: _gold,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Niveau $level',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _dur(minutes),
                style: TextStyle(
                  color: isMe ? _mint : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Étudiées',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
