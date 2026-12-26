# Study OS データベース設計書

- 作成日: 2026-12-26
- 状態: **設計のみ。マイグレーションは未作成・未適用**
- DB: Supabase PostgreSQL
- 重要方針: 外部AI APIは使わない。`ai_*` テーブルは、互換性のため名称を残す場合でも、端末内ルールベース家庭教師の履歴・評価・実行集計を表し、AI課金量やトークン数を表さない。

## 1. 共通規約

### 型と命名

- テーブル名・カラム名は `snake_case`、複数形を基本とする。
- 主キーは原則 `uuid` とし、クライアント生成UUIDも受け付ける。集計用の連番が必要な場合だけ `bigint generated always as identity` を併用する。
- 日時は `timestamptz`、日付だけのものは `date`、金額や倍率は `numeric`、可変構造は検証付き `jsonb` を使う。
- 状態値は PostgreSQL enum ではなく `text + CHECK制約` を初期値とし、仕様変更時のマイグレーションを容易にする。
- 全テーブルに原則 `created_at timestamptz not null default now()` を持たせ、更新対象には `updated_at` と楽観ロック用 `version integer not null default 1` を持たせる。
- 削除は、学習履歴や監査ログでは物理削除を避け、`deleted_at` による論理削除を使う。ただし、アカウント削除や個人情報削除では、保持理由がないデータを実際に削除する。
- ユーザー所有データには `user_id uuid not null references profiles(id)` を持たせる。`profiles.id` は `auth.users.id` と一致させる。

### RLSの基本

1. `public` スキーマの全テーブルで RLS を有効化し、ポリシーがない操作は拒否する。
2. `anon` には原則として個人データへの権限を与えない。公開教材も、正解を含むテーブルを直接読ませず、安全な列だけを返すRPC／ビューを使う。
3. `authenticated` は本人の行だけを操作できる。友達・グループ共有は、公開設定と関係をサーバー側で確認した場合だけ許可する。
4. 管理者権限は `admin_roles` を参照するサーバー側関数で判定する。フロントのロール表示やJWT内の自己申告だけを信用しない。
5. `service_role` / secret key はRLSを迂回するため、Edge Functions 等のサーバー側だけで使う。通常の管理操作でも、可能な限り権限検証付きRPCを通す。

### RLS補助関数

次のような `security definer` 関数を用意し、`search_path` を固定して再帰ポリシーを避ける。

```sql
public.current_profile_id() returns uuid
public.has_admin_permission(permission text) returns boolean
public.is_group_member(group_id uuid) returns boolean
public.has_group_role(group_id uuid, roles text[]) returns boolean
public.are_friends(other_user_id uuid) returns boolean
public.is_blocked_between(other_user_id uuid) returns boolean
public.can_view_profile(target_user_id uuid) returns boolean
```

補助関数自体も、引数を偽装して他人の情報を引き出せないよう、戻り値を真偽値や最小限の集計に限定する。

## 2. 指定テーブル

表の「主要カラム」は全カラムではなく、設計上重要なものを示す。`PK` は主キー、`FK` は外部キーである。

