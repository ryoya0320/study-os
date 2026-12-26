import { lazy, Suspense, useEffect, useState } from "react";
import { ErrorBoundary, Icon, type IconName } from "./components/common";
import {
  applyPwaUpdate,
  canInstall,
  isIosSafari,
  isStandalone,
  promptInstall,
  PWA_INSTALL_EVENT,
  PWA_UPDATE_EVENT
} from "./services/pwa";
import { loadFlashcards, STORAGE_PROBLEM_EVENT, type StorageProblem } from "./services/storage";
import { subscribeAuthUser } from "./services/auth";
import { dueReviewCount, shouldHandleShortcut } from "./lib/improvements";
import { navigate, useHashRoute, useStudyProgress, useTheme } from "./hooks";
const AI = lazy(() => import("./pages/AI").then((module) => ({ default: module.AI })));
const Community = lazy(() => import("./pages/Community").then((module) => ({ default: module.Community })));
import { Home } from "./pages/Home";
const Learning = lazy(() => import("./pages/Learning").then((module) => ({ default: module.Learning })));
const Profile = lazy(() => import("./pages/Profile").then((module) => ({ default: module.Profile })));
const Schedule = lazy(() => import("./pages/Schedule").then((module) => ({ default: module.Schedule })));
const AdminHome = lazy(() =>
  import("./pages/admin").then((module) => ({ default: module.AdminHome }))
);
import type { RouteName } from "./types";

interface NavItem {
  route: Exclude<RouteName, "admin">;
  label: string;
  icon: IconName;
  path: string;
}

const navItems: NavItem[] = [
  { route: "home", label: "ホーム", icon: "home", path: "/" },
  { route: "learning", label: "学習", icon: "book", path: "/learning" },
  { route: "ai", label: "AI家庭教師", icon: "spark", path: "/ai" },
  { route: "schedule", label: "スケジュール", icon: "calendar", path: "/schedule" },
  { route: "community", label: "コミュニティ", icon: "users", path: "/community" },
  { route: "profile", label: "マイページ", icon: "user", path: "/profile" }
];

