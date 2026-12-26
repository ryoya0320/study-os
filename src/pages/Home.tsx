import { Button, Card, PageHeader, ProgressBar } from "../components/common";
import { StatCard, SubjectProgressCard } from "../components/dashboard";
import { navigate } from "../hooks/useHashRoute";
import {
  addDays,
  buildMissions,
  dailySeries,
  expandTasks,
  periodStats,
  strongUnits,
  calculateStreak,
  levelFromXp,
  masteredCount,
  milestonePace,
  questions,
  reviewQuestions,
  strongestSubject,
  studySecondsForDays,
  subjectById,
  subjectProgress,
  totalAttempts,
  totalCorrect,
  totalXp,
  weakUnits,
  weakestSubject
} from "../lib";
import {
  insertSampleData,
  loadExtras,
  loadFlashcards,
  loadNotes,
  loadProfile,
  loadTasks,
  removeSampleData,
  updateExtras
} from "../services/storage";
import { useState } from "react";
import type { GamificationState, StudyState } from "../types";
import type { Mission } from "../lib";
import { dateKey, formatDuration, percent } from "../utils";

export function Home({
  studyState,
  gamification,
  onClaimMission,
  onDataChanged
}: {
  studyState: StudyState;
  gamification: GamificationState;
  onClaimMission: (mission: Mission) => void;
  onDataChanged: () => void;
}) {
  const [sampleMessage, setSampleMessage] = useState("");
  const [, setSampleRevision] = useState(0);
  const profile = loadProfile();
  const today = studyState.days[dateKey()] ?? { solved: 0, correct: 0, studySeconds: 0 };
  const review = reviewQuestions(studyState);
  const progress = subjectProgress(studyState);
  const weak = weakestSubject(studyState);
  const strong = strongestSubject(studyState);
  const attempts = totalAttempts(studyState);
  const accuracy = percent(totalCorrect(studyState), attempts);
  const missionTarget = 10;
  const missionRate = percent(Math.min(today.solved, missionTarget), missionTarget);
  const missions = buildMissions(studyState, gamification);
  const dailyMissions = missions.filter((mission) => mission.period === "daily");
  const xp = totalXp(gamification);
  const level = levelFromXp(xp);
  const extras = loadExtras();
  const tasks = loadTasks();
  const todayOccurrences = expandTasks(tasks, dateKey(), dateKey());
  const upcoming = expandTasks(tasks, dateKey(), addDays(dateKey(), 30)).filter(
    (item) => (item.task.kind ?? "study") !== "study"
  );
  const weekStats = periodStats(studyState, 7);
  const monthStats = periodStats(studyState, 30);
  const dailyGoalRate = extras.goals.dailyMinutes
    ? percent(Math.round(today.studySeconds / 60), extras.goals.dailyMinutes)
    : 0;
  const weeklyGoalRate = extras.goals.weeklyMinutes
    ? percent(Math.round(weekStats.studySeconds / 60), extras.goals.weeklyMinutes)
    : 0;
  const monthlyGoalRate = extras.goals.monthlyMinutes
    ? percent(Math.round(monthStats.studySeconds / 60), extras.goals.monthlyMinutes)
    : 0;
  const weakUnit = weakUnits(studyState, 1)[0];
  const strongUnit = strongUnits(studyState, 1)[0];
  const minutesSeries = dailySeries(studyState, 7);
  const maxMinutes = Math.max(1, ...minutesSeries.map((day) => day.minutes));

  const lastSevenDays = Array.from({ length: 7 }, (_, index) => {
    const date = new Date();
    date.setDate(date.getDate() - (6 - index));
    const key = dateKey(date);
    return {
      key,
      label: `${date.getMonth() + 1}/${date.getDate()}`,
      solved: studyState.days[key]?.solved ?? 0
    };
  });
  const maxSolved = Math.max(1, ...lastSevenDays.map((day) => day.solved));

  const isEmptyStart =
    attempts === 0 && tasks.length === 0 && loadNotes().length === 0 && !extras.sampleData;
  const showOnboarding = !extras.onboardingDismissed && (isEmptyStart || Boolean(extras.sampleData));
  const addSample = () => {
    if (insertSampleData()) {
      setSampleMessage("サンプルを投入しました。予定・復習カード・学習ログには「サンプル」と表示されます。");
      setSampleRevision((value) => value + 1);
      onDataChanged();
    } else {
      setSampleMessage("サンプルを投入できませんでした。保存容量を確認してください。");
    }
  };
  const deleteSample = () => {
    if (!window.confirm("サンプルの予定・カード・ノート・学習ログだけを削除しますか？自分の記録は消えません。")) return;
    if (removeSampleData()) {
      setSampleMessage("サンプルだけを削除しました。自分の記録は残っています。");
      setSampleRevision((value) => value + 1);
      onDataChanged();
    }
  };
  const dismissOnboarding = () => {
    updateExtras({ onboardingDismissed: true });
    setSampleRevision((value) => value + 1);
  };
  const dueCards = loadFlashcards().filter((card) => {
    const due = card.nextReviewAt ?? card.dueAt;
    return due !== null && due !== undefined && due <= Date.now();
  }).length;

  const examCountdown = profile.examDate
    ? Math.ceil(
        (new Date(`${profile.examDate}T00:00:00`).getTime() -
          new Date(`${dateKey()}T00:00:00`).getTime()) /
          86400000
      )
    : null;

  return (
    <>
      <PageHeader
        eyebrow="Study OS"
        title={profile.displayName ? `${profile.displayName}さんの今日の学習` : "今日の学習"}
        description="問題演習、復習、計画をひとつの画面で確認できます。記録は現在この端末に保存されています。"
        action={
          <Button onClick={() => navigate(gamification.lastLearningPath)}>
            {gamification.lastLearningLabel}
          </Button>
        }
      />

      {showOnboarding ? (
        <Card className="mb-4 border-blue-200 bg-blue-50/70 dark:border-blue-900 dark:bg-blue-950/30">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div className="min-w-0 flex-1">
              <p className="text-xs font-black tracking-wide text-brand-700 dark:text-blue-200">はじめに</p>
              <h2 className="mt-1 text-lg font-black text-slate-950 dark:text-white">
                {extras.sampleData ? "サンプルデータが入っています" : "使い方をサンプルで試せます"}
              </h2>
              <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
                科目別の予定、復習カード、学習ログの見本を明示して追加します。既存データは上書きせず、サンプルだけを後から削除できます。
              </p>
              {sampleMessage ? <p className="mt-2 font-bold text-brand-700 dark:text-blue-200" role="status">{sampleMessage}</p> : null}
            </div>
            <span className="rounded-full bg-amber-100 px-3 py-1 text-xs font-black text-amber-800 dark:bg-amber-950 dark:text-amber-200">サンプル表示あり</span>
          </div>
          <div className="mt-4 flex flex-wrap gap-2">
            {extras.sampleData ? (
              <Button variant="danger" onClick={deleteSample}>サンプルだけ削除</Button>
            ) : (
              <Button onClick={addSample}>サンプルを投入</Button>
            )}
            <Button variant="secondary" onClick={() => navigate("/learning")}>サンプルなしで始める</Button>
            <Button variant="ghost" onClick={dismissOnboarding}>この案内を閉じる</Button>
          </div>
        </Card>
      ) : sampleMessage ? (
        <p className="mb-4 rounded-3xl bg-blue-50 p-4 font-bold text-brand-700 dark:bg-slate-900 dark:text-blue-200" role="status">{sampleMessage}</p>
      ) : null}

      <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
        <StatCard label="今日解いた問題" value={`${today.solved}問`} note={`ミッション達成率 ${missionRate}%`} />
        <StatCard label="連続学習" value={`${calculateStreak(studyState)}日`} note="1問でも解くと継続" />
        <StatCard label="今日の復習" value={`${review.length + dueCards}件`} note={`問題${review.length}問・カード${dueCards}枚`} />
        <StatCard
          label="全体の正答率"
          value={attempts ? `${accuracy}%` : "—"}
          note={attempts ? `${attempts}回回答` : "まだ回答記録なし"}
        />
        <StatCard label="今日の学習時間" value={formatDuration(today.studySeconds)} note={`目標${extras.goals.dailyMinutes}分の${dailyGoalRate}%`} />
        <StatCard label="週間学習時間" value={formatDuration(studySecondsForDays(studyState, 7))} note={`目標${extras.goals.weeklyMinutes}分の${weeklyGoalRate}%`} />
        <StatCard label="月間学習時間" value={formatDuration(studySecondsForDays(studyState, 30))} note={`目標${extras.goals.monthlyMinutes}分の${monthlyGoalRate}%`} />
        <StatCard
          label="覚えた問題"
          value={`${masteredCount(studyState)}問`}
          note={`全${questions.length}問中`}
        />
      </div>

      <div className="mt-4 grid gap-4 lg:grid-cols-[1.35fr_1fr]">
        <Card>
          <div className="flex flex-wrap items-start justify-between gap-4">
            <div>
              <h2 className="text-lg font-black text-slate-950 dark:text-white">今日のミッション</h2>
              <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">
                {profile.goal || "毎日10問解く"}
              </p>
            </div>
            <span className="rounded-full bg-blue-100 px-3 py-1 text-sm font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
              {Math.min(today.solved, missionTarget)}/{missionTarget}問
            </span>
          </div>
          <div className="mt-5 h-3 overflow-hidden rounded-full bg-blue-100 dark:bg-slate-800">
            <div className="h-full rounded-full bg-brand-600" style={{ width: `${missionRate}%` }} />
          </div>
          <div className="mt-5 flex flex-wrap gap-3">
            <Button onClick={() => navigate("/learning")}>続きを解く</Button>
            <Button
              variant="secondary"
              onClick={() => navigate("/learning?mode=review")}
              disabled={review.length === 0}
            >
              復習{review.length}問
            </Button>
            <Button variant="ghost" onClick={() => navigate("/schedule")}>
              計画を見る
            </Button>
            <Button variant="secondary" onClick={() => navigate("/learning?tab=cards")}>
              暗記カード
            </Button>
            {extras.session ? (
              <Button variant="secondary" onClick={() => navigate("/learning")}>
                途中セッションの続き（{extras.session.index + 1}/{extras.session.questionIds.length}問目）
              </Button>
            ) : null}
            {weakUnit ? (
              <Button variant="secondary" onClick={() => navigate(`/learning?subject=${weakUnit.subject}&mode=weak`)}>
                弱点克服チャレンジ
              </Button>
            ) : null}
          </div>
          <div className="mt-6 rounded-3xl bg-blue-50 p-4 dark:bg-slate-800">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <p className="font-black text-slate-950 dark:text-white">Lv.{level.level} {level.title}</p>
              <p className="text-sm font-black text-brand-700 dark:text-blue-200">{xp}XP</p>
            </div>
            <div className="mt-3"><ProgressBar value={level.progress} label="レベル進捗" /></div>
            <div className="mt-4 space-y-2">
              {dailyMissions.map((mission) => (
                <div key={mission.claimId} className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-white p-3 dark:bg-slate-900">
                  <div className="min-w-0">
                    <p className="font-black text-slate-900 dark:text-white">{mission.title}</p>
                    <p className="text-sm text-slate-500 dark:text-slate-400">{mission.progress}/{mission.target}・{mission.rewardXp}XP</p>
                  </div>
                  <Button variant={mission.claimed ? "ghost" : "secondary"} disabled={!mission.complete || mission.claimed} onClick={() => onClaimMission(mission)}>
                    {mission.claimed ? "受取済み" : mission.complete ? "受け取る" : "進行中"}
                  </Button>
                </div>
              ))}
            </div>
          </div>
        </Card>

        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">おすすめ</h2>
          <div className="mt-4 space-y-3 leading-7 text-slate-600 dark:text-slate-300">
            <p>
              {review.length
                ? `復習待ちが${review.length}問あります。新しい問題の前に解くのがおすすめです。`
                : "復習待ちはありません。未挑戦の問題へ進めます。"}
            </p>
            <p>
              {weak
                ? `苦手候補は${subjectById[weak.subject].name}（正答率${weak.accuracy}%）です。`
                : "各教科を3回以上解くと、苦手候補を表示します。"}
            </p>
            <p>
              {strong
                ? `得意候補は${subjectById[strong.subject].name}（正答率${strong.accuracy}%）です。`
                : "得意候補は学習記録が増えると表示します。"}
            </p>
            <p>
              {weakUnit
                ? `一番の弱点単元は${subjectById[weakUnit.subject].name}・${weakUnit.unit}（正答率${weakUnit.accuracy}%）です。`
                : "単元ごとの弱点は、同じ単元を2回以上解くと表示します。"}
            </p>
            <p>
              {strongUnit
                ? `一番の得意単元は${subjectById[strongUnit.subject].name}・${strongUnit.unit}（正答率${strongUnit.accuracy}%）です。`
                : "得意単元は記録が増えると表示します。"}
            </p>
            <p>
              {examCountdown === null
                ? "マイページで受験日を設定すると、カウントダウンを表示します。"
                : examCountdown >= 0
                  ? `受験日まであと${examCountdown}日です。`
                  : "設定した受験日を過ぎています。マイページで更新してください。"}
            </p>
          </div>
          <Button variant="secondary" className="mt-5" onClick={() => navigate("/ai")}>
            無料家庭教師で計画を作る
          </Button>
        </Card>
      </div>

      <Card className="mt-4">
        <div className="flex flex-wrap items-end justify-between gap-3">
          <div>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">直近7日の回答数</h2>
            <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">
              この端末に保存された記録だけを表示しています。
            </p>
          </div>
          <span className="text-sm font-black text-brand-700 dark:text-blue-200">
            合計 {lastSevenDays.reduce((sum, day) => sum + day.solved, 0)}問
          </span>
        </div>
        <div className="mt-6 grid h-36 grid-cols-7 items-end gap-2" aria-label="直近7日の回答数グラフ">
          {lastSevenDays.map((day) => (
            <div key={day.key} className="flex h-full flex-col items-center justify-end gap-2">
              <span className="text-xs font-black text-slate-500 dark:text-slate-400">{day.solved}</span>
              <div
                className="w-full max-w-10 rounded-t-2xl bg-brand-600/85"
                style={{ height: `${Math.max(6, (day.solved / maxSolved) * 78)}%` }}
              />
              <span className="text-[11px] font-bold text-slate-500 dark:text-slate-400">{day.label}</span>
            </div>
          ))}
        </div>
      </Card>

      <div className="mt-4 grid gap-4 lg:grid-cols-2">
        <Card>
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h2 className="text-lg font-black text-slate-950 dark:text-white">今日の予定</h2>
            <Button variant="ghost" onClick={() => navigate("/schedule")}>
              スケジュールへ
            </Button>
          </div>
          {todayOccurrences.length === 0 ? (
            <p className="mt-3 leading-7 text-slate-600 dark:text-slate-300">
              今日の予定はありません。スケジュールで追加できます。
            </p>
          ) : (
            <ul className="mt-3 space-y-2">
              {todayOccurrences.map((item) => (
                <li key={`${item.task.id}-${item.date}`} className="rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                  <span className={item.done ? "line-through opacity-50" : ""}>
                    {item.done ? "✓ " : ""}
                    {item.task.title}
                  </span>
                  <span className="ml-2 text-sm text-slate-500 dark:text-slate-400">
                    {item.task.plannedMinutes ? `予定${item.task.plannedMinutes}分` : ""}
                  </span>
                </li>
              ))}
            </ul>
          )}
          {upcoming.length ? (
            <p className="mt-4 leading-7 text-amber-800 dark:text-amber-200">
              次のテスト・受験：{upcoming[0].date} {upcoming[0].task.title}
              {(() => { const pace = milestonePace(upcoming[0].date, upcoming[0].task.plannedMinutes ?? 0); return pace ? `（${pace.label}${pace.requiredMinutesPerDay ? `・約${pace.requiredMinutesPerDay}分/日` : ""}）` : ""; })()}
            </p>
          ) : null}
          <div className="mt-4 space-y-3">
            {(
              [
                ["今日の時間目標", dailyGoalRate],
                ["週間の時間目標", weeklyGoalRate],
                ["月間の時間目標", monthlyGoalRate]
              ] as const
            ).map(([label, value]) => (
              <div key={label}>
                <div className="flex justify-between text-sm font-bold">
                  <span>{label}</span>
                  <span>{value}%</span>
                </div>
                <ProgressBar value={value} label={label} />
              </div>
            ))}
          </div>
        </Card>

        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">直近7日の学習時間</h2>
          <div className="mt-5 grid h-36 grid-cols-7 items-end gap-2" aria-label="直近7日の学習時間グラフ">
            {minutesSeries.map((day) => (
              <div key={day.key} className="flex h-full flex-col items-center justify-end gap-2">
                <span className="text-xs font-black text-slate-500 dark:text-slate-400">{day.minutes}分</span>
                <div
                  className="w-full max-w-10 rounded-t-2xl bg-emerald-500/85"
                  style={{ height: `${Math.max(6, (day.minutes / maxMinutes) * 78)}%` }}
                />
                <span className="text-[11px] font-bold text-slate-500 dark:text-slate-400">{day.label}</span>
              </div>
            ))}
          </div>
          <p className="mt-3 text-sm font-semibold text-slate-500 dark:text-slate-400">
            週間正答率 {weekStats.accuracy}%／月間正答率 {monthStats.accuracy}%
          </p>
        </Card>
      </div>

      <div className="mb-3 mt-7 flex items-end justify-between gap-4">
        <div>
          <h2 className="text-xl font-black text-slate-950 dark:text-white">教科別進捗</h2>
          <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">
            カードを押すと、その教科の演習へ進みます。
          </p>
        </div>
      </div>
      <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-3">
        {progress.map((item) => (
          <SubjectProgressCard
            key={item.subject}
            progress={item}
            onOpen={() => navigate(`/learning?subject=${item.subject}`)}
          />
        ))}
      </div>
    </>
  );
}
