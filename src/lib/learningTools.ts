import type {
Flashcard,
FlashcardStatus,
GamificationState,
Question,
StudyNote,
StudyState
} from "../types";
import { dateKey, shuffle} from "../utils";
import { calculateStreak, masteredCount, totalAttempts, totalCorrect} from "./progress";
import { questions} from "./questionAdapter";
import { seedDeckCards } from "./studyDecks";

export type PracticeFormat =
| "short"
| "truefalse"
| "cloze"
| "ordering"
| "random"
| "mock"
| "essay";

export const practiceFormatLabels: Record<PracticeFormat, string> = {
short: "一問一答",
truefalse: "正誤問題",
cloze: "穴埋め",
ordering: "並べ替え",
random: "ランダム形式",
mock: "模擬試験",
essay: "記述（自己採点）"
};

export function normalizeAnswer(value: string): string {
let text = value.normalize("NFKC").trim().toLowerCase();
// カタカナ→ひらがな、小さいかな・長音のゆれを寄せる
text = text.replace(/[ァ-ヶ]/g, (ch) => String.fromCharCode(ch.charCodeAt(0) - 0x60));
text = text
.replace(/[ぁぃぅぇぉっゃゅょゎ]/g, (ch) => "あいうえおつやゆよわ"["ぁぃぅぇぉっゃゅょゎ".indexOf(ch)])
.replace(/ー/g, "")
.replace(/を/g, "お")
.replace(/づ/g, "ず")
.replace(/ぢ/g, "じ");
// 漢数字（一〜十）を数字へ
const kanjiDigits: Record<string, string> = { 一: "1", 二: "2", 三: "3", 四: "4", 五: "5", 六: "6", 七: "7", 八: "8", 九: "9", 十: "10", 〇: "0", 零: "0" };
text = text.replace(/[一二三四五六七八九十〇零]/g, (ch) => kanjiDigits[ch] ?? ch);
text = text
.replace(/[\s　、。,.・:：;；!?！？「」『』（）()[\]]/g, "")
.replace(/^(答えは|こたえは|the|a|an)/, "")
.replace(/(です|である|だ)$/, "")
.replace(/(個|つ|人|円|年|月|日|cm|mm|km|m|g|kg|%|度)$/, "");
return text;
}

function numericValue(value: string): number | null {
const text = value.normalize("NFKC").trim().replace(/,/g, "").replace(/%$/, "");
const fraction = text.match(/^(-?\d+(?:\.\d+)?)\/(-?\d+(?:\.\d+)?)$/);
if (fraction) {
const denominator = Number(fraction[2]);
return denominator === 0 ? null : Number(fraction[1]) / denominator;
}
if (/^-?\d+(?:\.\d+)?$/.test(text)) return Number(text);
return null;
}

export function isShortAnswerCorrect(input: string, correctAnswer: string): boolean {
const normalized = normalizeAnswer(input);
if (!normalized) return false;
if (normalized === normalizeAnswer(correctAnswer)) return true;
// 分数・小数・整数の同値（例: 1/2 と 0.5）
const a = numericValue(input);
const b = numericValue(correctAnswer);
if (a !== null && b !== null && Math.abs(a - b) < 1e-9) return true;
// 英語の複数形 s の有無
if (/^[a-z]+$/.test(normalized)) {
const target = normalizeAnswer(correctAnswer);
if (normalized + "s" === target || normalized === target + "s") return true;
}
return false;
}

export function seedFlashcards(now = Date.now()): Flashcard[] {
const deckCards: Flashcard[] = seedDeckCards.map((card) => ({
id: card.id,
subject: card.subject,
unit: card.unit,
front: card.front,
back: card.back,
explanation: card.explanation,
source: "study-os-deck",
deckId: card.deckId,
deckName: card.deckName,
reading: card.reading,
status: "new",
level: 0,
reviews: 0,
dueAt: null,
lastReviewedAt: null,
createdAt: now,
updatedAt: now
}));
const questionCards: Flashcard[] = questions.map((question) => ({
id: `card-${question.id}`,
subject: question.subject,
unit: question.unit,
front: question.prompt,
back: question.correctAnswer,
explanation: question.explanation,
source: question.source === "study-os-original" ? "study-os-deck" : "zero-study-v1",
status: "new",
level: 0,
reviews: 0,
dueAt: null,
lastReviewedAt: null,
createdAt: now,
updatedAt: now
}));
return [...deckCards, ...questionCards];
}

