export type SrsRating = "again" | "hard" | "good" | "easy";

export type SubjectId = "japanese" | "math" | "english" | "science" | "social";

export type LegacyQuestionRow = readonly [
  unit: string,
  prompt: string,
  correct: string,
  wrong1: string,
  wrong2: string,
  wrong3: string,
  explanation: string
];

export type LegacyQuestionBank = Record<SubjectId, readonly LegacyQuestionRow[]>;

export interface Subject {
  id: SubjectId;
  name: string;
  shortName: string;
  description: string;
  accentClass: string;
}

export type Difficulty = "easy" | "standard" | "hard";

export interface Question {
  id: string;
  subject: SubjectId;
  unit: string;
  prompt: string;
  choices: string[];
  correctAnswer: string;
  explanation: string;
  difficulty: Difficulty;
  source: "zero-study-v1" | "template" | "study-os-original";
  format?: "choice" | "short" | "truefalse" | "cloze" | "ordering" | "essay";
}

export interface QuestionRecord {
  attempts: number;
  correct: number;
  level: number;
  lastWrong: boolean;
  dueAt: number | null;
  /** SRSの次回時刻。旧データではdueAtから移行する。 */
  nextReviewAt?: number | null;
  lastRating?: SrsRating;
  lastAnsweredAt: number | null;
}

export interface DayRecord {
  solved: number;
  correct: number;
  studySeconds: number;
  subjectSeconds?: Partial<Record<SubjectId | "other", number>>;
}

export interface StudyState {
  version: 1;
  answers: Record<string, QuestionRecord>;
  days: Record<string, DayRecord>;
}

export interface ProfileState {
  displayName: string;
  grade: string;
  targetSchool: string;
  goal: string;
  examDate: string;
  bio?: string;
  schoolName?: string;
  avatarIcon?: string;
  avatarColor?: string;
  avatarTitle?: string;
  profileImageDataUrl?: string;
}

export type TaskKind = "study" | "test" | "exam";
export type RepeatRule = "none" | "daily" | "weekly" | "monthly";

export interface StudyTask {
  id: string;
  title: string;
  subject: SubjectId | "other";
  date: string;
  done: boolean;
  createdAt: number;
  kind?: TaskKind;
  repeat?: RepeatRule;
  repeatUntil?: string;
  plannedMinutes?: number;
  doneDates?: string[];
  isSample?: boolean;
}

export type RouteName =
  | "home"
  | "learning"
  | "ai"
  | "schedule"
  | "community"
  | "profile"
  | "admin";

export interface ParsedRoute {
  name: RouteName;
  path: string;
  params: URLSearchParams;
}

export type FlashcardStatus = "new" | "learning" | "weak" | "mastered";

export interface Flashcard {
  id: string;
  subject: SubjectId | "other";
  unit: string;
  front: string;
  back: string;
  explanation: string;
  source: "zero-study-v1" | "custom" | "study-os-deck" | "sample";
  deckId?: string;
  deckName?: string;
  reading?: string;
  status: FlashcardStatus;
  level: number;
  reviews: number;
  dueAt: number | null;
  nextReviewAt?: number | null;
  lastRating?: SrsRating;
  lastReviewedAt: number | null;
  createdAt: number;
  updatedAt: number;
  imageDataUrl?: string;
}

export interface StudyNote {
  id: string;
  title: string;
  body: string;
  subject: SubjectId | "other";
  tags: string[];
  favorite: boolean;
  important: boolean;
  createdAt: number;
  updatedAt: number;
  imageDataUrl?: string;
}

export interface GamificationActivityDay {
  reviewSolved: number;
  reviewCorrect: number;
  cardsReviewed: number;
  notesCreated: number;
}

export interface XpEvent {
  id: string;
  type: string;
  points: number;
  date: string;
  createdAt: number;
}

export interface GamificationState {
  version: 1;
  xpEvents: Record<string, XpEvent>;
  claimedMissions: Record<string, number>;
  activityDays: Record<string, GamificationActivityDay>;
  lastLearningPath: string;
  lastLearningLabel: string;
}

export interface AnswerHistoryEntry {
  id: string;
  questionId: string;
  subject: SubjectId;
  unit: string;
  isCorrect: boolean;
  wasReview: boolean;
  answeredAt: number;
}

