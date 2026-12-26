import { getCurrentAuthUser, type AuthUserSummary } from "./auth";
import { getSupabaseClient, isSupabaseConfigured } from "./supabase";

export type ConnectionState =
  | { status: "unconfigured"; user: null; message: string }
  | { status: "signed-out"; user: null; message: string }
  | { status: "connected"; user: AuthUserSummary; message: string };

export interface PrivacySettings {
  profile_visibility: "private" | "friends" | "group";
  ranking_opt_in: boolean;
  share_study_summary: boolean;
  tutor_history_sync: boolean;
  notification_preferences: Record<string, unknown>;
}

export interface CommunityState {
  profile: Record<string, unknown> | null;
  privacy: PrivacySettings;
  friendships: Array<Record<string, unknown>>;
  blocks: Array<Record<string, unknown>>;
  groups: Array<Record<string, unknown>>;
  notifications: Array<Record<string, unknown>>;
  announcements: Array<Record<string, unknown>>;
  rooms: Array<Record<string, unknown>>;
  shares: Array<Record<string, unknown>>;
}

export interface AdminContext {
  is_admin: boolean;
  roles: string[];
  permissions: string[];
}

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const recentActions = new Map<string, number[]>();

export function validateUuid(value: string, label = "ID"): string {
  const trimmed = value.trim();
  if (!UUID_RE.test(trimmed)) throw new Error(`${label}の形式を確認してください。`);
  return trimmed;
}

export function validateText(value: string, label: string, max: number, required = true): string {
  const trimmed = value.trim();
  if (required && !trimmed) throw new Error(`${label}を入力してください。`);
  if (trimmed.length > max) throw new Error(`${label}は${max}文字以内にしてください。`);
  return trimmed;
}

export function containsPersonalInfo(value: string): boolean {
  return /(?:\b\d{2,4}[- ]?\d{2,4}[- ]?\d{3,4}\b|[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}|(?:住所|電話|LINE\s*ID|学校名|クラス|学年と組)\s*[:：])/i.test(value);
}

export function assertSafeCommunityText(value: string, label: string, max: number): string {
  const text = validateText(value, label, max);
  if (containsPersonalInfo(text)) {
    throw new Error("電話番号、メールアドレス、住所などの個人情報は投稿できません。内容を見直してください。");
  }
  return text;
}

/** Client-side burst guard only. Server RPCs also enforce their own limits. */
export function assertClientRateLimit(action: string, limit = 8, windowMs = 60_000): void {
  const now = Date.now();
  const kept = (recentActions.get(action) ?? []).filter((at) => now - at < windowMs);
  if (kept.length >= limit) {
    throw new Error("短時間に操作が多すぎます。少し待ってからもう一度試してください。");
  }
  kept.push(now);
  recentActions.set(action, kept);
}

export function toFriendlyError(error: unknown): Error {
  const raw = error instanceof Error ? error.message : String(error ?? "");
  if (/RATE_LIMITED|rate limit|too many/i.test(raw)) return new Error("操作回数の上限に達しました。少し待ってから試してください。");
  if (/FORBIDDEN|permission denied|row-level security|42501/i.test(raw)) return new Error("この操作を行う権限がありません。ログイン状態と公開範囲を確認してください。");
  if (/NOT_FOUND|P0002/i.test(raw)) return new Error("対象が見つからないか、期限が切れています。");
  if (/VALIDATION_ERROR|22023|check constraint/i.test(raw)) return new Error("入力内容を確認してください。");
  if (/CONFLICT|duplicate|unique/i.test(raw)) return new Error("すでに登録されているか、現在の状態では実行できません。");
  if (/Failed to fetch|network/i.test(raw)) return new Error("接続できませんでした。通信状態とSupabase設定を確認してください。");
  return new Error(raw || "処理できませんでした。");
}

export async function getConnectionState(): Promise<ConnectionState> {
  if (!isSupabaseConfigured) {
    return {
      status: "unconfigured",
      user: null,
      message: "Supabase環境変数が未設定のため接続待ちです。ゲスト学習はそのまま使えます。"
    };
  }
  const user = await getCurrentAuthUser();
  if (!user) {
    return {
      status: "signed-out",
      user: null,
      message: "Supabase設定はあります。コミュニティや管理機能を使うにはログインが必要です。"
    };
  }
  return { status: "connected", user, message: "ログイン済みです。サーバー側のRLS・権限検証を通して接続します。" };
}

