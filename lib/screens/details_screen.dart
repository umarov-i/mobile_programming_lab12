import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

String _date(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});
  final Person person; // passed from the list: no second request

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocSelector<FavouritesCubit, FavouritesState, bool>(
            selector: (s) => s is FavouritesLoaded && s.ids.contains(person.uuid),
            builder: (context, isFav) => IconButton(
              icon: Icon(isFav ? Icons.star : Icons.star_border),
              tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
              onPressed: () => context.read<FavouritesCubit>().toggle(person),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: SizedBox(
                width: 160,
                height: 160,
                child: Image.network(
                  person.picture,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 96),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(person.fullName, style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ListTile(leading: const Icon(Icons.email), title: Text(person.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(person.phone)),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${person.city}, ${person.country} (${person.postcode})'),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text('${_date(person.birthday)} · ${person.age} years'),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text('${person.latitude}, ${person.longitude}'),
          ),
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              if (state is! FavouritesLoaded || !state.ids.contains(person.uuid)) {
                return const SizedBox.shrink();
              }
              return _NoteField(uuid: person.uuid, initial: state.notes[person.uuid] ?? '');
            },
          ),
        ],
      ),
    );
  }
}

class _NoteField extends StatefulWidget {
  const _NoteField({required this.uuid, required this.initial});
  final String uuid;
  final String initial;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Note', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.read<FavouritesCubit>().updateNote(widget.uuid, _controller.text),
            child: const Text('Save note'),
          ),
        ],
      ),
    );
  }
}