| テーブル | 主キー | 主要カラム（型） | 外部キー | 主なインデックス | RLS方針 |
|---|---|---|---|---|---|
| `profiles` | `id uuid` | `username citext unique`, `display_name text`, `avatar_path text`, `school_level text`, `grade smallint`, `target_school text`, `bio text`, `visibility text`, `status text`, `timezone text`, `last_seen_at timestamptz` | `id -> auth.users(id)` | `username`, `status` | 本人は自分の行を読み書きできる。他者は公開範囲・友達・グループ関係を満たす安全な列だけをRPCで取得。`target_school` 等は本人と権限ある管理者のみ |
| `subjects` | `id uuid` | `code text unique`, `name text`, `category text`, `school_level text`, `sort_order integer`, `is_published boolean` | なし | `code`, `(is_published, sort_order)` | 公開済み科目は認証ユーザーが読める。作成・編集・公開は教材管理権限のみ |
| `units` | `id uuid` | `subject_id uuid`, `parent_unit_id uuid`, `code text`, `name text`, `grade_band text`, `sort_order integer`, `is_published boolean` | `subject_id -> subjects`, `parent_unit_id -> units` | `(subject_id, sort_order)`, `parent_unit_id`, `unique(subject_id, code)` | 公開済み単元は読める。編集は教材管理権限のみ |
| `questions` | `id uuid` | `legacy_key text unique`, `subject_id uuid`, `unit_id uuid`, `author_id uuid`, `question_type text`, `grade_band text`, `difficulty smallint`, `prompt jsonb`, `answer_key jsonb`, `explanation text`, `hints jsonb`, `source_id uuid`, `status text`, `version integer`, `published_at timestamptz` | `subject_id -> subjects`, `unit_id -> units`, `author_id -> profiles`, `source_id -> content_sources` | `(subject_id, unit_id, status, difficulty)`, `legacy_key`, `author_id`, `status` | 正解を含むため一般ユーザーの直接SELECTを許可しない。公開問題は正解を除くRPCで取得。本人の下書きと教材管理者だけ直接操作可能 |
| `question_attempts` | `id uuid` | `user_id uuid`, `question_id uuid`, `client_mutation_id uuid unique`, `selected_answer jsonb`, `is_correct boolean`, `score numeric`, `duration_ms integer`, `attempt_source text`, `answered_at timestamptz` | `user_id -> profiles`, `question_id -> questions` | `(user_id, answered_at desc)`, `(user_id, question_id, answered_at desc)`, `question_id` | 本人のみ読み書き。採点結果は原則RPCで確定し、クライアントが `is_correct` を自由に偽装できないようにする |
| `flashcards` | `id uuid` | `owner_id uuid`, `deck_id uuid`, `front text`, `back text`, `front_image_path text`, `back_image_path text`, `tags text[]`, `visibility text`, `status text` | `owner_id -> profiles`, `deck_id -> flashcard_decks` | `(owner_id, updated_at desc)`, `deck_id`, `tags` GIN | 本人のみ。共有デッキは所有者が明示共有し、相手がブロック関係でない場合だけ読める |
| `reviews` | `id uuid` | `user_id uuid`, `target_type text`, `question_id uuid`, `flashcard_id uuid`, `state text`, `level smallint`, `ease_factor numeric`, `interval_days numeric`, `repetitions integer`, `lapses integer`, `due_at timestamptz`, `last_reviewed_at timestamptz`, `last_result text` | `user_id -> profiles`, `question_id -> questions`, `flashcard_id -> flashcards` | `(user_id, due_at)`, 部分一意 `(user_id, question_id)`, 部分一意 `(user_id, flashcard_id)` | 本人のみ。`target_type` と対象IDの組み合わせをCHECK制約で保証する |
| `study_sessions` | `id uuid` | `user_id uuid`, `subject_id uuid`, `client_mutation_id uuid unique`, `started_at timestamptz`, `ended_at timestamptz`, `duration_seconds integer`, `session_type text`, `note text` | `user_id -> profiles`, `subject_id -> subjects` | `(user_id, started_at desc)`, `(user_id, subject_id, started_at desc)` | 本人のみ。終了時刻と所要時間の整合性をCHECK／RPCで検証する |
| `study_plans` | `id uuid` | `user_id uuid`, `title text`, `plan_type text`, `starts_on date`, `ends_on date`, `target_minutes integer`, `goal jsonb`, `status text`, `version integer` | `user_id -> profiles` | `(user_id, starts_on, ends_on)`, `(user_id, status)` | 本人のみ。グループ共有は集計だけを別RPCで返し、計画本文を直接公開しない |
| `test_results` | `id uuid` | `user_id uuid`, `test_type text`, `title text`, `subject_id uuid`, `taken_on date`, `score numeric`, `max_score numeric`, `deviation_value numeric`, `judgement text`, `memo text` | `user_id -> profiles`, `subject_id -> subjects` | `(user_id, taken_on desc)`, `(user_id, subject_id, taken_on desc)` | 本人のみ。志望校判定等の機微な内容を他者へ公開しない |
| `notes` | `id uuid` | `user_id uuid`, `subject_id uuid`, `unit_id uuid`, `title text`, `body text`, `body_format text`, `attachment_paths text[]`, `is_favorite boolean`, `visibility text`, `deleted_at timestamptz` | `user_id -> profiles`, `subject_id -> subjects`, `unit_id -> units` | `(user_id, updated_at desc)`, `(user_id, subject_id)`, 全文検索用GIN | 本人のみを初期値とする。共有は明示設定と相手確認がある場合だけ許可する |
| `achievements` | `id uuid` | `code text unique`, `name text`, `description text`, `icon text`, `criteria jsonb`, `is_published boolean`, `sort_order integer` | なし | `code`, `(is_published, sort_order)` | 公開済み定義は読める。編集は管理権限のみ |
| `user_xp` | `user_id uuid` | `total_xp bigint`, `level integer`, `current_streak integer`, `longest_streak integer`, `last_active_on date`, `updated_at timestamptz` | `user_id -> profiles` | `level`, `total_xp`（ランキング用は任意参加者だけ別集計） | 本人のみ直接読める。XP加算はイベント記録と同一トランザクションのRPCで行う |
| `missions` | `id uuid` | `code text unique`, `title text`, `description text`, `mission_type text`, `period_type text`, `criteria jsonb`, `reward_xp integer`, `starts_at timestamptz`, `ends_at timestamptz`, `is_published boolean` | なし | `(is_published, period_type, starts_at, ends_at)`, `code` | 公開中ミッションは読める。編集は管理権限のみ |
| `user_missions` | `id uuid` | `user_id uuid`, `mission_id uuid`, `period_key text`, `progress numeric`, `target numeric`, `status text`, `completed_at timestamptz`, `reward_claimed_at timestamptz` | `user_id -> profiles`, `mission_id -> missions` | `unique(user_id, mission_id, period_key)`, `(user_id, status)` | 本人のみ。完了と報酬付与はRPCで二重付与を防ぐ |
| `friendships` | `id uuid` | `requester_id uuid`, `addressee_id uuid`, `status text`, `requested_at timestamptz`, `responded_at timestamptz` | `requester_id -> profiles`, `addressee_id -> profiles` | `unique(requester_id, addressee_id)`, `(addressee_id, status)`, `(requester_id, status)` | 当事者だけが読める。申請は本人、承認・拒否は相手、削除は当事者。ブロック中は新規申請不可 |
| `groups` | `id uuid` | `owner_id uuid`, `name text`, `description text`, `visibility text`, `join_policy text`, `member_limit integer`, `status text`, `deleted_at timestamptz` | `owner_id -> profiles` | `(owner_id, status)`, `visibility` | 初期値は非公開・招待制。メンバーだけが詳細を読める。公開グループを将来作る場合も別途審査する |
| `group_members` | `id uuid` | `group_id uuid`, `user_id uuid`, `role text`, `status text`, `joined_at timestamptz`, `left_at timestamptz` | `group_id -> groups`, `user_id -> profiles` | `unique(group_id, user_id)`, `(user_id, status)`, `(group_id, role)` | 本人と同一グループの有効メンバーだけが名簿の安全な列を読める。役割変更はグループ管理者以上 |
| `group_posts` | `id uuid` | `group_id uuid`, `author_id uuid`, `post_type text`, `body text`, `attachment_paths text[]`, `status text`, `edited_at timestamptz`, `deleted_at timestamptz` | `group_id -> groups`, `author_id -> profiles` | `(group_id, created_at desc)`, `(author_id, created_at desc)`, `status` | 有効メンバーだけが読み書きできる。投稿者本人、グループ管理者、権限ある運営だけが非表示・削除できる |
| `notifications` | `id uuid` | `user_id uuid`, `notification_type text`, `title text`, `body text`, `link_path text`, `related_type text`, `related_id uuid`, `read_at timestamptz`, `expires_at timestamptz` | `user_id -> profiles` | `(user_id, read_at, created_at desc)`, `expires_at` | 受信者本人のみ。作成はサーバー側処理または権限検証付きRPCのみ |
| `ai_conversations` | `id uuid` | `user_id uuid`, `mode text`, `title text`, `subject_id uuid`, `unit_id uuid`, `rule_version text`, `sync_enabled boolean`, `last_message_at timestamptz`, `deleted_at timestamptz` | `user_id -> profiles`, `subject_id -> subjects`, `unit_id -> units` | `(user_id, last_message_at desc)`, `(user_id, mode)` | 本人のみ。名称は互換用で、実体は端末内家庭教師のセッション。自由入力文の同期は既定で無効 |
| `ai_usage` | `id uuid` | `user_id uuid`, `feature text`, `rule_version text`, `execution_count integer`, `duration_ms integer`, `result_status text`, `error_code text`, `occurred_on date` | `user_id -> profiles` | `(occurred_on, feature)`, `(user_id, occurred_on)` | 本人は自分の集計、管理者は権限に応じて全体集計を読める。外部AIのトークン数・費用は持たない |
| `admin_roles` | `id uuid` | `user_id uuid`, `role text`, `permissions text[]`, `granted_by uuid`, `granted_at timestamptz`, `expires_at timestamptz`, `revoked_at timestamptz` | `user_id -> profiles`, `granted_by -> profiles` | `unique(user_id, role) where revoked_at is null`, `(user_id, revoked_at)` | 本人は自分の有効ロールを確認できるだけ。付与・剥奪はスーパー管理者権限のRPCのみ |
| `admin_logs` | `id bigint identity` | `admin_user_id uuid`, `action text`, `target_type text`, `target_id text`, `reason text`, `before_data jsonb`, `after_data jsonb`, `request_id uuid`, `created_at timestamptz` | `admin_user_id -> profiles` | `(created_at desc)`, `(admin_user_id, created_at desc)`, `(target_type, target_id)` | 権限ある管理者だけが読める。一般ユーザーと通常管理者は更新・削除できない追記専用 |
| `reports` | `id uuid` | `reporter_id uuid`, `target_type text`, `target_id uuid`, `reason_code text`, `detail text`, `status text`, `assigned_admin_id uuid`, `resolution text`, `resolved_at timestamptz` | `reporter_id -> profiles`, `assigned_admin_id -> profiles` | `(status, created_at)`, `(target_type, target_id)`, `(reporter_id, created_at desc)` | 通報者は自分の通報状態だけ読める。詳細対応は通報管理権限のみ。被通報者へ通報者を開示しない |