async function requireConnectedClient() {
  if (!isSupabaseConfigured) {
    throw new Error("接続待ちです。VITE_SUPABASE_URLとVITE_SUPABASE_ANON_KEYを設定し、マイグレーションを適用してください。");
  }
  const user = await getCurrentAuthUser();
  if (!user) throw new Error("ログインが必要です。マイページからログインしてください。");
  const client = getSupabaseClient();
  if (!client) throw new Error("Supabaseクライアントを初期化できませんでした。");
  return { client, user };
}

async function rpc<T>(name: string, args?: Record<string, unknown>, rateAction?: string): Promise<T> {
  if (rateAction) assertClientRateLimit(rateAction);
  const { client } = await requireConnectedClient();
  const { data, error } = await client.rpc(name, args);
  if (error) throw toFriendlyError(error);
  return data as T;
}

async function tableSelect<T>(table: string, build: (query: any) => any): Promise<T[]> {
  const { client } = await requireConnectedClient();
  const { data, error } = await build(client.from(table).select("*"));
  if (error) throw toFriendlyError(error);
  return (data ?? []) as T[];
}

async function tableWrite<T>(table: string, operation: "insert" | "update" | "delete", payload?: Record<string, unknown>, id?: string): Promise<T> {
  assertClientRateLimit(`admin:${table}:${operation}`, 20);
  const { client } = await requireConnectedClient();
  let query: any = client.from(table);
  if (operation === "insert") query = query.insert(payload);
  if (operation === "update") query = query.update(payload).eq("id", validateUuid(id ?? ""));
  if (operation === "delete") query = query.delete().eq("id", validateUuid(id ?? ""));
  const { data, error } = await query.select("*").single();
  if (error) throw toFriendlyError(error);
  return data as T;
}

