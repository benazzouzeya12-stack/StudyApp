import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import '../api.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});
  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.instance.dio.get('/api/friends');
      if (!mounted) return;
      setState(() {
        _data = Map<String, dynamic>.from(r.data);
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

  List<Map<String, dynamic>> _list(String key) => List<Map<String, dynamic>>.from(
      ((_data?[key]) as List? ?? []).map((e) => Map<String, dynamic>.from(e)));

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _act(String method, String path, {String? ok}) async {
    try {
      if (method == 'delete') {
        await Api.instance.dio.delete(path);
      } else {
        await Api.instance.dio.post(path);
      }
      if (ok != null) _snack(ok);
      _load();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _confirmRemove(Map<String, dynamic> f) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer ${f['username']} ?'),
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
    if (yes == true) {
      _act('delete', '/api/friends/${f['friendshipId']}', ok: 'Ami supprime');
    }
  }

  Future<void> _showStats(Map<String, dynamic> f) async {
    String body;
    try {
      final r = await Api.instance.dio.get('/api/friends/user/${f['userId']}/stats');
      final d = r.data;
      body = 'Niveau ${d['level']} - ${d['xp']} XP\n\n'
          'Total : ${d['totalMinutes']} min\n'
          '7 derniers jours : ${d['weekMinutes']} min\n'
          'Seances : ${d['sessionsCount']}';
    } catch (e) {
      body = errorMessage(e);
    }
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${f['username']}'),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fermer'))
        ],
      ),
    );
  }

  Widget _avatar(String name) => CircleAvatar(
      child: Text((name.isNotEmpty ? name[0] : '?').toUpperCase()));

  Widget _friendsTab() {
    final friends = _list('friends');
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (_error == null && friends.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Text(
                  'Pas encore d\'amis.\nVa dans l\'onglet Chercher pour en inviter.',
                  textAlign: TextAlign.center),
            ),
          for (final f in friends)
            Card(
              child: ListTile(
                leading: _avatar(f['username'] as String),
                title: Text(f['username'] as String),
                subtitle: Text('Niveau ${f['level']}'),
                onTap: () => _showStats(f),
                trailing: IconButton(
                  icon: const Icon(Icons.person_remove_outlined),
                  tooltip: 'Supprimer',
                  onPressed: () => _confirmRemove(f),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _requestsTab() {
    final received = _list('received');
    final sent = _list('sent');
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text('Recues', style: Theme.of(context).textTheme.titleMedium),
          if (received.isEmpty) const Text('Aucune invitation recue.'),
          for (final f in received)
            Card(
              child: ListTile(
                leading: _avatar(f['username'] as String),
                title: Text(f['username'] as String),
                subtitle: Text('Niveau ${f['level']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      tooltip: 'Accepter',
                      onPressed: () => _act(
                          'post', '/api/friends/${f['friendshipId']}/accept',
                          ok: 'Ami ajoute !'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel_outlined),
                      tooltip: 'Refuser',
                      onPressed: () => _act(
                          'post', '/api/friends/${f['friendshipId']}/decline'),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text('Envoyees', style: Theme.of(context).textTheme.titleMedium),
          if (sent.isEmpty) const Text('Aucune invitation en attente.'),
          for (final f in sent)
            Card(
              child: ListTile(
                leading: _avatar(f['username'] as String),
                title: Text(f['username'] as String),
                subtitle: const Text('En attente'),
                trailing: TextButton(
                  onPressed: () => _act(
                      'delete', '/api/friends/${f['friendshipId']}',
                      ok: 'Invitation annulee'),
                  child: const Text('Annuler'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = _list('received').length;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Amis'),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              const Tab(text: 'Amis'),
              Tab(text: pending > 0 ? 'Demandes ($pending)' : 'Demandes'),
              const Tab(text: 'Chercher'),
              const Tab(text: 'Classement'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [
                _friendsTab(),
                _requestsTab(),
                _SearchTab(onChanged: _load),
                const _BoardTab(),
              ]),
      ),
    );
  }
}

// ----------------------------------------------------------- Recherche
class _SearchTab extends StatefulWidget {
  final VoidCallback onChanged;
  const _SearchTab({required this.onChanged});
  @override
  State<_SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<_SearchTab> {
  final _c = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  String? _msg;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _c.text.trim();
    if (q.length < 2) {
      setState(() => _msg = 'Ecris au moins 2 caracteres.');
      return;
    }
    setState(() {
      _loading = true;
      _msg = null;
    });
    try {
      final r = await Api.instance.dio
          .get('/api/friends/search', queryParameters: {'q': q});
      final list = List<Map<String, dynamic>>.from(
          (r.data as List).map((e) => Map<String, dynamic>.from(e)));
      if (!mounted) return;
      setState(() {
        _results = list;
        _loading = false;
        if (list.isEmpty) _msg = 'Aucun utilisateur trouve.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _msg = errorMessage(e);
        _loading = false;
      });
    }
  }

  Future<void> _invite(Map<String, dynamic> u) async {
    try {
      await Api.instance.dio
          .post('/api/friends/invite', data: {'username': u['username']});
      widget.onChanged();
      await _search();
    } catch (e) {
      if (mounted) setState(() => _msg = errorMessage(e));
    }
  }

  Widget _trailing(Map<String, dynamic> u) {
    switch (u['relation']) {
      case 'friend':
        return const Icon(Icons.check_circle, color: Colors.green);
      case 'sent':
        return const Text('Envoyee');
      case 'received':
        return FilledButton(
            onPressed: () => _invite(u), child: const Text('Accepter'));
      default:
        return FilledButton.tonal(
            onPressed: () => _invite(u), child: const Text('Inviter'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _c,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          decoration: InputDecoration(
            labelText: 'Pseudonyme',
            border: const OutlineInputBorder(),
            suffixIcon:
                IconButton(icon: const Icon(Icons.search), onPressed: _search),
          ),
        ),
        const SizedBox(height: 12),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_msg != null) Text(_msg!, textAlign: TextAlign.center),
        for (final u in _results)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  child: Text((u['username'] as String)[0].toUpperCase())),
              title: Text(u['username'] as String),
              subtitle: Text('Niveau ${u['level']}'),
              trailing: _trailing(u),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------- Classement des amis
class _BoardTab extends StatefulWidget {
  const _BoardTab();
  @override
  State<_BoardTab> createState() => _BoardTabState();
}

class _BoardTabState extends State<_BoardTab> {
  String _period = 'weekly';
  List<Map<String, dynamic>> _rows = [];
  int _hidden = 0;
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
      final r = await Api.instance.dio.get('/api/friends/leaderboard/$_period',
          queryParameters: {
            'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes
          });
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(
            (r.data['ranking'] as List).map((e) => Map<String, dynamic>.from(e)));
        _hidden = (r.data['hiddenCount'] as num).toInt();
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

  String _dur(int m) => m >= 60 ? '${m ~/ 60}h ${m % 60}min' : '$m min';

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
    return Column(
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
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      if (_error != null)
                        Text(_error!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                      for (final r in _rows)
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
                      if (_hidden > 0)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                              '$_hidden ami(s) gardent leurs statistiques privees.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

