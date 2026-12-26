import { useEffect, useMemo, useRef, useState } from "react";
import { Button, Card, EmptyState, PageHeader, ProgressBar } from "../components/common";
import { AnalysisPanel } from "../components/planning";
import {
  addDays,
  expandTasks,
  nextPomodoro,
  milestonePace,
  parseDateKey,
  planVsActual,
  subjects,
  summarizeStudyLogs,
  upsertWeeklyReview,
  weekStartKey,
  type PomodoroPhase,
  type TaskOccurrence
} from "../lib";
import { loadExtras, loadTasks, saveExtras, saveTasks } from "../services/storage";
import type { RepeatRule, StudyState, StudyTask, SubjectId, TaskKind } from "../types";
import { createId, dateKey, formatClock, percent } from "../utils";

const inputClass =
  "mt-2 w-full min-w-0 rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";
const chipClass = (active: boolean) =>
  `rounded-full px-3 py-2 text-sm font-black transition ${
    active
      ? "bg-brand-600 text-white"
      : "bg-blue-50 text-brand-700 hover:bg-blue-100 dark:bg-slate-800 dark:text-blue-200"
  }`;

type ViewMode = "day" | "week" | "month" | "calendar";
const kindLabels: Record<TaskKind, string> = { study: "学習", test: "テスト", exam: "受験" };
const repeatLabels: Record<RepeatRule, string> = {
  none: "繰り返しなし",
  daily: "毎日",
  weekly: "毎週",
  monthly: "毎月"
};
const phaseLabels: Record<PomodoroPhase, string> = {
  focus: "集中",
  break: "休憩",
  longBreak: "長い休憩"
};

function subjectName(id: SubjectId | "other"): string {
  return id === "other" ? "その他" : subjects.find((item) => item.id === id)?.name ?? id;
}

