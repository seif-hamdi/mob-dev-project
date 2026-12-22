from ..schemas import MeetingAnalysis

LABELS = {
    "en": (
        "Summary",
        "Key points",
        "Decisions",
        "Action items",
        "No decision identified.",
        "No action item identified.",
        "Owner",
        "Due",
        "Unassigned",
    ),
    "fr": (
        "Résumé",
        "Points clés",
        "Décisions",
        "Tâches",
        "Aucune décision identifiée.",
        "Aucune tâche identifiée.",
        "Responsable",
        "Échéance",
        "Non assigné",
    ),
    "ar": (
        "الملخص",
        "النقاط الرئيسية",
        "القرارات",
        "المهام",
        "لم يتم تحديد أي قرار.",
        "لم يتم تحديد أي مهمة.",
        "المسؤول",
        "الموعد النهائي",
        "غير معيَّن",
    ),
    "es": (
        "Resumen",
        "Puntos clave",
        "Decisiones",
        "Tareas",
        "Ninguna decisión identificada.",
        "Ninguna tarea identificada.",
        "Responsable",
        "Fecha límite",
        "Sin asignar",
    ),
    "de": (
        "Zusammenfassung",
        "Kernpunkte",
        "Entscheidungen",
        "Aufgaben",
        "Keine Entscheidung erkannt.",
        "Keine Aufgabe erkannt.",
        "Verantwortlich",
        "Frist",
        "Nicht zugewiesen",
    ),
    "it": (
        "Riepilogo",
        "Punti chiave",
        "Decisioni",
        "Attività",
        "Nessuna decisione individuata.",
        "Nessuna attività individuata.",
        "Responsabile",
        "Scadenza",
        "Non assegnata",
    ),
}


def render_minutes(a: MeetingAnalysis) -> str:
    summary, points, decisions, tasks, no_dec, no_task, owner, due, unassigned = LABELS.get(
        a.language[:2].lower(), LABELS["en"]
    )
    lines = [f"# {a.title or 'Meeting'}", "", f"## {summary}", a.summary, ""]
    if a.key_points:
        lines += [f"## {points}", *[f"- {p}" for p in a.key_points], ""]
    lines += [f"## {decisions}", *([f"- {d}" for d in a.decisions] or [no_dec]), ""]
    lines += [f"## {tasks}"]
    if not a.tasks:
        lines.append(no_task)
    for t in a.tasks:
        extra = f" — {owner}: {t.owner or unassigned}" + (f" — {due}: {t.due}" if t.due else "")
        lines.append(f"- [ ] {t.description}{extra}")
    return "\n".join(lines).strip() + "\n"
