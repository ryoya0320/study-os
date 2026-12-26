import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import {
  applySampleToStudyState,
  buildSampleBundle,
  extrasWithSample,
  extrasWithoutSample,
  mergeUniqueById,
  removeSampleFromStudyState
} from "../src/lib/improvements";
import { emptyExtras } from "../src/services/storage";
import type { StudyState } from "../src/types";

describe("Phase 1: OGP・サンプル・保存通知", () => {
  it("OGPは公開URLの絶対パスで壊れない", () => {
    const html = readFileSync("index.html", "utf8");
    expect(html).toContain('property="og:title"');
    expect(html).toContain('property="og:description"');
    expect(html).toContain('property="og:type" content="website"');
    expect(html).toContain('property="og:url" content="https://ryoya0320.github.io/study-os/"');
    expect(html).toContain('property="og:image" content="https://ryoya0320.github.io/study-os/icons/icon-512.png"');
  });

  it("サンプルは明示され、既存データを上書きせず削除で元に戻る", () => {
    const now = new Date("2026-12-26T12:00:00+09:00").getTime();
    const bundle = buildSampleBundle(now);
    expect(bundle.tasks.every((task) => task.title.includes("サンプル") && task.isSample)).toBe(true);
    expect(bundle.cards.every((card) => card.source === "sample")).toBe(true);
    expect(bundle.logs.every((log) => log.isSample)).toBe(true);

    const original: StudyState = {
      version: 1,
      answers: {},
      days: {
        "2026-12-26": { solved: 2, correct: 1, studySeconds: 600, subjectSeconds: { math: 600 } }
      }
    };
    const withSample = applySampleToStudyState(original, bundle.state);
    expect(withSample.days["2026-12-26"].solved).toBe(7);
    expect(removeSampleFromStudyState(withSample, bundle.state)).toEqual(original);

    const existingTask = { ...bundle.tasks[0], title: "自分の予定" };
    expect(mergeUniqueById([existingTask], bundle.tasks)[0].title).toBe("自分の予定");

    const extras = extrasWithSample(emptyExtras(), bundle);
    expect(extras.sampleData?.logIds).toHaveLength(2);
    expect(extrasWithoutSample(extras).studyLogs).toHaveLength(0);
  });

  it("保存失敗は下部トーストで通知し、旧バナーと重複しない", () => {
    const app = readFileSync("src/App.tsx", "utf8");
    expect(app).toContain('role="alert"');
    expect(app).toContain("バックアップへ");
    expect(app).toContain("bottom-24");
    expect(app.match(/storageProblem \?/g)).toHaveLength(1);
  });
});

import {
  dueReviewCount,
  milestonePace,
  migrateFlashcard,
  nextSrsSchedule,
  rateFlashcard,
  summarizeStudyLogs
} from "../src/lib/improvements";
import { parseBackupData } from "../src/services/storage";

describe("Phase 2: バックアップ・SRS・ログ・逆算", () => {
  const base = {
    study: { version: 1, answers: {}, days: {} },
    profile: { displayName: "", grade: "中学3年生", targetSchool: "", goal: "", examDate: "" },
    tasks: []
  };

  it("v2と旧形式を移行し、不正JSON・未知version・型不正を拒否する", () => {
    expect(parseBackupData(JSON.stringify({ app: "study-os", version: 2, data: base })).tasks).toEqual([]);
    const legacy = parseBackupData(JSON.stringify({ ...base, extras: { version: 1 } }));
    expect(legacy.extras?.version).toBe(2);
    expect(legacy.extras?.studyLogs).toEqual([]);
    expect(() => parseBackupData("{壊れている")).toThrow("既存データは変更していません");
    expect(() => parseBackupData(JSON.stringify({ version: 99, data: base }))).toThrow("未対応");
    expect(() => parseBackupData(JSON.stringify({ ...base, tasks: [{ id: 1 }] }))).toThrow("型の誤り");
  });

  it("again/hard/good/easyでnextReviewAtが変わり旧カードを移行する", () => {
    const now = 1_700_000_000_000;
    expect(nextSrsSchedule("again", 3, now).nextReviewAt).toBe(now + 10 * 60 * 1000);
    expect(nextSrsSchedule("hard", 1, now).nextReviewAt).toBeGreaterThan(now);
    expect(nextSrsSchedule("easy", 1, now).nextReviewAt).toBeGreaterThan(
      nextSrsSchedule("good", 1, now).nextReviewAt
    );
    const bundle = buildSampleBundle(now);
    const rated = rateFlashcard(bundle.cards[0], "easy", now);
    expect(rated.lastRating).toBe("easy");
    expect(rated.nextReviewAt).toBe(rated.dueAt);
    expect(migrateFlashcard({ ...bundle.cards[0], nextReviewAt: undefined }).nextReviewAt).toBe(now);
    expect(dueReviewCount({ version: 1, answers: {}, days: {} }, bundle.cards, now).total).toBe(2);
  });

  it("タイマーログを日別・科目別に集計し、逆算ペースと遅延を出す", () => {
    const summary = summarizeStudyLogs([
      { id: "a", subjectId: "math", taskId: "t1", durationSec: 1500, completedAt: new Date("2026-12-26T10:00:00+09:00").getTime(), source: "pomodoro" },
      { id: "b", subjectId: "math", durationSec: 600, completedAt: new Date("2026-12-26T11:00:00+09:00").getTime(), source: "timer" }
    ]);
    expect(summary.totalSec).toBe(2100);
    expect(summary.bySubject.math).toBe(2100);
    expect(milestonePace("2027-01-09", 600, "2026-12-26")).toMatchObject({
      daysLeft: 14,
      requiredMinutesPerDay: 40,
      overdue: false
    });
    expect(milestonePace("2026-12-20", 0, "2026-12-26")?.overdue).toBe(true);
  });
});

