import { useEffect, useMemo, useState } from "react";
import { Button, Card, EmptyState, ProgressBar } from "../common";
import { difficultyLabels, isReviewDue, questions, subjectById, subjects, weakUnits } from "../../lib";
import type { Difficulty, Question, StudyState, SubjectId } from "../../types";
import { loadExtras, saveExtras } from "../../services/storage";
import { percent, shuffle } from "../../utils";

export type LearningMode = "normal" | "review" | "weak";
export type SubjectFilter = SubjectId | "all";

interface QuizItem {
  question: Question;
  choices: string[];
}

interface QuizAnswer {
  question: Question;
  selected: string;
  isCorrect: boolean;
}

interface QuizSession {
  items: QuizItem[];
  index: number;
  selected: string | null;
  answers: QuizAnswer[];
}

function priority(question: Question, state: StudyState): number {
  const record = state.answers[question.id];
  let score = Math.random() * 18;
  if (!record || record.attempts === 0) return score + 58;
  score += (1 - record.correct / record.attempts) * 44;
  score += Math.max(0, 3 - record.level) * 9;
  if (record.lastWrong) score += 90;
  if (isReviewDue(question, state)) score += 75;
  return score;
}

function pick(pool: Question[], count: number, state: StudyState): Question[] {
  return [...pool]
    .map((question) => ({ question, score: priority(question, state) }))
    .sort((a, b) => b.score - a.score)
    .slice(0, Math.min(count, pool.length))
    .map(({ question }) => question);
}

function buildSessionQuestions(
  subject: SubjectFilter,
  mode: LearningMode,
  state: StudyState,
  difficulty: Difficulty | "all" = "all",
  poolQuestions: Question[] = questions
): Question[] {
  const byDifficulty = (question: Question) =>
    difficulty === "all" || question.difficulty === difficulty;
  if (mode === "review") {
    const pool = poolQuestions.filter(
      (question) =>
        (subject === "all" || question.subject === subject) && isReviewDue(question, state) && byDifficulty(question)
    );
    return pick(pool, 20, state);
  }
  if (mode === "weak") {
    const weakest = weakUnits(state, 1)[0];
    if (weakest) {
      const pool = poolQuestions.filter(
        (question) => question.subject === weakest.subject && question.unit === weakest.unit && byDifficulty(question)
      );
      if (pool.length) return pick(pool, 10, state);
    }
    const pool = poolQuestions.filter(
      (question) => (subject === "all" || question.subject === subject) && byDifficulty(question)
    );
    return pick(pool, 10, state);
  }

  if (subject === "all") {
    return shuffle(
      subjects.flatMap((item) =>
        pick(
          poolQuestions.filter((question) => question.subject === item.id && byDifficulty(question)),
          2,
          state
        )
      )
    );
  }

  return pick(
    poolQuestions.filter((question) => question.subject === subject && byDifficulty(question)),
    10,
    state
  );
}

