import type { Flashcard, GamificationState, LocalExtras, ProfileState, Question, StudyNote, StudyState, StudyTask, SubjectId } from "../types";
import { emptyGamificationState, seedFlashcards } from "../lib/learningTools";
import {
  applySampleToStudyState,
  buildSampleBundle,
  extrasWithSample,
  extrasWithoutSample,
  mergeUniqueById,
  migrateFlashcard,
  migrateQuestionRecord,
  removeSampleFromStudyState
} from "../lib/improvements";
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
  const answers =
    parsed.answers && typeof parsed.answers === "object" ? parsed.answers : {};
  return {
    version: 1,
    answers: Object.fromEntries(
      Object.entries(answers).map(([id, record]) => [id, migrateQuestionRecord(record)])
    ),
    days: parsed.days && typeof parsed.days === "object" ? parsed.days : {}
  };
}

export function saveStudyState(state: StudyState): boolean {
  return writeJson(STORAGE_KEYS.study, state);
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
        nextReviewAt: now + intervals[level],
        lastRating: isCorrect ? "good" : "again",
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

export function saveProfile(profile: ProfileState): boolean {
  return writeJson(STORAGE_KEYS.profile, profile);
}

export function loadTasks(): StudyTask[] {
  const tasks = readJson<StudyTask[]>(STORAGE_KEYS.tasks, []);
  return Array.isArray(tasks) ? tasks : [];
}

export function saveTasks(tasks: StudyTask[]): boolean {
  return writeJson(STORAGE_KEYS.tasks, tasks);
}

export function loadFlashcards(): Flashcard[] {
  const cards = readJson<Flashcard[] | null>(STORAGE_KEYS.flashcards, null);
  const seeds = seedFlashcards();
  if (!Array.isArray(cards) || !cards.length) return seeds.map(migrateFlashcard);
  // 教材追加で増えた初期カード（専用デッキ等）を、既存の分類を壊さず補充する
  const known = new Set(cards.map((card) => card.id));
  const missing = seeds.filter((card) => !known.has(card.id));
  return (missing.length ? [...cards, ...missing] : cards).map(migrateFlashcard);
}

export function saveFlashcards(cards: Flashcard[]): boolean {
  return writeJson(STORAGE_KEYS.flashcards, cards);
}

export function loadNotes(): StudyNote[] {
  const notes = readJson<StudyNote[]>(STORAGE_KEYS.notes, []);
  return Array.isArray(notes) ? notes : [];
}

export function saveNotes(notes: StudyNote[]): boolean {
  return writeJson(STORAGE_KEYS.notes, notes);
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

export function saveGamification(state: GamificationState): boolean {
  return writeJson(STORAGE_KEYS.gamification, state);
}


export function emptyExtras(): LocalExtras {
  return {
    version: 2,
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
    seenCelebrations: [],
    studyLogs: [],
    weeklyReviews: [],
    sampleData: null,
    onboardingDismissed: false
  };
}

/** LocalExtras v1→v2。既存項目は保持し、新項目だけ初期値を補う。 */
export function migrateExtras(parsed: Partial<LocalExtras>): LocalExtras {
  const empty = emptyExtras();
  return {
    ...empty,
    ...parsed,
    version: 2,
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
    seenCelebrations: Array.isArray(parsed.seenCelebrations) ? parsed.seenCelebrations : [],
    studyLogs: Array.isArray(parsed.studyLogs) ? parsed.studyLogs : [],
    weeklyReviews: Array.isArray(parsed.weeklyReviews) ? parsed.weeklyReviews : [],
    sampleData: parsed.sampleData ?? null,
    onboardingDismissed: Boolean(parsed.onboardingDismissed)
  };
}

export function loadExtras(): LocalExtras {
  return migrateExtras(readJson<Partial<LocalExtras>>(STORAGE_KEYS.extras, {}));
}

export function saveExtras(extras: LocalExtras): boolean {
  return writeJson(STORAGE_KEYS.extras, extras);
}

export function updateExtras(patch: Partial<LocalExtras>): LocalExtras {
  const next = { ...loadExtras(), ...patch };
  saveExtras(next);
  return next;
}

export function insertSampleData(now = Date.now()): boolean {
  const extras = loadExtras();
  if (extras.sampleData) return false;
  const bundle = buildSampleBundle(now);
  const before = {
    study: loadStudyState(),
    tasks: loadTasks(),
    cards: loadFlashcards(),
    notes: loadNotes(),
    extras
  };
  const ok = [
    saveStudyState(applySampleToStudyState(before.study, bundle.state)),
    saveTasks(mergeUniqueById(before.tasks, bundle.tasks)),
    saveFlashcards(mergeUniqueById(before.cards, bundle.cards)),
    saveNotes(mergeUniqueById(before.notes, bundle.notes)),
    saveExtras(extrasWithSample(before.extras, bundle))
  ].every(Boolean);
  if (!ok) {
    saveStudyState(before.study);
    saveTasks(before.tasks);
    saveFlashcards(before.cards);
    saveNotes(before.notes);
    saveExtras(before.extras);
  }
  return ok;
}

export function removeSampleData(): boolean {
  const extras = loadExtras();
  const sample = extras.sampleData;
  if (!sample) return false;
  const before = {
    study: loadStudyState(),
    tasks: loadTasks(),
    cards: loadFlashcards(),
    notes: loadNotes(),
    extras
  };
  const ok = [
    saveStudyState(removeSampleFromStudyState(before.study, sample)),
    saveTasks(before.tasks.filter((task) => !sample.taskIds.includes(task.id))),
    saveFlashcards(before.cards.filter((card) => !sample.cardIds.includes(card.id))),
    saveNotes(before.notes.filter((note) => !sample.noteIds.includes(note.id))),
    saveExtras(extrasWithoutSample(before.extras))
  ].every(Boolean);
  if (!ok) {
    saveStudyState(before.study);
    saveTasks(before.tasks);
    saveFlashcards(before.cards);
    saveNotes(before.notes);
    saveExtras(before.extras);
  }
  return ok;
}

export const BACKUP_VERSION = 2;

export interface BackupData {
  study: StudyState;
  profile: ProfileState;
  tasks: StudyTask[];
  flashcards?: Flashcard[];
  notes?: StudyNote[];
  gamification?: GamificationState;
  extras?: LocalExtras;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return Boolean(value) && typeof value === "object" && !Array.isArray(value);
}

function assertBackupArray(value: unknown, label: string): void {
  if (value !== undefined && !Array.isArray(value)) {
    throw new Error(`バックアップの${label}が配列ではありません。既存データは変更していません。`);
  }
}

/**
 * バックアップJSONを検証して現行形式へ移行する。
 * v2: { app, version: 2, exportedAt, data }
 * v1/旧形式: versionなし、またはversion:1で各データを直接保持
 */
export function parseBackupData(json: string): BackupData {
  let parsed: unknown;
  try {
    parsed = JSON.parse(json);
  } catch {
    throw new Error("JSONとして読み取れませんでした。既存データは変更していません。");
  }
  if (!isRecord(parsed)) {
    throw new Error("Study OSのバックアップ形式ではありません。既存データは変更していません。");
  }
  const version = parsed.version;
  if (version !== undefined && version !== 1 && version !== BACKUP_VERSION) {
    throw new Error(`未対応のバックアップversion（${String(version)}）です。既存データは変更していません。`);
  }
  const raw = version === BACKUP_VERSION ? parsed.data : parsed;
  if (!isRecord(raw)) {
    throw new Error("バックアップ本体がありません。既存データは変更していません。");
  }
  if (!isRecord(raw.study) || !isRecord(raw.profile) || !Array.isArray(raw.tasks)) {
    throw new Error("必須データ（学習記録・プロフィール・予定）が不足しています。既存データは変更していません。");
  }
  if (!isRecord(raw.study.answers) || !isRecord(raw.study.days)) {
    throw new Error("学習記録の形式が正しくありません。既存データは変更していません。");
  }
  assertBackupArray(raw.flashcards, "暗記カード");
  assertBackupArray(raw.notes, "ノート");
  if (raw.gamification !== undefined && !isRecord(raw.gamification)) {
    throw new Error("XP・ミッションの形式が正しくありません。既存データは変更していません。");
  }
  if (raw.extras !== undefined && !isRecord(raw.extras)) {
    throw new Error("拡張データの形式が正しくありません。既存データは変更していません。");
  }
  for (const task of raw.tasks) {
    if (!isRecord(task) || typeof task.id !== "string" || typeof task.title !== "string" || typeof task.date !== "string") {
      throw new Error("予定データに型の誤りがあります。既存データは変更していません。");
    }
  }

  const study = raw.study as unknown as StudyState;
  return {
    study: {
      version: 1,
      answers: Object.fromEntries(
        Object.entries(study.answers).map(([id, record]) => [id, migrateQuestionRecord(record)])
      ),
      days: study.days
    },
    profile: { ...defaultProfile, ...(raw.profile as Partial<ProfileState>) },
    tasks: raw.tasks as StudyTask[],
    flashcards: Array.isArray(raw.flashcards)
      ? (raw.flashcards as Flashcard[]).map(migrateFlashcard)
      : undefined,
    notes: Array.isArray(raw.notes) ? (raw.notes as StudyNote[]) : undefined,
    gamification: isRecord(raw.gamification)
      ? { ...emptyGamificationState(), ...(raw.gamification as Partial<GamificationState>), version: 1 }
      : undefined,
    extras: isRecord(raw.extras) ? migrateExtras(raw.extras as Partial<LocalExtras>) : undefined
  };
}

export function exportLocalData(): string {
  return JSON.stringify(
    {
      app: "study-os",
      version: BACKUP_VERSION,
      exportedAt: new Date().toISOString(),
      data: {
        study: loadStudyState(),
        profile: loadProfile(),
        tasks: loadTasks(),
        flashcards: loadFlashcards(),
        notes: loadNotes(),
        gamification: loadGamification(),
        extras: loadExtras()
      }
    },
    null,
    2
  );
}

export function importLocalData(json: string): void {
  // 先に全検証・移行を終え、不正JSONでは一切書き込まない。
  const parsed = parseBackupData(json);
  const before = {
    study: loadStudyState(),
    profile: loadProfile(),
    tasks: loadTasks(),
    flashcards: loadFlashcards(),
    notes: loadNotes(),
    gamification: loadGamification(),
    extras: loadExtras()
  };
  const writes = [
    saveStudyState(parsed.study),
    saveProfile(parsed.profile),
    saveTasks(parsed.tasks)
  ];
  if (parsed.flashcards) writes.push(saveFlashcards(parsed.flashcards));
  if (parsed.notes) writes.push(saveNotes(parsed.notes));
  if (parsed.gamification) writes.push(saveGamification(parsed.gamification));
  // 旧形式バックアップ（extrasなし）では現在の拡張データを消さずに維持する
  if (parsed.extras) writes.push(saveExtras(parsed.extras));

  if (!writes.every(Boolean)) {
    saveStudyState(before.study);
    saveProfile(before.profile);
    saveTasks(before.tasks);
    saveFlashcards(before.flashcards);
    saveNotes(before.notes);
    saveGamification(before.gamification);
    saveExtras(before.extras);
    throw new Error("保存容量などの理由で読み込みを完了できませんでした。元のデータへ戻しました。");
  }
}

export function resetLocalData(): void {
  Object.values(STORAGE_KEYS).forEach((key) => localStorage.removeItem(key));
}