export const communityService = {
  state: () => rpc<CommunityState>("get_community_state"),
  searchProfile: (username: string) =>
    rpc<Array<Record<string, unknown>>>("search_profile_by_username", {
      p_username: validateText(username.replace(/^@/, ""), "ユーザー名", 32)
    }, "community:search"),
  requestFriend: (targetUserId: string) =>
    rpc("request_friendship", { p_target_user_id: validateUuid(targetUserId, "相手のID") }, "community:friend"),
  respondFriend: (friendshipId: string, action: "accept" | "reject" | "cancel") =>
    rpc("respond_friendship", { p_friendship_id: validateUuid(friendshipId), p_action: action }, "community:friend"),
  deleteFriend: (friendshipId: string) =>
    rpc("delete_friendship", { p_friendship_id: validateUuid(friendshipId) }, "community:friend"),
  block: (targetUserId: string, reason = "") =>
    rpc("block_user", { p_target_user_id: validateUuid(targetUserId, "相手のID"), p_reason: reason.trim() || null }, "community:block"),
  unblock: (targetUserId: string) =>
    rpc("unblock_user", { p_target_user_id: validateUuid(targetUserId, "相手のID") }, "community:block"),
  createGroup: (name: string, description = "") =>
    rpc("create_group", {
      p_name: assertSafeCommunityText(name, "グループ名", 100),
      p_description: description.trim() ? assertSafeCommunityText(description, "説明", 2000) : null
    }, "community:group"),
  createInvite: (groupId: string, maxUses = 1, expiresDays = 7) =>
    rpc<{ invite_code: string; expires_at: string; max_uses: number }>("create_group_invite", {
      p_group_id: validateUuid(groupId),
      p_expires_at: new Date(Date.now() + Math.min(30, Math.max(1, expiresDays)) * 86400000).toISOString(),
      p_max_uses: Math.min(100, Math.max(1, Math.floor(maxUses)))
    }, "community:invite"),
  joinGroup: (inviteCode: string) =>
    rpc("join_group_with_invite", { p_invite_code: validateText(inviteCode, "招待コード", 200) }, "community:invite"),
  leaveGroup: (groupId: string) =>
    rpc("leave_group", { p_group_id: validateUuid(groupId) }, "community:group"),
  groupDetail: (groupId: string) =>
    rpc<Record<string, any>>("get_group_detail", { p_group_id: validateUuid(groupId) }),
  createPost: (groupId: string, postType: "study_report" | "encouragement" | "announcement" | "question", body: string) =>
    rpc("create_group_post", {
      p_group_id: validateUuid(groupId),
      p_post_type: postType,
      p_body: assertSafeCommunityText(body, "投稿", 4000)
    }, "community:post"),
  createComment: (postId: string, body: string) =>
    rpc("create_post_comment", {
      p_post_id: validateUuid(postId),
      p_body: assertSafeCommunityText(body, "コメント・応援", 2000)
    }, "community:comment"),
  updatePrivacy: (settings: PrivacySettings) =>
    rpc("update_privacy_settings", {
      p_profile_visibility: settings.profile_visibility,
      p_ranking_opt_in: settings.ranking_opt_in,
      p_share_study_summary: settings.share_study_summary,
      p_tutor_history_sync: settings.tutor_history_sync,
      p_notification_preferences: settings.notification_preferences
    }, "community:privacy"),
  ranking: (limit = 50) => rpc<{ items: Array<Record<string, unknown>> }>("get_ranking", {
    p_period: "all_time", p_scope: "global", p_limit: Math.min(100, Math.max(1, limit))
  }),
  createGoal: (groupId: string, title: string, target: number, unit: string) =>
    rpc("create_group_goal", {
      p_group_id: validateUuid(groupId),
      p_title: assertSafeCommunityText(title, "目標", 200),
      p_target_value: Math.max(1, target),
      p_unit: validateText(unit, "単位", 30)
    }, "community:goal"),
  updateGoalProgress: (goalId: string, current: number) =>
    rpc("update_group_goal_progress", { p_goal_id: validateUuid(goalId), p_current_value: Math.max(0, current) }, "community:goal"),
  createChallenge: (groupId: string, title: string, metric: string, target: number, days: number) =>
    rpc("create_group_challenge", {
      p_group_id: validateUuid(groupId),
      p_title: assertSafeCommunityText(title, "チャレンジ名", 200),
      p_metric: validateText(metric, "指標", 50),
      p_target_value: Math.max(1, target),
      p_ends_at: new Date(Date.now() + Math.min(90, Math.max(1, days)) * 86400000).toISOString()
    }, "community:challenge"),
  joinChallenge: (challengeId: string) =>
    rpc("join_group_challenge", { p_challenge_id: validateUuid(challengeId) }, "community:challenge"),
  updateChallengeProgress: (challengeId: string, progress: number) =>
    rpc("update_group_challenge_progress", { p_challenge_id: validateUuid(challengeId), p_progress: Math.max(0, progress) }, "community:challenge"),
  createRoom: (title: string, groupId = "", focusMinutes = 25) =>
    rpc("create_study_room", {
      p_title: assertSafeCommunityText(title, "ルーム名", 100),
      p_group_id: groupId ? validateUuid(groupId) : null,
      p_focus_minutes: Math.min(180, Math.max(5, Math.floor(focusMinutes)))
    }, "community:room"),
  joinRoom: (roomId: string) => rpc("join_study_room", { p_room_id: validateUuid(roomId) }, "community:room"),
  leaveRoom: (roomId: string) => rpc("leave_study_room", { p_room_id: validateUuid(roomId) }, "community:room"),
  sendMessage: (recipientId: string, body: string) =>
    rpc("send_direct_message", {
      p_recipient_id: validateUuid(recipientId, "相手のID"),
      p_body: assertSafeCommunityText(body, "メッセージ", 2000)
    }, "community:message"),
  messages: (otherUserId: string) =>
    rpc<Array<Record<string, unknown>>>("list_direct_messages", { p_other_user_id: validateUuid(otherUserId, "相手のID") }),
  report: (targetType: string, targetId: string, reasonCode: string, detail = "") =>
    rpc("report_content", {
      p_target_type: validateText(targetType, "通報対象", 50),
      p_target_id: validateUuid(targetId),
      p_reason_code: validateText(reasonCode, "通報理由", 80),
      p_detail: detail.trim() ? validateText(detail, "詳細", 4000) : null
    }, "community:report"),
  markNotificationRead: (notificationId = "") =>
    rpc("mark_notifications_read", { p_notification_id: notificationId ? validateUuid(notificationId) : null }, "community:notification"),
  shareQuestionSet: (input: {
    questionSetId: string;
    visibility: "private" | "shared" | "public";
    recipientUserId?: string;
    recipientGroupId?: string;
    invite?: boolean;
  }) => rpc("share_question_set", {
    p_question_set_id: validateUuid(input.questionSetId),
    p_visibility: input.visibility,
    p_recipient_user_id: input.recipientUserId ? validateUuid(input.recipientUserId) : null,
    p_recipient_group_id: input.recipientGroupId ? validateUuid(input.recipientGroupId) : null,
    p_create_invite: Boolean(input.invite)
  }, "community:share"),
  acceptQuestionSetShare: (inviteCode: string) =>
    rpc("accept_question_set_share", { p_invite_code: validateText(inviteCode, "共有コード", 200) }, "community:share")
};

