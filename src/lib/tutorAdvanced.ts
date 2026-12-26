import type {
  Difficulty,
  GamificationState,
  LocalExtras,
  ProfileState,
  Question,
  StudyState,
  SubjectId,
  TutorHistoryEntry
} from "../types";
import { percent } from "../utils";
import { answerWithLocalTutor, hintForQuestion, type TutorResult } from "./localTutor";
import { periodStats, strongUnits, unitProgress, weakUnits } from "./planning";
import {
  calculateStreak,
  masteredCount,
  reviewQuestions,
  subjectProgress,
  totalAttempts,
  totalCorrect
} from "./progress";
import { questions } from "./questionAdapter";
import { subjectById, subjects } from "./subjects";

export type TutorModeId =
  | "question"
  | "explain"
  | "hint"
  | "generate"
  | "writing"
  | "weakness"
  | "plan"
  | "mock"
  | "summary"
  | "exam";

export const tutorModes: { id: TutorModeId; label: string; description: string }[] = [
  { id: "question", label: "通常質問", description: "単元ガイドと関連問題を端末内で検索" },
  { id: "explain", label: "解説先生", description: "教材データから段階解説を作成" },
  { id: "hint", label: "ヒント先生", description: "答えを出さずに考え方を提示" },
  { id: "generate", label: "問題作成", description: "教科・単元・難易度・形式を指定" },
  { id: "writing", label: "添削支援", description: "採点基準と決定的チェックで自己採点" },
  { id: "weakness", label: "弱点分析", description: "理解度・原因・おすすめを算出" },
  { id: "plan", label: "学習計画", description: "記録と目標から計画を作成" },
  { id: "mock", label: "模擬試験", description: "弱点配分と時間を指定して作成" },
  { id: "summary", label: "要約先生", description: "抽出要約とノート化" },
  { id: "exam", label: "受験相談", description: "志望・日程・記録から相談材料を整理" }
];

export interface TutorSection {
  heading: string;
  lines: string[];
}

export interface AdvancedTutorResult extends TutorResult {
  sections: TutorSection[];
  unsupported?: boolean;
}

function sectionResult(
  title: string,
  sections: TutorSection[],
  relatedQuestions: Question[] = [],
  unsupported = false
): AdvancedTutorResult {
  return {
    title,
    sections,
    body: sections.flatMap((section) => [`【${section.heading}】`, ...section.lines]),
    relatedQuestions,
    unsupported
  };
}

export function unitsForSubject(subject: SubjectId): string[] {
  return Array.from(
    new Set(questions.filter((question) => question.subject === subject).map((question) => question.unit))
  );
}

export function explainQuestion(question: Question): AdvancedTutorResult {
  const common: TutorSection[] = [
    {
      heading: "まず確認すること",
      lines: [
        `${subjectById[question.subject].name}・${question.unit}の問題です。`,
        `問われているのは「${question.prompt}」です。条件と選択肢を分けて読みましょう。`
      ]
    }
  ];
  if (question.subject === "math") {
    common.push({
      heading: "手順",
      lines: [
        "1. 使う公式・形を決める。",
        "2. 数値や式を代入し、符号と計算順序を確認する。",
        `3. 結果が「${question.correctAnswer}」になるか、逆算・展開・代入で確かめる。`
      ]
    });
  } else if (question.subject === "english") {
    common.push({
      heading: "文法・構造",
      lines: [
        "主語と動詞、時制、修飾する語句の順に分けます。",
        "空欄や下線の前後だけでなく、文全体の意味が通るか確認します。",
        `正解「${question.correctAnswer}」を入れて、主語と動詞の一致・語順を読み直しましょう。`
      ]
    });
  } else {
    common.push({
      heading: "根拠の分け方",
      lines: [
        question.subject === "japanese"
          ? "本文中の言葉、主語、接続語、表現技法のどれが根拠か分けます。"
          : question.subject === "science"
            ? "物質・量・単位・変化の前後を分け、原因と結果を結びつけます。"
            : "年代・場所・制度・担当機関を分け、原因と結果を結びつけます。",
        "選択肢ごとに、教材の説明と一致する部分と違う部分へ印を付けます。"
      ]
    });
  }
  common.push({
    heading: "教材データによる解説",
    lines: [`正解：${question.correctAnswer}`, question.explanation]
  });
  common.push({
    heading: "次に解くとき",
    lines: [hintForQuestion(question).body[0], "間違えた場合は、知識不足・読み違い・計算/表記ミスのどれかもメモしましょう。"]
  });
  return sectionResult(`${subjectById[question.subject].name}・${question.unit}の段階解説`, common, [question]);
}

