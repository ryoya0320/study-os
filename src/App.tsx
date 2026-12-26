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
import { STORAGE_PROBLEM_EVENT, type StorageProblem } from "./services/storage";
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
        return <Home studyState={studyState} gamification={gamification} onClaimMission={claimMission} />;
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
                  {item.label}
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
            {storageProblem ? (
              <div className="mb-4 flex flex-wrap items-center justify-between gap-3 rounded-3xl bg-amber-50 p-4 dark:bg-amber-950/40" role="alert">
                <p className="min-w-0 flex-1 font-bold leading-7 text-amber-900 dark:text-amber-100">{storageProblem}</p>
                <button
                  type="button"
                  onClick={() => setStorageProblem("")}
                  className="min-h-11 rounded-2xl border border-amber-300 bg-white px-4 py-2.5 text-sm font-black text-amber-800 dark:border-amber-800 dark:bg-slate-900 dark:text-amber-200"
                >
                  閉じる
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
                <Icon name={item.icon} className="h-5 w-5" />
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
