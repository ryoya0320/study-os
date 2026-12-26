import { useCallback, useEffect, useMemo, useState } from "react";
import { Button, Card, ConnectionNotice, EmptyState } from "../common";
import {
  adminService,
  getConnectionState,
  supabaseSetupSteps,
  type AdminContext,
  type ConnectionState
} from "../../services";

type Row = Record<string, any>;
const inputClass =
  "mt-2 w-full rounded-xl border border-blue-200 bg-white px-3 py-2.5 text-slate-900 outline-none focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";

const menus = [
  ["dashboard", "総合ダッシュボード", "analytics.read"],
  ["users", "ユーザー管理", "users.read"],
  ["analytics", "学習データ分析", "analytics.read"],
  ["questions", "問題管理", "content.read"],
  ["materials", "教材管理", "content.read"],
  ["subjects", "科目管理", "subjects.write"],
  ["units", "単元管理", "units.write"],
  ["tutorRules", "無料家庭教師ルール", "tutor.read"],
  ["tutorUsage", "家庭教師実行集計・エラー", "tutor.read"],
  ["tutorLimits", "家庭教師制限", "tutor.limits"],
  ["notifications", "通知管理", "notifications.manage"],
  ["missions", "ミッション管理", "missions.manage"],
  ["ranking", "ランキング管理", "ranking.manage"],
  ["reports", "通報管理", "reports.read"],
  ["community", "コミュニティ管理", "community.read"],
  ["banners", "バナー管理", "announcements.manage"],
  ["theme", "テーマ管理", "theme.manage"],
  ["security", "セキュリティ管理", "security.manage"],
  ["logs", "操作履歴", "audit.read"],
  ["backup", "バックアップ・復元", "backup.manage"],
  ["system", "システム設定・メンテナンス", "system.settings.update"],
  ["roles", "管理者権限管理", "admin.roles.manage"]
] as const;
type MenuId = (typeof menus)[number][0];

function JsonBlock({ value }: { value: unknown }) {
  if (value === null || value === undefined) return <p className="text-slate-500">データはありません。</p>;
  return (
    <pre className="max-h-48 overflow-auto whitespace-pre-wrap break-words rounded-xl bg-slate-950 p-3 text-xs leading-5 text-slate-100">
      {JSON.stringify(value, null, 2)}
    </pre>
  );
}

function Rows({ rows, empty = "データはありません。" }: { rows: Row[]; empty?: string }) {
  if (!rows.length) return <p className="rounded-xl bg-blue-50 px-3 py-2 text-sm font-bold text-slate-500 dark:bg-slate-800">{empty}</p>;
  return (
    <div className="space-y-2">
      {rows.slice(0, 10).map((row, index) => (
        <details key={row.id ?? index} className="rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
          <summary className="cursor-pointer font-black">
            {row.title || row.name || row.display_name || row.username || row.code || row.action || row.id || `項目${index + 1}`}
            {row.status ? <span className="ml-2 text-sm text-slate-500">{row.status}</span> : null}
          </summary>
          <div className="mt-3"><JsonBlock value={row} /></div>
        </details>
      ))}
    </div>
  );
}

