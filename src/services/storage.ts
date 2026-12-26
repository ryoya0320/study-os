import type { Flashcard, GamificationState, LocalExtras, ProfileState, Question, StudyNote, StudyState, StudyTask, SubjectId } from "../types";
import { emptyGamificationState, seedFlashcards } from "../lib/learningTools";
import { dateKey } from "../utils";

export const STORAGE_KEYS = {
  study: "study-os:study-state:v1",
  profile: "study-os:profile:v1",
  tasks: "study-os:tasks:v1",
  flashcards: "study-os:flashcards:v1",
  notes: "study-os:notes:v1",
  gamification: "study-os:gamification:v1",
  extras: "study-os:extras:v1",
  theme: "study-os:theme:v1"
} as const;

export function emptyStudyState(): StudyState {
  return { version: 1, answers: {}, days: {} };
}

export interface StorageProblem {
  kind: "corrupt" | "quota" | "unavailable";
  key: string;
  message: string;
}

export const STORAGE_PROBLEM_EVENT = "study-os:storage-problem";

function reportStorageProblem(problem: StorageProblem): void {
  try {
    window.dispatchEvent(new CustomEvent<StorageProblem>(STORAGE_PROBLEM_EVENT, { detail: problem }));
  } catch {
    // 通知できない環境でも処理は続ける
  }
}

function readJson<T>(key: string, fallback: T): T {
  let raw: string | null = null;
  try {
    raw = localStorage.getItem(key);
  } catch {
    reportStorageProblem({
      kind: "unavailable",
      key,
      message: "このブラウザでは端末内保存が使えません。プライベートモード等を確認してください。"
    });
    return fallback;
  }
  if (!raw) return fallback;
  try {
    return JSON.parse(raw) as T;
  } catch {
    // 破損データは消さずに退避してから初期値で復旧する
    try {
      localStorage.setItem(`${key}:corrupt:${Date.now()}`, raw);
      localStorage.removeItem(key);
    } catch {
      // 退避できなくても復旧は続ける
    }
    reportStorageProblem({
      kind: "corrupt",
      key,
      message: "保存データの一部が壊れていたため、退避して初期状態から復旧しました。"
    });
    return fallback;
  }
}

function writeJson(key: string, value: unknown): boolean {
  try {
    localStorage.setItem(key, JSON.stringify(value));
    return true;
  } catch (error) {
    const quota =
      error instanceof DOMException &&
      (error.name === "QuotaExceededError" || error.name === "NS_ERROR_DOM_QUOTA_REACHED");
    reportStorageProblem({
      kind: quota ? "quota" : "unavailable",
      key,
      message: quota
        ? "端末の保存容量がいっぱいで保存できませんでした。画像付きカードやノートを減らすか、バックアップを取ってから整理してください。"
        : "端末内へ保存できませんでした。ブラウザの設定を確認してください。"
    });
    return false;
  }
}

export function loadStudyState(): StudyState {
  const parsed = readJson<Partial<StudyState>>(STORAGE_KEYS.study, emptyStudyState());
  return {
    version: 1,
    answers: parsed.answers && typeof parsed.answers === "object" ? parsed.answers : {},
    days: parsed.days && typeof parsed.days === "object" ? parsed.days : {}
  };
}

export function saveStudyState(state: StudyState): void {
  writeJson(STORAGE_KEYS.study, state);
}

export function recordAnswer(state: StudyState, question: Question, isCorrect: boolean): StudyState {
  const now = Date.now();
  const previous = state.answers[question.id] ?? {
    attempts: 0,
    correct: 0,
    level: 0,
    lastWrong: false,
    dueAt: null,
    lastAnsweredAt: null
  };
  const level = isCorrect ? Math.min(3, previous.level + 1) : 0;
  const intervals: Record<number, number> = {
    0: 10 * 60 * 1000,
    1: 24 * 60 * 60 * 1000,
    2: 3 * 24 * 60 * 60 * 1000,
    3: 7 * 24 * 60 * 60 * 1000
  };
  const today = dateKey();
  const day = state.days[today] ?? { solved: 0, correct: 0, studySeconds: 0 };

  return {
    ...state,
    answers: {
      ...state.answers,
      [question.id]: {
        attempts: previous.attempts + 1,
        correct: previous.correct + (isCorrect ? 1 : 0),
        level,
        lastWrong: !isCorrect,
        dueAt: now + intervals[level],
        lastAnsweredAt: now
      }
    },
    days: {
      ...state.days,
      [today]: {
        ...day,
        solved: day.solved + 1,
        correct: day.correct + (isCorrect ? 1 : 0)
      }
    }
  };
}