export const accountService = {
  recordLogin: (deviceLabel = "Webブラウザ") =>
    rpc("record_login_event", { p_device_label: validateText(deviceLabel, "端末名", 100) }, "account:login-history"),
  loginHistory: () => rpc<Array<Record<string, unknown>>>("list_login_history", { p_limit: 50 }),
  requestExport: () => rpc("request_account_action", { p_request_type: "export" }, "account:request"),
  requestDeletion: () => rpc("request_account_action", { p_request_type: "delete" }, "account:request"),
  cancelRequest: (requestId: string) =>
    rpc("cancel_account_request", { p_request_id: validateUuid(requestId) }, "account:request"),
  requests: () => rpc<Array<Record<string, unknown>>>("list_account_requests"),
  maintenance: () => rpc<Record<string, unknown>>("get_maintenance_status")
};

export const adminService = {
  context: () => rpc<AdminContext>("get_my_admin_context"),
  dashboard: () => rpc<Record<string, any>>("admin_dashboard"),
  searchUsers: (query = "") =>
    rpc<Array<Record<string, unknown>>>("admin_search_users", { p_query: query.trim().slice(0, 100), p_limit: 50 }, "admin:search"),
  userDetail: (userId: string) =>
    rpc<Record<string, any>>("admin_user_detail", { p_user_id: validateUuid(userId) }),
  setUserStatus: (userId: string, status: "active" | "suspended", reason: string) =>
    rpc("admin_set_user_status", {
      p_user_id: validateUuid(userId), p_status: status,
      p_reason: validateText(reason, "理由", 500), p_request_id: crypto.randomUUID()
    }, "admin:user"),
  requestUserDeletion: (userId: string, reason: string) =>
    rpc("admin_request_user_deletion", {
      p_user_id: validateUuid(userId), p_reason: validateText(reason, "理由", 500),
      p_request_id: crypto.randomUUID()
    }, "admin:user"),
  contentOverview: () => rpc<Record<string, any>>("admin_content_overview"),
  tutorSummary: () => rpc<Record<string, any>>("admin_tutor_summary"),
  reports: () => rpc<Array<Record<string, unknown>>>("admin_list_reports", { p_limit: 100 }),
  resolveReport: (reportId: string, status: "reviewing" | "resolved" | "dismissed", resolution: string) =>
    rpc("admin_resolve_report", {
      p_report_id: validateUuid(reportId), p_status: status,
      p_resolution: validateText(resolution, "対応内容", 4000), p_request_id: crypto.randomUUID()
    }, "admin:report"),
  communityOverview: () => rpc<Record<string, any>>("admin_community_overview"),
  moderateContent: (targetType: string, targetId: string, action: "hide" | "restore" | "suspend", reason: string) =>
    rpc("admin_moderate_content", {
      p_target_type: targetType, p_target_id: validateUuid(targetId), p_action: action,
      p_reason: validateText(reason, "理由", 500), p_request_id: crypto.randomUUID()
    }, "admin:moderate"),
  logs: () => rpc<Array<Record<string, unknown>>>("admin_list_logs", { p_limit: 100 }),
  systemErrors: () => rpc<Array<Record<string, unknown>>>("admin_list_system_errors", { p_limit: 100 }),
  resolveSystemError: (errorId: string, status: "reviewing" | "resolved" | "ignored") =>
    rpc("admin_resolve_system_error", {
      p_error_id: validateUuid(errorId), p_status: status, p_request_id: crypto.randomUUID()
    }, "admin:error"),
  backupJobs: () => rpc<Array<Record<string, unknown>>>("admin_list_backup_jobs", { p_limit: 50 }),
  createBackupJob: (jobType: "backup" | "restore", note = "") =>
    rpc("admin_create_backup_job", {
      p_job_type: jobType, p_note: note.trim() ? validateText(note, "メモ", 1000) : null,
      p_request_id: crypto.randomUUID()
    }, "admin:backup"),
  roles: () => rpc<Array<Record<string, unknown>>>("admin_list_roles"),
  grantRole: (userId: string, role: string, permissions: string[], reason: string) =>
    rpc("admin_grant_role", {
      p_user_id: validateUuid(userId), p_role: role, p_permissions: permissions,
      p_expires_at: null, p_reason: validateText(reason, "理由", 500), p_request_id: crypto.randomUUID()
    }, "admin:role"),
  revokeRole: (userId: string, role: string, reason: string) =>
    rpc("admin_revoke_role", {
      p_user_id: validateUuid(userId), p_role: role,
      p_reason: validateText(reason, "理由", 500), p_request_id: crypto.randomUUID()
    }, "admin:role"),
  setSetting: (key: string, value: unknown, isPublic = false, reason = "管理画面から更新") =>
    rpc("admin_set_system_setting", {
      p_key: validateText(key, "設定キー", 100), p_value: value, p_is_public: isPublic,
      p_description: null, p_reason: reason, p_request_id: crypto.randomUUID()
    }, "admin:setting"),
  sendNotification: (title: string, body: string, audience: "all" | "ranking_opt_in" = "all") =>
    rpc("admin_send_notification", {
      p_title: validateText(title, "タイトル", 200),
      p_body: validateText(body, "本文", 2000),
      p_audience: audience, p_request_id: crypto.randomUUID()
    }, "admin:notification"),
  publishQuestion: (questionId: string, reason = "管理画面から公開") =>
    rpc("admin_publish_question", {
      p_question_id: validateUuid(questionId), p_reason: reason, p_request_id: crypto.randomUUID()
    }, "admin:question"),
  listTable: <T extends Record<string, unknown>>(table: string, limit = 100) =>
    tableSelect<T>(table, (query) => query.order("created_at", { ascending: false }).limit(limit)),
  insertTable: (table: string, payload: Record<string, unknown>) => tableWrite(table, "insert", payload),
  updateTable: (table: string, id: string, payload: Record<string, unknown>) => tableWrite(table, "update", payload, id),
  deleteTable: (table: string, id: string) => tableWrite(table, "delete", undefined, id)
};

