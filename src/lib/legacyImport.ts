import type { QuestionRecord, StudyState } from "../types";
import { legacyQuestions } from "./questionAdapter";

/**
 * ゼロ勉 v1 の localStorage 形式（キー "zero-study-v1"）の読み込み・変換。
 * ゼロ勉は問題ごとの集計（attempts/correct/level/lastWrong/due）と日別集計だけを持つため、
 * 個別の解答履歴は存在しない。ここでも履歴を捏造せず、集計のまま移行する。
 */
export const ZERO_STUDY_STORAGE_KEY = "zero-study-v1";

interface ZeroStudyAnswer {
  attempts?: unknown;
  correct?: unknown;
  level?: unknown;
  lastWrong?: unknown;
  due?: unknown;
}

interface ZeroStudyDay {
  solved?: unknown;
  correct?: unknown;
}

export interface ZeroStudyPreview {
  questionCount: number;
  totalAttempts: number;
  totalCorrect: number;
  reviewCount: number;
  dayCount: number;
  totalSolvedDays: number;
  createdAt: string | null;
  ignoredQuestionIds: string[];
}

export interface ZeroStudyImportResult {
  state: StudyState;
  preview: ZeroStudyPreview;
}

function asNonNegativeInt(value: unknown): number {
  const number = typeof value === "number" ? value : Number(value);
  return Number.isFinite(number) ? Math.max(0, Math.floor(number)) : 0;
}

function parseZeroStudy(raw: string): {
  answers: Record<string, ZeroStudyAnswer>;
  days: Record<string, ZeroStudyDay>;
  createdAt: string | null;
} {
  let parsed: unknown;
  try {
    parsed = JSON.parse(raw);
  } catch {
    throw new Error("JSONとして読み取れませんでした。ゼロ勉の記録コードをそのまま貼り付けてください。");
  }
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    throw new Error("ゼロ勉の記録形式ではありません。");
  }
  const record = parsed as Record<string, unknown>;
  const answers =
    record.answers && typeof record.answers === "object" && !Array.isArray(record.answers)
      ? (record.answers as Record<string, ZeroStudyAnswer>)
      : null;
  const days =
    record.days && typeof record.days === "object" && !Array.isArray(record.days)
      ? (record.days as Record<string, ZeroStudyDay>)
      : null;
  if (!answers || !days) {
    throw new Error("ゼロ勉の記録形式ではありません（answers / days が見つかりません）。");
  }
  return {
    answers,
    days,
    createdAt: typeof record.createdAt === "string" ? record.createdAt : null
  };
}

const legacyIds = new Set(legacyQuestions.map((question) => question.id));

/** 変換だけを行い、保存はしない。プレビュー表示に使う。 */
export function convertZeroStudyData(raw: string, now = Date.now()): ZeroStudyImportResult {
  const { answers, days, createdAt } = parseZeroStudy(raw);
  const convertedAnswers: Record<string, QuestionRecord> = {};
  const ignoredQuestionIds: string[] = [];
  let totalAttempts = 0;
  let totalCorrect = 0;
  let reviewCount = 0;

  for (const [questionId, entry] of Object.entries(answers)) {
    if (!entry || typeof entry !== "object") continue;
    if (!legacyIds.has(questionId)) {
      ignoredQuestionIds.push(questionId);
      continue;
    }
    const attempts = asNonNegativeInt(entry.attempts);
    if (attempts === 0) continue;
    const correct = Math.min(attempts, asNonNegativeInt(entry.correct));
    const level = Math.min(3, asNonNegativeInt(entry.level));
    const lastWrong = entry.lastWrong === true;
    const due = typeof entry.due === "number" && Number.isFinite(entry.due) ? entry.due : null;
    convertedAnswers[questionId] = {
      attempts,
      correct,
      level,
      lastWrong,
      dueAt: due,
      // ゼロ勉には最終解答時刻がないため、移行時刻を解答時刻として捏造しない
      lastAnsweredAt: null
    };
    totalAttempts += attempts;
    totalCorrect += correct;
    if (lastWrong || (due !== null && due <= now)) reviewCount += 1;
  }

  const convertedDays: StudyState["days"] = {};
  let totalSolvedDays = 0;
  for (const [date, entry] of Object.entries(days)) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || !entry || typeof entry !== "object") continue;
    const solved = asNonNegativeInt(entry.solved);
    const correct = Math.min(solved, asNonNegativeInt(entry.correct));
    if (solved === 0 && correct === 0) continue;
    convertedDays[date] = { solved, correct, studySeconds: 0 };
    totalSolvedDays += solved;
  }

  return {
    state: { version: 1, answers: convertedAnswers, days: convertedDays },
    preview: {
      questionCount: Object.keys(convertedAnswers).length,
      totalAttempts,
      totalCorrect,
      reviewCount,
      dayCount: Object.keys(convertedDays).length,
      totalSolvedDays,
      createdAt,
      ignoredQuestionIds
    }
  };
}

/**
 * 既存のStudy OS記録へ統合する。同じ問題は回数の多い方を残し、日別は大きい方を残す。
 * 二重加算を避けるため単純な足し算はしない。
 */
export function mergeStudyStates(current: StudyState, incoming: StudyState): StudyState {
  const answers = { ...current.answers };
  for (const [questionId, record] of Object.entries(incoming.answers)) {
    const existing = answers[questionId];
    if (!existing || record.attempts > existing.attempts) {
      answers[questionId] = record;
    }
  }
  const days = { ...current.days };
  for (const [date, day] of Object.entries(incoming.days)) {
    const existing = days[date];
    if (!existing) {
      days[date] = day;
    } else {
      days[date] = {
        solved: Math.max(existing.solved, day.solved),
        correct: Math.max(existing.correct, day.correct),
        studySeconds: existing.studySeconds,
        subjectSeconds: existing.subjectSeconds
      };
    }
  }
  return { version: 1, answers, days };
}

/** 同じオリジンにゼロ勉の記録が残っていれば、その生データを返す。 */
export function readZeroStudyRawFromLocalStorage(): string | null {
  try {
    return localStorage.getItem(ZERO_STUDY_STORAGE_KEY);
  } catch {
    return null;
  }
}
