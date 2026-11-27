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
import '../providers/theme_provider.dart';
import '../providers/timer_provider.dart';
import 'privacy_section.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _navy = Color(0xFF101D32);
  static const Color _surface = Color(0xFF192941);
  static const Color _mint = Color(0xFF65D6B0);
  static const Color _gold = Color(0xFFF2C879);
  static const Color _muted = Color(0xFF91A1B7);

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

    _first = TextEditingController(
      text: u['firstName'] as String? ?? '',
    );
    _last = TextEditingController(
      text: u['lastName'] as String? ?? '',
    );
    _country = TextEditingController(
      text: u['country'] as String? ?? '',
    );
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
      _msg = err ?? 'Profil mis à jour';
    });
  }

  Widget _sectionHeader(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _mint.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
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
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profileField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: _mint, size: 20),
        labelStyle: const TextStyle(
          color: _muted,
          fontSize: 13,
        ),
        hintStyle: TextStyle(
          color: _muted.withOpacity(0.65),
          fontSize: 12,
        ),
        filled: true,
        fillColor: _navy,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.07),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.07),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: _mint,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFFF8585),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFFF8585),
          ),
        ),
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
    Color color = _mint,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    final theme = context.watch<ThemeProvider>();
    final lang = context.watch<AppLang>();

    final firstName = u['firstName'] as String? ?? '';
    final username = u['username']?.toString() ?? '';
    final email = u['email']?.toString() ?? '';
    final level = u['level']?.toString() ?? '1';
    final xp = u['xp']?.toString() ?? '0';

    final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Mon profil',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 35),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // PROFILE HEADER
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF203A50),
                          Color(0xFF17283E),
                          Color(0xFF192941),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(
                        color: _mint.withOpacity(0.17),
                      ),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _mint,
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 43,
                                backgroundColor: _mint.withOpacity(0.15),
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    color: _mint,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 25,
                              height: 25,
                              decoration: BoxDecoration(
                                color: _gold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF203A50),
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.star_rounded,
                                color: _navy,
                                size: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '$firstName ${u['lastName'] ?? ''}'.trim(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '@$username',
                          style: const TextStyle(
                            color: _mint,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 19),
                        Row(
                          children: [
                            Expanded(
                              child: _infoTile(
                                icon: Icons.military_tech_rounded,
                                title: 'NIVEAU',
                                value: level,
                                color: _gold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _infoTile(
                                icon: Icons.bolt_rounded,
                                title: 'EXPÉRIENCE',
                                value: '$xp XP',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // PERSONAL INFORMATION
                  _sectionCard(
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _sectionHeader(
                            'Informations personnelles',
                            'Gère les informations de ton compte.',
                            Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 22),
                          _profileField(
                            label: 'Prénom',
                            hint: 'Ton prénom',
                            icon: Icons.badge_outlined,
                            controller: _first,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Champ obligatoire'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          _profileField(
                            label: 'Nom',
                            hint: 'Ton nom',
                            icon: Icons.person_outline_rounded,
                            controller: _last,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Champ obligatoire'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          _profileField(
                            label: 'Pays',
                            hint: 'Exemple : TN',
                            icon: Icons.public_rounded,
                            controller: _country,
                          ),
                          if (_msg != null) ...[
                            const SizedBox(height: 15),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: (_ok ? _mint : const Color(0xFFFF8585))
                                    .withOpacity(0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _ok
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.error_outline_rounded,
                                    color:
                                        _ok ? _mint : const Color(0xFFFF8585),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      _msg!,
                                      style: TextStyle(
                                        color: _ok
                                            ? _mint
                                            : const Color(0xFFFF8585),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 19),
                          SizedBox(
                            height: 51,
                            child: FilledButton.icon(
                              onPressed: _busy ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: _mint,
                                foregroundColor: _navy,
                                disabledBackgroundColor: _mint.withOpacity(0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              icon: _busy
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _navy,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.save_rounded,
                                      size: 19,
                                    ),
                              label: Text(
                                _busy ? 'Enregistrement...' : 'Enregistrer',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // PRIVACY
                  const PrivacySection(),

                  const SizedBox(height: 22),

                  // LANGUAGE
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _sectionHeader(
                          'Langue',
                          'Choisis la langue de ton application.',
                          Icons.translate_rounded,
                        ),
                        const SizedBox(height: 19),
                        SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: 'fr',
                              label: Text('FR'),
                              icon: Icon(Icons.language_rounded),
                            ),
                            ButtonSegment(
                              value: 'en',
                              label: Text('EN'),
                              icon: Icon(Icons.language_rounded),
                            ),
                            ButtonSegment(
                              value: 'ar',
                              label: Text('AR'),
                              icon: Icon(Icons.language_rounded),
                            ),
                          ],
                          selected: {lang.code},
                          onSelectionChanged: (s) => lang.set(s.first),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // APPEARANCE
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _sectionHeader(
                          'Apparence',
                          'Personnalise le thème de ton espace.',
                          Icons.palette_outlined,
                        ),
                        const SizedBox(height: 19),
                        SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('Auto'),
                              icon: Icon(Icons.brightness_auto_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Clair'),
                              icon: Icon(Icons.light_mode_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Sombre'),
                              icon: Icon(Icons.dark_mode_rounded),
                            ),
                          ],
                          selected: {theme.mode},
                          onSelectionChanged: (s) => theme.setMode(s.first),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // LOGOUT
                  OutlinedButton.icon(
                    onPressed: () {
                      final auth = context.read<AuthProvider>();
                      final timer = context.read<TimerProvider>();

                      Navigator.of(context).popUntil((r) => r.isFirst);
                      timer.reset();
                      auth.logout();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFF8585),
                      side: BorderSide(
                        color: const Color(0xFFFF8585).withOpacity(0.35),
                      ),
                      backgroundColor:
                          const Color(0xFFFF8585).withOpacity(0.06),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 19),
                    label: const Text(
                      'Déconnexion',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'STUDY APP  •  TON ESPACE PERSONNEL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 9,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