export interface LocalImagePreview {
  name: string;
  type: string;
  size: number;
  width: number;
  height: number;
  dataUrl: string;
}

export const IMAGE_LIMITS = {
  maxBytes: 2 * 1024 * 1024,
  maxDimension: 4096,
  types: ["image/jpeg", "image/png", "image/webp", "image/gif"]
} as const;

export function validateImageFile(file: Pick<File, "name" | "type" | "size">): string | null {
  if (!IMAGE_LIMITS.types.includes(file.type as (typeof IMAGE_LIMITS.types)[number])) {
    return "JPEG・PNG・WebP・GIF画像だけ使えます。";
  }
  if (file.size <= 0) return "空の画像は使えません。";
  if (file.size > IMAGE_LIMITS.maxBytes) return "画像は2MB以内にしてください。";
  return null;
}

/** Reads locally for preview only. It never uploads the image. */
export async function readLocalImagePreview(file: File): Promise<LocalImagePreview> {
  const validation = validateImageFile(file);
  if (validation) throw new Error(validation);
  const dataUrl = await new Promise<string>((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result));
    reader.onerror = () => reject(new Error("画像を読み込めませんでした。"));
    reader.readAsDataURL(file);
  });
  const dimensions = await new Promise<{ width: number; height: number }>((resolve, reject) => {
    const image = new Image();
    image.onload = () => resolve({ width: image.naturalWidth, height: image.naturalHeight });
    image.onerror = () => reject(new Error("画像形式を確認できませんでした。"));
    image.src = dataUrl;
  });
  if (dimensions.width > IMAGE_LIMITS.maxDimension || dimensions.height > IMAGE_LIMITS.maxDimension) {
    throw new Error("画像の縦横は4096px以内にしてください。");
  }
  return { name: file.name, type: file.type, size: file.size, ...dimensions, dataUrl };
}

export type BrowserNotificationPermission = NotificationPermission | "unsupported";

export function browserNotificationPermission(): BrowserNotificationPermission {
  return "Notification" in window ? Notification.permission : "unsupported";
}

export async function requestBrowserNotificationPermission(): Promise<BrowserNotificationPermission> {
  if (!("Notification" in window)) return "unsupported";
  return Notification.requestPermission();
}

export function showLocalNotification(title: string, body: string): boolean {
  if (!("Notification" in window) || Notification.permission !== "granted") return false;
  new Notification(validateText(title, "通知タイトル", 100), {
    body: validateText(body, "通知本文", 300)
  });
  return true;
}

export interface ReminderCandidate {
  id: string;
  title: string;
  body: string;
  dueAt: number;
  enabled: boolean;
}

export function dueLocalReminders(
  candidates: ReminderCandidate[],
  now = Date.now(),
  alreadyShown: ReadonlySet<string> = new Set()
): ReminderCandidate[] {
  return candidates.filter((item) => item.enabled && item.dueAt <= now && !alreadyShown.has(item.id));
}
