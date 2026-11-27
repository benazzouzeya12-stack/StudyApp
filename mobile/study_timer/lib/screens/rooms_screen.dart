import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart'
    hide
        Text,
        TextField,
        TextFormField,
        DropdownButtonFormField,
        Tab,
        NavigationDestination;
import '../i18n.dart';
import 'package:flutter/services.dart';
import '../api.dart';

String _two(int n) => n.toString().padLeft(2, '0');

const Color _navy = Color(0xFF101D32);
const Color _surface = Color(0xFF192941);
const Color _mint = Color(0xFF65D6B0);
const Color _gold = Color(0xFFF2C879);
const Color _muted = Color(0xFF91A1B7);
const Color _coral = Color(0xFFFF8585);

// ----------------------------------------------------------- ROOMS LIST

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  List<Map<String, dynamic>> _mine = [];
  List<Map<String, dynamic>> _public = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, dynamic>> _toList(dynamic l) =>
      List<Map<String, dynamic>>.from(
        (l as List).map((e) => Map<String, dynamic>.from(e)),
      );

  Future<void> _load() async {
    try {
      final r = await Api.instance.dio.get('/api/rooms');

      if (!mounted) return;

      setState(() {
        _mine = _toList(r.data['mine']);
        _public = _toList(r.data['publicRooms']);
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

  void _snack(String m) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _open(Map<String, dynamic> room) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomDetailScreen(
          id: room['id'] as String,
          name: room['name'] as String,
        ),
      ),
    );

    if (mounted) _load();
  }

  Future<void> _create() async {
    final name = TextEditingController();
    bool isPublic = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Nouvelle salle',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Nom de la salle',
                  labelStyle: const TextStyle(color: _muted),
                  prefixIcon: const Icon(
                    Icons.meeting_room_outlined,
                    color: _mint,
                  ),
                  filled: true,
                  fillColor: _navy,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: _mint,
                title: const Text(
                  'Salle publique',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  isPublic
                      ? 'Tout le monde peut la rejoindre'
                      : 'Uniquement avec le code',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
                value: isPublic,
                onChanged: (v) => setS(() => isPublic = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Annuler',
                style: TextStyle(color: _muted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _mint,
                foregroundColor: _navy,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Créer'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) {
      name.dispose();
      return;
    }

    try {
      final r = await Api.instance.dio.post(
        '/api/rooms',
        data: {
          'name': name.text.trim(),
          'isPublic': isPublic,
        },
      );

      name.dispose();

      if (!mounted) return;

      await _open(Map<String, dynamic>.from(r.data));
    } catch (e) {
      name.dispose();
      _snack(errorMessage(e));
    }
  }

  Future<void> _joinByCode() async {
    final c = TextEditingController();

    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text(
          'Rejoindre une salle',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(
            color: Colors.white,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            labelText: 'Code (6 caractères)',
            labelStyle: const TextStyle(color: _muted),
            prefixIcon: const Icon(
              Icons.key_rounded,
              color: _mint,
            ),
            filled: true,
            fillColor: _navy,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Annuler',
              style: TextStyle(color: _muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _mint,
              foregroundColor: _navy,
            ),
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Rejoindre'),
          ),
        ],
      ),
    );

    c.dispose();

    if (code == null || code.isEmpty) return;

    try {
      final r = await Api.instance.dio.post(
        '/api/rooms/join-by-code',
        data: {'code': code},
      );

      if (!mounted) return;

      await _open(Map<String, dynamic>.from(r.data));
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _joinPublic(Map<String, dynamic> room) async {
    try {
      await Api.instance.dio.post('/api/rooms/${room['id']}/join');

      if (!mounted) return;

      await _open(room);
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Widget _roomTile(Map<String, dynamic> r, bool member) {
    final isPublic = r['isPublic'] == true;
    final count = r['participantsCount'] ?? 0;
    final owner = r['isOwner'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: member ? () => _open(r) : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 49,
                  height: 49,
                  decoration: BoxDecoration(
                    color: isPublic
                        ? _mint.withOpacity(0.13)
                        : _gold.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    isPublic
                        ? Icons.public_rounded
                        : Icons.lock_outline_rounded,
                    color: isPublic ? _mint : _gold,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r['name'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(
                            Icons.people_outline_rounded,
                            color: _muted,
                            size: 14,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '$count participant(s)',
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 11,
                            ),
                          ),
                          if (owner) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star_rounded,
                              color: _gold,
                              size: 13,
                            ),
                            const SizedBox(width: 3),
                            const Text(
                              'Propriétaire',
                              style: TextStyle(
                                color: _gold,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (member)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _muted,
                    size: 23,
                  )
                else
                  SizedBox(
                    height: 36,
                    child: FilledButton.tonal(
                      onPressed: () => _joinPublic(r),
                      style: FilledButton.styleFrom(
                        backgroundColor: _mint.withOpacity(0.14),
                        foregroundColor: _mint,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text(
                        'Rejoindre',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 48, bottom: 40),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: _mint.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _mint, size: 34),
          ),
          const SizedBox(height: 17),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(
    List<Map<String, dynamic>> rooms,
    bool member,
    String empty,
  ) {
    return RefreshIndicator(
      color: _mint,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
        children: [
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(13),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: _coral.withOpacity(0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: _coral,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: _coral,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _load,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: _coral,
                    ),
                  ),
                ],
              ),
            ),
          if (_error == null && rooms.isEmpty)
            _emptyState(
              icon: member ? Icons.meeting_room_outlined : Icons.public_rounded,
              title: member
                  ? 'Aucune salle pour le moment'
                  : 'Aucune salle publique',
              description: empty,
            ),
          for (final r in rooms) _roomTile(r, member),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _navy,
        appBar: AppBar(
          backgroundColor: _navy,
          elevation: 0,
          title: const Text(
            'Study Rooms',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.key_rounded,
                color: _mint,
              ),
              tooltip: 'Rejoindre avec un code',
              onPressed: _joinByCode,
            ),
            const SizedBox(width: 5),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: _mint.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _mint.withOpacity(0.25),
                  ),
                ),
                dividerColor: Colors.transparent,
                labelColor: _mint,
                unselectedLabelColor: _muted,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                tabs: const [
                  Tab(text: 'Mes salles'),
                  Tab(text: 'Publiques'),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _create,
          backgroundColor: _mint,
          foregroundColor: _navy,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Créer une salle',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _mint),
              )
            : TabBarView(
                children: [
                  _tab(
                    _mine,
                    true,
                    'Tu n’es dans aucune salle.\nCrée-en une ou rejoins une salle avec un code.',
                  ),
                  _tab(
                    _public,
                    false,
                    'Les salles publiques disponibles apparaîtront ici.',
                  ),
                ],
              ),
      ),
    );
  }
}

// ----------------------------------------------------------- ROOM DETAIL

class RoomDetailScreen extends StatefulWidget {
  final String id;
  final String name;

  const RoomDetailScreen({
    super.key,
    required this.id,
    required this.name,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  Map<String, dynamic>? _room;
  List<Map<String, dynamic>> _participants = [];
  final List<Map<String, dynamic>> _messages = [];

  int _lastId = 0;
  Timer? _timer;
  bool _polling = false;
  bool _loading = true;
  String? _error;

  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _poll(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _poll() async {
    if (_polling) return;

    _polling = true;

    try {
      final tz = DateTime.now().timeZoneOffset.inMinutes;

      final d = await Api.instance.dio.get(
        '/api/rooms/${widget.id}',
        queryParameters: {'tzOffsetMinutes': tz},
      );

      final m = await Api.instance.dio.get(
        '/api/rooms/${widget.id}/messages',
        queryParameters: {'afterId': _lastId},
      );

      final fresh = List<Map<String, dynamic>>.from(
        (m.data as List).map(
          (e) => Map<String, dynamic>.from(e),
        ),
      );

      if (!mounted) return;

      setState(() {
        _room = Map<String, dynamic>.from(d.data['room']);

        _participants = List<Map<String, dynamic>>.from(
          (d.data['participants'] as List).map(
            (e) => Map<String, dynamic>.from(e),
          ),
        );

        if (fresh.isNotEmpty) {
          _messages.addAll(fresh);
          _lastId = (fresh.last['id'] as num).toInt();
        }

        _loading = false;
        _error = null;
      });

      if (fresh.isNotEmpty) _scrollDown();
    } catch (e) {
      if (!mounted) return;

      if (e is DioException && e.response?.statusCode == 403) {
        _timer?.cancel();
        Navigator.pop(context);
        return;
      }

      setState(() {
        _error = errorMessage(e);
        _loading = false;
      });
    } finally {
      _polling = false;
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _snack(String m) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;

    _input.clear();

    try {
      await Api.instance.dio.post(
        '/api/rooms/${widget.id}/messages',
        data: {'text': text},
      );

      await _poll();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _leave() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Quitter la salle ?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Tu ne seras plus membre de cette salle.',
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: _muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _coral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );

    if (yes != true) return;

    _timer?.cancel();

    try {
      await Api.instance.dio.post(
        '/api/rooms/${widget.id}/leave',
      );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _snack(errorMessage(e));

      _timer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => _poll(),
      );
    }
  }

  Color _statusColor(String s) {
    if (s == 'Studying') return _mint;
    if (s == 'Paused') return _gold;
    return _muted;
  }

  String _statusLabel(String s) {
    if (s == 'Studying') return 'En étude';
    if (s == 'Paused') return 'En pause';
    return 'Hors ligne';
  }

  String _dur(int m) => m >= 60 ? '${m ~/ 60}h ${m % 60}min' : '$m min';

  Widget _roomHeader() {
    final isPublic = _room?['isPublic'] == true;
    final code = _room?['code'] as String?;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF244B50),
            Color(0xFF192941),
          ],
        ),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: _mint.withOpacity(0.16),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _mint.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
              color: _mint,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isPublic ? 'Salle publique' : 'Salle privée',
                  style: const TextStyle(
                    color: _mint,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (code != null)
            IconButton(
              tooltip: 'Copier le code',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                _snack('Code copié');
              },
              icon: const Icon(
                Icons.copy_rounded,
                color: _mint,
              ),
            ),
        ],
      ),
    );
  }

  Widget _participantsTab() {
    final code = _room?['code'] as String?;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
      children: [
        if (code != null)
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: Colors.white.withOpacity(0.06),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.key_rounded,
                    color: _gold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Code de la salle',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    _snack('Code copié');
                  },
                  icon: const Icon(
                    Icons.content_copy_rounded,
                    color: _mint,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Participants',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${_participants.length} membres',
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final p in _participants) _participantTile(p),
      ],
    );
  }

  Widget _participantTile(Map<String, dynamic> p) {
    final username = p['username'] as String? ?? '?';
    final status = p['status'] as String? ?? '';
    final color = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: p['isMe'] == true ? const Color(0xFF203B43) : _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: p['isMe'] == true
              ? _mint.withOpacity(0.25)
              : Colors.white.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: _mint.withOpacity(0.14),
                child: Text(
                  username.isNotEmpty ? username[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: _mint,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _surface,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$username${p['isMe'] == true ? ' (moi)' : ''}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _statusLabel(status),
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (p['subjectName'] != null) ...[
                      const Text(
                        '  •  ',
                        style: TextStyle(color: _muted),
                      ),
                      Flexible(
                        child: Text(
                          p['subjectName'].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Aujourd’hui : ${_dur((p['todayMinutes'] as num).toInt())}',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              const Icon(
                Icons.military_tech_rounded,
                color: _gold,
                size: 17,
              ),
              const SizedBox(height: 3),
              Text(
                'Niv. ${p['level']}',
                style: const TextStyle(
                  color: _gold,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bubble(Map<String, dynamic> m) {
    final me = m['isMe'] == true;
    final d = DateTime.parse(m['createdAt']).toLocal();

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        decoration: BoxDecoration(
          color: me ? const Color(0xFF244B50) : _surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(me ? 16 : 4),
            bottomRight: Radius.circular(me ? 4 : 16),
          ),
          border: Border.all(
            color:
                me ? _mint.withOpacity(0.16) : Colors.white.withOpacity(0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!me)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  m['username'] as String,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _mint,
                  ),
                ),
              ),
            Text(
              m['text'] as String,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_two(d.hour)}:${_two(d.minute)}',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatTab() {
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 65,
                        height: 65,
                        decoration: BoxDecoration(
                          color: _mint.withOpacity(0.10),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: _mint,
                          size: 29,
                        ),
                      ),
                      const SizedBox(height: 13),
                      const Text(
                        'Pas encore de messages',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Lance la conversation avec ton groupe !',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  controller: _scroll,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(13, 12, 13, 15),
                  children: [
                    for (final m in _messages) _bubble(m),
                  ],
                ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
            decoration: BoxDecoration(
              color: _surface,
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Écris un message...',
                      hintStyle: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: _navy,
                      counterText: '',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 13,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Container(
                  decoration: const BoxDecoration(
                    color: _mint,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _send,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: _navy,
                      size: 20,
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _navy,
        appBar: AppBar(
          backgroundColor: _navy,
          elevation: 0,
          title: Text(
            widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: _muted,
              ),
              color: _surface,
              onSelected: (v) {
                if (v == 'leave') _leave();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'leave',
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: _coral,
                        size: 19,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Quitter la salle',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(55),
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 9),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(13),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: _mint.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: _mint,
                unselectedLabelColor: _muted,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                tabs: [
                  Tab(text: 'Membres (${_participants.length})'),
                  const Tab(text: 'Chat'),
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
                  _roomHeader(),
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: _coral.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _coral,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _participantsTab(),
                        _chatTab(),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
