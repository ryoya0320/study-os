import type { Difficulty, LegacyQuestionBank, Question, SubjectId } from "../types";
import { advancedQuestions } from "./advancedQuestionBank";
import { legacyQuestionBank } from "./legacyQuestionBank";

/** 教材側に難易度がないため、問題文・選択肢の長さと単元名から推定する。画面では「推定」と明示する。 */
export function estimateDifficulty(question: Pick<Question, "prompt" | "choices" | "unit">): Difficulty {
  const hardUnits = ["三平方", "三角比", "二次方程式", "関数", "古文", "公民", "運動とエネルギー"];
  let score = question.prompt.length + question.choices.join("").length / 2;
  if (hardUnits.some((unit) => question.unit.includes(unit))) score += 45;
  if (/なぜ|理由|説明|すべて|正しいもの|誤っている/.test(question.prompt)) score += 25;
  if (score >= 150) return "hard";
  if (score <= 72) return "easy";
  return "standard";
}

/**
 * ゼロ勉のタプル形式を、Study OS / Supabase へ移行しやすいオブジェクト形式へ変換します。
 * 将来 questions テーブルから取得する場合も、この Question 型へ寄せてください。
 */
export function adaptLegacyQuestionBank(bank: LegacyQuestionBank): Question[] {
  return (Object.entries(bank) as [SubjectId, LegacyQuestionBank[SubjectId]][]).flatMap(
    ([subject, rows]) =>
      rows.map(([unit, prompt, correct, wrong1, wrong2, wrong3, explanation], index) => ({
        id: `${subject}-${index + 1}`,
        subject,
        unit,
        prompt,
        choices: [correct, wrong1, wrong2, wrong3],
        correctAnswer: correct,
        explanation,
        difficulty: estimateDifficulty({ unit, prompt, choices: [correct, wrong1, wrong2, wrong3] }),
        source: "zero-study-v1" as const
      }))
  );
}

export const legacyQuestions: Question[] = adaptLegacyQuestionBank(legacyQuestionBank);

/** 全教材: ゼロ勉180問 + Study OSオリジナル120問（高校・大学受験基礎） */
export const questions: Question[] = [...legacyQuestions, ...advancedQuestions];

export const questionById = new Map(questions.map((question) => [question.id, question]));
