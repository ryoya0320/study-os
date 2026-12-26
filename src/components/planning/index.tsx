import { useMemo, useState } from "react";
import { Button, Card, EmptyState, ProgressBar } from "../common";
import { navigate } from "../../hooks/useHashRoute";
import {
  buildReport,
  dailySeries,
  periodStats,
  strongUnits,
  subjectById,
  subjectProgress,
  subjects,
  unitProgress,
  weakUnits
} from "../../lib";
import { loadExtras, loadTasks, saveExtras } from "../../services/storage";
import type { LocalExtras, ScoreRecord, StudyState, SubjectId } from "../../types";
import { createId, dateKey, formatDuration, percent } from "../../utils";

const inputClass =
  "mt-2 w-full min-w-0 rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";
const chipClass = (active: boolean) =>
  `rounded-full px-3 py-2 text-sm font-black transition ${
    active
      ? "bg-brand-600 text-white"
      : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
  }`;

function Bars({
  data,
  valueKey,
  unit
}: {
  data: ReturnType<typeof dailySeries>;
  valueKey: "minutes" | "accuracy" | "solved";
  unit: string;
}) {
  const max = Math.max(1, ...data.map((day) => day[valueKey]));
  return (
    <div className="mt-4 flex h-32 items-end gap-1" role="img" aria-label="日別グラフ">
      {data.map((day) => (
        <div key={day.key} className="flex h-full min-w-0 flex-1 flex-col items-center justify-end gap-1">
          <span className="text-[10px] font-black text-slate-500 dark:text-slate-400">
            {day[valueKey]}
            {unit}
          </span>
          <div
            className="w-full max-w-8 rounded-t-xl bg-brand-600/85"
            style={{ height: `${Math.max(4, (day[valueKey] / max) * 72)}%` }}
          />
          <span className="text-[10px] font-bold text-slate-500 dark:text-slate-400">{day.label}</span>
        </div>
      ))}
    </div>
  );
}