const cardIntervals: Record<FlashcardStatus, number> = {
weak: 10 * 60 * 1000,
learning: 24 * 60 * 60 * 1000,
new: 24 * 60 * 60 * 1000,
mastered: 7 * 24 * 60 * 60 * 1000
};

export function classifyFlashcard(
card: Flashcard,
status: Exclude<FlashcardStatus, "new">,
now = Date.now()
): Flashcard {
const level =
status === "mastered"
? Math.min(3, Math.max(2, card.level + 1))
: status === "learning"
? Math.min(2, card.level + 1)
: 0;
return {
...card,
status,
level,
reviews: card.reviews + 1,
dueAt: now + cardIntervals[status] * (status === "mastered" && level >= 3? 2: 1),
lastReviewedAt: now,
updatedAt: now
};
}

export function flashcardPriority(card: Flashcard, now = Date.now()): number {
let score = Math.random() * 10;
if (card.status === "weak") score += 100;
if (card.dueAt!== null && card.dueAt <= now) score += 80;
if (card.status === "new") score += 45;
if (card.status === "learning") score += 35;
if (card.status === "mastered") score -= 30;
return score;
}

export function pickFlashcards(cards: Flashcard[], count = 20): Flashcard[] {
return [...cards]
.sort((a, b) => flashcardPriority(b) - flashcardPriority(a))
.slice(0, Math.min(count, cards.length));
}

export function filterNotes(
notes: StudyNote[],
query: string,
subject: string,
tag: string
): StudyNote[] {
const normalized = query.trim().toLowerCase();
return notes
.filter((note) => subject === "all" || note.subject === subject)
.filter((note) =>!tag || note.tags.includes(tag))
.filter(
(note) =>
!normalized ||
`${note.title} ${note.body} ${note.tags.join(" ")}`.toLowerCase().includes(normalized)
)
.sort((a, b) => b.updatedAt - a.updatedAt);
}

export interface ConvertedQuestion {
question: Question;
format: Exclude<PracticeFormat, "random" | "mock">;
prompt: string;
choices: string[];
correctChoice: string;
tokens: string[];
rubric: string[];
}

function orderingTokens(question: Question): string[] {
const answer = question.correctAnswer.trim();
const bySpace = answer.split(/\s+/).filter(Boolean);
if (bySpace.length >= 3) return bySpace;
const chars = Array.from(answer.replace(/\s/g, ""));
return chars.length >= 3? chars: [];
}

export function canConvertQuestion(
question: Question,
format: Exclude<PracticeFormat, "random" | "mock">
): boolean {
if (format === "ordering") return orderingTokens(question).length >= 3;
return true;
}

export function convertQuestion(
question: Question,
format: Exclude<PracticeFormat, "random" | "mock">,
seed = Math.random()
): ConvertedQuestion {
if (format === "short") {
return {
question,
format,
prompt: question.prompt,
choices: [],
correctChoice: question.correctAnswer,
tokens: [],
rubric: []
};
}
if (format === "truefalse") {
const showCorrect = seed < 0.5;
const candidate = showCorrect
? question.correctAnswer
: question.choices.find((choice) => choice!== question.correctAnswer)??
question.correctAnswer;
return {
question,
format,
prompt: `次の文は正しい？\n「${question.prompt}」の答えは「${candidate}」である。`,
choices: ["正しい", "誤り"],
correctChoice: showCorrect? "正しい": "誤り",
tokens: [],
rubric: []
};
}
if (format === "cloze") {
const explanationHasAnswer = question.explanation.includes(question.correctAnswer);
const prompt = explanationHasAnswer
? question.explanation.replace(question.correctAnswer, "＿＿＿＿")
: `${question.prompt}\n答えは「＿＿＿＿」である。`;
return {
question,
format,
prompt,
choices: shuffle(question.choices),
correctChoice: question.correctAnswer,
tokens: [],
rubric: []
};
}
if (format === "ordering") {
const tokens = orderingTokens(question);
return {
question,
format,
prompt: `${question.prompt}\n正しい答えになる順番に並べ替えよう。`,
choices: [],
correctChoice: tokens.join(""),
tokens,
rubric: []
};
}
return {
question,
format,
prompt: `${question.prompt}\n理由や根拠も含めて、自分の言葉で説明しよう。`,
choices: [],
correctChoice: question.correctAnswer,
tokens: [],
rubric: [
`結論として「${question.correctAnswer}」に触れている`,
"理由・根拠を1つ以上書いている",
`解説の要点「${question.explanation}」と矛盾していない`
]
};
}

