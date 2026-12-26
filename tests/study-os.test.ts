import { describe, expect, it } from "vitest";
import { parseHashRoute } from "../src/hooks/useHashRoute";
import {
  analyzeWeakness,
  answerWithLocalTutor,
  generateTemplateQuestion,
  questions
} from "../src/lib";
import { emptyStudyState, recordAnswer } from "../src/services/storage";

describe("question migration", () => {
  it("contains 300 questions: 180 legacy plus 120 original", () => {
    expect(questions).toHaveLength(300);
    expect(questions.filter((question) => question.source === "zero-study-v1")).toHaveLength(180);
    expect(questions.filter((question) => question.source === "study-os-original")).toHaveLength(120);
    for (const subject of ["japanese", "math", "english", "science", "social"] as const) {
      expect(
        questions.filter(
          (question) => question.subject === subject && question.source === "zero-study-v1"
        )
      ).toHaveLength(36);
    }
  });

  it("keeps four unique choices and an explanation for every question", () => {
    for (const question of questions) {
      expect(new Set(question.choices).size).toBe(4);
      expect(question.choices).toContain(question.correctAnswer);
      expect(question.explanation.length).toBeGreaterThan(0);
    }
  });
});

describe("hash routing", () => {
  it("parses GitHub Pages friendly hash routes", () => {
    expect(parseHashRoute("#/learning?subject=math&mode=review")).toMatchObject({
      name: "learning",
      path: "/learning"
    });
    expect(parseHashRoute("#/admin").name).toBe("admin");
    expect(parseHashRoute("#/unknown").name).toBe("home");
  });
});

describe("local progress", () => {
  it("records wrong answers as review targets", () => {
    const question = questions[0];
    const next = recordAnswer(emptyStudyState(), question, false);
    expect(next.answers[question.id]).toMatchObject({
      attempts: 1,
      correct: 0,
      level: 0,
      lastWrong: true
    });
    expect(Object.values(next.days)[0]).toMatchObject({ solved: 1, correct: 0 });
  });
});

describe("free local tutor", () => {
  it("answers known topics with local rules", () => {
    const result = answerWithLocalTutor("因数分解が分からない");
    expect(result.title).toContain("因数分解");
    expect(result.body.join(" ")).toContain("共通因数");
  });

  it("does not invent an answer for unknown topics", () => {
    const result = answerWithLocalTutor("未知の専門用語xyzについて教えて");
    expect(result.title).toContain("対応していません");
    expect(result.body.join(" ")).toContain("外部AI API");
  });

  it("does not analyze weakness without records", () => {
    const result = analyzeWeakness(emptyStudyState());
    expect(result.title).toContain("学習記録が必要");
  });

  it("generates a valid template question", () => {
    const question = generateTemplateQuestion(12345);
    expect(question.choices).toContain(question.correctAnswer);
    expect(new Set(question.choices).size).toBe(4);
  });
});

import {
  awardXp,
  buildMissions,
  canConvertQuestion,
  claimMission,
  classifyFlashcard,
  convertQuestion,
  emptyGamificationState,
  filterNotes,
  isShortAnswerCorrect,
  levelFromXp,
  seedFlashcards,
  totalXp
} from "../src/lib";
import { validateCredentials } from "../src/services/auth";
import type { StudyNote } from "../src/types";

describe("phase 3 learning formats", () => {
  it("normalizes short answers without accepting a different answer", () => {
    expect(isShortAnswerCorrect(" けんちょ。 ", "けんちょ")).toBe(true);
    expect(isShortAnswerCorrect("けんじゃく", "けんちょ")).toBe(false);
  });

  it("converts questions into true/false, cloze and essay formats", () => {
    const question = questions[0];
    expect(convertQuestion(question, "truefalse", 0.1).correctChoice).toBe("正しい");
    expect(convertQuestion(question, "truefalse", 0.9).correctChoice).toBe("誤り");
    expect(convertQuestion(question, "cloze").prompt).toContain("＿＿＿＿");
    expect(convertQuestion(question, "essay").rubric.length).toBeGreaterThanOrEqual(3);
  });

  it("only offers ordering when the answer can be tokenized honestly", () => {
    const ordering = questions.find((question) => canConvertQuestion(question, "ordering"));
    expect(ordering).toBeTruthy();
    if (ordering) {
      const converted = convertQuestion(ordering, "ordering");
      expect(converted.tokens.join("")).toBe(converted.correctChoice);
      expect(converted.tokens.length).toBeGreaterThanOrEqual(3);
    }
  });
});

