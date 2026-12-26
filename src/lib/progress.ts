import type { Question, QuestionRecord, StudyState, SubjectId } from "../types";
import { dateKey, percent } from "../utils";
import { questions } from "./questionAdapter";
import { subjects } from "./subjects";

export function isReviewDue(question: Question, state: StudyState, now = Date.now()): boolean {
  const record = state.answers[question.id];
  return Boolean(record && record.attempts > 0 && (record.lastWrong || ((record.nextReviewAt ?? record.dueAt) !== null && (record.nextReviewAt ?? record.dueAt)! <= now)));
}

export function reviewQuestions(state: StudyState): Question[] {
  return questions.filter((question) => isReviewDue(question, state));
}

export function totalAttempts(state: StudyState): number {
  return Object.values(state.answers).reduce((sum, record) => sum + record.attempts, 0);
}

export function totalCorrect(state: StudyState): number {
  return Object.values(state.answers).reduce((sum, record) => sum + record.correct, 0);
}

export function masteredCount(state: StudyState): number {
  return Object.values(state.answers).filter((record) => record.level >= 2).length;
}

export function calculateStreak(state: StudyState): number {
  const cursor = new Date();
  if (!state.days[dateKey(cursor)]?.solved) cursor.setDate(cursor.getDate() - 1);

  let streak = 0;
  while ((state.days[dateKey(cursor)]?.solved ?? 0) > 0) {
    streak += 1;
    cursor.setDate(cursor.getDate() - 1);
  }
  return streak;
}

export function studySecondsForDays(state: StudyState, days: number): number {
  let total = 0;
  const cursor = new Date();
  for (let i = 0; i < days; i += 1) {
    total += state.days[dateKey(cursor)]?.studySeconds ?? 0;
    cursor.setDate(cursor.getDate() - 1);
  }
  return total;
}

export interface SubjectProgress {
  subject: SubjectId;
  total: number;
  attempted: number;
  mastered: number;
  attempts: number;
  correct: number;
  accuracy: number;
  masteryRate: number;
}

export function subjectProgress(state: StudyState): SubjectProgress[] {
  return subjects.map(({ id }) => {
    const subjectQuestions = questions.filter((question) => question.subject === id);
    const records = subjectQuestions
      .map((question) => state.answers[question.id])
      .filter((record): record is QuestionRecord => Boolean(record));
    const attempts = records.reduce((sum, record) => sum + record.attempts, 0);
    const correct = records.reduce((sum, record) => sum + record.correct, 0);
    const mastered = records.filter((record) => record.level >= 2).length;

    return {
      subject: id,
      total: subjectQuestions.length,
      attempted: records.filter((record) => record.attempts > 0).length,
      mastered,
      attempts,
      correct,
      accuracy: percent(correct, attempts),
      masteryRate: percent(mastered, subjectQuestions.length)
    };
  });
}

export function weakestSubject(state: StudyState): SubjectProgress | null {
  const candidates = subjectProgress(state).filter((item) => item.attempts >= 3);
  if (!candidates.length) return null;
  return [...candidates].sort((a, b) => a.accuracy - b.accuracy)[0];
}

export function strongestSubject(state: StudyState): SubjectProgress | null {
  const candidates = subjectProgress(state).filter((item) => item.attempts >= 3);
  if (!candidates.length) return null;
  return [...candidates].sort((a, b) => b.accuracy - a.accuracy)[0];
}
