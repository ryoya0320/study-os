import type {
  Flashcard,
  LocalExtras,
  QuestionRecord,
  SampleDataState,
  SrsRating,
  StudyLog,
  StudyNote,
  StudyState,
  StudyTask,
  SubjectId,
  WeeklyReview
} from "../types";
import { dateKey } from "../utils";
import { addDays, parseDateKey } from "./planning";

export const SRS_RATING_LABELS: Record<SrsRating, string> = {
  again: "もう一度",
  hard: "むずかしい",
  good: "できた",
  easy: "簡単"
};

const DAY = 24 * 60 * 60 * 1000;

/** 理解度から次回復習時刻を決める。levelは0〜5で、easyほど長く空ける。 */
export function nextSrsSchedule(
  rating: SrsRating,
  currentLevel = 0,
  now = Date.now()
): { level: number; nextReviewAt: number; intervalMs: number } {
  const level = Math.max(0, Math.min(5, Math.floor(currentLevel) || 0));
  if (rating === "again") {
    const intervalMs = 10 * 60 * 1000;
    return { level: 0, intervalMs, nextReviewAt: now + intervalMs };
  }
  if (rating === "hard") {
    const intervalMs = Math.max(DAY, Math.round(DAY * Math.pow(1.6, level)));
    return { level: Math.max(1, level), intervalMs, nextReviewAt: now + intervalMs };
  }
  if (rating === "good") {
    const nextLevel = Math.min(5, level + 1);
    const intervalMs = DAY * [1, 3, 7, 14, 30, 60][nextLevel];
    return { level: nextLevel, intervalMs, nextReviewAt: now + intervalMs };
  }
  const nextLevel = Math.min(5, level + 2);
  const intervalMs = DAY * [3, 7, 14, 30, 60, 90][nextLevel];
  return { level: nextLevel, intervalMs, nextReviewAt: now + intervalMs };
}

export function migrateQuestionRecord(record: QuestionRecord): QuestionRecord {
  return {
    ...record,
    nextReviewAt: record.nextReviewAt ?? record.dueAt ?? null,
    lastRating: record.lastRating ?? (record.lastWrong ? "again" : record.attempts ? "good" : undefined)
  };
}

export function migrateFlashcard(card: Flashcard): Flashcard {
  const inferred: SrsRating | undefined =
    card.lastRating ??
    (card.status === "weak"
      ? "again"
      : card.status === "learning"
        ? "hard"
        : card.status === "mastered"
          ? "good"
          : undefined);
  return { ...card, nextReviewAt: card.nextReviewAt ?? card.dueAt ?? null, lastRating: inferred };
}

export function rateFlashcard(card: Flashcard, rating: SrsRating, now = Date.now()): Flashcard {
  const schedule = nextSrsSchedule(rating, card.level, now);
  return {
    ...card,
    status: rating === "again" ? "weak" : rating === "hard" ? "learning" : "mastered",
    level: schedule.level,
    reviews: card.reviews + 1,
    dueAt: schedule.nextReviewAt,
    nextReviewAt: schedule.nextReviewAt,
    lastRating: rating,
    lastReviewedAt: now,
    updatedAt: now
  };
}

export function dueReviewCount(
  studyState: StudyState,
  cards: Flashcard[],
  now = Date.now()
): { questions: number; cards: number; total: number } {
  const questions = Object.values(studyState.answers).filter((record) => {
    const due = record.nextReviewAt ?? record.dueAt;
    return record.lastWrong || (due !== null && due !== undefined && due <= now);
  }).length;
  const cardCount = cards.filter((card) => {
    const due = card.nextReviewAt ?? card.dueAt;
    return due !== null && due !== undefined && due <= now;
  }).length;
  return { questions, cards: cardCount, total: questions + cardCount };
}

export interface MilestonePace {
  targetDate: string;
  daysLeft: number;
  overdue: boolean;
  dueSoon: boolean;
  requiredMinutesPerDay: number;
  label: string;
}

export function milestonePace(
  targetDate: string,
  plannedMinutes = 0,
  today = dateKey()
): MilestonePace | null {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(targetDate)) return null;
  const daysLeft = Math.round(
    (parseDateKey(targetDate).getTime() - parseDateKey(today).getTime()) / DAY
  );
  const overdue = daysLeft < 0;
  const dueSoon = daysLeft >= 0 && daysLeft <= 7;
  const requiredMinutesPerDay =
    plannedMinutes > 0 ? Math.ceil(plannedMinutes / Math.max(1, daysLeft + 1)) : 0;
  const label = overdue
    ? `${Math.abs(daysLeft)}日過ぎています`
    : daysLeft === 0
      ? "今日が期限です"
      : `あと${daysLeft}日`;
  return { targetDate, daysLeft, overdue, dueSoon, requiredMinutesPerDay, label };
}