## 3. 追加テーブル

| テーブル | 追加理由 | 主キー | 主要カラム（型） | 外部キー | 主なインデックス | RLS方針 |
|---|---|---|---|---|---|---|
| `question_choices` | 選択肢の順序、正誤、解説を問題本体と分けて管理し、正解漏えいを防ぐ | `id uuid` | `question_id uuid`, `choice_key text`, `body text`, `is_correct boolean`, `sort_order integer`, `explanation text` | `question_id -> questions` | `unique(question_id, choice_key)`, `(question_id, sort_order)` | 一般ユーザーの直接SELECT不可。問題取得RPCが `is_correct` を除いて返す |
| `question_sets` | 模擬試験、単元セット、共有セットを表す | `id uuid` | `owner_id uuid`, `title text`, `description text`, `set_type text`, `visibility text`, `status text` | `owner_id -> profiles` | `(owner_id, updated_at desc)`, `(status, visibility)` | 本人、共有先、公開セットの閲覧者だけ。編集は所有者または教材管理者 |
| `question_set_items` | セット内の問題順序と配点を表す | `id uuid` | `question_set_id uuid`, `question_id uuid`, `sort_order integer`, `points numeric` | `question_set_id -> question_sets`, `question_id -> questions` | `unique(question_set_id, question_id)`, `(question_set_id, sort_order)` | 親セットを読める人だけ。問題の正解は含めない |
| `question_bookmarks` | お気に入り問題を解答履歴と分ける | `id uuid` | `user_id uuid`, `question_id uuid`, `memo text` | `user_id -> profiles`, `question_id -> questions` | `unique(user_id, question_id)`, `(user_id, created_at desc)` | 本人のみ |
| `user_question_progress` | ゼロ勉の集計移行と、問題ごとの累計を保持する | `id uuid` | `user_id uuid`, `question_id uuid`, `attempts integer`, `correct_count integer`, `level smallint`, `last_wrong boolean`, `last_answered_at timestamptz`, `source text` | `user_id -> profiles`, `question_id -> questions` | `unique(user_id, question_id)`, `(user_id, level)` | 本人のみ。更新は採点RPCまたは移行RPCを通す |
| `daily_study_stats` | 日別集計とゼロ勉の日別記録を、実セッションと混同せず保持する | `id uuid` | `user_id uuid`, `study_date date`, `solved_count integer`, `correct_count integer`, `duration_seconds integer null`, `source text` | `user_id -> profiles` | `unique(user_id, study_date, source)`, `(user_id, study_date desc)` | 本人のみ。移行データは `source='zero-study-import'` 等で区別する |
| `flashcard_decks` | 英単語帳、漢字帳、自作デッキをまとめる | `id uuid` | `owner_id uuid`, `title text`, `description text`, `deck_type text`, `visibility text`, `status text` | `owner_id -> profiles` | `(owner_id, updated_at desc)`, `(visibility, status)` | 本人と明示共有先のみ。公式デッキは公開済みだけ読める |
| `study_tasks` | 計画内の個別タスクと達成状態を管理する | `id uuid` | `user_id uuid`, `plan_id uuid`, `subject_id uuid`, `title text`, `scheduled_on date`, `estimated_minutes integer`, `actual_minutes integer`, `status text`, `sort_order integer` | `user_id -> profiles`, `plan_id -> study_plans`, `subject_id -> subjects` | `(user_id, scheduled_on, status)`, `(plan_id, sort_order)` | 本人のみ |
| `note_tags` | ノートのタグ定義を正規化する | `id uuid` | `user_id uuid`, `name text`, `color text` | `user_id -> profiles` | `unique(user_id, name)` | 本人のみ |
| `note_tag_links` | ノートとタグの多対多を表す | `id uuid` | `note_id uuid`, `tag_id uuid` | `note_id -> notes`, `tag_id -> note_tags` | `unique(note_id, tag_id)`, `tag_id` | 親ノートの所有者だけ |
| `user_achievements` | バッジ定義とユーザーの獲得状態を分ける | `id uuid` | `user_id uuid`, `achievement_id uuid`, `progress numeric`, `unlocked_at timestamptz` | `user_id -> profiles`, `achievement_id -> achievements` | `unique(user_id, achievement_id)`, `(user_id, unlocked_at desc)` | 本人のみ。公開範囲を許可した場合だけ安全な集計を返す |
| `xp_events` | XP加算理由を監査し、二重付与を防ぐ | `id uuid` | `user_id uuid`, `event_type text`, `source_type text`, `source_id text`, `xp_delta integer`, `idempotency_key text unique`, `occurred_at timestamptz` | `user_id -> profiles` | `(user_id, occurred_at desc)`, `idempotency_key` | 本人は自分の履歴を読める。作成はサーバー側RPCのみ |
| `blocks` | 友達申請、投稿閲覧、メッセージを止める | `id uuid` | `blocker_id uuid`, `blocked_id uuid`, `reason text`, `created_at timestamptz` | `blocker_id -> profiles`, `blocked_id -> profiles` | `unique(blocker_id, blocked_id)`, `(blocked_id, blocker_id)` | ブロックした本人だけが一覧を読める。相手へ理由を開示しない |
| `group_invites` | 招待制グループの期限付き招待を管理する | `id uuid` | `group_id uuid`, `created_by uuid`, `invite_code_hash text`, `expires_at timestamptz`, `max_uses integer`, `used_count integer`, `revoked_at timestamptz` | `group_id -> groups`, `created_by -> profiles` | `invite_code_hash unique`, `(group_id, expires_at)` | グループ管理者だけが管理できる。招待コード原文は保存しない |
| `post_comments` | グループ投稿へのコメントと応援を分ける | `id uuid` | `post_id uuid`, `author_id uuid`, `body text`, `status text`, `deleted_at timestamptz` | `post_id -> group_posts`, `author_id -> profiles` | `(post_id, created_at)`, `(author_id, created_at desc)` | 親投稿を読める有効メンバーだけ。ブロック関係では表示しない |
| `ai_messages` | 家庭教師セッション内の入力・応答を分けて保存する | `id uuid` | `conversation_id uuid`, `role text`, `mode text`, `content text`, `structured_result jsonb`, `rule_version text`, `created_at timestamptz` | `conversation_id -> ai_conversations` | `(conversation_id, created_at)` | 親セッションの所有者だけ。自由入力文は同期既定オフ、保持期間を設定する |
| `ai_feedback` | 家庭教師の回答評価と不具合報告を受ける | `id uuid` | `user_id uuid`, `message_id uuid`, `rating smallint`, `reason_code text`, `comment text`, `status text` | `user_id -> profiles`, `message_id -> ai_messages` | `(status, created_at)`, `(message_id)`, `(user_id, created_at desc)` | 本人は自分の評価、管理者は集計と対応に必要な範囲だけ読める |
| `tutor_templates` | テンプレート問題生成と解説ルールを版管理する | `id uuid` | `code text`, `version integer`, `subject_id uuid`, `unit_id uuid`, `template_type text`, `definition jsonb`, `status text`, `created_by uuid` | `subject_id -> subjects`, `unit_id -> units`, `created_by -> profiles` | `unique(code, version)`, `(subject_id, unit_id, status)` | 公開済み定義は端末内生成用に読める。編集・公開は教材管理権限のみ。定義に秘密情報を入れない |
| `system_settings` | 機能停止、家庭教師ルール版、制限値等を管理する | `key text` | `value jsonb`, `is_public boolean`, `description text`, `updated_by uuid`, `updated_at timestamptz` | `updated_by -> profiles` | `is_public` | `is_public=true` の安全な設定だけ読める。変更はシステム設定権限のRPCのみ |
| `user_privacy_settings` | 公開範囲、ランキング参加、通知、家庭教師履歴同期を分ける | `user_id uuid` | `profile_visibility text`, `ranking_opt_in boolean`, `share_study_summary boolean`, `tutor_history_sync boolean`, `notification_preferences jsonb` | `user_id -> profiles` | `ranking_opt_in` 部分インデックス | 本人のみ。初期値は非公開、ランキング不参加、履歴同期オフ |
| `announcements` | お知らせ、メンテナンス、バナーを管理する | `id uuid` | `title text`, `body text`, `announcement_type text`, `starts_at timestamptz`, `ends_at timestamptz`, `is_published boolean`, `created_by uuid` | `created_by -> profiles` | `(is_published, starts_at, ends_at)` | 公開期間中のお知らせだけ読める。編集は管理権限のみ |
| `legacy_imports` | ゼロ勉等の移行を冪等にし、由来を追跡する | `id uuid` | `user_id uuid`, `source text`, `source_hash text`, `record_count integer`, `status text`, `imported_at timestamptz`, `summary jsonb` | `user_id -> profiles` | `unique(user_id, source, source_hash)`, `(user_id, imported_at desc)` | 本人のみ。移行RPCが作成し、同じハッシュの再実行を止める |
| `sync_mutations` | オフライン同期の二重送信と競合を追跡する | `id uuid` | `user_id uuid`, `client_mutation_id uuid`, `entity_type text`, `entity_id uuid`, `operation text`, `payload_hash text`, `status text`, `applied_at timestamptz` | `user_id -> profiles` | `unique(user_id, client_mutation_id)`, `(user_id, applied_at desc)` | 本人のみ。保持期間を過ぎた成功記録は集計後に削除できる |
| `content_sources` | 問題・教材の出典と利用許諾を管理する | `id uuid` | `name text`, `source_type text`, `url text`, `license_note text`, `rights_status text`, `reviewed_by uuid`, `reviewed_at timestamptz` | `reviewed_by -> profiles` | `rights_status`, `name` | 教材管理者だけが詳細を編集できる。一般ユーザーには必要な出典表示だけを返す |

