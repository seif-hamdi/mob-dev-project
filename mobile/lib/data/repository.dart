import 'dart:async';

import 'models.dart';

/// Where meetings are stored. The screens only know this interface, so we can
/// swap the in-memory version (tests, first steps) for the Drift database
/// without touching a single screen.
abstract class MeetingRepository {
  /// Emits the whole list now and again after every change, newest first.
  Stream<List<Meeting>> watchAll();

  /// Emits one meeting (or null if it does not exist) after every change.
  Stream<Meeting?> watch(String id);

  /// Insert or update.
  Future<void> save(Meeting meeting);

  Future<void> delete(String id);

  Future<bool> isEmpty();
}

class InMemoryMeetingRepository implements MeetingRepository {
  InMemoryMeetingRepository([Iterable<Meeting> initial = const []]) {
    for (final m in initial) {
      _items[m.id] = m;
    }
  }

  final _items = <String, Meeting>{};
  final _changes = StreamController<void>.broadcast();

  List<Meeting> get _sorted =>
      _items.values.toList()..sort((a, b) => b.date.compareTo(a.date));

  @override
  Stream<List<Meeting>> watchAll() async* {
    yield _sorted;
    await for (final _ in _changes.stream) {
      yield _sorted;
    }
  }

  @override
  Stream<Meeting?> watch(String id) async* {
    yield _items[id];
    await for (final _ in _changes.stream) {
      yield _items[id];
    }
  }

  @override
  Future<void> save(Meeting meeting) async {
    _items[meeting.id] = meeting;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }

  @override
  Future<bool> isEmpty() async => _items.isEmpty;
}