export function addStudySeconds(
  state: StudyState,
  seconds: number,
  subject: SubjectId | "other" = "other"
): StudyState {
  const today = dateKey();
  const day = state.days[today] ?? { solved: 0, correct: 0, studySeconds: 0 };
  const added = Math.max(0, Math.floor(seconds));
  return {
    ...state,
    days: {
      ...state.days,
      [today]: {
        ...day,
        studySeconds: day.studySeconds + added,
        subjectSeconds: {
          ...(day.subjectSeconds ?? {}),
          [subject]: (day.subjectSeconds?.[subject] ?? 0) + added
        }
      }
    }
  };
}

export const defaultProfile: ProfileState = {
  displayName: "",
  grade: "中学3年生",
  targetSchool: "",
  goal: "毎日10問解く",
  examDate: "",
  bio: "",
  schoolName: "",
  avatarIcon: "★",
  avatarColor: "blue",
  avatarTitle: "コツコツ学習者"
};

export function loadProfile(): ProfileState {
  return { ...defaultProfile, ...readJson<Partial<ProfileState>>(STORAGE_KEYS.profile, {}) };
}

export function saveProfile(profile: ProfileState): void {
  writeJson(STORAGE_KEYS.profile, profile);
}

export function loadTasks(): StudyTask[] {
  const tasks = readJson<StudyTask[]>(STORAGE_KEYS.tasks, []);
  return Array.isArray(tasks) ? tasks : [];
}

export function saveTasks(tasks: StudyTask[]): void {
  writeJson(STORAGE_KEYS.tasks, tasks);
}

export function loadFlashcards(): Flashcard[] {
  const cards = readJson<Flashcard[] | null>(STORAGE_KEYS.flashcards, null);
  const seeds = seedFlashcards();
  if (!Array.isArray(cards) || !cards.length) return seeds;
  // 教材追加で増えた初期カード（専用デッキ等）を、既存の分類を壊さず補充する
  const known = new Set(cards.map((card) => card.id));
  const missing = seeds.filter((card) => !known.has(card.id));
  return missing.length ? [...cards, ...missing] : cards;
}

export function saveFlashcards(cards: Flashcard[]): void {
  writeJson(STORAGE_KEYS.flashcards, cards);
}

export function loadNotes(): StudyNote[] {
  const notes = readJson<StudyNote[]>(STORAGE_KEYS.notes, []);
  return Array.isArray(notes) ? notes : [];
}

export function saveNotes(notes: StudyNote[]): void {
  writeJson(STORAGE_KEYS.notes, notes);
}

export function loadGamification(): GamificationState {
  const parsed = readJson<Partial<GamificationState>>(STORAGE_KEYS.gamification, {});
  const empty = emptyGamificationState();
  return {
    version: 1,
    xpEvents: parsed.xpEvents && typeof parsed.xpEvents === "object" ? parsed.xpEvents : {},
    claimedMissions:
      parsed.claimedMissions && typeof parsed.claimedMissions === "object" ? parsed.claimedMissions : {},
    activityDays:
      parsed.activityDays && typeof parsed.activityDays === "object" ? parsed.activityDays : {},
    lastLearningPath: parsed.lastLearningPath || empty.lastLearningPath,
    lastLearningLabel: parsed.lastLearningLabel || empty.lastLearningLabel
  };
}

export function saveGamification(state: GamificationState): void {
  writeJson(STORAGE_KEYS.gamification, state);
}


export function emptyExtras(): LocalExtras {
  return {
    version: 1,
    favoriteQuestionIds: [],
    bookmarkedQuestionIds: [],
    explanationRatings: {},
    questionSets: [],
    answerHistory: [],
    mockHistory: [],
    scoreRecords: [],
    goals: {
      dailyMinutes: 30,
      weeklyMinutes: 210,
      monthlyMinutes: 900,
      targetScore: 80,
      subjectTargets: {},
      subjectMinutes: {},
      schoolGoal: ""
    },
    notifications: {
      reviewReminder: true,
      missionReminder: true,
      scheduleReminder: true,
      reminderTime: "19:00"
    },
    timer: { focusMinutes: 25, breakMinutes: 5, longBreakMinutes: 15, cyclesBeforeLongBreak: 4 },
    session: null,
    mockSession: null,
    challenge: null,
    generatedQuestions: [],
    tutorHistory: [],
    seenCelebrations: []
  };
}