export function Schedule({
  studyState,
  onAddStudySeconds
}: {
  studyState: StudyState;
  onAddStudySeconds: (
    seconds: number,
    subject?: SubjectId | "other",
    options?: { taskId?: string; source?: "pomodoro" | "timer"; startedAt?: number }
  ) => void;
}) {
  const [tasks, setTasks] = useState<StudyTask[]>(() => loadTasks());
  const [view, setView] = useState<ViewMode>("week");
  const [anchor, setAnchor] = useState(dateKey());
  const [title, setTitle] = useState("");
  const [subject, setSubject] = useState<SubjectId | "other">("math");
  const [date, setDate] = useState(dateKey());
  const [kind, setKind] = useState<TaskKind>("study");
  const [repeat, setRepeat] = useState<RepeatRule>("none");
  const [repeatUntil, setRepeatUntil] = useState("");
  const [plannedMinutes, setPlannedMinutes] = useState("30");
  const [message, setMessage] = useState("");
  const [extras, setExtras] = useState(() => loadExtras());
  const [weeklyAchievements, setWeeklyAchievements] = useState("");
  const [weeklyBlockers, setWeeklyBlockers] = useState("");
  const [weeklyFocus, setWeeklyFocus] = useState<SubjectId | "other">("math");
  const taskTitleRef = useRef<HTMLInputElement | null>(null);

  // タイマー
  const [timerSubject, setTimerSubject] = useState<SubjectId | "other">("math");
  const [timerTaskId, setTimerTaskId] = useState("");
  const [phase, setPhase] = useState<PomodoroPhase>("focus");
  const [completedFocus, setCompletedFocus] = useState(0);
  const [elapsed, setElapsed] = useState(0);
  const [recorded, setRecorded] = useState(0);
  const [running, setRunning] = useState(false);
  const [autoCycle, setAutoCycle] = useState(true);
  const phaseRef = useRef(phase);
  phaseRef.current = phase;
  const recordedRef = useRef(recorded);
  recordedRef.current = recorded;

  const phaseMinutes =
    phase === "focus"
      ? extras.timer.focusMinutes
      : phase === "break"
        ? extras.timer.breakMinutes
        : extras.timer.longBreakMinutes;
  const targetSeconds = Math.max(1, phaseMinutes) * 60;
  const remaining = Math.max(0, targetSeconds - elapsed);

  useEffect(() => {
    saveTasks(tasks);
  }, [tasks]);

  useEffect(() => {
    const focusTask = () => taskTitleRef.current?.focus();
    const toggleTimer = () => setRunning((value) => !value);
    window.addEventListener("study-os:focus-task", focusTask);
    window.addEventListener("study-os:toggle-timer", toggleTimer);
    return () => {
      window.removeEventListener("study-os:focus-task", focusTask);
      window.removeEventListener("study-os:toggle-timer", toggleTimer);
    };
  }, []);

  useEffect(() => {
    if (!running) return;
    const id = window.setInterval(() => {
      setElapsed((current) => {
        const next = current + 1;
        if (next >= targetSeconds) {
          window.clearInterval(id);
          if (phaseRef.current === "focus") {
            const unrecorded = targetSeconds - recordedRef.current;
            if (unrecorded > 0) {
              onAddStudySeconds(unrecorded, timerSubject, { taskId: timerTaskId || undefined, source: "pomodoro", startedAt: Date.now() - targetSeconds * 1000 });
              setRecorded(targetSeconds);
            }
          }
          const advanced = nextPomodoro(phaseRef.current, completedFocus, extras.timer.cyclesBeforeLongBreak);
          setCompletedFocus(advanced.completedFocus);
          setPhase(advanced.phase);
          setElapsed(0);
          setRecorded(0);
          setExtras(loadExtras());
          setMessage(
            phaseRef.current === "focus"
              ? `集中終了。学習時間を記録しました。次は${phaseLabels[advanced.phase]}です。`
              : `休憩終了。次は集中です。`
          );
          if (!autoCycle) setRunning(false);
          return 0;
        }
        return next;
      });
    }, 1000);
    return () => window.clearInterval(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [running, targetSeconds, autoCycle, timerSubject, completedFocus, extras.timer.cyclesBeforeLongBreak, timerTaskId]);

  const range = useMemo(() => {
    if (view === "day") return { start: anchor, end: anchor };
    if (view === "week") {
      const day = parseDateKey(anchor).getDay();
      const start = addDays(anchor, -day);
      return { start, end: addDays(start, 6) };
    }
    const first = `${anchor.slice(0, 8)}01`;
    const dateObj = parseDateKey(first);
    dateObj.setMonth(dateObj.getMonth() + 1);
    dateObj.setDate(0);
    return { start: first, end: dateKey(dateObj) };
  }, [view, anchor]);

  const occurrences = useMemo(
    () => expandTasks(tasks, range.start, range.end),
    [tasks, range]
  );
  const plan = useMemo(
    () => planVsActual(tasks, studyState, range.start, range.end),
    [tasks, studyState, range]
  );
  const upcoming = useMemo(
    () =>
      expandTasks(tasks, dateKey(), addDays(dateKey(), 90)).filter(
        (item) => (item.task.kind ?? "study") !== "study"
      ),
    [tasks]
  );

  const moveAnchor = (direction: number) => {
    if (view === "day") setAnchor(addDays(anchor, direction));
    else if (view === "week") setAnchor(addDays(anchor, direction * 7));
    else {
      const dateObj = parseDateKey(anchor);
      dateObj.setMonth(dateObj.getMonth() + direction);
      setAnchor(dateKey(dateObj));
    }
  };

  const addTask = () => {
    if (!title.trim() || !date) {
      setMessage("予定名と日付を入力してください。");
      return;
    }
    setTasks((current) => [
      ...current,
      {
        id: createId("task"),
        title: title.trim(),
        subject,
        date,
        done: false,
        createdAt: Date.now(),
        kind,
        repeat,
        repeatUntil: repeat === "none" ? undefined : repeatUntil || undefined,
        plannedMinutes: Math.max(0, Number(plannedMinutes) || 0),
        doneDates: []
      }
    ]);
    setTitle("");
    setMessage("予定を追加しました。この端末に保存されています。");
  };

  const toggleOccurrence = (occurrence: TaskOccurrence) => {
    setTasks((current) =>
      current.map((task) => {
        if (task.id !== occurrence.task.id) return task;
        if ((task.repeat ?? "none") === "none") return { ...task, done: !task.done };
        const doneDates = task.doneDates ?? [];
        return {
          ...task,
          doneDates: occurrence.done
            ? doneDates.filter((item) => item !== occurrence.date)
            : [...doneDates, occurrence.date]
        };
      })
    );
  };

  const recordTimer = () => {
    if (phase !== "focus") {
      setMessage("休憩時間は学習時間へ記録しません。");
      return;
    }
    const unrecorded = elapsed - recorded;
    if (unrecorded <= 0) {
      setMessage("記録できる学習時間がまだありません。");
      return;
    }
    onAddStudySeconds(unrecorded, timerSubject, { taskId: timerTaskId || undefined, source: "pomodoro", startedAt: Date.now() - targetSeconds * 1000 });
    setRecorded(elapsed);
    setMessage(`${formatClock(unrecorded)}を${subjectName(timerSubject)}の学習時間へ記録しました。`);
  };

  const resetTimer = () => {
    setRunning(false);
    setElapsed(0);
    setRecorded(0);
    setPhase("focus");
    setCompletedFocus(0);
    setMessage("タイマーをリセットしました。未記録の時間は保存されません。");
  };

  const updateTimerSetting = (patch: Partial<typeof extras.timer>) => {
    const next = { ...extras, timer: { ...extras.timer, ...patch } };
    setExtras(next);
    saveExtras(next);
    setRunning(false);
    setElapsed(0);
    setRecorded(0);
  };

  const updateSubjectGoal = (id: SubjectId | "other", minutes: number) => {
    const next = {
      ...extras,
      goals: {
        ...extras.goals,
        subjectMinutes: { ...extras.goals.subjectMinutes, [id]: Math.max(0, minutes) }
      }
    };
    setExtras(next);
    saveExtras(next);
  };

  const saveWeeklyReview = () => {
    if (!weeklyAchievements.trim() && !weeklyBlockers.trim()) {
      setMessage("週次レビューの成果か詰まりポイントを入力してください。");
      return;
    }
    const next = {
      ...extras,
      weeklyReviews: upsertWeeklyReview(extras.weeklyReviews, {
        weekStart: weekStartKey(),
        achievements: weeklyAchievements.trim(),
        blockers: weeklyBlockers.trim(),
        focusSubject: weeklyFocus
      })
    };
    setExtras(next);
    saveExtras(next);
    setMessage("週次レビューを保存しました。バックアップにも含まれます。");
  };

  const todaySubjectSeconds = studyState.days[dateKey()]?.subjectSeconds ?? {};

  const calendarCells = useMemo(() => {
    const first = parseDateKey(range.start);
    const startOffset = first.getDay();
    const daysInMonth = parseDateKey(range.end).getDate();
    const cells: (string | null)[] = [
      ...Array.from({ length: startOffset }, () => null),
      ...Array.from({ length: daysInMonth }, (_, index) => addDays(range.start, index))
    ];
    while (cells.length % 7 !== 0) cells.push(null);
    return cells;
  }, [range]);

  const occurrenceList = (items: TaskOccurrence[]) =>
    items.length === 0 ? (
      <EmptyState title="この期間の予定はありません" description="予定を追加するとここに表示されます。" />
    ) : (
      <div className="space-y-3">
        {items.map((occurrence) => (
          <article
            key={`${occurrence.task.id}-${occurrence.date}`}
            className={`flex items-center gap-3 rounded-3xl border p-4 ${
              !occurrence.done && occurrence.date < dateKey()
                ? "border-rose-300 bg-rose-50 dark:border-rose-800 dark:bg-rose-950/30"
                : "border-blue-100 dark:border-slate-800"
            }`}
          >
            <input
              type="checkbox"
              checked={occurrence.done}
              onChange={() => toggleOccurrence(occurrence)}
              className="h-7 w-7 shrink-0 accent-blue-600"
              aria-label={`${occurrence.task.title}を完了にする`}
            />
            <div className="min-w-0 flex-1">
              <p
                className={`break-words font-bold leading-6 text-slate-900 dark:text-white ${
                  occurrence.done ? "line-through opacity-50" : ""
                }`}
              >
                {occurrence.task.title}
              </p>
              <p className="text-sm font-semibold text-slate-500 dark:text-slate-400">
                {occurrence.date}・{kindLabels[occurrence.task.kind ?? "study"]}・
                {subjectName(occurrence.task.subject)}
                {occurrence.task.plannedMinutes ? `・予定${occurrence.task.plannedMinutes}分` : ""}
                {(occurrence.task.repeat ?? "none") !== "none"
                  ? `・${repeatLabels[occurrence.task.repeat ?? "none"]}`
                  : ""}
              </p>
            </div>
            <Button
              variant="danger"
              className="min-h-11 px-3"
              onClick={() => setTasks((current) => current.filter((item) => item.id !== occurrence.task.id))}
            >
              削除
            </Button>
          </article>
        ))}
      </div>
    );

  return (
    <>
      <PageHeader
        eyebrow="Schedule"
        title="スケジュール・分析"
        description="予定、繰り返し、テスト・受験日、ポモドーロ、計画と実績、学習分析をこの端末で管理します。クラウド同期は未接続です。"
      />

      <div className="grid gap-4 lg:grid-cols-[1fr_1.25fr]">
        <Card className="text-center">
          <h2 className="text-lg font-black text-slate-950 dark:text-white">ポモドーロタイマー</h2>
          <p className="mt-2 text-sm font-semibold text-slate-500 dark:text-slate-400">
            現在：{phaseLabels[phase]}／完了した集中 {completedFocus}回
            {autoCycle ? "・自動サイクルON" : "・自動サイクルOFF"}
          </p>
          <p className="mt-5 text-5xl font-black sm:text-6xl tabular-nums tracking-tight text-slate-950 dark:text-white">
            {formatClock(remaining)}
          </p>
          <p className="mt-2 font-semibold text-slate-500 dark:text-slate-400">
            経過 {formatClock(elapsed)}／{phaseLabels[phase]} {phaseMinutes}分
          </p>
          <label className="mx-auto mt-5 block max-w-xs text-left">
            <span className="text-sm font-black">記録する教科</span>
            <select
              value={timerSubject}
              onChange={(event) => setTimerSubject(event.target.value as SubjectId | "other")}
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
          <label className="mx-auto mt-3 block max-w-xs text-left">
            <span className="text-sm font-black">紐づける予定（任意）</span>
            <select value={timerTaskId} onChange={(event) => setTimerTaskId(event.target.value)} className={inputClass}>
              <option value="">予定なし</option>
              {tasks.filter((task) => !task.done).slice(0, 30).map((task) => (
                <option key={task.id} value={task.id}>{task.date}・{task.title}</option>
              ))}
            </select>
          </label>
          <div className="mt-5 grid grid-cols-2 gap-2 sm:flex sm:flex-wrap sm:justify-center">
            <Button onClick={() => setRunning((value) => !value)}>
              {running ? "一時停止" : elapsed ? "再開" : `${phaseLabels[phase]}を開始`}
            </Button>
            <Button variant="secondary" onClick={recordTimer}>
              学習時間を記録
            </Button>
            <Button variant="ghost" onClick={resetTimer}>
              リセット
            </Button>
          </div>
          <label className="mt-4 flex items-center justify-center gap-2 font-bold">
            <input
              type="checkbox"
              checked={autoCycle}
              onChange={(event) => setAutoCycle(event.target.checked)}
              className="h-5 w-5 accent-blue-600"
            />
            集中→休憩を自動で繰り返す
          </label>
          {extras.studyLogs.length ? (
            <div className="mt-5 rounded-2xl bg-blue-50 p-4 text-left dark:bg-slate-800">
              <p className="font-black">学習ログ合計 {Math.round(summarizeStudyLogs(extras.studyLogs).totalSec / 60)}分</p>
              <ul className="mt-2 space-y-1 text-sm font-semibold text-slate-600 dark:text-slate-300">
                {[...extras.studyLogs].slice(-3).reverse().map((log) => (
                  <li key={log.id}>
                    {log.isSample ? "【サンプル】" : ""}{subjectName(log.subjectId)}・{Math.round(log.durationSec / 60)}分
                    {log.taskId ? `・予定「${tasks.find((task) => task.id === log.taskId)?.title ?? "削除済み"}」` : ""}
                  </li>
                ))}
              </ul>
            </div>
          ) : null}
          <div className="mt-5 grid grid-cols-2 gap-3 text-left">
            {(
              [
                ["focusMinutes", "集中（分）"],
                ["breakMinutes", "休憩（分）"],
                ["longBreakMinutes", "長い休憩（分）"],
                ["cyclesBeforeLongBreak", "長い休憩までの回数"]
              ] as const
            ).map(([key, label]) => (
              <label key={key} className="block">
                <span className="text-xs font-black">{label}</span>
                <input
                  type="number"
                  min={1}
                  value={extras.timer[key]}
                  onChange={(event) =>
                    updateTimerSetting({ [key]: Math.max(1, Number(event.target.value) || 1) })
                  }
                  className={inputClass}
                />
              </label>
            ))}
          </div>
          <div className="mt-5 flex flex-wrap justify-center gap-2">
            {(["focus", "break", "longBreak"] as PomodoroPhase[]).map((item) => (
              <button
                key={item}
                type="button"
                onClick={() => {
                  setRunning(false);
                  setPhase(item);
                  setElapsed(0);
                  setRecorded(0);
                }}
                className={chipClass(phase === item)}
              >
                {phaseLabels[item]}タイマー
              </button>
            ))}
          </div>
        </Card>

        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">教科別目標時間（今日）</h2>
          <div className="mt-4 space-y-4">
            {[...subjects.map((item) => item.id), "other" as const].map((id) => {
              const goal = extras.goals.subjectMinutes[id] ?? 0;
              const actual = Math.round((todaySubjectSeconds[id] ?? 0) / 60);
              return (
                <div key={id}>
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-black">{subjectName(id)}</span>
                    <span className="text-sm font-semibold text-slate-500 dark:text-slate-400">
                      実績{actual}分／目標{goal}分（{goal ? percent(actual, goal) : 0}%）
                    </span>
                  </div>
                  <div className="mt-2 flex items-center gap-2">
                    <div className="min-w-0 flex-1">
                      <ProgressBar value={goal ? percent(actual, goal) : 0} label={`${subjectName(id)}の目標達成率`} />
                    </div>
                    <input
                      type="number"
                      min={0}
                      value={goal || ""}
                      placeholder="分"
                      aria-label={`${subjectName(id)}の目標分`}
                      onChange={(event) => updateSubjectGoal(id, Number(event.target.value) || 0)}
                      className="w-20 rounded-xl border border-blue-200 bg-white px-2 py-2 text-slate-900 dark:border-slate-700 dark:bg-slate-950 dark:text-white"
                    />
                  </div>
                </div>
              );
            })}
          </div>
          <p className="mt-3 text-sm text-slate-500 dark:text-slate-400">
            タイマーで教科を選んで記録すると、ここへ反映されます。
          </p>
        </Card>
      </div>

      <Card className="mt-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <h2 className="text-lg font-black text-slate-950 dark:text-white">予定</h2>
          <div className="flex flex-wrap gap-2">
            {(
              [
                ["day", "日間"],
                ["week", "週間"],
                ["month", "月間"],
                ["calendar", "カレンダー"]
              ] as const
            ).map(([value, label]) => (
              <button key={value} type="button" onClick={() => setView(value)} className={chipClass(view === value)}>
                {label}
              </button>
            ))}
          </div>
        </div>
        <div className="mt-4 flex flex-wrap items-center gap-2">
          <Button variant="secondary" onClick={() => moveAnchor(-1)}>
            前へ
          </Button>
          <Button variant="secondary" onClick={() => setAnchor(dateKey())}>
            今日
          </Button>
          <Button variant="secondary" onClick={() => moveAnchor(1)}>
            次へ
          </Button>
          <span className="font-black text-slate-600 dark:text-slate-300">
            {range.start}〜{range.end}
          </span>
        </div>

        <div className="mt-4 grid gap-3 sm:grid-cols-3">
          <div className="rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
            <p className="text-xs font-black text-slate-500 dark:text-slate-400">計画達成率</p>
            <p className="mt-1 text-2xl font-black">
              {plan.completionRate}%（{plan.doneCount}/{plan.plannedCount}件）
            </p>
          </div>
          <div className="rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
            <p className="text-xs font-black text-slate-500 dark:text-slate-400">予定時間</p>
            <p className="mt-1 text-2xl font-black">{plan.plannedMinutes}分</p>
          </div>
          <div className="rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
            <p className="text-xs font-black text-slate-500 dark:text-slate-400">実績時間（計画比{plan.timeRate}%）</p>
            <p className="mt-1 text-2xl font-black">{plan.actualMinutes}分</p>
          </div>
        </div>

        {view === "calendar" ? (
          <div className="mt-5">
            <div className="grid grid-cols-7 gap-1 text-center text-xs font-black text-slate-500 dark:text-slate-400">
              {["日", "月", "火", "水", "木", "金", "土"].map((day) => (
                <span key={day}>{day}</span>
              ))}
            </div>
            <div className="mt-1 grid grid-cols-7 gap-1">
              {calendarCells.map((cell, index) => {
                const items = cell ? occurrences.filter((item) => item.date === cell) : [];
                return (
                  <button
                    key={index}
                    type="button"
                    disabled={!cell}
                    onClick={() => cell && setAnchor(cell)}
                    className={`min-h-16 rounded-2xl border p-1 text-left align-top ${
                      cell === dateKey()
                        ? "border-brand-600 bg-blue-50 dark:bg-blue-950/40"
                        : "border-blue-100 bg-white dark:border-slate-800 dark:bg-slate-900"
                    } ${cell ? "" : "opacity-0"}`}
                  >
                    <span className="text-xs font-black">{cell ? parseDateKey(cell).getDate() : ""}</span>
                    {items.slice(0, 2).map((item) => (
                      <span
                        key={`${item.task.id}-${item.date}`}
                        className="mt-1 block truncate rounded bg-blue-100 px-1 text-[10px] font-bold text-brand-700 dark:bg-slate-800 dark:text-blue-200"
                      >
                        {item.done ? "✓" : ""}
                        {item.task.title}
                      </span>
                    ))}
                    {items.length > 2 ? (
                      <span className="text-[10px] font-bold text-slate-500">+{items.length - 2}件</span>
                    ) : null}
                  </button>
                );
              })}
            </div>
            <div className="mt-4">{occurrenceList(occurrences.filter((item) => item.date === anchor))}</div>
          </div>
        ) : (
          <div className="mt-5">{occurrenceList(occurrences)}</div>
        )}

        {upcoming.length ? (
          <div className="mt-5 rounded-2xl bg-amber-50 p-4 dark:bg-amber-950/30">
            <h3 className="font-black text-amber-900 dark:text-amber-100">今後のテスト・受験日</h3>
            <ul className="mt-2 space-y-2 leading-7 text-amber-900 dark:text-amber-100">
              {upcoming.slice(0, 8).map((item) => {
                const pace = milestonePace(item.date, item.task.plannedMinutes ?? 0);
                return (
                  <li key={`${item.task.id}-${item.date}`} className={pace?.dueSoon ? "rounded-2xl bg-rose-100 p-3 font-black dark:bg-rose-950/50" : ""}>
                    {item.date}・{kindLabels[item.task.kind ?? "study"]}：{item.task.title}
                    {pace ? `（${pace.label}${pace.requiredMinutesPerDay ? `・必要ペース 約${pace.requiredMinutesPerDay}分/日` : ""}）` : ""}
                  </li>
                );
              })}
            </ul>
          </div>
        ) : null}

        <h3 className="mt-6 font-black text-slate-950 dark:text-white">予定を追加</h3>
        <div className="mt-3 grid gap-3 sm:grid-cols-2">
          <label className="block sm:col-span-2">
            <span className="text-sm font-black">予定名</span>
            <input
              ref={taskTitleRef}
              value={title}
              onChange={(event) => setTitle(event.target.value)}
              placeholder="例：数学の二次方程式を10問／期末テスト"
              className={inputClass}
            />
          </label>
          <label className="block">
            <span className="text-sm font-black">種類</span>
            <select value={kind} onChange={(event) => setKind(event.target.value as TaskKind)} className={inputClass}>
              <option value="study">学習予定</option>
              <option value="test">テスト</option>
              <option value="exam">受験日</option>
            </select>
          </label>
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
            <span className="text-sm font-black">日付</span>
            <input type="date" value={date} onChange={(event) => setDate(event.target.value)} className={inputClass} />
          </label>
          <label className="block">
            <span className="text-sm font-black">予定時間（分）</span>
            <input
              type="number"
              min={0}
              value={plannedMinutes}
              onChange={(event) => setPlannedMinutes(event.target.value)}
              className={inputClass}
            />
          </label>
          <label className="block">
            <span className="text-sm font-black">繰り返し</span>
            <select value={repeat} onChange={(event) => setRepeat(event.target.value as RepeatRule)} className={inputClass}>
              {(Object.keys(repeatLabels) as RepeatRule[]).map((value) => (
                <option key={value} value={value}>
                  {repeatLabels[value]}
                </option>
              ))}
            </select>
          </label>
          <label className="block">
            <span className="text-sm font-black">繰り返し終了日（任意）</span>
            <input
              type="date"
              value={repeatUntil}
              onChange={(event) => setRepeatUntil(event.target.value)}
              disabled={repeat === "none"}
              className={inputClass}
            />
          </label>
        </div>
        <Button className="mt-4" onClick={addTask}>
          予定を追加
        </Button>
        {message ? (
          <p className="mt-4 rounded-2xl bg-blue-50 p-4 font-semibold leading-7 text-slate-700 dark:bg-slate-800 dark:text-slate-200">
            {message}
          </p>
        ) : null}
      </Card>

      <Card className="mt-4">
        <h2 className="text-lg font-black text-slate-950 dark:text-white">週次レビュー</h2>
        <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">{weekStartKey()}からの週。同じ週は上書き更新されます。</p>
        <div className="mt-4 grid gap-3 sm:grid-cols-2">
          <label className="block">
            <span className="text-sm font-black">今週の成果</span>
            <textarea value={weeklyAchievements} onChange={(event) => setWeeklyAchievements(event.target.value)} rows={3} className={inputClass} placeholder="例：二次方程式を30問解けた" />
          </label>
          <label className="block">
            <span className="text-sm font-black">詰まりポイント</span>
            <textarea value={weeklyBlockers} onChange={(event) => setWeeklyBlockers(event.target.value)} rows={3} className={inputClass} placeholder="例：英語の長文で時間が足りない" />
          </label>
          <label className="block">
            <span className="text-sm font-black">来週の重点科目</span>
            <select value={weeklyFocus} onChange={(event) => setWeeklyFocus(event.target.value as SubjectId | "other")} className={inputClass}>
              {subjects.map((item) => <option key={item.id} value={item.id}>{item.name}</option>)}
              <option value="other">その他</option>
            </select>
          </label>
        </div>
        <Button className="mt-4 min-h-12 w-full sm:w-auto" onClick={saveWeeklyReview}>週次レビューを保存</Button>
        {extras.weeklyReviews.length ? (
          <div className="mt-5 space-y-3">
            {extras.weeklyReviews.slice(0, 8).map((review) => (
              <article key={review.id} className="rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
                <p className="font-black">{review.weekStart}の週・重点：{subjectName(review.focusSubject)}</p>
                {review.achievements ? <p className="mt-2 leading-7">成果：{review.achievements}</p> : null}
                {review.blockers ? <p className="mt-1 leading-7">詰まり：{review.blockers}</p> : null}
              </article>
            ))}
          </div>
        ) : (
          <p className="mt-4 text-sm font-semibold text-slate-500 dark:text-slate-400">まだ週次レビューはありません。</p>
        )}
      </Card>

      <div className="mt-4">
        <AnalysisPanel studyState={studyState} />
      </div>
    </>
  );
}
