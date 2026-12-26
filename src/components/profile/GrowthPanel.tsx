import { useMemo, useState } from "react";
import { Button, Card, ProgressBar } from "../common";
import {
  buildBadges,
  buildMissions,
  growthHistory,
  levelFromXp,
  personalRecords,
  totalXp,
  type Mission
} from "../../lib";
import { loadExtras, loadFlashcards, loadNotes, saveExtras } from "../../services/storage";
import type { GamificationState, StudyState } from "../../types";
import { dateKey } from "../../utils";

export function GrowthPanel({
  studyState,
  gamification,
  onClaimMission
}: {
  studyState: StudyState;
  gamification: GamificationState;
  onClaimMission: (mission: Mission) => void;
}) {
  const [extras, setExtras] = useState(() => loadExtras());
  const [monthOffset, setMonthOffset] = useState(0);
  const missions = buildMissions(studyState, gamification);
  const monthly = missions.filter((mission) => mission.period === "monthly");
  const badges = buildBadges(studyState, gamification, loadFlashcards(), loadNotes());
  const records = personalRecords(studyState, gamification, extras);
  const history = growthHistory(gamification, extras);
  const xp = totalXp(gamification);
  const level = levelFromXp(xp);

  const celebrations = [
    ...missions
      .filter((mission) => mission.complete && !mission.claimed)
      .map((mission) => ({
        id: `mission-complete:${mission.claimId}`,
        text: `ミッション達成！「${mission.title}」で${mission.rewardXp}XPを受け取れます。`
      })),
    ...badges
      .filter((badge) => badge.unlocked)
      .map((badge) => ({ id: `badge:${badge.id}`, text: `バッジ獲得！「${badge.name}」` }))
  ].filter((item) => !extras.seenCelebrations.includes(item.id));

  const dismissCelebration = (id: string) => {
    const current = loadExtras();
    const next = { ...current, seenCelebrations: [...current.seenCelebrations, id] };
    saveExtras(next);
    setExtras(next);
  };

  const calendar = useMemo(() => {
    const base = new Date();
    base.setDate(1);
    base.setMonth(base.getMonth() + monthOffset);
    const year = base.getFullYear();
    const month = base.getMonth();
    const firstDay = new Date(year, month, 1).getDay();
    const lastDate = new Date(year, month + 1, 0).getDate();
    const cells: ({ key: string; day: number; solved: number; minutes: number } | null)[] = [];
    for (let i = 0; i < firstDay; i += 1) cells.push(null);
    for (let day = 1; day <= lastDate; day += 1) {
      const key = dateKey(new Date(year, month, day));
      const record = studyState.days[key];
      cells.push({
        key,
        day,
        solved: record?.solved ?? 0,
        minutes: Math.round((record?.studySeconds ?? 0) / 60)
      });
    }
    return { year, month: month + 1, cells };
  }, [monthOffset, studyState]);

  return (
    <div className="space-y-4">
      {celebrations.slice(0, 2).map((item) => (
        <div
          key={item.id}
          className="celebration-pop rounded-3xl border border-amber-200 bg-amber-50 p-5 text-amber-950 dark:border-amber-900 dark:bg-amber-950/40 dark:text-amber-100"
          role="status"
        >
          <div className="flex flex-wrap items-center justify-between gap-3">
            <p className="text-lg font-black">★ {item.text}</p>
            <Button variant="secondary" onClick={() => dismissCelebration(item.id)}>
              閉じる
            </Button>
          </div>
        </div>
      ))}

      <Card>
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">月間ミッション</h2>
            <p className="mt-1 text-sm font-semibold text-slate-500 dark:text-slate-400">
              直近30日の解答・復習・継続を評価します。ランキングは外部設定待ちです。
            </p>
          </div>
          <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">
            Lv.{level.level}・{xp}XP
          </span>
        </div>
        <div className="mt-4 space-y-3">
          {monthly.map((mission) => (
            <div key={mission.claimId} className="rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="min-w-0">
                  <p className="font-black">{mission.title}</p>
                  <p className="text-sm text-slate-500 dark:text-slate-400">
                    {mission.description}・{mission.progress}/{mission.target}・{mission.rewardXp}XP
                  </p>
                </div>
                <Button
                  variant={mission.claimed ? "ghost" : "secondary"}
                  disabled={!mission.complete || mission.claimed}
                  onClick={() => onClaimMission(mission)}
                >
                  {mission.claimed ? "受取済み" : mission.complete ? "XPを受け取る" : "進行中"}
                </Button>
              </div>
              <div className="mt-3">
                <ProgressBar value={(mission.progress / mission.target) * 100} label={mission.title} />
              </div>
            </div>
          ))}
        </div>
      </Card>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h2 className="text-lg font-black text-slate-950 dark:text-white">
              学習カレンダー {calendar.year}年{calendar.month}月
            </h2>
            <div className="flex gap-2">
              <Button variant="ghost" onClick={() => setMonthOffset((value) => value - 1)}>前月</Button>
              <Button variant="ghost" onClick={() => setMonthOffset(0)}>今月</Button>
              <Button variant="ghost" onClick={() => setMonthOffset((value) => value + 1)}>翌月</Button>
            </div>
          </div>
          <div className="mt-4 grid grid-cols-7 gap-1 text-center text-xs font-black text-slate-500 dark:text-slate-400">
            {["日", "月", "火", "水", "木", "金", "土"].map((day) => <span key={day}>{day}</span>)}
          </div>
          <div className="mt-2 grid grid-cols-7 gap-1">
            {calendar.cells.map((cell, index) =>
              cell ? (
                <div
                  key={cell.key}
                  className={`min-h-14 rounded-xl p-1 text-center ${
                    cell.key === dateKey()
                      ? "bg-brand-600 text-white"
                      : cell.solved > 0
                        ? "bg-emerald-100 text-emerald-950 dark:bg-emerald-950/50 dark:text-emerald-100"
                        : "bg-slate-50 text-slate-500 dark:bg-slate-800 dark:text-slate-400"
                  }`}
                  title={`${cell.key}：${cell.solved}問・${cell.minutes}分`}
                >
                  <span className="block text-sm font-black">{cell.day}</span>
                  <span className="block text-[10px] font-bold leading-tight">
                    {cell.solved ? `${cell.solved}問` : ""}
                    {cell.minutes ? ` ${cell.minutes}分` : ""}
                  </span>
                </div>
              ) : (
                <span key={`empty-${index}`} />
              )
            )}
          </div>
        </Card>

        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">個人記録</h2>
          <dl className="mt-4 grid grid-cols-2 gap-3 text-sm">
            {[
              ["1日の最多解答", records.maxSolved.value ? `${records.maxSolved.value}問（${records.maxSolved.date}）` : "記録なし"],
              ["1日の最長学習", records.maxMinutes.value ? `${records.maxMinutes.value}分（${records.maxMinutes.date}）` : "記録なし"],
              ["最高正答率の日", records.bestAccuracy.value ? `${records.bestAccuracy.value}%（${records.bestAccuracy.date}）` : "5問以上の日が必要"],
              ["最長連続学習", `${records.longestStreak}日`],
              ["現在の連続学習", `${records.currentStreak}日`],
              ["模試ベスト", records.bestMock ? `${records.bestMock}%` : "記録なし"],
              ["累計解答", `${records.totalAttempts}回`],
              ["累計正解", `${records.totalCorrect}回`]
            ].map(([label, value]) => (
              <div key={label} className="rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                <dt className="font-bold text-slate-500 dark:text-slate-400">{label}</dt>
                <dd className="mt-1 font-black text-slate-950 dark:text-white">{value}</dd>
              </div>
            ))}
          </dl>
        </Card>
      </div>

      <Card>
        <h2 className="text-lg font-black text-slate-950 dark:text-white">成長履歴</h2>
        {history.length ? (
          <ul className="mt-4 space-y-2">
            {history.map((entry, index) => (
              <li key={`${entry.date}-${entry.label}-${index}`} className="flex flex-wrap justify-between gap-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                <span className="font-bold">{entry.label}</span>
                <span className="text-sm font-semibold text-slate-500 dark:text-slate-400">{entry.date}</span>
              </li>
            ))}
          </ul>
        ) : (
          <p className="mt-3 leading-7 text-slate-600 dark:text-slate-300">
            問題を解く、ミッションを受け取る、模擬試験を受けると成長履歴がここに残ります。
          </p>
        )}
      </Card>
    </div>
  );
}
