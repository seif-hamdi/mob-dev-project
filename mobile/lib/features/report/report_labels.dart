import '../../data/models.dart';

/// Words of the report in the language of the results. The server writes the
/// summary, decisions and tasks in that language; these are the headings around
/// them. Same six languages as the server's minutes, plus English as the default.
class ReportLabels {
  const ReportLabels({
    required this.summary,
    required this.decisions,
    required this.tasks,
    required this.transcript,
    required this.task,
    required this.owner,
    required this.due,
    required this.done,
    required this.minutes,
    required this.rtl,
    required this.annex,
    required this.unassigned,
    required this.participants,
    required this.decisionOne,
    required this.taskOne,
    required this.unitSecond,
    required this.unitMinute,
    required this.unitHour,
  });
  final String summary, decisions, tasks, transcript, task, owner, due, done, minutes;
  final String annex, unassigned, participants, decisionOne, taskOne, unitSecond, unitMinute, unitHour;

  /// "1 décision" / "2 décisions": the singular only for exactly one.
  String decisionCount(int n) => '$n ${n == 1 ? decisionOne : decisions.toLowerCase()}';
  String taskCount(int n) => '$n ${n == 1 ? taskOne : tasks.toLowerCase()}';
  final bool rtl;

  /// 13 -> "13 s", 125 -> "2 min", 3900 -> "1 h 05".
  String duration(int seconds) {
    if (seconds < 60) return '$seconds $unitSecond';
    if (seconds < 3600) return '${(seconds / 60).round()} $unitMinute';
    final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60;
    return '$h $unitHour ${m.toString().padLeft(2, '0')}';
  }

  static ReportLabels of(String? language) => _all[language?.toLowerCase()] ?? _all['en']!;

  static const _all = {
    'en': ReportLabels(
        summary: 'Summary', decisions: 'Decisions', tasks: 'Tasks', transcript: 'Transcript',
        task: 'Task', owner: 'Owner', due: 'Due', done: 'Done', minutes: 'minutes', rtl: false,
        annex: 'Appendix', unassigned: 'Unassigned', participants: 'Participants', decisionOne: 'decision', taskOne: 'task', unitSecond: 's', unitMinute: 'min', unitHour: 'h'),
    'fr': ReportLabels(
        summary: 'Résumé', decisions: 'Décisions', tasks: 'Tâches', transcript: 'Transcription',
        task: 'Tâche', owner: 'Responsable', due: 'Échéance', done: 'Fait', minutes: 'minutes', rtl: false,
        annex: 'Annexe', unassigned: 'Non assigné', participants: 'Participants', decisionOne: 'décision', taskOne: 'tâche', unitSecond: 's', unitMinute: 'min', unitHour: 'h'),
    'ar': ReportLabels(
        summary: 'الملخص', decisions: 'القرارات', tasks: 'المهام', transcript: 'النص الكامل',
        task: 'المهمة', owner: 'المسؤول', due: 'الموعد النهائي', done: 'تم', minutes: 'دقيقة', rtl: true,
        annex: 'ملحق', unassigned: 'غير معيَّن', participants: 'المشاركون', decisionOne: 'قرار', taskOne: 'مهمة', unitSecond: 'ث', unitMinute: 'د', unitHour: 'س'),
    'es': ReportLabels(
        summary: 'Resumen', decisions: 'Decisiones', tasks: 'Tareas', transcript: 'Transcripción',
        task: 'Tarea', owner: 'Responsable', due: 'Fecha límite', done: 'Hecho', minutes: 'minutos', rtl: false,
        annex: 'Anexo', unassigned: 'Sin asignar', participants: 'Participantes', decisionOne: 'decisión', taskOne: 'tarea', unitSecond: 's', unitMinute: 'min', unitHour: 'h'),
    'de': ReportLabels(
        summary: 'Zusammenfassung', decisions: 'Entscheidungen', tasks: 'Aufgaben', transcript: 'Transkript',
        task: 'Aufgabe', owner: 'Verantwortlich', due: 'Frist', done: 'Erledigt', minutes: 'Minuten', rtl: false,
        annex: 'Anhang', unassigned: 'Nicht zugewiesen', participants: 'Teilnehmer', decisionOne: 'Entscheidung', taskOne: 'Aufgabe', unitSecond: 's', unitMinute: 'Min.', unitHour: 'Std.'),
    'it': ReportLabels(
        summary: 'Riepilogo', decisions: 'Decisioni', tasks: 'Attività', transcript: 'Trascrizione',
        task: 'Attività', owner: 'Responsabile', due: 'Scadenza', done: 'Fatto', minutes: 'minuti', rtl: false,
        annex: 'Allegato', unassigned: 'Non assegnata', participants: 'Partecipanti', decisionOne: 'decisione', taskOne: 'attività', unitSecond: 's', unitMinute: 'min', unitHour: 'h'),
  };
}

/// The short facts line under a report title: date, length, counts. One list
/// for the PDF and the on-screen preview, so they cannot drift apart.
/// Arabic writes "القرارات: 2" (a label with its number), other languages "2 decisions".
List<String> reportFacts(Meeting m, ReportLabels l, String date) {
  String count(String word, String one, int n) => l.rtl ? '$word: $n' : '$n ${n == 1 ? one : word.toLowerCase()}';
  return [
    date,
    if (m.durationSec > 0) l.duration(m.durationSec),
    if (m.decisions.isNotEmpty) count(l.decisions, l.decisionOne, m.decisions.length),
    if (m.tasks.isNotEmpty) count(l.tasks, l.taskOne, m.tasks.length),
  ];
}
