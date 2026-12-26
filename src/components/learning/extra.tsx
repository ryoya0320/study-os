import { useEffect, useMemo, useRef, useState } from "react";
import { Button, Card, EmptyState, LocalImagePicker, ProgressBar } from "../common";
import {
  canConvertQuestion,
  difficultyLabels,
  rateFlashcard,
  SRS_RATING_LABELS,
  convertQuestion,
  filterNotes,
  isShortAnswerCorrect,
  pickFlashcards,
  deckDefinitions,
  practiceFormatLabels,
  questions,
  subjectById,
  subjects,
  type ConvertedQuestion,
  type PracticeFormat
} from "../../lib";
import {
  loadExtras,
  loadFlashcards,
  loadNotes,
  saveExtras,
  saveFlashcards,
  saveNotes
} from "../../services/storage";
import type {
  Flashcard,
  FlashcardStatus,
  MockSessionSnapshot,
  Question,
  StudyNote,
  SrsRating,
  SubjectId
} from "../../types";
import { createId, formatClock, percent, shuffle } from "../../utils";

const inputClass =
  "mt-2 w-full min-w-0 rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";
const chipClass = (active: boolean) =>
  `rounded-full px-3 py-2 text-sm font-black transition ${
    active
      ? "bg-brand-600 text-white"
      : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
  }`;

type ConcreteFormat = Exclude<PracticeFormat, "random" | "mock">;

interface FormatAnswer {
  item: ConvertedQuestion;
  response: string;
  isCorrect: boolean;
}

