import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart' show DatabaseException;

import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.ids,
    required this.total,
    required this.query,
    required this.notes,
  });

  final List<Person> people; // what the search currently shows
  final Set<String> ids; // uuids of ALL favourites (for the stars)
  final int total; // SELECT COUNT(*)
  final String query;
  final Map<String, String> notes; // uuid -> note

  FavouritesLoaded without(String uuid) => FavouritesLoaded(
        people: people.where((p) => p.uuid != uuid).toList(),
        ids: {...ids}..remove(uuid),
        total: total - 1,
        query: query,
        notes: {...notes}..remove(uuid),
      );
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() => _reload();

  Future<void> search(String text) {
    _query = text.trim();
    return _reload();
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await _reload();
  }

  Future<void> remove(String uuid) async {
    // Update the screen first: a swiped Dismissible must leave the tree at once.
    final s = state;
    if (s is FavouritesLoaded) emit(s.without(uuid));
    await _db.remove(uuid);
    await _reload();
  }

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note.trim().isEmpty ? null : note.trim());
    await _reload();
  }

  Future<void> _reload() async {
    try {
      final all = await _db.all();
      final shown = _query.isEmpty ? all : await _db.search(_query);
      final total = await _db.count();
      if (isClosed) return;
      emit(FavouritesLoaded(
        people: shown,
        ids: {for (final p in all) p.uuid},
        total: total,
        query: _query,
        notes: {for (final p in all) if (p.note != null) p.uuid: p.note!},
      ));
    } on DatabaseException catch (e) {
      if (!isClosed) emit(FavouritesError(e.toString()));
    }
  }
}
