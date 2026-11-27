import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/timer_provider.dart';
import 'privacy_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _country;
  bool _busy = false;
  String? _msg;
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user!;
    _first = TextEditingController(text: u['firstName'] as String? ?? '');
    _last = TextEditingController(text: u['lastName'] as String? ?? '');
    _country = TextEditingController(text: u['country'] as String? ?? '');
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _msg = null;
    });
    final err = await context.read<AuthProvider>().updateProfile({
      'firstName': _first.text.trim(),
      'lastName': _last.text.trim(),
      'country': _country.text.trim(),
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ok = err == null;
      _msg = err ?? 'Profil mis a jour';
    });
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final theme = context.watch<ThemeProvider>();
    final lang = context.watch<AppLang>();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 40,
                        child: Text(
                          ('${u['firstName']}'.isNotEmpty ? '${u['firstName']}'[0] : '?').toUpperCase(),
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('@${u['username']}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('${u['email']}', textAlign: TextAlign.center),
                    Text('Niveau ${u['level']} - ${u['xp']} XP',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _first,
                      decoration: const InputDecoration(
                          labelText: 'Prenom', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Champ obligatoire'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _last,
                      decoration: const InputDecoration(
                          labelText: 'Nom', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Champ obligatoire'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _country,
                      decoration: const InputDecoration(
                          labelText: 'Pays (ex: TN)',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    if (_msg != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(_msg!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: _ok ? Colors.green : scheme.error)),
                      ),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Enregistrer'),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const PrivacySection(),
                    const SizedBox(height: 28),
                    Text('Langue', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'fr', label: Text('Francais')),
                        ButtonSegment(value: 'en', label: Text('English')),
                        ButtonSegment(value: 'ar', label: Text('\u0627\u0644\u0639\u0631\u0628\u064A\u0629')),
                      ],
                      selected: {lang.code},
                      onSelectionChanged: (s) => lang.set(s.first),
                    ),
                    const SizedBox(height: 28),
                    Text('Apparence',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Auto'),
                            icon: Icon(Icons.brightness_auto)),
                        ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Clair'),
                            icon: Icon(Icons.light_mode)),
                        ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Sombre'),
                            icon: Icon(Icons.dark_mode)),
                      ],
                      selected: {theme.mode},
                      onSelectionChanged: (s) => theme.setMode(s.first),
                    ),
                    const SizedBox(height: 28),
                    OutlinedButton.icon(
                      onPressed: () {
                        final auth = context.read<AuthProvider>();
                        final timer = context.read<TimerProvider>();
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        timer.reset();
                        auth.logout();
                      },
                      icon: const Icon(Icons.logout),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Deconnexion'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



