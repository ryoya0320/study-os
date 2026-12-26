import { useState } from "react";
import { Button, Card, LocalImagePicker, PageHeader, ProgressBar } from "../components/common";
import { AuthCard } from "../components/profile/AuthCard";
import { GrowthPanel } from "../components/profile/GrowthPanel";
import { AccountSecurityPanel, LocalNotificationPanel } from "../components/profile/ConnectedPanels";
import {
  buildBadges,
  buildCsv,
  buildMissions,
  convertZeroStudyData,
  levelFromXp,
  mergeStudyStates,
  readZeroStudyRawFromLocalStorage,
  totalXp,
  type Mission,
  type ZeroStudyImportResult
} from "../lib";
import { ScoresGoalsPanel } from "../components/planning";
import { navigate } from "../hooks/useHashRoute";
import type { Theme } from "../hooks/useTheme";
import {
  exportLocalData,
  importLocalData,
  isSupabaseConfigured,
  loadExtras,
  loadFlashcards,
  loadNotes,
  loadProfile,
  loadTasks,
  loadStudyState,
  resetLocalData,
  saveExtras,
  saveProfile,
  saveStudyState
} from "../services";
import type { GamificationState, LocalExtras, ProfileState, StudyState } from "../types";

export function Profile({
  theme,
  onToggleTheme,
  onDataChanged,
  studyState,
  gamification,
  onClaimMission
}: {
  theme: Theme;
  onToggleTheme: () => void;
  onDataChanged: () => void;
  studyState: StudyState;
  gamification: GamificationState;
  onClaimMission: (mission: Mission) => void;
}) {
  const [profile, setProfile] = useState<ProfileState>(() => loadProfile());
  const [backup, setBackup] = useState("");
  const [message, setMessage] = useState("");
  const [extras, setExtras] = useState<LocalExtras>(() => loadExtras());
  const [legacyRaw, setLegacyRaw] = useState("");
  const [legacyPreview, setLegacyPreview] = useState<ZeroStudyImportResult | null>(null);
  const [legacyFound] = useState(() => readZeroStudyRawFromLocalStorage());
  const storageBytes = (() => {
    try {
      let total = 0;
      for (let i = 0; i < localStorage.length; i += 1) {
        const key = localStorage.key(i);
        if (key?.startsWith("study-os:")) total += (localStorage.getItem(key)?.length ?? 0) * 2;
      }
      return total;
    } catch {
      return 0;
    }
  })();

  const update = <K extends keyof ProfileState>(key: K, value: ProfileState[K]) => {
    setProfile((current) => ({ ...current, [key]: value }));
  };

  const save = () => {
    saveProfile(profile);
    setMessage("プロフィールをこの端末に保存しました。");
  };

  const makeBackup = () => {
    setBackup(exportLocalData());
    setMessage("バックアップJSONを作成しました。コピーして安全な場所へ保存してください。");
  };

  const downloadBackup = () => {
    const json = backup || exportLocalData();
    const blob = new Blob([json], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "study-os-backup.json";
    link.click();
    URL.revokeObjectURL(url);
    setBackup(json);
    setMessage("バックアップJSONをダウンロードしました。");
  };

  const downloadCsv = () => {
    const csv = buildCsv(studyState, loadExtras(), loadTasks());
    const blob = new Blob([csv], { type: "text/csv;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = "study-os-records.csv";
    link.click();
    URL.revokeObjectURL(url);
    setMessage("学習記録・解答履歴・成績・予定をCSVで保存しました。");
  };

  const updateNotifications = (patch: Partial<LocalExtras["notifications"]>) => {
    const next = { ...extras, notifications: { ...extras.notifications, ...patch } };
    setExtras(next);
    saveExtras(next);
  };

  const importBackup = () => {
    try {
      importLocalData(backup);
      setProfile(loadProfile());
      onDataChanged();
      setMessage("バックアップを読み込みました。");
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "読み込めませんでした。Study OSのバックアップJSONをそのまま貼り付けてください。");
    }
  };

  const previewLegacy = (raw: string) => {
    try {
      const result = convertZeroStudyData(raw);
      setLegacyPreview(result);
      setMessage(
        `ゼロ勉の記録を読み取れました：${result.preview.questionCount}問分・合計${result.preview.totalAttempts}回解答・復習対象${result.preview.reviewCount}問・${result.preview.dayCount}日分。内容を確認してから統合してください。`
      );
    } catch (error) {
      setLegacyPreview(null);
      setMessage(error instanceof Error ? error.message : "ゼロ勉の記録を読み取れませんでした。");
    }
  };

  const applyLegacy = () => {
    if (!legacyPreview) return;
    const merged = mergeStudyStates(loadStudyState(), legacyPreview.state);
    saveStudyState(merged);
    setLegacyPreview(null);
    setLegacyRaw("");
    onDataChanged();
    setMessage(
      "ゼロ勉の記録を統合しました。問題ごとの集計と日別集計だけを移し、存在しない個別履歴は作っていません。同じ問題は回数の多い方を残すため二重加算されません。"
    );
  };

  const reset = () => {
    const confirmed = window.confirm(
      "この端末の学習記録、プロフィール、タスク、暗記カード、ノート、XP・ミッション、成績・目標・履歴・問題セット、テーマ設定をすべて消しますか？"
    );
    if (!confirmed) return;
    resetLocalData();
    setProfile(loadProfile());
    setBackup("");
    onDataChanged();
    setMessage("端末内データをリセットしました。");
  };

  const inputClass =
    "mt-2 w-full rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";

  const xp = totalXp(gamification);
  const level = levelFromXp(xp);
  const missions = buildMissions(studyState, gamification);
  const badges = buildBadges(studyState, gamification, loadFlashcards(), loadNotes());

  return (
    <>
      <PageHeader
        eyebrow="Profile"
        title="マイページ"
        description="プロフィールと学習記録はこの端末に保存します。Supabase設定後はログインできますが、クラウド同期はまだ有効化していません。"
      />

      <div className="mb-4 grid gap-4 lg:grid-cols-2">
        <AuthCard />
        <Card>
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h2 className="text-lg font-black text-slate-950 dark:text-white">レベル・称号</h2>
              <p className="mt-2 text-3xl font-black text-slate-950 dark:text-white">Lv.{level.level} {level.title}</p>
              <p className="mt-1 font-semibold text-slate-600 dark:text-slate-300">{xp}XP・次のレベルまで{level.next - level.current}XP</p>
            </div>
            <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-black text-brand-700 dark:bg-blue-950 dark:text-blue-200">端末内判定</span>
          </div>
          <div className="mt-4"><ProgressBar value={level.progress} label="レベル進捗" /></div>
          <div className="mt-5 space-y-2">
            {missions.map((mission) => (
              <div key={mission.claimId} className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                <div className="min-w-0">
                  <p className="font-black text-slate-900 dark:text-white">{mission.period === "daily" ? "今日" : mission.period === "weekly" ? "週間" : "月間"}：{mission.title}</p>
                  <p className="text-sm text-slate-500 dark:text-slate-400">{mission.progress}/{mission.target}・{mission.rewardXp}XP</p>
                </div>
                <Button variant={mission.claimed ? "ghost" : "secondary"} disabled={!mission.complete || mission.claimed} onClick={() => onClaimMission(mission)}>
                  {mission.claimed ? "受取済み" : mission.complete ? "XPを受け取る" : "進行中"}
                </Button>
              </div>
            ))}
          </div>
          <h3 className="mt-6 font-black text-slate-950 dark:text-white">バッジ {badges.filter((badge) => badge.unlocked).length}/{badges.length}</h3>
          <div className="mt-3 grid gap-2 sm:grid-cols-2">
            {badges.map((badge) => (
              <div key={badge.id} className={`rounded-2xl p-3 ${badge.unlocked ? "bg-emerald-50 text-emerald-950 dark:bg-emerald-950/40 dark:text-emerald-100" : "bg-slate-50 text-slate-500 dark:bg-slate-800 dark:text-slate-400"}`}>
                <p className="font-black">{badge.unlocked ? "★" : "☆"} {badge.name}</p>
                <p className="mt-1 text-sm">{badge.description}</p>
              </div>
            ))}
          </div>
        </Card>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">プロフィール・目標</h2>
          <div className="mt-5 grid gap-4">
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">表示名</span>
              <input
                value={profile.displayName}
                onChange={(event) => update("displayName", event.target.value)}
                placeholder="例：りょうや"
                className={inputClass}
              />
            </label>
            <div className="rounded-3xl bg-blue-50 p-4 dark:bg-slate-800">
              <div className="flex items-center gap-4">
                <span
                  className="grid h-16 w-16 shrink-0 place-items-center rounded-full text-3xl text-white"
                  style={{ backgroundColor: profile.avatarColor || "#2563eb" }}
                  aria-label="選択中のアバター"
                >
                  {profile.avatarIcon || "★"}
                </span>
                <div className="min-w-0">
                  <p className="font-black text-slate-950 dark:text-white">アバター設定</p>
                  <p className="text-sm leading-6 text-slate-500 dark:text-slate-400">
                    アイコン・色・表示称号に加え、画像は端末内プレビューだけ使えます。クラウド保存はStorage設定待ちです。
                  </p>
                  <p className="mt-1 font-black text-brand-700 dark:text-blue-200">{profile.avatarTitle || level.title}</p>
                </div>
              </div>
              <p className="mb-2 mt-4 text-sm font-black">アイコン</p>
              <div className="flex flex-wrap gap-2">
                {["★", "◆", "●", "▲", "✿", "⚡", "☾", "♞"].map((icon) => (
                  <button
                    key={icon}
                    type="button"
                    onClick={() => update("avatarIcon", icon)}
                    className={`grid h-11 w-11 place-items-center rounded-full text-xl font-black ${profile.avatarIcon === icon ? "bg-brand-600 text-white" : "bg-white text-slate-700 dark:bg-slate-900 dark:text-white"}`}
                    aria-label={`アバターアイコン ${icon}`}
                  >
                    {icon}
                  </button>
                ))}
              </div>
              <p className="mb-2 mt-4 text-sm font-black">色</p>
              <div className="flex flex-wrap gap-2">
                {["#2563eb", "#059669", "#db2777", "#7c3aed", "#ea580c", "#0891b2", "#475569"].map((color) => (
                  <button
                    key={color}
                    type="button"
                    onClick={() => update("avatarColor", color)}
                    className={`h-11 w-11 rounded-full border-4 ${profile.avatarColor === color ? "border-slate-950 dark:border-white" : "border-transparent"}`}
                    style={{ backgroundColor: color }}
                    aria-label={`アバター色 ${color}`}
                  />
                ))}
              </div>
              <label className="mt-4 block">
                <span className="text-sm font-black">表示称号</span>
                <select value={profile.avatarTitle || level.title} onChange={(event) => update("avatarTitle", event.target.value)} className={inputClass}>
                  {[level.title, "コツコツ学習者", "復習マスター", "弱点ハンター", "集中ファイター", "知識コレクター"].filter((value, index, list) => list.indexOf(value) === index).map((title) => (
                    <option key={title} value={title}>{title}</option>
                  ))}
                </select>
              </label>
              <div className="mt-4"><LocalImagePicker label="プロフィール画像" value={profile.profileImageDataUrl} onChange={(value) => update("profileImageDataUrl", value)} /></div>
            </div>
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">学年</span>
              <select
                value={profile.grade}
                onChange={(event) => update("grade", event.target.value)}
                className={inputClass}
              >
                {["中学1年生", "中学2年生", "中学3年生", "高校1年生", "高校2年生", "高校3年生", "大学受験生"].map(
                  (grade) => (
                    <option key={grade} value={grade}>
                      {grade}
                    </option>
                  )
                )}
              </select>
            </label>
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">志望校</span>
              <input
                value={profile.targetSchool}
                onChange={(event) => update("targetSchool", event.target.value)}
                placeholder="未定でもOK"
                className={inputClass}
              />
            </label>
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">学校名（任意）</span>
              <input
                value={profile.schoolName ?? ""}
                onChange={(event) => update("schoolName", event.target.value)}
                placeholder="公開されません。この端末だけに保存"
                className={inputClass}
              />
            </label>
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">自己紹介・メモ（任意）</span>
              <textarea
                value={profile.bio ?? ""}
                onChange={(event) => update("bio", event.target.value)}
                rows={3}
                placeholder="得意・苦手、勉強の工夫など"
                className={`${inputClass} resize-y leading-7`}
              />
            </label>
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">学習目標</span>
              <input
                value={profile.goal}
                onChange={(event) => update("goal", event.target.value)}
                placeholder="例：毎日10問解く"
                className={inputClass}
              />
            </label>
            <label className="block">
              <span className="text-sm font-black text-slate-700 dark:text-slate-200">受験日・テスト日</span>
              <input
                type="date"
                value={profile.examDate}
                onChange={(event) => update("examDate", event.target.value)}
                className={inputClass}
              />
            </label>
            <Button onClick={save}>保存する</Button>
          </div>
        </Card>

        <div className="space-y-4">
          <Card>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">表示と接続状態</h2>
            <div className="mt-4 space-y-3 leading-7 text-slate-600 dark:text-slate-300">
              <p>
                現在のテーマ：<strong>{theme === "dark" ? "ダーク" : "ライト"}</strong>
              </p>
              <p>
                Supabase公開用環境変数：
                <strong>{isSupabaseConfigured ? "設定あり" : "未設定"}</strong>
                。認証は環境変数設定後に使えますが、RLS適用と学習データ同期は別途確認が必要です。
              </p>
              <p>
                家庭教師：<strong>端末内ルールベース（無料）</strong>。
                外部AI API、APIキー購入、従量課金は使いません。
              </p>
            </div>
            <div className="mt-5 flex flex-wrap gap-3">
              <Button variant="secondary" onClick={onToggleTheme}>
                {theme === "dark" ? "ライトモードにする" : "ダークモードにする"}
              </Button>
              <Button variant="ghost" onClick={() => navigate("/admin")}>
                管理画面の入口
              </Button>
            </div>
          </Card>

          <Card>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">通知設定</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
              設定はこの端末に保存され、ブラウザ許可後はページを開いている間の端末内通知に使えます。閉じた後のプッシュ配信は接続待ちです。
            </p>
            <div className="mt-4 space-y-3">
              {(
                [
                  ["reviewReminder", "復習リマインダー"],
                  ["missionReminder", "ミッション通知"],
                  ["scheduleReminder", "予定・テスト日リマインダー"]
                ] as const
              ).map(([key, label]) => (
                <label key={key} className="flex items-center justify-between gap-3 font-bold">
                  <span>{label}</span>
                  <input
                    type="checkbox"
                    checked={extras.notifications[key]}
                    onChange={(event) => updateNotifications({ [key]: event.target.checked })}
                    className="h-6 w-6 accent-blue-600"
                  />
                </label>
              ))}
              <label className="block">
                <span className="text-sm font-black">通知希望時刻</span>
                <input
                  type="time"
                  value={extras.notifications.reminderTime}
                  onChange={(event) => updateNotifications({ reminderTime: event.target.value })}
                  className={inputClass}
                />
              </label>
            </div>
          </Card>

          <Card>
            <h2 className="text-lg font-black text-slate-950 dark:text-white">データ管理</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
              学習記録、プロフィール、タスク、暗記カード、ノート、XP・ミッション、成績・目標・履歴・問題セットをJSONで書き出したり読み込んだりできます。旧形式のバックアップも読み込めます。
            </p>
            <textarea
              value={backup}
              onChange={(event) => setBackup(event.target.value)}
              rows={6}
              placeholder="バックアップJSONがここに表示されます。読み込む場合はここへ貼り付けてください。"
              className={`${inputClass} resize-y font-mono text-xs leading-5`}
              aria-label="バックアップJSON"
            />
            <div className="mt-4 flex flex-wrap gap-3">
              <Button variant="secondary" onClick={makeBackup}>
                バックアップを作る
              </Button>
              <Button variant="secondary" onClick={downloadBackup}>
                JSONを保存
              </Button>
              <Button variant="secondary" onClick={downloadCsv}>
                CSVを保存
              </Button>
              <Button variant="secondary" onClick={importBackup} disabled={!backup.trim()}>
                読み込む
              </Button>
              <Button variant="danger" onClick={reset}>
                端末内データを消す
              </Button>
            </div>
          </Card>
        </div>
      </div>

      <div className="mt-4">
        <Card>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">ゼロ勉からの移行</h2>
          <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
            ゼロ勉の記録（問題ごとの解答回数・正解数・復習期限と、日別の解答数）をStudy OSへ統合できます。ゼロ勉には個別の解答履歴がないため、履歴は作らず集計のまま移します。
            {legacyFound ? " この端末にゼロ勉の記録が見つかりました。" : " ゼロ勉の設定画面でコピーした記録コードを貼り付けることもできます。"}
          </p>
          <textarea
            value={legacyRaw}
            onChange={(event) => {
              setLegacyRaw(event.target.value);
              setLegacyPreview(null);
            }}
            rows={4}
            placeholder="ゼロ勉の記録コード（JSON）をここへ貼り付けてください"
            className={`${inputClass} resize-y font-mono text-xs leading-5`}
            aria-label="ゼロ勉の記録コード"
          />
          <div className="mt-4 flex flex-wrap gap-3">
            {legacyFound ? (
              <Button variant="secondary" onClick={() => previewLegacy(legacyFound)}>
                この端末のゼロ勉記録を確認する
              </Button>
            ) : null}
            <Button variant="secondary" disabled={!legacyRaw.trim()} onClick={() => previewLegacy(legacyRaw)}>
              貼り付けた記録を確認する
            </Button>
            {legacyPreview ? <Button onClick={applyLegacy}>確認した内容で統合する</Button> : null}
          </div>
          {legacyPreview ? (
            <div className="mt-4 rounded-2xl bg-blue-50 p-4 leading-7 text-slate-700 dark:bg-slate-800 dark:text-slate-200" role="status">
              <p className="font-black">移行プレビュー</p>
              <ul className="mt-1 list-disc pl-5">
                <li>対象の問題：{legacyPreview.preview.questionCount}問（合計{legacyPreview.preview.totalAttempts}回解答・{legacyPreview.preview.totalCorrect}回正解）</li>
                <li>復習対象：{legacyPreview.preview.reviewCount}問</li>
                <li>日別記録：{legacyPreview.preview.dayCount}日分（合計{legacyPreview.preview.totalSolvedDays}問）</li>
                {legacyPreview.preview.createdAt ? <li>ゼロ勉の開始記録：{legacyPreview.preview.createdAt}</li> : null}
                {legacyPreview.preview.ignoredQuestionIds.length ? (
                  <li>対応する問題がなく除外：{legacyPreview.preview.ignoredQuestionIds.length}件</li>
                ) : null}
              </ul>
              <p className="mt-2 text-sm">統合してもゼロ勉側の記録は消えません。同じ問題・同じ日は回数の多い方を残します。</p>
            </div>
          ) : null}
          <p className="mt-4 text-sm font-semibold text-slate-500 dark:text-slate-400">
            この端末のStudy OS保存量：約{(storageBytes / 1024).toFixed(0)}KB。容量がいっぱいになると保存できない旨を表示します。
          </p>
        </Card>
      </div>

      <div className="mt-4 grid gap-4 lg:grid-cols-2">
        <AccountSecurityPanel />
        <LocalNotificationPanel />
      </div>

      <div className="mt-4">
        <GrowthPanel studyState={studyState} gamification={gamification} onClaimMission={onClaimMission} />
      </div>

      <div className="mt-4">
        <ScoresGoalsPanel />
      </div>

      {message ? (
        <p className="mt-4 rounded-3xl bg-blue-50 p-5 font-semibold leading-7 text-slate-700 dark:bg-slate-900 dark:text-slate-200">
          {message}
        </p>
      ) : null}
    </>
  );
}