### 追加しないもの

- `ai_provider_settings`: 外部AI APIを使わないため作らない。
- AI APIキー、モデル料金、トークン単価を保存するテーブル: 作らない。
- 公開プロフィールを前提にした検索用テーブル: 初期版では作らない。

## 4. 主なリレーション

```mermaid
erDiagram
    profiles ||--o{ question_attempts : answers
    subjects ||--o{ units : contains
    units ||--o{ questions : contains
    questions ||--o{ question_choices : has
    questions ||--o{ question_attempts : attempted
    profiles ||--o{ reviews : reviews
    questions ||--o{ reviews : reviewed
    flashcards ||--o{ reviews : reviewed
    profiles ||--o{ study_sessions : studies
    profiles ||--o{ study_plans : plans
    study_plans ||--o{ study_tasks : contains
    profiles ||--o{ notes : writes
    profiles ||--o{ friendships : requests
    groups ||--o{ group_members : has
    groups ||--o{ group_posts : contains
    profiles ||--o{ ai_conversations : uses
    ai_conversations ||--o{ ai_messages : contains
    profiles ||--o{ reports : reports
    profiles ||--o{ admin_roles : granted
```

## 5. 問題データと正解の秘匿

`questions.answer_key` と `question_choices.is_correct` は、一般ユーザーが Data API で直接読めないようにする。

