import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rembo/data/analysis_service.dart';
import 'package:rembo/data/models.dart';
import 'package:rembo/data/repository.dart';
import 'package:rembo/data/server_analysis_service.dart';

void main() {
  test('transcript file -> real server (fake provider) -> finished meeting', () async {
    HttpOverrides.global = null; // flutter_test blocks real HTTP by default
    final f = File('/tmp/t.txt')
      ..writeAsStringSync('Amira: Can we ship on Friday?\nKarim: Yes. I will send the planning tomorrow.\nAmira: Decided, we ship Friday.\n');
    final repo = InMemoryMeetingRepository([
      Meeting(id: 'm', title: 'E2E', date: DateTime.now(), durationSec: 0, cassette: Cassette.ochre, status: MeetingStatus.processing),
    ]);
    final svc = ServerAnalysisService(repo, ServerAnalysisService.client('http://127.0.0.1:8000'),
        pollEvery: const Duration(milliseconds: 300));
    await svc.run('m', ImportRequest(kind: ImportKind.transcript, path: f.path, fileName: 't.txt', name: 'E2E', cassette: Cassette.ochre));
    final m = (await repo.watch('m').first)!;
    // ignore: avoid_print
    print('${m.status} summary="${m.summary}" decisions=${m.decisions.length} tasks=${m.tasks.map((t) => '${t.text}/${t.owner}')} segs=${m.transcript.length} err=${m.error}');
    expect(m.status, MeetingStatus.done);
    expect(m.transcript, isNotEmpty);
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('audio file + target language -> times, minutes and translation', () async {
    HttpOverrides.global = null;
    final repo = InMemoryMeetingRepository([
      Meeting(id: 'm', title: 'E2E', date: DateTime.now(), durationSec: 0, cassette: Cassette.ochre, status: MeetingStatus.processing),
    ]);
    final svc = ServerAnalysisService(repo, ServerAnalysisService.client('http://127.0.0.1:8000'),
        pollEvery: const Duration(milliseconds: 300));
    await svc.run(
        'm',
        const ImportRequest(
            kind: ImportKind.audio, path: '/tmp/t.wav', fileName: 't.wav', name: 'E2E', cassette: Cassette.ochre, targetLanguage: 'fr'));
    final m = (await repo.watch('m').first)!;
    expect(m.error, isNull);
    expect(m.status, MeetingStatus.done);
    expect(m.durationSec, 8);
    expect(m.transcript.map((s) => s.start), [0.5, 3.0, 6.0]);
    expect(m.tasks.single.start, 3.0);
    expect(m.tasks.single.owner, 'Karim');
    expect(m.decisions.single.start, 6.0); // segment 99 was wrong, found again from the quote
    expect(m.minutes, contains('# Sprint'));
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('pasted text and an .srt file both reach the server as transcripts', () async {
    HttpOverrides.global = null;
    Future<Meeting> run(ImportRequest req) async {
      final repo = InMemoryMeetingRepository([
        Meeting(id: 'm', title: 'E2E', date: DateTime.now(), durationSec: 0, cassette: Cassette.ochre, status: MeetingStatus.processing),
      ]);
      final svc = ServerAnalysisService(repo, ServerAnalysisService.client('http://127.0.0.1:8000'),
          pollEvery: const Duration(milliseconds: 300));
      await svc.run('m', req);
      return (await repo.watch('m').first)!;
    }

    final pasted = await run(const ImportRequest(
        kind: ImportKind.transcript, path: '', fileName: 'pasted.txt', name: 'P', cassette: Cassette.ochre,
        text: 'Amira: can we ship Friday?\nKarim: yes, I will send the planning.'));
    expect(pasted.error, isNull);
    expect(pasted.status, MeetingStatus.done);
    expect(pasted.transcript.length, 2);
    expect(pasted.durationSec, 0); // no times for typed text

    final srt = File('/tmp/t.srt')
      ..writeAsStringSync('1\n00:00:01,000 --> 00:00:03,000\nAmira: can we ship Friday?\n\n2\n00:00:03,000 --> 00:00:06,000\nKarim: yes, I will send the planning.\n');
    final fromSrt = await run(ImportRequest(kind: ImportKind.transcript, path: srt.path, fileName: 't.srt', name: 'S', cassette: Cassette.ochre));
    expect(fromSrt.error, isNull);
    expect(fromSrt.transcript.map((s) => s.text), ['Amira: can we ship Friday?', 'Karim: yes, I will send the planning.']);
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('unreachable server -> failed with a clear message', () async {
    HttpOverrides.global = null;
    final repo = InMemoryMeetingRepository([
      Meeting(id: 'm', title: 'E2E', date: DateTime.now(), durationSec: 0, cassette: Cassette.ochre, status: MeetingStatus.processing),
    ]);
    final svc = ServerAnalysisService(repo, ServerAnalysisService.client('http://127.0.0.1:9'));
    await svc.run('m', const ImportRequest(kind: ImportKind.transcript, path: '/tmp/t.txt', fileName: 't.txt', name: 'x', cassette: Cassette.ochre));
    final m = (await repo.watch('m').first)!;
    // ignore: avoid_print
    print(m.error);
    expect(m.status, MeetingStatus.failed);
  });
}
