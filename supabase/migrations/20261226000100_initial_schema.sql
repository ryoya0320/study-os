-- Study OS initial schema (draft; not applied)
-- Requires Supabase Auth (auth.users). Do not apply directly to production
-- without reviewing docs/DATABASE.md, docs/API.md and docs/SECURITY.md.
-- AI policy: no external AI API, API key, token billing or paid AI service.
-- ai_* tables store only on-device rule-based tutor history/evaluation/aggregates.

create extension if not exists pgcrypto;
create extension if not exists citext;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username public.citext unique,
  display_name text not null default '',
  avatar_path text,
  school_level text check (school_level is null or school_level in ('elementary','junior_high','high_school','university_entrance','other')),
  grade smallint check (grade is null or grade between 1 and 12),
  target_school text,
  bio text check (bio is null or char_length(bio) <= 500),
  visibility text not null default 'private' check (visibility in ('private','friends','group','public')),
  status text not null default 'active' check (status in ('active','suspended','deleted')),
  timezone text not null default 'Asia/Tokyo',
  last_seen_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (username is null or username::text ~ '^[A-Za-z0-9_]{3,32}$'),
  check (char_length(display_name) <= 50)
);

create table public.content_sources (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 200),
  source_type text not null default 'original' check (source_type in ('original','licensed','public_domain','user_created','other')),
  url text check (url is null or url ~ '^https://'),
  license_note text,
  rights_status text not null default 'unreviewed' check (rights_status in ('unreviewed','approved','rejected','expired')),
  reviewed_by uuid references public.profiles(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.subjects (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[a-z0-9_-]+$'),
  name text not null check (char_length(name) between 1 and 100),
  category text,
  school_level text check (school_level is null or school_level in ('elementary','junior_high','high_school','university_entrance','all')),
  sort_order integer not null default 0,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.units (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  parent_unit_id uuid references public.units(id) on delete set null,
  code text not null check (code ~ '^[a-z0-9_-]+$'),
  name text not null check (char_length(name) between 1 and 150),
  grade_band text,
  sort_order integer not null default 0,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (subject_id, code),
  check (parent_unit_id is null or parent_unit_id <> id)
);

create table public.questions (
  id uuid primary key default gen_random_uuid(),
  legacy_key text unique,
  subject_id uuid not null references public.subjects(id) on delete restrict,
  unit_id uuid references public.units(id) on delete set null,
  author_id uuid references public.profiles(id) on delete set null,
  question_type text not null check (question_type in ('multiple_choice','short_answer','fill_blank','true_false','ordering','calculation','descriptive')),
  grade_band text,
  difficulty smallint not null default 2 check (difficulty between 1 and 5),
  prompt jsonb not null check (jsonb_typeof(prompt) = 'object'),
  -- Secret: never expose directly to ordinary users. Expected shapes include
  -- {"choice_key":"b"}, {"value":"4"}, {"accepted_values":["..."]}.
  answer_key jsonb not null check (jsonb_typeof(answer_key) = 'object'),
  explanation text,
  hints jsonb not null default '[]'::jsonb check (jsonb_typeof(hints) = 'array'),
  source_id uuid references public.content_sources(id) on delete set null,
  status text not null default 'draft' check (status in ('draft','review','published','archived','rejected')),
  version integer not null default 1 check (version > 0),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (status <> 'published' or published_at is not null)
);

create table public.question_choices (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  choice_key text not null check (char_length(choice_key) between 1 and 32),
  body text not null check (char_length(body) between 1 and 2000),
  is_correct boolean not null default false,
  sort_order integer not null default 0,
  explanation text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (question_id, choice_key)
);
-- TODO(content): enforce exactly one correct choice for single-answer
-- multiple-choice questions in the publishing workflow/RPC. A partial unique
-- index alone cannot enforce "at least one" and some future types may allow
-- multiple correct choices, so no one-correct unique index is created here.

create table public.question_sets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  description text check (description is null or char_length(description) <= 2000),
  set_type text not null default 'practice' check (set_type in ('practice','mock_exam','unit','shared','official')),
  visibility text not null default 'private' check (visibility in ('private','shared','public')),
  status text not null default 'draft' check (status in ('draft','published','archived')),
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.question_set_items (
  id uuid primary key default gen_random_uuid(),
  question_set_id uuid not null references public.question_sets(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  sort_order integer not null default 0,
  points numeric not null default 1 check (points >= 0),
  created_at timestamptz not null default now(),
  unique (question_set_id, question_id),
  unique (question_set_id, sort_order)
);

create table public.question_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete restrict,
  client_mutation_id uuid not null,
  selected_answer jsonb not null check (jsonb_typeof(selected_answer) = 'object'),
  is_correct boolean,
  score numeric check (score is null or score >= 0),
  duration_ms integer check (duration_ms is null or duration_ms between 0 and 86400000),
  attempt_source text not null default 'online_practice',
  answered_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (user_id, client_mutation_id)
);

create table public.question_bookmarks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  memo text check (memo is null or char_length(memo) <= 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, question_id)
);

create table public.user_question_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  attempts integer not null default 0 check (attempts >= 0),
  correct_count integer not null default 0 check (correct_count >= 0 and correct_count <= attempts),
  level smallint not null default 0 check (level between 0 and 10),
  last_wrong boolean not null default false,
  last_answered_at timestamptz,
  source text not null default 'study-os',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, question_id)
);