export function FormatPractice({
  initialFormat = "short",
  mockSetId,
  onAnswer,
  onSessionStart
}: {
  initialFormat?: PracticeFormat;
  mockSetId?: string;
  onAnswer: (question: Question, isCorrect: boolean) => void;
  onSessionStart: (format: PracticeFormat) => void;
}) {
  const [format, setFormat] = useState<PracticeFormat>(initialFormat);
  const [subject, setSubject] = useState<SubjectId | "all">("all");
  const [items, setItems] = useState<ConvertedQuestion[] | null>(null);
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState<FormatAnswer[]>([]);
  const [input, setInput] = useState("");
  const [selectedTokenIndexes, setSelectedTokenIndexes] = useState<number[]>([]);
  const [result, setResult] = useState<{ correct: boolean; response: string } | null>(null);
  const [finished, setFinished] = useState(false);
  const [remaining, setRemaining] = useState(600);
  const [message, setMessage] = useState("");
  const [mockTitle, setMockTitle] = useState("");
  const [resumable, setResumable] = useState<MockSessionSnapshot | null>(() => loadExtras().mockSession);
  const timerRef = useRef<number | null>(null);
  const mockSavedRef = useRef(false);
  const sessionRef = useRef<MockSessionSnapshot | null>(null);
  const remainingRef = useRef(600);

  const isMock = format === "mock";

  const persistSession = (patch: Partial<MockSessionSnapshot>) => {
    if (!sessionRef.current) return;
    sessionRef.current = { ...sessionRef.current, ...patch, savedAt: Date.now() };
    const extras = loadExtras();
    saveExtras({ ...extras, mockSession: sessionRef.current });
  };

  const clearSession = () => {
    sessionRef.current = null;
    const extras = loadExtras();
    if (extras.mockSession) saveExtras({ ...extras, mockSession: null });
    setResumable(null);
  };

  const beginMock = (
    selected: ConvertedQuestion[],
    options: { title: string; minutes: number; subject: SubjectId | "all"; setId?: string }
  ) => {
    const totalSeconds = Math.max(60, Math.floor(options.minutes * 60));
    const session: MockSessionSnapshot = {
      id: createId("mock-session"),
      title: options.title,
      setId: options.setId,
      questionIds: selected.map((item) => item.question.id),
      formats: selected.map((item) => item.format),
      index: 0,
      answers: [],
      remainingSeconds: totalSeconds,
      totalSeconds,
      subject: options.subject,
      startedAt: Date.now(),
      savedAt: Date.now()
    };
    sessionRef.current = session;
    const extras = loadExtras();
    saveExtras({ ...extras, mockSession: session });
    setMockTitle(options.title);
    setSubject(options.subject);
    setItems(selected);
    setIndex(0);
    setAnswers([]);
    setInput("");
    setSelectedTokenIndexes([]);
    setResult(null);
    setFinished(false);
    setRemaining(totalSeconds);
    remainingRef.current = totalSeconds;
    mockSavedRef.current = false;
    setMessage("");
    onSessionStart("mock");
  };

  const resumeMock = (session: MockSessionSnapshot) => {
    const pool = [...questions, ...loadExtras().generatedQuestions];
    const restored: ConvertedQuestion[] = [];
    session.questionIds.forEach((questionId, position) => {
      const question = pool.find((item) => item.id === questionId);
      if (!question) return;
      const concrete = (session.formats[position] ?? "short") as ConcreteFormat;
      restored.push(convertQuestion(question, canConvertQuestion(question, concrete) ? concrete : "short", 0.1));
    });
    if (!restored.length) {
      setMessage("途中保存した模試の問題が見つかりませんでした。保存を消して新しく始めてください。");
      return;
    }
    const restoredAnswers: FormatAnswer[] = session.answers
      .map((answer) => {
        const item = restored.find((candidate) => candidate.question.id === answer.questionId);
        return item ? { item, response: answer.response, isCorrect: answer.isCorrect } : null;
      })
      .filter((answer): answer is FormatAnswer => Boolean(answer));
    sessionRef.current = session;
    setFormat("mock");
    setMockTitle(session.title);
    setSubject(session.subject);
    setItems(restored);
    setAnswers(restoredAnswers);
    setIndex(Math.min(session.index, restored.length - 1));
    setInput("");
    setSelectedTokenIndexes([]);
    setResult(null);
    setFinished(session.remainingSeconds <= 0);
    setRemaining(session.remainingSeconds);
    remainingRef.current = session.remainingSeconds;
    mockSavedRef.current = false;
    setMessage("");
    onSessionStart("mock");
  };

  // 家庭教師・ライブラリで作った模試セットを指定して開いた場合は、そのセットで開始する
  useEffect(() => {
    if (!mockSetId) return;
    const extras = loadExtras();
    if (extras.mockSession?.setId === mockSetId) {
      resumeMock(extras.mockSession);
      return;
    }
    const set = extras.questionSets.find((item) => item.id === mockSetId);
    if (!set) {
      setMessage("指定された模試セットが見つかりませんでした。");
      return;
    }
    const pool = [...questions, ...extras.generatedQuestions];
    const concreteFormats: ConcreteFormat[] = ["short", "truefalse", "cloze", "ordering"];
    const selected: ConvertedQuestion[] = [];
    set.questionIds.forEach((questionId, position) => {
      const question = pool.find((item) => item.id === questionId);
      if (!question) return;
      const concrete = concreteFormats[position % concreteFormats.length];
      selected.push(
        convertQuestion(question, canConvertQuestion(question, concrete) ? concrete : "short")
      );
    });
    if (!selected.length) {
      setMessage("この模試セットの問題が見つかりませんでした。");
      return;
    }
    setFormat("mock");
    beginMock(selected, {
      title: set.name,
      minutes: set.minutes ?? Math.max(5, Math.round(selected.length * 1.5)),
      subject: set.subject ?? "all",
      setId: set.id
    });
    // 初回だけ実行する
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [mockSetId]);

  useEffect(() => {
    if (!items || finished || !isMock) return;
    timerRef.current = window.setInterval(() => {
      setRemaining((current) => {
        const next = Math.max(0, current - 1);
        remainingRef.current = next;
        if (next % 5 === 0 || next === 0) persistSession({ remainingSeconds: next });
        if (next === 0) setFinished(true);
        return next;
      });
    }, 1000);
    return () => {
      if (timerRef.current) window.clearInterval(timerRef.current);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [items, finished, isMock]);

  // 模試結果の保存は描画中ではなく副作用で行い、二重保存を防ぐ
  useEffect(() => {
    if (!finished || !isMock || mockSavedRef.current || !items) return;
    mockSavedRef.current = true;
    const correct = answers.filter((answer) => answer.isCorrect).length;
    const breakdown = subjects
      .map((item) => {
        const subjectAnswers = answers.filter((answer) => answer.item.question.subject === item.id);
        return {
          subject: item.id,
          total: subjectAnswers.length,
          correct: subjectAnswers.filter((answer) => answer.isCorrect).length
        };
      })
      .filter((item) => item.total > 0);
    const weakUnits = Array.from(
      new Set(
        answers.filter((answer) => !answer.isCorrect).map((answer) => answer.item.question.unit)
      )
    ).slice(0, 5);
    const extras = loadExtras();
    saveExtras({
      ...extras,
      mockSession: null,
      mockHistory: [
        ...extras.mockHistory.slice(-99),
        {
          id: createId("mock"),
          takenAt: Date.now(),
          total: items.length,
          correct,
          secondsUsed: Math.max(
            0,
            (sessionRef.current?.totalSeconds ?? 600) - remainingRef.current
          ),
          subject,
          title: mockTitle || "模擬試験",
          setId: sessionRef.current?.setId,
          subjectBreakdown: breakdown,
          weakUnits
        }
      ]
    });
    sessionRef.current = null;
    setResumable(null);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [finished, isMock, items]);

  const start = () => {
    const pool = [...questions, ...loadExtras().generatedQuestions].filter(
      (question) => subject === "all" || question.subject === subject
    );
    const concreteFormats: ConcreteFormat[] = [
      "short",
      "truefalse",
      "cloze",
      "ordering",
      "essay"
    ];
    const count = format === "mock" ? 20 : 10;
    const selected: ConvertedQuestion[] = [];
    for (const question of shuffle(pool)) {
      const concrete =
        format === "random" || format === "mock"
          ? shuffle(concreteFormats.filter((item) => item !== "essay"))[0]
          : format;
      if (!canConvertQuestion(question, concrete)) continue;
      selected.push(convertQuestion(question, concrete));
      if (selected.length >= count) break;
    }
    if (!selected.length) {
      setMessage("この条件では出題できる問題がありません。教科や形式を変えてください。");
      return;
    }
    if (format === "mock") {
      beginMock(selected, { title: "模擬試験（20問・10分）", minutes: 10, subject });
      return;
    }
    setItems(selected);
    setIndex(0);
    setAnswers([]);
    setInput("");
    setSelectedTokenIndexes([]);
    setResult(null);
    setFinished(false);
    setRemaining(600);
    remainingRef.current = 600;
    mockSavedRef.current = false;
    setMessage("");
    onSessionStart(format);
  };

  if (!items) {
    return (
      <div className="space-y-4">
        {resumable ? (
          <Card>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">途中保存した模試があります</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
              {resumable.title}・{resumable.answers.length}/{resumable.questionIds.length}問回答済み・残り
              {formatClock(resumable.remainingSeconds)}（{new Date(resumable.savedAt).toLocaleString("ja-JP")}に保存）
            </p>
            <div className="mt-4 flex flex-wrap gap-3">
              <Button onClick={() => resumeMock(resumable)}>続きから受ける</Button>
              <Button
                variant="danger"
                onClick={() => {
                  if (window.confirm("途中保存した模試を消しますか？")) clearSession();
                }}
              >
                保存を消す
              </Button>
            </div>
          </Card>
        ) : null}
        <Card>
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h2 className="text-xl font-black text-slate-950 dark:text-white">形式別演習</h2>
              <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
                教材{questions.length}問（中3・高校・大学受験基礎）を変換して出題します。記述は採点基準を見て自己採点し、生成AI添削とは表示しません。
              </p>
            </div>
            <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
              端末内・無料
            </span>
          </div>

          <p className="mb-2 mt-6 text-sm font-black text-slate-700 dark:text-slate-200">形式</p>
          <div className="flex flex-wrap gap-2">
            {(Object.keys(practiceFormatLabels) as PracticeFormat[]).map((item) => (
              <button
                key={item}
                type="button"
                aria-pressed={format === item}
                onClick={() => setFormat(item)}
                className={chipClass(format === item)}
              >
                {practiceFormatLabels[item]}
              </button>
            ))}
          </div>

          <p className="mb-2 mt-6 text-sm font-black text-slate-700 dark:text-slate-200">教科</p>
          <div className="flex flex-wrap gap-2">
            <button type="button" aria-pressed={subject === "all"} onClick={() => setSubject("all")} className={chipClass(subject === "all")}>
              5教科
            </button>
            {subjects.map((item) => (
              <button
                key={item.id}
                type="button"
                aria-pressed={subject === item.id}
                onClick={() => setSubject(item.id)}
                className={chipClass(subject === item.id)}
              >
                {item.name}
              </button>
            ))}
          </div>

          {format === "mock" ? (
            <p className="mt-5 rounded-2xl bg-blue-50 p-4 font-semibold leading-7 text-slate-700 dark:bg-slate-800 dark:text-slate-200">
              模擬試験は20問・10分です。途中経過は自動で端末に保存され、閉じても続きから受けられます。時間切れになると、その時点までの回答で結果分析を表示します。家庭教師で作った模試セットは、セットの制限時間で受けられます。
            </p>
          ) : null}
          {message ? <p className="mt-4 font-bold text-rose-700 dark:text-rose-300" role="alert">{message}</p> : null}
          <Button className="mt-6 w-full sm:w-auto" onClick={start}>
            {practiceFormatLabels[format]}をはじめる
          </Button>
        </Card>
      </div>
    );
  }

  if (finished) {
    const correct = answers.filter((answer) => answer.isCorrect).length;
    const unanswered = Math.max(0, items.length - answers.length);
    const breakdown = subjects
      .map((item) => {
        const subjectAnswers = answers.filter((answer) => answer.item.question.subject === item.id);
        return {
          subject: item,
          total: subjectAnswers.length,
          correct: subjectAnswers.filter((answer) => answer.isCorrect).length
        };
      })
      .filter((item) => item.total > 0);
    const weakUnits = Array.from(
      new Set(answers.filter((answer) => !answer.isCorrect).map((answer) => answer.item.question.unit))
    ).slice(0, 5);
    return (
      <div className="space-y-4">
        <Card className="text-center">
          <p className="text-sm font-black text-brand-600 dark:text-blue-300">
            {isMock ? `${mockTitle || "模擬試験"} 結果` : "結果"}
          </p>
          <p className="mt-2 text-6xl font-black text-slate-950 dark:text-white">
            {percent(correct, items.length)}%
          </p>
          <p className="mt-2 font-semibold text-slate-600 dark:text-slate-300">
            {items.length}問中{correct}問正解
            {unanswered ? `・未回答${unanswered}問` : ""}
            {isMock ? `／残り時間 ${formatClock(remaining)}` : ""}
          </p>
          {isMock && breakdown.length ? (
            <div className="mx-auto mt-6 max-w-md space-y-3 text-left">
              {breakdown.map((item) => (
                <div key={item.subject.id}>
                  <p className="mb-1 flex justify-between text-sm font-black text-slate-700 dark:text-slate-200">
                    <span>{item.subject.name}</span>
                    <span>
                      {item.correct}/{item.total}問（{percent(item.correct, item.total)}%）
                    </span>
                  </p>
                  <ProgressBar value={percent(item.correct, item.total)} label={`${item.subject.name}の正答率`} />
                </div>
              ))}
              {weakUnits.length ? (
                <p className="rounded-2xl bg-amber-50 p-4 font-semibold leading-7 text-amber-900 dark:bg-amber-950/40 dark:text-amber-100">
                  復習したい単元：{weakUnits.join("、")}。間違えた問題は復習期限に入っています。
                </p>
              ) : (
                <p className="rounded-2xl bg-emerald-50 p-4 font-semibold leading-7 text-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-100">
                  全問正解です。次は問題数を増やすか、制限時間を短くしてみましょう。
                </p>
              )}
            </div>
          ) : null}
          <div className="mt-6 flex flex-wrap justify-center gap-3">
            <Button onClick={start}>もう一度</Button>
            <Button
              variant="secondary"
              onClick={() => {
                setItems(null);
                setFinished(false);
              }}
            >
              形式メニューへ戻る
            </Button>
          </div>
        </Card>
        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">振り返り</h2>
          <div className="mt-4 space-y-3">
            {answers.length === 0 ? (
              <EmptyState title="回答がありません" description="時間切れなどで未回答のまま終わりました。" />
            ) : (
              answers.map((answer, answerIndex) => (
                <article
                  key={`${answer.item.question.id}-${answerIndex}`}
                  className="rounded-2xl border border-blue-100 p-4 dark:border-slate-800"
                >
                  <p className="whitespace-pre-line break-words font-bold leading-7 text-slate-900 dark:text-white">
                    {answer.isCorrect ? "○" : "×"} {answer.item.prompt}
                  </p>
                  <p className="mt-2 text-sm leading-6 text-slate-600 dark:text-slate-300">
                    正解：{answer.item.question.correctAnswer}／あなたの答え：{answer.response || "未回答"}
                  </p>
                  <p className="mt-1 text-sm leading-6 text-slate-500 dark:text-slate-400">
                    {answer.item.question.explanation}
                  </p>
                </article>
              ))
            )}
          </div>
        </Card>
      </div>
    );
  }

  const item = items[index];
  const submit = (correct: boolean, response: string) => {
    if (result) return;
    onAnswer(item.question, correct);
    const nextAnswers = [...answers, { item, response, isCorrect: correct }];
    setAnswers(nextAnswers);
    setResult({ correct, response });
    if (isMock) {
      persistSession({
        answers: nextAnswers.map((answer) => ({
          questionId: answer.item.question.id,
          format: answer.item.format,
          prompt: answer.item.prompt,
          correctAnswer: answer.item.question.correctAnswer,
          explanation: answer.item.question.explanation,
          unit: answer.item.question.unit,
          subject: answer.item.question.subject,
          response: answer.response,
          isCorrect: answer.isCorrect
        })),
        remainingSeconds: remainingRef.current
      });
    }
  };

  const next = () => {
    if (index >= items.length - 1) {
      setFinished(true);
      return;
    }
    const nextIndex = index + 1;
    setIndex(nextIndex);
    setInput("");
    setSelectedTokenIndexes([]);
    setResult(null);
    if (isMock) persistSession({ index: nextIndex, remainingSeconds: remainingRef.current });
  };

  const selectedTokens = selectedTokenIndexes.map((tokenIndex) => item.tokens[tokenIndex]);
  const availableTokenIndexes = item.tokens
    .map((_, tokenIndex) => tokenIndex)
    .filter((tokenIndex) => !selectedTokenIndexes.includes(tokenIndex))
    .sort((a, b) => ((a * 37 + item.question.id.length) % 11) - ((b * 37 + item.question.id.length) % 11));

  return (
    <Card>
      <div className="flex flex-wrap items-center justify-between gap-2 text-sm font-black text-slate-500 dark:text-slate-400">
        <span>
          {index + 1} / {items.length}・{practiceFormatLabels[item.format]}
          {isMock && mockTitle ? `・${mockTitle}` : ""}
        </span>
        {isMock ? (
          <span aria-live="off" className={remaining <= 60 ? "text-rose-600 dark:text-rose-300" : undefined}>
            残り {formatClock(remaining)}
          </span>
        ) : null}
      </div>
      <div className="mt-3">
        <ProgressBar value={((index + (result ? 1 : 0)) / items.length) * 100} label="進み具合" />
      </div>
      <div className="mt-5 flex flex-wrap gap-2">
        <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
          {subjectById[item.question.subject].name}
        </span>
        <span className="rounded-full bg-slate-100 px-3 py-1 text-xs font-black text-slate-600 dark:bg-slate-800 dark:text-slate-300">
          {item.question.unit}
        </span>
        <span className="rounded-full bg-amber-100 px-3 py-1 text-xs font-black text-amber-800 dark:bg-amber-950 dark:text-amber-200">
          難易度：{difficultyLabels[item.question.difficulty]}
          {item.question.source === "zero-study-v1" ? "（推定）" : ""}
        </span>
      </div>
      <h2 className="mt-4 whitespace-pre-line break-words text-2xl font-black leading-relaxed text-slate-950 dark:text-white">
        {item.prompt}
      </h2>

      {!result && item.format === "short" ? (
        <div className="mt-6">
          <label className="block">
            <span className="text-sm font-black">答えを入力</span>
            <input
              value={input}
              onChange={(event) => setInput(event.target.value)}
              onKeyDown={(event) => {
                if (event.key === "Enter" && input.trim()) {
                  submit(isShortAnswerCorrect(input, item.correctChoice), input.trim());
                }
              }}
              className={inputClass}
              placeholder="答え"
              autoComplete="off"
            />
          </label>
          <Button
            className="mt-4"
            disabled={!input.trim()}
            onClick={() => submit(isShortAnswerCorrect(input, item.correctChoice), input.trim())}
          >
            答える
          </Button>
        </div>
      ) : null}

      {!result && (item.format === "truefalse" || item.format === "cloze") ? (
        <div className="mt-6 grid gap-3">
          {item.choices.map((choice) => (
            <button
              key={choice}
              type="button"
              onClick={() => submit(choice === item.correctChoice, choice)}
              className="min-h-14 rounded-2xl border-2 border-blue-100 bg-white px-4 py-3 text-left font-bold text-slate-900 transition hover:border-blue-300 hover:bg-blue-50 dark:border-slate-800 dark:bg-slate-900 dark:text-white dark:hover:bg-slate-800"
            >
              {choice}
            </button>
          ))}
        </div>
      ) : null}

      {!result && item.format === "ordering" ? (
        <div className="mt-6">
          <div className="min-h-16 rounded-2xl bg-blue-50 p-4 text-lg font-black leading-8 text-slate-900 dark:bg-slate-800 dark:text-white">
            {selectedTokens.length ? selectedTokens.join(" ") : "下のカードを順番に押してください"}
          </div>
          <div className="mt-4 flex flex-wrap gap-2">
            {availableTokenIndexes.map((tokenIndex) => (
              <button
                key={tokenIndex}
                type="button"
                onClick={() => setSelectedTokenIndexes((current) => [...current, tokenIndex])}
                className="rounded-2xl border border-blue-200 bg-white px-4 py-3 font-black text-slate-900 dark:border-slate-700 dark:bg-slate-900 dark:text-white"
              >
                {item.tokens[tokenIndex]}
              </button>
            ))}
          </div>
          <div className="mt-4 flex flex-wrap gap-3">
            <Button
              disabled={selectedTokens.length !== item.tokens.length}
              onClick={() =>
                submit(selectedTokens.join("") === item.correctChoice, selectedTokens.join(" "))
              }
            >
              答える
            </Button>
            <Button variant="ghost" onClick={() => setSelectedTokenIndexes([])}>
              並べ直す
            </Button>
          </div>
        </div>
      ) : null}

      {!result && item.format === "essay" ? (
        <div className="mt-6">
          <label className="block">
            <span className="text-sm font-black">あなたの説明</span>
            <textarea
              value={input}
              onChange={(event) => setInput(event.target.value)}
              rows={5}
              className={`${inputClass} resize-y leading-7`}
              placeholder="結論と理由を書こう"
            />
          </label>
          <div className="mt-4 rounded-2xl bg-blue-50 p-4 leading-7 text-slate-700 dark:bg-slate-800 dark:text-slate-200">
            <p className="font-black">自己採点の基準</p>
            <ul className="mt-2 list-disc space-y-1 pl-5">
              {item.rubric.map((rubric) => (
                <li key={rubric}>{rubric}</li>
              ))}
            </ul>
            <p className="mt-2 text-sm">これは生成AI添削ではありません。基準と見比べて自分で判定します。</p>
          </div>
          <div className="mt-4 flex flex-wrap gap-3">
            <Button disabled={!input.trim()} onClick={() => submit(true, input.trim())}>
              基準を満たした
            </Button>
            <Button
              variant="secondary"
              disabled={!input.trim()}
              onClick={() => submit(false, input.trim())}
            >
              まだ足りない
            </Button>
          </div>
        </div>
      ) : null}

      {result ? (
        <div
          className={`mt-6 rounded-3xl p-5 ${
            result.correct
              ? "bg-emerald-50 text-emerald-950 dark:bg-emerald-950/40 dark:text-emerald-100"
              : "bg-rose-50 text-rose-950 dark:bg-rose-950/40 dark:text-rose-100"
          }`}
          role="status"
        >
          <p className="text-lg font-black">
            {result.correct ? "正解" : `不正解。正解は「${item.question.correctAnswer}」`}
          </p>
          <p className="mt-2 leading-7">{item.question.explanation}</p>
          <Button className="mt-5" onClick={next}>
            {index >= items.length - 1 ? "結果を見る" : "次の問題へ"}
          </Button>
        </div>
      ) : (
        <div className="mt-6 flex flex-wrap justify-end gap-2">
          {isMock ? (
            <Button
              variant="secondary"
              onClick={() => {
                persistSession({ index, remainingSeconds: remainingRef.current });
                setResumable(sessionRef.current);
                setItems(null);
                setMessage("模試を途中保存しました。続きから受けられます。");
              }}
            >
              途中保存してやめる
            </Button>
          ) : null}
          <Button
            variant="ghost"
            onClick={() => {
              if (isMock) clearSession();
              setItems(null);
            }}
          >
            {isMock ? "保存せずやめる" : "演習をやめる"}
          </Button>
        </div>
      )}
    </Card>
  );
}

const statusLabels: Record<FlashcardStatus, string> = {
  new: "未確認",
  learning: "まだ",
  weak: "苦手",
  mastered: "覚えた"
};

export function FlashcardsPanel({
  onReview,
  onSessionStart
}: {
  onReview: (cardId: string, reviews: number) => void;
  onSessionStart: () => void;
}) {
  const [cards, setCards] = useState<Flashcard[]>(() => loadFlashcards());
  const [subject, setSubject] = useState<SubjectId | "other" | "all">("all");
  const [deck, setDeck] = useState<string>("all");
  const [status, setStatus] = useState<FlashcardStatus | "all" | "due">("all");
  const [queue, setQueue] = useState<Flashcard[] | null>(null);
  const [index, setIndex] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [front, setFront] = useState("");
  const [back, setBack] = useState("");
  const [unit, setUnit] = useState("自作カード");
  const [customSubject, setCustomSubject] = useState<SubjectId | "other">("english");
  const [message, setMessage] = useState("");
  const [cardImage, setCardImage] = useState<string | undefined>(undefined);
  const speechSupported =
    typeof window !== "undefined" && "speechSynthesis" in window && "SpeechSynthesisUtterance" in window;

  useEffect(() => {
    saveFlashcards(cards);
  }, [cards]);

  const filtered = useMemo(
    () =>
      cards
        .filter((card) =>
          deck === "all" ? true : deck === "custom" ? card.source === "custom" : card.deckId === deck
        )
        .filter((card) => subject === "all" || card.subject === subject)
        .filter((card) => {
        if (status === "all") return true;
        if (status === "due") { const due = card.nextReviewAt ?? card.dueAt; return due !== null && due !== undefined && due <= Date.now(); }
        return card.status === status;
      }),
    [cards, deck, subject, status]
  );
  const mastered = cards.filter((card) => card.status === "mastered").length;
  const due = cards.filter((card) => { const dueAt = card.nextReviewAt ?? card.dueAt; return dueAt !== null && dueAt !== undefined && dueAt <= Date.now(); }).length;

  const start = () => {
    const picked = pickFlashcards(filtered, 20);
    if (!picked.length) {
      setMessage("条件に合うカードがありません。フィルターを変えてください。");
      return;
    }
    setQueue(picked);
    setIndex(0);
    setFlipped(false);
    setMessage("");
    onSessionStart();
  };

  const saveCustom = () => {
    if (!front.trim() || !back.trim()) {
      setMessage("表面と裏面を入力してください。");
      return;
    }
    if (editingId) {
      setCards((current) =>
        current.map((card) =>
          card.id === editingId
            ? {
                ...card,
                front: front.trim(),
                back: back.trim(),
                unit: unit.trim() || "自作カード",
                subject: customSubject,
                imageDataUrl: cardImage,
                updatedAt: Date.now()
              }
            : card
        )
      );
      setMessage("カードを更新しました。");
    } else {
      const now = Date.now();
      setCards((current) => [
        {
          id: createId("card"),
          subject: customSubject,
          unit: unit.trim() || "自作カード",
          front: front.trim(),
          back: back.trim(),
          explanation: "",
          source: "custom",
          status: "new",
          level: 0,
          reviews: 0,
          dueAt: null,
          lastReviewedAt: null,
          createdAt: now,
          updatedAt: now,
          imageDataUrl: cardImage
        },
        ...current
      ]);
      setMessage("自作カードを追加しました。");
    }
    setEditingId(null);
    setFront("");
    setBack("");
    setUnit("自作カード");
    setCardImage(undefined);
  };

  const speak = (text: string) => {
    if (!speechSupported) {
      setMessage("このブラウザは音声読み上げに対応していません。");
      return;
    }
    window.speechSynthesis.cancel();
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = /[A-Za-z]/.test(text) && !/[ぁ-んァ-ヶ一-龠]/.test(text) ? "en-US" : "ja-JP";
    window.speechSynthesis.speak(utterance);
  };

  if (queue) {
    if (index >= queue.length) {
      return (
        <Card className="text-center">
          <h2 className="text-2xl font-black text-slate-950 dark:text-white">カード確認完了</h2>
          <p className="mt-2 text-slate-600 dark:text-slate-300">
            {queue.length}枚を確認しました。次回期限は分類ごとに保存されています。
          </p>
          <div className="mt-6 flex flex-wrap justify-center gap-3">
            <Button onClick={start}>もう一度</Button>
            <Button variant="secondary" onClick={() => setQueue(null)}>
              カードメニューへ戻る
            </Button>
          </div>
        </Card>
      );
    }
    const card = queue[index];
    const classify = (rating: SrsRating) => {
      const updated = rateFlashcard(card, rating);
      setCards((current) => current.map((item) => (item.id === card.id ? updated : item)));
      onReview(card.id, updated.reviews);
      setFlipped(false);
      setIndex((current) => current + 1);
    };
    return (
      <Card>
        <div className="flex flex-wrap justify-between gap-2 text-sm font-black text-slate-500 dark:text-slate-400">
          <span>
            {index + 1} / {queue.length}
          </span>
          <span>
            {card.deckName ? `${card.deckName}・` : ""}
            {card.subject === "other" ? "その他" : subjectById[card.subject].name}・{card.unit}・
            {statusLabels[card.status]}
          </span>
        </div>
        <button
          type="button"
          onClick={() => setFlipped((value) => !value)}
          className="mt-5 grid min-h-64 w-full place-items-center rounded-3xl bg-blue-50 p-6 text-center transition hover:bg-blue-100 dark:bg-slate-800 dark:hover:bg-slate-700"
        >
          <span>
            <span className="block text-xs font-black tracking-wide text-brand-600 dark:text-blue-300">
              {flipped ? "裏面" : "表面（押してめくる）"}
            </span>
            <span className="mt-3 block break-words text-2xl font-black leading-relaxed text-slate-950 dark:text-white">
              {flipped ? card.back : card.front}
            </span>
            {card.reading ? (
              <span className="mt-2 block text-sm font-bold text-slate-500 dark:text-slate-400">
                {card.reading}
              </span>
            ) : null}
            {flipped && card.explanation ? (
              <span className="mt-4 block leading-7 text-slate-600 dark:text-slate-300">
                {card.explanation}
              </span>
            ) : null}
          </span>
        </button>
        <div className="mt-4 flex flex-wrap gap-3">
          <Button variant="secondary" onClick={() => speak(flipped ? card.back : card.front)}>
            音声で読む
          </Button>
          <Button variant="ghost" onClick={() => setQueue(null)}>
            終わる
          </Button>
        </div>
        {flipped ? (
          <div className="sticky bottom-24 z-10 mt-5 grid grid-cols-2 gap-2 rounded-3xl bg-white/95 p-2 shadow-lg ring-1 ring-blue-100 dark:bg-slate-900/95 dark:ring-slate-800 sm:grid-cols-4 lg:bottom-4">
            {(["again", "hard", "good", "easy"] as SrsRating[]).map((rating) => (
              <Button
                key={rating}
                variant={rating === "again" ? "danger" : rating === "good" || rating === "easy" ? "primary" : "secondary"}
                className="min-h-12 px-2"
                onClick={() => classify(rating)}
              >
                {SRS_RATING_LABELS[rating]}
              </Button>
            ))}
          </div>
        ) : (
          <p className="mt-4 text-sm font-semibold text-slate-500 dark:text-slate-400">
            答えを思い出してからカードをめくってください。
          </p>
        )}
        {message ? <p className="mt-3 font-bold text-amber-700 dark:text-amber-300">{message}</p> : null}
      </Card>
    );
  }

  return (
    <div className="space-y-4">
      <Card>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="text-xl font-black text-slate-950 dark:text-white">暗記カード</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
              英単語帳・漢字帳・重要用語集の専用デッキ、教材{questions.length}問のカード、自作カードを使えます。苦手・期限到来を優先します。
            </p>
          </div>
          <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
            覚えた {mastered}/{cards.length}・今日の復習 {due}枚
          </span>
        </div>
        <div className="mt-4">
          <ProgressBar value={percent(mastered, cards.length)} label="暗記進捗" />
        </div>
        <p className="mb-2 mt-6 text-sm font-black">デッキ</p>
        <div className="flex flex-wrap gap-2">
          <button type="button" aria-pressed={deck === "all"} onClick={() => setDeck("all")} className={chipClass(deck === "all")}>
            すべて（{cards.length}枚）
          </button>
          {deckDefinitions.map((definition) => (
            <button
              key={definition.id}
              type="button"
              aria-pressed={deck === definition.id}
              onClick={() => setDeck(definition.id)}
              className={chipClass(deck === definition.id)}
            >
              {definition.name}（{cards.filter((card) => card.deckId === definition.id).length}枚）
            </button>
          ))}
          <button type="button" aria-pressed={deck === "custom"} onClick={() => setDeck("custom")} className={chipClass(deck === "custom")}>
            自作（{cards.filter((card) => card.source === "custom").length}枚）
          </button>
        </div>
        <p className="mb-2 mt-6 text-sm font-black">教科</p>
        <div className="flex flex-wrap gap-2">
          <button type="button" onClick={() => setSubject("all")} className={chipClass(subject === "all")}>
            すべて
          </button>
          {subjects.map((item) => (
            <button
              key={item.id}
              type="button"
              onClick={() => setSubject(item.id)}
              className={chipClass(subject === item.id)}
            >
              {item.name}
            </button>
          ))}
          <button
            type="button"
            onClick={() => setSubject("other")}
            className={chipClass(subject === "other")}
          >
            その他
          </button>
        </div>
        <p className="mb-2 mt-5 text-sm font-black">分類</p>
        <div className="flex flex-wrap gap-2">
          {(
            [
              ["all", "すべて"],
              ["due", "復習期限"],
              ["weak", "苦手"],
              ["learning", "まだ"],
              ["new", "未確認"],
              ["mastered", "覚えた"]
            ] as const
          ).map(([value, label]) => (
            <button
              key={value}
              type="button"
              onClick={() => setStatus(value)}
              className={chipClass(status === value)}
            >
              {label}
            </button>
          ))}
        </div>
        {message ? <p className="mt-4 font-bold text-amber-700 dark:text-amber-300">{message}</p> : null}
        <Button className="mt-6" onClick={start}>
          ランダム優先で{Math.min(20, filtered.length)}枚はじめる
        </Button>
        <p className="mt-3 text-sm text-slate-500 dark:text-slate-400">
          音声読み上げ：{speechSupported ? "このブラウザで利用できます" : "このブラウザでは未対応です"}
          。画像は端末内プレビュー・保存のみで、クラウド保存はStorage設定待ちです。
        </p>
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">
          {editingId ? "自作カードを編集" : "自作カードを追加"}
        </h2>
        <div className="mt-4 grid gap-4 sm:grid-cols-2">
          <label className="block">
            <span className="text-sm font-black">表面</span>
            <input value={front} onChange={(event) => setFront(event.target.value)} className={inputClass} placeholder="例：apple" />
          </label>
          <label className="block">
            <span className="text-sm font-black">裏面</span>
            <input value={back} onChange={(event) => setBack(event.target.value)} className={inputClass} placeholder="例：りんご" />
          </label>
          <label className="block">
            <span className="text-sm font-black">教科</span>
            <select
              value={customSubject}
              onChange={(event) => setCustomSubject(event.target.value as SubjectId | "other")}
              className={inputClass}
            >
              {subjects.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
              <option value="other">その他</option>
            </select>
          </label>
          <label className="block">
            <span className="text-sm font-black">単元・分類</span>
            <input value={unit} onChange={(event) => setUnit(event.target.value)} className={inputClass} />
          </label>
        </div>
        <div className="mt-4"><LocalImagePicker label="画像付き暗記" value={cardImage} onChange={setCardImage} /></div>
        <div className="mt-4 flex flex-wrap gap-3">
          <Button onClick={saveCustom}>{editingId ? "更新する" : "追加する"}</Button>
          {editingId ? (
            <Button
              variant="ghost"
              onClick={() => {
                setEditingId(null);
                setFront("");
                setBack("");
              }}
            >
              編集をやめる
            </Button>
          ) : null}
        </div>

        <div className="mt-6 space-y-3">
          {cards.filter((card) => card.source === "custom").length === 0 ? (
            <EmptyState title="自作カードはまだありません" description="英単語、漢字、重要用語などを追加できます。" />
          ) : (
            cards
              .filter((card) => card.source === "custom")
              .map((card) => (
                <article
                  key={card.id}
                  className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-blue-100 p-4 dark:border-slate-800"
                >
                  <div className="min-w-0">
                    <p className="break-words font-black text-slate-900 dark:text-white">
                      {card.front} → {card.back}
                    </p>
                    <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
                      {card.unit}・{statusLabels[card.status]}
                    </p>
                    {card.imageDataUrl ? <img src={card.imageDataUrl} alt="暗記カード画像" className="mt-3 max-h-40 rounded-2xl object-contain" /> : null}
                  </div>
                  <div className="flex gap-2">
                    <Button
                      variant="secondary"
                      onClick={() => {
                        setEditingId(card.id);
                        setFront(card.front);
                        setBack(card.back);
                        setUnit(card.unit);
                        setCustomSubject(card.subject);
                        setCardImage(card.imageDataUrl);
                      }}
                    >
                      編集
                    </Button>
                    <Button
                      variant="danger"
                      onClick={() => {
                        if (window.confirm("この自作カードを削除しますか？")) {
                          setCards((current) => current.filter((item) => item.id !== card.id));
                        }
                      }}
                    >
                      削除
                    </Button>
                  </div>
                </article>
              ))
          )}
        </div>
      </Card>
    </div>
  );
}

export function NotesPanel({ onCreated }: { onCreated: (noteId: string) => void }) {
  const [notes, setNotes] = useState<StudyNote[]>(() => loadNotes());
  const [query, setQuery] = useState("");
  const [subjectFilter, setSubjectFilter] = useState("all");
  const [tagFilter, setTagFilter] = useState("");
  const [editingId, setEditingId] = useState<string | null>(null);
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [subject, setSubject] = useState<SubjectId | "other">("math");
  const [tags, setTags] = useState("");
  const [favorite, setFavorite] = useState(false);
  const [important, setImportant] = useState(false);
  const [noteImage, setNoteImage] = useState<string | undefined>(undefined);
  const [message, setMessage] = useState("");

  useEffect(() => {
    saveNotes(notes);
  }, [notes]);

  const allTags = useMemo(
    () => Array.from(new Set(notes.flatMap((note) => note.tags))).sort(),
    [notes]
  );
  const filtered = useMemo(
    () => filterNotes(notes, query, subjectFilter, tagFilter),
    [notes, query, subjectFilter, tagFilter]
  );

  const resetForm = () => {
    setEditingId(null);
    setTitle("");
    setBody("");
    setTags("");
    setFavorite(false);
    setImportant(false);
    setNoteImage(undefined);
  };

  const save = () => {
    if (!title.trim() || !body.trim()) {
      setMessage("タイトルと本文を入力してください。");
      return;
    }
    const parsedTags = Array.from(
      new Set(tags.split(/[,、\s]+/).map((tag) => tag.trim()).filter(Boolean))
    ).slice(0, 10);
    const now = Date.now();
    if (editingId) {
      setNotes((current) =>
        current.map((note) =>
          note.id === editingId
            ? {
                ...note,
                title: title.trim(),
                body: body.trim(),
                subject,
                tags: parsedTags,
                favorite,
                important,
                imageDataUrl: noteImage,
                updatedAt: now
              }
            : note
        )
      );
      setMessage("ノートを更新しました。");
    } else {
      const note: StudyNote = {
        id: createId("note"),
        title: title.trim(),
        body: body.trim(),
        subject,
        tags: parsedTags,
        favorite,
        important,
        imageDataUrl: noteImage,
        createdAt: now,
        updatedAt: now
      };
      setNotes((current) => [note, ...current]);
      onCreated(note.id);
      setMessage("ノートを作成しました。この端末に保存されています。");
    }
    resetForm();
  };

  return (
    <div className="space-y-4">
      <Card>
        <h2 className="text-xl font-black text-slate-950 dark:text-white">学習ノート</h2>
        <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
          教科・タグ・お気に入り・重要マークで整理できます。画像は端末内プレビュー・保存のみで、クラウド保存はStorage設定待ちです。
        </p>
        <div className="mt-5 grid gap-4">
          <label className="block">
            <span className="text-sm font-black">タイトル</span>
            <input value={title} onChange={(event) => setTitle(event.target.value)} className={inputClass} placeholder="例：因数分解の手順" />
          </label>
          <label className="block">
            <span className="text-sm font-black">本文</span>
            <textarea
              value={body}
              onChange={(event) => setBody(event.target.value)}
              rows={6}
              className={`${inputClass} resize-y leading-7`}
              placeholder="覚えたいこと、間違えた理由、解き方など"
            />
          </label>
          <div className="grid gap-4 sm:grid-cols-2">
            <label className="block">
              <span className="text-sm font-black">教科</span>
              <select
                value={subject}
                onChange={(event) => setSubject(event.target.value as SubjectId | "other")}
                className={inputClass}
              >
                {subjects.map((item) => (
                  <option key={item.id} value={item.id}>
                    {item.name}
                  </option>
                ))}
                <option value="other">その他</option>
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">タグ（空白かカンマ区切り）</span>
              <input value={tags} onChange={(event) => setTags(event.target.value)} className={inputClass} placeholder="重要 テスト前" />
            </label>
          </div>
          <div className="flex flex-wrap gap-4">
            <label className="flex items-center gap-2 font-bold">
              <input type="checkbox" checked={favorite} onChange={(event) => setFavorite(event.target.checked)} />
              お気に入り
            </label>
            <label className="flex items-center gap-2 font-bold">
              <input type="checkbox" checked={important} onChange={(event) => setImportant(event.target.checked)} />
              重要事項
            </label>
          </div>
          <LocalImagePicker label="ノート画像添付" value={noteImage} onChange={setNoteImage} />
          <div className="flex flex-wrap gap-3">
            <Button onClick={save}>{editingId ? "ノートを更新" : "ノートを作成"}</Button>
            {editingId ? (
              <Button variant="ghost" onClick={resetForm}>
                編集をやめる
              </Button>
            ) : null}
          </div>
          {message ? <p className="font-bold text-brand-700 dark:text-blue-200">{message}</p> : null}
        </div>
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">ノート検索</h2>
        <div className="mt-4 grid gap-3 sm:grid-cols-3">
          <input
            value={query}
            onChange={(event) => setQuery(event.target.value)}
            className={inputClass}
            placeholder="キーワード検索"
            aria-label="ノート検索"
          />
          <select
            value={subjectFilter}
            onChange={(event) => setSubjectFilter(event.target.value)}
            className={inputClass}
            aria-label="教科フィルター"
          >
            <option value="all">すべての教科</option>
            {subjects.map((item) => (
              <option key={item.id} value={item.id}>
                {item.name}
              </option>
            ))}
            <option value="other">その他</option>
          </select>
          <select
            value={tagFilter}
            onChange={(event) => setTagFilter(event.target.value)}
            className={inputClass}
            aria-label="タグフィルター"
          >
            <option value="">すべてのタグ</option>
            {allTags.map((tag) => (
              <option key={tag} value={tag}>
                {tag}
              </option>
            ))}
          </select>
        </div>

        <div className="mt-5 space-y-3">
          {filtered.length === 0 ? (
            <EmptyState title="ノートがありません" description="条件を変えるか、新しいノートを作成してください。" />
          ) : (
            filtered.map((note) => (
              <article key={note.id} className="rounded-2xl border border-blue-100 p-4 dark:border-slate-800">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="min-w-0">
                    <h3 className="break-words font-black text-slate-950 dark:text-white">
                      {note.important ? "★ " : ""}
                      {note.favorite ? "♥ " : ""}
                      {note.title}
                    </h3>
                    <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
                      {note.subject === "other" ? "その他" : subjectById[note.subject].name}
                      {note.tags.length ? `・${note.tags.join(" / ")}` : ""}
                    </p>
                  </div>
                  <div className="flex gap-2">
                    <Button
                      variant="secondary"
                      onClick={() => {
                        setEditingId(note.id);
                        setTitle(note.title);
                        setBody(note.body);
                        setSubject(note.subject);
                        setTags(note.tags.join(" "));
                        setFavorite(note.favorite);
                        setImportant(note.important);
                        setNoteImage(note.imageDataUrl);
                        window.scrollTo({ top: 0, behavior: "smooth" });
                      }}
                    >
                      編集
                    </Button>
                    <Button
                      variant="danger"
                      onClick={() => {
                        if (window.confirm("このノートを削除しますか？")) {
                          setNotes((current) => current.filter((item) => item.id !== note.id));
                        }
                      }}
                    >
                      削除
                    </Button>
                  </div>
                </div>
                <p className="mt-3 whitespace-pre-line break-words leading-7 text-slate-700 dark:text-slate-200">
                  {note.body}
                </p>
                {note.imageDataUrl ? <img src={note.imageDataUrl} alt="ノート添付画像" className="mt-3 max-h-64 w-full rounded-2xl object-contain" /> : null}
              </article>
            ))
          )}
        </div>
      </Card>
    </div>
  );
}
