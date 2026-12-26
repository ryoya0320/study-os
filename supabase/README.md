# Supabase（未接続・マイグレーション雛形）

Study OS の Supabase/PostgreSQL 用マイグレーション雛形です。**まだ外部プロジェクトへ接続・適用していません。**既存の公開中「ゼロ勉」にも変更を加えていません。

## 固定方針

- 家庭教師は端末内のルールベース処理です。外部AI API、AI APIキー、従量課金、無料外部APIへの依存は使いません。
- `ai_conversations` / `ai_messages` / `ai_feedback` / `ai_usage` は、端末内家庭教師の履歴・評価・実行集計用です。プロバイダー、モデル、トークン数、料金は保存しません。
- フロントエンドへ置いてよいのは Supabase URL と publishable key（旧 anon key 相当）だけです。
- `service_role` / secret key、DBパスワード、管理用トークンをフロントエンド、GitHub Pages、公開リポジトリへ置きません。
- コミュニティは非公開・招待制、プロフィールとランキングは既定で非公開・不参加です。
- 問題の正解・選択肢の正誤・採点基準は一般ユーザーが直接読めず、RPC経由で扱います。

## ファイル

| ファイル | 内容 |
|---|---|
| `migrations/20261226000100_initial_schema.sql` | 指定25テーブル＋設計書の追加24テーブル、制約、インデックス、`updated_at` トリガー |
| `migrations/20261226000200_rls_policies.sql` | 権限判定ヘルパー、全publicテーブルのRLS有効化、最小権限GRANT、RLSポリシー |
| `migrations/20261226000300_rpc_functions.sql` | 問題取得・採点・復習・集計・友達・招待制グループ・通報・報酬・ランキング・ゼロ勉移行・管理RPC |
| `migrations/20261226000400_community_admin_security.sql` | PHASE 7〜9の目標・チャレンジ・学習ルーム・友達限定メッセージ・ログイン履歴・アカウント申請・システムエラー・バックアップジョブ・問題セット共有・レート制限・画像メタデータ、RLS、コミュニティ/管理RPC |
| `functions/*/README.md` | 特権処理が必要な場合だけ追加するEdge Functionsの位置づけ。外部AI用Functionはありません |

## ローカル適用手順（未検証）

Supabase CLI と Docker が使える環境で、プロジェクト直下から次を実行する想定です。CLIのバージョンにより表示や初期化ファイルが変わるため、実行前に公式ドキュメントと `supabase --help` を確認してください。

```bash
cd ~/workspace/projects/study-os
# supabase/config.toml がない場合だけ。既存ファイルは上書きしないこと
supabase init
supabase start
supabase db reset
```

`supabase db reset` はローカルDBを作り直す破壊的操作です。本番・検証プロジェクトへ向けないでください。

通常のPostgreSQLだけで構文確認する場合は、Supabase Auth の `auth.users` と `auth.uid()` がないため、そのままでは適用できません。検証専用DBに最小スタブを用意するか、Supabase localを使ってください。スタブを本番マイグレーションへ混ぜないでください。

## 適用後の確認項目

少なくとも次を確認してから「適用済み」と扱います。

1. 62テーブルすべてでRLSが有効で、`anon` にテーブル権限がない。
2. 未認証、本人、他人、友達、グループ内、グループ外、ブロック相手、各管理者ロール、期限切れ・剥奪済み管理者でCRUDをテストする。
3. `questions.answer_key` と `question_choices.is_correct` が一般ユーザーへ返らない。
4. `submit_answer` の二重送信で解答・XP・日次集計が二重加算されない。
5. 招待コード原文がDBに保存されず、期限・使用回数・メンバー上限が効く。
6. ランキングに `ranking_opt_in = true` のユーザーだけが出る。
7. 管理RPCが権限なしで失敗し、成功時は `admin_logs` に記録される。
8. ゼロ勉移行で個別解答履歴を捏造せず、同じ `source_hash` の再実行が二重加算にならない。
9. フロント成果物とGit履歴に秘密鍵がない。
10. バックアップから復元できることを検証環境で確認する。

確認用クエリ例:

```sql
select relname, relrowsecurity
from pg_class
where relnamespace = 'public'::regnamespace
  and relkind = 'r'
order by relname;

select grantee, table_name, privilege_type
from information_schema.role_table_grants
where table_schema = 'public' and grantee in ('anon', 'authenticated')
order by grantee, table_name, privilege_type;
```

## 最初の管理者

公開画面や通常RPCから最初のスーパー管理者を作れるようにしません。運用者がSupabase Dashboard / SQL等の管理経路で、対象ユーザーの `profiles` 作成後に明示的に付与します。付与SQLをリポジトリへ実ユーザーID入りで保存しないでください。

## 未実装・未検証

- 実Supabaseプロジェクトへの適用、RLSの立場別自動テスト、負荷・性能確認は未実施です。
- Storageバケットと `storage.objects` ポリシーは未作成です。個人用バケットを公開にしないでください。
- 汎用 `sync_mutations(mutations[])` は、対象別ペイロード・競合規則・サイズ上限を決めるまで未実装です。
- 投稿・コメント・メッセージ・共有・申請等にはRPCレート制限がありますが、問題取得・解答提出・エクスポート等の完全な制限と負荷確認は未検証です。
- 問題セット共有は友達・グループ・招待コード・公開範囲の接続形があります。暗記カード／ノート共有は未実装です。
- 期間別・グループ別ランキング、ミッション進捗の自動更新、バッジ判定は未実装です。
- アカウント削除、データエクスポート、通知送信のEdge FunctionsはREADMEだけです。
- 対象年齢、保護者同意、利用規約、プライバシーポリシー、保持期間、通報対応体制は未確定です。
- ロールバック用SQLは用意していません。本番適用前に検証環境で復旧手順を確認してください。
