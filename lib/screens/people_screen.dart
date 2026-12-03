import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A changed page size or nationality list means a different list: reload.
    return BlocListener<SettingsCubit, Settings>(
      listenWhen: (a, b) =>
          a.pageSize != b.pageSize || !listEquals(a.nationalities, b.nationalities),
      listener: (context, _) => context.read<PeopleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People'),
          actions: [
            IconButton(
              icon: const Icon(Icons.star),
              tooltip: 'Favourites',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavouritesScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Settings',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => ErrorView(
                message: message,
                onRetry: () => context.read<PeopleCubit>().load(), // same seed
              ),
            PeopleLoaded() => _PeopleList(state),
          },
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList(this.state);
  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<PeopleCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.people.length + 1,
        itemBuilder: (context, i) {
          if (i < state.people.length) return PersonTile(state.people[i]);
          // The API has no total, so there is always a "Load more".
          if (state.loadingMore) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return TextButton(
            onPressed: () => context.read<PeopleCubit>().loadMore(),
            child: Text('Load more (${state.people.length} shown)'),
          );
        },
      ),
    );
  }
}
