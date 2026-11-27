import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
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
  static const _titles = ['Accueil', 'Timer', 'Statistiques', 'Challenges', 'Badges'];

  Widget _shortcut(IconData icon, String title, String subtitle, Widget page) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user!;
    final xp = (u['xp'] as num).toInt();
    final pages = <Widget>[
      ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Salut ${u['firstName']} !',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Niveau ${u['level']}  -  $xp XP'),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (xp % 100) / 100, minHeight: 8),
          const SizedBox(height: 24),
          _shortcut(Icons.leaderboard, 'Classement',
              'Semaine, mois et general', const LeaderboardScreen()),
          _shortcut(Icons.people, 'Amis',
              'Inviter, accepter, classement entre amis', const FriendsScreen()),
          _shortcut(Icons.groups, 'Study Rooms',
              'Etudie avec les autres, chat en direct', const RoomsScreen()),
          _shortcut(Icons.event_note, 'Planificateur',
              'Taches, calendrier, retards',
              PlannerScreen(onStarted: () => setState(() => _index = 1))),
          _shortcut(Icons.headphones, 'Ambiances sonores',
              'Pluie, foret, bruit blanc, lo-fi...', const SoundsScreen()),
          _shortcut(Icons.person, 'Mon profil',
              'Modifier mes infos, theme sombre', const ProfileScreen()),
        ],
      ),
      const TimerScreen(),
      const StatsScreen(),
      const ChallengesScreen(),
      const BadgesScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profil',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Deconnexion',
            onPressed: () {
              context.read<TimerProvider>().reset();
              auth.logout();
            },
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Accueil'),
          NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'Timer'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Stats'),
          NavigationDestination(
              icon: Icon(Icons.flag_outlined),
              selectedIcon: Icon(Icons.flag),
              label: 'Defis'),
          NavigationDestination(
              icon: Icon(Icons.military_tech_outlined),
              selectedIcon: Icon(Icons.military_tech),
              label: 'Badges'),
        ],
      ),
    );
  }
}