- 問題取得RPCは、問題文、選択肢、単元、難易度、ヒントのうち公開してよい情報だけを返す。
- 解答提出RPCは、サーバー側で正解と照合し、`question_attempts`、`user_question_progress`、`reviews`、XPイベントを同一トランザクションで更新する。
- 記述問題は、模範解答と採点基準を提出前には返さない。端末内採点補助で使うキーワード等は、提出後の自己チェック用に限定する。
- ゲスト用に端末へ同梱する問題は、正解を完全には隠せない。ランキングや報酬の厳密判定には使わない。

## 6. 集計と性能

- ホーム画面は `daily_study_stats`、`user_xp`、`reviews` の期限件数、直近の弱点集計を組み合わせる。
- 科目別・単元別正答率は、試行回数が少ない場合に不安定なため、件数を必ず併記する。
- `question_attempts` と `ai_usage` が大きくなったら、月単位のパーティションや日次集計への移行を検討する。初期版から過剰に分割しない。
- 全文検索は `notes` と公開教材に限定し、他人の非公開ノートが検索結果や件数から漏れないようRLSと組み合わせる。
- 画像はDBに直接入れず、Supabase Storage の非公開バケットへ置き、DBにはパスだけを保存する。表示時は期限付きURLを使う。

## 7. Storageバケット案