create table public.daily_study_stats (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  study_date date not null,
  solved_count integer not null default 0 check (solved_count >= 0),
  correct_count integer not null default 0 check (correct_count >= 0 and correct_count <= solved_count),
  duration_seconds integer check (duration_seconds is null or duration_seconds >= 0),
  source text not null default 'study-os',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, study_date, source)
);

create table public.flashcard_decks (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  description text check (description is null or char_length(description) <= 2000),
  deck_type text not null default 'custom' check (deck_type in ('english_words','kanji','terms','custom','official')),
  visibility text not null default 'private' check (visibility in ('private','shared','public')),
  status text not null default 'draft' check (status in ('draft','published','archived')),
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.flashcards (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references public.profiles(id) on delete cascade,
  deck_id uuid not null references public.flashcard_decks(id) on delete cascade,
  front text not null check (char_length(front) between 1 and 4000),
  back text not null check (char_length(back) between 1 and 4000),
  front_image_path text,
  back_image_path text,
  tags text[] not null default '{}',
  visibility text not null default 'private' check (visibility in ('private','shared','public')),
  status text not null default 'published' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  target_type text not null check (target_type in ('question','flashcard')),
  question_id uuid references public.questions(id) on delete cascade,
  flashcard_id uuid references public.flashcards(id) on delete cascade,
  state text not null default 'learning' check (state in ('new','learning','review','mastered','suspended')),
  level smallint not null default 0 check (level between 0 and 10),
  ease_factor numeric not null default 2.5 check (ease_factor between 1.3 and 5),
  interval_days numeric not null default 0 check (interval_days >= 0),
  repetitions integer not null default 0 check (repetitions >= 0),
  lapses integer not null default 0 check (lapses >= 0),
  due_at timestamptz not null default now(),
  last_reviewed_at timestamptz,
  last_result text check (last_result is null or last_result in ('again','hard','good','easy','correct','incorrect')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (target_type = 'question' and question_id is not null and flashcard_id is null)
    or (target_type = 'flashcard' and flashcard_id is not null and question_id is null)
  )
);
create unique index reviews_user_question_unique_idx
  on public.reviews(user_id, question_id) where question_id is not null;
create unique index reviews_user_flashcard_unique_idx
  on public.reviews(user_id, flashcard_id) where flashcard_id is not null;

create table public.study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  client_mutation_id uuid not null,
  started_at timestamptz not null,
  ended_at timestamptz,
  duration_seconds integer check (duration_seconds is null or duration_seconds between 0 and 86400),
  session_type text not null default 'study' check (session_type in ('study','pomodoro','break','exam','other')),
  note text check (note is null or char_length(note) <= 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, client_mutation_id),
  check (ended_at is null or ended_at >= started_at)
);

create table public.study_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  plan_type text not null default 'daily' check (plan_type in ('daily','weekly','monthly','exam','custom')),
  starts_on date,
  ends_on date,
  target_minutes integer check (target_minutes is null or target_minutes >= 0),
  goal jsonb not null default '{}'::jsonb check (jsonb_typeof(goal) = 'object'),
  status text not null default 'active' check (status in ('draft','active','completed','archived')),
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (starts_on is null or ends_on is null or ends_on >= starts_on)
);

