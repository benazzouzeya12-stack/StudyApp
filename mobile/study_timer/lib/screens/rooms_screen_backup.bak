import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:flutter/services.dart';
import '../api.dart';

String _two(int n) => n.toString().padLeft(2, '0');

// ----------------------------------------------------------- Liste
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

  List<Map<String, dynamic>> _toList(dynamic l) => List<Map<String, dynamic>>.from(
      (l as List).map((e) => Map<String, dynamic>.from(e)));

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

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _open(Map<String, dynamic> room) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => RoomDetailScreen(
                id: room['id'] as String, name: room['name'] as String)));
    _load();
  }

  Future<void> _create() async {
    final name = TextEditingController();
    bool isPublic = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Nouvelle salle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nom de la salle'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Salle publique'),
                subtitle: Text(isPublic
                    ? 'Tout le monde peut la rejoindre'
                    : 'Uniquement avec le code'),
                value: isPublic,
                onChanged: (v) => setS(() => isPublic = v),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Creer')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      final r = await Api.instance.dio.post('/api/rooms',
          data: {'name': name.text.trim(), 'isPublic': isPublic});
      if (!mounted) return;
      await _open(Map<String, dynamic>.from(r.data));
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _joinByCode() async {
    final c = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rejoindre avec un code'),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Code (6 caracteres)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Rejoindre')),
        ],
      ),
    );
    if (code == null || code.isEmpty) return;
    try {
      final r = await Api.instance.dio
          .post('/api/rooms/join-by-code', data: {'code': code});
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
    return Card(
      child: ListTile(
        leading: CircleAvatar(
            child: Icon(r['isPublic'] == true ? Icons.public : Icons.lock)),
        title: Text(r['name'] as String),
        subtitle: Text('${r['participantsCount']} participant(s)'
            '${r['isOwner'] == true ? ' - proprietaire' : ''}'),
        trailing: member
            ? const Icon(Icons.chevron_right)
            : FilledButton.tonal(
                onPressed: () => _joinPublic(r), child: const Text('Rejoindre')),
        onTap: member ? () => _open(r) : null,
      ),
    );
  }

  Widget _tab(List<Map<String, dynamic>> rooms, bool member, String empty) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (_error == null && rooms.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(empty, textAlign: TextAlign.center),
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
        appBar: AppBar(
          title: const Text('Study Rooms'),
          actions: [
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'Rejoindre avec un code',
              onPressed: _joinByCode,
            ),
          ],
          bottom: const TabBar(tabs: [
            Tab(text: 'Mes salles'),
            Tab(text: 'Publiques'),
          ]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _create,
          icon: const Icon(Icons.add),
          label: const Text('Salle'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [
                _tab(_mine, true,
                    'Tu n\'es dans aucune salle.\nCree-en une ou rejoins avec un code.'),
                _tab(_public, false, 'Aucune salle publique pour le moment.'),
              ]),
      ),
    );
  }
}

// ---------------------------------------------------------- Detail
class RoomDetailScreen extends StatefulWidget {
  final String id;
  final String name;
  const RoomDetailScreen({super.key, required this.id, required this.name});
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
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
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
      final d = await Api.instance.dio
          .get('/api/rooms/${widget.id}', queryParameters: {'tzOffsetMinutes': tz});
      final m = await Api.instance.dio.get('/api/rooms/${widget.id}/messages',
          queryParameters: {'afterId': _lastId});
      final fresh = List<Map<String, dynamic>>.from(
          (m.data as List).map((e) => Map<String, dynamic>.from(e)));
      if (!mounted) return;
      setState(() {
        _room = Map<String, dynamic>.from(d.data['room']);
        _participants = List<Map<String, dynamic>>.from(
            (d.data['participants'] as List)
                .map((e) => Map<String, dynamic>.from(e)));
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
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    try {
      await Api.instance.dio
          .post('/api/rooms/${widget.id}/messages', data: {'text': text});
      await _poll();
    } catch (e) {
      _snack(errorMessage(e));
    }
  }

  Future<void> _leave() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter la salle ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Quitter')),
        ],
      ),
    );
    if (yes != true) return;
    _timer?.cancel();
    try {
      await Api.instance.dio.post('/api/rooms/${widget.id}/leave');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _snack(errorMessage(e));
      _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
    }
  }

  Color _statusColor(String s) =>
      s == 'Studying' ? Colors.green : (s == 'Paused' ? Colors.orange : Colors.grey);

  String _statusLabel(String s) =>
      s == 'Studying' ? 'En etude' : (s == 'Paused' ? 'En pause' : 'Hors ligne');

  String _dur(int m) => m >= 60 ? '${m ~/ 60}h ${m % 60}min' : '$m min';

  Widget _participantsTab() {
    final code = _room?['code'] as String?;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (code != null)
          Card(
            child: ListTile(
              leading: Icon(_room!['isPublic'] == true ? Icons.public : Icons.lock),
              title: Row(children: [
                const Text('Code: '),
                SelectableText(code,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 2)),
              ]),
              subtitle: Text(_room!['isPublic'] == true
                  ? 'Salle publique'
                  : 'Salle privee: partage ce code'),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  _snack('Code copie');
                },
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text('Participants (${_participants.length})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final p in _participants)
          Card(
            color: p['isMe'] == true
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            child: ListTile(
              leading: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                      child: Text((p['username'] as String)[0].toUpperCase())),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _statusColor(p['status'] as String),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).colorScheme.surface,
                            width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              title: Text(
                  '${p['username']}${p['isMe'] == true ? ' (moi)' : ''}${p['isOwner'] == true ? ' *' : ''}'),
              subtitle: Text(
                  '${_statusLabel(p['status'] as String)}'
                  '${p['subjectName'] != null ? ' - ${p['subjectName']}' : ''}\n'
                  'Aujourd\'hui: ${_dur((p['todayMinutes'] as num).toInt())}'),
              isThreeLine: true,
              trailing: Text('Niv. ${p['level']}'),
            ),
          ),
      ],
    );
  }

  Widget _bubble(Map<String, dynamic> m) {
    final me = m['isMe'] == true;
    final scheme = Theme.of(context).colorScheme;
    final d = DateTime.parse(m['createdAt']).toLocal();
    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: me ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!me)
              Text(m['username'] as String,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: scheme.primary)),
            Text(m['text'] as String),
            Align(
              alignment: Alignment.centerRight,
              child: Text('${_two(d.hour)}:${_two(d.minute)}',
                  style: Theme.of(context).textTheme.bodySmall),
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
              ? const Center(child: Text('Aucun message. Dis bonjour !'))
              : ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(12),
                  children: [for (final m in _messages) _bubble(m)],
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Ecris un message...',
                      border: OutlineInputBorder(),
                      counterText: '',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                    onPressed: _send, icon: const Icon(Icons.send)),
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
        appBar: AppBar(
          title: Text(widget.name),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) => v == 'leave' ? _leave() : null,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'leave', child: Text('Quitter la salle')),
              ],
            ),
          ],
          bottom: TabBar(tabs: [
            Tab(text: 'Participants (${_participants.length})'),
            const Tab(text: 'Chat'),
          ]),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.errorContainer,
                      padding: const EdgeInsets.all(8),
                      child: Text(_error!, textAlign: TextAlign.center),
                    ),
                  Expanded(
                    child: TabBarView(
                        children: [_participantsTab(), _chatTab()]),
                  ),
                ],
              ),
      ),
    );
  }
}

