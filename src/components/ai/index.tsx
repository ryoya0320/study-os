import { useMemo, useState } from "react";
import { Button, Card } from "../common";
import {
  buildMockExam,
  examConsultResult,
  explainQuestion,
  explainTopic,
  generateTutorQuestions,
  generatedFormatLabels,
  hintForQuestion,
  learningAnalysis,
  questions,
  studyPlanResult,
  subjectById,
  subjects,
  summarizeText,
  tutorModes,
  tutorStats,
  unitsForSubject,
  writingResult,
  type AdvancedTutorResult,
  type GeneratedFormat,
  type TutorModeId
} from "../../lib";
import {
  loadExtras,
  loadNotes,
  loadProfile,
  saveExtras,
  saveNotes
} from "../../services/storage";
import type { Difficulty, LocalExtras, Question, StudyState, SubjectId } from "../../types";
import { createId, shuffle } from "../../utils";

const inputClass =
  "mt-2 w-full min-w-0 rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";
const chipClass = (active: boolean) =>
  `rounded-full px-3 py-2 text-sm font-black transition ${
    active
      ? "bg-brand-600 text-white"
      : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
  }`;

export function AiConnectionPanel({ studyState }: { studyState: StudyState }) {
  const [mode, setMode] = useState<TutorModeId>("question");
  const [input, setInput] = useState("");
  const [result, setResult] = useState<AdvancedTutorResult | null>(null);
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [extras, setExtras] = useState<LocalExtras>(() => loadExtras());
  const [lastHistoryId, setLastHistoryId] = useState<string | null>(null);

  const [subject, setSubject] = useState<SubjectId>("math");
  const [unit, setUnit] = useState(unitsForSubject("math")[0] ?? "");
  const [difficulty, setDifficulty] = useState<Difficulty>("standard");
  const [format, setFormat] = useState<GeneratedFormat>("choice");
  const [count, setCount] = useState(5);
  const [generated, setGenerated] = useState<Question[]>([]);
  const [generatedSelected, setGeneratedSelected] = useState<Record<string, string>>({});

  const [writingKind, setWritingKind] = useState<"japanese" | "english">("english");
  const [keywords, setKeywords] = useState("");
  const [selfScore, setSelfScore] = useState("");
  const [planDays, setPlanDays] = useState(7);
  const [planMinutes, setPlanMinutes] = useState(30);
  const [mockCount, setMockCount] = useState(20);
  const [mockMinutes, setMockMinutes] = useState(30);
  const [weakRatio, setWeakRatio] = useState(50);
  const [mockSubject, setMockSubject] = useState<SubjectId | "all">("all");
  const [mockQuestions, setMockQuestions] = useState<Question[]>([]);

  const units = useMemo(() => unitsForSubject(subject), [subject]);
  const generatedChoices = useMemo(
    () => Object.fromEntries(generated.map((question) => [question.id, shuffle(question.choices)])),
    [generated]
  );
  const stats = tutorStats(extras.tutorHistory);
  const targetQuestion = useMemo(
    () =>
      questions.find((question) => studyState.answers[question.id]?.lastWrong) ??
      questions.find((question) => !studyState.answers[question.id]) ??
      questions[0],
    [studyState]
  );

  const persistExtras = (next: LocalExtras) => {
    setExtras(next);
    saveExtras(next);
  };

  const recordHistory = (
    nextMode: TutorModeId,
    title: string,
    preview: string,
    historyError?: string
  ) => {
    const entry = {
      id: createId("tutor"),
      mode: nextMode,
      title,
      inputPreview: preview.slice(0, 120),
      createdAt: Date.now(),
      rating: null,
      ...(historyError ? { error: historyError } : {})
    };
    const current = loadExtras();
    persistExtras({ ...current, tutorHistory: [entry, ...current.tutorHistory].slice(0, 200) });
    setLastHistoryId(entry.id);
    return entry.id;
  };

  const run = (nextMode: TutorModeId = mode) => {
    setError("");
    setMessage("");
    try {
      let next: AdvancedTutorResult;
      if (nextMode === "question") {
        if (!input.trim()) throw new Error("単元名やキーワードを入力してください。");
        const base = explainTopic(input);
        next = { ...base, title: base.unsupported ? base.title : `通常質問：${base.title}` };
      } else if (nextMode === "explain") {
        next = input.trim() ? explainTopic(input) : explainQuestion(targetQuestion);
      } else if (nextMode === "hint") {
        const hint = hintForQuestion(targetQuestion);
        next = {
          ...hint,
          sections: [
            { heading: "対象の問題", lines: [`${subjectById[targetQuestion.subject].name}・${targetQuestion.unit}：${targetQuestion.prompt}`] },
            { heading: "ヒント", lines: hint.body }
          ]
        };
      } else if (nextMode === "generate") {
        const items = generateTutorQuestions({
          subject,
          unit,
          difficulty,
          format,
          count,
          seed: Date.now()
        });
        setGenerated(items);
        setGeneratedSelected({});
        next = {
          title: "テンプレート問題を作成しました",
          body: [],
          sections: [
            {
              heading: "生成条件",
              lines: [
                `${subjectById[subject].name}・${unit || "全単元"}・${difficulty}・${generatedFormatLabels[format]}・${items.length}問`,
                "教材データと決定的テンプレートで作成しています。外部AIや無料外部APIは使っていません。",
                "下で答えるか、演習・問題セットへ追加できます。"
              ]
            }
          ],
          relatedQuestions: items
        };
      } else if (nextMode === "writing") {
        next = writingResult(
          input,
          writingKind,
          keywords.split(/[,、\s]+/).map((item) => item.trim()).filter(Boolean)
        );
        if (selfScore.trim()) {
          next.sections.push({ heading: "あなたの自己採点メモ", lines: [selfScore.trim()] });
        }
      } else if (nextMode === "weakness") {
        next = learningAnalysis(studyState, loadExtras());
      } else if (nextMode === "plan") {
        next = studyPlanResult(studyState, planDays, planMinutes);
      } else if (nextMode === "mock") {
        const plan = buildMockExam(studyState, {
          count: mockCount,
          minutes: mockMinutes,
          weakRatio,
          subject: mockSubject,
          generated: loadExtras().generatedQuestions,
          seed: Date.now()
        });
        setMockQuestions(plan.questions);
        next = plan.result;
      } else if (nextMode === "summary") {
        if (!input.trim()) throw new Error("要約したい文章を入力してください。");
        const summary = summarizeText(input);
        next = {
          title: summary.title,
          body: [],
          sections: [
            { heading: "抽出要約", lines: summary.summary.length ? summary.summary : ["要約できる文が見つかりませんでした。"] },
            { heading: "重要語", lines: [summary.keywords.join("、") || "抽出できませんでした"] },
            { heading: "箇条書き", lines: summary.bullets },
            { heading: "ノート化", lines: ["下のボタンで、見出し・重要語・元の文章を含むノートとして端末内へ保存できます。"] }
          ],
          relatedQuestions: []
        };
      } else {
        next = examConsultResult(studyState, loadProfile(), loadExtras());
      }
      setResult(next);
      recordHistory(nextMode, next.title, input || next.title);
    } catch (caught) {
      const text = caught instanceof Error ? caught.message : "家庭教師の処理でエラーが発生しました。";
      setError(text);
      setResult(null);
      recordHistory(nextMode, "エラー", input, text);
    }
  };

  const selectMode = (nextMode: TutorModeId) => {
    setMode(nextMode);
    setError("");
    setMessage("");
    if (["hint", "weakness", "plan", "exam"].includes(nextMode)) {
      // 状態更新後に実行するため、対象モードを明示して即時処理する
      window.setTimeout(() => run(nextMode), 0);
    } else {
      setResult(null);
    }
  };

  const rate = (rating: 1 | -1) => {
    if (!lastHistoryId) return;
    const current = loadExtras();
    persistExtras({
      ...current,
      tutorHistory: current.tutorHistory.map((entry) =>
        entry.id === lastHistoryId ? { ...entry, rating } : entry
      )
    });
    setMessage(rating === 1 ? "「役立った」と評価を保存しました。" : "「違う・役立たなかった」と評価を保存しました。");
  };

  const addGeneratedToPractice = () => {
    if (!generated.length) return;
    const current = loadExtras();
    const merged = [
      ...generated,
      ...current.generatedQuestions.filter((item) => !generated.some((q) => q.id === item.id))
    ].slice(0, 300);
    persistExtras({ ...current, generatedQuestions: merged });
    setMessage("生成問題を演習・検索へ追加しました。学習画面の四択や検索・セットで使えます。");
  };

  const addQuestionsToSet = (
    items: Question[],
    name: string,
    mock?: { minutes: number; subject: SubjectId | "all" }
  ): string => {
    if (!items.length) return "";
    const current = loadExtras();
    const generatedOnly = items.filter((item) => item.source === "template");
    const mergedGenerated = [
      ...generatedOnly,
      ...current.generatedQuestions.filter((item) => !generatedOnly.some((q) => q.id === item.id))
    ].slice(0, 300);
    const existing = current.questionSets.find((set) => set.name === name);
    const questionSets = existing
      ? current.questionSets.map((set) =>
          set.id === existing.id
            ? {
                ...set,
                questionIds: items.map((q) => q.id),
                kind: mock ? ("mock" as const) : set.kind,
                minutes: mock?.minutes ?? set.minutes,
                subject: mock?.subject ?? set.subject,
                updatedAt: Date.now()
              }
            : set
        )
      : [
          {
            id: createId("set"),
            name,
            questionIds: items.map((q) => q.id),
            kind: mock ? ("mock" as const) : ("set" as const),
            minutes: mock?.minutes,
            subject: mock?.subject,
            createdAt: Date.now(),
            updatedAt: Date.now()
          },
          ...current.questionSets
        ];
    persistExtras({ ...current, generatedQuestions: mergedGenerated, questionSets });
    setMessage(
      mock
        ? `模試セット「${name}」（${items.length}問・制限${mock.minutes}分）を保存しました。そのまま時間付きで受けられます。`
        : `問題セット「${name}」へ${items.length}問を追加しました。学習画面の検索・セットから開始できます。`
    );
    return questionSets[0]?.id ?? existing?.id ?? "";
  };

  const saveSummaryNote = () => {
    if (!input.trim()) return;
    const summary = summarizeText(input);
    const now = Date.now();
    saveNotes([
      {
        id: createId("note"),
        title: summary.title,
        body: summary.noteBody,
        subject: "other",
        tags: ["要約", ...summary.keywords.slice(0, 3)],
        favorite: false,
        important: true,
        createdAt: now,
        updatedAt: now
      },
      ...loadNotes()
    ]);
    setMessage("要約ノートを端末内へ保存しました。学習画面のノートで確認できます。");
  };

  const clearHistory = () => {
    const current = loadExtras();
    persistExtras({ ...current, tutorHistory: [] });
    setLastHistoryId(null);
    setMessage("家庭教師履歴をこの端末から消しました。");
  };

  return (
    <div className="space-y-4">
      <Card className="border-blue-200 bg-blue-50/70 dark:border-blue-900 dark:bg-blue-950/30">
        <span className="rounded-full bg-brand-600 px-3 py-1 text-xs font-black text-white">完全無料・端末内</span>
        <h2 className="mt-3 text-xl font-black text-slate-950 dark:text-white">10モードのルールベース家庭教師</h2>
        <p className="mt-2 leading-7 text-slate-700 dark:text-slate-200">
          外部AI API、APIキー購入、従量課金、無料外部APIへの依存はありません。教材データ、テンプレート、採点基準、
          学習記録の決定的計算だけで処理し、質問文や個人情報を外部へ送信しません。
        </p>
        <p className="mt-2 text-sm font-semibold leading-6 text-slate-500 dark:text-slate-400">
          自由文を生成するAIではありません。対応できない質問は推測せず、未対応として表示します。
        </p>
        <div className="mt-4 grid grid-cols-2 gap-2 text-center text-sm font-black sm:grid-cols-4">
          <div className="rounded-2xl bg-white p-3 dark:bg-slate-900">実行 {stats.total}回</div>
          <div className="rounded-2xl bg-white p-3 dark:bg-slate-900">役立った {stats.helpful}</div>
          <div className="rounded-2xl bg-white p-3 dark:bg-slate-900">違う {stats.notHelpful}</div>
          <div className="rounded-2xl bg-white p-3 dark:bg-slate-900">エラー {stats.errors}</div>
        </div>
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">家庭教師モード</h2>
        <div className="mt-4 flex flex-wrap gap-2">
          {tutorModes.map((item) => (
            <button key={item.id} type="button" onClick={() => selectMode(item.id)} className={chipClass(mode === item.id)}>
              {item.label}
            </button>
          ))}
        </div>
        <p className="mt-3 text-sm font-semibold text-slate-500 dark:text-slate-400">
          {tutorModes.find((item) => item.id === mode)?.description}
        </p>

        {["question", "explain", "writing", "summary"].includes(mode) ? (
          <label className="mt-5 block">
            <span className="text-sm font-black">
              {mode === "writing" ? "記述・英作文" : mode === "summary" ? "要約したい文章" : "単元名・キーワード・質問"}
            </span>
            <textarea
              value={input}
              onChange={(event) => setInput(event.target.value)}
              rows={mode === "summary" || mode === "writing" ? 8 : 4}
              placeholder={
                mode === "writing"
                  ? "ここに文章を書いてください。外部へ送信されません。"
                  : mode === "summary"
                    ? "教科書やノートの文章を貼り付けてください。外部へ送信されません。"
                    : "例：因数分解のやり方が分からない"
              }
              className={`${inputClass} resize-y leading-7`}
            />
          </label>
        ) : null}

        {mode === "writing" ? (
          <div className="mt-4 grid gap-3 sm:grid-cols-3">
            <label className="block">
              <span className="text-sm font-black">種類</span>
              <select value={writingKind} onChange={(event) => setWritingKind(event.target.value as "japanese" | "english")} className={inputClass}>
                <option value="english">英作文</option>
                <option value="japanese">国語・記述</option>
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">指定キーワード</span>
              <input value={keywords} onChange={(event) => setKeywords(event.target.value)} placeholder="because, example" className={inputClass} />
            </label>
            <label className="block">
              <span className="text-sm font-black">自己採点メモ</span>
              <input value={selfScore} onChange={(event) => setSelfScore(event.target.value)} placeholder="例：結論は書けたが理由が弱い" className={inputClass} />
            </label>
          </div>
        ) : null}

        {mode === "generate" ? (
          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
            <label className="block">
              <span className="text-sm font-black">教科</span>
              <select
                value={subject}
                onChange={(event) => {
                  const next = event.target.value as SubjectId;
                  setSubject(next);
                  setUnit(unitsForSubject(next)[0] ?? "");
                }}
                className={inputClass}
              >
                {subjects.map((item) => <option key={item.id} value={item.id}>{item.name}</option>)}
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">単元</span>
              <select value={unit} onChange={(event) => setUnit(event.target.value)} className={inputClass}>
                <option value="">全単元</option>
                {units.map((item) => <option key={item} value={item}>{item}</option>)}
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">難易度</span>
              <select value={difficulty} onChange={(event) => setDifficulty(event.target.value as Difficulty)} className={inputClass}>
                <option value="easy">やさしい</option>
                <option value="standard">標準</option>
                <option value="hard">むずかしい</option>
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">形式</span>
              <select value={format} onChange={(event) => setFormat(event.target.value as GeneratedFormat)} className={inputClass}>
                {(Object.keys(generatedFormatLabels) as GeneratedFormat[]).map((item) => (
                  <option key={item} value={item}>{generatedFormatLabels[item]}</option>
                ))}
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">問題数</span>
              <input type="number" min={1} max={20} value={count} onChange={(event) => setCount(Number(event.target.value))} className={inputClass} />
            </label>
          </div>
        ) : null}

        {mode === "plan" ? (
          <div className="mt-5 grid gap-3 sm:grid-cols-2">
            <label className="block">
              <span className="text-sm font-black">日数</span>
              <input type="number" min={1} max={30} value={planDays} onChange={(event) => setPlanDays(Number(event.target.value))} className={inputClass} />
            </label>
            <label className="block">
              <span className="text-sm font-black">1日の分数</span>
              <input type="number" min={5} max={300} step={5} value={planMinutes} onChange={(event) => setPlanMinutes(Number(event.target.value))} className={inputClass} />
            </label>
          </div>
        ) : null}

        {mode === "mock" ? (
          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <label className="block">
              <span className="text-sm font-black">教科配分</span>
              <select value={mockSubject} onChange={(event) => setMockSubject(event.target.value as SubjectId | "all")} className={inputClass}>
                <option value="all">5教科均等</option>
                {subjects.map((item) => <option key={item.id} value={item.id}>{item.name}だけ</option>)}
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black">問題数</span>
              <input type="number" min={5} max={50} value={mockCount} onChange={(event) => setMockCount(Number(event.target.value))} className={inputClass} />
            </label>
            <label className="block">
              <span className="text-sm font-black">制限時間（分）</span>
              <input type="number" min={5} max={180} value={mockMinutes} onChange={(event) => setMockMinutes(Number(event.target.value))} className={inputClass} />
            </label>
            <label className="block">
              <span className="text-sm font-black">弱点配分（%）</span>
              <input type="number" min={0} max={100} step={10} value={weakRatio} onChange={(event) => setWeakRatio(Number(event.target.value))} className={inputClass} />
            </label>
          </div>
        ) : null}

        <div className="mt-5 flex flex-wrap gap-3">
          <Button onClick={() => run(mode)}>
            {mode === "generate" ? "問題を作成する" : mode === "mock" ? "模擬試験を作成する" : "端末内で実行する"}
          </Button>
          {mode === "hint" ? (
            <Button variant="secondary" onClick={() => { window.location.hash = `/learning?subject=${targetQuestion.subject}`; }}>
              この教科を練習する
            </Button>
          ) : null}
          {mode === "summary" && result ? (
            <Button variant="secondary" onClick={saveSummaryNote}>要約をノートに保存</Button>
          ) : null}
          {mode === "generate" && generated.length ? (
            <>
              <Button variant="secondary" onClick={addGeneratedToPractice}>演習・検索へ追加</Button>
              <Button variant="secondary" onClick={() => addQuestionsToSet(generated, "家庭教師生成問題")}>問題セットへ追加</Button>
            </>
          ) : null}
          {mode === "mock" && mockQuestions.length ? (
            <>
              <Button
                onClick={() => {
                  const setId = addQuestionsToSet(
                    mockQuestions,
                    `家庭教師模試 ${new Date().toLocaleDateString("ja-JP")}`,
                    { minutes: mockMinutes, subject: mockSubject }
                  );
                  if (setId) window.location.hash = `/learning?tab=formats&format=mock&set=${setId}`;
                }}
              >
                この模試を制限{mockMinutes}分で受ける
              </Button>
              <Button
                variant="secondary"
                onClick={() =>
                  addQuestionsToSet(
                    mockQuestions,
                    `家庭教師模試 ${new Date().toLocaleDateString("ja-JP")}`,
                    { minutes: mockMinutes, subject: mockSubject }
                  )
                }
              >
                模試セットに保存だけする
              </Button>
            </>
          ) : null}
        </div>

        {error ? (
          <p className="mt-4 rounded-2xl bg-rose-50 p-4 font-bold leading-7 text-rose-800 dark:bg-rose-950/40 dark:text-rose-100">
            エラー：{error}
          </p>
        ) : null}
        {message ? (
          <p className="mt-4 rounded-2xl bg-emerald-50 p-4 font-bold leading-7 text-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-100">
            {message}
          </p>
        ) : null}

        {result ? (
          <article className="mt-6 rounded-3xl border border-blue-100 bg-white p-5 dark:border-slate-800 dark:bg-slate-950">
            <h3 className="text-lg font-black text-slate-950 dark:text-white">{result.title}</h3>
            <div className="mt-4 space-y-5">
              {result.sections.map((section) => (
                <section key={section.heading}>
                  <h4 className="font-black text-brand-700 dark:text-blue-200">{section.heading}</h4>
                  <div className="mt-2 space-y-2 leading-7 text-slate-700 dark:text-slate-200">
                    {section.lines.map((line, index) => <p key={`${section.heading}-${index}`}>{line}</p>)}
                  </div>
                </section>
              ))}
            </div>

            {mode === "generate" && generated.length ? (
              <div className="mt-6 space-y-4">
                {generated.map((question, questionIndex) => {
                  const selected = generatedSelected[question.id];
                  return (
                    <div key={question.id} className="rounded-3xl bg-blue-50 p-4 dark:bg-slate-800">
                      <p className="text-xs font-black text-brand-700 dark:text-blue-200">
                        {questionIndex + 1}. {subjectById[question.subject].name}・{question.unit}・{question.difficulty}・{generatedFormatLabels[question.format ?? "choice"]}
                      </p>
                      <p className="mt-2 whitespace-pre-line font-bold leading-7">{question.prompt}</p>
                      <div className="mt-3 grid gap-2">
                        {(generatedChoices[question.id] ?? question.choices).map((choice) => (
                          <button
                            key={choice}
                            type="button"
                            disabled={Boolean(selected)}
                            onClick={() => setGeneratedSelected((current) => ({ ...current, [question.id]: choice }))}
                            className={`rounded-2xl border px-4 py-3 text-left font-bold ${
                              selected && choice === question.correctAnswer
                                ? "border-emerald-500 bg-emerald-50 dark:bg-emerald-950/40"
                                : selected === choice
                                  ? "border-rose-500 bg-rose-50 dark:bg-rose-950/40"
                                  : "border-blue-100 bg-white dark:border-slate-700 dark:bg-slate-900"
                            }`}
                          >
                            {choice}
                          </button>
                        ))}
                      </div>
                      {selected ? (
                        <p className="mt-3 leading-7">
                          {selected === question.correctAnswer ? "正解。" : `不正解。正解は「${question.correctAnswer}」。`}
                          {question.explanation}
                        </p>
                      ) : null}
                    </div>
                  );
                })}
              </div>
            ) : result.relatedQuestions.length ? (
              <div className="mt-6">
                <h4 className="text-sm font-black">関連・おすすめ問題</h4>
                <div className="mt-3 grid gap-3">
                  {result.relatedQuestions.slice(0, 8).map((question) => (
                    <button
                      key={question.id}
                      type="button"
                      onClick={() => { window.location.hash = `/learning?subject=${question.subject}`; }}
                      className="rounded-2xl border border-blue-100 bg-blue-50/60 p-4 text-left dark:border-slate-800 dark:bg-slate-900"
                    >
                      <span className="text-xs font-black text-brand-700 dark:text-blue-200">
                        {subjectById[question.subject].name}・{question.unit}
                      </span>
                      <span className="mt-1 block whitespace-pre-line font-bold leading-6">{question.prompt}</span>
                    </button>
                  ))}
                </div>
              </div>
            ) : null}

            <div className="mt-6 flex flex-wrap items-center gap-3 border-t border-blue-100 pt-4 dark:border-slate-800">
              <span className="text-sm font-black">この回答は？</span>
              <Button variant="secondary" onClick={() => rate(1)}>役立った</Button>
              <Button variant="ghost" onClick={() => rate(-1)}>違う</Button>
            </div>
          </article>
        ) : null}
      </Card>

      <Card>
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">家庭教師履歴・実行集計</h2>
            <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">
              この端末だけに保存されます。モード別：{stats.byMode.map((item) => `${item.mode} ${item.count}回`).join("、") || "まだなし"}
            </p>
          </div>
          <Button variant="ghost" disabled={!extras.tutorHistory.length} onClick={clearHistory}>履歴を消す</Button>
        </div>
        {extras.tutorHistory.length ? (
          <ul className="mt-4 space-y-2">
            {extras.tutorHistory.slice(0, 10).map((entry) => (
              <li key={entry.id} className="rounded-2xl bg-blue-50 p-3 text-sm leading-6 dark:bg-slate-800">
                <span className="font-black">{entry.title}</span>
                <span className="ml-2 text-slate-500 dark:text-slate-400">
                  {new Date(entry.createdAt).toLocaleString("ja-JP")}・{entry.mode}
                  {entry.rating === 1 ? "・役立った" : entry.rating === -1 ? "・違う" : ""}
                  {entry.error ? `・エラー：${entry.error}` : ""}
                </span>
                {entry.inputPreview ? <span className="block truncate text-slate-600 dark:text-slate-300">{entry.inputPreview}</span> : null}
              </li>
            ))}
          </ul>
        ) : (
          <p className="mt-3 leading-7 text-slate-600 dark:text-slate-300">まだ履歴はありません。モードを実行するとここに残ります。</p>
        )}
      </Card>
    </div>
  );
}
