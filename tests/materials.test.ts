import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import {
  advancedQuestions,
  convertZeroStudyData,
  deckDefinitions,
  legacyQuestions,
  mergeStudyStates,
  pickFlashcards,
  questions,
  seedDeckCards,
  seedFlashcards
} from "../src/lib";
import { emptyStudyState } from "../src/services/storage";

describe("advanced question bank", () => {
  it("has 120 original questions across the five fields", () => {
    expect(advancedQuestions).toHaveLength(120);
    const byUnit = (prefix: string) =>
      advancedQuestions.filter((question) => question.unit.startsWith(prefix)).length;
    expect(byUnit("高校数学")).toBe(24);
    expect(byUnit("高校英語")).toBe(24);
    expect(byUnit("高校理科")).toBe(24);
    expect(byUnit("高校地理") + byUnit("高校歴史")).toBe(24);
    expect(byUnit("大学受験基礎")).toBe(24);
  });

  it("balances difficulty and validates every question", () => {
    for (const difficulty of ["easy", "standard", "hard"] as const) {
      expect(advancedQuestions.filter((question) => question.difficulty === difficulty)).toHaveLength(40);
    }
    const ids = new Set<string>();
    const prompts = new Set<string>();
    for (const question of advancedQuestions) {
      expect(ids.has(question.id)).toBe(false);
      ids.add(question.id);
      expect(prompts.has(question.prompt)).toBe(false);
      prompts.add(question.prompt);
      expect(question.choices).toHaveLength(4);
      expect(new Set(question.choices).size).toBe(4);
      expect(question.choices).toContain(question.correctAnswer);
      expect(question.explanation.length).toBeGreaterThan(4);
      expect(question.source).toBe("study-os-original");
    }
  });

  it("does not collide with legacy ids and is searchable through the full bank", () => {
    const allIds = questions.map((question) => question.id);
    expect(new Set(allIds).size).toBe(allIds.length);
    expect(legacyQuestions).toHaveLength(180);
    expect(questions.some((question) => question.unit.includes("二次関数"))).toBe(true);
  });
});

describe("study decks", () => {
  it("has three decks with 40/30/40 cards and no duplicate fronts", () => {
    expect(deckDefinitions.map((deck) => deck.id)).toEqual(["english-words", "kanji", "key-terms"]);
    expect(seedDeckCards.filter((card) => card.deckId === "english-words")).toHaveLength(40);
    expect(seedDeckCards.filter((card) => card.deckId === "kanji")).toHaveLength(30);
    expect(seedDeckCards.filter((card) => card.deckId === "key-terms")).toHaveLength(40);
    expect(new Set(seedDeckCards.map((card) => card.front)).size).toBe(seedDeckCards.length);
    for (const card of seedDeckCards) {
      expect(card.back.length).toBeGreaterThan(0);
      expect(card.explanation.length).toBeGreaterThan(0);
    }
    expect(seedDeckCards.filter((card) => card.deckId === "english-words").every((card) => card.reading)).toBe(true);
    expect(seedDeckCards.filter((card) => card.deckId === "kanji").every((card) => card.reading)).toBe(true);
  });

  it("seeds deck cards into flashcards with weak-first picking", () => {
    const cards = seedFlashcards(1000);
    const deckCards = cards.filter((card) => card.deckId);
    expect(deckCards).toHaveLength(110);
    const weak = { ...deckCards[0], status: "weak" as const, dueAt: 0 };
    const picked = pickFlashcards([weak, ...deckCards.slice(1, 30)], 5);
    expect(picked[0].id).toBe(weak.id);
  });
});

describe("zero-study migration", () => {
  const raw = JSON.stringify({
    answers: {
      "math-1": { attempts: 3, correct: 2, level: 1, lastWrong: true, due: 1000 },
      "english-2": { attempts: 1, correct: 1, level: 2, lastWrong: false, due: 9999999999999 },
      "unknown-9": { attempts: 5, correct: 5, level: 3, lastWrong: false, due: null },
      "math-2": { attempts: 0, correct: 0, level: 0, lastWrong: false, due: null }
    },
    days: {
      "2026-12-20": { solved: 10, correct: 7 },
      "2026-12-21": { solved: 5, correct: 9 },
      "bad-date": { solved: 3, correct: 3 }
    },
    createdAt: "2026-12-01T00:00:00.000Z"
  });

  it("converts aggregates without inventing individual history", () => {
    const { state, preview } = convertZeroStudyData(raw, 2000);
    expect(preview.questionCount).toBe(2);
    expect(preview.totalAttempts).toBe(4);
    expect(preview.reviewCount).toBe(1);
    expect(preview.dayCount).toBe(2);
    expect(preview.ignoredQuestionIds).toEqual(["unknown-9"]);
    expect(state.answers["math-1"]).toMatchObject({ attempts: 3, correct: 2, lastWrong: true, dueAt: 1000, lastAnsweredAt: null });
    // correct が solved を超える壊れた日別集計は丸める
    expect(state.days["2026-12-21"]).toMatchObject({ solved: 5, correct: 5, studySeconds: 0 });
  });

  it("merges without double counting", () => {
    const { state } = convertZeroStudyData(raw, 2000);
    const current = emptyStudyState();
    current.answers["math-1"] = { attempts: 5, correct: 5, level: 3, lastWrong: false, dueAt: null, lastAnsweredAt: 123 };
    current.days["2026-12-20"] = { solved: 12, correct: 9, studySeconds: 600 };
    const merged = mergeStudyStates(current, state);
    expect(merged.answers["math-1"].attempts).toBe(5);
    expect(merged.answers["english-2"].attempts).toBe(1);
    expect(merged.days["2026-12-20"]).toMatchObject({ solved: 12, correct: 9, studySeconds: 600 });
    expect(merged.days["2026-12-21"].solved).toBe(5);
  });

  it("rejects non zero-study payloads", () => {
    expect(() => convertZeroStudyData("not json")).toThrow();
    expect(() => convertZeroStudyData(JSON.stringify({ foo: 1 }))).toThrow();
  });
});

describe("pwa and accessibility static audit", () => {
  it("ships a service worker with network-first pages and versioned caches", () => {
    const sw = readFileSync("public/sw.js", "utf8");
    expect(sw).toContain("CACHE_VERSION");
    expect(sw).toContain('request.mode === "navigate"');
    expect(sw).toContain("SKIP_WAITING");
    expect(sw).toContain("caches.delete");
    const manifest = JSON.parse(readFileSync("public/manifest.json", "utf8")) as {
      icons: { sizes: string; purpose: string }[];
      display: string;
    };
    expect(manifest.display).toBe("standalone");
    expect(manifest.icons.some((icon) => icon.sizes === "192x192")).toBe(true);
    expect(manifest.icons.some((icon) => icon.sizes === "512x512" && icon.purpose === "maskable")).toBe(true);
  });

  it("keeps focus, tap target and no-horizontal-overflow rules", () => {
    const css = readFileSync("src/styles/index.css", "utf8");
    expect(css).toContain(":focus-visible");
    expect(css).toContain("overflow-x: hidden");
    expect(css).toContain("min-height: 2.75rem");
    expect(css).toContain("font-size: 16px");
    const app = readFileSync("src/App.tsx", "utf8");
    expect(app).toContain("ErrorBoundary");
    expect(app).toContain("aria-current");
  });
});
