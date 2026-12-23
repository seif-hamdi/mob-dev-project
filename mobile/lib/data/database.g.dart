// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MeetingsTable extends Meetings
    with TableInfo<$MeetingsTable, MeetingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeetingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cassetteMeta = const VerificationMeta(
    'cassette',
  );
  @override
  late final GeneratedColumn<String> cassette = GeneratedColumn<String>(
    'cassette',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<String> step = GeneratedColumn<String>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<String> minutes = GeneratedColumn<String>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _participantsMeta = const VerificationMeta(
    'participants',
  );
  @override
  late final GeneratedColumn<String> participants = GeneratedColumn<String>(
    'participants',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    date,
    durationSec,
    cassette,
    status,
    progress,
    step,
    summary,
    audioPath,
    error,
    minutes,
    language,
    participants,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meetings';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeetingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('cassette')) {
      context.handle(
        _cassetteMeta,
        cassette.isAcceptableOrUnknown(data['cassette']!, _cassetteMeta),
      );
    } else if (isInserting) {
      context.missing(_cassetteMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('participants')) {
      context.handle(
        _participantsMeta,
        participants.isAcceptableOrUnknown(
          data['participants']!,
          _participantsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MeetingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeetingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      cassette: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cassette'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}minutes'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      participants: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}participants'],
      ),
    );
  }

  @override
  $MeetingsTable createAlias(String alias) {
    return $MeetingsTable(attachedDatabase, alias);
  }
}

class MeetingRow extends DataClass implements Insertable<MeetingRow> {
  final String id;
  final String title;
  final DateTime date;
  final int durationSec;
  final String cassette;
  final String status;
  final double progress;
  final String step;
  final String summary;
  final String? audioPath;
  final String? error;
  final String? minutes;
  final String? language;
  final String? participants;
  const MeetingRow({
    required this.id,
    required this.title,
    required this.date,
    required this.durationSec,
    required this.cassette,
    required this.status,
    required this.progress,
    required this.step,
    required this.summary,
    this.audioPath,
    this.error,
    this.minutes,
    this.language,
    this.participants,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<DateTime>(date);
    map['duration_sec'] = Variable<int>(durationSec);
    map['cassette'] = Variable<String>(cassette);
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    map['step'] = Variable<String>(step);
    map['summary'] = Variable<String>(summary);
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<String>(minutes);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || participants != null) {
      map['participants'] = Variable<String>(participants);
    }
    return map;
  }

  MeetingsCompanion toCompanion(bool nullToAbsent) {
    return MeetingsCompanion(
      id: Value(id),
      title: Value(title),
      date: Value(date),
      durationSec: Value(durationSec),
      cassette: Value(cassette),
      status: Value(status),
      progress: Value(progress),
      step: Value(step),
      summary: Value(summary),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      participants: participants == null && nullToAbsent
          ? const Value.absent()
          : Value(participants),
    );
  }

