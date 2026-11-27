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
import '../providers/auth_provider.dart';
import '../providers/timer_provider.dart';
import 'badges_screen.dart';
import 'challenges_screen.dart';
import 'friends_screen.dart';
import 'planner_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';
import 'rooms_screen.dart';
import 'sounds_screen.dart';
import 'stats_screen.dart';
import 'timer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const bg = Color(0xFF080F1E);
  static const card = Color(0xFF111D30);
  static const navy = Color(0xFF14233D);
  static const mint = Color(0xFF35E0C1);
  static const coral = Color(0xFFFF806D);
  static const white = Color(0xFFF7FAFC);
  static const muted = Color(0xFF8795AA);

  static const _titles = [
    'Dashboard',
    'Focus Timer',
    'Statistics',
    'Challenges',
    'Achievements',
  ];

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    IconData icon,
    String label,
    String value,
    Color accent,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: Colors.white.withOpacity(.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: accent.withOpacity(.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: accent,
                size: 21,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                color: white,
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(
    IconData icon,
    String title,
    String subtitle,
    Color accent,
    Widget page,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.white.withOpacity(.055),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => page),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  height: 47,
                  width: 47,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: accent,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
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
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: muted,
                  size: 15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcomeCard(String firstName) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B3850),
            Color(0xFF10233D),
            Color(0xFF111D30),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: mint.withOpacity(.17),
        ),
        boxShadow: [
          BoxShadow(
            color: mint.withOpacity(.055),
            blurRadius: 25,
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
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: mint.withOpacity(.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.waving_hand_rounded,
                  color: mint,
                  size: 23,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: mint.withOpacity(.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: mint,
                      size: 7,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'READY TO FOCUS',
                      style: TextStyle(
                        color: mint,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Hello, $firstName!',
            style: const TextStyle(
              color: white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Every minute you invest today brings you closer to your goals.',
            style: TextStyle(
              color: Color(0xFFB4C3D5),
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _index = 1),
              style: ElevatedButton.styleFrom(
                backgroundColor: mint,
                foregroundColor: bg,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text(
                'Start focusing',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelCard(int level, int xp) {
    final progress = (xp % 100) / 100;
    final remaining = 100 - (xp % 100);

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC857).withOpacity(.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.military_tech_rounded,
                  color: Color(0xFFFFC857),
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOUR LEVEL',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Level $level',
                      style: const TextStyle(
                        color: white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$xp XP',
                style: const TextStyle(
                  color: mint,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 21),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: const Color(0xFF29374B),
              valueColor: const AlwaysStoppedAnimation<Color>(mint),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Text(
                'Level progress',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              Text(
                '$remaining XP to next level',
                style: const TextStyle(
                  color: mint,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dashboard(Map<String, dynamic> user) {
    final firstName = user['firstName']?.toString() ?? 'Student';
    final xp = user['xp'] is num ? (user['xp'] as num).toInt() : 0;
    final level = user['level'] is num ? (user['level'] as num).toInt() : 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
      children: [
        _welcomeCard(firstName),
        const SizedBox(height: 27),
        _sectionTitle(
          'Your progress',
          'Keep growing, one session at a time.',
        ),
        Row(
          children: [
            _statCard(
              Icons.bolt_rounded,
              'Total XP',
              '$xp',
              mint,
            ),
            const SizedBox(width: 12),
            _statCard(
              Icons.military_tech_rounded,
              'Current level',
              '$level',
              coral,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _levelCard(level, xp),
        const SizedBox(height: 29),
        _sectionTitle(
          'Quick access',
          'Everything you need in one place.',
        ),
        _featureCard(
          Icons.leaderboard_rounded,
          'Leaderboard',
          'Compare your ranking with others',
          const Color(0xFFFFC857),
          const LeaderboardScreen(),
        ),
        _featureCard(
          Icons.people_alt_rounded,
          'Friends',
          'Connect and study together',
          mint,
          const FriendsScreen(),
        ),
        _featureCard(
          Icons.groups_rounded,
          'Study Rooms',
          'Study with others and chat live',
          const Color(0xFF9B8CFF),
          const RoomsScreen(),
        ),
        _featureCard(
          Icons.event_note_rounded,
          'Study Planner',
          'Organize your tasks and calendar',
          coral,
          PlannerScreen(
            onStarted: () => setState(() => _index = 1),
          ),
        ),
        _featureCard(
          Icons.headphones_rounded,
          'Sounds & Ambience',
          'Rain, forest, white noise and more',
          const Color(0xFF65B8FF),
          const SoundsScreen(),
        ),
        _featureCard(
          Icons.person_rounded,
          'My Profile',
          'Manage your personal information',
          const Color(0xFFFFC857),
          const ProfileScreen(),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: mint.withOpacity(.07),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: mint.withOpacity(.13),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: mint,
                size: 25,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Stay consistent. Your future self will thank you!',
                  style: TextStyle(
                    color: white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(
          child: CircularProgressIndicator(
            color: mint,
          ),
        ),
      );
    }

    final pages = <Widget>[
      _dashboard(user),
      const TimerScreen(),
      const StatsScreen(),
      const ChallengesScreen(),
      const BadgesScreen(),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              height: 35,
              width: 35,
              decoration: BoxDecoration(
                color: mint.withOpacity(.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.timer_rounded,
                color: mint,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            const Text(
              'STUDY TIMER',
              style: TextStyle(
                color: white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.person_outline_rounded,
              color: white,
            ),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: coral,
            ),
            tooltip: 'Logout',
            onPressed: () {
              context.read<TimerProvider>().reset();
              auth.logout();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF101B2D),
        indicatorColor: mint.withOpacity(.14),
        elevation: 0,
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: mint,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(
              Icons.timer_rounded,
              color: mint,
            ),
            label: 'Timer',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
              color: mint,
            ),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(
              Icons.flag_rounded,
              color: mint,
            ),
            label: 'Challenges',
          ),
          NavigationDestination(
            icon: Icon(Icons.military_tech_outlined),
            selectedIcon: Icon(
              Icons.military_tech_rounded,
              color: mint,
            ),
            label: 'Badges',
          ),
        ],
      ),
    );
  }
}