export function emptyGamificationState(): GamificationState {
return {
version: 1,
xpEvents: {},
claimedMissions: {},
activityDays: {},
lastLearningPath: "/learning",
lastLearningLabel: "学習をはじめる"
};
}

export function awardXp(
state: GamificationState,
eventId: string,
type: string,
points: number,
now = Date.now()
): GamificationState {
if (state.xpEvents[eventId]) return state;
return {
...state,
xpEvents: {
...state.xpEvents,
[eventId]: { id: eventId, type, points, date: dateKey(new Date(now)), createdAt: now}
}
};
}

export function totalXp(state: GamificationState): number {
return Object.values(state.xpEvents).reduce((sum, event) => sum + event.points, 0);
}

export function levelFromXp(xp: number): {
level: number;
title: string;
current: number;
next: number;
progress: number;
} {
const thresholds = [0, 100, 250, 500, 850, 1300, 1900, 2700, 3700, 5000];
const titles = [
"学習ビギナー",
"コツコツ学習者",
"復習マスター見習い",
"集中ファイター",
"知識コレクター",
"弱点ハンター",
"学習ストライカー",
"知識の守護者",
"Studyエキスパート",
"Studyレジェンド"
];
let index = 0;
thresholds.forEach((threshold, i) => {
if (xp >= threshold) index = i;
});
const currentBase = thresholds[index];
const nextBase = thresholds[index + 1]?? currentBase + 1500;
return {
level: index + 1,
title: titles[index],
current: xp - currentBase,
next: nextBase - currentBase,
progress: Math.min(100, Math.round(((xp - currentBase) / (nextBase - currentBase)) * 100))
};
}

export function weekKey(date = new Date()): string {
const copy = new Date(date.getFullYear(), date.getMonth(), date.getDate());
const day = copy.getDay() || 7;
copy.setDate(copy.getDate() - day + 1);
return dateKey(copy);
}

function sumRecent(
studyState: StudyState,
gamification: GamificationState,
days: number
): {
solved: number;
correct: number;
reviewSolved: number;
cardsReviewed: number;
activeDays: number;
} {
let solved = 0;
let correct = 0;
let reviewSolved = 0;
let cardsReviewed = 0;
let activeDays = 0;
const cursor = new Date();
for (let i = 0; i < days; i += 1) {
const key = dateKey(cursor);
const day = studyState.days[key];
const activity = gamification.activityDays[key];
solved += day?.solved?? 0;
correct += day?.correct?? 0;
reviewSolved += activity?.reviewSolved?? 0;
cardsReviewed += activity?.cardsReviewed?? 0;
if ((day?.solved?? 0) > 0 || (activity?.cardsReviewed?? 0) > 0) activeDays += 1;
cursor.setDate(cursor.getDate() - 1);
}
return { solved, correct, reviewSolved, cardsReviewed, activeDays};
}

export interface Mission {
id: string;
period: "daily" | "weekly" | "monthly";
title: string;
description: string;
progress: number;
target: number;
rewardXp: number;
claimId: string;
claimed: boolean;
complete: boolean;
}

