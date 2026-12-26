# Study OS API設計書

- 作成日: 2026-12-26
- 状態: **設計のみ。APIは未実装**
- 重要方針: 外部AI APIは使わない。家庭教師、テンプレート問題生成、弱点分析、学習計画、採点補助は原則としてブラウザ内の決定的処理であり、AI課金やAPIキーを必要としない。

## 1. APIの分け方

| 種類 | 用途 | 例 |
|---|---|---|
| Supabase Data API | RLSで守れる本人の通常CRUD | ノート、計画、タスク、暗記カード、設定 |
| PostgreSQL RPC | 正解秘匿、採点、集計、権限付き操作、複数テーブル更新 | 問題取得、解答提出、ダッシュボード集計、友達申請、グループ参加、管理操作 |
| Supabase Storage API | 画像・添付ファイル | アバター、ノート添付、暗記カード画像 |
| Edge Functions | 特権処理や外部連携が本当に必要な場合だけ | アカウント削除、データエクスポート、管理操作の補助、通知送信 |
| 端末内サービス | 家庭教師と学習支援 | 解説、ヒント、テンプレート生成、弱点分析、計画作成 |

Edge Functions は家庭教師のために必須ではない。`ai-chat`、`generate-question`、`grade-answer`、`analyze-learning` を外部AI呼び出し用エンドポイントとして作らない。同等の処理は端末内サービスとして実装する。

## 2. 共通仕様

### 認証

- ログイン済みリクエストは、Supabase Auth のアクセストークンを `Authorization: Bearer <token>` で送る。
- ブラウザには publishable key（旧 anon key 相当）だけを置く。これは秘密鍵ではないため、RLSと最小権限が必須である。
- `service_role` / secret key はブラウザ、GitHub Pages、公開リポジトリに置かない。
- ゲストのローカル学習はAPI認証を必要としない。同期、コミュニティ、管理機能はログイン必須とする。
- 管理者APIは、ログイン済みであることに加え、`admin_roles` の有効な権限をサーバー側で確認する。

### リクエストIDと冪等性

- クライアントは各リクエストに `X-Request-Id: <uuid>` を付けられる。サーバーはエラーとログに同じIDを残す。
- 作成・提出・報酬付与・同期などの再送され得る操作には `client_mutation_id` または `idempotency_key` を必須とする。
- 同じ冪等キーの再送では、新規作成せず、既に確定した結果を返す。内容が異なる同じキーは `409 IDEMPOTENCY_CONFLICT` とする。
- オフライン同期は小さなバッチに分け、部分成功を項目ごとに返す。全体を失敗として再送し、二重登録しない。

### ページング

- 一覧APIはカーソル方式を基本とし、`limit` の上限を設ける。
- レスポンス例:

```json
{
  "items": [],
  "next_cursor": null
}
```

- 並び順は `created_at` と `id` 等で安定させる。個人データの総件数を他者へ漏らさない。

### エラー形式

