import { useEffect, useState } from "react";
import { Button, Card } from "../common";
import {
  getCurrentAuthUser,
  isSupabaseConfigured,
  resendConfirmationEmail,
  signIn,
  signOut,
  signUp,
  subscribeAuthUser,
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
    const unsubscribe = subscribeAuthUser((current) => {
      if (mounted) setUser(current);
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
          <Button className="mt-4" variant="secondary" onClick={logout} disabled={busy}>
            {busy ? "処理中…" : "ログアウト"}
          </Button>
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
            <p className="text-sm leading-6 text-slate-500 dark:text-slate-400">
              再送はメールアドレス欄だけ入力すれば押せます。短時間に何度も押すと送信制限にかかる場合があります。
            </p>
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