describe("flashcards and notes", () => {
  it("seeds deck and question cards and schedules weak/mastered reviews differently", () => {
    const cards = seedFlashcards(1000);
    expect(cards).toHaveLength(410);
    expect(cards.filter((card) => card.deckId === "english-words")).toHaveLength(40);
    expect(cards.filter((card) => card.deckId === "kanji")).toHaveLength(30);
    expect(cards.filter((card) => card.deckId === "key-terms")).toHaveLength(40);
    const weak = classifyFlashcard(cards[0], "weak", 1000);
    const mastered = classifyFlashcard(cards[0], "mastered", 1000);
    expect(weak.status).toBe("weak");
    expect(mastered.status).toBe("mastered");
    expect(mastered.dueAt).toBeGreaterThan(weak.dueAt ?? 0);
  });

  it("filters notes by text, subject and tag", () => {
    const notes: StudyNote[] = [
      {
        id: "n1",
        title: "因数分解",
        body: "共通因数を出す",
        subject: "math",
        tags: ["重要"],
        favorite: true,
        important: true,
        createdAt: 1,
        updatedAt: 2
      },
      {
        id: "n2",
        title: "英単語",
        body: "apple",
        subject: "english",
        tags: ["単語"],
        favorite: false,
        important: false,
        createdAt: 1,
        updatedAt: 3
      }
    ];
    expect(filterNotes(notes, "共通", "math", "重要").map((note) => note.id)).toEqual(["n1"]);
    expect(filterNotes(notes, "", "english", "")).toHaveLength(1);
  });
});

describe("gamification", () => {
  it("does not award the same XP event twice", () => {
    const once = awardXp(emptyGamificationState(), "event-1", "answer", 10, 1000);
    const twice = awardXp(once, "event-1", "answer", 10, 2000);
    expect(totalXp(twice)).toBe(10);
    expect(levelFromXp(250).level).toBe(3);
  });

  it("claims a completed mission only once", () => {
    const study = emptyStudyState();
    const today = new Date();
    const key = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, "0")}-${String(
      today.getDate()
    ).padStart(2, "0")}`;
    study.days[key] = { solved: 10, correct: 7, studySeconds: 0 };
    const mission = buildMissions(study, emptyGamificationState()).find(
      (item) => item.id === "daily-solve"
    );
    expect(mission?.complete).toBe(true);
    if (!mission) return;
    const claimed = claimMission(emptyGamificationState(), mission, 1000);
    const claimedAgain = claimMission(claimed, mission, 2000);
    expect(totalXp(claimedAgain)).toBe(mission.rewardXp);
  });
});

describe("auth validation", () => {
  it("validates email and password before any network call", () => {
    expect(validateCredentials("bad-email", "password123")).toContain("メール");
    expect(validateCredentials("a@example.com", "short")).toContain("8文字");
    expect(validateCredentials("a@example.com", "password123")).toBeNull();
  });
});

import {
  buildCsv,
  buildReport,
  expandTasks,
  nextPomodoro,
  periodStats,
  planVsActual,
  searchQuestions,
  unitProgress,
  weakUnits
} from "../src/lib";
import { emptyExtras } from "../src/services/storage";
import type { StudyTask } from "../src/types";

describe("phase 4 schedule and analysis", () => {
  const task: StudyTask = {
    id: "t1",
    title: "数学30分",
    subject: "math",
    date: "2026-12-01",
    done: false,
    createdAt: 1,
    kind: "study",
    repeat: "weekly",
    plannedMinutes: 30,
    doneDates: ["2026-12-01"]
  };

  it("expands recurring tasks with per-occurrence completion", () => {
    const occurrences = expandTasks([task], "2026-12-01", "2026-12-31");
    expect(occurrences.map((item) => item.date)).toEqual([
      "2026-12-01",
      "2026-12-08",
      "2026-12-15",
      "2026-12-22",
      "2026-12-29"
    ]);
    expect(occurrences[0].done).toBe(true);
    expect(occurrences[1].done).toBe(false);
  });

  it("compares plan and actual", () => {
    const state = emptyStudyState();
    state.days["2026-12-01"] = { solved: 5, correct: 4, studySeconds: 1800 };
    const plan = planVsActual([task], state, "2026-12-01", "2026-12-07");
    expect(plan.plannedCount).toBe(1);
    expect(plan.doneCount).toBe(1);
    expect(plan.plannedMinutes).toBe(30);
    expect(plan.actualMinutes).toBe(30);
    expect(plan.timeRate).toBe(100);
  });

  it("computes period stats, unit progress and weak units", () => {
    const state = emptyStudyState();
    const today = new Date();
    const key = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, "0")}-${String(
      today.getDate()
    ).padStart(2, "0")}`;
    state.days[key] = { solved: 10, correct: 8, studySeconds: 3600 };
    expect(periodStats(state, 7)).toMatchObject({ solved: 10, correct: 8, accuracy: 80 });
    const mathQuestions = questions.filter((question) => question.subject === "math").slice(0, 2);
    for (const question of mathQuestions) {
      state.answers[question.id] = {
        attempts: 2,
        correct: 0,
        level: 0,
        lastWrong: true,
        dueAt: null,
        lastAnsweredAt: null
      };
    }
    expect(unitProgress(state).some((item) => item.subject === "math" && item.attempts > 0)).toBe(true);
    expect(weakUnits(state)[0]?.accuracy).toBe(0);
  });

  it("builds reports and CSV with local records", () => {
    const state = emptyStudyState();
    const extras = emptyExtras();
    extras.scoreRecords.push({
      id: "s1",
      kind: "mock",
      title: "第1回模試",
      date: "2026-12-20",
      subject: "all",
      score: 320,
      maxScore: 500,
      deviation: 55,
      judgment: "B判定"
    });
    expect(buildReport("週間", state, extras, [task], 7)).toContain("週間レポート");
    const csv = buildCsv(state, extras, [task]);
    expect(csv).toContain("模試");
    expect(csv).toContain("第1回模試");
    expect(csv.charCodeAt(0)).toBe(0xfeff);
  });

  it("searches questions and filters by estimated difficulty", () => {
    expect(searchQuestions({ query: "因数分解" }).length).toBeGreaterThan(0);
    const hard = searchQuestions({ difficulty: "hard" });
    expect(hard.every((question) => question.difficulty === "hard")).toBe(true);
    const difficulties = new Set(questions.map((question) => question.difficulty));
    expect(difficulties.size).toBeGreaterThan(1);
  });

  it("cycles pomodoro focus, break and long break", () => {
    expect(nextPomodoro("focus", 0, 4)).toEqual({ phase: "break", completedFocus: 1 });
    expect(nextPomodoro("focus", 3, 4)).toEqual({ phase: "longBreak", completedFocus: 4 });
    expect(nextPomodoro("break", 1, 4)).toEqual({ phase: "focus", completedFocus: 1 });
  });

  it("accepts answer notation variants", () => {
    expect(isShortAnswerCorrect("ケンチョ", "けんちょ")).toBe(true);
    expect(isShortAnswerCorrect("0.5", "1/2")).toBe(true);
    expect(isShortAnswerCorrect("５個", "5")).toBe(true);
    expect(isShortAnswerCorrect("apples", "apple")).toBe(true);
    expect(isShortAnswerCorrect("0.6", "1/2")).toBe(false);
  });
});