export function summarizeStudyLogs(logs: StudyLog[]) {
  const byDate: Record<string, number> = {};
  const bySubject: Partial<Record<SubjectId | "other", number>> = {};
  let totalSec = 0;
  for (const log of logs) {
    const seconds = Math.max(0, Math.floor(log.durationSec) || 0);
    totalSec += seconds;
    const day = dateKey(new Date(log.completedAt));
    byDate[day] = (byDate[day] ?? 0) + seconds;
    bySubject[log.subjectId] = (bySubject[log.subjectId] ?? 0) + seconds;
  }
  return { totalSec, byDate, bySubject };
}

export function weekStartKey(date = new Date()): string {
  const copy = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  const day = copy.getDay() || 7;
  copy.setDate(copy.getDate() - day + 1);
  return dateKey(copy);
}

export function upsertWeeklyReview(
  reviews: WeeklyReview[],
  input: Omit<WeeklyReview, "id" | "createdAt" | "updatedAt">,
  now = Date.now()
): WeeklyReview[] {
  const existing = reviews.find((review) => review.weekStart === input.weekStart);
  const next: WeeklyReview = existing
    ? { ...existing, ...input, updatedAt: now }
    : { ...input, id: `weekly-${input.weekStart}`, createdAt: now, updatedAt: now };
  return [next, ...reviews.filter((review) => review.weekStart !== input.weekStart)].sort((a, b) =>
    b.weekStart.localeCompare(a.weekStart)
  );
}

export function isEditableTarget(target: EventTarget | null): boolean {
  if (typeof HTMLElement === "undefined" || !(target instanceof HTMLElement)) return false;
  return Boolean(
    target.closest("input, textarea, select, [contenteditable='true'], [role='dialog']")
  );
}

export function shouldHandleShortcut(event: KeyboardEvent): boolean {
  if (event.defaultPrevented || event.repeat) return false;
  if (event.metaKey || event.ctrlKey || event.altKey) return false;
  if (isEditableTarget(event.target)) return false;
  return true;
}

export interface SampleBundle {
  tasks: StudyTask[];
  cards: Flashcard[];
  notes: StudyNote[];
  logs: StudyLog[];
  state: SampleDataState;
}

export function buildSampleBundle(now = Date.now()): SampleBundle {
  const today = dateKey(new Date(now));
  const yesterday = addDays(today, -1);
  const tasks: StudyTask[] = [
    {
      id: "sample-task-math",
      title: "【サンプル】数学・二次方程式を10問",
      subject: "math",
      date: today,
      done: false,
      createdAt: now,
      kind: "study",
      repeat: "none",
      plannedMinutes: 25,
      doneDates: [],
      isSample: true
    },
    {
      id: "sample-task-test",
      title: "【サンプル】期末テスト（逆算表示の例）",
      subject: "other",
      date: addDays(today, 14),
      done: false,
      createdAt: now,
      kind: "test",
      repeat: "none",
      plannedMinutes: 600,
      doneDates: [],
      isSample: true
    }
  ];
  const cards: Flashcard[] = [
    {
      id: "sample-card-english",
      subject: "english",
      unit: "サンプル英単語",
      front: "【サンプル】achieve",
      back: "達成する",
      explanation: "サンプル投入で追加されたカードです。不要ならホームからまとめて削除できます。",
      source: "sample",
      deckId: "sample",
      deckName: "サンプル",
      status: "learning",
      level: 1,
      reviews: 1,
      dueAt: now,
      nextReviewAt: now,
      lastRating: "hard",
      lastReviewedAt: now - DAY,
      createdAt: now,
      updatedAt: now
    },
    {
      id: "sample-card-science",
      subject: "science",
      unit: "サンプル重要用語",
      front: "【サンプル】慣性の法則",
      back: "外力が働かなければ、物体は静止または等速直線運動を続ける",
      explanation: "サンプル投入で追加されたカードです。",
      source: "sample",
      deckId: "sample",
      deckName: "サンプル",
      status: "weak",
      level: 0,
      reviews: 1,
      dueAt: now,
      nextReviewAt: now,
      lastRating: "again",
      lastReviewedAt: now - DAY,
      createdAt: now,
      updatedAt: now
    }
  ];
  const notes: StudyNote[] = [
    {
      id: "sample-note-plan",
      title: "【サンプル】今週の学習メモ",
      body: "数学は計算ミスを減らす。英語は単語を毎日10個。\n※これはサンプルです。",
      subject: "other",
      tags: ["サンプル"],
      favorite: false,
      important: false,
      createdAt: now,
      updatedAt: now
    }
  ];
  const logs: StudyLog[] = [
    {
      id: "sample-log-math",
      subjectId: "math",
      taskId: "sample-task-math",
      durationSec: 25 * 60,
      startedAt: now - DAY - 25 * 60 * 1000,
      completedAt: now - DAY,
      source: "sample",
      isSample: true
    },
    {
      id: "sample-log-english",
      subjectId: "english",
      durationSec: 15 * 60,
      startedAt: now - 15 * 60 * 1000,
      completedAt: now,
      source: "sample",
      isSample: true
    }
  ];
  return {
    tasks,
    cards,
    notes,
    logs,
    state: {
      insertedAt: now,
      taskIds: tasks.map((item) => item.id),
      cardIds: cards.map((item) => item.id),
      noteIds: notes.map((item) => item.id),
      logIds: logs.map((item) => item.id),
      dayContributions: {
        [yesterday]: {
          solved: 10,
          correct: 7,
          studySeconds: 25 * 60,
          subjectSeconds: { math: 25 * 60 }
        },
        [today]: {
          solved: 5,
          correct: 4,
          studySeconds: 15 * 60,
          subjectSeconds: { english: 15 * 60 }
        }
      }
    }
  };
}

