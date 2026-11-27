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
const Color _surface = Color(0xFF192840);
const Color _surfaceLight = Color(0xFF223650);
const Color _mint = Color(0xFF65E6C2);
const Color _gold = Color(0xFFFFC76A);
const Color _coral = Color(0xFFFF8A80);
const Color _muted = Color(0xFF9AABC0);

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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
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
      if (ok != null) _snack(ok);
      await _load();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _confirmRemove(Map<String, dynamic> f) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          'Supprimer ${f['username']} ?',
          style: const TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Cette personne sera supprimée de votre liste d’amis.',
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _coral,
              foregroundColor: _navy,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (yes == true) {
      _act(
        'delete',
        '/api/friends/${f['friendshipId']}',
        ok: 'Ami supprimé',
      );
    }
  }

  Future<void> _showStats(Map<String, dynamic> f) async {
    String body;
    try {
      final r = await Api.instance.dio.get(
        '/api/friends/user/${f['userId']}/stats',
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          '${f['username']}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          body,
          style: const TextStyle(
            color: _muted,
            height: 1.8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _avatar(String name, {double radius = 24}) {
    final safeName = name.isNotEmpty ? name : '?';
    return CircleAvatar(
      radius: radius,
      backgroundColor: _mint.withOpacity(0.15),
      child: Text(
        safeName[0].toUpperCase(),
        style: TextStyle(
          color: _mint,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.85,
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
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _mint.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: _mint, size: 21),
          ),
          const SizedBox(width: 12),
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
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: _surfaceLight,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(icon, color: _mint, size: 34),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _muted,
              height: 1.5,
            ),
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
            'Votre communauté',
            '${friends.length} ami(s) dans votre réseau',
            Icons.groups_rounded,
          ),
          if (_error != null) _errorCard(_error!),
          if (_error == null && friends.isEmpty)
            _emptyState(
              Icons.people_outline_rounded,
              'Votre communauté vous attend',
              'Allez dans l’onglet Chercher pour trouver et inviter des amis.',
            ),
          for (final f in friends) _friendCard(f),
        ],
      ),
    );
  }

  Widget _friendCard(Map<String, dynamic> f) {
    final username = (f['username'] ?? '?').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.045)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showStats(f),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              _avatar(username, radius: 25),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          size: 15,
                          color: _gold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Niveau ${f['level']}',
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Voir les statistiques',
                onPressed: () => _showStats(f),
                icon: const Icon(
                  Icons.insights_rounded,
                  color: _mint,
                ),
              ),
              IconButton(
                tooltip: 'Supprimer',
                onPressed: () => _confirmRemove(f),
                icon: const Icon(
                  Icons.person_remove_outlined,
                  color: _coral,
                ),
              ),
            ],
          ),
        ),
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
            'Invitations reçues',
            'Les personnes qui souhaitent vous ajouter',
            Icons.mark_email_unread_rounded,
          ),
          if (received.isEmpty)
            _emptyState(
              Icons.inbox_outlined,
              'Aucune nouvelle invitation',
              'Les demandes reçues apparaîtront ici.',
            ),
          for (final f in received) _requestCard(f, received: true),
          const SizedBox(height: 20),
          _sectionTitle(
            'Invitations envoyées',
            'Vos demandes en attente',
            Icons.send_rounded,
          ),
          if (sent.isEmpty)
            _emptyState(
              Icons.outgoing_mail,
              'Aucune invitation en attente',
              'Vous pouvez chercher des utilisateurs et leur envoyer une invitation.',
            ),
          for (final f in sent) _requestCard(f, received: false),
        ],
      ),
    );
  }

  Widget _requestCard(
    Map<String, dynamic> f, {
    required bool received,
  }) {
    final username = (f['username'] ?? '?').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.045)),
      ),
      child: Row(
        children: [
          _avatar(username, radius: 23),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  received ? 'Niveau ${f['level']}' : 'En attente',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (received) ...[
            _smallAction(
              icon: Icons.close_rounded,
              color: _coral,
              onPressed: () => _act(
                'post',
                '/api/friends/${f['friendshipId']}/decline',
              ),
            ),
            const SizedBox(width: 7),
            _smallAction(
              icon: Icons.check_rounded,
              color: _mint,
              onPressed: () => _act(
                'post',
                '/api/friends/${f['friendshipId']}/accept',
                ok: 'Ami ajouté !',
              ),
            ),
          ] else
            TextButton(
              onPressed: () => _act(
                'delete',
                '/api/friends/${f['friendshipId']}',
                ok: 'Invitation annulée',
              ),
              child: const Text(
                'Annuler',
                style: TextStyle(color: _coral),
              ),
            ),
        ],
      ),
    );
  }

  Widget _smallAction({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: color.withOpacity(0.13),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _coral.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: _coral),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh, color: _mint),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final friendsCount = _list('friends').length;
    final pending = _list('received').length;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: _navy,
        appBar: AppBar(
          backgroundColor: _navy,
          elevation: 0,
          titleSpacing: 20,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Communauté',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Connectez-vous et progressez ensemble',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _load,
              tooltip: 'Actualiser',
              icon: const Icon(Icons.refresh_rounded, color: _mint),
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(68),
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(17),
              ),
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
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(fontSize: 12),
                tabs: [
                  const Tab(
                    icon: Icon(Icons.people_alt_outlined, size: 17),
                    text: 'Amis',
                  ),
                  Tab(
                    icon: const Icon(Icons.mail_outline_rounded, size: 17),
                    text: pending > 0 ? 'Demandes ($pending)' : 'Demandes',
                  ),
                  const Tab(
                    icon: Icon(Icons.search_rounded, size: 17),
                    text: 'Chercher',
                  ),
                  const Tab(
                    icon: Icon(Icons.emoji_events_outlined, size: 17),
                    text: 'Classement',
                  ),
                ],
              ),
            ),
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _mint),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 15, 18, 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: _miniStat(
                            Icons.people_alt_rounded,
                            '$friendsCount',
                            'Amis',
                            _mint,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _miniStat(
                            Icons.mark_email_unread_rounded,
                            '$pending',
                            'Demandes',
                            _gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _friendsTab(),
                        _requestsTab(),
                        _SearchTab(onChanged: _load),
                        const _BoardTab(),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _miniStat(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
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

// -----------------------------------------------------------
// Recherche d'amis
// -----------------------------------------------------------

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
      setState(() => _msg = 'Écris au moins 2 caractères.');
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

  Future<void> _invite(Map<String, dynamic> u) async {
    try {
      await Api.instance.dio.post(
        '/api/friends/invite',
        data: {'username': u['username']},
      );

      widget.onChanged();
      await _search();
    } catch (e) {
      if (mounted) {
        setState(() => _msg = errorMessage(e));
      }
    }
  }

  Widget _trailing(Map<String, dynamic> u) {
    switch (u['relation']) {
      case 'friend':
        return const Icon(
          Icons.check_circle_rounded,
          color: _mint,
        );
      case 'sent':
        return const Text(
          'Envoyée',
          style: TextStyle(
            color: _gold,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        );
      case 'received':
        return _inviteButton(
          label: 'Accepter',
          onPressed: () => _invite(u),
        );
      default:
        return _inviteButton(
          label: 'Inviter',
          onPressed: () => _invite(u),
        );
    }
  }

  Widget _inviteButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _mint,
        foregroundColor: _navy,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        const Text(
          'Trouver des amis',
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Recherchez un utilisateur par son pseudonyme.',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: TextField(
            controller: _c,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Pseudonyme...',
              hintStyle: const TextStyle(color: _muted),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: _mint,
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded, color: _mint),
                onPressed: _search,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 17),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: _mint),
            ),
          ),
        if (_msg != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _msg!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
          ),
        for (final u in _results)
          Container(
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: _mint.withOpacity(0.15),
                  child: Text(
                    ((u['username'] as String).isNotEmpty
                            ? (u['username'] as String)[0]
                            : '?')
                        .toUpperCase(),
                    style: const TextStyle(
                      color: _mint,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u['username'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Niveau ${u['level']}',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _trailing(u),
              ],
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------
// Classement des amis
// -----------------------------------------------------------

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

  String _dur(int m) => m >= 60 ? '${m ~/ 60}h ${m % 60}min' : '$m min';

  Color _medal(int rank) {
    switch (rank) {
      case 1:
        return _gold;
      case 2:
        return const Color(0xFFB9C7D8);
      case 3:
        return const Color(0xFFCD9471);
      default:
        return _surfaceLight;
    }
  }

  Widget _periodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          _periodButton('weekly', 'Semaine'),
          _periodButton('monthly', 'Mois'),
          _periodButton('all', 'Général'),
        ],
      ),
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
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? _navy : _muted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _podiumCard(Map<String, dynamic> row, int position) {
    final rank = (row['rank'] as num).toInt();
    final isMe = row['isMe'] == true;
    final color = _medal(rank);
    final username = (row['username'] ?? '?').toString();

    return Expanded(
      child: Container(
        margin: EdgeInsets.only(
          top: position == 1 ? 0 : 22,
          left: 4,
          right: 4,
        ),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color.withOpacity(0.35),
            width: 1.2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.emoji_events_rounded,
              color: color,
              size: position == 1 ? 27 : 21,
            ),
            const SizedBox(height: 8),
            CircleAvatar(
              radius: position == 1 ? 23 : 19,
              backgroundColor: color.withOpacity(0.18),
              child: Text(
                username.isNotEmpty ? username[0].toUpperCase() : '?',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isMe)
              const Text(
                'Vous',
                style: TextStyle(color: _mint, fontSize: 10),
              ),
            const SizedBox(height: 5),
            Text(
              '#$rank',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _dur((row['minutes'] as num).toInt()),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rankingRow(Map<String, dynamic> row) {
    final rank = (row['rank'] as num).toInt();
    final isMe = row['isMe'] == true;
    final username = (row['username'] ?? '?').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      decoration: BoxDecoration(
        color: isMe ? _mint.withOpacity(0.12) : _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color:
              isMe ? _mint.withOpacity(0.45) : Colors.white.withOpacity(0.04),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _medal(rank).withOpacity(0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              '$rank',
              style: TextStyle(
                color: _medal(rank),
                fontWeight: FontWeight.bold,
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
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: isMe ? FontWeight.bold : FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Niveau ${row['level']}',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _dur((row['minutes'] as num).toInt()),
                style: const TextStyle(
                  color: _mint,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'de concentration',
                style: TextStyle(color: _muted, fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topThree =
        _rows.where((r) => (r['rank'] as num).toInt() <= 3).toList()
          ..sort(
            (a, b) => (a['rank'] as num).compareTo(b['rank'] as num),
          );

    final others = _rows.where((r) => (r['rank'] as num).toInt() > 3).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          child: _periodSelector(),
        ),
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: _mint),
                )
              : RefreshIndicator(
                  color: _mint,
                  backgroundColor: _surface,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 5, 18, 25),
                    children: [
                      if (_error != null) _errorMessageCard(_error!),
                      if (_error == null && _rows.isEmpty) _emptyBoard(),
                      if (topThree.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text(
                            'TOP PERFORMERS',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final row in topThree)
                              _podiumCard(
                                row,
                                (row['rank'] as num).toInt(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 22),
                      ],
                      if (others.isNotEmpty) ...[
                        const Text(
                          'CLASSEMENT',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 11,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final row in others) _rankingRow(row),
                      ],
                      if (_hidden > 0)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            '$_hidden ami(s) gardent leurs statistiques privées.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _errorMessageCard(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _coral.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _emptyBoard() {
    return Padding(
      padding: const EdgeInsets.only(top: 45),
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_outlined,
            size: 58,
            color: _gold,
          ),
          const SizedBox(height: 14),
          const Text(
            'Le classement est vide',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Commencez à étudier avec vos amis pour apparaître ici.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted),
          ),
        ],
      ),
    );
  }
}
