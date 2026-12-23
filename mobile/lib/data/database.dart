import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// One row per meeting. Think of each class below as a SQL `CREATE TABLE`:
/// the class name is the table, each `...Column get x` is a column.
@DataClassName('MeetingRow')
class Meetings extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  TextColumn get cassette => text()(); // name of the Cassette enum value
  TextColumn get status => text()(); // processing | done | failed
  RealColumn get progress => real().withDefault(const Constant(1))();
  TextColumn get step => text().withDefault(const Constant(''))();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get audioPath => text().nullable()();
  TextColumn get error => text().nullable()();
  TextColumn get minutes => text().nullable()();
  TextColumn get language => text().nullable()();
  TextColumn get participants => text().nullable()(); // names, one per line

  @override
  Set<Column> get primaryKey => {id};
}

class DecisionRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get meetingId => text().references(Meetings, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get text_ => text().named('text')();
  RealColumn get start => real().nullable()();
  TextColumn get quote => text().nullable()();
}

class TaskRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get meetingId => text().references(Meetings, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get text_ => text().named('text')();
  TextColumn get owner => text().nullable()();
  TextColumn get due => text().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  RealColumn get start => real().nullable()();
}

class SegmentRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get meetingId => text().references(Meetings, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  RealColumn get start => real()();
  TextColumn get text_ => text().named('text')();
}

@DriftDatabase(tables: [Meetings, DecisionRows, TaskRows, SegmentRows])
class AppDatabase extends _$AppDatabase {
  /// Opens (or creates) the SQLite file `rembo.sqlite` in the app's private folder.
  AppDatabase() : super(driftDatabase(name: 'rembo'));

  /// For tests: pass an in-memory executor.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // v2: the server minutes. v3: the language of the results. Old rows simply have none.
          if (from < 2) await m.addColumn(meetings, meetings.minutes);
          if (from < 3) await m.addColumn(meetings, meetings.language);
          if (from < 4) {
            await m.addColumn(meetings, meetings.participants);
            await m.addColumn(decisionRows, decisionRows.quote);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