export function AdminGuardNotice() {
  const [connection, setConnection] = useState<ConnectionState | null>(null);
  const [context, setContext] = useState<AdminContext | null>(null);
  const [menu, setMenu] = useState<MenuId>("dashboard");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const [dashboard, setDashboard] = useState<Row | null>(null);
  const [content, setContent] = useState<Row | null>(null);
  const [tutor, setTutor] = useState<Row | null>(null);
  const [community, setCommunity] = useState<Row | null>(null);
  const [reports, setReports] = useState<Row[]>([]);
  const [logs, setLogs] = useState<Row[]>([]);
  const [errors, setErrors] = useState<Row[]>([]);
  const [backups, setBackups] = useState<Row[]>([]);
  const [roles, setRoles] = useState<Row[]>([]);
  const [users, setUsers] = useState<Row[]>([]);
  const [userQuery, setUserQuery] = useState("");
  const [selectedUser, setSelectedUser] = useState<Row | null>(null);
  const [reason, setReason] = useState("");
  const [form, setForm] = useState<Record<string, string>>({});
  
  const connected = connection?.status === "connected";
  const isAdmin = Boolean(context?.is_admin);
  const permissions = useMemo(() => new Set(context?.permissions ?? []), [context]);
  const can = useCallback((permission: string) => isAdmin && permissions.has(permission), [isAdmin, permissions]);
  const currentMenu = menus.find(([id]) => id === menu)!;
  const currentAllowed = can(currentMenu[2]);

  const load = useCallback(async () => {
    const nextConnection = await getConnectionState();
    setConnection(nextConnection);
    if (nextConnection.status !== "connected") return;
    const nextContext = await adminService.context();
    setContext(nextContext);
    if (!nextContext.is_admin) return;
    const has = (permission: string) => nextContext.permissions.includes(permission);
    const jobs: Array<Promise<void>> = [];
    if (has("analytics.read")) jobs.push(adminService.dashboard().then(setDashboard));
    if (has("content.read")) jobs.push(adminService.contentOverview().then(setContent));
    if (has("tutor.read")) jobs.push(adminService.tutorSummary().then(setTutor));
    if (has("community.read")) jobs.push(adminService.communityOverview().then(setCommunity));
    if (has("reports.read")) jobs.push(adminService.reports().then((rows) => setReports(rows as Row[])));
    if (has("audit.read")) jobs.push(adminService.logs().then((rows) => setLogs(rows as Row[])));
    if (has("system.errors.read")) jobs.push(adminService.systemErrors().then((rows) => setErrors(rows as Row[])));
    if (has("backup.manage")) jobs.push(adminService.backupJobs().then((rows) => setBackups(rows as Row[])));
    if (has("admin.roles.manage")) jobs.push(adminService.roles().then((rows) => setRoles(rows as Row[])));
    const results = await Promise.allSettled(jobs);
    const failed = results.find((result) => result.status === "rejected");
    if (failed?.status === "rejected") {
      setMessage(failed.reason instanceof Error ? failed.reason.message : "一部の管理データを読み込めませんでした。");
    }
  }, []);

  useEffect(() => {
    void load().catch((error) => setMessage(error instanceof Error ? error.message : "管理状態を確認できませんでした。"));
  }, [load]);

  const run = async (action: () => Promise<unknown>, success: string) => {
    if (!connected) {
      setMessage("接続待ちです。Supabase設定とログインが完了するまで管理操作は実行しません。");
      return;
    }
    if (!isAdmin) {
      setMessage("サーバー側で管理者ロールを確認できないため、読み取り専用です。フロント側では管理者になれません。");
      return;
    }
    setBusy(true);
    setMessage("");
    try {
      await action();
      setMessage(success);
      await load();
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "管理操作を実行できませんでした。");
    } finally {
      setBusy(false);
    }
  };

  const field = (key: string, label: string, placeholder = "") => (
    <label className="block">
      <span className="text-sm font-black">{label}</span>
      <input value={form[key] ?? ""} onChange={(e) => setForm({ ...form, [key]: e.target.value })} placeholder={placeholder} className={inputClass} />
    </label>
  );

  const selectField = (key: string, label: string, options: Array<[string, string]>, fallback = "") => (
    <label className="block">
      <span className="text-sm font-black">{label}</span>
      <select value={form[key] ?? fallback} onChange={(e) => setForm({ ...form, [key]: e.target.value })} className={inputClass}>
        {options.map(([value, text]) => <option key={value} value={value}>{text}</option>)}
      </select>
    </label>
  );

  const rowSelect = (key: string, label: string, rows: Row[]) => selectField(key, label, [
    ["", "選択してください"],
    ...rows.filter((row) => row.id).map((row) => [String(row.id), String(row.title || row.name || row.display_name || row.username || row.code || row.action || row.id)] as [string, string])
  ]);

  const fieldLabels: Record<string, string> = {
    code: "コード", name: "名前", title: "タイトル", body: "本文", subject_id: "科目",
    question_type: "問題形式", prompt: "問題文", answer_key: "正解", status: "状態",
    source_type: "教材の種類", rights_status: "権利確認", is_published: "公開",
    template_type: "テンプレート種類", definition: "内容", announcement_type: "お知らせ種類",
    period_type: "期間", criteria: "条件", reward_xp: "報酬XP"
  };
  const selectOptions: Record<string, Array<[string, string]>> = {
    question_type: [["multiple_choice","四択"],["short_answer","一問一答"],["true_false","正誤"],["fill_blank","穴埋め"],["ordering","並べ替え"],["descriptive","記述"]],
    status: [["draft","下書き"],["published","公開"],["archived","保管"]],
    source_type: [["original","自作"],["licensed","許諾済み"],["public_domain","パブリックドメイン"]],
    rights_status: [["pending","確認中"],["approved","確認済み"],["rejected","使用不可"]],
    template_type: [["hint","ヒント"],["explanation","解説"],["plan","学習計画"],["summary","要約"]],
    announcement_type: [["notice","お知らせ"],["banner","バナー"],["maintenance","メンテナンス"]],
    period_type: [["daily","毎日"],["weekly","毎週"],["monthly","毎月"]]
  };

  const genericCrud = (table: string, permission: string, example: string, rows: Row[] = []) => {
    const template = JSON.parse(example) as Record<string, unknown>;
    const keyOf = (key: string) => `crud_${table}_${key}`;
    const build = () => {
      const out: Record<string, unknown> = {};
      for (const [key, sample] of Object.entries(template)) {
        const raw = form[keyOf(key)] ?? (typeof sample === "object" ? JSON.stringify(sample) : String(sample ?? ""));
        if (typeof sample === "boolean") out[key] = raw === "true";
        else if (typeof sample === "number") out[key] = Number(raw || 0);
        else if (typeof sample === "object") { try { out[key] = JSON.parse(raw || "{}"); } catch { out[key] = { text: raw }; } }
        else out[key] = raw;
      }
      return out;
    };
    const chooseRow = (id: string) => {
      const row = rows.find((item) => String(item.id) === id);
      const next: Record<string, string> = { ...form, rowId: id };
      if (row) for (const key of Object.keys(template)) {
        const value = row[key];
        next[keyOf(key)] = typeof value === "object" && value !== null ? JSON.stringify(value) : String(value ?? "");
      }
      setForm(next);
    };
    return (
      <details className="mt-4 rounded-2xl bg-slate-50 p-3 dark:bg-slate-800">
        <summary className="cursor-pointer font-black">作成・編集・削除</summary>
        <div className="mt-3 grid gap-3">
          <label className="block"><span className="text-sm font-black">編集・削除する項目</span>
            <select value={form.rowId ?? ""} onChange={(e) => chooseRow(e.target.value)} className={inputClass}>
              <option value="">新規作成</option>
              {rows.filter((row) => row.id).map((row) => (
                <option key={row.id} value={String(row.id)}>{String(row.title || row.name || row.code || row.id)}</option>
              ))}
            </select></label>
          {Object.entries(template).map(([key, sample]) => {
            const label = fieldLabels[key] ?? key;
            if (key === "subject_id") return (
              <div key={key}>{selectField(keyOf(key), label, [["", "選択してください"], ...((content?.subjects ?? []) as Row[]).map((row) => [String(row.id), String(row.name || row.code)] as [string, string])])}</div>
            );
            if (typeof sample === "boolean") return <div key={key}>{selectField(keyOf(key), label, [["true","する"],["false","しない"]], String(sample))}</div>;
            if (selectOptions[key]) return <div key={key}>{selectField(keyOf(key), label, selectOptions[key], String(sample))}</div>;
            return (
              <label key={key} className="block"><span className="text-sm font-black">{label}</span>
                <input type={typeof sample === "number" ? "number" : "text"}
                  value={form[keyOf(key)] ?? (typeof sample === "object" ? "" : String(sample ?? ""))}
                  onChange={(e) => setForm({ ...form, [keyOf(key)]: e.target.value })}
                  placeholder={typeof sample === "object" ? "内容を入力" : ""}
                  className={inputClass} /></label>
            );
          })}
          <div className="flex flex-wrap gap-2">
            <Button disabled={busy || !can(permission)} onClick={() => void run(() => adminService.insertTable(table, build()), "作成しました。")}>作成</Button>
            <Button variant="secondary" disabled={busy || !can(permission) || !form.rowId} onClick={() => void run(() => adminService.updateTable(table, form.rowId ?? "", build()), "更新しました。")}>更新</Button>
            <Button variant="danger" disabled={busy || !can(permission) || !form.rowId} onClick={() => void run(() => adminService.deleteTable(table, form.rowId ?? ""), "削除しました。")}>削除</Button>
          </div>
        </div>
      </details>
    );
  };

  const panel = () => {
    if (!currentAllowed) {
      return (
        <EmptyState
          title="権限接続待ち・読み取り専用"
          description={`「${currentMenu[1]}」にはサーバー側権限 ${currentMenu[2]} が必要です。未接続・権限なしではデータ表示も操作も行いません。`}
        />
      );
    }
    switch (menu) {
      case "dashboard":
      case "analytics":
        return <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {Object.entries(dashboard ?? {}).map(([key, value]) => (
            <div key={key} className="rounded-3xl bg-blue-50 p-4 dark:bg-slate-800">
              <p className="text-sm font-black text-slate-500">{key}</p>
              {typeof value === "object" ? <div className="mt-2"><JsonBlock value={value} /></div> : <p className="mt-1 text-2xl font-black">{String(value ?? "—")}</p>}
            </div>
          ))}
        </div>;
      case "users":
        return <div>
          <div className="flex flex-col gap-2 sm:flex-row">
            <input value={userQuery} onChange={(e) => setUserQuery(e.target.value)} placeholder="ユーザー名・表示名・ID" className={inputClass} />
            <Button disabled={busy} onClick={() => void run(async () => setUsers(await adminService.searchUsers(userQuery) as Row[]), "ユーザーを検索しました。")}>検索</Button>
          </div>
          <div className="mt-4 space-y-2">
            {users.map((user) => (
              <div key={user.id} className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                <span><strong>{user.display_name || user.username || "学習者"}</strong><span className="block text-sm text-slate-500">@{user.username}・{user.status}</span></span>
                <Button variant="secondary" disabled={busy} onClick={() => void run(async () => setSelectedUser(await adminService.userDetail(user.id)), "ユーザー詳細を読み込みました。")}>詳細</Button>
              </div>
            ))}
          </div>
          {selectedUser ? <div className="mt-5">
            <details><summary className="cursor-pointer font-black">詳細データ</summary><div className="mt-2"><JsonBlock value={selectedUser} /></div></details>
            <label className="mt-3 block"><span className="text-sm font-black">操作理由</span>
              <input value={reason} onChange={(e) => setReason(e.target.value)} className={inputClass} /></label>
            <div className="mt-3 flex flex-wrap gap-2">
              <Button variant="secondary" disabled={busy || !can("users.suspend")} onClick={() => void run(() => adminService.setUserStatus(selectedUser.profile.id, "suspended", reason), "アカウントを停止しました。")}>停止</Button>
              <Button variant="secondary" disabled={busy || !can("users.suspend")} onClick={() => void run(() => adminService.setUserStatus(selectedUser.profile.id, "active", reason), "アカウントを再開しました。")}>再開</Button>
              <Button variant="danger" disabled={busy || !can("users.delete")} onClick={() => void run(() => adminService.requestUserDeletion(selectedUser.profile.id, reason), "削除申請を作成しました。実削除は特権Edge Functionで実行します。")}>削除申請</Button>
            </div>
          </div> : null}
        </div>;
      case "questions":
        return <div><Rows rows={content?.questions ?? []} />
          <div className="mt-4">{rowSelect("questionId", "公開する問題", content?.questions ?? [])}</div>
          <Button className="mt-3" disabled={busy || !can("questions.publish")} onClick={() => void run(() => adminService.publishQuestion(form.questionId ?? ""), "問題を公開しました。")}>権利確認済みとして公開</Button>
          {genericCrud("questions", "content.write", '{"subject_id":"...","question_type":"multiple_choice","prompt":{"text":"..."},"answer_key":{"choice_key":"a"},"status":"draft"}', content?.questions ?? [])}
        </div>;
      case "materials":
        return <div><h3 className="font-black">教材出典・権利</h3><Rows rows={content?.sources ?? []} />
          <h3 className="mt-6 font-black">問題セット</h3><Rows rows={content?.question_sets ?? []} />
          {genericCrud("content_sources", "content.write", '{"name":"自作教材","source_type":"original","rights_status":"approved"}', content?.sources ?? [])}
        </div>;
      case "subjects":
        return <div><Rows rows={content?.subjects ?? []} />{genericCrud("subjects", "subjects.write", '{"code":"math","name":"数学","is_published":true}', content?.subjects ?? [])}</div>;
      case "units":
        return <div><Rows rows={content?.units ?? []} />{genericCrud("units", "units.write", '{"subject_id":"...","code":"factorization","name":"因数分解","is_published":true}', content?.units ?? [])}</div>;
      case "tutorRules":
        return <div>
          <p className="mb-4 rounded-2xl bg-emerald-50 p-4 font-semibold leading-7 text-emerald-900 dark:bg-emerald-950/30 dark:text-emerald-100">
            外部AIプロバイダー・モデル・課金設定はありません。端末内ルール、テンプレート、採点基準だけを管理します。
          </p>
          <Rows rows={tutor?.templates ?? content?.tutor_templates ?? []} />
          {genericCrud("tutor_templates", "tutor_templates.write", '{"code":"hint_math","template_type":"hint","definition":{"steps":[]},"status":"draft"}', tutor?.templates ?? content?.tutor_templates ?? [])}
        </div>;
      case "tutorUsage":
        return <div><h3 className="font-black">実行集計（料金・トークンなし）</h3><JsonBlock value={tutor?.executions ?? []} />
          <h3 className="mt-6 font-black">評価・エラー候補</h3><Rows rows={tutor?.feedback ?? []} /></div>;
      case "tutorLimits":
        return <div><p className="leading-7 text-slate-600 dark:text-slate-300">端末内処理の回数・履歴同期・テンプレート利用上限を設定します。外部AI利用量ではありません。</p>
          <JsonBlock value={tutor?.limits ?? {}} />
          <div className="mt-4 grid gap-3 sm:grid-cols-3">
            {field("dailyLimit", "1日の実行上限", "200")}{field("historyLimit", "履歴保持件数", "100")}{field("templateLimit", "生成問題上限", "50")}
          </div>
          <Button className="mt-4" disabled={busy} onClick={() => void run(() => adminService.setSetting("tutor.limits", {
            daily_executions: Number(form.dailyLimit || 200),
            history_items: Number(form.historyLimit || 100),
            generated_questions: Number(form.templateLimit || 50),
            external_ai: false
          }, false, "無料家庭教師の制限を更新"), "家庭教師制限を保存しました。")}>保存</Button>
        </div>;
      case "notifications":
        return <div>{field("noticeTitle", "通知タイトル")}{field("noticeBody", "通知本文")}
          <Button className="mt-4" disabled={busy} onClick={() => void run(() => adminService.sendNotification(form.noticeTitle ?? "", form.noticeBody ?? ""), "通知を作成しました。プッシュ配信は別途接続待ちです。")}>アプリ内通知を送る</Button>
          <h3 className="mt-6 font-black">お知らせ</h3><Rows rows={content?.announcements ?? []} />
          {genericCrud("announcements", "announcements.manage", '{"title":"お知らせ","body":"本文","announcement_type":"notice","is_published":false}', content?.announcements ?? [])}
        </div>;
      case "missions":
        return <div><Rows rows={content?.missions ?? []} />{genericCrud("missions", "missions.manage", '{"code":"daily_10","title":"今日10問","period_type":"daily","criteria":{"solved":10},"reward_xp":20,"is_published":true}', content?.missions ?? [])}</div>;
      case "ranking":
        return <div><JsonBlock value={{ opt_in_users: community?.ranking_opt_in_users ?? null, policy: "任意参加のみ・初期OFF" }} />
          <div className="mt-4 grid gap-3 sm:grid-cols-2">{selectField("rankingEnabled", "ランキング", [["true","有効"],["false","無効"]], "true")}{field("rankingLimit", "表示上限", "50")}</div>
          <Button className="mt-4" disabled={busy} onClick={() => void run(() => adminService.setSetting("ranking", {
            enabled: form.rankingEnabled !== "false", opt_in_only: true, limit: Number(form.rankingLimit || 50)
          }, true, "ランキング設定を更新"), "ランキング設定を保存しました。")}>保存</Button></div>;
      case "reports":
        return <div><Rows rows={reports} />
          <div className="mt-4 grid gap-3 sm:grid-cols-2">{rowSelect("reportId", "対象の通報", reports)}{field("resolution", "対応内容")}</div>
          <div className="mt-3 flex flex-wrap gap-2">
            {(["reviewing", "resolved", "dismissed"] as const).map((status) => (
              <Button key={status} variant="secondary" disabled={busy || !can("reports.resolve")} onClick={() => void run(() => adminService.resolveReport(form.reportId ?? "", status, form.resolution ?? ""), "通報状態を更新しました。")}>{{ reviewing: "確認中", resolved: "対応済み", dismissed: "却下" }[status]}</Button>
            ))}
          </div></div>;
      case "community":
        return <div><JsonBlock value={community ?? {}} />
          <div className="mt-4 grid gap-3 sm:grid-cols-3">
            {selectField("moderateType", "対象種類", [["group_post","グループ投稿"],["group","グループ"],["profile","ユーザー"]], "group_post")}{field("moderateId", "対象ID")}{field("moderateReason", "理由")}
          </div>
          <div className="mt-3 flex gap-2">
            <Button variant="danger" disabled={busy || !can("community.moderate")} onClick={() => void run(() => adminService.moderateContent(form.moderateType ?? "", form.moderateId ?? "", "hide", form.moderateReason ?? ""), "非表示にしました。")}>非表示・停止</Button>
            <Button variant="secondary" disabled={busy || !can("community.moderate")} onClick={() => void run(() => adminService.moderateContent(form.moderateType ?? "", form.moderateId ?? "", "restore", form.moderateReason ?? ""), "復元しました。")}>復元</Button>
          </div></div>;
      case "banners":
        return <div><Rows rows={(content?.announcements ?? []).filter((row: Row) => row.announcement_type === "banner")} />
          {genericCrud("announcements", "announcements.manage", '{"title":"バナー","body":"本文","announcement_type":"banner","is_published":false}', content?.announcements ?? [])}</div>;
      case "theme":
        return <div><div className="grid gap-3 sm:grid-cols-3">
            {field("themeColor", "ブランド色", "#2563eb")}{selectField("themeMode", "初期モード", [["system","端末に合わせる"],["light","ライト"],["dark","ダーク"]], "system")}{selectField("themeRadius", "角丸", [["rounded","丸い"],["soft","少し丸い"],["square","四角"]], "rounded")}
          </div>
          <Button className="mt-4" disabled={busy} onClick={() => void run(() => adminService.setSetting("theme", {
            brand_color: form.themeColor || "#2563eb", default_mode: form.themeMode || "system", radius: form.themeRadius || "rounded"
          }, true, "テーマ設定を更新"), "テーマ設定を保存しました。")}>保存</Button></div>;
      case "security":
        return <div><p className="leading-7 text-slate-600 dark:text-slate-300">RLS、招待制、友達限定メッセージ、通報・ブロック、レート制限を前提にします。秘密鍵はフロントへ置きません。</p>
          <div className="mt-4 grid gap-3 sm:grid-cols-3">
            {field("friendLimit", "友達申請/日", "20")}{field("postLimit", "投稿/時", "30")}{field("messageLimit", "メッセージ/時", "60")}
          </div>
          <Button className="mt-4" disabled={busy} onClick={() => void run(() => adminService.setSetting("security.policy", {
            community_visibility: "private", join_policy: "invite_only", messages: "friends_only",
            friend_requests_per_day: Number(form.friendLimit || 20),
            posts_per_hour: Number(form.postLimit || 30),
            messages_per_hour: Number(form.messageLimit || 60)
          }, false, "セキュリティ設定を更新"), "セキュリティ設定を保存しました。")}>保存</Button>
          <h3 className="mt-6 font-black">システムエラー</h3><Rows rows={errors} /></div>;
      case "logs":
        return <Rows rows={logs} />;
      case "backup":
        return <div><Rows rows={backups} />
          <div className="mt-4">{field("backupNote", "メモ")}</div>
          <div className="mt-3 flex gap-2">
            <Button disabled={busy} onClick={() => void run(() => adminService.createBackupJob("backup", form.backupNote ?? ""), "バックアップジョブを作成しました。実行は特権処理待ちです。")}>バックアップ申請</Button>
            <Button variant="secondary" disabled={busy} onClick={() => void run(() => adminService.createBackupJob("restore", form.backupNote ?? ""), "復元ジョブを作成しました。実行前に検証が必要です。")}>復元申請</Button>
          </div></div>;
      case "system":
        return <div><h3 className="font-black">設定</h3><Rows rows={content?.settings ?? []} />
          <div className="mt-4 grid gap-3 sm:grid-cols-2">{selectField("maintenanceEnabled", "メンテナンス", [["false","OFF"],["true","ON"]], "false")}{field("maintenanceMessage", "表示メッセージ")}</div>
          <Button className="mt-3" disabled={busy} onClick={() => void run(() => adminService.setSetting("maintenance", {
            enabled: form.maintenanceEnabled === "true", message: form.maintenanceMessage || ""
          }, true, "メンテナンス設定を更新"), "メンテナンス表示を保存しました。")}>メンテナンス保存</Button>
          <h3 className="mt-6 font-black">システムエラー管理</h3><Rows rows={errors} />
          <div className="mt-3">{rowSelect("errorId", "対象のエラー", errors)}</div>
          <div className="mt-3 flex gap-2">
            {(["reviewing", "resolved", "ignored"] as const).map((status) => (
              <Button key={status} variant="secondary" disabled={busy || !can("system.errors.read")} onClick={() => void run(() => adminService.resolveSystemError(form.errorId ?? "", status), "エラー状態を更新しました。")}>{{ reviewing: "確認中", resolved: "修正済み", ignored: "無視" }[status]}</Button>
            ))}
          </div></div>;
      case "roles":
        return <div>
          <div className="space-y-2">
            {roles.map((row, index) => (
              <div key={row.id ?? index} className="flex items-center justify-between gap-2 rounded-xl bg-blue-50 px-3 py-2 dark:bg-slate-800">
                <span className="min-w-0 truncate font-black">{row.display_name || row.username || "管理者"}</span>
                <span className="shrink-0 rounded-full bg-white px-2 py-1 text-xs font-black dark:bg-slate-900">{{ super_admin: "スーパー管理者", admin: "一般管理者", content_admin: "教材管理者", support_admin: "サポート管理者", viewer_admin: "閲覧管理者" }[row.role as string] ?? row.role}</span>
              </div>
            ))}
            {!roles.length ? <p className="text-sm text-slate-500">管理者はまだいません。</p> : null}
          </div>
          <div className="mt-4 flex gap-2">
            <input value={userQuery} onChange={(e) => setUserQuery(e.target.value)} placeholder="ユーザー名で検索" className={inputClass} />
            <Button disabled={busy} onClick={() => void run(async () => setUsers(await adminService.searchUsers(userQuery) as Row[]), "ユーザーを検索しました。")}>検索</Button>
          </div>
          <div className="mt-3 grid gap-3 sm:grid-cols-2">
            {selectField("roleUserId", "対象ユーザー", [["", "選択してください"], ...users.map((user) => [String(user.id), `${user.display_name || user.username || "学習者"}（@${user.username}）`] as [string, string])])}
            {selectField("roleName", "ロール", [["viewer_admin","閲覧管理者"],["support_admin","サポート管理者"],["content_admin","教材管理者"],["admin","一般管理者"],["super_admin","スーパー管理者"]], "viewer_admin")}
          </div>
          <p className="mt-3 text-sm font-black">追加権限（必要なものだけ）</p>
          <div className="mt-2 flex flex-wrap gap-2">
            {[["users.read","ユーザー閲覧"],["content.write","教材編集"],["reports.resolve","通報対応"],["community.moderate","コミュニティ管理"],["notifications.manage","通知"],["audit.read","操作履歴"]].map(([value, label]) => {
              const selected = (form.rolePermissions ?? "").split(",").filter(Boolean).includes(value);
              return <button key={value} type="button" aria-pressed={selected} onClick={() => {
                const next = new Set((form.rolePermissions ?? "").split(",").filter(Boolean));
                if (selected) next.delete(value); else next.add(value);
                setForm({ ...form, rolePermissions: [...next].join(",") });
              }} className={`rounded-full px-3 py-2 text-sm font-black ${selected ? "bg-brand-600 text-white" : "bg-blue-50 text-brand-700 dark:bg-slate-800 dark:text-blue-200"}`}>{label}</button>;
            })}
          </div>
          <div className="mt-3">{field("roleReason", "理由（任意）")}</div>
          <div className="mt-3 flex gap-2">
            <Button disabled={busy || !form.roleUserId} onClick={() => void run(() => adminService.grantRole(
              form.roleUserId ?? "", form.roleName ?? "viewer_admin",
              (form.rolePermissions ?? "").split(",").map((value) => value.trim()).filter(Boolean),
              form.roleReason ?? ""
            ), "管理者ロールを付与しました。")}>付与・更新</Button>
            <Button variant="danger" disabled={busy || !form.roleUserId} onClick={() => void run(() => adminService.revokeRole(
              form.roleUserId ?? "", form.roleName ?? "viewer_admin", form.roleReason ?? ""
            ), "管理者ロールを取り消しました。")}>取消</Button>
          </div></div>;
      default:
        return null;
    }
  };

  return (
    <div className="space-y-4">
      {!connected || !isAdmin ? (
        <ConnectionNotice
          title={!connected ? "管理者権限は接続待ちです" : "管理者ロールがありません"}
          description={
            !connected
              ? `${connection?.message ?? "接続状態を確認しています。"} 22メニューは表示しますが、データ表示・操作は行いません。`
              : "ログイン済みですが、サーバー側のadmin_rolesに有効なロールがありません。フロント側の操作で管理者になる仕組みはありません。"
          }
          steps={[
            ...supabaseSetupSteps,
            "supabase/migrationsを順番に適用する",
            "最初のスーパー管理者はDB管理者がadmin_rolesへ安全に登録する",
            "一般ユーザー・各管理ロールでRLSとRPC権限を検証する",
            "管理操作がadmin_logsへ残ることを確認する"
          ]}
          buttonLabel="安全に接続する手順を見る"
        />
      ) : (
        <Card className="border-emerald-200 bg-emerald-50 dark:border-emerald-900 dark:bg-emerald-950/30">
          <p className="font-black text-emerald-900 dark:text-emerald-100">サーバー側で管理者ロールを確認済み</p>
          <p className="mt-1 text-emerald-800 dark:text-emerald-200">ロール: {context?.roles.join(", ")}／権限ごとにメニューを開きます。重要操作は監査ログへ記録されます。</p>
        </Card>
      )}

      {message ? <p className="rounded-3xl bg-blue-50 p-5 font-semibold leading-7 text-slate-700 dark:bg-slate-900 dark:text-slate-200">{message}</p> : null}

      <nav className="-mx-1 flex gap-2 overflow-x-auto px-1 pb-1" aria-label="管理メニュー">
        {menus.map(([id, label, permission]) => (
          <button key={id} type="button" onClick={() => setMenu(id)} aria-current={menu === id ? "page" : undefined}
            className={`shrink-0 rounded-full px-3 py-2 text-sm font-black ${menu === id ? "bg-brand-600 text-white" : "bg-white text-slate-600 shadow-card dark:bg-slate-900 dark:text-slate-300"}`}>
            {label}{can(permission) ? "" : " ・"}
          </button>
        ))}
      </nav>

        <Card className="!p-4">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <h2 className="text-xl font-black">{currentMenu[1]}</h2>
              <p className="mt-1 text-sm text-slate-500">必要権限: {currentMenu[2]}</p>
            </div>
            <span className={`rounded-full px-3 py-1 text-xs font-black ${currentAllowed ? "bg-emerald-100 text-emerald-800 dark:bg-emerald-950 dark:text-emerald-200" : "bg-amber-100 text-amber-800 dark:bg-amber-950 dark:text-amber-200"}`}>
              {currentAllowed ? "サーバー権限あり" : "読み取り専用"}
            </span>
          </div>
          <div className="mt-4">{panel()}</div>
        </Card>
    </div>
  );
}
