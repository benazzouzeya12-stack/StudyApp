import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import '../api.dart';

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
      final r = await Api.instance.dio.get('/api/leaderboard/$_period',
          queryParameters: {
            'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes
          });
      if (!mounted) return;
      setState(() {
        _top = List<Map<String, dynamic>>.from(
            (r.data['top'] as List).map((e) => Map<String, dynamic>.from(e)));
        _me = Map<String, dynamic>.from(r.data['me']);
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

  Color _medal(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.blueGrey.shade300;
      case 3:
        return Colors.brown.shade300;
      default:
        return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classement')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'weekly', label: Text('Semaine')),
                ButtonSegment(value: 'monthly', label: Text('Mois')),
                ButtonSegment(value: 'all', label: Text('General')),
              ],
              selected: {_period},
              onSelectionChanged: (s) {
                setState(() => _period = s.first);
                _load();
              },
            ),
          ),
          if (_me != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.person_pin_circle),
                  title: Text('Ton rang : #${_me!['rank']}'),
                  trailing: Text(_dur((_me!['minutes'] as num).toInt()),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_error != null)
                          Text(_error!,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error)),
                        if (_error == null && _top.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: Text(
                              'Personne n\'a encore etudie sur cette periode.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        for (final r in _top)
                          Card(
                            color: r['isMe'] == true
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _medal(r['rank'] as int),
                                child: Text('${r['rank']}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87)),
                              ),
                              title: Text(r['isMe'] == true
                                  ? '${r['username']} (moi)'
                                  : r['username'] as String),
                              subtitle: Text('Niveau ${r['level']}'),
                              trailing: Text(_dur((r['minutes'] as num).toInt()),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

