import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';

const _nationalities = ['au', 'ca', 'de', 'dk', 'es', 'fr', 'gb', 'nl', 'us'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, s) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              value: s.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const SizedBox(height: 8),
            const Text('People per page'),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 10, label: Text('10')),
                ButtonSegment(value: 20, label: Text('20')),
                ButtonSegment(value: 50, label: Text('50')),
              ],
              selected: {s.pageSize},
              onSelectionChanged: (v) => cubit.setPageSize(v.first),
            ),
            const SizedBox(height: 24),
            const Text('Nationalities (none selected = all)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final code in _nationalities)
                  FilterChip(
                    label: Text(code.toUpperCase()),
                    selected: s.nationalities.contains(code),
                    onSelected: (_) => cubit.toggleNationality(code),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            OutlinedButton(onPressed: cubit.reset, child: const Text('Reset')),
          ],
        ),
      ),
    );
  }
}
