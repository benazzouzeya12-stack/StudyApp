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

const Color _navy = Color(0xFF101B2D);
const Color _surface = Color(0xFF19273B);
const Color _surfaceLight = Color(0xFF22334A);
const Color _mint = Color(0xFF65E6C1);
const Color _gold = Color(0xFFFFC86B);
const Color _coral = Color(0xFFFF8C83);
const Color _muted = Color(0xFF9AAAC0);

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

  List<Map<String, dynamic>> _list(String key) =>
      List<Map<String, dynamic>>.from(
        ((_data?[key]) as List? ?? []).map((e) => Map<String, dynamic>.from(e)),
      );

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _surfaceLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _act(String method, String path, {String? ok}) async {
    try {
      if (method == 'delete') {
        await Api.instance.dio.delete(path);
      } else {
        await Api.instance.dio.post(path);
      }
      if (!mounted) return;
      if (ok != null) _snack(ok);
      await _load();
    } catch (e) {
      if (mounted) _snack(errorMessage(e));
    }
  }

  Future<void> _confirmRemove(Map<String, dynamic> friend) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Supprimer cet ami ?'),
        content:
            Text('Voulez-vous supprimer ${friend['username']} de vos amis ?'),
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

    if (yes == true) {
      _act('delete', '/api/friends/${friend['friendshipId']}',
          ok: 'Ami supprimé');
    }
  }

  Future<void> _showStats(Map<String, dynamic> friend) async {
    String body;
    try {
      final r = await Api.instance.dio.get(
        '/api/friends/user/${friend['userId']}/stats',
      );
      final d = r.data;
      body = 'Niveau ${d['level']}  •  ${d['xp']} XP\n\n'
          'Temps total : ${d['totalMinutes']} min\n'
          '7 derniers jours : ${d['weekMinutes']} min\n'
          'Séances : ${d['sessionsCount']}';
    } catch (e) {
      body = errorMessage(e);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('${friend['username']}'),
        content: Text(body,
            style: const TextStyle(height: 1.8, color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _avatar(String name, {Color color = _mint, double size = 48}) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.34),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.28), color.withOpacity(0.10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: color,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _mint.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _mint, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
                Text(subtitle,
                    style: const TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: _mint.withOpacity(0.8)),
          const SizedBox(height: 14),
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, height: 1.5, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _friendsTab() {
    final friends = _list('friends');

    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          _sectionTitle(
              'Mes amis',
              '${friends.length} ami(s) dans votre réseau',
              Icons.people_alt_rounded),
          if (_error != null) _errorCard(_error!),
          if (_error == null && friends.isEmpty)
            _emptyState(
              Icons.people_outline_rounded,
              'Votre réseau commence ici',
              'Cherchez des utilisateurs et invitez-les à rejoindre votre cercle.',
            ),
          for (final f in friends)
            Container(
              margin: const EdgeInsets.only(bottom: 11),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: Colors.white.withOpacity(0.055)),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                leading: _avatar(f['username'] as String),
                title: Text(
                  f['username'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: _gold, size: 15),
                      const SizedBox(width: 4),
                      Text('Niveau ${f['level']}',
                          style: const TextStyle(color: _muted, fontSize: 12)),
                    ],
                  ),
                ),
                onTap: () => _showStats(f),
                trailing: IconButton(
                  tooltip: 'Supprimer',
                  onPressed: () => _confirmRemove(f),
                  icon: const Icon(Icons.person_remove_outlined, color: _coral),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _coral.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _coral.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: _coral),
          const SizedBox(width: 10),
          Expanded(
              child:
                  Text(message, style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }

  Widget _requestsTab() {
    final received = _list('received');
    final sent = _list('sent');

    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          _sectionTitle(
              'Demandes reçues',
              'Les personnes qui souhaitent vous ajouter',
              Icons.mark_email_unread_rounded),
          if (received.isEmpty)
            _emptyState(Icons.inbox_rounded, 'Aucune demande',
                'Vous êtes à jour ! Les nouvelles invitations apparaîtront ici.'),
          for (final f in received)
            Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                  color: _surface, borderRadius: BorderRadius.circular(19)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 13),
                leading: _avatar(f['username'] as String, color: _gold),
                title: Text(f['username'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Niveau ${f['level']}',
                    style: const TextStyle(color: _muted, fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Refuser',
                      onPressed: () => _act(
                          'post', '/api/friends/${f['friendshipId']}/decline'),
                      icon: const Icon(Icons.close_rounded, color: _coral),
                    ),
                    IconButton(
                      tooltip: 'Accepter',
                      onPressed: () => _act(
                          'post', '/api/friends/${f['friendshipId']}/accept',
                          ok: 'Ami ajouté !'),
                      icon:
                          const Icon(Icons.check_circle_rounded, color: _mint),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 22),
          _sectionTitle('Demandes envoyées', 'Vos invitations en attente',
              Icons.outgoing_mail),
          if (sent.isEmpty)
            _emptyState(Icons.send_rounded, 'Aucune invitation en attente',
                'Les invitations que vous envoyez apparaîtront ici.'),
          for (final f in sent)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: _surface, borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                leading: _avatar(f['username'] as String, color: _muted),
                title: Text(f['username'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('En attente de réponse',
                    style: TextStyle(color: _muted, fontSize: 12)),
                trailing: TextButton(
                  onPressed: () => _act(
                      'delete', '/api/friends/${f['friendshipId']}',
                      ok: 'Invitation annulée'),
                  child: const Text('Annuler', style: TextStyle(color: _coral)),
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
        backgroundColor: _navy,
        appBar: AppBar(
          backgroundColor: _navy,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 20,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Communauté',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              SizedBox(height: 2),
              Text('Votre réseau d’apprentissage',
                  style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.normal)),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 17),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: _mint.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.people_alt_rounded, color: _mint),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  color: _surface, borderRadius: BorderRadius.circular(16)),
              child: TabBar(
                isScrollable: true,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: _mint,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: _navy,
                unselectedLabelColor: _muted,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                tabs: [
                  const Tab(text: 'Amis'),
                  Tab(text: pending > 0 ? 'Demandes ($pending)' : 'Demandes'),
                  const Tab(text: 'Chercher'),
                  const Tab(text: 'Classement'),
                ],
              ),
            ),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: _mint))
            : TabBarView(
                children: [
                  _friendsTab(),
                  _requestsTab(),
                  _SearchTab(onChanged: _load),
                  const _BoardTab(),
                ],
              ),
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
      setState(() => _msg = 'Écrivez au moins 2 caractères.');
      return;
    }

    setState(() {
      _loading = true;
      _msg = null;
    });

    try {
      final r = await Api.instance.dio.get(
        '/api/friends/search',
        queryParameters: {'q': q},
      );
      final list = List<Map<String, dynamic>>.from(
        (r.data as List).map((e) => Map<String, dynamic>.from(e)),
      );
      if (!mounted) return;
      setState(() {
        _results = list;
        _loading = false;
        if (list.isEmpty) _msg = 'Aucun utilisateur trouvé.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _msg = errorMessage(e);
        _loading = false;
      });
    }
  }

  Future<void> _invite(Map<String, dynamic> user) async {
    try {
      await Api.instance.dio.post(
        '/api/friends/invite',
        data: {'username': user['username']},
      );
      widget.onChanged();
      await _search();
    } catch (e) {
      if (mounted) setState(() => _msg = errorMessage(e));
    }
  }

  Widget _trailing(Map<String, dynamic> user) {
    switch (user['relation']) {
      case 'friend':
        return const Icon(Icons.check_circle_rounded, color: _mint);
      case 'sent':
        return const Text('Envoyée',
            style: TextStyle(color: _muted, fontSize: 12));
      case 'received':
        return FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: _gold, foregroundColor: _navy),
          onPressed: () => _invite(user),
          child: const Text('Accepter'),
        );
      default:
        return FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: _mint, foregroundColor: _navy),
          onPressed: () => _invite(user),
          child: const Text('Inviter'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
      children: [
        const Text('Trouver des amis',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        const Text('Rejoignez d’autres étudiants et progressez ensemble.',
            style: TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: Colors.white.withOpacity(0.06))),
          child: Row(
            children: [
              const SizedBox(width: 10),
              const Icon(Icons.search_rounded, color: _mint),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _c,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un pseudonyme...',
                    hintStyle: TextStyle(color: _muted, fontSize: 13),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              IconButton(
                onPressed: _search,
                style: IconButton.styleFrom(
                    backgroundColor: _mint, foregroundColor: _navy),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (_loading)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: _mint))),
        if (_msg != null && !_loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(_msg!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _muted)),
          ),
        for (final u in _results)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
                color: _surface, borderRadius: BorderRadius.circular(18)),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              leading: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                    color: _gold.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(15)),
                alignment: Alignment.center,
                child: Text(
                  (u['username'] as String).isNotEmpty
                      ? (u['username'] as String)[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: _gold, fontWeight: FontWeight.w900, fontSize: 18),
                ),
              ),
              title: Text(u['username'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Niveau ${u['level']}',
                  style: const TextStyle(color: _muted, fontSize: 12)),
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
      final r = await Api.instance.dio.get(
        '/api/friends/leaderboard/$_period',
        queryParameters: {
          'tzOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
        },
      );
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(
          (r.data['ranking'] as List).map((e) => Map<String, dynamic>.from(e)),
        );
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

  String _dur(int minutes) =>
      minutes >= 60 ? '${minutes ~/ 60}h ${minutes % 60}min' : '$minutes min';

  Color _medal(int rank) {
    switch (rank) {
      case 1:
        return _gold;
      case 2:
        return const Color(0xFFB9C8D9);
      case 3:
        return const Color(0xFFD99B75);
      default:
        return _surfaceLight;
    }
  }

  Widget _podiumCard(Map<String, dynamic> user, int position) {
    final rank = (user['rank'] as num).toInt();
    final color = _medal(rank);
    final isMe = user['isMe'] == true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: isMe ? _mint.withOpacity(0.12) : _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Column(
        children: [
          Icon(
            rank == 1
                ? Icons.emoji_events_rounded
                : Icons.military_tech_rounded,
            color: color,
            size: rank == 1 ? 27 : 22,
          ),
          const SizedBox(height: 9),
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withOpacity(0.17),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
                '${user['username']}'.isNotEmpty
                    ? '${user['username']}'.substring(0, 1).toUpperCase()
                    : '?',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w900, fontSize: 18)),
          ),
          const SizedBox(height: 8),
          Text(
            isMe ? 'Vous' : '${user['username']}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(_dur((user['minutes'] as num).toInt()),
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text('#$rank', style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _rankingRow(Map<String, dynamic> user) {
    final rank = (user['rank'] as num).toInt();
    final isMe = user['isMe'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: isMe ? _mint.withOpacity(0.12) : _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
            color: isMe
                ? _mint.withOpacity(0.35)
                : Colors.white.withOpacity(0.04)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 31,
            child: Text('#$rank',
                style: TextStyle(
                    color: _medal(rank), fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 9),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: _surfaceLight, borderRadius: BorderRadius.circular(13)),
            alignment: Alignment.center,
            child: Text(
              '${user['username']}'.isNotEmpty
                  ? '${user['username']}'.substring(0, 1).toUpperCase()
                  : '?',
              style: const TextStyle(color: _mint, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe
                      ? '${user['username']} (moi)'
                      : user['username'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text('Niveau ${user['level']}',
                    style: const TextStyle(color: _muted, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _dur((user['minutes'] as num).toInt()),
            style: TextStyle(
                color: isMe ? _mint : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 17, 16, 14),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: _surface, borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                _periodButton('weekly', 'Semaine'),
                _periodButton('monthly', 'Mois'),
                _periodButton('all', 'Général'),
              ],
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: _mint))
              : RefreshIndicator(
                  color: _mint,
                  backgroundColor: _surface,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 25),
                    children: [
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(_error!,
                              style: const TextStyle(color: _coral)),
                        ),
                      if (_rows.isEmpty && _error == null)
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(
                            child: Text('Pas encore de classement.',
                                style: TextStyle(color: _muted)),
                          ),
                        ),
                      if (_rows.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(bottom: 13, top: 5),
                          child: Text('TOP 3',
                              style: TextStyle(
                                  color: _gold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2)),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final user in _rows
                                .where((e) => (e['rank'] as num).toInt() <= 3))
                              Expanded(
                                  child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: _podiumCard(
                                    user, (user['rank'] as num).toInt()),
                              )),
                          ],
                        ),
                        const SizedBox(height: 22),
                        const Text('CLASSEMENT',
                            style: TextStyle(
                                color: _muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5)),
                        const SizedBox(height: 12),
                        for (final user in _rows
                            .where((e) => (e['rank'] as num).toInt() > 3))
                          _rankingRow(user),
                      ],
                      if (_hidden > 0)
                        Padding(
                          padding: const EdgeInsets.all(15),
                          child: Text(
                            '$_hidden ami(s) gardent leurs statistiques privées.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _muted, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _periodButton(String value, String label) {
    final selected = _period == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_period == value) return;
          setState(() => _period = value);
          _load();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? _mint : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? _navy : _muted,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