  factory MeetingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeetingRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<DateTime>(json['date']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      cassette: serializer.fromJson<String>(json['cassette']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      step: serializer.fromJson<String>(json['step']),
      summary: serializer.fromJson<String>(json['summary']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      error: serializer.fromJson<String?>(json['error']),
      minutes: serializer.fromJson<String?>(json['minutes']),
      language: serializer.fromJson<String?>(json['language']),
      participants: serializer.fromJson<String?>(json['participants']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<DateTime>(date),
      'durationSec': serializer.toJson<int>(durationSec),
      'cassette': serializer.toJson<String>(cassette),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'step': serializer.toJson<String>(step),
      'summary': serializer.toJson<String>(summary),
      'audioPath': serializer.toJson<String?>(audioPath),
      'error': serializer.toJson<String?>(error),
      'minutes': serializer.toJson<String?>(minutes),
      'language': serializer.toJson<String?>(language),
      'participants': serializer.toJson<String?>(participants),
    };
  }

  MeetingRow copyWith({
    String? id,
    String? title,
    DateTime? date,
    int? durationSec,
    String? cassette,
    String? status,
    double? progress,
    String? step,
    String? summary,
    Value<String?> audioPath = const Value.absent(),
    Value<String?> error = const Value.absent(),
    Value<String?> minutes = const Value.absent(),
    Value<String?> language = const Value.absent(),
    Value<String?> participants = const Value.absent(),
  }) => MeetingRow(
    id: id ?? this.id,
    title: title ?? this.title,
    date: date ?? this.date,
    durationSec: durationSec ?? this.durationSec,
    cassette: cassette ?? this.cassette,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    step: step ?? this.step,
    summary: summary ?? this.summary,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    error: error.present ? error.value : this.error,
    minutes: minutes.present ? minutes.value : this.minutes,
    language: language.present ? language.value : this.language,
    participants: participants.present ? participants.value : this.participants,
  );
  MeetingRow copyWithCompanion(MeetingsCompanion data) {
    return MeetingRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      cassette: data.cassette.present ? data.cassette.value : this.cassette,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      step: data.step.present ? data.step.value : this.step,
      summary: data.summary.present ? data.summary.value : this.summary,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      error: data.error.present ? data.error.value : this.error,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      language: data.language.present ? data.language.value : this.language,
      participants: data.participants.present
          ? data.participants.value
          : this.participants,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeetingRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('durationSec: $durationSec, ')
          ..write('cassette: $cassette, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('step: $step, ')
          ..write('summary: $summary, ')
          ..write('audioPath: $audioPath, ')
          ..write('error: $error, ')
          ..write('minutes: $minutes, ')
          ..write('language: $language, ')
          ..write('participants: $participants')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    date,
    durationSec,
    cassette,
    status,
    progress,
    step,
    summary,
    audioPath,
    error,
    minutes,
    language,
    participants,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeetingRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.date == this.date &&
          other.durationSec == this.durationSec &&
          other.cassette == this.cassette &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.step == this.step &&
          other.summary == this.summary &&
          other.audioPath == this.audioPath &&
          other.error == this.error &&
          other.minutes == this.minutes &&
          other.language == this.language &&
          other.participants == this.participants);
}

class MeetingsCompanion extends UpdateCompanion<MeetingRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> date;
  final Value<int> durationSec;
  final Value<String> cassette;
  final Value<String> status;
  final Value<double> progress;
  final Value<String> step;
  final Value<String> summary;
  final Value<String?> audioPath;
  final Value<String?> error;
  final Value<String?> minutes;
  final Value<String?> language;
  final Value<String?> participants;
  final Value<int> rowid;
  const MeetingsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.cassette = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.step = const Value.absent(),
    this.summary = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.error = const Value.absent(),
    this.minutes = const Value.absent(),
    this.language = const Value.absent(),
    this.participants = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeetingsCompanion.insert({
    required String id,
    required String title,
    required DateTime date,
    this.durationSec = const Value.absent(),
    required String cassette,
    required String status,
    this.progress = const Value.absent(),
    this.step = const Value.absent(),
    this.summary = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.error = const Value.absent(),
    this.minutes = const Value.absent(),
    this.language = const Value.absent(),
    this.participants = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       date = Value(date),
       cassette = Value(cassette),
       status = Value(status);
  static Insertable<MeetingRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<int>? durationSec,
    Expression<String>? cassette,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<String>? step,
    Expression<String>? summary,
    Expression<String>? audioPath,
    Expression<String>? error,
    Expression<String>? minutes,
    Expression<String>? language,
    Expression<String>? participants,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (durationSec != null) 'duration_sec': durationSec,
      if (cassette != null) 'cassette': cassette,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (step != null) 'step': step,
      if (summary != null) 'summary': summary,
      if (audioPath != null) 'audio_path': audioPath,
      if (error != null) 'error': error,
      if (minutes != null) 'minutes': minutes,
      if (language != null) 'language': language,
      if (participants != null) 'participants': participants,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeetingsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? date,
    Value<int>? durationSec,
    Value<String>? cassette,
    Value<String>? status,
    Value<double>? progress,
    Value<String>? step,
    Value<String>? summary,
    Value<String?>? audioPath,
    Value<String?>? error,
    Value<String?>? minutes,
    Value<String?>? language,
    Value<String?>? participants,
    Value<int>? rowid,
  }) {
    return MeetingsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      durationSec: durationSec ?? this.durationSec,
      cassette: cassette ?? this.cassette,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      step: step ?? this.step,
      summary: summary ?? this.summary,
      audioPath: audioPath ?? this.audioPath,
      error: error ?? this.error,
      minutes: minutes ?? this.minutes,
      language: language ?? this.language,
      participants: participants ?? this.participants,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (cassette.present) {
      map['cassette'] = Variable<String>(cassette.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (step.present) {
      map['step'] = Variable<String>(step.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<String>(minutes.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (participants.present) {
      map['participants'] = Variable<String>(participants.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeetingsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('durationSec: $durationSec, ')
          ..write('cassette: $cassette, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('step: $step, ')
          ..write('summary: $summary, ')
          ..write('audioPath: $audioPath, ')
          ..write('error: $error, ')
          ..write('minutes: $minutes, ')
          ..write('language: $language, ')
          ..write('participants: $participants, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DecisionRowsTable extends DecisionRows
    with TableInfo<$DecisionRowsTable, DecisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecisionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _meetingIdMeta = const VerificationMeta(
    'meetingId',
  );
  @override
  late final GeneratedColumn<String> meetingId = GeneratedColumn<String>(
    'meeting_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meetings (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _text_Meta = const VerificationMeta('text_');
  @override
  late final GeneratedColumn<String> text_ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<double> start = GeneratedColumn<double>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
    'quote',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    meetingId,
    position,
    text_,
    start,
    quote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decision_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DecisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meeting_id')) {
      context.handle(
        _meetingIdMeta,
        meetingId.isAcceptableOrUnknown(data['meeting_id']!, _meetingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_meetingIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text_Meta,
        text_.isAcceptableOrUnknown(data['text']!, _text_Meta),
      );
    } else if (isInserting) {
      context.missing(_text_Meta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    if (data.containsKey('quote')) {
      context.handle(
        _quoteMeta,
        quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DecisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DecisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      meetingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      text_: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start'],
      ),
      quote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote'],
      ),
    );
  }

  @override
  $DecisionRowsTable createAlias(String alias) {
    return $DecisionRowsTable(attachedDatabase, alias);
  }
}

class DecisionRow extends DataClass implements Insertable<DecisionRow> {
  final int id;
  final String meetingId;
  final int position;
  final String text_;
  final double? start;
  final String? quote;
  const DecisionRow({
    required this.id,
    required this.meetingId,
    required this.position,
    required this.text_,
    this.start,
    this.quote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meeting_id'] = Variable<String>(meetingId);
    map['position'] = Variable<int>(position);
    map['text'] = Variable<String>(text_);
    if (!nullToAbsent || start != null) {
      map['start'] = Variable<double>(start);
    }
    if (!nullToAbsent || quote != null) {
      map['quote'] = Variable<String>(quote);
    }
    return map;
  }

  DecisionRowsCompanion toCompanion(bool nullToAbsent) {
    return DecisionRowsCompanion(
      id: Value(id),
      meetingId: Value(meetingId),
      position: Value(position),
      text_: Value(text_),
      start: start == null && nullToAbsent
          ? const Value.absent()
          : Value(start),
      quote: quote == null && nullToAbsent
          ? const Value.absent()
          : Value(quote),
    );
  }

  factory DecisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DecisionRow(
      id: serializer.fromJson<int>(json['id']),
      meetingId: serializer.fromJson<String>(json['meetingId']),
      position: serializer.fromJson<int>(json['position']),
      text_: serializer.fromJson<String>(json['text_']),
      start: serializer.fromJson<double?>(json['start']),
      quote: serializer.fromJson<String?>(json['quote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'meetingId': serializer.toJson<String>(meetingId),
      'position': serializer.toJson<int>(position),
      'text_': serializer.toJson<String>(text_),
      'start': serializer.toJson<double?>(start),
      'quote': serializer.toJson<String?>(quote),
    };
  }

  DecisionRow copyWith({
    int? id,
    String? meetingId,
    int? position,
    String? text_,
    Value<double?> start = const Value.absent(),
    Value<String?> quote = const Value.absent(),
  }) => DecisionRow(
    id: id ?? this.id,
    meetingId: meetingId ?? this.meetingId,
    position: position ?? this.position,
    text_: text_ ?? this.text_,
    start: start.present ? start.value : this.start,
    quote: quote.present ? quote.value : this.quote,
  );
  DecisionRow copyWithCompanion(DecisionRowsCompanion data) {
    return DecisionRow(
      id: data.id.present ? data.id.value : this.id,
      meetingId: data.meetingId.present ? data.meetingId.value : this.meetingId,
      position: data.position.present ? data.position.value : this.position,
      text_: data.text_.present ? data.text_.value : this.text_,
      start: data.start.present ? data.start.value : this.start,
      quote: data.quote.present ? data.quote.value : this.quote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DecisionRow(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('position: $position, ')
          ..write('text_: $text_, ')
          ..write('start: $start, ')
          ..write('quote: $quote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, meetingId, position, text_, start, quote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DecisionRow &&
          other.id == this.id &&
          other.meetingId == this.meetingId &&
          other.position == this.position &&
          other.text_ == this.text_ &&
          other.start == this.start &&
          other.quote == this.quote);
}

class DecisionRowsCompanion extends UpdateCompanion<DecisionRow> {
  final Value<int> id;
  final Value<String> meetingId;
  final Value<int> position;
  final Value<String> text_;
  final Value<double?> start;
  final Value<String?> quote;
  const DecisionRowsCompanion({
    this.id = const Value.absent(),
    this.meetingId = const Value.absent(),
    this.position = const Value.absent(),
    this.text_ = const Value.absent(),
    this.start = const Value.absent(),
    this.quote = const Value.absent(),
  });
  DecisionRowsCompanion.insert({
    this.id = const Value.absent(),
    required String meetingId,
    required int position,
    required String text_,
    this.start = const Value.absent(),
    this.quote = const Value.absent(),
  }) : meetingId = Value(meetingId),
       position = Value(position),
       text_ = Value(text_);
  static Insertable<DecisionRow> custom({
    Expression<int>? id,
    Expression<String>? meetingId,
    Expression<int>? position,
    Expression<String>? text_,
    Expression<double>? start,
    Expression<String>? quote,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meetingId != null) 'meeting_id': meetingId,
      if (position != null) 'position': position,
      if (text_ != null) 'text': text_,
      if (start != null) 'start': start,
      if (quote != null) 'quote': quote,
    });
  }

  DecisionRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? meetingId,
    Value<int>? position,
    Value<String>? text_,
    Value<double?>? start,
    Value<String?>? quote,
  }) {
    return DecisionRowsCompanion(
      id: id ?? this.id,
      meetingId: meetingId ?? this.meetingId,
      position: position ?? this.position,
      text_: text_ ?? this.text_,
      start: start ?? this.start,
      quote: quote ?? this.quote,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (meetingId.present) {
      map['meeting_id'] = Variable<String>(meetingId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (text_.present) {
      map['text'] = Variable<String>(text_.value);
    }
    if (start.present) {
      map['start'] = Variable<double>(start.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecisionRowsCompanion(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('position: $position, ')
          ..write('text_: $text_, ')
          ..write('start: $start, ')
          ..write('quote: $quote')
          ..write(')'))
        .toString();
  }
}

class $TaskRowsTable extends TaskRows with TableInfo<$TaskRowsTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _meetingIdMeta = const VerificationMeta(
    'meetingId',
  );
  @override
  late final GeneratedColumn<String> meetingId = GeneratedColumn<String>(
    'meeting_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meetings (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _text_Meta = const VerificationMeta('text_');
  @override
  late final GeneratedColumn<String> text_ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<double> start = GeneratedColumn<double>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    meetingId,
    position,
    text_,
    owner,
    due,
    done,
    start,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meeting_id')) {
      context.handle(
        _meetingIdMeta,
        meetingId.isAcceptableOrUnknown(data['meeting_id']!, _meetingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_meetingIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text_Meta,
        text_.isAcceptableOrUnknown(data['text']!, _text_Meta),
      );
    } else if (isInserting) {
      context.missing(_text_Meta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      meetingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      text_: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      ),
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start'],
      ),
    );
  }

  @override
  $TaskRowsTable createAlias(String alias) {
    return $TaskRowsTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final int id;
  final String meetingId;
  final int position;
  final String text_;
  final String? owner;
  final String? due;
  final bool done;
  final double? start;
  const TaskRow({
    required this.id,
    required this.meetingId,
    required this.position,
    required this.text_,
    this.owner,
    this.due,
    required this.done,
    this.start,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meeting_id'] = Variable<String>(meetingId);
    map['position'] = Variable<int>(position);
    map['text'] = Variable<String>(text_);
    if (!nullToAbsent || owner != null) {
      map['owner'] = Variable<String>(owner);
    }
    if (!nullToAbsent || due != null) {
      map['due'] = Variable<String>(due);
    }
    map['done'] = Variable<bool>(done);
    if (!nullToAbsent || start != null) {
      map['start'] = Variable<double>(start);
    }
    return map;
  }

  TaskRowsCompanion toCompanion(bool nullToAbsent) {
    return TaskRowsCompanion(
      id: Value(id),
      meetingId: Value(meetingId),
      position: Value(position),
      text_: Value(text_),
      owner: owner == null && nullToAbsent
          ? const Value.absent()
          : Value(owner),
      due: due == null && nullToAbsent ? const Value.absent() : Value(due),
      done: Value(done),
      start: start == null && nullToAbsent
          ? const Value.absent()
          : Value(start),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<int>(json['id']),
      meetingId: serializer.fromJson<String>(json['meetingId']),
      position: serializer.fromJson<int>(json['position']),
      text_: serializer.fromJson<String>(json['text_']),
      owner: serializer.fromJson<String?>(json['owner']),
      due: serializer.fromJson<String?>(json['due']),
      done: serializer.fromJson<bool>(json['done']),
      start: serializer.fromJson<double?>(json['start']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'meetingId': serializer.toJson<String>(meetingId),
      'position': serializer.toJson<int>(position),
      'text_': serializer.toJson<String>(text_),
      'owner': serializer.toJson<String?>(owner),
      'due': serializer.toJson<String?>(due),
      'done': serializer.toJson<bool>(done),
      'start': serializer.toJson<double?>(start),
    };
  }

  TaskRow copyWith({
    int? id,
    String? meetingId,
    int? position,
    String? text_,
    Value<String?> owner = const Value.absent(),
    Value<String?> due = const Value.absent(),
    bool? done,
    Value<double?> start = const Value.absent(),
  }) => TaskRow(
    id: id ?? this.id,
    meetingId: meetingId ?? this.meetingId,
    position: position ?? this.position,
    text_: text_ ?? this.text_,
    owner: owner.present ? owner.value : this.owner,
    due: due.present ? due.value : this.due,
    done: done ?? this.done,
    start: start.present ? start.value : this.start,
  );
  TaskRow copyWithCompanion(TaskRowsCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      meetingId: data.meetingId.present ? data.meetingId.value : this.meetingId,
      position: data.position.present ? data.position.value : this.position,
      text_: data.text_.present ? data.text_.value : this.text_,
      owner: data.owner.present ? data.owner.value : this.owner,
      due: data.due.present ? data.due.value : this.due,
      done: data.done.present ? data.done.value : this.done,
      start: data.start.present ? data.start.value : this.start,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('position: $position, ')
          ..write('text_: $text_, ')
          ..write('owner: $owner, ')
          ..write('due: $due, ')
          ..write('done: $done, ')
          ..write('start: $start')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, meetingId, position, text_, owner, due, done, start);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.meetingId == this.meetingId &&
          other.position == this.position &&
          other.text_ == this.text_ &&
          other.owner == this.owner &&
          other.due == this.due &&
          other.done == this.done &&
          other.start == this.start);
}

class TaskRowsCompanion extends UpdateCompanion<TaskRow> {
  final Value<int> id;
  final Value<String> meetingId;
  final Value<int> position;
  final Value<String> text_;
  final Value<String?> owner;
  final Value<String?> due;
  final Value<bool> done;
  final Value<double?> start;
  const TaskRowsCompanion({
    this.id = const Value.absent(),
    this.meetingId = const Value.absent(),
    this.position = const Value.absent(),
    this.text_ = const Value.absent(),
    this.owner = const Value.absent(),
    this.due = const Value.absent(),
    this.done = const Value.absent(),
    this.start = const Value.absent(),
  });
  TaskRowsCompanion.insert({
    this.id = const Value.absent(),
    required String meetingId,
    required int position,
    required String text_,
    this.owner = const Value.absent(),
    this.due = const Value.absent(),
    this.done = const Value.absent(),
    this.start = const Value.absent(),
  }) : meetingId = Value(meetingId),
       position = Value(position),
       text_ = Value(text_);
  static Insertable<TaskRow> custom({
    Expression<int>? id,
    Expression<String>? meetingId,
    Expression<int>? position,
    Expression<String>? text_,
    Expression<String>? owner,
    Expression<String>? due,
    Expression<bool>? done,
    Expression<double>? start,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meetingId != null) 'meeting_id': meetingId,
      if (position != null) 'position': position,
      if (text_ != null) 'text': text_,
      if (owner != null) 'owner': owner,
      if (due != null) 'due': due,
      if (done != null) 'done': done,
      if (start != null) 'start': start,
    });
  }

  TaskRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? meetingId,
    Value<int>? position,
    Value<String>? text_,
    Value<String?>? owner,
    Value<String?>? due,
    Value<bool>? done,
    Value<double?>? start,
  }) {
    return TaskRowsCompanion(
      id: id ?? this.id,
      meetingId: meetingId ?? this.meetingId,
      position: position ?? this.position,
      text_: text_ ?? this.text_,
      owner: owner ?? this.owner,
      due: due ?? this.due,
      done: done ?? this.done,
      start: start ?? this.start,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (meetingId.present) {
      map['meeting_id'] = Variable<String>(meetingId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (text_.present) {
      map['text'] = Variable<String>(text_.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (start.present) {
      map['start'] = Variable<double>(start.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskRowsCompanion(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('position: $position, ')
          ..write('text_: $text_, ')
          ..write('owner: $owner, ')
          ..write('due: $due, ')
          ..write('done: $done, ')
          ..write('start: $start')
          ..write(')'))
        .toString();
  }
}

class $SegmentRowsTable extends SegmentRows
    with TableInfo<$SegmentRowsTable, SegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SegmentRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _meetingIdMeta = const VerificationMeta(
    'meetingId',
  );
  @override
  late final GeneratedColumn<String> meetingId = GeneratedColumn<String>(
    'meeting_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meetings (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<double> start = GeneratedColumn<double>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _text_Meta = const VerificationMeta('text_');
  @override
  late final GeneratedColumn<String> text_ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, meetingId, position, start, text_];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'segment_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meeting_id')) {
      context.handle(
        _meetingIdMeta,
        meetingId.isAcceptableOrUnknown(data['meeting_id']!, _meetingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_meetingIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text_Meta,
        text_.isAcceptableOrUnknown(data['text']!, _text_Meta),
      );
    } else if (isInserting) {
      context.missing(_text_Meta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SegmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      meetingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meeting_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start'],
      )!,
      text_: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  $SegmentRowsTable createAlias(String alias) {
    return $SegmentRowsTable(attachedDatabase, alias);
  }
}

class SegmentRow extends DataClass implements Insertable<SegmentRow> {
  final int id;
  final String meetingId;
  final int position;
  final double start;
  final String text_;
  const SegmentRow({
    required this.id,
    required this.meetingId,
    required this.position,
    required this.start,
    required this.text_,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meeting_id'] = Variable<String>(meetingId);
    map['position'] = Variable<int>(position);
    map['start'] = Variable<double>(start);
    map['text'] = Variable<String>(text_);
    return map;
  }

  SegmentRowsCompanion toCompanion(bool nullToAbsent) {
    return SegmentRowsCompanion(
      id: Value(id),
      meetingId: Value(meetingId),
      position: Value(position),
      start: Value(start),
      text_: Value(text_),
    );
  }

  factory SegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SegmentRow(
      id: serializer.fromJson<int>(json['id']),
      meetingId: serializer.fromJson<String>(json['meetingId']),
      position: serializer.fromJson<int>(json['position']),
      start: serializer.fromJson<double>(json['start']),
      text_: serializer.fromJson<String>(json['text_']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'meetingId': serializer.toJson<String>(meetingId),
      'position': serializer.toJson<int>(position),
      'start': serializer.toJson<double>(start),
      'text_': serializer.toJson<String>(text_),
    };
  }

  SegmentRow copyWith({
    int? id,
    String? meetingId,
    int? position,
    double? start,
    String? text_,
  }) => SegmentRow(
    id: id ?? this.id,
    meetingId: meetingId ?? this.meetingId,
    position: position ?? this.position,
    start: start ?? this.start,
    text_: text_ ?? this.text_,
  );
  SegmentRow copyWithCompanion(SegmentRowsCompanion data) {
    return SegmentRow(
      id: data.id.present ? data.id.value : this.id,
      meetingId: data.meetingId.present ? data.meetingId.value : this.meetingId,
      position: data.position.present ? data.position.value : this.position,
      start: data.start.present ? data.start.value : this.start,
      text_: data.text_.present ? data.text_.value : this.text_,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SegmentRow(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('position: $position, ')
          ..write('start: $start, ')
          ..write('text_: $text_')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, meetingId, position, start, text_);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SegmentRow &&
          other.id == this.id &&
          other.meetingId == this.meetingId &&
          other.position == this.position &&
          other.start == this.start &&
          other.text_ == this.text_);
}

class SegmentRowsCompanion extends UpdateCompanion<SegmentRow> {
  final Value<int> id;
  final Value<String> meetingId;
  final Value<int> position;
  final Value<double> start;
  final Value<String> text_;
  const SegmentRowsCompanion({
    this.id = const Value.absent(),
    this.meetingId = const Value.absent(),
    this.position = const Value.absent(),
    this.start = const Value.absent(),
    this.text_ = const Value.absent(),
  });
  SegmentRowsCompanion.insert({
    this.id = const Value.absent(),
    required String meetingId,
    required int position,
    required double start,
    required String text_,
  }) : meetingId = Value(meetingId),
       position = Value(position),
       start = Value(start),
       text_ = Value(text_);
  static Insertable<SegmentRow> custom({
    Expression<int>? id,
    Expression<String>? meetingId,
    Expression<int>? position,
    Expression<double>? start,
    Expression<String>? text_,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meetingId != null) 'meeting_id': meetingId,
      if (position != null) 'position': position,
      if (start != null) 'start': start,
      if (text_ != null) 'text': text_,
    });
  }

  SegmentRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? meetingId,
    Value<int>? position,
    Value<double>? start,
    Value<String>? text_,
  }) {
    return SegmentRowsCompanion(
      id: id ?? this.id,
      meetingId: meetingId ?? this.meetingId,
      position: position ?? this.position,
      start: start ?? this.start,
      text_: text_ ?? this.text_,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (meetingId.present) {
      map['meeting_id'] = Variable<String>(meetingId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (start.present) {
      map['start'] = Variable<double>(start.value);
    }
    if (text_.present) {
      map['text'] = Variable<String>(text_.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SegmentRowsCompanion(')
          ..write('id: $id, ')
          ..write('meetingId: $meetingId, ')
          ..write('position: $position, ')
          ..write('start: $start, ')
          ..write('text_: $text_')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MeetingsTable meetings = $MeetingsTable(this);
  late final $DecisionRowsTable decisionRows = $DecisionRowsTable(this);
  late final $TaskRowsTable taskRows = $TaskRowsTable(this);
  late final $SegmentRowsTable segmentRows = $SegmentRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    meetings,
    decisionRows,
    taskRows,
    segmentRows,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meetings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('decision_rows', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meetings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('task_rows', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meetings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('segment_rows', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MeetingsTableCreateCompanionBuilder = MeetingsCompanion Function({
  required String id,
  required String title,
  required DateTime date,
  Value<int> durationSec,
  required String cassette,
  required String status,
  Value<double> progress,
  Value<String> step,
  Value<String> summary,
  Value<String?> audioPath,
  Value<String?> error,
  Value<String?> minutes,
  Value<String?> language,
  Value<String?> participants,
  Value<int> rowid,
});
typedef $$MeetingsTableUpdateCompanionBuilder = MeetingsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<DateTime> date,
  Value<int> durationSec,
  Value<String> cassette,
  Value<String> status,
  Value<double> progress,
  Value<String> step,
  Value<String> summary,
  Value<String?> audioPath,
  Value<String?> error,
  Value<String?> minutes,
  Value<String?> language,
  Value<String?> participants,
  Value<int> rowid,
});

final class $$MeetingsTableReferences
    extends BaseReferences<_$AppDatabase, $MeetingsTable, MeetingRow> {
  $$MeetingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DecisionRowsTable, List<DecisionRow>>
  _decisionRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.decisionRows,
    aliasName: 'meetings__id__decision_rows__meeting_id',
  );

  $$DecisionRowsTableProcessedTableManager get decisionRowsRefs {
    final manager = $$DecisionRowsTableTableManager(
      $_db,
      $_db.decisionRows,
    ).filter((f) => f.meetingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_decisionRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaskRowsTable, List<TaskRow>> _taskRowsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.taskRows,
    aliasName: 'meetings__id__task_rows__meeting_id',
  );

  $$TaskRowsTableProcessedTableManager get taskRowsRefs {
    final manager = $$TaskRowsTableTableManager(
      $_db,
      $_db.taskRows,
    ).filter((f) => f.meetingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SegmentRowsTable, List<SegmentRow>>
  _segmentRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.segmentRows,
    aliasName: 'meetings__id__segment_rows__meeting_id',
  );

  $$SegmentRowsTableProcessedTableManager get segmentRowsRefs {
    final manager = $$SegmentRowsTableTableManager(
      $_db,
      $_db.segmentRows,
    ).filter((f) => f.meetingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_segmentRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MeetingsTableFilterComposer
    extends Composer<_$AppDatabase, $MeetingsTable> {
  $$MeetingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cassette => $composableBuilder(
    column: $table.cassette,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get participants => $composableBuilder(
    column: $table.participants,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> decisionRowsRefs(
    Expression<bool> Function($$DecisionRowsTableFilterComposer f) f,
  ) {
    final $$DecisionRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisionRows,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionRowsTableFilterComposer(
            $db: $db,
            $table: $db.decisionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taskRowsRefs(
    Expression<bool> Function($$TaskRowsTableFilterComposer f) f,
  ) {
    final $$TaskRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskRows,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskRowsTableFilterComposer(
            $db: $db,
            $table: $db.taskRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> segmentRowsRefs(
    Expression<bool> Function($$SegmentRowsTableFilterComposer f) f,
  ) {
    final $$SegmentRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentRows,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentRowsTableFilterComposer(
            $db: $db,
            $table: $db.segmentRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MeetingsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeetingsTable> {
  $$MeetingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cassette => $composableBuilder(
    column: $table.cassette,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get participants => $composableBuilder(
    column: $table.participants,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MeetingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeetingsTable> {
  $$MeetingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cassette =>
      $composableBuilder(column: $table.cassette, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<String> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get participants => $composableBuilder(
    column: $table.participants,
    builder: (column) => column,
  );

  Expression<T> decisionRowsRefs<T extends Object>(
    Expression<T> Function($$DecisionRowsTableAnnotationComposer a) f,
  ) {
    final $$DecisionRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisionRows,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.decisionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taskRowsRefs<T extends Object>(
    Expression<T> Function($$TaskRowsTableAnnotationComposer a) f,
  ) {
    final $$TaskRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskRows,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> segmentRowsRefs<T extends Object>(
    Expression<T> Function($$SegmentRowsTableAnnotationComposer a) f,
  ) {
    final $$SegmentRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.segmentRows,
      getReferencedColumn: (t) => t.meetingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SegmentRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.segmentRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MeetingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeetingsTable,
          MeetingRow,
          $$MeetingsTableFilterComposer,
          $$MeetingsTableOrderingComposer,
          $$MeetingsTableAnnotationComposer,
          $$MeetingsTableCreateCompanionBuilder,
          $$MeetingsTableUpdateCompanionBuilder,
          (MeetingRow, $$MeetingsTableReferences),
          MeetingRow,
          PrefetchHooks Function({
            bool decisionRowsRefs,
            bool taskRowsRefs,
            bool segmentRowsRefs,
          })
        > {
  $$MeetingsTableTableManager(_$AppDatabase db, $MeetingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeetingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeetingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeetingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<String> cassette = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String> step = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<String?> minutes = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> participants = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeetingsCompanion(
                id: id,
                title: title,
                date: date,
                durationSec: durationSec,
                cassette: cassette,
                status: status,
                progress: progress,
                step: step,
                summary: summary,
                audioPath: audioPath,
                error: error,
                minutes: minutes,
                language: language,
                participants: participants,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime date,
                Value<int> durationSec = const Value.absent(),
                required String cassette,
                required String status,
                Value<double> progress = const Value.absent(),
                Value<String> step = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<String?> minutes = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> participants = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeetingsCompanion.insert(
                id: id,
                title: title,
                date: date,
                durationSec: durationSec,
                cassette: cassette,
                status: status,
                progress: progress,
                step: step,
                summary: summary,
                audioPath: audioPath,
                error: error,
                minutes: minutes,
                language: language,
                participants: participants,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeetingsTable, MeetingRow>(table),
                  $$MeetingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                decisionRowsRefs = false,
                taskRowsRefs = false,
                segmentRowsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (decisionRowsRefs) db.decisionRows,
                    if (taskRowsRefs) db.taskRows,
                    if (segmentRowsRefs) db.segmentRows,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (decisionRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          MeetingRow,
                          $MeetingsTable,
                          DecisionRow,
                          $DecisionRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MeetingsTableReferences
                              ._decisionRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MeetingsTableReferences(
                                db,
                                table,
                                p0,
                              ).decisionRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'meeting_id',
                          typedResults: items,
                        ),
                      if (taskRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          MeetingRow,
                          $MeetingsTable,
                          TaskRow,
                          $TaskRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MeetingsTableReferences
                              ._taskRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MeetingsTableReferences(
                                db,
                                table,
                                p0,
                              ).taskRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'meeting_id',
                          typedResults: items,
                        ),
                      if (segmentRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          MeetingRow,
                          $MeetingsTable,
                          SegmentRow,
                          $SegmentRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MeetingsTableReferences
                              ._segmentRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MeetingsTableReferences(
                                db,
                                table,
                                p0,
                              ).segmentRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'meeting_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MeetingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeetingsTable,
      MeetingRow,
      $$MeetingsTableFilterComposer,
      $$MeetingsTableOrderingComposer,
      $$MeetingsTableAnnotationComposer,
      $$MeetingsTableCreateCompanionBuilder,
      $$MeetingsTableUpdateCompanionBuilder,
      (MeetingRow, $$MeetingsTableReferences),
      MeetingRow,
      PrefetchHooks Function({
        bool decisionRowsRefs,
        bool taskRowsRefs,
        bool segmentRowsRefs,
      })
    >;
typedef $$DecisionRowsTableCreateCompanionBuilder =
    DecisionRowsCompanion Function({
      Value<int> id,
      required String meetingId,
      required int position,
      required String text_,
      Value<double?> start,
      Value<String?> quote,
    });
typedef $$DecisionRowsTableUpdateCompanionBuilder =
    DecisionRowsCompanion Function({
      Value<int> id,
      Value<String> meetingId,
      Value<int> position,
      Value<String> text_,
      Value<double?> start,
      Value<String?> quote,
    });

final class $$DecisionRowsTableReferences
    extends BaseReferences<_$AppDatabase, $DecisionRowsTable, DecisionRow> {
  $$DecisionRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MeetingsTable _meetingIdTable(_$AppDatabase db) =>
      db.meetings.createAlias('decision_rows__meeting_id__meetings__id');

  $$MeetingsTableProcessedTableManager get meetingId {
    final $_column = $_itemColumn<String>('meeting_id')!;

    final manager = $$MeetingsTableTableManager(
      $_db,
      $_db.meetings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DecisionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DecisionRowsTable> {
  $$DecisionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text_ => $composableBuilder(
    column: $table.text_,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnFilters(column),
  );

  $$MeetingsTableFilterComposer get meetingId {
    final $$MeetingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableFilterComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DecisionRowsTable> {
  $$DecisionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text_ => $composableBuilder(
    column: $table.text_,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnOrderings(column),
  );

  $$MeetingsTableOrderingComposer get meetingId {
    final $$MeetingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableOrderingComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecisionRowsTable> {
  $$DecisionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get text_ =>
      $composableBuilder(column: $table.text_, builder: (column) => column);

  GeneratedColumn<double> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  $$MeetingsTableAnnotationComposer get meetingId {
    final $$MeetingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableAnnotationComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecisionRowsTable,
          DecisionRow,
          $$DecisionRowsTableFilterComposer,
          $$DecisionRowsTableOrderingComposer,
          $$DecisionRowsTableAnnotationComposer,
          $$DecisionRowsTableCreateCompanionBuilder,
          $$DecisionRowsTableUpdateCompanionBuilder,
          (DecisionRow, $$DecisionRowsTableReferences),
          DecisionRow,
          PrefetchHooks Function({bool meetingId})
        > {
  $$DecisionRowsTableTableManager(_$AppDatabase db, $DecisionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecisionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecisionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecisionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> meetingId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> text_ = const Value.absent(),
                Value<double?> start = const Value.absent(),
                Value<String?> quote = const Value.absent(),
              }) => DecisionRowsCompanion(
                id: id,
                meetingId: meetingId,
                position: position,
                text_: text_,
                start: start,
                quote: quote,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String meetingId,
                required int position,
                required String text_,
                Value<double?> start = const Value.absent(),
                Value<String?> quote = const Value.absent(),
              }) => DecisionRowsCompanion.insert(
                id: id,
                meetingId: meetingId,
                position: position,
                text_: text_,
                start: start,
                quote: quote,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecisionRowsTable, DecisionRow>(table),
                  $$DecisionRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({meetingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (meetingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.meetingId,
                        referencedTable: $$DecisionRowsTableReferences
                            ._meetingIdTable(db),
                        referencedColumn: $$DecisionRowsTableReferences
                            ._meetingIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DecisionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecisionRowsTable,
      DecisionRow,
      $$DecisionRowsTableFilterComposer,
      $$DecisionRowsTableOrderingComposer,
      $$DecisionRowsTableAnnotationComposer,
      $$DecisionRowsTableCreateCompanionBuilder,
      $$DecisionRowsTableUpdateCompanionBuilder,
      (DecisionRow, $$DecisionRowsTableReferences),
      DecisionRow,
      PrefetchHooks Function({bool meetingId})
    >;
typedef $$TaskRowsTableCreateCompanionBuilder = TaskRowsCompanion Function({
  Value<int> id,
  required String meetingId,
  required int position,
  required String text_,
  Value<String?> owner,
  Value<String?> due,
  Value<bool> done,
  Value<double?> start,
});
typedef $$TaskRowsTableUpdateCompanionBuilder = TaskRowsCompanion Function({
  Value<int> id,
  Value<String> meetingId,
  Value<int> position,
  Value<String> text_,
  Value<String?> owner,
  Value<String?> due,
  Value<bool> done,
  Value<double?> start,
});

final class $$TaskRowsTableReferences
    extends BaseReferences<_$AppDatabase, $TaskRowsTable, TaskRow> {
  $$TaskRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MeetingsTable _meetingIdTable(_$AppDatabase db) =>
      db.meetings.createAlias('task_rows__meeting_id__meetings__id');

  $$MeetingsTableProcessedTableManager get meetingId {
    final $_column = $_itemColumn<String>('meeting_id')!;

    final manager = $$MeetingsTableTableManager(
      $_db,
      $_db.meetings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaskRowsTableFilterComposer
    extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text_ => $composableBuilder(
    column: $table.text_,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  $$MeetingsTableFilterComposer get meetingId {
    final $$MeetingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableFilterComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text_ => $composableBuilder(
    column: $table.text_,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  $$MeetingsTableOrderingComposer get meetingId {
    final $$MeetingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableOrderingComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskRowsTable> {
  $$TaskRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get text_ =>
      $composableBuilder(column: $table.text_, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<double> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  $$MeetingsTableAnnotationComposer get meetingId {
    final $$MeetingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableAnnotationComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskRowsTable,
          TaskRow,
          $$TaskRowsTableFilterComposer,
          $$TaskRowsTableOrderingComposer,
          $$TaskRowsTableAnnotationComposer,
          $$TaskRowsTableCreateCompanionBuilder,
          $$TaskRowsTableUpdateCompanionBuilder,
          (TaskRow, $$TaskRowsTableReferences),
          TaskRow,
          PrefetchHooks Function({bool meetingId})
        > {
  $$TaskRowsTableTableManager(_$AppDatabase db, $TaskRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> meetingId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> text_ = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<double?> start = const Value.absent(),
              }) => TaskRowsCompanion(
                id: id,
                meetingId: meetingId,
                position: position,
                text_: text_,
                owner: owner,
                due: due,
                done: done,
                start: start,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String meetingId,
                required int position,
                required String text_,
                Value<String?> owner = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<double?> start = const Value.absent(),
              }) => TaskRowsCompanion.insert(
                id: id,
                meetingId: meetingId,
                position: position,
                text_: text_,
                owner: owner,
                due: due,
                done: done,
                start: start,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskRowsTable, TaskRow>(table),
                  $$TaskRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({meetingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (meetingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.meetingId,
                        referencedTable: $$TaskRowsTableReferences
                            ._meetingIdTable(db),
                        referencedColumn: $$TaskRowsTableReferences
                            ._meetingIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TaskRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskRowsTable,
      TaskRow,
      $$TaskRowsTableFilterComposer,
      $$TaskRowsTableOrderingComposer,
      $$TaskRowsTableAnnotationComposer,
      $$TaskRowsTableCreateCompanionBuilder,
      $$TaskRowsTableUpdateCompanionBuilder,
      (TaskRow, $$TaskRowsTableReferences),
      TaskRow,
      PrefetchHooks Function({bool meetingId})
    >;
typedef $$SegmentRowsTableCreateCompanionBuilder =
    SegmentRowsCompanion Function({
      Value<int> id,
      required String meetingId,
      required int position,
      required double start,
      required String text_,
    });
typedef $$SegmentRowsTableUpdateCompanionBuilder =
    SegmentRowsCompanion Function({
      Value<int> id,
      Value<String> meetingId,
      Value<int> position,
      Value<double> start,
      Value<String> text_,
    });

final class $$SegmentRowsTableReferences
    extends BaseReferences<_$AppDatabase, $SegmentRowsTable, SegmentRow> {
  $$SegmentRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MeetingsTable _meetingIdTable(_$AppDatabase db) =>
      db.meetings.createAlias('segment_rows__meeting_id__meetings__id');

  $$MeetingsTableProcessedTableManager get meetingId {
    final $_column = $_itemColumn<String>('meeting_id')!;

    final manager = $$MeetingsTableTableManager(
      $_db,
      $_db.meetings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SegmentRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SegmentRowsTable> {
  $$SegmentRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text_ => $composableBuilder(
    column: $table.text_,
    builder: (column) => ColumnFilters(column),
  );

  $$MeetingsTableFilterComposer get meetingId {
    final $$MeetingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableFilterComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SegmentRowsTable> {
  $$SegmentRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text_ => $composableBuilder(
    column: $table.text_,
    builder: (column) => ColumnOrderings(column),
  );

  $$MeetingsTableOrderingComposer get meetingId {
    final $$MeetingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableOrderingComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SegmentRowsTable> {
  $$SegmentRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get text_ =>
      $composableBuilder(column: $table.text_, builder: (column) => column);

  $$MeetingsTableAnnotationComposer get meetingId {
    final $$MeetingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.meetingId,
      referencedTable: $db.meetings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeetingsTableAnnotationComposer(
            $db: $db,
            $table: $db.meetings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SegmentRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SegmentRowsTable,
          SegmentRow,
          $$SegmentRowsTableFilterComposer,
          $$SegmentRowsTableOrderingComposer,
          $$SegmentRowsTableAnnotationComposer,
          $$SegmentRowsTableCreateCompanionBuilder,
          $$SegmentRowsTableUpdateCompanionBuilder,
          (SegmentRow, $$SegmentRowsTableReferences),
          SegmentRow,
          PrefetchHooks Function({bool meetingId})
        > {
  $$SegmentRowsTableTableManager(_$AppDatabase db, $SegmentRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SegmentRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SegmentRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SegmentRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> meetingId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<double> start = const Value.absent(),
                Value<String> text_ = const Value.absent(),
              }) => SegmentRowsCompanion(
                id: id,
                meetingId: meetingId,
                position: position,
                start: start,
                text_: text_,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String meetingId,
                required int position,
                required double start,
                required String text_,
              }) => SegmentRowsCompanion.insert(
                id: id,
                meetingId: meetingId,
                position: position,
                start: start,
                text_: text_,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SegmentRowsTable, SegmentRow>(table),
                  $$SegmentRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({meetingId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (meetingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.meetingId,
                        referencedTable: $$SegmentRowsTableReferences
                            ._meetingIdTable(db),
                        referencedColumn: $$SegmentRowsTableReferences
                            ._meetingIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SegmentRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SegmentRowsTable,
      SegmentRow,
      $$SegmentRowsTableFilterComposer,
      $$SegmentRowsTableOrderingComposer,
      $$SegmentRowsTableAnnotationComposer,
      $$SegmentRowsTableCreateCompanionBuilder,
      $$SegmentRowsTableUpdateCompanionBuilder,
      (SegmentRow, $$SegmentRowsTableReferences),
      SegmentRow,
      PrefetchHooks Function({bool meetingId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MeetingsTableTableManager get meetings =>
      $$MeetingsTableTableManager(_db, _db.meetings);
  $$DecisionRowsTableTableManager get decisionRows =>
      $$DecisionRowsTableTableManager(_db, _db.decisionRows);
  $$TaskRowsTableTableManager get taskRows =>
      $$TaskRowsTableTableManager(_db, _db.taskRows);
  $$SegmentRowsTableTableManager get segmentRows =>
      $$SegmentRowsTableTableManager(_db, _db.segmentRows);
}