create table public.study_tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  plan_id uuid references public.study_plans(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  title text not null check (char_length(title) between 1 and 300),
  scheduled_on date,
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes between 0 and 1440),
  actual_minutes integer check (actual_minutes is null or actual_minutes between 0 and 1440),
  status text not null default 'todo' check (status in ('todo','doing','done','skipped')),
  sort_order integer not null default 0,
  completed_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.test_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  test_type text not null default 'school' check (test_type in ('school','mock','entrance','other')),
  title text not null check (char_length(title) between 1 and 200),
  subject_id uuid references public.subjects(id) on delete set null,
  taken_on date not null,
  score numeric,
  max_score numeric check (max_score is null or max_score > 0),
  deviation_value numeric,
  judgement text check (judgement is null or char_length(judgement) <= 100),
  memo text check (memo is null or char_length(memo) <= 4000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (score is null or max_score is null or score <= max_score)
);

create table public.notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete set null,
  unit_id uuid references public.units(id) on delete set null,
  title text not null check (char_length(title) between 1 and 300),
  body text not null default '' check (char_length(body) <= 100000),
  body_format text not null default 'plain' check (body_format in ('plain','markdown')),
  attachment_paths text[] not null default '{}',
  is_favorite boolean not null default false,
  visibility text not null default 'private' check (visibility in ('private','shared')),
  deleted_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.note_tags (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 50),
  color text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, name)
);

create table public.note_tag_links (
  id uuid primary key default gen_random_uuid(),
  note_id uuid not null references public.notes(id) on delete cascade,
  tag_id uuid not null references public.note_tags(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (note_id, tag_id)
);

create table public.achievements (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[a-z0-9_-]+$'),
  name text not null,
  description text,
  icon text,
  criteria jsonb not null default '{}'::jsonb check (jsonb_typeof(criteria) = 'object'),
  is_published boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  achievement_id uuid not null references public.achievements(id) on delete cascade,
  progress numeric not null default 0 check (progress >= 0),
  unlocked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, achievement_id)
);

create table public.user_xp (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  total_xp bigint not null default 0 check (total_xp >= 0),
  level integer not null default 1 check (level >= 1),
  current_streak integer not null default 0 check (current_streak >= 0),
  longest_streak integer not null default 0 check (longest_streak >= current_streak),
  last_active_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.xp_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  event_type text not null,
  source_type text,
  source_id text,
  xp_delta integer not null check (xp_delta <> 0),
  idempotency_key text not null unique check (char_length(idempotency_key) between 1 and 200),
  occurred_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table public.missions (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[a-z0-9_-]+$'),
  title text not null,
  description text,
  mission_type text not null default 'study',
  period_type text not null check (period_type in ('daily','weekly','monthly','one_time')),
  criteria jsonb not null default '{}'::jsonb check (jsonb_typeof(criteria) = 'object'),
  reward_xp integer not null default 0 check (reward_xp >= 0),
  starts_at timestamptz,
  ends_at timestamptz,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (starts_at is null or ends_at is null or ends_at > starts_at)
);

create table public.user_missions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  mission_id uuid not null references public.missions(id) on delete cascade,
  period_key text not null,
  progress numeric not null default 0 check (progress >= 0),
  target numeric not null default 1 check (target > 0),
  status text not null default 'active' check (status in ('active','completed','claimed','expired')),
  completed_at timestamptz,
  reward_claimed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, mission_id, period_key)
);

