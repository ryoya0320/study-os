# migrations

Study OS の初期マイグレーション雛形です。**未適用・未検証**です。

1. `20261226000100_initial_schema.sql` — テーブル、制約、インデックス
2. `20261226000200_rls_policies.sql` — ヘルパー関数、GRANT、RLS
3. `20261226000300_rpc_functions.sql` — RPC

適用手順と確認項目は [`../README.md`](../README.md) を参照してください。本番DBへ直接実験的に適用しないでください。