import { shouldHandleShortcut, upsertWeeklyReview, weekStartKey } from "../src/lib/improvements";

describe("Phase 3: ショートカット・モバイル・週次レビュー", () => {
  it("修飾キーやリピートではショートカットを誤爆させない", () => {
    const base = { defaultPrevented: false, repeat: false, metaKey: false, ctrlKey: false, altKey: false, target: null };
    expect(shouldHandleShortcut(base as KeyboardEvent)).toBe(true);
    expect(shouldHandleShortcut({ ...base, ctrlKey: true } as KeyboardEvent)).toBe(false);
    expect(shouldHandleShortcut({ ...base, repeat: true } as KeyboardEvent)).toBe(false);
    const app = readFileSync("src/App.tsx", "utf8");
    expect(app).toContain("キーボードショートカット");
    expect(app).toContain('key === "n"');
    expect(app).toContain('key === "t"');
  });

  it("390px向けに復習評価とタイマー操作のタップ領域を確保する", () => {
    const cards = readFileSync("src/components/learning/extra.tsx", "utf8");
    const schedule = readFileSync("src/pages/Schedule.tsx", "utf8");
    const css = readFileSync("src/styles/index.css", "utf8");
    expect(cards).toContain("grid-cols-2");
    expect(cards).toContain("sticky bottom-24");
    expect(cards).toContain("min-h-12");
    expect(schedule).toContain("grid grid-cols-2 gap-2");
    expect(css).toContain("overflow-x: hidden");
    expect(css).toContain("min-height: 2.75rem");
  });

  it("週次レビューは同じ週を更新し履歴を保持する", () => {
    expect(weekStartKey(new Date("2026-12-26T12:00:00+09:00"))).toBe("2026-12-21");
    const first = upsertWeeklyReview([], {
      weekStart: "2026-12-21",
      achievements: "数学30問",
      blockers: "長文",
      focusSubject: "english"
    }, 1000);
    const updated = upsertWeeklyReview(first, {
      weekStart: "2026-12-21",
      achievements: "数学40問",
      blockers: "長文",
      focusSubject: "math"
    }, 2000);
    expect(updated).toHaveLength(1);
    expect(updated[0]).toMatchObject({ achievements: "数学40問", focusSubject: "math", createdAt: 1000, updatedAt: 2000 });
  });
});

import { answerWithLocalTutor } from "../src/lib/localTutor";

describe("AI先生の高校相談", () => {
  it("熊谷商業以外の高校名でも学校の種類に合わせて答える", () => {
    const industrial = answerWithLocalTutor("熊谷工業高校に行こうと思うんだけどどう？");
    expect(industrial.title).toContain("熊谷工業高校");
    expect(industrial.body.join(" ")).toContain("工業系");
    expect(industrial.body.join(" ")).toContain("公式ページ");

    const general = answerWithLocalTutor("深谷第一高校を志望してるけど向いてる？");
    expect(general.title).toContain("深谷第一高校");
    expect(general.body.join(" ")).toContain("学校名だけでは断定できません");
  });
});