export interface MockHistoryEntry {
  id: string;
  takenAt: number;
  total: number;
  correct: number;
  secondsUsed: number;
  subject: SubjectId | "all";
  title?: string;
  setId?: string;
  subjectBreakdown?: { subject: SubjectId; total: number; correct: number }[];
  weakUnits?: string[];
}

export interface MockSessionAnswer {
  questionId: string;
  format: string;
  prompt: string;
  correctAnswer: string;
  explanation: string;
  unit: string;
  subject: SubjectId;
  response: string;
  isCorrect: boolean;
}

export interface MockSessionSnapshot {
  id: string;
  title: string;
  setId?: string;
  questionIds: string[];
  formats: string[];
  index: number;
  answers: MockSessionAnswer[];
  remainingSeconds: number;
  totalSeconds: number;
  subject: SubjectId | "all";
  startedAt: number;
  savedAt: number;
}

export interface ScoreRecord {
  id: string;
  kind: "regular" | "mock";
  title: string;
  date: string;
  subject: SubjectId | "all";
  score: number;
  maxScore: number;
  deviation?: number | null;
  judgment?: string;
  note?: string;
}

export interface QuestionSet {
  id: string;
  name: string;
  questionIds: string[];
  visibility?: "private" | "shared" | "public";
  cloudId?: string;
  kind?: "set" | "mock";
  minutes?: number;
  subject?: SubjectId | "all";
  createdAt: number;
  updatedAt: number;
}

export interface GoalSettings {
  dailyMinutes: number;
  weeklyMinutes: number;
  monthlyMinutes: number;
  targetScore: number;
  subjectTargets: Partial<Record<SubjectId, number>>;
  subjectMinutes: Partial<Record<SubjectId | "other", number>>;
  schoolGoal: string;
}

export interface NotificationSettings {
  reviewReminder: boolean;
  missionReminder: boolean;
  scheduleReminder: boolean;
  reminderTime: string;
}

export interface TimerSettings {
  focusMinutes: number;
  breakMinutes: number;
  longBreakMinutes: number;
  cyclesBeforeLongBreak: number;
}

export interface SessionSnapshot {
  kind: "quiz";
  questionIds: string[];
  index: number;
  answers: { questionId: string; selected: string; isCorrect: boolean }[];
  selected: string | null;
  subject: SubjectId | "all";
  mode: string;
  savedAt: number;
}

export interface TutorHistoryEntry {
  id: string;
  mode: string;
  title: string;
  inputPreview: string;
  createdAt: number;
  rating: 1 | -1 | null;
  error?: string;
}

export interface StudyLog {
  id: string;
  subjectId: SubjectId | "other";
  taskId?: string;
  durationSec: number;
  startedAt?: number;
  completedAt: number;
  source: "pomodoro" | "timer" | "sample";
  isSample?: boolean;
}

export interface WeeklyReview {
  id: string;
  weekStart: string;
  achievements: string;
  blockers: string;
  focusSubject: SubjectId | "other";
  createdAt: number;
  updatedAt: number;
}

export interface SampleDataState {
  insertedAt: number;
  taskIds: string[];
  cardIds: string[];
  noteIds: string[];
  logIds: string[];
  dayContributions: Record<string, { solved: number; correct: number; studySeconds: number; subjectSeconds: Partial<Record<SubjectId | "other", number>> }>;
}

export interface LocalExtras {
  version: 2;
  favoriteQuestionIds: string[];
  bookmarkedQuestionIds: string[];
  explanationRatings: Record<string, 1 | -1>;
  questionSets: QuestionSet[];
  answerHistory: AnswerHistoryEntry[];
  mockHistory: MockHistoryEntry[];
  scoreRecords: ScoreRecord[];
  goals: GoalSettings;
  notifications: NotificationSettings;
  timer: TimerSettings;
  session: SessionSnapshot | null;
  challenge: { unitKey: string; startedAt: number; target: number } | null;
  generatedQuestions: Question[];
  mockSession: MockSessionSnapshot | null;
  tutorHistory: TutorHistoryEntry[];
  seenCelebrations: string[];
  studyLogs: StudyLog[];
  weeklyReviews: WeeklyReview[];
  sampleData: SampleDataState | null;
  onboardingDismissed: boolean;
}