export function QuizPanel({
  studyState,
  onAnswer,
  initialSubject = "all",
  initialMode = "normal",
  customQuestions = null
}: {
  studyState: StudyState;
  onAnswer: (question: Question, isCorrect: boolean) => void;
  initialSubject?: SubjectFilter;
  initialMode?: LearningMode;
  customQuestions?: Question[] | null;
}) {
  const [subject, setSubject] = useState<SubjectFilter>(initialSubject);
  const [mode, setMode] = useState<LearningMode>(initialMode);
  const [difficulty, setDifficulty] = useState<Difficulty | "all">("all");
  const [session, setSession] = useState<QuizSession | null>(null);
  const [finished, setFinished] = useState(false);
  const [message, setMessage] = useState("");
  const [extras, setExtras] = useState(() => loadExtras());
  const savedSession = extras.session;
  const allQuestions = useMemo(
    () => [...questions, ...extras.generatedQuestions],
    [extras.generatedQuestions]
  );

  // 途中セッションを保存して、画面を離れても続きから再開できるようにする
  useEffect(() => {
    if (!session || finished) return;
    const current = loadExtras();
    saveExtras({
      ...current,
      session: {
        kind: "quiz",
        questionIds: session.items.map((item) => item.question.id),
        index: session.index,
        answers: session.answers.map((answer) => ({
          questionId: answer.question.id,
          selected: answer.selected,
          isCorrect: answer.isCorrect
        })),
        selected: session.selected,
        subject,
        mode,
        savedAt: Date.now()
      }
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, finished]);

  const clearSavedSession = () => {
    const current = loadExtras();
    saveExtras({ ...current, session: null });
    setExtras({ ...current, session: null });
  };

  const resumeSession = () => {
    const snapshot = loadExtras().session;
    if (!snapshot) return;
    const items = snapshot.questionIds
      .map((id) => allQuestions.find((question) => question.id === id))
      .filter((question): question is Question => Boolean(question))
      .map((question) => ({ question, choices: shuffle(question.choices) }));
    if (!items.length) {
      clearSavedSession();
      return;
    }
    setSubject(snapshot.subject);
    setMode(snapshot.mode === "review" || snapshot.mode === "weak" ? snapshot.mode : "normal");
    setFinished(false);
    setSession({
      items,
      index: Math.min(snapshot.index, items.length - 1),
      selected: snapshot.selected,
      answers: snapshot.answers
        .map((answer) => {
          const question = allQuestions.find((item) => item.id === answer.questionId);
          return question ? { question, selected: answer.selected, isCorrect: answer.isCorrect } : null;
        })
        .filter((answer): answer is QuizAnswer => Boolean(answer))
    });
  };

  const toggleIdList = (key: "favoriteQuestionIds" | "bookmarkedQuestionIds", id: string) => {
    const current = loadExtras();
    const list = current[key].includes(id)
      ? current[key].filter((item) => item !== id)
      : [...current[key], id];
    const next = { ...current, [key]: list };
    saveExtras(next);
    setExtras(next);
  };

  const rateExplanation = (id: string, rating: 1 | -1) => {
    const current = loadExtras();
    const next = {
      ...current,
      explanationRatings: { ...current.explanationRatings, [id]: rating }
    };
    saveExtras(next);
    setExtras(next);
    setMessage(rating === 1 ? "解説を「分かりやすい」と評価しました。" : "解説を「分かりにくい」と評価しました。");
  };

  const reviewCount = useMemo(
    () =>
      allQuestions.filter(
        (question) => (subject === "all" || question.subject === subject) && isReviewDue(question, studyState)
      ).length,
    [studyState, subject, allQuestions]
  );

  const start = (customQuestions?: Question[]) => {
    const selected = customQuestions ?? buildSessionQuestions(subject, mode, studyState, difficulty, allQuestions);
    if (!selected.length) {
      setMessage(
        mode === "review"
          ? "復習待ちはまだありません。通常演習で問題を解くと、間違いや期限が来た問題がここに入ります。"
          : "この条件では出題できる問題がありません。難易度や教科を変えてください。"
      );
      return;
    }
    setMessage("");
    setFinished(false);
    setSession({
      items: selected.map((question) => ({ question, choices: shuffle(question.choices) })),
      index: 0,
      selected: null,
      answers: []
    });
  };

  if (!session) {
    return (
      <Card>
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div>
            <h2 className="text-xl font-black text-slate-950 dark:text-white">四択演習</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
              ゼロ勉180問＋高校・大学受験基礎120問と、家庭教師で追加した生成問題を使います。回答と復習期限はこの端末のlocalStorageへ保存されます。
            </p>
          </div>
          <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
            端末内で動作中
          </span>
        </div>

        <div className="mt-6">
          <p className="mb-2 text-sm font-black text-slate-700 dark:text-slate-200">教科</p>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={() => setSubject("all")}
              className={`rounded-full px-4 py-2 text-sm font-black transition ${
                subject === "all"
                  ? "bg-brand-600 text-white"
                  : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
              }`}
            >
              5教科ミックス
            </button>
            {subjects.map((item) => (
              <button
                key={item.id}
                type="button"
                onClick={() => setSubject(item.id)}
                className={`rounded-full px-4 py-2 text-sm font-black transition ${
                  subject === item.id
                    ? "bg-brand-600 text-white"
                    : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
                }`}
              >
                {item.name}
              </button>
            ))}
          </div>
        </div>

        <div className="mt-6">
          <p className="mb-2 text-sm font-black text-slate-700 dark:text-slate-200">難易度（ゼロ勉分は推定）</p>
          <div className="flex flex-wrap gap-2">
            {(
              [
                ["all", "すべて"],
                ["easy", "やさしい"],
                ["standard", "標準"],
                ["hard", "むずかしい"]
              ] as const
            ).map(([value, label]) => (
              <button
                key={value}
                type="button"
                onClick={() => setDifficulty(value)}
                className={`rounded-full px-4 py-2 text-sm font-black transition ${
                  difficulty === value
                    ? "bg-brand-600 text-white"
                    : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
                }`}
              >
                {label}
              </button>
            ))}
          </div>
        </div>

        <div className="mt-6 grid gap-3 sm:grid-cols-3">
          <button
            type="button"
            onClick={() => setMode("normal")}
            className={`rounded-3xl border p-5 text-left transition ${
              mode === "normal"
                ? "border-brand-600 bg-blue-50 dark:bg-blue-950/40"
                : "border-blue-100 bg-white hover:bg-blue-50/60 dark:border-slate-800 dark:bg-slate-900"
            }`}
          >
            <span className="block font-black text-slate-950 dark:text-white">通常演習</span>
            <span className="mt-1 block text-sm leading-6 text-slate-500 dark:text-slate-400">
              {subject === "all" ? "各教科2問ずつ、合計10問" : `${subjectById[subject].name}から10問`}
            </span>
          </button>
          <button
            type="button"
            onClick={() => setMode("review")}
            className={`rounded-3xl border p-5 text-left transition ${
              mode === "review"
                ? "border-brand-600 bg-blue-50 dark:bg-blue-950/40"
                : "border-blue-100 bg-white hover:bg-blue-50/60 dark:border-slate-800 dark:bg-slate-900"
            }`}
          >
            <span className="block font-black text-slate-950 dark:text-white">間違い・復習</span>
            <span className="mt-1 block text-sm leading-6 text-slate-500 dark:text-slate-400">
              現在{reviewCount}問が復習待ちです
            </span>
          </button>
          <button
            type="button"
            onClick={() => setMode("weak")}
            className={`rounded-3xl border p-5 text-left transition ${
              mode === "weak"
                ? "border-brand-600 bg-blue-50 dark:bg-blue-950/40"
                : "border-blue-100 bg-white hover:bg-blue-50/60 dark:border-slate-800 dark:bg-slate-900"
            }`}
          >
            <span className="block font-black text-slate-950 dark:text-white">弱点克服</span>
            <span className="mt-1 block text-sm leading-6 text-slate-500 dark:text-slate-400">
              正答率が一番低い単元から10問
            </span>
          </button>
        </div>

        {message ? (
          <p className="mt-5 rounded-2xl bg-amber-50 p-4 font-semibold leading-7 text-amber-800 dark:bg-amber-950/40 dark:text-amber-200">
            {message}
          </p>
        ) : null}

        <div className="mt-6 flex flex-wrap gap-3">
          <Button onClick={() => start()}>
            {customQuestions
              ? `問題セット${customQuestions.length}問をはじめる`
              : mode === "review"
                ? "復習をはじめる"
                : mode === "weak"
                  ? "弱点克服をはじめる"
                  : "10問をはじめる"}
          </Button>
          {savedSession ? (
            <>
              <Button variant="secondary" onClick={resumeSession}>
                前回の続きから（{savedSession.index + 1}/{savedSession.questionIds.length}問目）
              </Button>
              <Button variant="ghost" onClick={clearSavedSession}>
                保存した途中セッションを消す
              </Button>
            </>
          ) : null}
        </div>
      </Card>
    );
  }

  if (finished) {
    const correct = session.answers.filter((answer) => answer.isCorrect).length;
    const wrong = session.answers.filter((answer) => !answer.isCorrect);
    return (
      <div className="space-y-4">
        <Card className="text-center">
          <p className="text-sm font-black tracking-wide text-brand-600 dark:text-blue-300">結果</p>
          <p className="mt-2 text-6xl font-black tracking-tight text-slate-950 dark:text-white">
            {percent(correct, session.answers.length)}%
          </p>
          <p className="mt-2 font-semibold text-slate-600 dark:text-slate-300">
            {session.answers.length}問中{correct}問正解
          </p>
          <div className="mt-6 flex flex-wrap justify-center gap-3">
            <Button
              onClick={() => start(wrong.map((answer) => answer.question))}
              disabled={wrong.length === 0}
            >
              {wrong.length ? `間違えた${wrong.length}問を解き直す` : "間違いなし"}
            </Button>
            <Button variant="secondary" onClick={() => setSession(null)}>
              演習メニューへ戻る
            </Button>
          </div>
        </Card>

        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">振り返り</h2>
          <div className="mt-4 space-y-3">
            {session.answers.map((answer) => (
              <article
                key={answer.question.id}
                className="rounded-2xl border border-blue-100 p-4 dark:border-slate-800"
              >
                <p className="font-bold leading-7 text-slate-900 dark:text-white">
                  {answer.isCorrect ? "○" : "×"} {answer.question.prompt}
                </p>
                <p className="mt-2 text-sm leading-6 text-slate-600 dark:text-slate-300">
                  正解：{answer.question.correctAnswer}
                  {!answer.isCorrect ? `／あなたの答え：${answer.selected}` : ""}
                </p>
                <p className="mt-1 text-sm leading-6 text-slate-500 dark:text-slate-400">
                  {answer.question.explanation}
                </p>
              </article>
            ))}
          </div>
        </Card>
      </div>
    );
  }

  const item = session.items[session.index];
  const answered = session.selected !== null;
  const isCorrect = answered && session.selected === item.question.correctAnswer;

  const choose = (choice: string) => {
    if (answered) return;
    const correct = choice === item.question.correctAnswer;
    onAnswer(item.question, correct);
    setSession((current) =>
      current
        ? {
            ...current,
            selected: choice,
            answers: [...current.answers, { question: item.question, selected: choice, isCorrect: correct }]
          }
        : current
    );
  };

  const next = () => {
    if (session.index >= session.items.length - 1) {
      setFinished(true);
      clearSavedSession();
      return;
    }
    setSession((current) =>
      current ? { ...current, index: current.index + 1, selected: null } : current
    );
  };

  return (
    <Card>
      <div className="flex items-center justify-between gap-4 text-sm font-black text-slate-500 dark:text-slate-400">
        <span>
          {session.index + 1} / {session.items.length}
        </span>
        <span>正解 {session.answers.filter((answer) => answer.isCorrect).length}</span>
      </div>
      <div className="mt-3">
        <ProgressBar
          value={((session.index + (answered ? 1 : 0)) / session.items.length) * 100}
          label="演習の進み具合"
        />
      </div>

      <div className="mt-6 flex flex-wrap gap-2">
        <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
          {subjectById[item.question.subject].name}
        </span>
        <span className="rounded-full bg-slate-100 px-3 py-1 text-xs font-black text-slate-600 dark:bg-slate-800 dark:text-slate-300">
          {item.question.unit}
        </span>
        <span className="rounded-full bg-amber-100 px-3 py-1 text-xs font-black text-amber-800 dark:bg-amber-950 dark:text-amber-200">
          難易度：{difficultyLabels[item.question.difficulty]}{item.question.source === "zero-study-v1" ? "（推定）" : ""}
        </span>
        <button
          type="button"
          onClick={() => toggleIdList("favoriteQuestionIds", item.question.id)}
          className="rounded-full bg-rose-50 px-3 py-1 text-xs font-black text-rose-700 dark:bg-rose-950/40 dark:text-rose-200"
        >
          {extras.favoriteQuestionIds.includes(item.question.id) ? "♥ お気に入り済み" : "♡ お気に入り"}
        </button>
        <button
          type="button"
          onClick={() => toggleIdList("bookmarkedQuestionIds", item.question.id)}
          className="rounded-full bg-blue-50 px-3 py-1 text-xs font-black text-brand-700 dark:bg-slate-800 dark:text-blue-200"
        >
          {extras.bookmarkedQuestionIds.includes(item.question.id) ? "ブックマーク済み" : "ブックマーク"}
        </button>
      </div>

      <h2 className="mt-4 text-2xl font-black leading-relaxed tracking-tight text-slate-950 dark:text-white">
        {item.question.prompt}
      </h2>

      <div className="mt-6 grid gap-3">
        {item.choices.map((choice, index) => {
          const isAnswer = choice === item.question.correctAnswer;
          const isSelected = choice === session.selected;
          const stateClass = answered
            ? isAnswer
              ? "border-emerald-500 bg-emerald-50 text-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-100"
              : isSelected
                ? "border-rose-500 bg-rose-50 text-rose-900 dark:bg-rose-950/40 dark:text-rose-100"
                : "border-blue-100 bg-white text-slate-500 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-400"
            : "border-blue-100 bg-white text-slate-900 hover:border-blue-300 hover:bg-blue-50 dark:border-slate-800 dark:bg-slate-900 dark:text-white dark:hover:bg-slate-800";

          return (
            <button
              key={choice}
              type="button"
              disabled={answered}
              onClick={() => choose(choice)}
              className={`flex min-h-14 items-center gap-3 rounded-2xl border-2 px-4 py-3 text-left font-bold leading-6 transition ${stateClass}`}
            >
              <span className="grid h-8 w-8 shrink-0 place-items-center rounded-xl bg-blue-50 text-sm font-black text-brand-700 dark:bg-slate-800 dark:text-blue-200">
                {"ABCD"[index]}
              </span>
              <span>{choice}</span>
            </button>
          );
        })}
      </div>

      {answered ? (
        <div
          className={`mt-6 rounded-3xl p-5 ${
            isCorrect
              ? "bg-emerald-50 text-emerald-950 dark:bg-emerald-950/40 dark:text-emerald-100"
              : "bg-rose-50 text-rose-950 dark:bg-rose-950/40 dark:text-rose-100"
          }`}
        >
          <p className="text-lg font-black">
            {isCorrect ? "正解" : `不正解。正解は「${item.question.correctAnswer}」`}
          </p>
          <p className="mt-2 leading-7">{item.question.explanation}</p>
          <div className="mt-4 flex flex-wrap items-center gap-2">
            <span className="text-sm font-black">解説の評価：</span>
            <button
              type="button"
              onClick={() => rateExplanation(item.question.id, 1)}
              className={`rounded-full px-3 py-1.5 text-sm font-black ${extras.explanationRatings[item.question.id] === 1 ? "bg-emerald-600 text-white" : "bg-white/70 text-emerald-800 dark:bg-slate-800 dark:text-emerald-200"}`}
            >
              分かりやすい
            </button>
            <button
              type="button"
              onClick={() => rateExplanation(item.question.id, -1)}
              className={`rounded-full px-3 py-1.5 text-sm font-black ${extras.explanationRatings[item.question.id] === -1 ? "bg-rose-600 text-white" : "bg-white/70 text-rose-800 dark:bg-slate-800 dark:text-rose-200"}`}
            >
              分かりにくい
            </button>
          </div>
          {message ? <p className="mt-2 text-sm font-bold">{message}</p> : null}
          <Button className="mt-5 w-full sm:w-auto" onClick={next}>
            {session.index >= session.items.length - 1 ? "結果を見る" : "次の問題へ"}
          </Button>
        </div>
      ) : (
        <div className="mt-6 flex justify-end">
          <Button variant="ghost" onClick={() => { setSession(null); clearSavedSession(); }}>
            演習をやめる（途中保存も消す）
          </Button>
        </div>
      )}
    </Card>
  );
}

export function LearningEmptyReview({ onStart }: { onStart: () => void }) {
  return (
    <EmptyState
      title="復習待ちはありません"
      description="通常演習で間違えた問題や、復習期限が来た問題がここに入ります。"
      action={<Button onClick={onStart}>通常演習へ</Button>}
    />
  );
}
