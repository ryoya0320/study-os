# delete-account

ログイン中ユーザー本人のアカウント削除用Edge Functionです。

- `Authorization` のJWTから本人を特定します。
- リクエスト本文に `{ "confirm": "DELETE_ACCOUNT" }` が必要です。
- フロント側では削除前に現在のパスワードで再認証します。
- `SUPABASE_SERVICE_ROLE_KEY` はEdge Functionの環境変数だけに置き、フロントやリポジトリへ入れません。
- Authユーザー削除により、外部キーで `ON DELETE CASCADE` になっている個人データも削除されます。
- Storageオブジェクトや監査ログなど、保持・匿名化方針が別途必要なものは運用方針に合わせて確認してください。

デプロイ後に、テスト用アカウントで削除と再ログイン不可を確認してから本番有効化として扱います。