export function AnalysisPanel({ studyState }: { studyState: StudyState }) {
  const [range, setRange] = useState<7 | 30>(7);
  const [metric, setMetric] = useState<"minutes" | "accuracy" | "solved">("minutes");
  const [report, setReport] = useState("");
  const extras = loadExtras();
  const today = periodStats(studyState, 1);
  const week = periodStats(studyState, 7);
  const prevWeek = periodStats(studyState, 7, 7);
  const month = periodStats(studyState, 30);
  const prevMonth = periodStats(studyState, 30, 30);
  const series = dailySeries(studyState, range);
  const weak = weakUnits(studyState);
  const strong = strongUnits(studyState);
  const allUnits = useMemo(
    () => unitProgress(studyState).filter((item) => item.attempts > 0).sort((a, b) => a.accuracy - b.accuracy),
    [studyState]
  );
  const efficiency = week.studySeconds
    ? Math.round((week.correct / (week.studySeconds / 3600)) * 10) / 10
    : 0;

  const startChallenge = () => {
    const target = weak[0];
    if (!target) return;
    const current = loadExtras();
    saveExtras({
      ...current,
      challenge: {
        unitKey: `${target.subject}:${target.unit}`,
        startedAt: Date.now(),
        target: 10
      }
    });
    navigate(`/learning?subject=${target.subject}&mode=weak`);
  };

  const makeReport = (label: string, days: number) => {
    setReport(buildReport(label, studyState, loadExtras(), loadTasks(), days));
  };

  return (
    <div className="space-y-4">
      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">学習分析</h2>
        <div className="mt-4 grid grid-cols-2 gap-3 lg:grid-cols-4">
          {[
            ["今日", formatDuration(today.studySeconds), `${today.solved}問・正答率${today.accuracy}%`],
            ["直近7日", formatDuration(week.studySeconds), `${week.solved}問・正答率${week.accuracy}%`],
            ["直近30日", formatDuration(month.studySeconds), `${month.solved}問・正答率${month.accuracy}%`],
            ["学習効率", week.studySeconds ? `${efficiency}問正解/時` : "—", "直近7日のタイマー記録から計算"]
          ].map(([label, value, note]) => (
            <div key={label} className="rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
              <p className="text-xs font-black text-slate-500 dark:text-slate-400">{label}</p>
              <p className="mt-1 break-words text-xl font-black text-slate-950 dark:text-white">{value}</p>
              <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">{note}</p>
            </div>
          ))}
        </div>
        <div className="mt-4 grid gap-3 sm:grid-cols-2">
          <p className="rounded-2xl bg-slate-50 p-4 leading-7 dark:bg-slate-800">
            <strong>週間比較：</strong>学習時間 {Math.round(week.studySeconds / 60)}分（前週
            {Math.round(prevWeek.studySeconds / 60)}分）、正答率 {week.accuracy}%（前週{prevWeek.accuracy}%）
          </p>
          <p className="rounded-2xl bg-slate-50 p-4 leading-7 dark:bg-slate-800">
            <strong>月間比較：</strong>学習時間 {Math.round(month.studySeconds / 60)}分（前30日
            {Math.round(prevMonth.studySeconds / 60)}分）、正答率 {month.accuracy}%（前30日{prevMonth.accuracy}%）
          </p>
        </div>

        <div className="mt-5 flex flex-wrap gap-2">
          {([7, 30] as const).map((days) => (
            <button key={days} type="button" onClick={() => setRange(days)} className={chipClass(range === days)}>
              {days}日
            </button>
          ))}
          {(
            [
              ["minutes", "学習時間"],
              ["accuracy", "正答率推移"],
              ["solved", "解答数"]
            ] as const
          ).map(([value, label]) => (
            <button key={value} type="button" onClick={() => setMetric(value)} className={chipClass(metric === value)}>
              {label}
            </button>
          ))}
        </div>
        <Bars data={series} valueKey={metric} unit={metric === "minutes" ? "分" : metric === "accuracy" ? "%" : "問"} />
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">科目別・単元別正答率</h2>
          <div className="mt-4 space-y-3">
            {subjectProgress(studyState).map((item) => (
              <div key={item.subject}>
                <div className="flex flex-wrap justify-between gap-2 text-sm font-bold">
                  <span>{subjectById[item.subject].name}</span>
                  <span>
                    {item.attempts ? `${item.accuracy}%（${item.correct}/${item.attempts}）` : "未挑戦"}
                  </span>
                </div>
                <ProgressBar value={item.accuracy} label={`${subjectById[item.subject].name}の正答率`} />
              </div>
            ))}
          </div>
          <div className="mt-5 max-h-72 space-y-2 overflow-y-auto pr-1">
            {allUnits.length === 0 ? (
              <p className="text-sm text-slate-500 dark:text-slate-400">問題を解くと単元別正答率が表示されます。</p>
            ) : (
              allUnits.map((item) => (
                <div
                  key={`${item.subject}-${item.unit}`}
                  className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-slate-50 px-3 py-2 text-sm dark:bg-slate-800"
                >
                  <span className="min-w-0 break-words font-bold">
                    {subjectById[item.subject].name}・{item.unit}
                  </span>
                  <span className="font-black">
                    {item.accuracy}%（{item.correct}/{item.attempts}）
                  </span>
                </div>
              ))
            )}
          </div>
        </Card>

        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">弱点・得意ランキング</h2>
          <h3 className="mt-4 font-black text-rose-700 dark:text-rose-300">苦手単元</h3>
          {weak.length === 0 ? (
            <p className="mt-2 text-sm leading-6 text-slate-500 dark:text-slate-400">
              同じ単元を2回以上解くと表示します。
            </p>
          ) : (
            <ol className="mt-2 space-y-2">
              {weak.map((item, index) => (
                <li key={`${item.subject}-${item.unit}`} className="rounded-2xl bg-rose-50 p-3 dark:bg-rose-950/30">
                  {index + 1}. {subjectById[item.subject].name}・{item.unit}：{item.accuracy}%
                </li>
              ))}
            </ol>
          )}
          <h3 className="mt-5 font-black text-emerald-700 dark:text-emerald-300">得意単元</h3>
          {strong.length === 0 ? (
            <p className="mt-2 text-sm leading-6 text-slate-500 dark:text-slate-400">記録が増えると表示します。</p>
          ) : (
            <ol className="mt-2 space-y-2">
              {strong.map((item, index) => (
                <li key={`${item.subject}-${item.unit}`} className="rounded-2xl bg-emerald-50 p-3 dark:bg-emerald-950/30">
                  {index + 1}. {subjectById[item.subject].name}・{item.unit}：{item.accuracy}%
                </li>
              ))}
            </ol>
          )}
          <Button className="mt-5" disabled={weak.length === 0} onClick={startChallenge}>
            弱点克服チャレンジ（最弱単元10問）
          </Button>
          {extras.challenge ? (
            <p className="mt-3 text-sm font-semibold text-slate-500 dark:text-slate-400">
              進行中：{extras.challenge.unitKey}・目標{extras.challenge.target}問
            </p>
          ) : null}
        </Card>
      </div>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">学習レポート</h2>
        <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
          端末内記録から週間・月間・年間レポートを生成します。外部AIは使いません。
        </p>
        <div className="mt-4 flex flex-wrap gap-3">
          <Button variant="secondary" onClick={() => makeReport("週間", 7)}>
            週間レポート
          </Button>
          <Button variant="secondary" onClick={() => makeReport("月間", 30)}>
            月間レポート
          </Button>
          <Button variant="secondary" onClick={() => makeReport("年間", 365)}>
            年間レポート
          </Button>
          <Button
            variant="ghost"
            disabled={!report}
            onClick={() => {
              const blob = new Blob([report], { type: "text/plain;charset=utf-8" });
              const url = URL.createObjectURL(blob);
              const link = document.createElement("a");
              link.href = url;
              link.download = "study-os-report.txt";
              link.click();
              URL.revokeObjectURL(url);
            }}
          >
            レポートを保存
          </Button>
        </div>
        {report ? (
          <pre className="mt-4 whitespace-pre-wrap break-words rounded-2xl bg-blue-50 p-4 font-sans leading-7 text-slate-700 dark:bg-slate-800 dark:text-slate-200">
            {report}
          </pre>
        ) : null}
      </Card>
    </div>
  );
}