| バケット | 公開範囲 | 用途 | 制御 |
|---|---|---|---|
| `avatars` | 非公開を初期値 | プロフィール画像 | 本人だけアップロード。表示範囲はプロフィール公開設定に従う |
| `note-attachments` | 非公開 | ノート画像・資料 | 所有者だけ。ファイル形式と容量を制限 |
| `flashcard-images` | 非公開 | 暗記カード画像 | 所有者と明示共有先だけ |
| `group-attachments` | 非公開 | グループ投稿添付 | 有効メンバーだけ |
| `public-assets` | 公開 | 公式教材の図、バッジ画像等 | 管理者だけアップロード。個人情報を置かない |

## 8. 削除・保持・バックアップ

- アカウント削除時は、プロフィール、学習記録、ノート、家庭教師履歴、Storageオブジェクトを削除対象として列挙し、完了状態を追跡する。
- グループ投稿等、他者との関係があるデータは、削除方法と匿名化の要否を利用規約と合わせて決める。
- `admin_logs` は監査目的で保持するが、個人情報を過剰に複製しない。`before_data` / `after_data` には必要最小限の差分だけを入れる。
- 家庭教師の自由入力文は保持期間を短くし、集計用 `ai_usage` と分ける。
- バックアップはプランの自動機能だけに依存せず、マイグレーション、教材マスタ、設定の復旧手順を別途用意する。復元テストをしていないバックアップは、復旧可能とは扱わない。

## 9. マイグレーション方針

1. テーブル、制約、インデックス、RLS、RPCをSQLマイグレーションで管理する。
2. RLSポリシーは、本人、他人、友達、グループメンバー、ブロック相手、管理者、未認証の各立場で自動テストする。
3. 問題マスタの投入は、出典と権利状態を確認したデータだけを対象にする。
4. ゼロ勉の180問を取り込む場合は `legacy_key` を付け、既存アプリのファイルは変更しない。
5. 本番へ適用する前に、検証環境でマイグレーション、ロールバック方針、既存データへの影響を確認する。
