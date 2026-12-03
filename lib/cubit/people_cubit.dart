import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message);
  final String message;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(this.people, {required this.seed, required this.page, this.loadingMore = false});

  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;

  /// Seed, page size and nationalities come from the phone's saved settings.
  /// Retry calls load() with no argument, so it keeps the same stored seed.
  Future<void> load({String? seed, bool silent = false}) async {
    if (!silent) emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(
        seed: seed ?? _settings.seed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message));
    }
  }

  /// Pull to refresh = new people = new seed (saved, so a restart shows the same list).
  Future<void> refresh() async {
    final seed = SettingsStore.newSeed();
    await _settings.setSeed(seed);
    await load(seed: seed, silent: true);
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return; // one request at a time
    emit(PeopleLoaded(current.people, seed: current.seed, page: current.page, loadingMore: true));
    try {
      final next = await _api.getPeople(
        seed: current.seed, // same seed: page 2 belongs to page 1
        page: current.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded([...current.people, ...next.people], seed: current.seed, page: next.page));
    } on ApiException {
      if (!isClosed) emit(PeopleLoaded(current.people, seed: current.seed, page: current.page));
    }
  }
}
