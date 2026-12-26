import { useEffect, useMemo, useState } from "react";
import { Button, Card } from "../common";
import {
  accountService,
  browserNotificationPermission,
  dueLocalReminders,
  getConnectionState,
  requestBrowserNotificationPermission,
  showLocalNotification,
  type ConnectionState
} from "../../services";
import { loadExtras, loadStudyState } from "../../services/storage";

type Row = Record<string, any>;

export function AccountSecurityPanel() {
  const [connection, setConnection] = useState<ConnectionState | null>(null);
  const [history, setHistory] = useState<Row[]>([]);
  const [requests, setRequests] = useState<Row[]>([]);
  const [maintenance, setMaintenance] = useState<Row | null>(null);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const connected = connection?.status === "connected";

  const load = async () => {
    const next = await getConnectionState();
    setConnection(next);
    if (next.status !== "connected") return;
    const [nextHistory, nextRequests, nextMaintenance] = await Promise.all([
      accountService.loginHistory(),
      accountService.requests(),
      accountService.maintenance()
    ]);
    setHistory(nextHistory as Row[]);
    setRequests(nextRequests as Row[]);
    setMaintenance(nextMaintenance as Row);
  };

  useEffect(() => {
    void load().catch((error) => setMessage(error instanceof Error ? error.message : "アカウント状態を読み込めませんでした。"));
  }, []);

  const run = async (action: () => Promise<unknown>, success: string) => {
    if (!connected) {
      setMessage("接続待ちです。Supabase設定とログイン後に使えます。端末内バックアップ・削除は下のデータ管理で使えます。");
      return;
    }
    setBusy(true);
    try {
      await action();
      setMessage(success);
      await load();
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "処理できませんでした。");
    } finally {
      setBusy(false);
    }
  };

  return (
    <Card>
      <h2 className="text-lg font-black">アカウント管理・セキュリティ</h2>
      <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
        {connection?.message ?? "接続状態を確認しています。"}
      </p>
      {maintenance?.maintenance?.enabled ? (
        <p className="mt-3 rounded-2xl bg-amber-50 p-4 font-bold text-amber-900 dark:bg-amber-950/40 dark:text-amber-100">
          メンテナンス表示: {maintenance.maintenance.message || "現在メンテナンス中です。"}
        </p>
      ) : null}
      {maintenance?.banner ? (
        <p className="mt-3 rounded-2xl bg-blue-50 p-4 font-bold dark:bg-slate-800">
          {maintenance.banner.title}: {maintenance.banner.body}
        </p>
      ) : null}
      <div className="mt-4 flex flex-wrap gap-2">
        <Button variant="secondary" disabled={busy} onClick={() => void run(() => accountService.recordLogin(), "ログイン履歴へ記録しました。")}>ログイン履歴に記録</Button>
        <Button variant="secondary" disabled={busy} onClick={() => void run(() => accountService.requestExport(), "データエクスポート申請を作成しました。生成は特権処理待ちです。")}>エクスポート申請</Button>
        <Button variant="danger" disabled={busy} onClick={() => {
          if (window.confirm("アカウントとクラウドデータの削除申請を作成しますか？即時削除ではありません。")) {
            void run(() => accountService.requestDeletion(), "削除申請を作成しました。確認後に特権処理で実行します。");
          }
        }}>削除申請</Button>
      </div>
      <h3 className="mt-6 font-black">ログイン履歴</h3>
      {history.length ? history.map((row) => (
        <p key={row.id} className="mt-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
          {new Date(row.created_at).toLocaleString("ja-JP")}・{row.device_label || "Webブラウザ"}
        </p>
      )) : <p className="mt-2 text-slate-500">接続後に表示されます。</p>}
      <h3 className="mt-6 font-black">エクスポート・削除申請</h3>
      {requests.length ? requests.map((row) => (
        <div key={row.id} className="mt-2 flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-slate-50 p-3 dark:bg-slate-800">
          <span>{row.request_type === "export" ? "エクスポート" : "削除"}・{row.status}・{new Date(row.requested_at).toLocaleString("ja-JP")}</span>
          {row.status === "pending" ? (
            <Button variant="ghost" disabled={busy} onClick={() => void run(() => accountService.cancelRequest(row.id), "申請を取り消しました。")}>取消</Button>
          ) : null}
        </div>
      )) : <p className="mt-2 text-slate-500">申請はありません。</p>}
      {message ? <p className="mt-4 font-semibold leading-7 text-slate-600 dark:text-slate-300">{message}</p> : null}
    </Card>
  );
}

export function LocalNotificationPanel() {
  const [permission, setPermission] = useState(browserNotificationPermission());
  const [message, setMessage] = useState("");
  const extras = loadExtras();
  const study = loadStudyState();
  const candidates = useMemo(() => {
    const now = Date.now();
    const dueReviews = Object.values(study.answers).filter((row) => row.dueAt !== null && row.dueAt <= now).length;
    const [hour, minute] = extras.notifications.reminderTime.split(":").map(Number);
    const reminderAt = new Date();
    reminderAt.setHours(hour || 19, minute || 0, 0, 0);
    return [
      {
        id: `review-${new Date().toDateString()}`,
        title: "復習の時間です",
        body: `期限が来た復習が${dueReviews}問あります。`,
        dueAt: dueReviews ? now : Number.POSITIVE_INFINITY,
        enabled: extras.notifications.reviewReminder
      },
      {
        id: `daily-${new Date().toDateString()}`,
        title: "Study OSの学習リマインダー",
        body: "今日の10問やミッションを確認しよう。",
        dueAt: reminderAt.getTime(),
        enabled: extras.notifications.missionReminder || extras.notifications.scheduleReminder
      }
    ];
  }, [extras.notifications, study.answers]);
  const due = dueLocalReminders(candidates);

  return (
    <Card>
      <h2 className="text-lg font-black">ブラウザ通知・端末内リマインダー</h2>
      <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
        現在の許可: <strong>{permission}</strong>。ページを開いている間の端末内通知は使えます。
        アプリを閉じた後のプッシュ配信は、通知基盤と購読登録が接続待ちです。
      </p>
      <div className="mt-4 flex flex-wrap gap-2">
        <Button variant="secondary" onClick={() => void requestBrowserNotificationPermission().then((next) => {
          setPermission(next);
          setMessage(next === "granted" ? "ブラウザ通知を許可しました。" : "通知は許可されていません。ブラウザ設定を確認してください。");
        })}>通知を許可する</Button>
        <Button variant="secondary" onClick={() => {
          const shown = showLocalNotification("Study OS", due[0]?.body || "端末内通知のテストです。");
          setMessage(shown ? "端末内通知を表示しました。" : "先にブラウザ通知を許可してください。");
        }}>今すぐ確認</Button>
      </div>
      <p className="mt-3 text-sm text-slate-500">
        判定中: 復習期限・希望時刻 {extras.notifications.reminderTime}。期限到来候補 {due.length}件。
      </p>
      {message ? <p className="mt-3 font-semibold leading-7 text-slate-600 dark:text-slate-300">{message}</p> : null}
    </Card>
  );
}
