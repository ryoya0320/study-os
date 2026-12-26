import { describe, expect, it } from "vitest";
import {
  assertClientRateLimit,
  assertSafeCommunityText,
  communityService,
  containsPersonalInfo,
  dueLocalReminders,
  toFriendlyError,
  validateImageFile,
  validateText,
  validateUuid
} from "../src/services/connected";

describe("connected service validation", () => {
  it("validates UUID and text lengths", () => {
    expect(validateUuid("123e4567-e89b-42d3-a456-426614174000")).toContain("123e");
    expect(() => validateUuid("not-an-id")).toThrow("形式");
    expect(validateText("  勉強報告  ", "投稿", 10)).toBe("勉強報告");
    expect(() => validateText("123456", "投稿", 5)).toThrow("5文字以内");
  });

  it("blocks obvious personal information in community posts", () => {
    expect(containsPersonalInfo("連絡先は test@example.com です")).toBe(true);
    expect(containsPersonalInfo("今日は数学を10問解きました")).toBe(false);
    expect(() => assertSafeCommunityText("電話: 090-1234-5678", "投稿", 100)).toThrow("個人情報");
  });

  it("rate limits client bursts", () => {
    const action = `test-${Date.now()}`;
    assertClientRateLimit(action, 2, 60_000);
    assertClientRateLimit(action, 2, 60_000);
    expect(() => assertClientRateLimit(action, 2, 60_000)).toThrow("短時間");
  });

  it("converts server errors without exposing raw policy details", () => {
    expect(toFriendlyError(new Error("RATE_LIMITED")).message).toContain("上限");
    expect(toFriendlyError(new Error("row-level security policy")).message).toContain("権限");
    expect(toFriendlyError(new Error("NOT_FOUND")).message).toContain("見つからない");
  });

  it("does not fake community success when Supabase is unconfigured", async () => {
    await expect(communityService.state()).rejects.toThrow(/接続待ち|ログイン/);
  });
});

describe("local image and reminder guards", () => {
  it("accepts only bounded image files", () => {
    expect(validateImageFile({ name: "a.png", type: "image/png", size: 1024 })).toBeNull();
    expect(validateImageFile({ name: "a.svg", type: "image/svg+xml", size: 1024 })).toContain("JPEG");
    expect(validateImageFile({ name: "a.jpg", type: "image/jpeg", size: 3 * 1024 * 1024 })).toContain("2MB");
  });

  it("returns only enabled due reminders not already shown", () => {
    const due = dueLocalReminders(
      [
        { id: "a", title: "A", body: "", dueAt: 10, enabled: true },
        { id: "b", title: "B", body: "", dueAt: 10, enabled: false },
        { id: "c", title: "C", body: "", dueAt: 100, enabled: true }
      ],
      50,
      new Set()
    );
    expect(due.map((item) => item.id)).toEqual(["a"]);
  });
});