export default function App() {
  const route = useHashRoute();
  const [updateReady, setUpdateReady] = useState(false);
  const [installReady, setInstallReady] = useState(canInstall());
  const [installDismissed, setInstallDismissed] = useState(
    () => localStorage.getItem("study-os:install-guide-dismissed") === "1"
  );
  const [storageProblem, setStorageProblem] = useState("");
  const [online, setOnline] = useState(() => navigator.onLine);
  const [shortcutHelpOpen, setShortcutHelpOpen] = useState(false);

  useEffect(
    () =>
      subscribeAuthUser((_user, event) => {
        if (event === "PASSWORD_RECOVERY") {
          sessionStorage.setItem("study-os:password-recovery", "1");
          navigate("/profile");
        }
      }),
    []
  );

  useEffect(() => {
    if (!storageProblem) return;
    const id = window.setTimeout(() => setStorageProblem(""), 10000);
    return () => window.clearTimeout(id);
  }, [storageProblem]);

  useEffect(() => {
    const onUpdate = () => setUpdateReady(true);
    const onInstall = () => setInstallReady(true);
    const onStorage = (event: Event) => {
      const detail = (event as CustomEvent<StorageProblem>).detail;
      if (detail?.message) setStorageProblem(detail.message);
    };
    const onOnline = () => setOnline(true);
    const onOffline = () => setOnline(false);
    window.addEventListener(PWA_UPDATE_EVENT, onUpdate);
    window.addEventListener(PWA_INSTALL_EVENT, onInstall);
    window.addEventListener(STORAGE_PROBLEM_EVENT, onStorage);
    window.addEventListener("online", onOnline);
    window.addEventListener("offline", onOffline);
    return () => {
      window.removeEventListener(PWA_UPDATE_EVENT, onUpdate);
      window.removeEventListener(PWA_INSTALL_EVENT, onInstall);
      window.removeEventListener(STORAGE_PROBLEM_EVENT, onStorage);
      window.removeEventListener("online", onOnline);
      window.removeEventListener("offline", onOffline);
    };
  }, []);

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if (shortcutHelpOpen) {
        if (event.key === "Escape") setShortcutHelpOpen(false);
        return;
      }
      if (!shouldHandleShortcut(event)) return;
      const key = event.key.toLowerCase();
      const routes = ["/", "/learning", "/ai", "/schedule", "/community", "/profile"];
      if (key === "?") {
        event.preventDefault();
        setShortcutHelpOpen(true);
      } else if (/^[1-6]$/.test(key)) {
        event.preventDefault();
        navigate(routes[Number(key) - 1]);
      } else if (key === "r") {
        event.preventDefault();
        navigate("/learning?mode=review");
      } else if (key === "n") {
        event.preventDefault();
        navigate("/schedule");
        window.setTimeout(() => window.dispatchEvent(new CustomEvent("study-os:focus-task")), 80);
      } else if (key === "t") {
        event.preventDefault();
        navigate("/schedule");
        window.setTimeout(() => window.dispatchEvent(new CustomEvent("study-os:toggle-timer")), 80);
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [shortcutHelpOpen]);

  const dismissInstallGuide = () => {
    localStorage.setItem("study-os:install-guide-dismissed", "1");
    setInstallDismissed(true);
  };
  const showInstallGuide = !isStandalone() && !installDismissed && (installReady || isIosSafari());
  const { theme, toggleTheme } = useTheme();
  const {
    studyState,
    gamification,
    answerQuestion,
    recordCardReview,
    recordNoteCreated,
    claimMission,
    setLastLearning,
    addSeconds,
    reload
  } = useStudyProgress();

  const reviewBadge = dueReviewCount(studyState, loadFlashcards()).total;

  const page = (() => {
    switch (route.name) {
      case "learning":
        return (
          <Learning
            studyState={studyState}
            onAnswer={answerQuestion}
            onCardReview={recordCardReview}
            onNoteCreated={recordNoteCreated}
            onLastLearning={setLastLearning}
            params={route.params}
          />
        );
      case "ai":
        return <AI studyState={studyState} />;
      case "schedule":
        return <Schedule studyState={studyState} onAddStudySeconds={addSeconds} />;
      case "community":
        return <Community />;
      case "profile":
        return <Profile
            theme={theme}
            onToggleTheme={toggleTheme}
            onDataChanged={reload}
            studyState={studyState}
            gamification={gamification}
            onClaimMission={claimMission}
          />;
      case "admin":
        return <AdminHome />;
      case "home":
      default:
        return <Home studyState={studyState} gamification={gamification} onClaimMission={claimMission} onDataChanged={reload} />;
    }
  })();

  return (
    <div className="min-h-screen bg-[#f8fbff] text-slate-950 dark:bg-slate-950 dark:text-white">
      <div className="mx-auto flex min-h-screen w-full max-w-[1440px]">
        <aside className="sticky top-0 hidden h-screen w-72 shrink-0 border-r border-blue-100 bg-white/90 px-5 py-6 backdrop-blur dark:border-slate-800 dark:bg-slate-950/90 lg:block">
          <button
            type="button"
            onClick={() => navigate("/")}
            className="flex w-full items-center gap-3 rounded-3xl px-3 py-2 text-left transition hover:bg-blue-50 dark:hover:bg-slate-900"
          >
            <span className="grid h-12 w-12 place-items-center rounded-2xl bg-brand-600 text-white">
              <Icon name="book" className="h-6 w-6" />
            </span>
            <span>
              <span className="block text-xl font-black tracking-tight">Study OS</span>
              <span className="block text-xs font-bold text-slate-500 dark:text-slate-400">
                無料・端末内家庭教師
              </span>
            </span>
          </button>

          <nav className="mt-8 space-y-1" aria-label="メインメニュー">
            {navItems.map((item) => {
              const active = route.name === item.route;
              return (
                <button
                  key={item.route}
                  type="button"
                  onClick={() => navigate(item.path)}
                  aria-current={active ? "page" : undefined}
                  className={`flex w-full items-center gap-3 rounded-2xl px-4 py-3 text-left font-black transition ${
                    active
                      ? "bg-brand-600 text-white"
                      : "text-slate-600 hover:bg-blue-50 hover:text-brand-700 dark:text-slate-300 dark:hover:bg-slate-900 dark:hover:text-blue-200"
                  }`}
                >
                  <Icon name={item.icon} />
                  <span className="flex-1">{item.label}</span>
                  {item.route === "learning" && reviewBadge > 0 ? (
                    <span className="rounded-full bg-rose-500 px-2 py-0.5 text-xs font-black text-white" aria-label={`今日の復習${reviewBadge}件`}>
                      {reviewBadge}
                    </span>
                  ) : null}
                </button>
              );
            })}
          </nav>

          <div className="mt-8 rounded-3xl bg-blue-50 p-4 dark:bg-slate-900">
            <p className="text-sm font-black text-slate-900 dark:text-white">PHASE 2〜9</p>
            <p className="mt-1 text-sm leading-6 text-slate-600 dark:text-slate-300">
              学習・無料家庭教師に加え、コミュニティと管理画面22メニューの接続形を用意しました。外部設定前は偽データや偽成功を表示しません。
            </p>
            <button
              type="button"
              onClick={() => navigate("/admin")}
              className="mt-3 inline-flex items-center gap-2 text-sm font-black text-brand-700 dark:text-blue-200"
            >
              <Icon name="shield" className="h-4 w-4" />
              管理画面の入口
            </button>
          </div>
        </aside>

        <div className="min-w-0 flex-1">
          <header className="sticky top-0 z-30 border-b border-blue-100 bg-[#f8fbff]/90 backdrop-blur dark:border-slate-800 dark:bg-slate-950/90">
            <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
              <button
                type="button"
                onClick={() => navigate("/")}
                className="flex items-center gap-2 font-black lg:hidden"
              >
                <span className="grid h-9 w-9 place-items-center rounded-xl bg-brand-600 text-white">
                  <Icon name="book" className="h-5 w-5" />
                </span>
                Study OS
              </button>
              <p className="hidden text-sm font-bold text-slate-500 dark:text-slate-400 lg:block">
                課金なしで学べる総合学習プラットフォーム
              </p>
              <div className="flex items-center gap-2">
              <button
                type="button"
                onClick={() => setShortcutHelpOpen(true)}
                className="hidden min-h-10 rounded-full border border-blue-200 bg-white px-3 py-2 text-sm font-black text-slate-700 transition hover:bg-blue-50 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200 sm:inline-flex"
                aria-label="キーボードショートカットのヘルプ"
              >
                ? キー
              </button>
              <button
                type="button"
                onClick={toggleTheme}
                className="inline-flex min-h-10 items-center gap-2 rounded-full border border-blue-200 bg-white px-3 py-2 text-sm font-black text-slate-700 transition hover:bg-blue-50 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200 dark:hover:bg-slate-800"
                aria-label={theme === "dark" ? "ライトモードへ切り替える" : "ダークモードへ切り替える"}
              >
                <Icon name={theme === "dark" ? "sun" : "moon"} className="h-4 w-4" />
                {theme === "dark" ? "ライト" : "ダーク"}
              </button>
              </div>
            </div>
          </header>

          <main className="mx-auto w-full max-w-6xl px-4 pb-28 pt-6 sm:px-6 lg:px-8 lg:pb-10">
            {!online ? (
              <p className="mb-4 rounded-3xl bg-slate-900 p-4 font-bold leading-7 text-white dark:bg-slate-800" role="status">
                オフラインです。学習・復習・暗記カードはこの端末でそのまま使えます。
              </p>
            ) : null}
            {updateReady ? (
              <div className="mb-4 flex flex-wrap items-center justify-between gap-3 rounded-3xl bg-blue-600 p-4 text-white" role="status">
                <p className="font-bold leading-7">Study OSの新しい版があります。</p>
                <button
                  type="button"
                  onClick={applyPwaUpdate}
                  className="min-h-11 rounded-2xl bg-white px-4 py-2.5 text-sm font-black text-blue-700"
                >
                  更新する
                </button>
              </div>
            ) : null}
            {showInstallGuide ? (
              <div className="mb-4 flex flex-wrap items-center justify-between gap-3 rounded-3xl border border-blue-100 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
                <p className="min-w-0 flex-1 font-bold leading-7 text-slate-700 dark:text-slate-200">
                  ホーム画面に追加すると、アプリのように開けてオフラインでも学習できます。
                  {isIosSafari() && !installReady ? " Safariの共有ボタンから「ホーム画面に追加」を選んでください。" : ""}
                </p>
                <div className="flex gap-2">
                  {installReady ? (
                    <button
                      type="button"
                      onClick={() => void promptInstall().then(() => setInstallReady(canInstall()))}
                      className="min-h-11 rounded-2xl bg-brand-600 px-4 py-2.5 text-sm font-black text-white"
                    >
                      追加する
                    </button>
                  ) : null}
                  <button
                    type="button"
                    onClick={dismissInstallGuide}
                    className="min-h-11 rounded-2xl border border-blue-200 bg-white px-4 py-2.5 text-sm font-black text-brand-700 dark:border-slate-700 dark:bg-slate-900 dark:text-blue-200"
                  >
                    あとで
                  </button>
                </div>
              </div>
            ) : null}
            <Suspense
              fallback={
                <p
                  className="rounded-3xl bg-white p-6 font-bold text-slate-600 dark:bg-slate-900 dark:text-slate-300"
                  role="status"
                  aria-live="polite"
                >
                  読み込み中…
                </p>
              }
            >
              <ErrorBoundary key={route.name}>{page}</ErrorBoundary>
            </Suspense>
            <footer className="mt-10 border-t border-blue-100 pt-5 text-sm font-semibold leading-6 text-slate-500 dark:border-slate-800 dark:text-slate-400">
              Study OS・教材300問（ゼロ勉180問＋高校・大学受験基礎120問）・専用デッキ110枚・家庭教師は端末内ルールベース（外部AI API・課金なし）
            </footer>
          </main>
        </div>
      </div>

      {shortcutHelpOpen ? (
        <div className="fixed inset-0 z-[60] grid place-items-center bg-slate-950/50 p-4" role="dialog" aria-modal="true" aria-labelledby="shortcut-title">
          <div className="w-full max-w-md rounded-3xl bg-white p-6 shadow-2xl dark:bg-slate-900">
            <h2 id="shortcut-title" className="text-xl font-black">キーボードショートカット</h2>
            <dl className="mt-4 space-y-3 font-semibold leading-7">
              <div className="flex justify-between gap-4"><dt>画面切替</dt><dd>1〜6</dd></div>
              <div className="flex justify-between gap-4"><dt>予定追加へ移動</dt><dd>N</dd></div>
              <div className="flex justify-between gap-4"><dt>タイマー開始／一時停止</dt><dd>T</dd></div>
              <div className="flex justify-between gap-4"><dt>今日の復習</dt><dd>R</dd></div>
              <div className="flex justify-between gap-4"><dt>このヘルプ</dt><dd>?</dd></div>
            </dl>
            <p className="mt-4 text-sm leading-6 text-slate-500 dark:text-slate-400">入力中、修飾キー併用時、ダイアログ表示中は誤爆防止のため無効です。</p>
            <button type="button" autoFocus onClick={() => setShortcutHelpOpen(false)} className="mt-5 min-h-11 w-full rounded-2xl bg-brand-600 px-4 py-2.5 font-black text-white">閉じる（Esc）</button>
          </div>
        </div>
      ) : null}

      {storageProblem ? (
        <div
          className="fixed inset-x-3 bottom-24 z-50 mx-auto flex max-w-xl flex-wrap items-center gap-3 rounded-3xl bg-amber-50 p-4 shadow-xl ring-1 ring-amber-200 dark:bg-amber-950 dark:ring-amber-800 lg:bottom-6"
          role="alert"
          aria-live="assertive"
        >
          <p className="min-w-0 flex-1 font-bold leading-6 text-amber-950 dark:text-amber-100">{storageProblem}</p>
          <button
            type="button"
            onClick={() => { setStorageProblem(""); navigate("/profile"); }}
            className="min-h-11 rounded-2xl bg-amber-600 px-3 py-2 text-sm font-black text-white"
          >
            バックアップへ
          </button>
          <button
            type="button"
            onClick={() => setStorageProblem("")}
            className="min-h-11 rounded-2xl border border-amber-300 bg-white px-3 py-2 text-sm font-black text-amber-900 dark:border-amber-700 dark:bg-slate-900 dark:text-amber-100"
            aria-label="保存エラーの通知を閉じる"
          >
            閉じる
          </button>
        </div>
      ) : null}

      <nav
        className="fixed inset-x-0 bottom-0 z-40 border-t border-blue-100 bg-white/95 px-1 pb-[max(0.5rem,env(safe-area-inset-bottom))] pt-2 backdrop-blur dark:border-slate-800 dark:bg-slate-950/95 lg:hidden"
        aria-label="メインメニュー"
      >
        <div className="mx-auto grid max-w-xl grid-cols-6">
          {navItems.map((item) => {
            const active = route.name === item.route;
            return (
              <button
                key={item.route}
                type="button"
                onClick={() => navigate(item.path)}
                aria-current={active ? "page" : undefined}
                className={`flex min-h-14 flex-col items-center justify-center gap-1 rounded-2xl px-1 text-[11px] font-black transition ${
                  active
                    ? "bg-blue-100 text-brand-700 dark:bg-blue-950 dark:text-blue-200"
                    : "text-slate-500 dark:text-slate-400"
                }`}
              >
                <span className="relative">
                  <Icon name={item.icon} className="h-5 w-5" />
                  {item.route === "learning" && reviewBadge > 0 ? (
                    <span className="absolute -right-4 -top-2 min-w-5 rounded-full bg-rose-500 px-1 text-[10px] font-black leading-5 text-white" aria-label={`今日の復習${reviewBadge}件`}>
                      {reviewBadge}
                    </span>
                  ) : null}
                </span>
                <span className="leading-none">
                  {item.label
                    .replace("AI家庭教師", "AI先生")
                    .replace("スケジュール", "予定")
                    .replace("コミュニティ", "みんな")}
                </span>
              </button>
            );
          })}
        </div>
      </nav>
    </div>
  );
}
