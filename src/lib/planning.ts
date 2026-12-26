import type {
  Difficulty,
  LocalExtras,
  Question,
  StudyState,
  StudyTask,
  SubjectId
} from "../types";
import { dateKey, percent } from "../utils";
import { questions } from "./questionAdapter";
export { estimateDifficulty } from "./questionAdapter";
import { subjects } from "./subjects";

export const difficultyLabels: Record<Difficulty, string> = {
  easy: "やさしい",
  standard: "標準",
  hard: "むずかしい"
};

export function searchQuestions(options: {
  query?: string;
  subject?: SubjectId | "all";
  unit?: string;
  difficulty?: Difficulty | "all";
  onlyIds?: string[] | null;
  pool?: Question[];
}): Question[] {
  const query = (options.query ?? "").trim().toLowerCase();
  return (options.pool ?? questions).filter((question) => {
    if (options.subject && options.subject !== "all" && question.subject !== options.subject) return false;
    if (options.unit && question.unit !== options.unit) return false;
    if (options.difficulty && options.difficulty !== "all" && question.difficulty !== options.difficulty) return false;
    if (options.onlyIds && !options.onlyIds.includes(question.id)) return false;
    if (!query) return true;
    const subjectName = subjects.find((item) => item.id === question.subject)?.name ?? "";
    return `${subjectName} ${question.unit} ${question.prompt} ${question.correctAnswer} ${question.explanation}`
      .toLowerCase()
      .includes(query);
  });
}