export function ScoresGoalsPanel() {
  const [extras, setExtras] = useState<LocalExtras>(() => loadExtras());
  const [kind, setKind] = useState<"regular" | "mock">("regular");
  const [title, setTitle] = useState("");
  const [date, setDate] = useState(dateKey());
  const [subject, setSubject] = useState<SubjectId | "all">("all");
  const [score, setScore] = useState("");
  const [maxScore, setMaxScore] = useState("100");
  const [deviation, setDeviation] = useState("");
  const [judgment, setJudgment] = useState("");
  const [message, setMessage] = useState("");

  const persist = (next: LocalExtras) => {
    setExtras(next);
    saveExtras(next);
  };

  const addScore = () => {
    const scoreNumber = Number(score);
    const maxNumber = Number(maxScore);
    if (!title.trim() || !date || Number.isNaN(scoreNumber) || !(maxNumber > 0)) {
      setMessage("タイトル・日付・点数・満点を正しく入力してください。");
      return;
    }
    const record: ScoreRecord = {
      id: createId("score"),
      kind,
      title: title.trim(),
      date,
      subject,
      score: scoreNumber,
      maxScore: maxNumber,
      deviation: deviation.trim() ? Number(deviation) : null,
      judgment: judgment.trim(),
      note: ""
    };
    persist({ ...extras, scoreRecords: [record, ...extras.scoreRecords] });
    setTitle("");
    setScore("");
    setDeviation("");
    setJudgment("");
    setMessage("成績をこの端末に保存しました。");
  };

  const updateGoal = (patch: Partial<LocalExtras["goals"]>) => {
    persist({ ...extras, goals: { ...extras.goals, ...patch } });
  };

  const sortedScores = [...extras.scoreRecords].sort((a, b) => b.date.localeCompare(a.date));

  return (
    <div className="space-y-4">
      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">定期テスト・模試記録</h2>
        <div className="mt-4 grid gap-4 sm:grid-cols-2">
          <label className="block">
            <span className="text-sm font-black">種類</span>
            <select value={kind} onChange={(event) => setKind(event.target.value as "regular" | "mock")} className={inputClass}>
              <option value="regular">定期テスト</option>
              <option value="mock">模試</option>
            </select>
          </label>
          <label className="block">
            <span className="text-sm font-black">タイトル</span>
            <input value={title} onChange={(event) => setTitle(event.target.value)} className={inputClass} placeholder="例：2学期期末／第3回模試" />
          </label>
          <label className="block">
            <span className="text-sm font-black">日付</span>
            <input type="date" value={date} onChange={(event) => setDate(event.target.value)} className={inputClass} />
          </label>
          <label className="block">
            <span className="text-sm font-black">教科</span>
            <select value={subject} onChange={(event) => setSubject(event.target.value as SubjectId | "all")} className={inputClass}>
              <option value="all">総合</option>
              {subjects.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
            </select>
          </label>
          <label className="block">
            <span className="text-sm font-black">点数</span>
            <input type="number" inputMode="decimal" value={score} onChange={(event) => setScore(event.target.value)} className={inputClass} />
          </label>
          <label className="block">
            <span className="text-sm font-black">満点</span>
            <input type="number" inputMode="decimal" value={maxScore} onChange={(event) => setMaxScore(event.target.value)} className={inputClass} />
          </label>
          <label className="block">
            <span className="text-sm font-black">偏差値（模試・任意）</span>
            <input type="number" inputMode="decimal" value={deviation} onChange={(event) => setDeviation(event.target.value)} className={inputClass} />
          </label>
          <label className="block">
            <span className="text-sm font-black">判定（任意）</span>
            <input value={judgment} onChange={(event) => setJudgment(event.target.value)} className={inputClass} placeholder="例：B判定" />
          </label>
        </div>
        <Button className="mt-4" onClick={addScore}>
          成績を記録
        </Button>
        {message ? <p className="mt-3 font-bold text-brand-700 dark:text-blue-200">{message}</p> : null}
        <div className="mt-5 space-y-3">
          {sortedScores.length === 0 ? (
            <EmptyState title="成績記録はまだありません" description="定期テストや模試の結果を記録すると推移を確認できます。" />
          ) : (
            sortedScores.map((record) => (
              <article key={record.id} className="rounded-2xl border border-blue-100 p-4 dark:border-slate-800">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="break-words font-black text-slate-950 dark:text-white">
                      {record.kind === "mock" ? "模試" : "定期テスト"}・{record.title}
                    </p>
                    <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">
                      {record.date}・{record.subject === "all" ? "総合" : subjectById[record.subject].name}
                      {record.deviation != null ? `・偏差値${record.deviation}` : ""}
                      {record.judgment ? `・${record.judgment}` : ""}
                    </p>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className="font-black">
                      {record.score}/{record.maxScore}（{percent(record.score, record.maxScore)}%）
                    </span>
                    <Button
                      variant="danger"
                      onClick={() =>
                        persist({ ...extras, scoreRecords: extras.scoreRecords.filter((item) => item.id !== record.id) })
                      }
                    >
                      削除
                    </Button>
                  </div>
                </div>
                <div className="mt-3">
                  <ProgressBar value={percent(record.score, record.maxScore)} label="得点率" />
                </div>
              </article>
            ))
          )}
        </div>
      </Card>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">目標設定</h2>
        <div className="mt-4 grid gap-4 sm:grid-cols-2">
          {(
            [
              ["dailyMinutes", "1日の学習時間目標（分）"],
              ["weeklyMinutes", "週間の学習時間目標（分）"],
              ["monthlyMinutes", "月間の学習時間目標（分）"],
              ["targetScore", "目標点数（点）"]
            ] as const
          ).map(([key, label]) => (
            <label key={key} className="block">
              <span className="text-sm font-black">{label}</span>
              <input
                type="number"
                min={0}
                value={extras.goals[key]}
                onChange={(event) => updateGoal({ [key]: Math.max(0, Number(event.target.value) || 0) })}
                className={inputClass}
              />
            </label>
          ))}
          <label className="block sm:col-span-2">
            <span className="text-sm font-black">志望校別目標</span>
            <input
              value={extras.goals.schoolGoal}
              onChange={(event) => updateGoal({ schoolGoal: event.target.value })}
              className={inputClass}
              placeholder="例：○○高校合格へ、模試偏差値60・数学85点"
            />
          </label>
        </div>
        <h3 className="mt-6 font-black text-slate-950 dark:text-white">教科別目標点数</h3>
        <div className="mt-3 grid grid-cols-2 gap-3 sm:grid-cols-3">
          {subjects.map((item) => (
            <label key={item.id} className="block">
              <span className="text-sm font-black">{item.name}（点）</span>
              <input
                type="number"
                min={0}
                value={extras.goals.subjectTargets[item.id] ?? ""}
                onChange={(event) =>
                  updateGoal({
                    subjectTargets: {
                      ...extras.goals.subjectTargets,
                      [item.id]: Math.max(0, Number(event.target.value) || 0)
                    }
                  })
                }
                className={inputClass}
              />
            </label>
          ))}
        </div>
        <p className="mt-3 text-sm font-semibold text-slate-500 dark:text-slate-400">
          入力すると自動でこの端末に保存されます。教科別学習時間目標はスケジュール画面で設定できます。
        </p>
      </Card>
    </div>
  );
}
