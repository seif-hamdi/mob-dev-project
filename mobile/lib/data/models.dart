import 'package:flutter/foundation.dart';

/// The six cassette colours of the design.
enum Cassette { graphite, tomato, petrol, ochre, teal, bone }

enum MeetingStatus { processing, done, failed }

@immutable
class Segment {
  const Segment(this.start, this.text);
  final double start;
  final String text;
}

@immutable
class Decision {
  const Decision(this.text, {this.start, this.quote});
  final String text;

  /// The words of the meeting this decision comes from (null if unknown).
  final String? quote;

  /// Second of the recording where it was said (null for text imports).
  final double? start;
}

@immutable
class TaskItem {
  const TaskItem({
    required this.text,
    this.owner,
    this.due,
    this.done = false,
    this.start,
  });
  final String text;

  /// Null when the meeting never named an owner.
  final String? owner;

  /// Free text as said in the meeting ("Friday"), not a real date.
  final String? due;
  final bool done;
  final double? start;

  TaskItem copyWith({bool? done}) => TaskItem(
        text: text,
        owner: owner,
        due: due,
        done: done ?? this.done,
        start: start,
      );
}

@immutable
class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    required this.date,
    required this.durationSec,
    required this.cassette,
    this.status = MeetingStatus.done,
    this.progress = 1,
    this.step = '',
    this.summary = '',
    this.decisions = const [],
    this.tasks = const [],
    this.transcript = const [],
    this.audioPath,
    this.error,
    this.minutes,
    this.language,
    this.participants = const [],
  });

  final String id;
  final String title;
  final DateTime date;
  final int durationSec;
  final Cassette cassette;
  final MeetingStatus status;

  /// 0..1 while processing.
  final double progress;
  final String step;
  final String summary;
  final List<Decision> decisions;
  final List<TaskItem> tasks;
  final List<Segment> transcript;
  final String? audioPath;
  final String? error;

  /// The minutes (compte rendu) written by the server, as Markdown, in the
  /// language chosen at import. Null for meetings made before or without it.
  final String? minutes;

  /// Language code of the results (the translation target, or the spoken
  /// language). Drives the report: labels and right-to-left for Arabic.
  final String? language;

  /// Names of the people who spoke or were named, as found by the server.
  final List<String> participants;

  bool get isDone => status == MeetingStatus.done;
  int get openTasks => tasks.where((t) => !t.done).length;

  Meeting copyWith({
    String? title,
    Cassette? cassette,
    MeetingStatus? status,
    double? progress,
    String? step,
    String? summary,
    int? durationSec,
    List<Decision>? decisions,
    List<TaskItem>? tasks,
    List<Segment>? transcript,
    String? error,
    String? minutes,
    String? language,
    List<String>? participants,
  }) =>
      Meeting(
        id: id,
        title: title ?? this.title,
        date: date,
        durationSec: durationSec ?? this.durationSec,
        cassette: cassette ?? this.cassette,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        step: step ?? this.step,
        summary: summary ?? this.summary,
        decisions: decisions ?? this.decisions,
        tasks: tasks ?? this.tasks,
        transcript: transcript ?? this.transcript,
        audioPath: audioPath,
        error: error ?? this.error,
        minutes: minutes ?? this.minutes,
        language: language ?? this.language,
        participants: participants ?? this.participants,
      );
}
