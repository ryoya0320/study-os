import { useCallback, useEffect, useState } from "react";
import { Button, Card, ConnectionNotice, EmptyState } from "../common";
import {
  communityService,
  getConnectionState,
  supabaseSetupSteps,
  type CommunityState,
  type ConnectionState,
  type PrivacySettings
} from "../../services";

type Row = Record<string, any>;
const inputClass =
  "mt-2 w-full rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";
const tabs = ["友達", "グループ", "学習ルーム", "ランキング", "通知・お知らせ", "公開範囲・安全"] as const;

function nameOf(row: Row): string {
  return row.other_profile?.display_name || row.display_name || row.username || row.name || row.title || "学習者";
}

export function CommunityConnectionPanel() {
  const [connection, setConnection] = useState<ConnectionState | null>(null);
  const [state, setState] = useState<CommunityState | null>(null);
  const [tab, setTab] = useState<(typeof tabs)[number]>("友達");
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const [username, setUsername] = useState("");
  const [searchResults, setSearchResults] = useState<Row[]>([]);
  const [groupName, setGroupName] = useState("");
  const [groupDescription, setGroupDescription] = useState("");
  const [inviteCode, setInviteCode] = useState("");
  const [createdInvite, setCreatedInvite] = useState("");
  const [selectedGroupId, setSelectedGroupId] = useState("");
  const [groupDetail, setGroupDetail] = useState<Row | null>(null);
  const [postType, setPostType] = useState<"study_report" | "encouragement" | "announcement" | "question">("study_report");
  const [postBody, setPostBody] = useState("");
  const [commentBodies, setCommentBodies] = useState<Record<string, string>>({});
  const [goalTitle, setGoalTitle] = useState("");
  const [goalTarget, setGoalTarget] = useState("100");
  const [challengeTitle, setChallengeTitle] = useState("");
  const [challengeTarget, setChallengeTarget] = useState("50");
  const [roomTitle, setRoomTitle] = useState("");
  const [ranking, setRanking] = useState<Row[]>([]);
  const [messageTarget, setMessageTarget] = useState("");
  const [messageBody, setMessageBody] = useState("");
  const [messages, setMessages] = useState<Row[]>([]);
  const [reportTarget, setReportTarget] = useState("");
  const [reportType, setReportType] = useState("profile");
  const [reportReason, setReportReason] = useState("inappropriate");
  const [reportDetail, setReportDetail] = useState("");
  const [privacy, setPrivacy] = useState<PrivacySettings>({
    profile_visibility: "private",
    ranking_opt_in: false,
    share_study_summary: false,
    tutor_history_sync: false,
    notification_preferences: {}
  });

  const connected = connection?.status === "connected";

  const load = useCallback(async () => {
    const nextConnection = await getConnectionState();
    setConnection(nextConnection);
    if (nextConnection.status !== "connected") return;
    const nextState = await communityService.state();
    setState(nextState);
    setPrivacy(nextState.privacy);
    if (!selectedGroupId && nextState.groups[0]?.id) setSelectedGroupId(String(nextState.groups[0].id));
  }, [selectedGroupId]);

  useEffect(() => {
    void load().catch((error) => setMessage(error instanceof Error ? error.message : "読み込めませんでした。"));
  }, [load]);

  const run = async (action: () => Promise<unknown>, success: string, reload = true) => {
    if (!connected) {
      setMessage("接続待ちです。Supabase設定とログインが完了するまで送信しません。");
      return;
    }
    setBusy(true);
    setMessage("");
    try {
      await action();
      setMessage(success);
      if (reload) await load();
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "処理できませんでした。");
    } finally {
      setBusy(false);
    }
  };

  const loadGroup = async (groupId: string) => {
    setSelectedGroupId(groupId);
    if (!connected || !groupId) return;
    setBusy(true);
    try {
      setGroupDetail(await communityService.groupDetail(groupId));
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "グループを読み込めませんでした。");
    } finally {
      setBusy(false);
    }
  };

  const friendships = (state?.friendships ?? []) as Row[];
  const friends = friendships.filter((row) => row.status === "accepted");
  const incoming = friendships.filter((row) => row.status === "pending" && row.addressee_id === connection?.user?.id);
  const outgoing = friendships.filter((row) => row.status === "pending" && row.requester_id === connection?.user?.id);
  const groups = (state?.groups ?? []) as Row[];
  const notifications = (state?.notifications ?? []) as Row[];
  const announcements = (state?.announcements ?? []) as Row[];
  const rooms = (state?.rooms ?? []) as Row[];
  const blocks = (state?.blocks ?? []) as Row[];

  return (
    <div className="space-y-4">
      {!connected ? (
        <ConnectionNotice
          title="コミュニティは接続待ちです"
          description={`${connection?.message ?? "接続状態を確認しています。"} 友達・投稿・ランキングの偽データは表示しません。初期設定は非公開・招待制で、メッセージは友達同士だけです。`}
          steps={[
            ...supabaseSetupSteps,
            "supabase/migrationsを順番に適用する",
            "マイページからログインし、profilesとuser_privacy_settingsを作成する",
            "別アカウントで友達申請、ブロック、通報、グループ招待のRLSを検証する"
          ]}
        />
      ) : (
        <Card className="border-emerald-200 bg-emerald-50 dark:border-emerald-900 dark:bg-emerald-950/30">
          <p className="font-black text-emerald-900 dark:text-emerald-100">ログイン済み・サーバー接続形</p>
          <p className="mt-1 leading-7 text-emerald-800 dark:text-emerald-200">
            個人情報（住所・電話・メール・学校やクラスが特定できる内容）は投稿しないでください。困った投稿はブロック・通報できます。
          </p>
        </Card>
      )}

      <div className="flex gap-2 overflow-x-auto pb-1" role="tablist" aria-label="コミュニティ">
        {tabs.map((item) => (
          <button
            key={item}
            type="button"
            role="tab"
            aria-selected={tab === item}
            onClick={() => setTab(item)}
            className={`shrink-0 rounded-full px-4 py-2.5 text-sm font-black ${tab === item ? "bg-brand-600 text-white" : "bg-white text-slate-600 dark:bg-slate-900 dark:text-slate-300"}`}
          >
            {item}
          </button>
        ))}
      </div>

      {message ? <p className="rounded-3xl bg-blue-50 p-5 font-semibold leading-7 text-slate-700 dark:bg-slate-900 dark:text-slate-200">{message}</p> : null}

      {tab === "友達" ? (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card>
            <h2 className="text-lg font-black">友達追加</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">安全のため、正確なユーザー名でだけ検索できます。知らない人へ申請しないでください。</p>
            <label className="mt-4 block"><span className="text-sm font-black">ユーザー名</span>
              <input value={username} onChange={(e) => setUsername(e.target.value)} placeholder="@username" className={inputClass} />
            </label>
            <Button className="mt-4" disabled={busy} onClick={() => void run(async () => setSearchResults(await communityService.searchProfile(username) as Row[]), "検索しました。", false)}>検索する</Button>
            <div className="mt-4 space-y-2">
              {searchResults.map((row) => (
                <div key={row.id} className="flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                  <span className="font-black">{nameOf(row)} <span className="text-sm text-slate-500">@{row.username}</span></span>
                  {!row.is_me ? <Button variant="secondary" disabled={busy} onClick={() => void run(() => communityService.requestFriend(row.id), "友達申請を送りました。")}>申請する</Button> : null}
                </div>
              ))}
            </div>
          </Card>

          <Card>
            <h2 className="text-lg font-black">申請</h2>
            <h3 className="mt-4 font-black">届いた申請</h3>
            {incoming.length ? incoming.map((row) => (
              <div key={row.id} className="mt-2 flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                <span className="font-black">{nameOf(row)}</span>
                <span className="flex gap-2">
                  <Button disabled={busy} onClick={() => void run(() => communityService.respondFriend(row.id, "accept"), "友達になりました。")}>承認</Button>
                  <Button variant="secondary" disabled={busy} onClick={() => void run(() => communityService.respondFriend(row.id, "reject"), "申請を断りました。")}>断る</Button>
                </span>
              </div>
            )) : <p className="mt-2 text-slate-500">届いた申請はありません。</p>}
            <h3 className="mt-5 font-black">送った申請</h3>
            {outgoing.length ? outgoing.map((row) => (
              <div key={row.id} className="mt-2 flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-slate-50 p-3 dark:bg-slate-800">
                <span className="font-black">{nameOf(row)}</span>
                <Button variant="secondary" disabled={busy} onClick={() => void run(() => communityService.respondFriend(row.id, "cancel"), "申請を取り消しました。")}>取消</Button>
              </div>
            )) : <p className="mt-2 text-slate-500">送った申請はありません。</p>}
          </Card>

          <Card>
            <h2 className="text-lg font-black">友達と学習状況</h2>
            {friends.length ? friends.map((row) => (
              <div key={row.id} className="mt-3 rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
                <p className="font-black">{nameOf(row)}</p>
                <p className="mt-1 text-sm text-slate-600 dark:text-slate-300">
                  {row.study_summary ? `Lv.${row.study_summary.level}・${row.study_summary.total_xp}XP・連続${row.study_summary.current_streak}日` : "学習状況は非公開です。"}
                </p>
                <div className="mt-3 flex flex-wrap gap-2">
                  <Button variant="secondary" onClick={() => { setMessageTarget(row.other_profile.id); setTab("友達"); }}>メッセージ</Button>
                  <Button variant="ghost" disabled={busy} onClick={() => void run(() => communityService.deleteFriend(row.id), "友達を削除しました。")}>友達削除</Button>
                  <Button variant="danger" disabled={busy} onClick={() => void run(() => communityService.block(row.other_profile.id), "ブロックしました。")}>ブロック</Button>
                </div>
              </div>
            )) : <EmptyState title="友達はまだいません" description="接続後に正確なユーザー名で申請できます。" />}
          </Card>

          <Card>
            <h2 className="text-lg font-black">友達メッセージ</h2>
            <p className="mt-2 text-sm leading-6 text-slate-500">友達同士だけ送れます。個人情報や外部連絡先は書かないでください。</p>
            <label className="mt-4 block"><span className="text-sm font-black">相手</span>
              <select value={messageTarget} onChange={(e) => setMessageTarget(e.target.value)} className={inputClass}>
                <option value="">選択してください</option>
                {friends.map((row) => <option key={row.id} value={row.other_profile.id}>{nameOf(row)}</option>)}
              </select>
            </label>
            <Button variant="secondary" className="mt-3" disabled={busy || !messageTarget} onClick={() => void run(async () => setMessages(await communityService.messages(messageTarget) as Row[]), "メッセージを読み込みました。", false)}>履歴を開く</Button>
            <div className="mt-4 max-h-64 space-y-2 overflow-y-auto">
              {messages.map((row) => <p key={row.id} className={`rounded-2xl p-3 ${row.sender_id === connection?.user?.id ? "ml-8 bg-brand-600 text-white" : "mr-8 bg-blue-50 dark:bg-slate-800"}`}>{row.body}</p>)}
            </div>
            <label className="mt-4 block"><span className="text-sm font-black">メッセージ</span>
              <textarea value={messageBody} onChange={(e) => setMessageBody(e.target.value)} rows={3} className={`${inputClass} resize-y`} />
            </label>
            <Button className="mt-3" disabled={busy || !messageTarget} onClick={() => void run(async () => {
              await communityService.sendMessage(messageTarget, messageBody);
              setMessageBody("");
              setMessages(await communityService.messages(messageTarget) as Row[]);
            }, "メッセージを送りました。", false)}>送る</Button>
          </Card>
        </div>
      ) : null}

      {tab === "グループ" ? (
        <div className="space-y-4">
          <div className="grid gap-4 lg:grid-cols-2">
            <Card>
              <h2 className="text-lg font-black">非公開グループを作る</h2>
              <label className="mt-4 block"><span className="text-sm font-black">グループ名</span>
                <input value={groupName} onChange={(e) => setGroupName(e.target.value)} className={inputClass} /></label>
              <label className="mt-3 block"><span className="text-sm font-black">説明</span>
                <textarea value={groupDescription} onChange={(e) => setGroupDescription(e.target.value)} rows={3} className={`${inputClass} resize-y`} /></label>
              <Button className="mt-4" disabled={busy} onClick={() => void run(async () => {
                await communityService.createGroup(groupName, groupDescription);
                setGroupName(""); setGroupDescription("");
              }, "グループを作りました。")}>作成する</Button>
            </Card>
            <Card>
              <h2 className="text-lg font-black">招待で参加</h2>
              <label className="mt-4 block"><span className="text-sm font-black">招待コード</span>
                <input value={inviteCode} onChange={(e) => setInviteCode(e.target.value)} className={inputClass} /></label>
              <Button className="mt-4" disabled={busy} onClick={() => void run(async () => {
                await communityService.joinGroup(inviteCode); setInviteCode("");
              }, "グループに参加しました。")}>参加する</Button>
              {createdInvite ? <p className="mt-4 break-all rounded-2xl bg-amber-50 p-4 font-mono text-sm text-amber-900 dark:bg-amber-950/40 dark:text-amber-100">招待コード（この画面だけに表示）: {createdInvite}</p> : null}
            </Card>
          </div>

          <Card>
            <h2 className="text-lg font-black">参加中のグループ</h2>
            {groups.length ? <div className="mt-4 grid gap-3 sm:grid-cols-2">
              {groups.map((group) => (
                <div key={group.id} className="rounded-3xl border border-blue-100 p-4 dark:border-slate-800">
                  <p className="font-black">{group.name}</p>
                  <p className="mt-1 text-sm text-slate-500">{group.description || "説明なし"}・{group.member_count}人・{group.my_role}</p>
                  <div className="mt-3 flex flex-wrap gap-2">
                    <Button variant="secondary" disabled={busy} onClick={() => void loadGroup(group.id)}>開く</Button>
                    <Button variant="secondary" disabled={busy} onClick={() => void run(async () => {
                      const invite = await communityService.createInvite(group.id, 1, 7);
                      setCreatedInvite(invite.invite_code);
                    }, "招待コードを作りました。知っている人だけに渡してください。", false)}>招待コード</Button>
                    {group.my_role !== "owner" ? <Button variant="danger" disabled={busy} onClick={() => void run(() => communityService.leaveGroup(group.id), "グループを退出しました。")}>退出</Button> : null}
                  </div>
                </div>
              ))}
            </div> : <EmptyState title="グループはまだありません" description="接続後に非公開グループを作成するか、招待コードで参加できます。" />}
          </Card>

          {groupDetail ? (
            <Card>
              <h2 className="text-xl font-black">{groupDetail.group?.name}</h2>
              <p className="mt-2 text-slate-600 dark:text-slate-300">{groupDetail.group?.description || "説明なし"}</p>
              <h3 className="mt-6 font-black">メンバーと共有範囲内の学習状況</h3>
              <div className="mt-3 grid gap-2 sm:grid-cols-2">
                {(groupDetail.members ?? []).map((member: Row) => (
                  <div key={member.user_id} className="rounded-2xl bg-blue-50 p-3 dark:bg-slate-800">
                    <p className="font-black">{member.display_name} <span className="text-sm text-slate-500">{member.role}</span></p>
                    <p className="text-sm text-slate-500">{member.study_summary ? `Lv.${member.study_summary.level}・${member.study_summary.total_xp}XP` : "学習状況は非公開"}</p>
                  </div>
                ))}
              </div>

              <div className="mt-6 grid gap-4 lg:grid-cols-2">
                <div className="rounded-3xl bg-slate-50 p-4 dark:bg-slate-800">
                  <h3 className="font-black">グループ目標</h3>
                  {(groupDetail.goals ?? []).map((goal: Row) => (
                    <div key={goal.id} className="mt-3 rounded-2xl bg-white p-3 dark:bg-slate-900">
                      <p className="font-black">{goal.title}</p>
                      <p className="text-sm text-slate-500">{goal.current_value}/{goal.target_value}{goal.unit}・{goal.status}</p>
                      <Button variant="secondary" className="mt-2" disabled={busy} onClick={() => void run(async () => {
                        await communityService.updateGoalProgress(goal.id, Number(goal.current_value) + 1);
                        await loadGroup(selectedGroupId);
                      }, "目標の進捗を更新しました。", false)}>+1する</Button>
                    </div>
                  ))}
                  <input value={goalTitle} onChange={(e) => setGoalTitle(e.target.value)} placeholder="目標名" className={inputClass} />
                  <input value={goalTarget} onChange={(e) => setGoalTarget(e.target.value)} type="number" min="1" className={inputClass} aria-label="目標値" />
                  <Button className="mt-3" disabled={busy} onClick={() => void run(async () => {
                    await communityService.createGoal(selectedGroupId, goalTitle, Number(goalTarget), "問");
                    setGoalTitle(""); await loadGroup(selectedGroupId);
                  }, "グループ目標を作りました。", false)}>目標を作る</Button>
                </div>
                <div className="rounded-3xl bg-slate-50 p-4 dark:bg-slate-800">
                  <h3 className="font-black">グループチャレンジ</h3>
                  {(groupDetail.challenges ?? []).map((challenge: Row) => (
                    <div key={challenge.id} className="mt-3 rounded-2xl bg-white p-3 dark:bg-slate-900">
                      <p className="font-black">{challenge.title}</p>
                      <p className="text-sm text-slate-500">目標 {challenge.target_value}{challenge.metric}・参加{challenge.participants?.length ?? 0}人</p>
                      {(challenge.participants ?? []).map((p: Row) => <p key={p.user_id} className="text-sm">{p.display_name}: {p.progress}</p>)}
                      <div className="mt-2 flex gap-2">
                        {!challenge.joined ? <Button variant="secondary" disabled={busy} onClick={() => void run(async () => { await communityService.joinChallenge(challenge.id); await loadGroup(selectedGroupId); }, "参加しました。", false)}>参加</Button> : null}
                        <Button variant="secondary" disabled={busy} onClick={() => void run(async () => {
                          const mine = challenge.participants?.find((p: Row) => p.user_id === connection?.user?.id);
                          await communityService.updateChallengeProgress(challenge.id, Number(mine?.progress ?? 0) + 1);
                          await loadGroup(selectedGroupId);
                        }, "進捗を更新しました。", false)}>+1する</Button>
                      </div>
                    </div>
                  ))}
                  <input value={challengeTitle} onChange={(e) => setChallengeTitle(e.target.value)} placeholder="チャレンジ名" className={inputClass} />
                  <input value={challengeTarget} onChange={(e) => setChallengeTarget(e.target.value)} type="number" min="1" className={inputClass} aria-label="チャレンジ目標" />
                  <Button className="mt-3" disabled={busy} onClick={() => void run(async () => {
                    await communityService.createChallenge(selectedGroupId, challengeTitle, "問", Number(challengeTarget), 7);
                    setChallengeTitle(""); await loadGroup(selectedGroupId);
                  }, "チャレンジを作りました。", false)}>7日チャレンジを作る</Button>
                </div>
              </div>

              <h3 className="mt-6 font-black">勉強報告・応援</h3>
              <div className="mt-3 grid gap-3 sm:grid-cols-[180px_1fr]">
                <select value={postType} onChange={(e) => setPostType(e.target.value as typeof postType)} className={inputClass}>
                  <option value="study_report">勉強報告</option>
                  <option value="encouragement">応援</option>
                  <option value="question">質問</option>
                  <option value="announcement">お知らせ</option>
                </select>
                <textarea value={postBody} onChange={(e) => setPostBody(e.target.value)} rows={3} placeholder="個人情報を書かずに報告しよう" className={`${inputClass} resize-y`} />
              </div>
              <Button className="mt-3" disabled={busy} onClick={() => void run(async () => {
                await communityService.createPost(selectedGroupId, postType, postBody);
                setPostBody(""); await loadGroup(selectedGroupId);
              }, "投稿しました。", false)}>投稿する</Button>
              <div className="mt-5 space-y-3">
                {(groupDetail.posts ?? []).map((post: Row) => (
                  <article key={post.id} className="rounded-3xl border border-blue-100 p-4 dark:border-slate-800">
                    <p className="font-black">{post.author_name} <span className="text-sm text-slate-500">{post.post_type}</span></p>
                    <p className="mt-2 whitespace-pre-wrap leading-7">{post.body}</p>
                    {(post.comments ?? []).map((comment: Row) => (
                      <p key={comment.id} className="mt-2 rounded-2xl bg-blue-50 p-3 dark:bg-slate-800"><strong>{comment.author_name}:</strong> {comment.body}</p>
                    ))}
                    <div className="mt-3 flex flex-col gap-2 sm:flex-row">
                      <input value={commentBodies[post.id] ?? ""} onChange={(e) => setCommentBodies({ ...commentBodies, [post.id]: e.target.value })} placeholder="応援・コメント" className={inputClass} />
                      <Button variant="secondary" disabled={busy} onClick={() => void run(async () => {
                        await communityService.createComment(post.id, commentBodies[post.id] ?? "");
                        setCommentBodies({ ...commentBodies, [post.id]: "" });
                        await loadGroup(selectedGroupId);
                      }, "応援を送りました。", false)}>送る</Button>
                      <Button variant="ghost" onClick={() => { setReportType("group_post"); setReportTarget(post.id); setTab("公開範囲・安全"); }}>通報</Button>
                    </div>
                  </article>
                ))}
              </div>
            </Card>
          ) : null}
        </div>
      ) : null}

      {tab === "学習ルーム" ? (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card>
            <h2 className="text-lg font-black">学習ルームを作る</h2>
            <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">非公開です。グループ指定なしのルームは作成者だけ、グループルームはメンバーだけ参加できます。</p>
            <label className="mt-4 block"><span className="text-sm font-black">ルーム名</span>
              <input value={roomTitle} onChange={(e) => setRoomTitle(e.target.value)} className={inputClass} /></label>
            <label className="mt-3 block"><span className="text-sm font-black">グループ（任意）</span>
              <select value={selectedGroupId} onChange={(e) => setSelectedGroupId(e.target.value)} className={inputClass}>
                <option value="">自分だけ</option>
                {groups.map((group) => <option key={group.id} value={group.id}>{group.name}</option>)}
              </select></label>
            <Button className="mt-4" disabled={busy} onClick={() => void run(async () => {
              await communityService.createRoom(roomTitle, selectedGroupId, 25); setRoomTitle("");
            }, "学習ルームを作りました。")}>25分ルームを作る</Button>
          </Card>
          <Card>
            <h2 className="text-lg font-black">参加できるルーム</h2>
            {rooms.length ? rooms.map((room) => (
              <div key={room.id} className="mt-3 flex flex-wrap items-center justify-between gap-2 rounded-2xl bg-blue-50 p-4 dark:bg-slate-800">
                <span><strong>{room.title}</strong><span className="block text-sm text-slate-500">{room.focus_minutes}分集中・{room.member_count}人</span></span>
                {room.joined
                  ? <Button variant="secondary" disabled={busy} onClick={() => void run(() => communityService.leaveRoom(room.id), "ルームを退出しました。")}>退出</Button>
                  : <Button disabled={busy} onClick={() => void run(() => communityService.joinRoom(room.id), "ルームに参加しました。")}>参加</Button>}
              </div>
            )) : <EmptyState title="ルームはまだありません" description="接続後に作成・参加できます。" />}
          </Card>
        </div>
      ) : null}

      {tab === "ランキング" ? (
        <Card>
          <h2 className="text-lg font-black">任意参加ランキング</h2>
          <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
            初期設定は不参加です。「公開範囲・安全」で参加をONにした人だけ表示されます。無理に競う必要はありません。
          </p>
          <Button className="mt-4" disabled={busy} onClick={() => void run(async () => {
            const result = await communityService.ranking();
            setRanking(result.items as Row[]);
          }, "ランキングを読み込みました。", false)}>ランキングを見る</Button>
          <div className="mt-4 space-y-2">
            {ranking.map((row) => (
              <div key={row.user_id} className={`flex justify-between rounded-2xl p-3 ${row.is_me ? "bg-brand-600 text-white" : "bg-blue-50 dark:bg-slate-800"}`}>
                <span className="font-black">{row.rank}位 {row.display_name}</span><span>{row.total_xp}XP・Lv.{row.level}</span>
              </div>
            ))}
          </div>
        </Card>
      ) : null}

      {tab === "通知・お知らせ" ? (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card>
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h2 className="text-lg font-black">通知</h2>
              <Button variant="secondary" disabled={busy} onClick={() => void run(() => communityService.markNotificationRead(), "すべて既読にしました。")}>すべて既読</Button>
            </div>
            {notifications.length ? notifications.map((row) => (
              <button key={row.id} type="button" disabled={busy} onClick={() => void run(() => communityService.markNotificationRead(row.id), "既読にしました。")}
                className={`mt-3 block w-full rounded-2xl p-4 text-left ${row.read_at ? "bg-slate-50 dark:bg-slate-800" : "bg-blue-50 dark:bg-blue-950/40"}`}>
                <strong>{row.title}</strong><span className="mt-1 block text-sm text-slate-500">{row.body}</span>
              </button>
            )) : <EmptyState title="通知はありません" description="友達申請・応援・メッセージなどが接続後に届きます。" />}
          </Card>
          <Card>
            <h2 className="text-lg font-black">お知らせ</h2>
            {announcements.length ? announcements.map((row) => (
              <article key={row.id} className="mt-3 rounded-2xl bg-amber-50 p-4 dark:bg-amber-950/30">
                <h3 className="font-black">{row.title}</h3><p className="mt-2 whitespace-pre-wrap leading-7">{row.body}</p>
              </article>
            )) : <EmptyState title="お知らせはありません" description="管理画面から公開されたお知らせが表示されます。" />}
          </Card>
        </div>
      ) : null}

      {tab === "公開範囲・安全" ? (
        <div className="grid gap-4 lg:grid-cols-2">
          <Card>
            <h2 className="text-lg font-black">公開範囲</h2>
            <label className="mt-4 block"><span className="text-sm font-black">プロフィール</span>
              <select value={privacy.profile_visibility} onChange={(e) => setPrivacy({ ...privacy, profile_visibility: e.target.value as PrivacySettings["profile_visibility"] })} className={inputClass}>
                <option value="private">非公開（初期設定）</option>
                <option value="friends">友達だけ</option>
                <option value="group">同じグループだけ</option>
              </select></label>
            {([
              ["ranking_opt_in", "ランキングに参加する"],
              ["share_study_summary", "友達・グループへXP・レベル・連続日数を共有する"],
              ["tutor_history_sync", "無料家庭教師の履歴同期を許可する"]
            ] as const).map(([key, label]) => (
              <label key={key} className="mt-4 flex items-center justify-between gap-3 font-bold">
                <span>{label}</span>
                <input type="checkbox" checked={privacy[key]} onChange={(e) => setPrivacy({ ...privacy, [key]: e.target.checked })} className="h-6 w-6 accent-blue-600" />
              </label>
            ))}
            <Button className="mt-5" disabled={busy} onClick={() => void run(() => communityService.updatePrivacy(privacy), "公開範囲を保存しました。")}>保存する</Button>
          </Card>

          <Card>
            <h2 className="text-lg font-black">ブロック中</h2>
            {blocks.length ? blocks.map((row) => (
              <div key={row.blocked_id} className="mt-3 flex items-center justify-between rounded-2xl bg-slate-50 p-3 dark:bg-slate-800">
                <span className="font-black">{row.display_name}</span>
                <Button variant="secondary" disabled={busy} onClick={() => void run(() => communityService.unblock(row.blocked_id), "ブロックを解除しました。")}>解除</Button>
              </div>
            )) : <p className="mt-3 text-slate-500">ブロック中の人はいません。</p>}
            <h2 className="mt-6 text-lg font-black">通報</h2>
            <p className="mt-2 text-sm leading-6 text-slate-500">通報したことは相手に表示されません。緊急の危険がある場合は、近くの大人や学校にも相談してください。</p>
            <label className="mt-3 block"><span className="text-sm font-black">対象の種類</span>
              <select value={reportType} onChange={(e) => setReportType(e.target.value)} className={inputClass}>
                <option value="profile">ユーザー</option><option value="group">グループ</option>
                <option value="group_post">投稿</option><option value="post_comment">コメント</option>
                <option value="direct_message">メッセージ</option><option value="study_room">学習ルーム</option>
                <option value="question_set">問題セット</option><option value="other">その他</option>
              </select></label>
            <label className="mt-3 block"><span className="text-sm font-black">対象ID</span>
              <input value={reportTarget} onChange={(e) => setReportTarget(e.target.value)} className={inputClass} /></label>
            <label className="mt-3 block"><span className="text-sm font-black">理由</span>
              <select value={reportReason} onChange={(e) => setReportReason(e.target.value)} className={inputClass}>
                <option value="inappropriate">不適切な内容</option><option value="harassment">嫌がらせ</option>
                <option value="personal_info">個人情報</option><option value="spam">迷惑行為</option><option value="other">その他</option>
              </select></label>
            <label className="mt-3 block"><span className="text-sm font-black">詳細（任意）</span>
              <textarea value={reportDetail} onChange={(e) => setReportDetail(e.target.value)} rows={3} className={`${inputClass} resize-y`} /></label>
            <Button variant="danger" className="mt-4" disabled={busy} onClick={() => void run(async () => {
              await communityService.report(reportType, reportTarget, reportReason, reportDetail);
              setReportDetail("");
            }, "通報を受け付けました。")}>通報する</Button>
          </Card>
        </div>
      ) : null}
    </div>
  );
}
