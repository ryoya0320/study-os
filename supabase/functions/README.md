# functions

Edge Functions は、家庭教師や外部AI APIのために作りません。家庭教師は端末内ルールベース処理です。

ここには、RPCだけでは扱いにくい特権処理が必要になった場合の雛形だけを置きます。

- `delete-account/` — Auth、DB、Storageをまたぐアカウント削除
- `export-data/` — 大きな個人データのエクスポート
- `admin-action/` — RPCだけでは難しい管理操作
- `import-legacy-file/` — 大きな移行ファイルの検証
- `dispatch-notifications/` — 通知の集約・送信

いずれも現時点ではREADMEのみで、実装済みではありません。秘密鍵をリポジトリへ置かないでください。