export function loadExtras(): LocalExtras {
  const parsed = readJson<Partial<LocalExtras>>(STORAGE_KEYS.extras, {});
  const empty = emptyExtras();
  return {
    ...empty,
    ...parsed,
    version: 1,
    favoriteQuestionIds: Array.isArray(parsed.favoriteQuestionIds) ? parsed.favoriteQuestionIds : [],
    bookmarkedQuestionIds: Array.isArray(parsed.bookmarkedQuestionIds) ? parsed.bookmarkedQuestionIds : [],
    explanationRatings:
      parsed.explanationRatings && typeof parsed.explanationRatings === "object" ? parsed.explanationRatings : {},
    questionSets: Array.isArray(parsed.questionSets) ? parsed.questionSets : [],
    answerHistory: Array.isArray(parsed.answerHistory) ? parsed.answerHistory : [],
    mockHistory: Array.isArray(parsed.mockHistory) ? parsed.mockHistory : [],
    scoreRecords: Array.isArray(parsed.scoreRecords) ? parsed.scoreRecords : [],
    goals: { ...empty.goals, ...(parsed.goals ?? {}) },
    notifications: { ...empty.notifications, ...(parsed.notifications ?? {}) },
    timer: { ...empty.timer, ...(parsed.timer ?? {}) },
    session: parsed.session ?? null,
    mockSession: parsed.mockSession ?? null,
    challenge: parsed.challenge ?? null,
    generatedQuestions: Array.isArray(parsed.generatedQuestions) ? parsed.generatedQuestions : [],
    tutorHistory: Array.isArray(parsed.tutorHistory) ? parsed.tutorHistory : [],
    seenCelebrations: Array.isArray(parsed.seenCelebrations) ? parsed.seenCelebrations : []
  };
}

export function saveExtras(extras: LocalExtras): void {
  writeJson(STORAGE_KEYS.extras, extras);
}

export function updateExtras(patch: Partial<LocalExtras>): LocalExtras {
  const next = { ...loadExtras(), ...patch };
  saveExtras(next);
  return next;
}

export function exportLocalData(): string {
  return JSON.stringify(
    {
      study: loadStudyState(),
      profile: loadProfile(),
      tasks: loadTasks(),
      flashcards: loadFlashcards(),
      notes: loadNotes(),
      gamification: loadGamification(),
      extras: loadExtras(),
      exportedAt: new Date().toISOString()
    },
    null,
    2
  );
}

export function importLocalData(json: string): void {
  const parsed = JSON.parse(json) as {
    study?: StudyState;
    profile?: ProfileState;
    tasks?: StudyTask[];
    flashcards?: Flashcard[];
    notes?: StudyNote[];
    gamification?: GamificationState;
    extras?: LocalExtras;
  };
  if (!parsed.study || !parsed.profile || !Array.isArray(parsed.tasks)) {
    throw new Error("Study OSのバックアップ形式ではありません。");
  }
  saveStudyState(parsed.study);
  saveProfile({ ...defaultProfile, ...parsed.profile });
  saveTasks(parsed.tasks);
  if (Array.isArray(parsed.flashcards)) saveFlashcards(parsed.flashcards);
  if (Array.isArray(parsed.notes)) saveNotes(parsed.notes);
  if (parsed.gamification) saveGamification({ ...emptyGamificationState(), ...parsed.gamification });
  // 旧形式バックアップ（extrasなし）では現在の拡張データを消さずに維持する
  if (parsed.extras) {
    const merged = { ...emptyExtras(), ...parsed.extras };
    saveExtras({
      ...merged,
      generatedQuestions: Array.isArray(merged.generatedQuestions) ? merged.generatedQuestions : [],
      tutorHistory: Array.isArray(merged.tutorHistory) ? merged.tutorHistory : [],
      seenCelebrations: Array.isArray(merged.seenCelebrations) ? merged.seenCelebrations : []
    });
  }
}

export function resetLocalData(): void {
  Object.values(STORAGE_KEYS).forEach((key) => localStorage.removeItem(key));
}