export function parseDateKey(key: string): Date {
  const [y, m, d] = key.split("-").map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

export function addDays(key: string, days: number): string {
  const date = parseDateKey(key);
  date.setDate(date.getDate() + days);
  return dateKey(date);
}

export interface TaskOccurrence {
  task: StudyTask;
  date: string;
  done: boolean;
}

export function expandTasks(tasks: StudyTask[], startKey: string, endKey: string): TaskOccurrence[] {
  const result: TaskOccurrence[] = [];
  for (const task of tasks) {
    const repeat = task.repeat ?? "none";
    const until = task.repeatUntil && task.repeatUntil < endKey ? task.repeatUntil : endKey;
    let cursor = task.date;
    let guard = 0;
    while (cursor <= until && guard < 400) {
      if (cursor >= startKey) {
        result.push({
          task,
          date: cursor,
          done: repeat === "none" ? task.done : Boolean(task.doneDates?.includes(cursor))
        });
      }
      if (repeat === "none") break;
      if (repeat === "daily") cursor = addDays(cursor, 1);
      else if (repeat === "weekly") cursor = addDays(cursor, 7);
      else {
        const date = parseDateKey(cursor);
        date.setMonth(date.getMonth() + 1);
        cursor = dateKey(date);
      }
      guard += 1;
    }
  }
  return result.sort((a, b) => a.date.localeCompare(b.date) || a.task.createdAt - b.task.createdAt);
}

export interface PeriodStats {
  solved: number;
  correct: number;
  studySeconds: number;
  accuracy: number;
  activeDays: number;
}

export function periodStats(state: StudyState, days: number, offsetDays = 0, today = new Date()): PeriodStats {
  let solved = 0;
  let correct = 0;
  let studySeconds = 0;
  let activeDays = 0;
  const cursor = new Date(today.getFullYear(), today.getMonth(), today.getDate());
  cursor.setDate(cursor.getDate() - offsetDays);
  for (let i = 0; i < days; i += 1) {
    const day = state.days[dateKey(cursor)];
    solved += day?.solved ?? 0;
    correct += day?.correct ?? 0;
    studySeconds += day?.studySeconds ?? 0;
    if ((day?.solved ?? 0) > 0 || (day?.studySeconds ?? 0) > 0) activeDays += 1;
    cursor.setDate(cursor.getDate() - 1);
  }
  return { solved, correct, studySeconds, accuracy: percent(correct, solved), activeDays };
}

export function dailySeries(state: StudyState, days: number, today = new Date()) {
  return Array.from({ length: days }, (_, index) => {
    const date = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    date.setDate(date.getDate() - (days - 1 - index));
    const key = dateKey(date);
    const day = state.days[key];
    return {
      key,
      label: `${date.getMonth() + 1}/${date.getDate()}`,
      solved: day?.solved ?? 0,
      correct: day?.correct ?? 0,
      minutes: Math.round((day?.studySeconds ?? 0) / 60),
      accuracy: percent(day?.correct ?? 0, day?.solved ?? 0)
    };
  });
}

export interface UnitProgress {
  subject: SubjectId;
  unit: string;
  total: number;
  attempts: number;
  correct: number;
  accuracy: number;
  mastered: number;
}

export function unitProgress(state: StudyState): UnitProgress[] {
  const map = new Map<string, UnitProgress>();
  for (const question of questions) {
    const key = `${question.subject}:${question.unit}`;
    const item =
      map.get(key) ??
      { subject: question.subject, unit: question.unit, total: 0, attempts: 0, correct: 0, accuracy: 0, mastered: 0 };
    item.total += 1;
    const record = state.answers[question.id];
    if (record) {
      item.attempts += record.attempts;
      item.correct += record.correct;
      if (record.level >= 2) item.mastered += 1;
    }
    item.accuracy = percent(item.correct, item.attempts);
    map.set(key, item);
  }
  return [...map.values()];
}

export function weakUnits(state: StudyState, limit = 5): UnitProgress[] {
  return unitProgress(state)
    .filter((item) => item.attempts >= 2)
    .sort((a, b) => a.accuracy - b.accuracy || b.attempts - a.attempts)
    .slice(0, limit);
}

export function strongUnits(state: StudyState, limit = 5): UnitProgress[] {
  return unitProgress(state)
    .filter((item) => item.attempts >= 2)
    .sort((a, b) => b.accuracy - a.accuracy || b.attempts - a.attempts)
    .slice(0, limit);
}

export function planVsActual(tasks: StudyTask[], state: StudyState, startKey: string, endKey: string) {
  const occurrences = expandTasks(tasks, startKey, endKey).filter(
    (item) => (item.task.kind ?? "study") === "study"
  );
  const plannedMinutes = occurrences.reduce((sum, item) => sum + (item.task.plannedMinutes ?? 0), 0);
  const done = occurrences.filter((item) => item.done).length;
  let actualSeconds = 0;
  let cursor = startKey;
  let guard = 0;
  while (cursor <= endKey && guard < 400) {
    actualSeconds += state.days[cursor]?.studySeconds ?? 0;
    cursor = addDays(cursor, 1);
    guard += 1;
  }
  return {
    plannedCount: occurrences.length,
    doneCount: done,
    completionRate: percent(done, occurrences.length),
    plannedMinutes,
    actualMinutes: Math.round(actualSeconds / 60),
    timeRate: plannedMinutes ? percent(Math.round(actualSeconds / 60), plannedMinutes) : 0
  };
}

export function buildReport(
  label: string,
  state: StudyState,
  extras: LocalExtras,
  tasks: StudyTask[],
  days: number
): string {
  const current = periodStats(state, days);
  const previous = periodStats(state, days, days);
  const end = dateKey();
  const start = addDays(end, -(days - 1));
  const plan = planVsActual(tasks, state, start, end);
  const weak = weakUnits(state, 3);
  const strong = strongUnits(state, 3);
  const subjectName = (id: SubjectId) => subjects.find((item) => item.id === id)?.name ?? id;
  const lines = [
    `${label}レポート（${start}〜${end}）`,
    `学習時間：${Math.round(current.studySeconds / 60)}分（前の期間 ${Math.round(previous.studySeconds / 60)}分）`,
    `解答：${current.solved}問／正解 ${current.correct}問／正答率 ${current.accuracy}%（前期間 ${previous.accuracy}%）`,
    `学習した日：${current.activeDays}日`,
    `計画：${plan.doneCount}/${plan.plannedCount}件完了（${plan.completionRate}%）、予定${plan.plannedMinutes}分／実績${plan.actualMinutes}分`,
    `弱点：${weak.length ? weak.map((item) => `${subjectName(item.subject)}・${item.unit} ${item.accuracy}%`).join("、") : "記録不足"}`,
    `得意：${strong.length ? strong.map((item) => `${subjectName(item.subject)}・${item.unit} ${item.accuracy}%`).join("、") : "記録不足"}`,
    `模擬試験履歴：${extras.mockHistory.length}回、成績記録：${extras.scoreRecords.length}件`,
    `目標：1日${extras.goals.dailyMinutes}分、週間${extras.goals.weeklyMinutes}分、目標点${extras.goals.targetScore}点`
  ];
  return lines.join("\n");
}

function csvCell(value: string | number): string {
  const text = String(value);
  return /[",\n]/.test(text) ? `"${text.replace(/"/g, '""')}"` : text;
}

export function buildCsv(state: StudyState, extras: LocalExtras, tasks: StudyTask[]): string {
  const rows: (string | number)[][] = [["種類", "日付", "教科", "単元・タイトル", "内容", "数値"]];
  for (const [date, day] of Object.entries(state.days).sort()) {
    rows.push(["日別学習", date, "", "", `解答${day.solved}問・正解${day.correct}問`, Math.round(day.studySeconds / 60)]);
  }
  for (const entry of extras.answerHistory) {
    rows.push([
      "解答履歴",
      dateKey(new Date(entry.answeredAt)),
      entry.subject,
      entry.unit,
      entry.isCorrect ? "正解" : "不正解",
      entry.wasReview ? 1 : 0
    ]);
  }
  for (const score of extras.scoreRecords) {
    rows.push([
      score.kind === "mock" ? "模試" : "定期テスト",
      score.date,
      score.subject,
      score.title,
      score.judgment ?? "",
      `${score.score}/${score.maxScore}`
    ]);
  }
  for (const task of tasks) {
    rows.push(["予定", task.date, task.subject, task.title, task.kind ?? "study", task.plannedMinutes ?? 0]);
  }
  return "\uFEFF" + rows.map((row) => row.map(csvCell).join(",")).join("\r\n");
}

export type PomodoroPhase = "focus" | "break" | "longBreak";

export function nextPomodoro(
  phase: PomodoroPhase,
  completedFocus: number,
  cyclesBeforeLongBreak: number
): { phase: PomodoroPhase; completedFocus: number } {
  if (phase !== "focus") return { phase: "focus", completedFocus };
  const nextCompleted = completedFocus + 1;
  return {
    phase: nextCompleted % Math.max(1, cyclesBeforeLongBreak) === 0 ? "longBreak" : "break",
    completedFocus: nextCompleted
  };
}
