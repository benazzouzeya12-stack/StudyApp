import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import '../api.dart';

class PrivacySection extends StatefulWidget {
  const PrivacySection({super.key});
  @override
  State<PrivacySection> createState() => _PrivacySectionState();
}

class _PrivacySectionState extends State<PrivacySection> {
  String _vis = 'Friends';
  bool _show = true;
  bool _loaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.instance.dio.get('/api/users/privacy');
      if (!mounted) return;
      setState(() {
        _vis = r.data['statsVisibility'] as String;
        _show = r.data['showInLeaderboard'] as bool;
        _loaded = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = errorMessage(e));
    }
  }

  Future<void> _save({String? vis, bool? show}) async {
    final oldVis = _vis;
    final oldShow = _show;
    setState(() {
      if (vis != null) _vis = vis;
      if (show != null) _show = show;
      _error = null;
    });
    try {
      await Api.instance.dio.put('/api/users/privacy',
          data: {'statsVisibility': _vis, 'showInLeaderboard': _show});
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _vis = oldVis;
        _show = oldShow;
        _error = errorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return Text(_error ?? 'Chargement...',
          textAlign: TextAlign.center);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Confidentialite',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _vis,
          decoration: const InputDecoration(
              labelText: 'Qui peut voir mes statistiques ?',
              border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 'Private', child: Text('Moi seulement')),
            DropdownMenuItem(value: 'Friends', child: Text('Mes amis')),
            DropdownMenuItem(value: 'Public', child: Text('Tout le monde')),
          ],
          onChanged: (v) => _save(vis: v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Apparaitre dans le classement general'),
          value: _show,
          onChanged: (v) => _save(show: v),
        ),
        if (_error != null)
          Text(_error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ],
    );
  }
}