export function explainTopic(input: string): AdvancedTutorResult {
  const base = answerWithLocalTutor(input);
  const related = base.relatedQuestions[0];
  if (related && !base.title.includes("対応していません")) {
    const explained = explainQuestion(related);
    return {
      ...explained,
      title: base.title,
      sections: [
        { heading: "単元ガイド", lines: base.body },
        ...explained.sections
      ],
      body: [`【単元ガイド】`, ...base.body, ...explained.body],
      relatedQuestions: base.relatedQuestions
    };
  }
  return sectionResult(base.title, [{ heading: "対応範囲", lines: base.body }], [], true);
}

export type GeneratedFormat = NonNullable<Question["format"]>;

export const generatedFormatLabels: Record<GeneratedFormat, string> = {
  choice: "四択",
  short: "一問一答",
  truefalse: "正誤",
  cloze: "穴埋め",
  ordering: "並べ替え",
  essay: "記述（自己採点）"
};

function seededRandom(seed: number) {
  let value = Math.abs(Math.floor(seed)) || 1;
  return () => {
    value = (value * 1103515245 + 12345) % 2147483648;
    return value / 2147483648;
  };
}

function seededShuffle<T>(items: T[], random: () => number): T[] {
  const copy = [...items];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

function mathTemplate(
  unit: string,
  difficulty: Difficulty,
  index: number,
  random: () => number
): { prompt: string; correct: string; wrong: string[]; explanation: string } | null {
  const range = difficulty === "easy" ? 6 : difficulty === "standard" ? 10 : 15;
  const a = 2 + Math.floor(random() * range);
  const b = 2 + Math.floor(random() * range);
  if (unit.includes("因数分解")) {
    const correct = `(x + ${a})(x + ${b})`;
    return {
      prompt: `x² + ${a + b}x + ${a * b} を因数分解すると？`,
      correct,
      wrong: [`(x - ${a})(x - ${b})`, `(x + ${a + 1})(x + ${b})`, `(x + ${a * b})(x + 1)`],
      explanation: `和が${a + b}、積が${a * b}になる2数は${a}と${b}です。`
    };
  }
  if (unit.includes("二次方程式")) {
    return {
      prompt: `二次方程式 (x - ${a})(x - ${b}) = 0 の解は？`,
      correct: `x = ${a}, ${b}`,
      wrong: [`x = -${a}, -${b}`, `x = ${a + b}`, `x = ${a * b}`],
      explanation: `積が0になるのは、どちらかの因数が0のときです。x-${a}=0またはx-${b}=0を解きます。`
    };
  }
  if (unit.includes("式の計算") || unit.includes("平方根") || index % 3 === 0) {
    const correctValue = a * a + b;
    return {
      prompt: `${a}² + ${b} の値は？`,
      correct: String(correctValue),
      wrong: [String(a * 2 + b), String(correctValue + a), String(Math.max(0, correctValue - b))],
      explanation: `${a}²=${a * a}なので、${a * a}+${b}=${correctValue}です。`
    };
  }
  return null;
}

export function generateTutorQuestions(options: {
  subject: SubjectId;
  unit: string;
  difficulty: Difficulty;
  format: GeneratedFormat;
  count: number;
  seed?: number;
}): Question[] {
  const seed = options.seed ?? Date.now();
  const random = seededRandom(seed);
  const count = Math.max(1, Math.min(20, Math.floor(options.count)));
  const pool = questions.filter(
    (question) =>
      question.subject === options.subject &&
      (!options.unit || question.unit === options.unit)
  );
  const fallbackPool = pool.length ? pool : questions.filter((question) => question.subject === options.subject);
  const ordered = seededShuffle(fallbackPool, random);
  const result: Question[] = [];

  for (let index = 0; index < count; index += 1) {
    const base = ordered[index % ordered.length];
    const math = options.subject === "math" ? mathTemplate(options.unit || base.unit, options.difficulty, index, random) : null;
    let prompt = math?.prompt ?? base.prompt;
    let correct = math?.correct ?? base.correctAnswer;
    let wrong = math?.wrong ?? base.choices.filter((choice) => choice !== base.correctAnswer);
    let explanation = math?.explanation ?? base.explanation;
    let choices = seededShuffle([correct, ...wrong.slice(0, 3)], random);

    if (!math && options.difficulty !== base.difficulty) {
      explanation = `${explanation}（指定難易度「${options.difficulty}」の練習として、根拠を言葉で説明してから答えましょう。）`;
    }
    if (options.format === "short") {
      prompt = `${prompt}\n選択肢を見ずに答えを書こう。`;
      choices = [correct, ...wrong.slice(0, 3)];
    } else if (options.format === "truefalse") {
      const showCorrect = random() < 0.5;
      const candidate = showCorrect ? correct : wrong[0] ?? correct;
      prompt = `次の文は正しい？\n「${prompt}」の答えは「${candidate}」である。`;
      choices = ["正しい", "誤り"];
      explanation = `${showCorrect ? "正しい" : "誤り"}。本来の答えは「${correct}」です。${explanation}`;
      correct = showCorrect ? "正しい" : "誤り";
    } else if (options.format === "cloze") {
      prompt = explanation.includes(correct)
        ? explanation.replace(correct, "＿＿＿＿")
        : `${prompt}\n答えは「＿＿＿＿」である。`;
    } else if (options.format === "ordering") {
      const tokens = correct.split(/\s+/).filter(Boolean);
      const usable = tokens.length >= 3 ? tokens : Array.from(correct.replace(/\s/g, ""));
      prompt = `${prompt}\n正しい答えになる順番を考えよう（候補：${seededShuffle(usable, random).join(" / ")}）。`;
      choices = [correct, ...wrong.slice(0, 3)];
    } else if (options.format === "essay") {
      prompt = `${prompt}\n結論と根拠を自分の言葉で説明しよう。`;
      explanation = `自己採点基準：結論「${correct}」に触れる／根拠を1つ以上書く／次の要点と矛盾しない。${explanation}`;
      choices = [correct, ...wrong.slice(0, 3)];
    }

    result.push({
      id: `template-${seed}-${index}-${options.subject}`,
      subject: options.subject,
      unit: options.unit || base.unit,
      prompt,
      choices: Array.from(new Set(choices)).slice(0, 4),
      correctAnswer: correct,
      explanation,
      difficulty: options.difficulty,
      source: "template",
      format: options.format
    });
  }
  return result;
}

export interface WritingReview {
  scoreHint: number;
  maxScore: number;
  checks: { label: string; passed: boolean; advice: string }[];
  keywordsFound: string[];
  keywordsMissing: string[];
}

export function reviewWriting(
  text: string,
  kind: "japanese" | "english",
  keywords: string[]
): WritingReview {
  const trimmed = text.trim();
  const checks: WritingReview["checks"] = [];
  const add = (label: string, passed: boolean, advice: string) => checks.push({ label, passed, advice });

  if (kind === "english") {
    const sentences = trimmed.split(/[.!?]+/).map((item) => item.trim()).filter(Boolean);
    const words = trimmed.match(/[A-Za-z']+/g) ?? [];
    add("文末のピリオド等", /[.!?]$/.test(trimmed), "各文の最後に . ! ? のいずれかを付けましょう。");
    add("文頭の大文字", sentences.every((sentence) => /^[A-Z]/.test(sentence)), "文の最初の文字は大文字にします。");
    add("主語と動詞の候補", /\b(I|you|he|she|it|we|they|this|that)\b/i.test(trimmed) && /\b(am|is|are|was|were|have|has|do|does|can|will|like|think|want|go|study|play)\b/i.test(trimmed), "主語と動詞がそろっているか確認しましょう。");
    add("単語数", words.length >= 20, `現在${words.length}語です。目安として20語以上で理由や具体例を足しましょう。`);
    add("接続表現", /\b(because|so|but|and|first|second|finally|for example)\b/i.test(trimmed), "because / for example などで理由や例をつなぎましょう。");
    add("I の大文字", !/(^|\s)i(\s|$)/.test(trimmed), "一人称の I は常に大文字です。");
    add("二重スペース・記号前スペース", !/\s{2,}|[.!?,]/.test(trimmed.replace(/[.!?,]/g, (m, offset) => (trimmed[offset - 1] === " " ? " " : ""))) && !/\s[.!?,]/.test(trimmed), "ピリオドやカンマの前にスペースを入れません。");
  } else {
    const sentences = trimmed.split(/[。！？]+/).map((item) => item.trim()).filter(Boolean);
    add("結論の明示", /(思う|考える|である|だ|です|結論)/.test(trimmed), "最初か最後に結論を一文で書きましょう。");
    add("理由・根拠", /(なぜなら|理由|ため|ので|から|例えば|たとえば)/.test(trimmed), "理由や具体例を1つ以上入れましょう。");
    add("文の数", sentences.length >= 2, `現在${sentences.length}文です。結論と理由を分けて2文以上にしましょう。`);
    add("文字数", Array.from(trimmed).length >= 60, `現在${Array.from(trimmed).length}字です。目安60字以上で根拠を補いましょう。`);
    add("文末表現の統一", !(trimmed.includes("です") && /(である|だ。)/.test(trimmed)), "です・ます調と、だ・である調を混ぜないようにしましょう。");
    add("句読点", /[、。]/.test(trimmed), "読みやすい位置に句読点を入れましょう。");
  }

  const normalized = trimmed.toLowerCase();
  const keywordsFound = keywords.filter((keyword) => keyword && normalized.includes(keyword.toLowerCase()));
  const keywordsMissing = keywords.filter((keyword) => keyword && !normalized.includes(keyword.toLowerCase()));
  if (keywords.length) {
    add("指定キーワード", keywordsMissing.length === 0, keywordsMissing.length ? `未使用：${keywordsMissing.join("、")}` : "指定キーワードをすべて使えています。");
  }
  const passed = checks.filter((check) => check.passed).length;
  return {
    scoreHint: passed,
    maxScore: checks.length,
    checks,
    keywordsFound,
    keywordsMissing
  };
}

export function writingResult(
  text: string,
  kind: "japanese" | "english",
  keywords: string[]
): AdvancedTutorResult {
  if (!text.trim()) {
    return sectionResult("添削支援には文章が必要です", [
      { heading: "入力してください", lines: ["記述・英作文を入力すると、採点基準と決定的ルールで確認します。"] }
    ], [], true);
  }
  const review = reviewWriting(text, kind, keywords);
  return sectionResult("決定的ルールによる添削支援（生成AI添削ではありません）", [
    {
      heading: "自己採点の目安",
      lines: [
        `チェック項目 ${review.scoreHint}/${review.maxScore} を満たしています。これは合否や正式な点数ではなく、見直し用の目安です。`,
        review.keywordsMissing.length
          ? `不足キーワード：${review.keywordsMissing.join("、")}`
          : "指定キーワードの不足はありません。"
      ]
    },
    {
      heading: "チェック結果",
      lines: review.checks.map((check) => `${check.passed ? "✓" : "△"} ${check.label}：${check.advice}`)
    },
    {
      heading: "改善チェックリスト",
      lines: [
        "結論が一文で分かるか",
        "理由・具体例が結論を支えているか",
        kind === "english" ? "主語・動詞・時制・単数複数が合っているか" : "主語と述語が対応し、文末表現がそろっているか",
        "書き直した文を音読して、不自然なつながりがないか"
      ]
    }
  ]);
}

function splitSentences(text: string): string[] {
  return text
    .replace(/\r/g, "")
    .split(/(?<=[。！？.!?])\s+|\n+/)
    .map((sentence) => sentence.trim())
    .filter((sentence) => sentence.length >= 8);
}

export interface SummaryResult {
  title: string;
  summary: string[];
  keywords: string[];
  bullets: string[];
  noteBody: string;
}

export function summarizeText(text: string, maxSentences = 3): SummaryResult {
  const sentences = splitSentences(text);
  const words = text.match(/[A-Za-z]{3,}|[一-龠々]{2,}|[ァ-ヶー]{3,}/g) ?? [];
  const stop = new Set(["こと", "もの", "ため", "これ", "それ", "あれ", "する", "ある", "いる", "なる", "the", "and", "for"]);
  const counts = new Map<string, number>();
  for (const word of words) {
    const key = word.toLowerCase();
    if (!stop.has(key)) counts.set(key, (counts.get(key) ?? 0) + 1);
  }
  const keywords = [...counts.entries()]
    .sort((a, b) => b[1] - a[1] || b[0].length - a[0].length)
    .slice(0, 8)
    .map(([word]) => word);
  const scored = sentences.map((sentence, index) => ({
    sentence,
    index,
    score:
      keywords.reduce((sum, keyword) => sum + (sentence.toLowerCase().includes(keyword) ? 2 : 0), 0) +
      (index === 0 ? 2 : 0) +
      (/(重要|結論|つまり|なぜなら|理由|結果)/.test(sentence) ? 2 : 0) -
      Math.max(0, sentence.length - 120) / 80
  }));
  const summary = scored
    .sort((a, b) => b.score - a.score)
    .slice(0, Math.max(1, maxSentences))
    .sort((a, b) => a.index - b.index)
    .map((item) => item.sentence);
  const title = keywords.length ? `${keywords.slice(0, 3).join("・")}の要約` : "入力文の要約";
  const bullets = summary.map((sentence) => `・${sentence}`);
  return {
    title,
    summary,
    keywords,
    bullets,
    noteBody: `# ${title}\n\n## 要約\n${bullets.join("\n")}\n\n## 重要語\n${keywords.join("、") || "抽出できませんでした"}\n\n## 元の文章\n${text.trim()}`
  };
}

export function recommendedQuestions(state: StudyState, pool: Question[] = questions, limit = 10): Question[] {
  const weak = weakUnits(state, 5);
  return [...pool]
    .map((question) => {
      const record = state.answers[question.id];
      let score = 0;
      if (record?.lastWrong) score += 100;
      if (record?.dueAt && record.dueAt <= Date.now()) score += 70;
      if (!record) score += 35;
      if (record && record.attempts) score += (1 - record.correct / record.attempts) * 45;
      const weakIndex = weak.findIndex((unit) => unit.subject === question.subject && unit.unit === question.unit);
      if (weakIndex >= 0) score += 40 - weakIndex * 5;
      if (question.source === "template") score += 5;
      return { question, score };
    })
    .sort((a, b) => b.score - a.score)
    .slice(0, limit)
    .map((item) => item.question);
}

export function suggestedDifficulty(state: StudyState, subject?: SubjectId): {
  difficulty: Difficulty;
  reason: string;
  accuracy: number;
  attempts: number;
} {
  const progress = subjectProgress(state).filter((item) => !subject || item.subject === subject);
  const attempts = progress.reduce((sum, item) => sum + item.attempts, 0);
  const correct = progress.reduce((sum, item) => sum + item.correct, 0);
  const accuracy = percent(correct, attempts);
  if (attempts < 10) return { difficulty: "easy", reason: "記録が10回未満のため、基礎確認から始める設定です。", accuracy, attempts };
  if (accuracy >= 85) return { difficulty: "hard", reason: "正答率85%以上なので、応用問題の比率を上げられます。", accuracy, attempts };
  if (accuracy >= 60) return { difficulty: "standard", reason: "正答率60〜84%なので、標準問題で弱点を埋める設定です。", accuracy, attempts };
  return { difficulty: "easy", reason: "正答率60%未満なので、基礎問題と復習を優先する設定です。", accuracy, attempts };
}

export function learningAnalysis(state: StudyState, extras?: LocalExtras): AdvancedTutorResult {
  const attempts = totalAttempts(state);
  if (!attempts) {
    return sectionResult("理解度分析には学習記録が必要です", [
      { heading: "まだ推測しません", lines: ["まず今日の10問を解くと、教科・単元・復習・難易度を決定的に分析できます。"] }
    ], [], true);
  }
  const progress = subjectProgress(state);
  const weak = weakUnits(state, 5);
  const strong = strongUnits(state, 3);
  const review = reviewQuestions(state);
  const repeatedWrong = questions.filter((question) => {
    const record = state.answers[question.id];
    return record && record.attempts >= 2 && record.correct / record.attempts < 0.5;
  });
  const difficulty = suggestedDifficulty(state);
  const week = periodStats(state, 7);
  const month = periodStats(state, 30);
  const recommended = recommendedQuestions(state, [...questions, ...(extras?.generatedQuestions ?? [])], 8);
  return sectionResult("学習記録による理解度・弱点・答案分析", [
    {
      heading: "理解度",
      lines: progress.map((item) =>
        item.attempts
          ? `${subjectById[item.subject].name}：正答率${item.accuracy}%（${item.correct}/${item.attempts}）、定着${item.mastered}/${item.total}問`
          : `${subjectById[item.subject].name}：まだ記録なし`
      )
    },
    {
      heading: "弱点と得意",
      lines: [
        weak.length ? `弱点単元：${weak.map((unit) => `${subjectById[unit.subject].name}・${unit.unit} ${unit.accuracy}%`).join("、")}` : "弱点単元は、同じ単元を2回以上解くと表示します。",
        strong.length ? `得意単元：${strong.map((unit) => `${subjectById[unit.subject].name}・${unit.unit} ${unit.accuracy}%`).join("、")}` : "得意単元は記録が増えると表示します。",
        `復習待ち${review.length}問、定着済み${masteredCount(state)}問、連続学習${calculateStreak(state)}日です。`
      ]
    },
    {
      heading: "間違い原因の候補",
      lines: [
        repeatedWrong.length
          ? `2回以上解いて正答率50%未満の問題が${repeatedWrong.length}問あります。知識不足か、同じ読み違いを繰り返している可能性があります。`
          : "繰り返し間違えている問題は目立っていません。",
        review.length ? "復習待ちが多い場合は、新規問題より期限到来問題を先に解く方が定着しやすくなります。" : "復習待ちはないため、未挑戦・応用へ進めます。",
        "解答時間や選択肢の迷いは記録していないため、ケアレスミスかどうかは断定しません。"
      ]
    },
    {
      heading: "おすすめと難易度",
      lines: [
        `推奨難易度：${difficulty.difficulty}（全体正答率${difficulty.accuracy}%、${difficulty.attempts}回）。${difficulty.reason}`,
        `おすすめ問題を${recommended.length}問選びました。復習・弱点・未挑戦の順に優先しています。`
      ]
    },
    {
      heading: "勉強方法の提案",
      lines: [
        "1. 復習待ちを先に解き、間違い理由を知識・読み違い・計算/表記に分ける。",
        "2. 弱点単元は同じ単元を5問続けて解き、解説の根拠を声に出して確認する。",
        "3. 正答率が上がったら難易度を1段階上げ、復習間隔を空けて定着を確認する。"
      ]
    },
    {
      heading: "学習レポート",
      lines: [
        `直近7日：${week.solved}問、正答率${week.accuracy}%、学習${Math.round(week.studySeconds / 60)}分、学習日${week.activeDays}日。`,
        `直近30日：${month.solved}問、正答率${month.accuracy}%、学習${Math.round(month.studySeconds / 60)}分、学習日${month.activeDays}日。`,
        extras ? `模擬試験履歴${extras.mockHistory.length}回、成績記録${extras.scoreRecords.length}件、家庭教師履歴${extras.tutorHistory.length}件です。` : "模擬試験・成績記録は端末内データがある場合に加算します。"
      ]
    }
  ], recommended);
}

export function studyPlanResult(state: StudyState, days = 7, minutesPerDay = 30): AdvancedTutorResult {
  const weak = weakUnits(state, 3);
  const review = reviewQuestions(state);
  const difficulty = suggestedDifficulty(state);
  const focus = weak.length
    ? weak.map((unit) => `${subjectById[unit.subject].name}・${unit.unit}`)
    : subjects.map((subject) => subject.name);
  const lines = Array.from({ length: Math.max(1, Math.min(30, days)) }, (_, index) => {
    const target = focus[index % focus.length];
    const reviewPart = index === 0 && review.length ? `復習${Math.min(review.length, 10)}問＋` : "";
    return `${index + 1}日目（${minutesPerDay}分）：${reviewPart}${target}を中心に${difficulty.difficulty}問題を解き、間違い理由を1行メモする。`;
  });
  return sectionResult(`${days}日間の学習計画`, [
    { heading: "計画", lines },
    {
      heading: "調整ルール",
      lines: [
        difficulty.reason,
        "予定を落とした日は翌日に全部足さず、復習だけを優先して計画を戻します。",
        "週に1回は模擬試験またはミックス問題で、単元を混ぜた状態でも解けるか確認します。"
      ]
    }
  ], recommendedQuestions(state, questions, 5));
}

export interface MockExamPlan {
  questions: Question[];
  minutes: number;
  allocation: { subject: SubjectId; count: number }[];
  weakCount: number;
  result: AdvancedTutorResult;
}

export function buildMockExam(
  state: StudyState,
  options: {
    count: number;
    minutes: number;
    weakRatio: number;
    subject: SubjectId | "all";
    generated?: Question[];
    seed?: number;
  }
): MockExamPlan {
  const count = Math.max(5, Math.min(50, Math.floor(options.count)));
  const minutes = Math.max(5, Math.min(180, Math.floor(options.minutes)));
  const random = seededRandom(options.seed ?? Date.now());
  const pool = [...questions, ...(options.generated ?? [])].filter(
    (question) => options.subject === "all" || question.subject === options.subject
  );
  const weakTarget = Math.round(count * Math.max(0, Math.min(100, options.weakRatio)) / 100);
  const weakPool = recommendedQuestions(state, pool, Math.max(weakTarget * 2, weakTarget));
  const selected: Question[] = [];
  const add = (question: Question) => {
    if (!selected.some((item) => item.id === question.id) && selected.length < count) selected.push(question);
  };
  weakPool.slice(0, weakTarget).forEach(add);
  // 教科配分を均すため、残りは教科ごとに順番に取る
  const bySubject = subjects
    .filter((subject) => options.subject === "all" || subject.id === options.subject)
    .map((subject) => seededShuffle(pool.filter((question) => question.subject === subject.id), random));
  let cursor = 0;
  while (selected.length < count && bySubject.some((list) => list.length)) {
    const list = bySubject[cursor % bySubject.length];
    const next = list.shift();
    if (next) add(next);
    cursor += 1;
    if (cursor > count * 10) break;
  }
  const allocation = subjects
    .map((subject) => ({ subject: subject.id, count: selected.filter((q) => q.subject === subject.id).length }))
    .filter((item) => item.count > 0);
  const result = sectionResult("模擬試験を作成しました", [
    {
      heading: "構成",
      lines: [
        `${selected.length}問・${minutes}分（1問あたり約${Math.max(1, Math.round(minutes * 60 / Math.max(1, selected.length)))}秒）。`,
        `弱点・復習優先は${Math.min(weakTarget, selected.length)}問です。`,
        `教科配分：${allocation.map((item) => `${subjectById[item.subject].name}${item.count}問`).join("、")}`
      ]
    },
    {
      heading: "結果分析の見方",
      lines: [
        "問題セットとして保存し、学習画面の検索・セットから開始できます。",
        "解き終わったら弱点分析を開くと、教科・単元・間違い原因候補・次回難易度が更新されます。",
        "模擬試験履歴は形式別演習の模試でも記録されます。"
      ]
    }
  ], selected.slice(0, 8));
  return { questions: selected, minutes, allocation, weakCount: Math.min(weakTarget, selected.length), result };
}

export function examConsultResult(
  state: StudyState,
  profile: ProfileState,
  extras?: LocalExtras
): AdvancedTutorResult {
  const attempts = totalAttempts(state);
  const accuracy = percent(totalCorrect(state), attempts);
  const weak = weakUnits(state, 3);
  const examDays = profile.examDate
    ? Math.ceil((new Date(`${profile.examDate}T00:00:00`).getTime() - Date.now()) / 86400000)
    : null;
  return sectionResult("受験相談の整理（端末内記録ベース）", [
    {
      heading: "現在の材料",
      lines: [
        `学年：${profile.grade || "未設定"}／志望校：${profile.targetSchool || "未設定"}／目標：${profile.goal || "未設定"}`,
        examDays === null ? "受験日は未設定です。マイページで設定すると残り日数から計画を調整できます。" : examDays >= 0 ? `受験日まであと${examDays}日です。` : "設定した受験日を過ぎています。日付を更新してください。",
        attempts ? `回答${attempts}回、正答率${accuracy}%、連続学習${calculateStreak(state)}日です。` : "まだ回答記録がないため、合否や到達度は推測しません。"
      ]
    },
    {
      heading: "優先順位",
      lines: [
        weak.length ? `弱点単元：${weak.map((unit) => `${subjectById[unit.subject].name}・${unit.unit}`).join("、")}` : "各単元を2回以上解くと弱点の優先順位を出せます。",
        "復習待ちを減らす → 弱点単元を集中 → ミックス模試で時間配分を確認、の順がおすすめです。",
        extras?.scoreRecords.length ? `成績記録が${extras.scoreRecords.length}件あります。点数だけでなく教科別の差を見ましょう。` : "定期テスト・模試の点数を記録すると、問題演習以外の到達度も比較できます。"
      ]
    },
    {
      heading: "注意",
      lines: [
        "志望校の合格可能性は、入試情報や模試判定なしに断定しません。",
        "学校・塾・保護者と相談する材料として、この画面の弱点と学習量を使ってください。"
      ]
    }
  ], recommendedQuestions(state, questions, 5));
}

export function tutorStats(history: TutorHistoryEntry[]) {
  const byMode = new Map<string, number>();
  for (const entry of history) byMode.set(entry.mode, (byMode.get(entry.mode) ?? 0) + 1);
  return {
    total: history.length,
    helpful: history.filter((entry) => entry.rating === 1).length,
    notHelpful: history.filter((entry) => entry.rating === -1).length,
    errors: history.filter((entry) => entry.error).length,
    byMode: [...byMode.entries()].map(([mode, count]) => ({ mode, count }))
  };
}

export function personalRecords(
  state: StudyState,
  gamification: GamificationState,
  extras: LocalExtras
) {
  const days = Object.entries(state.days).sort(([a], [b]) => a.localeCompare(b));
  const maxSolved = days.reduce((best, [date, day]) => (day.solved > best.value ? { date, value: day.solved } : best), { date: "", value: 0 });
  const maxMinutes = days.reduce(
    (best, [date, day]) => (day.studySeconds > best.value ? { date, value: Math.round(day.studySeconds / 60) } : best),
    { date: "", value: 0 }
  );
  const bestAccuracy = days
    .filter(([, day]) => day.solved >= 5)
    .reduce(
      (best, [date, day]) => {
        const value = percent(day.correct, day.solved);
        return value > best.value ? { date, value } : best;
      },
      { date: "", value: 0 }
    );
  let longestStreak = 0;
  let current = 0;
  let previous: string | null = null;
  for (const [date, day] of days) {
    if (!day.solved) {
      current = 0;
      previous = date;
      continue;
    }
    if (previous) {
      const diff = Math.round(
        (new Date(`${date}T00:00:00`).getTime() - new Date(`${previous}T00:00:00`).getTime()) / 86400000
      );
      current = diff === 1 ? current + 1 : 1;
    } else current = 1;
    longestStreak = Math.max(longestStreak, current);
    previous = date;
  }
  const bestMock = extras.mockHistory.reduce(
    (best, item) => Math.max(best, percent(item.correct, item.total)),
    0
  );
  return {
    maxSolved,
    maxMinutes,
    bestAccuracy,
    longestStreak,
    currentStreak: calculateStreak(state),
    bestMock,
    totalXp: Object.values(gamification.xpEvents).reduce((sum, event) => sum + event.points, 0),
    totalAttempts: totalAttempts(state),
    totalCorrect: totalCorrect(state)
  };
}

export function growthHistory(gamification: GamificationState, extras: LocalExtras) {
  const xpByDate = new Map<string, number>();
  for (const event of Object.values(gamification.xpEvents)) {
    xpByDate.set(event.date, (xpByDate.get(event.date) ?? 0) + event.points);
  }
  const entries = [
    ...[...xpByDate.entries()].map(([date, xp]) => ({ date, label: `XP +${xp}`, kind: "xp" as const })),
    ...Object.entries(gamification.claimedMissions).map(([id, claimedAt]) => ({
      date: new Date(claimedAt).toISOString().slice(0, 10),
      label: `ミッション受取：${id.split(":")[1] ?? id}`,
      kind: "mission" as const
    })),
    ...extras.mockHistory.map((item) => ({
      date: new Date(item.takenAt).toISOString().slice(0, 10),
      label: `模擬試験 ${item.correct}/${item.total}問正解`,
      kind: "mock" as const
    }))
  ];
  return entries.sort((a, b) => b.date.localeCompare(a.date)).slice(0, 30);
}