import {
  buildMockExam,
  examConsultResult,
  explainQuestion,
  generateTutorQuestions,
  growthHistory,
  learningAnalysis,
  personalRecords,
  recommendedQuestions,
  reviewWriting,
  studyPlanResult,
  suggestedDifficulty,
  summarizeText,
  tutorModes,
  tutorStats,
  writingResult
} from "../src/lib";

describe("phase 5 free local tutor expansion", () => {
  it("organizes ten tutor modes", () => {
    expect(tutorModes.map((mode) => mode.label)).toEqual([
      "通常質問",
      "解説先生",
      "ヒント先生",
      "問題作成",
      "添削支援",
      "弱点分析",
      "学習計画",
      "模擬試験",
      "要約先生",
      "受験相談"
    ]);
  });

  it("explains math by steps and english by grammar structure", () => {
    const math = questions.find((question) => question.subject === "math")!;
    const english = questions.find((question) => question.subject === "english")!;
    expect(explainQuestion(math).sections.map((section) => section.heading)).toContain("手順");
    expect(explainQuestion(english).sections.map((section) => section.heading)).toContain("文法・構造");
  });

  it("generates specified template questions with answers and explanations", () => {
    const generated = generateTutorQuestions({
      subject: "math",
      unit: "因数分解",
      difficulty: "hard",
      format: "choice",
      count: 5,
      seed: 42
    });
    expect(generated).toHaveLength(5);
    for (const question of generated) {
      expect(question.source).toBe("template");
      expect(question.difficulty).toBe("hard");
      expect(question.choices).toContain(question.correctAnswer);
      expect(question.explanation.length).toBeGreaterThan(0);
    }
    const essay = generateTutorQuestions({
      subject: "social",
      unit: "公民",
      difficulty: "standard",
      format: "essay",
      count: 1,
      seed: 7
    })[0];
    expect(essay.explanation).toContain("自己採点基準");
  });

  it("reviews writing with deterministic checks, not generated correction", () => {
    const review = reviewWriting("i think studying is important because it helps my future", "english", [
      "because",
      "example"
    ]);
    expect(review.keywordsFound).toContain("because");
    expect(review.keywordsMissing).toContain("example");
    expect(review.checks.some((check) => !check.passed)).toBe(true);
    expect(writingResult("結論は重要である。なぜなら将来に役立つからである。", "japanese", []).title).toContain(
      "生成AI添削ではありません"
    );
  });

  it("summarizes by extraction and builds a note draft locally", () => {
    const summary = summarizeText(
      "因数分解は共通因数を出すことが重要である。因数分解では和と積に合う2数を探す。最後に展開して確かめることが重要である。"
    );
    expect(summary.summary.length).toBeGreaterThan(0);
    expect(summary.keywords.join(" ")).toContain("因数分解");
    expect(summary.noteBody).toContain("## 要約");
  });

  it("analyzes understanding, recommendations, difficulty and mistakes from records", () => {
    const state = emptyStudyState();
    const math = questions.filter((question) => question.subject === "math").slice(0, 4);
    for (const question of math) {
      state.answers[question.id] = {
        attempts: 2,
        correct: 0,
        level: 0,
        lastWrong: true,
        dueAt: Date.now() - 1000,
        lastAnsweredAt: Date.now()
      };
    }
    state.days["2026-12-26"] = { solved: 8, correct: 0, studySeconds: 1800 };
    const analysis = learningAnalysis(state, emptyExtras());
    expect(analysis.sections.map((section) => section.heading)).toEqual(
      expect.arrayContaining(["理解度", "間違い原因の候補", "おすすめと難易度", "学習レポート"])
    );
    expect(recommendedQuestions(state, questions, 4).map((q) => q.id)).toEqual(
      expect.arrayContaining(math.map((q) => q.id))
    );
    expect(suggestedDifficulty(state).difficulty).toBe("easy");
    expect(studyPlanResult(state, 3, 20).sections[0].lines).toHaveLength(3);
  });

  it("builds a mock exam with weak ratio and subject allocation", () => {
    const state = emptyStudyState();
    const plan = buildMockExam(state, {
      count: 20,
      minutes: 30,
      weakRatio: 50,
      subject: "all",
      seed: 123
    });
    expect(plan.questions).toHaveLength(20);
    expect(new Set(plan.questions.map((question) => question.id)).size).toBe(20);
    expect(plan.allocation.reduce((sum, item) => sum + item.count, 0)).toBe(20);
    expect(plan.result.body.join(" ")).toContain("弱点・復習優先は10問");
  });

  it("keeps tutor feedback, history stats and exam consultation honest", () => {
    const stats = tutorStats([
      { id: "1", mode: "question", title: "a", inputPreview: "", createdAt: 1, rating: 1 },
      { id: "2", mode: "summary", title: "b", inputPreview: "", createdAt: 2, rating: -1, error: "x" }
    ]);
    expect(stats).toMatchObject({ total: 2, helpful: 1, notHelpful: 1, errors: 1 });
    const result = examConsultResult(emptyStudyState(), {
      displayName: "",
      grade: "中学3年生",
      targetSchool: "",
      goal: "毎日10問",
      examDate: ""
    });
    expect(result.body.join(" ")).toContain("合否や到達度は推測しません");
  });
});

