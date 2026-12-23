import 'package:drift/drift.dart';

import 'database.dart';
import 'models.dart';
import 'repository.dart';

/// [MeetingRepository] backed by SQLite through Drift. Everything stays on
/// the phone, so past meetings open with no network.
class DriftMeetingRepository implements MeetingRepository {
  DriftMeetingRepository(this._db);
  final AppDatabase _db;

  /// Emits now, then again every time any of our four tables changes.
  Stream<void> _changes() async* {
    yield null;
    yield* _db.tableUpdates(TableUpdateQuery.onAllTables([
      _db.meetings,
      _db.decisionRows,
      _db.taskRows,
      _db.segmentRows,
    ])).map((_) {});
  }

  @override
  Stream<List<Meeting>> watchAll() => _changes().asyncMap((_) => _loadAll());

  @override
  Stream<Meeting?> watch(String id) => _changes().asyncMap((_) => _load(id));

  Future<List<Meeting>> _loadAll() async {
    final rows = await (_db.select(_db.meetings)..orderBy([(t) => OrderingTerm.desc(t.date)])).get();
    return [for (final r in rows) await _hydrate(r)];
  }

  Future<Meeting?> _load(String id) async {
    final r = await (_db.select(_db.meetings)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _hydrate(r);
  }

  /// Row from `meetings` + its children -> one [Meeting] object.
  Future<Meeting> _hydrate(MeetingRow r) async {
    final ds = await (_db.select(_db.decisionRows)
          ..where((t) => t.meetingId.equals(r.id))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final ts = await (_db.select(_db.taskRows)
          ..where((t) => t.meetingId.equals(r.id))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final ss = await (_db.select(_db.segmentRows)
          ..where((t) => t.meetingId.equals(r.id))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    return Meeting(
      id: r.id,
      title: r.title,
      date: r.date,
      durationSec: r.durationSec,
      cassette: Cassette.values.firstWhere((c) => c.name == r.cassette, orElse: () => Cassette.graphite),
      status: MeetingStatus.values.firstWhere((s) => s.name == r.status, orElse: () => MeetingStatus.failed),
      progress: r.progress,
      step: r.step,
      summary: r.summary,
      audioPath: r.audioPath,
      error: r.error,
      minutes: r.minutes,
      language: r.language,
      participants: (r.participants ?? '').split('\n').where((p) => p.isNotEmpty).toList(),
      decisions: [for (final d in ds) Decision(d.text_, start: d.start, quote: d.quote)],
      tasks: [
        for (final t in ts) TaskItem(text: t.text_, owner: t.owner, due: t.due, done: t.done, start: t.start),
      ],
      transcript: [for (final s in ss) Segment(s.start, s.text_)],
    );
  }

  @override
  Future<void> save(Meeting m) => _db.transaction(() async {
        await _db.into(_db.meetings).insertOnConflictUpdate(MeetingsCompanion.insert(
              id: m.id,
              title: m.title,
              date: m.date,
              cassette: m.cassette.name,
              status: m.status.name,
              durationSec: Value(m.durationSec),
              progress: Value(m.progress),
              step: Value(m.step),
              summary: Value(m.summary),
              audioPath: Value(m.audioPath),
              error: Value(m.error),
              minutes: Value(m.minutes),
              language: Value(m.language),
              participants: Value(m.participants.isEmpty ? null : m.participants.join('\n')),
            ));
        // Children are small: replace them all instead of diffing.
        await (_db.delete(_db.decisionRows)..where((t) => t.meetingId.equals(m.id))).go();
        await (_db.delete(_db.taskRows)..where((t) => t.meetingId.equals(m.id))).go();
        await (_db.delete(_db.segmentRows)..where((t) => t.meetingId.equals(m.id))).go();
        await _db.batch((b) {
          b.insertAll(_db.decisionRows, [
            for (final (i, d) in m.decisions.indexed)
              DecisionRowsCompanion.insert(meetingId: m.id, position: i, text_: d.text, start: Value(d.start), quote: Value(d.quote)),
          ]);
          b.insertAll(_db.taskRows, [
            for (final (i, t) in m.tasks.indexed)
              TaskRowsCompanion.insert(
                meetingId: m.id,
                position: i,
                text_: t.text,
                owner: Value(t.owner),
                due: Value(t.due),
                done: Value(t.done),
                start: Value(t.start),
              ),
          ]);
          b.insertAll(_db.segmentRows, [
            for (final (i, s) in m.transcript.indexed)
              SegmentRowsCompanion.insert(meetingId: m.id, position: i, start: s.start, text_: s.text),
          ]);
        });
      });

  @override
  Future<void> delete(String id) => (_db.delete(_db.meetings)..where((t) => t.id.equals(id))).go();

  /// App was closed while a meeting was processing: that job is gone, so
  /// show it as failed instead of spinning forever.
  Future<void> markInterruptedAsFailed() async {
    await (_db.update(_db.meetings)..where((t) => t.status.equals(MeetingStatus.processing.name))).write(
      MeetingsCompanion(
        status: Value(MeetingStatus.failed.name),
        error: const Value('The app was closed before this meeting finished. Import it again.'),
      ),
    );
  }

  @override
  Future<bool> isEmpty() async => (await _db.select(_db.meetings).get()).isEmpty;
}
