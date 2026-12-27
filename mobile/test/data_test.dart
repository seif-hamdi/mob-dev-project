import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:rembo/core/format.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rembo/data/analysis_service.dart';
import 'package:rembo/data/database.dart';
import 'package:rembo/data/drift_repository.dart';
import 'package:rembo/data/models.dart';
import 'package:rembo/data/repository.dart';
import 'package:rembo/data/sample_data.dart';
import 'package:rembo/data/server_analysis_service.dart';

void main() {
  test('uploads a browser file without a native path', () async {
    final meeting = sampleMeetings(DateTime(2026, 12, 22)).first;
    final repo = InMemoryMeetingRepository([meeting]);
    final dio = Dio();
    addTearDown(() => dio.close());
    FormData? upload;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      if (options.method == 'POST') {
        upload = options.data as FormData;
        handler.resolve(Response(requestOptions: options, data: {'id': 'job'}));
      } else {
        handler.resolve(Response(requestOptions: options, data: {
          'status': 'done',
          'result': {'summary': 'Processed'},
        }));
      }
    }));
    final service = ServerAnalysisService(repo, dio, pollEvery: Duration.zero);
    final bytes = Uint8List.fromList([1, 2, 3]);

    await service.run(meeting.id, ImportRequest(
      kind: ImportKind.audio,
      path: '',
      fileName: 'meeting.wav',
      name: meeting.title,
      cassette: meeting.cassette,
      readFileBytes: () async => bytes,
    ));

    final file = upload!.files.single;
    expect(file.key, 'file');
    expect(file.value.filename, 'meeting.wav');
    expect(await file.value.finalize().expand((chunk) => chunk).toList(), bytes);
    expect((await repo.watch(meeting.id).first)?.summary, 'Processed');
  });

  group('DriftMeetingRepository', () {
    late AppDatabase db;
    late DriftMeetingRepository repo;
    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = DriftMeetingRepository(db);
    });
    tearDown(() => db.close());

    test('saves and reads back a whole meeting, children in order', () async {
      final m = sampleMeetings(DateTime(2026, 12, 22)).first;
      await repo.save(m);
      final back = (await repo.watch(m.id).first)!;
      expect(back.title, m.title);
      expect(back.decisions.map((d) => d.text), m.decisions.map((d) => d.text));
      expect(back.tasks.map((t) => t.owner), m.tasks.map((t) => t.owner));
      expect(back.tasks.last.done, isTrue);
      expect(back.transcript.length, m.transcript.length);
      expect(back.cassette, Cassette.tomato);
    });

    test('updating replaces children and keeps one row', () async {
      final m = sampleMeetings(DateTime(2026, 12, 22)).first;
      await repo.save(m);
      final tasks = [...m.tasks]..[0] = m.tasks[0].copyWith(done: true);
      await repo.save(m.copyWith(tasks: tasks));
      final all = await repo.watchAll().first;
      expect(all.length, 1);
      expect(all.first.tasks.first.done, isTrue);
      expect(all.first.tasks.length, m.tasks.length);
    });

    test('the server minutes are stored and read back', () async {
      final m = Meeting(
          id: 'min', title: 'T', date: DateTime(2026), durationSec: 0, cassette: Cassette.teal, minutes: '# T\n- a', language: 'ar');
      await repo.save(m);
      final back = (await repo.watch('min').first)!;
      expect(back.minutes, '# T\n- a');
      expect(back.language, 'ar');
    });

    test('list is newest first and delete cascades to children', () async {
      for (final m in sampleMeetings(DateTime(2026, 12, 22))) {
        await repo.save(m);
      }
      final all = await repo.watchAll().first;
      expect(all.first.id, 'client');
      await repo.delete('client');
      expect((await repo.watchAll().first).any((m) => m.id == 'client'), isFalse);
      expect(await db.select(db.taskRows).get().then((r) => r.where((t) => t.meetingId == 'client')), isEmpty);
    });

    test('watch emits again after a change', () async {
      final m = sampleMeetings(DateTime(2026, 12, 22)).first;
      await repo.save(m);
      final seen = <String>[];
      final sub = repo.watch(m.id).listen((x) => seen.add(x!.title));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.save(m.copyWith(title: 'Renamed'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await sub.cancel();
      expect(seen.first, m.title);
      expect(seen.last, 'Renamed');
    });

    test('interrupted processing meetings become failed', () async {
      final m = Meeting(
          id: 'x',
          title: 'Half done',
          date: DateTime(2026, 12, 22),
          durationSec: 0,
          cassette: Cassette.bone,
          status: MeetingStatus.processing,
          progress: .4);
      await repo.save(m);
      await repo.markInterruptedAsFailed();
      final back = (await repo.watch('x').first)!;
      expect(back.status, MeetingStatus.failed);
      expect(back.error, isNotNull);
    });
  });

  group('applyResult (Seif backend, with times)', () {
    test('keeps times from segments, decision_details and tasks', () {
      final base = Meeting(
          id: 'a', title: 'My name', date: DateTime(2026), durationSec: 0, cassette: Cassette.teal,
          status: MeetingStatus.processing);
      final m = applyResult(base, {
        'summary': 'S',
        'duration': 61.4,
        'segments': [
          {'start': 0.0, 'end': 3.0, 'text': 'Hello'},
          {'start': 3.0, 'end': 6.0, 'text': 'Karim will send it.'},
        ],
        'decisions': ['Ship'],
        'decision_details': [
          {'text': 'Ship', 'quote': 'x', 'segment': 1, 'start': 3.0}
        ],
        'tasks': [
          {'description': 'Send it', 'owner': 'Karim', 'due': null, 'quote': 'x', 'segment': 1, 'start': 3.0},
        ],
        'transcript': 'Hello\n\nKarim will send it.',
      });
      expect(m.durationSec, 61);
      expect(m.decisions.single.start, 3.0);
      expect(m.tasks.single.start, 3.0);
      expect(m.transcript.last.start, 3.0);
    });
  });

  group('applyResult (title, people, quotes)', () {
    final base = Meeting(
        id: 'a', title: 'New Recording 2', date: DateTime(2026), durationSec: 0, cassette: Cassette.teal,
        status: MeetingStatus.processing);
    final result = {
      'title': 'Résultats à examiner lundi',
      'summary': 'S',
      'participants': ['Amira', '', 'Karim'],
      'decision_details': [
        {'text': 'Voir lundi', 'quote': 'on va voir lundi', 'segment': 0, 'start': 1.0}
      ],
      'tasks': [],
      'segments': [
        {'start': 1.0, 'end': 4.0, 'text': 'On va voir lundi.'}
      ],
    };
    test('the server title replaces a name nobody chose, people and quotes are kept', () {
      final m = applyResult(base, result, useServerTitle: true);
      expect(m.title, 'Résultats à examiner lundi');
      expect(m.participants, ['Amira', 'Karim']);
      expect(m.decisions.single.quote, 'on va voir lundi');
    });
    test('a name the person typed is never replaced', () {
      expect(applyResult(base, result).title, 'New Recording 2');
    });
    test('participants and quotes are stored and read back', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = DriftMeetingRepository(db);
      await repo.save(applyResult(base, result));
      final back = (await repo.watch('a').first)!;
      expect(back.participants, ['Amira', 'Karim']);
      expect(back.decisions.single.quote, 'on va voir lundi');
      await db.close();
    });
  });

  group('applyResult (older flat shape, no times)', () {
    final base = Meeting(
        id: 'a', title: 'My name', date: DateTime(2026), durationSec: 0, cassette: Cassette.teal,
        status: MeetingStatus.processing);
    test('maps the flat server JSON to a finished meeting and keeps the chosen title', () {
      final m = applyResult(base, {
        'title': 'Server title',
        'summary': 'S',
        'decisions': ['Ship on Friday'],
        'tasks': [
          {'description': 'Send it', 'owner': 'Karim', 'due': null},
          {'description': 'Check costs', 'owner': null, 'due': 'Friday'},
          {'description': 'Call', 'owner': 'null', 'due': ''},
        ],
        'transcript': 'Hello.\n\nKarim will send it.',
      });
      expect(m.title, 'My name');
      expect(m.status, MeetingStatus.done);
      expect(m.summary, 'S');
      expect(m.durationSec, 0);
      expect(m.decisions.single.text, 'Ship on Friday');
      expect(m.decisions.single.start, isNull);
      expect(m.tasks[0].owner, 'Karim');
      expect(m.tasks[1].owner, isNull);
      expect(m.tasks[1].due, 'Friday');
      expect(m.tasks[2].owner, isNull);
      expect(m.tasks[2].due, isNull);
      expect(m.transcript.map((s) => s.text), ['Hello.', 'Karim will send it.']);
    });

    test('a long one-block transcript is cut into readable lines', () {
      final long = List.generate(12, (i) => 'Sentence number $i is here and it is fairly long.').join(' ');
      final lines = splitTranscript(long);
      expect(lines.length, 4);
      expect(lines.first.text, startsWith('Sentence number 0'));
    });
  });

  test('friendlyError turns server codes into advice', () {
    expect(friendlyError('invalid_audio', null), contains('audio'));
    expect(friendlyError('provider_error', '429 rate limit'), contains('Wait'));
    expect(friendlyError('weird', 'Boom'), 'Boom');
  });

  test('a short recording shows its real length', () {
    expect(minutes(9), '9 s');
    expect(minutes(13), '13 s');
    expect(minutes(59), '59 s');
    expect(minutes(60), '1 min');
    expect(minutes(2520), '42 min');
    expect(lengthParts(13), ('13', 'seconds'));
    expect(lengthParts(2520), ('42', 'minutes'));
  });
}
