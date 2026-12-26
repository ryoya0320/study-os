import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL?.trim();
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY?.trim();

export const isSupabaseConfigured = Boolean(supabaseUrl && supabaseAnonKey);

let client: SupabaseClient | null = null;

/**
 * 環境変数がある時だけ初期化します。
 * ここで使うのは公開前提の anon key のみです。service_role キーは
 * フロントエンドへ置きません。家庭教師は端末内ルールベースが標準で、
 * 外部AI API・APIキー購入・従量課金は使いません。
 */
export function getSupabaseClient(): SupabaseClient | null {
  if (!isSupabaseConfigured) return null;
  client ??= createClient(supabaseUrl as string, supabaseAnonKey as string);
  return client;
}

export const supabaseSetupSteps = [
  "Supabaseでプロジェクトを作成する",
  ".env.exampleをコピーして.envを作る",
  "VITE_SUPABASE_URLとVITE_SUPABASE_ANON_KEYを設定する",
  "supabase/migrationsのSQLを適用し、RLSを有効化する",
  "家庭教師は端末内ルールベースを使い、外部AI APIや課金は使わない"
] as const;
