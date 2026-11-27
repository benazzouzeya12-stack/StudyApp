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
import '../providers/ambient_provider.dart';

class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key});

  static const Color _navy = Color(0xFF101D32);
  static const Color _surface = Color(0xFF192941);
  static const Color _mint = Color(0xFF65D6B0);
  static const Color _gold = Color(0xFFF2C879);
  static const Color _muted = Color(0xFF91A1B7);

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AmbientProvider>();

    return Scaffold(
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        elevation: 0,
        title: const Text(
          'Ambiances sonores',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
        children: [
          // HERO
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF244B50),
                  Color(0xFF1B3545),
                  Color(0xFF192941),
                ],
              ),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(
                color: _mint.withOpacity(0.16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: _mint.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    color: _mint,
                    size: 31,
                  ),
                ),
                const SizedBox(width: 15),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trouve ton ambiance',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Crée un espace calme et concentre-toi sur tes objectifs.',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Bibliothèque sonore',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${kSounds.length} ambiances',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          if (a.error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFFF8585).withOpacity(0.10),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: const Color(0xFFFF8585).withOpacity(0.25),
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
                      a.error!,
                      style: const TextStyle(
                        color: Color(0xFFFFA0A0),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // SOUND CARDS
          for (final s in kSounds)
            Builder(
              builder: (context) {
                final active = a.currentId == s.id && a.playing;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(bottom: 11),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF203B43) : _surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: active
                          ? _mint.withOpacity(0.55)
                          : Colors.white.withOpacity(0.06),
                      width: active ? 1.3 : 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => a.toggle(s),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: 51,
                              height: 51,
                              decoration: BoxDecoration(
                                color: active ? _mint.withOpacity(0.18) : _navy,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                s.icon,
                                color: active ? _mint : _muted,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          s.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color:
                                                active ? _mint : Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      if (active) ...[
                                        const SizedBox(width: 7),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _mint.withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: const Text(
                                            'EN COURS',
                                            style: TextStyle(
                                              color: _mint,
                                              fontSize: 8,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    s.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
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
                            Icon(
                              active
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: active ? _mint : _muted,
                              size: 33,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 14),

          // VOLUME
          _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.volume_up_rounded,
                      color: _mint,
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Volume',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${(a.volume * 100).round()}%',
                      style: const TextStyle(
                        color: _mint,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.volume_down_rounded,
                      color: _muted,
                      size: 21,
                    ),
                    Expanded(
                      child: Slider(
                        value: a.volume,
                        min: 0,
                        max: 1,
                        activeColor: _mint,
                        inactiveColor: Colors.white.withOpacity(0.10),
                        onChanged: (v) => a.setVolume(v),
                      ),
                    ),
                    const Icon(
                      Icons.volume_up_rounded,
                      color: _muted,
                      size: 21,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // SLEEP TIMER
          _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 39,
                      height: 39,
                      decoration: BoxDecoration(
                        color: _gold.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bedtime_outlined,
                        color: _gold,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 11),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Arrêt automatique',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Programme la fin de ton ambiance.',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    _sleepChip(
                      label: 'Non',
                      selected: a.sleepMinutes == null,
                      onTap: () => a.setSleep(null),
                    ),
                    for (final m in [15, 30, 60])
                      _sleepChip(
                        label: '$m min',
                        selected: a.sleepMinutes == m,
                        onTap: () => a.setSleep(m),
                      ),
                  ],
                ),
                if (a.sleepAt != null && a.playing) ...[
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: _gold.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.alarm_rounded,
                          color: _gold,
                          size: 18,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Le son s’arrêtera à ${_two(a.sleepAt!.hour)}:${_two(a.sleepAt!.minute)}',
                            style: const TextStyle(
                              color: _gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (a.playing) ...[
            const SizedBox(height: 18),
            SizedBox(
              height: 51,
              child: OutlinedButton.icon(
                onPressed: a.stop,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF8585),
                  backgroundColor: const Color(0xFFFF8585).withOpacity(0.06),
                  side: BorderSide(
                    color: const Color(0xFFFF8585).withOpacity(0.30),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: const Icon(Icons.stop_circle_outlined),
                label: const Text(
                  'Arrêter le son',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),

          const Text(
            'STUDY APP  •  FOCUS MODE',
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
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: child,
    );
  }

  Widget _sleepChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: _navy,
      selectedColor: _mint.withOpacity(0.17),
      side: BorderSide(
        color:
            selected ? _mint.withOpacity(0.6) : Colors.white.withOpacity(0.08),
      ),
      labelStyle: TextStyle(
        color: selected ? _mint : _muted,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
      ),
    );
  }
}