export function applySampleToStudyState(state: StudyState, sample: SampleDataState): StudyState {
  const days = { ...state.days };
  for (const [key, contribution] of Object.entries(sample.dayContributions)) {
    const day = days[key] ?? { solved: 0, correct: 0, studySeconds: 0, subjectSeconds: {} };
    const subjectSeconds = { ...(day.subjectSeconds ?? {}) };
    for (const [subject, seconds] of Object.entries(contribution.subjectSeconds)) {
      const id = subject as SubjectId | "other";
      subjectSeconds[id] = (subjectSeconds[id] ?? 0) + (seconds ?? 0);
    }
    days[key] = {
      solved: day.solved + contribution.solved,
      correct: day.correct + contribution.correct,
      studySeconds: day.studySeconds + contribution.studySeconds,
      subjectSeconds
    };
  }
  return { ...state, days };
}

export function removeSampleFromStudyState(state: StudyState, sample: SampleDataState): StudyState {
  const days = { ...state.days };
  for (const [key, contribution] of Object.entries(sample.dayContributions)) {
    const day = days[key];
    if (!day) continue;
    const subjectSeconds = { ...(day.subjectSeconds ?? {}) };
    for (const [subject, seconds] of Object.entries(contribution.subjectSeconds)) {
      const id = subject as SubjectId | "other";
      subjectSeconds[id] = Math.max(0, (subjectSeconds[id] ?? 0) - (seconds ?? 0));
      if (!subjectSeconds[id]) delete subjectSeconds[id];
    }
    const next = {
      solved: Math.max(0, day.solved - contribution.solved),
      correct: Math.max(0, day.correct - contribution.correct),
      studySeconds: Math.max(0, day.studySeconds - contribution.studySeconds),
      subjectSeconds
    };
    if (!next.solved && !next.correct && !next.studySeconds) delete days[key];
    else days[key] = next;
  }
  return { ...state, days };
}

export function mergeUniqueById<T extends { id: string }>(current: T[], additions: T[]): T[] {
  const known = new Set(current.map((item) => item.id));
  return [...current, ...additions.filter((item) => !known.has(item.id))];
}

export function extrasWithSample(extras: LocalExtras, bundle: SampleBundle): LocalExtras {
  return {
    ...extras,
    studyLogs: mergeUniqueById(extras.studyLogs, bundle.logs),
    sampleData: bundle.state,
    onboardingDismissed: false
  };
}

export function extrasWithoutSample(extras: LocalExtras): LocalExtras {
  const ids = new Set(extras.sampleData?.logIds ?? []);
  return {
    ...extras,
    studyLogs: extras.studyLogs.filter((log) => !ids.has(log.id) && !log.isSample),
    sampleData: null
  };
}
