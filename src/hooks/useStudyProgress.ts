import { useCallback, useEffect, useState } from "react";
import { awardXp, claimMission, isReviewDue, type Mission } from "../lib";
import type { GamificationState, Question, StudyState, SubjectId } from "../types";
import {
  addStudySeconds,
  emptyStudyState,
  loadGamification,
  loadExtras,
  loadStudyState,
  recordAnswer,
  saveExtras,
  saveGamification,
  saveStudyState
} from "../services/storage";
import { createId, dateKey } from "../utils";

function bumpActivity(
  state: GamificationState,
  patch: Partial<GamificationState["activityDays"][string]>
): GamificationState {
  const key = dateKey();
  const current = state.activityDays[key] ?? {
    reviewSolved: 0,
    reviewCorrect: 0,
    cardsReviewed: 0,
    notesCreated: 0
  };
  return {
    ...state,
    activityDays: {
      ...state.activityDays,
      [key]: {
        reviewSolved: current.reviewSolved + (patch.reviewSolved ?? 0),
        reviewCorrect: current.reviewCorrect + (patch.reviewCorrect ?? 0),
        cardsReviewed: current.cardsReviewed + (patch.cardsReviewed ?? 0),
        notesCreated: current.notesCreated + (patch.notesCreated ?? 0)
      }
    }
  };
}

export function useStudyProgress() {
  const [studyState, setStudyState] = useState<StudyState>(() => loadStudyState());
  const [gamification, setGamification] = useState<GamificationState>(() => loadGamification());

  useEffect(() => {
    saveStudyState(studyState);
  }, [studyState]);

  useEffect(() => {
    saveGamification(gamification);
  }, [gamification]);

  const answerQuestion = useCallback(
    (question: Question, isCorrect: boolean) => {
      const wasReview = isReviewDue(question, studyState);
      const attempt = (studyState.answers[question.id]?.attempts ?? 0) + 1;
      const extras = loadExtras();
      saveExtras({
        ...extras,
        answerHistory: [
          ...extras.answerHistory.slice(-1999),
          {
            id: createId("answer"),
            questionId: question.id,
            subject: question.subject,
            unit: question.unit,
            isCorrect,
            wasReview,
            answeredAt: Date.now()
          }
        ]
      });
      setStudyState((current) => recordAnswer(current, question, isCorrect));
      setGamification((current) => {
        let next = awardXp(
          current,
          `answer:${question.id}:${attempt}:${dateKey()}`,
          wasReview ? "review-answer" : "answer",
          (isCorrect ? 10 : 3) + (wasReview ? 5 : 0)
        );
        if (wasReview) {
          next = bumpActivity(next, {
            reviewSolved: 1,
            reviewCorrect: isCorrect ? 1 : 0
          });
        }
        return next;
      });
    },
    [studyState]
  );

  const recordCardReview = useCallback((cardId: string, reviews: number) => {
    setGamification((current) =>
      bumpActivity(awardXp(current, `card:${cardId}:${reviews}`, "flashcard", 4), {
        cardsReviewed: 1
      })
    );
  }, []);

  const recordNoteCreated = useCallback((noteId: string) => {
    setGamification((current) =>
      bumpActivity(awardXp(current, `note:${noteId}`, "note", 8), { notesCreated: 1 })
    );
  }, []);

  const claim = useCallback((mission: Mission) => {
    setGamification((current) => claimMission(current, mission));
  }, []);

  const setLastLearning = useCallback((path: string, label: string) => {
    setGamification((current) =>
      current.lastLearningPath === path && current.lastLearningLabel === label
        ? current
        : { ...current, lastLearningPath: path, lastLearningLabel: label }
    );
  }, []);

  const addSeconds = useCallback((
    seconds: number,
    subject: SubjectId | "other" = "other",
    options: { taskId?: string; source?: "pomodoro" | "timer"; startedAt?: number } = {}
  ) => {
    if (seconds <= 0) return;
    const durationSec = Math.floor(seconds);
    const extras = loadExtras();
    saveExtras({
      ...extras,
      studyLogs: [
        ...extras.studyLogs.slice(-1999),
        {
          id: createId("study-log"),
          subjectId: subject,
          taskId: options.taskId || undefined,
          durationSec,
          startedAt: options.startedAt,
          completedAt: Date.now(),
          source: options.source ?? "timer"
        }
      ]
    });
    setStudyState((current) => addStudySeconds(current, durationSec, subject));
    setGamification((current) =>
      awardXp(current, createId("timer"), "study-timer", Math.min(20, Math.floor(durationSec / 60)))
    );
  }, []);

  const reload = useCallback(() => {
    setStudyState(loadStudyState());
    setGamification(loadGamification());
  }, []);

  const reset = useCallback(() => {
    setStudyState(emptyStudyState());
  }, []);

  return {
    studyState,
    gamification,
    answerQuestion,
    recordCardReview,
    recordNoteCreated,
    claimMission: claim,
    setLastLearning,
    addSeconds,
    reload,
    reset
  };
}