export function buildMissions(
studyState: StudyState,
gamification: GamificationState
): Mission[] {
const todayKey = dateKey();
const today = studyState.days[todayKey]?? { solved: 0, correct: 0, studySeconds: 0};
const activity = gamification.activityDays[todayKey]?? {
reviewSolved: 0,
reviewCorrect: 0,
cardsReviewed: 0,
notesCreated: 0
};
const week = sumRecent(studyState, gamification, 7);
const month = sumRecent(studyState, gamification, 30);
const monthKey = todayKey.slice(0, 7);
const definitions = [
{
id: "daily-solve",
period: "daily" as const,
title: "今日10問解く",
description: "形式はどれでもOK",
progress: today.solved,
target: 10,
rewardXp: 30,
periodKey: todayKey
},
{
id: "daily-correct",
period: "daily" as const,
title: "今日7問正解する",
description: "正答の積み重ねを評価",
progress: today.correct,
target: 7,
rewardXp: 30,
periodKey: todayKey
},
{
id: "daily-review",
period: "daily" as const,
title: "復習を3問解く",
description: "間違い・期限到来を優先",
progress: activity.reviewSolved,
target: 3,
rewardXp: 40,
periodKey: todayKey
},
{
id: "daily-cards",
period: "daily" as const,
title: "暗記カードを5枚確認",
description: "覚えた・まだ・苦手に分類",
progress: activity.cardsReviewed,
target: 5,
rewardXp: 25,
periodKey: todayKey
},
{
id: "weekly-solve",
period: "weekly" as const,
title: "7日で50問解く",
description: "週間ミッション",
progress: week.solved,
target: 50,
rewardXp: 120,
periodKey: weekKey()
},
{
id: "weekly-review",
period: "weekly" as const,
title: "7日で復習15問",
description: "忘れる前に戻る",
progress: week.reviewSolved,
target: 15,
rewardXp: 150,
periodKey: weekKey()
},
{
id: "monthly-solve",
period: "monthly" as const,
title: "30日で200問解く",
description: "月間ミッション",
progress: month.solved,
target: 200,
rewardXp: 400,
periodKey: monthKey
},
{
id: "monthly-review",
period: "monthly" as const,
title: "30日で復習60問",
description: "定着を重視",
progress: month.reviewSolved,
target: 60,
rewardXp: 500,
periodKey: monthKey
},
{
id: "monthly-active",
period: "monthly" as const,
title: "30日のうち20日学習",
description: "継続を評価",
progress: month.activeDays,
target: 20,
rewardXp: 350,
periodKey: monthKey
},
{
id: "weekly-active",
period: "weekly" as const,
title: "7日のうち4日学習",
description: "量より継続を評価",
progress: week.activeDays,
target: 4,
rewardXp: 100,
periodKey: weekKey()
}
];
return definitions.map((definition) => {
const claimId = `mission:${definition.id}:${definition.periodKey}`;
return {
...definition,
progress: Math.min(definition.progress, definition.target),
claimId,
claimed: Boolean(gamification.claimedMissions[claimId]),
complete: definition.progress >= definition.target
};
});
}

export function claimMission(
state: GamificationState,
mission: Mission,
now = Date.now()
): GamificationState {
if (!mission.complete || state.claimedMissions[mission.claimId]) return state;
const awarded = awardXp(state, mission.claimId, "mission", mission.rewardXp, now);
return {
...awarded,
claimedMissions: {...awarded.claimedMissions, [mission.claimId]: now}
};
}

export interface Badge {
id: string;
name: string;
description: string;
unlocked: boolean;
}

export function buildBadges(
studyState: StudyState,
gamification: GamificationState,
cards: Flashcard[],
notes: StudyNote[]
): Badge[] {
const attempts = totalAttempts(studyState);
const correct = totalCorrect(studyState);
const streak = calculateStreak(studyState);
const masteredCards = cards.filter((card) => card.status === "mastered").length;
const xp = totalXp(gamification);
return [
{ id: "first", name: "はじめの一歩", description: "初めて問題を解く", unlocked: attempts >= 1},
{ id: "ten", name: "10問突破", description: "合計10問解く", unlocked: attempts >= 10},
{ id: "hundred", name: "100問チャレンジャー", description: "合計100問解く", unlocked: attempts >= 100},
{ id: "correct50", name: "正解コレクター", description: "合計50問正解", unlocked: correct >= 50},
{ id: "streak3", name: "3日継続", description: "3日連続で学習", unlocked: streak >= 3},
{ id: "streak7", name: "1週間継続", description: "7日連続で学習", unlocked: streak >= 7},
{
id: "mastered10",
name: "定着の芽",
description: "覚えた問題10問",
unlocked: masteredCount(studyState) >= 10
},
{ id: "cards10", name: "暗記カード使い", description: "カード10枚を覚えた", unlocked: masteredCards >= 10},
{ id: "note1", name: "ノート職人", description: "ノートを1つ作る", unlocked: notes.length >= 1},
{ id: "xp500", name: "XP500", description: "500XPに到達", unlocked: xp >= 500}
];
}