RPCとEdge Functionsでは、可能な範囲で次の形に統一する。

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "入力内容を確認してください。",
    "details": [
      { "field": "title", "reason": "required" }
    ],
    "request_id": "00000000-0000-4000-8000-000000000000"
  }
}
```

| HTTP | コード例 | 意味 |
|---|---|---|
| 400 | `VALIDATION_ERROR` | 入力形式・値が不正 |
| 401 | `UNAUTHENTICATED` | ログインが必要、またはトークンが無効 |
| 403 | `FORBIDDEN` | 本人・メンバー・管理者権限がない |
| 404 | `NOT_FOUND` | 存在しない、または権限上見せられない |
| 409 | `CONFLICT` / `IDEMPOTENCY_CONFLICT` | 競合、二重申請、版の不一致 |
| 413 | `PAYLOAD_TOO_LARGE` | 本文・添付・同期バッチが大きすぎる |
| 422 | `UNPROCESSABLE` | 形式は正しいが業務ルール上処理できない |
| 429 | `RATE_LIMITED` | 短時間の操作回数が多すぎる |
| 500 | `INTERNAL_ERROR` | サーバー側の予期しないエラー |
| 503 | `SERVICE_UNAVAILABLE` | 一時停止、メンテナンス、依存サービス障害 |

エラーメッセージにSQL、秘密情報、他人の個人情報、正解データを含めない。

## 3. Data APIで扱うもの

RLSで本人の行だけに限定できる通常操作は Data API を使う。

| 対象 | 操作 | 制約 |
|---|---|---|
| `profiles` | 自分のプロフィール取得・更新 | 他者表示は安全な列だけをRPCで取得。`status` や管理項目は本人が変更不可 |
| `notes` / `note_tags` | 作成、取得、更新、論理削除 | 本人のみ。添付パスは自分のStorage領域だけ |
| `study_plans` / `study_tasks` | 作成、取得、更新、削除 | 本人のみ。版番号で競合を検出 |
| `flashcards` / `flashcard_decks` | 作成、取得、更新、削除 | 本人と明示共有先のみ |
| `test_results` | 作成、取得、更新、削除 | 本人のみ |
| `user_privacy_settings` | 取得、更新 | 本人のみ。初期値は非公開・ランキング不参加 |
| `notifications` | 一覧取得、既読化 | 作成はサーバー側のみ |
| `group_posts` / `post_comments` | 有効メンバーの投稿・取得 | ブロック、文字数、投稿頻度、通報状態をサーバー側でも確認 |

直接操作させないもの:

- `questions.answer_key`、`question_choices.is_correct`
- `admin_roles`、`admin_logs`
- XP残高、ミッション報酬、ランキング集計
- 他人のプロフィール詳細、学習記録、家庭教師履歴
- システム設定の変更

## 4. RPC設計

RPC名は案であり、実装時にマイグレーションで確定する。

### 4.1 教材・問題

#### `get_catalog(p_school_level text)`

入力:

```json
{ "p_school_level": "junior_high" }
```

出力: 公開済み科目、単元、問題数、難易度分布。正解や非公開教材は含めない。

#### `get_question_batch(...)`

入力例:

```json
{
  "subject_id": "uuid",
  "unit_ids": ["uuid"],
  "difficulty_min": 1,
  "difficulty_max": 3,
  "question_types": ["multiple_choice"],
  "limit": 10,
  "exclude_question_ids": [],
  "purpose": "practice"
}
```

出力例:

```json
{
  "batch_id": "uuid",
  "questions": [
    {
      "id": "uuid",
      "subject_id": "uuid",
      "unit_id": "uuid",
      "question_type": "multiple_choice",
      "difficulty": 2,
      "prompt": { "text": "問題文" },
      "choices": [
        { "key": "a", "body": "選択肢1" },
        { "key": "b", "body": "選択肢2" }
      ],
      "hints": ["段階ヒント1"]
    }
  ]
}
```

- 正解、採点基準、選択肢の正誤は含めない。
- `limit` には上限を設け、全問題を一度に抜き出せないようにする。
- 模擬試験では、開始後に問題セットを固定し、再読み込みで問題が変わらないようにする。

#### `submit_answer(...)`

入力例:

```json
{
  "client_mutation_id": "uuid",
  "question_id": "uuid",
  "answer": { "choice_key": "b" },
  "duration_ms": 42000,
  "answered_at": "2026-12-26T12:00:00+09:00",
  "source": "online_practice"
}
```

出力例:

```json
{
  "attempt_id": "uuid",
  "is_correct": true,
  "score": 1,
  "correct_answer": { "choice_key": "b" },
  "explanation": "解説",
  "next_review_at": "2026-12-27T12:00:00+09:00",
  "xp_delta": 10
}
```

サーバー側処理:

1. ログイン本人であることを確認する。
2. `client_mutation_id` の重複を確認する。
3. 正解と照合する。
4. `question_attempts`、`user_question_progress`、`reviews`、`daily_study_stats`、`xp_events`、`user_xp` を整合的に更新する。
5. 記述問題は、決定的に採点できる部分と自己チェック部分を分けて返す。生成AIによる添削結果を装わない。

### 4.2 復習・分析

| RPC | 入力 | 出力 | 備考 |
|---|---|---|---|
| `get_review_queue(limit, cursor)` | 件数、カーソル | 期限到来の問題・カード | 正解は提出前には含めない |
| `record_review_result(...)` | 対象、結果、冪等キー | 次回復習日時、レベル | 間隔計算はサーバーと端末で同じルール版を使う |
| `get_dashboard_summary(timezone)` | タイムゾーン | 今日／週間／月間、連続日数、復習件数、目標達成率 | 本人の集計だけ |
| `get_weakness_summary(range)` | 期間 | 科目・単元別の試行回数、正答率、直近変化、判定可否 | 試行回数が少ない場合は断定しない |
| `get_study_calendar(year, month, timezone)` | 年月、タイムゾーン | 日別学習量、予定、テスト日 | 個人データは本人のみ |

### 4.3 計画・ミッション・XP

| RPC | 用途 | 冪等性 |
|---|---|---|
| `complete_study_task(task_id, actual_minutes, client_mutation_id)` | タスク完了と実績記録 | 必須 |
| `claim_mission_reward(user_mission_id, idempotency_key)` | ミッション報酬付与 | 必須。二重付与不可 |
| `get_my_achievements()` | バッジと進捗取得 | 読み取りのみ |
| `get_ranking(period, scope)` | 任意参加者だけのランキング | 実名・学校名を返さない |

### 4.4 友達・グループ・通報

| RPC | 入力 | サーバー側確認 |
|---|---|---|
| `request_friendship(target_user_id)` | 相手IDまたは招待コード | ブロック、重複申請、申請頻度 |
| `respond_friendship(friendship_id, action)` | 承認／拒否 | 本人が申請の受信者であること |
| `block_user(target_user_id)` | 相手ID | 既存友達関係の解除、申請・表示の停止 |
| `create_group(name, description)` | グループ情報 | 初期値は非公開・招待制、作成頻度 |
| `create_group_invite(group_id, expires_at, max_uses)` | 招待条件 | グループ管理者権限。コード原文は一度だけ返す |
| `join_group_with_invite(invite_code)` | 招待コード | 期限、回数、ブロック、メンバー上限 |
| `report_content(target_type, target_id, reason_code, detail)` | 通報内容 | 重複通報、文字数、頻度。通報者を被通報者へ開示しない |

### 4.5 移行・同期

#### `import_zero_study(payload, source_hash, client_mutation_id)`

入力は、ゼロ勉の `answers` と `days` を検証可能な形に変換したものとする。

- `legacy_key` で問題を対応付ける。
- 個々の解答履歴を捏造せず、`user_question_progress`、`reviews`、`daily_study_stats` へ集計として取り込む。
- `legacy_imports` の一意制約で同じデータの再取り込みを防ぐ。
- 既存記録がある場合は保守的に統合し、結果件数と競合件数を返す。
- ペイロードサイズ、問題キー、数値範囲、日付をサーバー側で検証する。

#### `sync_mutations(mutations[])`

- オフライン中の作成・更新をまとめて送る。
- 各項目に `client_mutation_id`、対象、操作、版番号、ペイロードハッシュを含める。
- 項目ごとに `applied`、`duplicate`、`conflict`、`rejected` を返す。
- 採点、XP、報酬、管理操作は通常同期の対象にせず、専用RPCを通す。

## 5. 端末内家庭教師サービス

次の関数はネットワークAPIではなく、フロントエンド内の型付きサービスとして設計する。外部AI API、APIキー、従量課金を使わない。

### `explainQuestion(input)`

入力: 問題、単元、ユーザーの解答、正解、解説、ヒント段階。  
出力: 解法ステップ、公式、よくある間違い、次に復習する単元。  
制約: 教材にない内容を捏造しない。根拠がなければ「解説データがありません」と返す。

### `getHint(input)`

入力: 問題ID、現在のヒント段階。  
出力: 次の段階ヒント、残り段階数。  
制約: 最終段階まで正解を直接出さない設定を選べる。

### `generateTemplateQuestion(input)`

入力例:

```json
{
  "template_code": "math-linear-equation-basic",
  "difficulty": 2,
  "seed": "user-selected-or-random-seed"
}
```

出力例:

```json
{
  "template_code": "math-linear-equation-basic",
  "rule_version": "1.0.0",
  "question_type": "calculation",
  "prompt": { "text": "2x + 3 = 11 を解きなさい。" },
  "choices": [],
  "correct_answer": { "value": "4" },
  "explanation": "両辺から3を引くと2x=8、したがってx=4です。"
}
```

検証:

- 選択肢の重複、正解の欠落、ゼロ除算、範囲外の数値、解説との不整合を検出する。
- 検証に失敗した生成結果は表示・保存しない。
- テンプレート定義は `tutor_templates` またはアプリ同梱データで版管理する。

### `gradeAnswerLocally(input)`

- 選択式、正誤、穴埋め、計算は決定的に採点する。
- 記述は、必須キーワード、禁止表現、文字数、段落構成、模範解答の観点をチェックする。
- 出力は「採点補助」であり、正式な得点や人間の添削と同等とは表示しない。

### `analyzeWeakness(input)`

入力: 科目・単元別の試行回数、正答率、直近変化、復習期限、解答時間。  
出力: 優先単元、根拠、推奨する次の練習、判定材料が不足している単元。  
制約: 少ない試行回数、古い記録、移行集計だけから能力を断定しない。

### `buildStudyPlan(input)`

入力: 目標日、使える時間、科目配分、苦手単元、復習期限、既存予定。  
出力: 日別タスク、科目、推定時間、優先理由。  
制約: 睡眠や休憩を削る計画を作らない。実行不可能な量は警告し、減らす候補を示す。

### `buildMockExam(input)`

入力: 科目、単元、難易度配分、問題数、制限時間。  
出力: 既存問題とテンプレート問題の組み合わせ、配点、採点基準。  
制約: 出典や権利が不明な過去問を含めない。

### `searchTutorHelp(input)`

入力: 科目、単元、キーワード。  
出力: 解説、公式、類題、復習先への案内。  
制約: 自由文へ何でも答える生成AIではない。該当がなければ分からないと返す。

### 利用記録

- 家庭教師の実行回数、機能、ルール版、処理時間、成功／失敗を集計できる。
- 自由入力文は既定でサーバーへ送らず、同期もしない。
- トークン数、AIモデル料金、外部API費用は存在しないため記録しない。
- 将来ブラウザ内ローカルLLMを任意機能として検証する場合も、標準のルールベース機能を置き換えず、ダウンロード容量、端末性能、ライセンス、iPhone制約を別途評価する。

## 6. Edge Functions（必要な場合のみ）

Edge Functions は、家庭教師やAI課金回避のために必須ではない。次のような特権処理が必要になった場合だけ追加する。

| 関数案 | 用途 | 認証・権限 | 備考 |
|---|---|---|---|
| `delete-account` | Authユーザーと関連データ、Storageの削除調整 | 本人確認、管理者は別権限 | 削除対象と完了状態を記録する |
| `export-data` | 大きな個人データのエクスポート生成 | 本人のみ | 期限付きダウンロード、生成頻度制限 |
| `admin-action` | RPCだけでは難しい管理操作 | 管理権限をサーバー側で再検証 | 操作ログ必須 |
| `import-legacy-file` | 大きな移行ファイルの検証 | 本人のみ | 小さい移行はRPCで足りる |
| `dispatch-notifications` | 通知の集約・送信 | サーバー内部または管理権限 | 外部送信サービスを使う場合は費用と個人情報を別途評価 |

Edge Functions を使う場合の原則:

- CORS許可オリジンは本番と検証環境の実URLに限定する。ただしCORSは認証の代替ではない。
- リクエスト本文のサイズ、形式、権限を関数内でも検証する。
- `service_role` / secret key はSecretsに置き、ログやレスポンスへ出さない。
- タイムアウト、再試行、冪等性を設計し、途中失敗で二重処理しない。
- 関数が不要な処理は、無理にEdge Functionsへ移さない。

## 7. レート制限と乱用対策

初期値は運用しながら調整する。制限値は `system_settings` 等で変更できるようにし、コードへ固定しすぎない。

| 対象 | 初期案 | 理由 |
|---|---|---|
| 問題バッチ取得 | 1回最大50問、短時間の連続取得を制限 | 正解秘匿と教材の大量取得防止 |
| 解答提出 | 通常の学習速度を妨げない範囲で分単位制限 | 自動送信と報酬不正の抑制 |
| 友達申請 | 1日20件程度 | スパム防止 |
| グループ作成 | 1日5件程度 | 乱立防止 |
| 投稿・コメント | 分単位と日単位の上限 | スパム、荒らし防止 |
| 通報 | 同一対象への重複制限 | 通報の悪用防止 |
| 同期バッチ | 1回最大100 mutation、本文サイズ上限 | DB負荷と二重送信対策 |
| エクスポート | 1日数回まで | 個人データ抽出と負荷対策 |
| 管理操作 | 操作種別ごとに制限、重要操作は再認証検討 | 誤操作と侵害時の被害抑制 |

家庭教師は端末内処理のため、外部API費用を理由とするクォータは不要である。ただし、テンプレート生成の大量保存や同期には通常の保存制限を設ける。

## 8. Realtimeと通知

- グループ投稿や通知の即時反映が必要な場合だけ Supabase Realtime を使う。
- Realtime購読にもRLSを適用し、非公開グループや他人の通知を受け取れないようにする。
- プッシュ通知は、端末許可、配信サービス、費用、未成年者への通知頻度を評価してから導入する。初期版はアプリ内通知を基本とする。

## 9. バージョニングと互換性

- RPCとEdge Functionsの入力・出力は、破壊的変更を避ける。必要な場合は新しい関数名または版番号を用意する。
- 家庭教師ルールとテンプレートには `rule_version` を付け、古い記録を再解釈できるようにする。
- クライアントが古い場合に備え、最低対応バージョンと更新案内を用意する。学習中・試験中に強制更新しない。
- API仕様は実装と同時にテストし、未実装のエンドポイントを完成済みとして文書化しない。
