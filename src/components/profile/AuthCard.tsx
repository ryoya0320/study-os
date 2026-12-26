import { useEffect, useState } from "react";
import { Button, Card } from "../common";
import {
  deleteAccount,
  getCurrentAuthUser,
  isSupabaseConfigured,
  resendConfirmationEmail,
  resetPasswordWithCode,
  sendPasswordResetEmail,
  signIn,
  signOut,
  signUp,
  subscribeAuthUser,
  updatePassword,
  validateCredentials,
  type AuthUserSummary
} from "../../services";

const inputClass =
  "mt-2 w-full min-w-0 rounded-2xl border border-blue-200 bg-white px-4 py-3 text-slate-900 outline-none transition focus:border-brand-600 focus:ring-4 focus:ring-blue-100 dark:border-slate-700 dark:bg-slate-950 dark:text-white dark:focus:ring-blue-950";

export function AuthCard() {
  const [mode, setMode] = useState<"login" | "signup">("login");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [user, setUser] = useState<AuthUserSummary | null>(null);
  const [loading, setLoading] = useState(isSupabaseConfigured);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [deletePassword, setDeletePassword] = useState("");
  const [deleteConfirm, setDeleteConfirm] = useState("");
  const [recovery, setRecovery] = useState(
    () => sessionStorage.getItem("study-os:password-recovery") === "1"
  );
  const [newPassword, setNewPassword] = useState("");
  const [resetCode, setResetCode] = useState("");

  useEffect(() => {
    let mounted = true;
    if (!isSupabaseConfigured) {
      setLoading(false);
      return;
    }
    getCurrentAuthUser()
      .then((current) => {
        if (mounted) setUser(current);
      })
      .catch((caught: unknown) => {
        if (mounted) {
          setError(caught instanceof Error ? caught.message : "認証状態を確認できませんでした。");
        }
      })
      .finally(() => {
        if (mounted) setLoading(false);
      });
    const unsubscribe = subscribeAuthUser((current, event) => {
      if (!mounted) return;
      setUser(current);
      if (event === "PASSWORD_RECOVERY") {
        sessionStorage.setItem("study-os:password-recovery", "1");
        setRecovery(true);
        setMessage("新しいパスワードを設定してください。");
      }
    });
    return () => {
      mounted = false;
      unsubscribe();
    };
  }, []);

  const submit = async () => {
    setMessage("");
    setError("");
    const validation = validateCredentials(email, password);
    if (validation) {
      setError(validation);
      return;
    }
    if (!isSupabaseConfigured) {
      setError(
        "Supabase接続待ちです。環境変数を設定するまでログイン・登録はできません。ゲスト学習と端末内保存はそのまま使えます。"
      );
      return;
    }
    setBusy(true);
    try {
      if (mode === "login") {
        const loggedIn = await signIn(email, password);
        setUser(loggedIn);
        setMessage("ログインしました。学習データのクラウド同期はまだ有効化していません。");
      } else {
        const result = await signUp(email, password);
        setUser(result.needsEmailConfirmation ? null : result.user);
        setMessage(
          result.needsEmailConfirmation
            ? "登録を受け付けました。確認メールが届いたら、メール内のリンクで確認してからログインしてください。"
            : "登録とログインが完了しました。学習データのクラウド同期はまだ有効化していません。"
        );
      }
      setPassword("");
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "認証処理に失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  const resendConfirmation = async () => {
    setMessage("");
    setError("");
    if (!isSupabaseConfigured) {
      setError("Supabase接続待ちのため、確認メールを再送できません。");
      return;
    }
    setBusy(true);
    try {
      await resendConfirmationEmail(email);
      setMessage(
        "確認メールを再送しました。数分待って、受信トレイだけでなく迷惑メール・プロモーションも確認してください。届かない場合は、登録したメールアドレスが合っているか確認してください。"
      );
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "確認メールの再送に失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  const requestPasswordReset = async () => {
    setMessage("");
    setError("");
    setBusy(true);
    try {
      await sendPasswordResetEmail(email);
      setMessage(
        "パスワード再設定メールを送りました。メール内のリンクを開くと、新しいパスワードを設定できます。迷惑メール・プロモーションも確認してください。"
      );
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "再設定メールの送信に失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  const saveNewPassword = async () => {
    setMessage("");
    setError("");
    setBusy(true);
    try {
      await updatePassword(newPassword);
      sessionStorage.removeItem("study-os:password-recovery");
      setNewPassword("");
      setRecovery(false);
      setMessage("パスワードを変更しました。次回から新しいパスワードでログインできます。");
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "パスワード変更に失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  const resetWithCode = async () => {
    setMessage("");
    setError("");
    setBusy(true);
    try {
      await resetPasswordWithCode(resetCode, newPassword);
      setResetCode("");
      setNewPassword("");
      setMessage("パスワードを変更しました。新しいパスワードでログインしてください。");
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "パスワード変更に失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  const removeAccount = async () => {
    setMessage("");
    setError("");
    if (deleteConfirm !== "削除") {
      setError("確認欄に「削除」と入力してください。");
      return;
    }
    setBusy(true);
    try {
      await deleteAccount(deletePassword);
      setUser(null);
      setDeleteOpen(false);
      setDeletePassword("");
      setDeleteConfirm("");
      setMessage("アカウントを削除しました。端末内のゲスト学習記録は残っています。");
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "アカウント削除に失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  const logout = async () => {
    setBusy(true);
    setMessage("");
    setError("");
    try {
      await signOut();
      setUser(null);
      setPassword("");
      setMessage("ログアウトしました。端末内の学習記録は消えていません。");
    } catch (caught) {
      setError(caught instanceof Error ? caught.message : "ログアウトに失敗しました。");
    } finally {
      setBusy(false);
    }
  };

  return (
    <Card>
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h2 className="text-lg font-black text-slate-950 dark:text-white">アカウント</h2>
          <p className="mt-2 leading-7 text-slate-600 dark:text-slate-300">
            {isSupabaseConfigured
              ? "Supabase Authへ接続できます。パスワードはこのアプリのlocalStorageへ保存しません。"
              : "現在はゲスト学習です。Supabase環境変数が未設定のため、ログイン・登録は接続待ちです。"}
          </p>
        </div>
        <span
          className={`rounded-full px-3 py-1 text-xs font-black ${
            user
              ? "bg-emerald-100 text-emerald-800 dark:bg-emerald-950 dark:text-emerald-200"
              : "bg-amber-100 text-amber-800 dark:bg-amber-950 dark:text-amber-200"
          }`}
        >
          {loading ? "確認中" : user ? "ログイン中" : isSupabaseConfigured ? "未ログイン" : "接続待ち"}
        </span>
      </div>

      {user ? (
        <div className="mt-5">
          <p className="break-all rounded-2xl bg-blue-50 p-4 font-bold text-slate-800 dark:bg-slate-800 dark:text-slate-100">
            {user.email || "メールアドレス未取得"}
          </p>
          {true ? (
            <div className="mt-4 rounded-2xl border border-blue-200 bg-blue-50 p-4 dark:border-blue-900 dark:bg-blue-950/30">
              <h3 className="font-black">{recovery ? "新しいパスワード" : "パスワード変更"}</h3>
              <input
                type="password"
                autoComplete="new-password"
                value={newPassword}
                onChange={(event) => setNewPassword(event.target.value)}
                className={inputClass}
                placeholder="8文字以上"
              />
              <Button
                className="mt-3"
                onClick={() => void saveNewPassword()}
                disabled={busy || newPassword.length < 8}
              >
                {busy ? "変更中…" : "パスワードを変更"}
              </Button>
            </div>
          ) : null}
          <Button className="mt-4" variant="secondary" onClick={logout} disabled={busy}>
            {busy ? "処理中…" : "ログアウト"}
          </Button>
          <div className="mt-6 rounded-2xl border border-rose-200 bg-rose-50 p-4 dark:border-rose-900 dark:bg-rose-950/30">
            <h3 className="font-black text-rose-900 dark:text-rose-100">アカウント削除</h3>
            <p className="mt-2 text-sm leading-6 text-rose-800 dark:text-rose-200">
              Supabase上のログインアカウントと、紐づくクラウドデータを削除します。元に戻せません。端末内のゲスト学習記録は残ります。
            </p>
            {!deleteOpen ? (
              <button
                type="button"
                onClick={() => setDeleteOpen(true)}
                className="mt-3 min-h-11 rounded-full bg-rose-600 px-4 py-2 text-sm font-black text-white"
              >
                アカウントを削除する
              </button>
            ) : (
              <div className="mt-4 grid gap-3">
                <label className="block">
                  <span className="text-sm font-black">現在のパスワード</span>
                  <input
                    type="password"
                    autoComplete="current-password"
                    value={deletePassword}
                    onChange={(event) => setDeletePassword(event.target.value)}
                    className={inputClass}
                    placeholder="パスワード"
                  />
                </label>
                <label className="block">
                  <span className="text-sm font-black">確認のため「削除」と入力</span>
                  <input
                    type="text"
                    value={deleteConfirm}
                    onChange={(event) => setDeleteConfirm(event.target.value)}
                    className={inputClass}
                    placeholder="削除"
                  />
                </label>
                <div className="flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => void removeAccount()}
                    disabled={busy || !deletePassword || deleteConfirm !== "削除"}
                    className="min-h-11 rounded-full bg-rose-600 px-4 py-2 text-sm font-black text-white disabled:opacity-50"
                  >
                    {busy ? "削除中…" : "完全に削除"}
                  </button>
                  <button
                    type="button"
                    onClick={() => setDeleteOpen(false)}
                    disabled={busy}
                    className="min-h-11 rounded-full bg-white px-4 py-2 text-sm font-black text-slate-700 dark:bg-slate-800 dark:text-slate-100"
                  >
                    キャンセル
                  </button>
                </div>
              </div>
            )}
          </div>
        </div>
      ) : (
        <div className="mt-5">
          <div className="flex gap-2" role="tablist" aria-label="認証メニュー">
            <button
              type="button"
              onClick={() => setMode("login")}
              className={`rounded-full px-4 py-2 text-sm font-black ${
                mode === "login"
                  ? "bg-brand-600 text-white"
                  : "bg-blue-50 text-brand-700 dark:bg-slate-800 dark:text-blue-200"
              }`}
            >
              ログイン
            </button>
            <button
              type="button"
              onClick={() => setMode("signup")}
              className={`rounded-full px-4 py-2 text-sm font-black ${
                mode === "signup"
                  ? "bg-brand-600 text-white"
                  : "bg-blue-50 text-brand-700 dark:bg-slate-800 dark:text-blue-200"
              }`}
            >
              新規登録
            </button>
          </div>
          <div className="mt-4 grid gap-4">
            <label className="block">
              <span className="text-sm font-black">メールアドレス</span>
              <input
                type="email"
                autoComplete="email"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                className={inputClass}
                placeholder="you@example.com"
              />
            </label>
            <label className="block">
              <span className="text-sm font-black">パスワード（8文字以上）</span>
              <input
                type="password"
                autoComplete={mode === "login" ? "current-password" : "new-password"}
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                onKeyDown={(event) => {
                  if (event.key === "Enter") void submit();
                }}
                className={inputClass}
                placeholder="パスワード"
              />
            </label>
            <Button onClick={() => void submit()} disabled={busy || loading}>
              {busy ? "処理中…" : mode === "login" ? "ログインする" : "登録する"}
            </Button>
            <Button
              variant="secondary"
              onClick={() => void resendConfirmation()}
              disabled={busy || loading || !email.trim()}
            >
              確認メールが来ない場合は再送
            </Button>
            <Button
              variant="secondary"
              onClick={() => void requestPasswordReset()}
              disabled={busy || loading || !email.trim()}
            >
              パスワードを忘れた場合は再設定メールを送る
            </Button>
            <p className="text-sm leading-6 text-slate-500 dark:text-slate-400">
              再送・再設定はメールアドレス欄だけ入力すれば押せます。短時間に何度も押すと送信制限にかかる場合があります。
            </p>
            <div className="rounded-2xl border border-blue-200 bg-blue-50 p-4 dark:border-blue-900 dark:bg-blue-950/30">
              <h3 className="font-black">再設定コードで変更</h3>
              <input
                type="text"
                autoComplete="one-time-code"
                value={resetCode}
                onChange={(event) => setResetCode(event.target.value)}
                className={inputClass}
                placeholder="再設定コード"
              />
              <input
                type="password"
                autoComplete="new-password"
                value={newPassword}
                onChange={(event) => setNewPassword(event.target.value)}
                className={inputClass}
                placeholder="新しいパスワード（8文字以上）"
              />
              <Button
                className="mt-3"
                onClick={() => void resetWithCode()}
                disabled={busy || !resetCode.trim() || newPassword.length < 8}
              >
                {busy ? "変更中…" : "コードでパスワードを変更"}
              </Button>
            </div>
          </div>
        </div>
      )}

      {message ? (
        <p className="mt-4 rounded-2xl bg-emerald-50 p-4 font-semibold leading-7 text-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-100">
          {message}
        </p>
      ) : null}
      {error ? (
        <p className="mt-4 rounded-2xl bg-rose-50 p-4 font-semibold leading-7 text-rose-900 dark:bg-rose-950/40 dark:text-rose-100">
          {error}
        </p>
      ) : null}
    </Card>
  );
}
