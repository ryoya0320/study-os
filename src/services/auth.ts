import { getSupabaseClient, isSupabaseConfigured } from "./supabase";

export interface AuthUserSummary {
  id: string;
  email: string;
}

export function validateCredentials(email: string, password: string): string | null {
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
    return "メールアドレスの形式を確認してください。";
  }
  if (password.length < 8) return "パスワードは8文字以上にしてください。";
  if (password.length > 128) return "パスワードは128文字以内にしてください。";
  return null;
}

function requireClient() {
  const client = getSupabaseClient();
  if (!client) {
    throw new Error(
      "Supabase接続待ちです。環境変数を設定するまでログインできません。ゲスト学習はそのまま使えます。"
    );
  }
  return client;
}

export async function getCurrentAuthUser(): Promise<AuthUserSummary | null> {
  if (!isSupabaseConfigured) return null;
  const client = requireClient();
  const { data, error } = await client.auth.getUser();
  if (error || !data.user) return null;
  return { id: data.user.id, email: data.user.email ?? "" };
}

export function subscribeAuthUser(
  onChange: (user: AuthUserSummary | null, event?: string) => void
): () => void {
  if (!isSupabaseConfigured) return () => undefined;
  const client = requireClient();
  const { data } = client.auth.onAuthStateChange((event, session) => {
    onChange(
      session?.user ? { id: session.user.id, email: session.user.email ?? "" } : null,
      event
    );
  });
  return () => data.subscription.unsubscribe();
}

export async function signIn(email: string, password: string): Promise<AuthUserSummary> {
  const validation = validateCredentials(email, password);
  if (validation) throw new Error(validation);
  const client = requireClient();
  const { data, error } = await client.auth.signInWithPassword({
    email: email.trim(),
    password
  });
  if (error) {
    throw new Error(
      error.message.toLowerCase().includes("invalid login credentials")
        ? "メールアドレスかパスワードが違います。登録した時のパスワードを確認してください。"
        : `ログインできませんでした：${error.message}`
    );
  }
  if (!data.user) throw new Error("ログイン結果を確認できませんでした。");
  return { id: data.user.id, email: data.user.email ?? email.trim() };
}

export function getEmailRedirectUrl(location: Pick<Location, "origin" | "pathname">): string {
  const pathname = location.pathname.endsWith("/")
    ? location.pathname
    : `${location.pathname}/`;
  return `${location.origin}${pathname}`;
}

export async function signUp(
  email: string,
  password: string
): Promise<{ user: AuthUserSummary | null; needsEmailConfirmation: boolean }> {
  const validation = validateCredentials(email, password);
  if (validation) throw new Error(validation);
  const client = requireClient();
  const { data, error } = await client.auth.signUp({
    email: email.trim(),
    password,
    options: { emailRedirectTo: getEmailRedirectUrl(window.location) }
  });
  if (error) throw new Error(`登録できませんでした：${error.message}`);
  return {
    user: data.user ? { id: data.user.id, email: data.user.email ?? email.trim() } : null,
    needsEmailConfirmation: !data.session
  };
}

export async function resendConfirmationEmail(email: string): Promise<void> {
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
    throw new Error("メールアドレスの形式を確認してください。");
  }
  const client = requireClient();
  const { error } = await client.auth.resend({
    type: "signup",
    email: email.trim(),
    options: { emailRedirectTo: getEmailRedirectUrl(window.location) }
  });
  if (error) throw new Error(`確認メールを再送できませんでした：${error.message}`);
}

export async function sendPasswordResetEmail(email: string): Promise<void> {
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
    throw new Error("メールアドレスの形式を確認してください。");
  }
  const client = requireClient();
  const { error } = await client.auth.resetPasswordForEmail(email.trim(), {
    redirectTo: `${getEmailRedirectUrl(window.location)}#/profile`
  });
  if (error) throw new Error(`パスワード再設定メールを送れませんでした：${error.message}`);
}

export async function updatePassword(password: string): Promise<void> {
  if (password.length < 8) throw new Error("パスワードは8文字以上にしてください。");
  if (password.length > 128) throw new Error("パスワードは128文字以内にしてください。");
  const client = requireClient();
  const { error } = await client.auth.updateUser({ password });
  if (error) throw new Error(`パスワードを変更できませんでした：${error.message}`);
}

export async function resetPasswordWithCode(code: string, password: string): Promise<void> {
  if (password.length < 8) throw new Error("パスワードは8文字以上にしてください。");
  const client = requireClient();
  const { data, error } = await client.functions.invoke("reset-password-once", {
    body: { code: code.trim(), password }
  });
  if (error || !data?.ok) throw new Error("再設定コードが違うか、まだ準備中です。");
}

export async function deleteAccount(password: string): Promise<void> {
  const client = requireClient();
  const {
    data: { user },
    error: userError
  } = await client.auth.getUser();
  if (userError || !user?.email) throw new Error("ログイン状態を確認できませんでした。");

  const { error: reauthError } = await client.auth.signInWithPassword({
    email: user.email,
    password
  });
  if (reauthError) throw new Error("パスワードが正しくありません。");

  const { data, error } = await client.functions.invoke("delete-account", {
    body: { confirm: "DELETE_ACCOUNT" }
  });
  if (error) {
    throw new Error(
      "アカウント削除を実行できませんでした。削除用Edge Functionのデプロイ後に再試行してください。"
    );
  }
  if (!data?.ok) throw new Error("アカウント削除の結果を確認できませんでした。");
  await client.auth.signOut();
}

export async function signOut(): Promise<void> {
  const client = requireClient();
  const { error } = await client.auth.signOut();
  if (error) throw new Error(`ログアウトできませんでした：${error.message}`);
}
