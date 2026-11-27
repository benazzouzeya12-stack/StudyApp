import 'package:flutter/material.dart' hide Text, TextField, TextFormField, DropdownButtonFormField, Tab, NavigationDestination;
import '../i18n.dart';
import 'package:provider/provider.dart';
import '../providers/ambient_provider.dart';

class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key});

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AmbientProvider>();
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ambiances sonores')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (a.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(a.error!, style: TextStyle(color: scheme.error)),
            ),
          for (final s in kSounds)
            Card(
              color: a.currentId == s.id && a.playing
                  ? scheme.primaryContainer
                  : null,
              child: ListTile(
                leading: CircleAvatar(child: Icon(s.icon)),
                title: Text(s.name),
                subtitle: Text(s.description),
                trailing: Icon(a.currentId == s.id && a.playing
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_fill),
                onTap: () => a.toggle(s),
              ),
            ),
          const SizedBox(height: 16),
          Text('Volume', style: Theme.of(context).textTheme.titleMedium),
          Row(children: [
            const Icon(Icons.volume_down),
            Expanded(
              child: Slider(
                value: a.volume,
                onChanged: (v) => a.setVolume(v),
              ),
            ),
            const Icon(Icons.volume_up),
          ]),
          const SizedBox(height: 8),
          Text('Arret automatique',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Non'),
                selected: a.sleepMinutes == null,
                onSelected: (_) => a.setSleep(null),
              ),
              for (final m in [15, 30, 60])
                ChoiceChip(
                  label: Text('$m min'),
                  selected: a.sleepMinutes == m,
                  onSelected: (_) => a.setSleep(m),
                ),
            ],
          ),
          if (a.sleepAt != null && a.playing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  'Le son s\'arretera a ${_two(a.sleepAt!.hour)}:${_two(a.sleepAt!.minute)}'),
            ),
          const SizedBox(height: 16),
          if (a.playing)
            OutlinedButton.icon(
              onPressed: a.stop,
              icon: const Icon(Icons.stop),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Arreter le son'),
              ),
            ),
        ],
      ),
    );
  }
}

