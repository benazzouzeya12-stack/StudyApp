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

class PrivacySection extends StatefulWidget {
  const PrivacySection({super.key});

  @override
  State<PrivacySection> createState() => _PrivacySectionState();
}

class _PrivacySectionState extends State<PrivacySection> {
  static const Color _navy = Color(0xFF101D32);
  static const Color _surface = Color(0xFF192941);
  static const Color _mint = Color(0xFF65D6B0);
  static const Color _muted = Color(0xFF91A1B7);
  static const Color _gold = Color(0xFFF2C879);

  String _vis = 'Friends';
  bool _show = true;
  bool _loaded = false;
  bool _saving = false;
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
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errorMessage(e);
        _loaded = true;
      });
    }
  }

  Future<void> _save({String? vis, bool? show}) async {
    final oldVis = _vis;
    final oldShow = _show;

    setState(() {
      if (vis != null) _vis = vis;
      if (show != null) _show = show;
      _error = null;
      _saving = true;
    });

    try {
      await Api.instance.dio.put(
        '/api/users/privacy',
        data: {
          'statsVisibility': _vis,
          'showInLeaderboard': _show,
        },
      );

      if (!mounted) return;
      setState(() => _saving = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _vis = oldVis;
        _show = oldShow;
        _saving = false;
        _error = errorMessage(e);
      });
    }
  }

  String get _visibilityLabel {
    switch (_vis) {
      case 'Private':
        return 'Moi seulement';
      case 'Public':
        return 'Tout le monde';
      default:
        return 'Mes amis';
    }
  }

  IconData get _visibilityIcon {
    switch (_vis) {
      case 'Private':
        return Icons.lock_outline_rounded;
      case 'Public':
        return Icons.public_rounded;
      default:
        return Icons.people_alt_outlined;
    }
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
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
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: _muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _errorCard() {
    if (_error == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEF7777).withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFEF7777).withOpacity(0.25),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFFF8585),
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(
                color: Color(0xFFFFA0A0),
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: _load,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFFFFA0A0),
              size: 19,
            ),
            tooltip: 'Réessayer',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: CircularProgressIndicator(color: _mint),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: _mint.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: _mint,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confidentialité',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Tu contrôles tes informations',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (_saving)
                const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _mint,
                  ),
                )
              else
                const Icon(
                  Icons.verified_user_outlined,
                  color: _mint,
                  size: 21,
                ),
            ],
          ),
          const SizedBox(height: 23),
          _errorCard(),
          if (_error != null) const SizedBox(height: 14),
          _sectionTitle(
            'Visibilité des statistiques',
            'Choisis qui peut consulter tes statistiques et ta progression.',
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: DropdownButtonFormField<String>(
              value: _vis,
              isExpanded: true,
              dropdownColor: _surface,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _mint,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                labelText: 'Qui peut voir mes statistiques ?',
                labelStyle: TextStyle(color: _muted, fontSize: 12),
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Private',
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, color: _mint, size: 19),
                      SizedBox(width: 10),
                      Text('Moi seulement'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'Friends',
                  child: Row(
                    children: [
                      Icon(Icons.people_alt_outlined, color: _mint, size: 19),
                      SizedBox(width: 10),
                      Text('Mes amis'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'Public',
                  child: Row(
                    children: [
                      Icon(Icons.public_rounded, color: _mint, size: 19),
                      SizedBox(width: 10),
                      Text('Tout le monde'),
                    ],
                  ),
                ),
              ],
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value != null && value != _vis) {
                        _save(vis: value);
                      }
                    },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: _mint.withOpacity(0.07),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _mint.withOpacity(0.13)),
            ),
            child: Row(
              children: [
                Icon(_visibilityIcon, color: _mint, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Actuellement visible par : $_visibilityLabel',
                    style: const TextStyle(
                      color: _mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Container(height: 1, color: Colors.white.withOpacity(0.07)),
          const SizedBox(height: 22),
          _sectionTitle(
            'Classement général',
            'Décide si ton profil apparaît dans le classement des étudiants.',
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: _gold.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.emoji_events_outlined,
                    color: _gold,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Apparaître dans le classement',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _show
                            ? 'Ton profil est visible dans le classement.'
                            : 'Ton profil est masqué du classement.',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch.adaptive(
                  value: _show,
                  activeColor: _mint,
                  onChanged: _saving ? null : (value) => _save(show: value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: _muted,
                size: 16,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Tes préférences sont enregistrées automatiquement après chaque modification.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