create table public.blocks (
  id uuid primary key default gen_random_uuid(),
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  reason text check (reason is null or char_length(reason) <= 500),
  created_at timestamptz not null default now(),
  unique (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create table public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  addressee_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','rejected','cancelled')),
  requested_at timestamptz not null default now(),
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (requester_id, addressee_id),
  check (requester_id <> addressee_id)
);
-- Prevent simultaneous A->B and B->A rows.
create unique index friendships_unordered_pair_idx
  on public.friendships(least(requester_id, addressee_id), greatest(requester_id, addressee_id));

create table public.groups (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete restrict,
  name text not null check (char_length(name) between 1 and 100),
  description text check (description is null or char_length(description) <= 2000),
  visibility text not null default 'private' check (visibility in ('private')),
  join_policy text not null default 'invite_only' check (join_policy in ('invite_only')),
  member_limit integer not null default 100 check (member_limit between 2 and 1000),
  status text not null default 'active' check (status in ('active','suspended','deleted')),
  deleted_at timestamptz,
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
-- TODO(community): public/request-to-join groups are intentionally not
-- enabled in this draft. Add only after moderation and minor-safety review.

create table public.group_members (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member')),
  status text not null default 'active' check (status in ('active','left','removed','suspended')),
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (group_id, user_id)
);

create table public.group_invites (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  created_by uuid not null references public.profiles(id) on delete cascade,
  invite_code_hash text not null unique,
  expires_at timestamptz not null,
  max_uses integer not null default 1 check (max_uses between 1 and 100),
  used_count integer not null default 0 check (used_count >= 0 and used_count <= max_uses),
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.group_posts (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  post_type text not null default 'study_report' check (post_type in ('study_report','encouragement','announcement','question')),
  body text not null check (char_length(body) between 1 and 4000),
  attachment_paths text[] not null default '{}',
  status text not null default 'published' check (status in ('published','hidden','deleted')),
  edited_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.post_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.group_posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  status text not null default 'published' check (status in ('published','hidden','deleted')),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  notification_type text not null,
  title text not null check (char_length(title) between 1 and 200),
  body text check (body is null or char_length(body) <= 2000),
  link_path text check (link_path is null or link_path ~ '^#/'),
  related_type text,
  related_id uuid,
  read_at timestamptz,
  expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.ai_conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  mode text not null check (mode in ('question','explanation','hint','generate','correction','weakness','plan','mock_exam','summary','entrance')),
  title text check (title is null or char_length(title) <= 200),
  subject_id uuid references public.subjects(id) on delete set null,
  unit_id uuid references public.units(id) on delete set null,
  rule_version text not null default '1.0.0',
  sync_enabled boolean not null default false,
  last_message_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.ai_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  role text not null check (role in ('user','tutor','system')),
  mode text,
  content text check (content is null or char_length(content) <= 20000),
  structured_result jsonb check (structured_result is null or jsonb_typeof(structured_result) = 'object'),
  rule_version text not null default '1.0.0',
  created_at timestamptz not null default now()
);

create table public.ai_feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  message_id uuid references public.ai_messages(id) on delete set null,
  rating smallint check (rating is null or rating between 1 and 5),
  reason_code text,
  comment text check (comment is null or char_length(comment) <= 2000),
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.ai_usage (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  feature text not null,
  rule_version text not null default '1.0.0',
  execution_count integer not null default 1 check (execution_count > 0),
  duration_ms integer check (duration_ms is null or duration_ms >= 0),
  result_status text not null default 'success' check (result_status in ('success','no_match','validation_error','error')),
  error_code text,
  occurred_on date not null default current_date,
  created_at timestamptz not null default now()
  -- Deliberately no provider, model, token, price or API-key columns.
);

create table public.tutor_templates (
  id uuid primary key default gen_random_uuid(),
  code text not null check (code ~ '^[a-z0-9_-]+$'),
  version integer not null default 1 check (version > 0),
  subject_id uuid references public.subjects(id) on delete set null,
  unit_id uuid references public.units(id) on delete set null,
  template_type text not null,
  definition jsonb not null check (jsonb_typeof(definition) = 'object'),
  status text not null default 'draft' check (status in ('draft','review','published','archived')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (code, version)
);

create table public.admin_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('super_admin','admin','content_admin','support_admin','viewer_admin')),
  permissions text[] not null default '{}',
  granted_by uuid references public.profiles(id) on delete set null,
  granted_at timestamptz not null default now(),
  expires_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (expires_at is null or expires_at > granted_at)
);
create unique index admin_roles_active_unique_idx
  on public.admin_roles(user_id, role) where revoked_at is null;

create table public.admin_logs (
  id bigint generated always as identity primary key,
  admin_user_id uuid references public.profiles(id) on delete set null,
  action text not null,
  target_type text,
  target_id text,
  reason text,
  before_data jsonb,
  after_data jsonb,
  request_id uuid,
  created_at timestamptz not null default now()
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  target_type text not null check (target_type in ('profile','group','group_post','post_comment','flashcard_deck','question','ai_feedback','other')),
  target_id uuid not null,
  reason_code text not null,
  detail text check (detail is null or char_length(detail) <= 4000),
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  assigned_admin_id uuid references public.profiles(id) on delete set null,
  resolution text,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.system_settings (
  key text primary key check (key ~ '^[a-z0-9_.-]+$'),
  value jsonb not null,
  is_public boolean not null default false,
  description text,
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_privacy_settings (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  profile_visibility text not null default 'private' check (profile_visibility in ('private','friends','group')),
  ranking_opt_in boolean not null default false,
  share_study_summary boolean not null default false,
  tutor_history_sync boolean not null default false,
  notification_preferences jsonb not null default '{}'::jsonb check (jsonb_typeof(notification_preferences) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  body text not null check (char_length(body) between 1 and 10000),
  announcement_type text not null default 'notice' check (announcement_type in ('notice','maintenance','banner')),
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  is_published boolean not null default false,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at is null or ends_at > starts_at)
);

create table public.legacy_imports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  source text not null,
  source_hash text not null check (char_length(source_hash) between 16 and 256),
  record_count integer not null default 0 check (record_count >= 0),
  status text not null default 'completed' check (status in ('processing','completed','failed')),
  imported_at timestamptz not null default now(),
  summary jsonb not null default '{}'::jsonb check (jsonb_typeof(summary) = 'object'),
  created_at timestamptz not null default now(),
  unique (user_id, source, source_hash)
);

create table public.sync_mutations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  client_mutation_id uuid not null,
  entity_type text not null,
  entity_id uuid,
  operation text not null check (operation in ('create','update','delete','submit','record')),
  payload_hash text,
  status text not null default 'applied' check (status in ('applied','duplicate','conflict','rejected')),
  applied_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (user_id, client_mutation_id)
);

-- Indexes from DATABASE.md (plus foreign-key lookup indexes where useful).
create index profiles_status_idx on public.profiles(status);
create index subjects_published_sort_idx on public.subjects(is_published, sort_order);
create index units_subject_sort_idx on public.units(subject_id, sort_order);
create index units_parent_idx on public.units(parent_unit_id);
create index questions_catalog_idx on public.questions(subject_id, unit_id, status, difficulty);
create index questions_author_idx on public.questions(author_id);
create index questions_status_idx on public.questions(status);
create index question_choices_order_idx on public.question_choices(question_id, sort_order);
create index question_sets_owner_idx on public.question_sets(owner_id, updated_at desc);
create index question_sets_visibility_idx on public.question_sets(status, visibility);
create index question_set_items_order_idx on public.question_set_items(question_set_id, sort_order);
create index question_attempts_user_time_idx on public.question_attempts(user_id, answered_at desc);
create index question_attempts_user_question_idx on public.question_attempts(user_id, question_id, answered_at desc);
create index question_attempts_question_idx on public.question_attempts(question_id);
create index question_bookmarks_user_idx on public.question_bookmarks(user_id, created_at desc);
create index user_question_progress_level_idx on public.user_question_progress(user_id, level);
create index daily_study_stats_user_date_idx on public.daily_study_stats(user_id, study_date desc);
create index flashcard_decks_owner_idx on public.flashcard_decks(owner_id, updated_at desc);
create index flashcard_decks_visibility_idx on public.flashcard_decks(visibility, status);
create index flashcards_owner_idx on public.flashcards(owner_id, updated_at desc);
create index flashcards_deck_idx on public.flashcards(deck_id);
create index flashcards_tags_idx on public.flashcards using gin(tags);
create index reviews_due_idx on public.reviews(user_id, due_at);
create index study_sessions_user_time_idx on public.study_sessions(user_id, started_at desc);
create index study_sessions_subject_idx on public.study_sessions(user_id, subject_id, started_at desc);
create index study_plans_user_range_idx on public.study_plans(user_id, starts_on, ends_on);
create index study_plans_user_status_idx on public.study_plans(user_id, status);
create index study_tasks_user_date_idx on public.study_tasks(user_id, scheduled_on, status);
create index study_tasks_plan_idx on public.study_tasks(plan_id, sort_order);
create index test_results_user_date_idx on public.test_results(user_id, taken_on desc);
create index test_results_subject_idx on public.test_results(user_id, subject_id, taken_on desc);
create index notes_user_updated_idx on public.notes(user_id, updated_at desc) where deleted_at is null;
create index notes_user_subject_idx on public.notes(user_id, subject_id) where deleted_at is null;
create index notes_search_idx on public.notes using gin(to_tsvector('simple', title || ' ' || body));
create index note_tag_links_tag_idx on public.note_tag_links(tag_id);
create index achievements_published_idx on public.achievements(is_published, sort_order);
create index user_achievements_user_idx on public.user_achievements(user_id, unlocked_at desc);
create index user_xp_ranking_idx on public.user_xp(total_xp desc, level desc);
create index xp_events_user_time_idx on public.xp_events(user_id, occurred_at desc);
create index missions_published_idx on public.missions(is_published, period_type, starts_at, ends_at);
create index user_missions_user_status_idx on public.user_missions(user_id, status);
create index friendships_addressee_idx on public.friendships(addressee_id, status);
create index friendships_requester_idx on public.friendships(requester_id, status);
create index blocks_blocked_idx on public.blocks(blocked_id, blocker_id);
create index groups_owner_status_idx on public.groups(owner_id, status);
create index groups_visibility_idx on public.groups(visibility);
create index group_members_user_idx on public.group_members(user_id, status);
create index group_members_role_idx on public.group_members(group_id, role);
create index group_invites_group_expiry_idx on public.group_invites(group_id, expires_at);
create index group_posts_group_time_idx on public.group_posts(group_id, created_at desc) where deleted_at is null;
create index group_posts_author_idx on public.group_posts(author_id, created_at desc);
create index post_comments_post_idx on public.post_comments(post_id, created_at) where deleted_at is null;
create index post_comments_author_idx on public.post_comments(author_id, created_at desc);
create index notifications_user_unread_idx on public.notifications(user_id, read_at, created_at desc);
create index notifications_expiry_idx on public.notifications(expires_at);
create index ai_conversations_user_time_idx on public.ai_conversations(user_id, last_message_at desc) where deleted_at is null;
create index ai_conversations_mode_idx on public.ai_conversations(user_id, mode);
create index ai_messages_conversation_idx on public.ai_messages(conversation_id, created_at);
create index ai_feedback_status_idx on public.ai_feedback(status, created_at);
create index ai_feedback_message_idx on public.ai_feedback(message_id);
create index ai_feedback_user_idx on public.ai_feedback(user_id, created_at desc);
create index ai_usage_feature_date_idx on public.ai_usage(occurred_on, feature);
create index ai_usage_user_date_idx on public.ai_usage(user_id, occurred_on);
create index tutor_templates_subject_idx on public.tutor_templates(subject_id, unit_id, status);
create index admin_roles_user_idx on public.admin_roles(user_id, revoked_at);
create index admin_logs_time_idx on public.admin_logs(created_at desc);
create index admin_logs_admin_idx on public.admin_logs(admin_user_id, created_at desc);
create index admin_logs_target_idx on public.admin_logs(target_type, target_id);
create index reports_status_idx on public.reports(status, created_at);
create index reports_target_idx on public.reports(target_type, target_id);
create index reports_reporter_idx on public.reports(reporter_id, created_at desc);
create index system_settings_public_idx on public.system_settings(is_public);
create index user_privacy_ranking_idx on public.user_privacy_settings(user_id) where ranking_opt_in;
create index announcements_window_idx on public.announcements(is_published, starts_at, ends_at);
create index legacy_imports_user_idx on public.legacy_imports(user_id, imported_at desc);
create index sync_mutations_user_idx on public.sync_mutations(user_id, applied_at desc);
create index content_sources_rights_idx on public.content_sources(rights_status, name);

-- updated_at triggers for tables that have updated_at.
do $$
declare
  t text;
begin
  foreach t in array array[
    'profiles','content_sources','subjects','units','questions','question_choices',
    'question_sets','question_bookmarks','user_question_progress','daily_study_stats',
    'flashcard_decks','flashcards','reviews','study_sessions','study_plans',
    'study_tasks','test_results','notes','note_tags','achievements',
    'user_achievements','user_xp','missions','user_missions','friendships',
    'groups','group_members','group_invites','group_posts','post_comments',
    'notifications','ai_conversations','ai_feedback','tutor_templates',
    'admin_roles','reports','system_settings','user_privacy_settings','announcements'
  ]
  loop
    execute format(
      'create trigger %I before update on public.%I for each row execute function public.set_updated_at()',
      t || '_set_updated_at', t
    );
  end loop;
end;
$$;

comment on table public.ai_conversations is 'On-device rule-based tutor sessions; not an external AI provider conversation.';
comment on table public.ai_usage is 'On-device tutor execution aggregates; no tokens, provider, model or billing data.';
comment on column public.questions.answer_key is 'Secret answer/scoring key. Ordinary users must use RPCs.';
comment on column public.question_choices.is_correct is 'Secret correctness flag. Ordinary users must use RPCs.';