describe("phase 6 motivation leftovers", () => {
  it("builds monthly missions from the last 30 days", () => {
    const state = emptyStudyState();
    const today = new Date();
    const key = `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, "0")}-${String(
      today.getDate()
    ).padStart(2, "0")}`;
    state.days[key] = { solved: 200, correct: 150, studySeconds: 3600 };
    const monthly = buildMissions(state, emptyGamificationState()).filter(
      (mission) => mission.period === "monthly"
    );
    expect(monthly).toHaveLength(3);
    expect(monthly.find((mission) => mission.id === "monthly-solve")?.complete).toBe(true);
  });

  it("computes personal records and growth history", () => {
    const state = emptyStudyState();
    state.days["2026-12-24"] = { solved: 10, correct: 8, studySeconds: 1800 };
    state.days["2026-12-25"] = { solved: 12, correct: 12, studySeconds: 2400 };
    const gamification = awardXp(emptyGamificationState(), "event", "answer", 50, Date.now());
    const extras = emptyExtras();
    extras.mockHistory.push({
      id: "m1",
      takenAt: Date.now(),
      total: 20,
      correct: 16,
      secondsUsed: 600,
      subject: "all"
    });
    const records = personalRecords(state, gamification, extras);
    expect(records.maxSolved.value).toBe(12);
    expect(records.longestStreak).toBe(2);
    expect(records.bestMock).toBe(80);
    expect(growthHistory(gamification, extras).length).toBeGreaterThan(0);
  });
});
