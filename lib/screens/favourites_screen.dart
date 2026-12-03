import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/person_tile.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name',
                border: OutlineInputBorder(),
              ),
              onChanged: (t) => context.read<FavouritesCubit>().search(t),
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(child: CircularProgressIndicator()),
                FavouritesError(:final message) => ErrorView(
                    message: message,
                    onRetry: () => context.read<FavouritesCubit>().load(),
                  ),
                FavouritesLoaded() => _FavouritesList(state),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouritesList extends StatelessWidget {
  const _FavouritesList(this.state);
  final FavouritesLoaded state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('${state.total} favourite${state.total == 1 ? '' : 's'}'),
        Expanded(
          child: state.people.isEmpty
              ? Center(
                  child: Text(state.query.isEmpty
                      ? 'Star a person to see them here.'
                      : 'No favourite matches "${state.query}".'),
                )
              : ListView.builder(
                  itemCount: state.people.length,
                  itemBuilder: (context, i) {
                    final p = state.people[i];
                    return Dismissible(
                      key: ValueKey(p.uuid),
                      background: Container(
                        color: Theme.of(context).colorScheme.errorContainer,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => context.read<FavouritesCubit>().remove(p.uuid),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PersonTile(p),
                          if (state.notes[p.uuid] != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
                              child: Text('Note: ${state.notes[p.uuid]}'),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
