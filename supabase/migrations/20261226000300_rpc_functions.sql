-- Study OS RPC functions (draft; not applied)
-- RPCs handle secret answers, scoring, idempotent rewards, invite-only
-- community transitions and server-side admin authorization. The tutor itself
-- remains on-device and rule-based; no external AI endpoint is defined here.

create or replace function public.require_authenticated_user()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'UNAUTHENTICATED' using errcode = '28000';
  end if;
  return v_user_id;
end;
$$;

create or replace function public.write_admin_log(
  p_action text,
  p_target_type text,
  p_target_id text,
  p_reason text default null,
  p_before_data jsonb default null,
  p_after_data jsonb default null,
  p_request_id uuid default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.admin_logs(
    admin_user_id, action, target_type, target_id, reason,
    before_data, after_data, request_id
  ) values (
    auth.uid(), p_action, p_target_type, p_target_id, p_reason,
    p_before_data, p_after_data, p_request_id
  );
end;
$$;

create or replace function public.award_xp(
  p_user_id uuid,
  p_event_type text,
  p_source_type text,
  p_source_id text,
  p_xp_delta integer,
  p_idempotency_key text
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare v_inserted boolean;
begin
  if p_xp_delta = 0 then return 0; end if;
  insert into public.xp_events(
    user_id, event_type, source_type, source_id, xp_delta, idempotency_key
  ) values (
    p_user_id, p_event_type, p_source_type, p_source_id, p_xp_delta, p_idempotency_key
  )
  on conflict (idempotency_key) do nothing
  returning true into v_inserted;

  if coalesce(v_inserted, false) then
    insert into public.user_xp(user_id, total_xp, level, last_active_on)
    values (p_user_id, greatest(p_xp_delta, 0), 1, current_date)
    on conflict (user_id) do update
      set total_xp = greatest(public.user_xp.total_xp + p_xp_delta, 0),
          level = floor(sqrt(greatest(public.user_xp.total_xp + p_xp_delta, 0) / 100.0))::integer + 1,
          last_active_on = current_date;
    return p_xp_delta;
  end if;
  return 0;
end;
$$;

create or replace function public.ensure_profile(
  p_username text default null,
  p_display_name text default ''
)
returns public.profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_profile public.profiles;
begin
  insert into public.profiles(id, username, display_name)
  values (v_user_id, nullif(trim(p_username), '')::public.citext,
          left(coalesce(p_display_name, ''), 50))
  on conflict (id) do update
    set username = coalesce(public.profiles.username, excluded.username),
        display_name = case when public.profiles.display_name = ''
                            then excluded.display_name
                            else public.profiles.display_name end
  returning * into v_profile;

  insert into public.user_privacy_settings(user_id) values (v_user_id)
    on conflict (user_id) do nothing;
  insert into public.user_xp(user_id) values (v_user_id)
    on conflict (user_id) do nothing;
  return v_profile;
end;
$$;

create or replace function public.get_public_profile(p_target_user_id uuid)
returns table (
  id uuid,
  username text,
  display_name text,
  avatar_path text,
  school_level text,
  grade smallint,
  bio text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_authenticated_user();
  if not public.can_view_profile(p_target_user_id)
     and not public.has_admin_permission('users.read') then
    raise exception 'NOT_FOUND' using errcode = 'P0002';
  end if;
  return query
    select p.id, p.username::text, p.display_name, p.avatar_path,
           p.school_level, p.grade, p.bio
    from public.profiles p
    where p.id = p_target_user_id and p.status = 'active';
end;
$$;

create or replace function public.get_catalog(p_school_level text default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare v_result jsonb;
begin
  perform public.require_authenticated_user();
  select coalesce(jsonb_agg(subject_json order by sort_order, name), '[]'::jsonb)
  into v_result
  from (
    select s.sort_order, s.name,
      jsonb_build_object(
        'id', s.id, 'code', s.code, 'name', s.name,
        'category', s.category, 'school_level', s.school_level,
        'units', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', u.id, 'code', u.code, 'name', u.name,
            'grade_band', u.grade_band,
            'question_count', (
              select count(*) from public.questions q
              where q.unit_id = u.id and q.status = 'published'
            )
          ) order by u.sort_order, u.name)
          from public.units u
          where u.subject_id = s.id and u.is_published
        ), '[]'::jsonb),
        'question_count', (
          select count(*) from public.questions q
          where q.subject_id = s.id and q.status = 'published'
        )
      ) as subject_json
    from public.subjects s
    where s.is_published
      and (p_school_level is null or s.school_level is null
           or s.school_level in (p_school_level, 'all'))
  ) catalog;
  return jsonb_build_object('subjects', v_result);
end;
$$;

create or replace function public.get_question_batch(
  p_subject_id uuid default null,
  p_unit_ids uuid[] default null,
  p_difficulty_min smallint default 1,
  p_difficulty_max smallint default 5,
  p_question_types text[] default null,
  p_limit integer default 10,
  p_exclude_question_ids uuid[] default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_limit integer := least(greatest(coalesce(p_limit, 10), 1), 50);
  v_questions jsonb;
begin
  perform public.require_authenticated_user();
  if p_difficulty_min < 1 or p_difficulty_max > 5
     or p_difficulty_min > p_difficulty_max then
    raise exception 'VALIDATION_ERROR: difficulty range' using errcode = '22023';
  end if;

  select coalesce(jsonb_agg(question_json), '[]'::jsonb)
  into v_questions
  from (
    select jsonb_build_object(
      'id', q.id,
      'subject_id', q.subject_id,
      'unit_id', q.unit_id,
      'question_type', q.question_type,
      'grade_band', q.grade_band,
      'difficulty', q.difficulty,
      'prompt', q.prompt,
      'choices', coalesce((
        select jsonb_agg(jsonb_build_object(
          'key', c.choice_key, 'body', c.body
        ) order by c.sort_order, c.choice_key)
        from public.question_choices c where c.question_id = q.id
      ), '[]'::jsonb),
      'hints', q.hints
    ) as question_json
    from public.questions q
    where q.status = 'published'
      and (p_subject_id is null or q.subject_id = p_subject_id)
      and (p_unit_ids is null or q.unit_id = any(p_unit_ids))
      and q.difficulty between p_difficulty_min and p_difficulty_max
      and (p_question_types is null or q.question_type = any(p_question_types))
      and (p_exclude_question_ids is null or not (q.id = any(p_exclude_question_ids)))
    order by random()
    limit v_limit
  ) batch;

  return jsonb_build_object('batch_id', gen_random_uuid(), 'questions', v_questions);
end;
$$;

create or replace function public.submit_answer(
  p_client_mutation_id uuid,
  p_question_id uuid,
  p_answer jsonb,
  p_duration_ms integer default null,
  p_answered_at timestamptz default now(),
  p_source text default 'online_practice'
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_question public.questions;
  v_attempt public.question_attempts;
  v_is_correct boolean;
  v_score numeric;
  v_correct_answer jsonb;
  v_level smallint;
  v_due_at timestamptz;
  v_xp_delta integer := 0;
  v_timezone text;
  v_study_date date;
  v_answer_text text;
  v_accepted text[];
begin
  if p_client_mutation_id is null or p_question_id is null
     or p_answer is null or jsonb_typeof(p_answer) <> 'object' then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;

  select * into v_attempt
  from public.question_attempts
  where user_id = v_user_id and client_mutation_id = p_client_mutation_id;
  if found then
    if v_attempt.question_id <> p_question_id then
      raise exception 'IDEMPOTENCY_CONFLICT' using errcode = '23505';
    end if;
    select * into v_question from public.questions where id = p_question_id;
    select due_at into v_due_at from public.reviews
      where user_id = v_user_id and question_id = p_question_id;
    return jsonb_build_object(
      'attempt_id', v_attempt.id, 'duplicate', true,
      'is_correct', v_attempt.is_correct, 'score', v_attempt.score,
      'correct_answer', v_question.answer_key,
      'explanation', v_question.explanation,
      'next_review_at', v_due_at, 'xp_delta', 0
    );
  end if;

  select * into v_question
  from public.questions
  where id = p_question_id and status = 'published';
  if not found then
    raise exception 'NOT_FOUND' using errcode = 'P0002';
  end if;
  v_correct_answer := v_question.answer_key;

  if v_question.question_type = 'multiple_choice' then
    select exists (
      select 1 from public.question_choices c
      where c.question_id = p_question_id
        and c.choice_key = p_answer->>'choice_key'
        and c.is_correct
    ) into v_is_correct;
    if v_question.answer_key ? 'choice_key' then
      v_is_correct := p_answer->>'choice_key' = v_question.answer_key->>'choice_key';
    end if;
  elsif v_question.question_type in ('short_answer','fill_blank','calculation','true_false') then
    v_answer_text := lower(trim(coalesce(p_answer->>'value', p_answer->>'text', '')));
    if v_question.answer_key ? 'accepted_values' then
      select array_agg(lower(trim(value))) into v_accepted
      from jsonb_array_elements_text(v_question.answer_key->'accepted_values');
      v_is_correct := v_answer_text = any(coalesce(v_accepted, '{}'));
    else
      v_is_correct := v_answer_text = lower(trim(coalesce(
        v_question.answer_key->>'value', v_question.answer_key->>'text', '')));
    end if;
  elsif v_question.question_type = 'ordering' then
    v_is_correct := coalesce(p_answer->'value', p_answer->'order')
                    = coalesce(v_question.answer_key->'value', v_question.answer_key->'order');
  elsif v_question.question_type = 'descriptive' then
    -- Deterministic keyword/rubric checks are an on-device study aid. The
    -- server does not pretend to provide human or generative-AI correction.
    v_is_correct := null;
  else
    raise exception 'VALIDATION_ERROR: unsupported question type' using errcode = '22023';
  end if;

  v_score := case when v_is_correct is null then null
                  when v_is_correct then 1 else 0 end;

  insert into public.question_attempts(
    user_id, question_id, client_mutation_id, selected_answer,
    is_correct, score, duration_ms, attempt_source, answered_at
  ) values (
    v_user_id, p_question_id, p_client_mutation_id, p_answer,
    v_is_correct, v_score, p_duration_ms, coalesce(p_source, 'online_practice'),
    coalesce(p_answered_at, now())
  )
  on conflict (user_id, client_mutation_id) do nothing
  returning * into v_attempt;

  if v_attempt.id is null then
    select * into v_attempt from public.question_attempts
    where user_id = v_user_id and client_mutation_id = p_client_mutation_id;
    return jsonb_build_object(
      'attempt_id', v_attempt.id, 'duplicate', true,
      'is_correct', v_attempt.is_correct, 'score', v_attempt.score,
      'correct_answer', v_correct_answer, 'explanation', v_question.explanation,
      'xp_delta', 0
    );
  end if;

  insert into public.user_question_progress(
    user_id, question_id, attempts, correct_count, level, last_wrong,
    last_answered_at, source
  ) values (
    v_user_id, p_question_id, 1, case when v_is_correct then 1 else 0 end,
    case when v_is_correct then 1 else 0 end,
    coalesce(not v_is_correct, false), v_attempt.answered_at, 'study-os'
  )
  on conflict (user_id, question_id) do update
    set attempts = public.user_question_progress.attempts + 1,
        correct_count = public.user_question_progress.correct_count
          + case when v_is_correct then 1 else 0 end,
        level = case
          when v_is_correct is null then public.user_question_progress.level
          when v_is_correct then least(public.user_question_progress.level + 1, 10)
          else 0 end,
        last_wrong = coalesce(not v_is_correct, false),
        last_answered_at = greatest(
          coalesce(public.user_question_progress.last_answered_at, v_attempt.answered_at),
          v_attempt.answered_at),
        source = 'study-os'
  returning level into v_level;

  v_due_at := v_attempt.answered_at + case
    when v_is_correct is null then interval '1 day'
    when not v_is_correct then interval '10 minutes'
    when v_level <= 1 then interval '1 day'
    when v_level = 2 then interval '3 days'
    when v_level = 3 then interval '7 days'
    when v_level = 4 then interval '14 days'
    else interval '30 days'
  end;

  insert into public.reviews(
    user_id, target_type, question_id, state, level, interval_days,
    repetitions, lapses, due_at, last_reviewed_at, last_result
  ) values (
    v_user_id, 'question', p_question_id,
    case when v_level >= 5 then 'mastered' else 'learning' end,
    v_level, greatest(extract(epoch from (v_due_at - v_attempt.answered_at)) / 86400, 0),
    1, case when v_is_correct is false then 1 else 0 end,
    v_due_at, v_attempt.answered_at,
    case when v_is_correct is null then null
         when v_is_correct then 'correct' else 'incorrect' end
  )
  on conflict (user_id, question_id) where question_id is not null do update
    set state = case when v_level >= 5 then 'mastered' else 'learning' end,
        level = v_level,
        interval_days = greatest(extract(epoch from (v_due_at - v_attempt.answered_at)) / 86400, 0),
        repetitions = public.reviews.repetitions + 1,
        lapses = public.reviews.lapses + case when v_is_correct is false then 1 else 0 end,
        due_at = v_due_at,
        last_reviewed_at = v_attempt.answered_at,
        last_result = case when v_is_correct is null then public.reviews.last_result
                           when v_is_correct then 'correct' else 'incorrect' end;

  select timezone into v_timezone from public.profiles where id = v_user_id;
  v_study_date := (v_attempt.answered_at at time zone coalesce(v_timezone, 'Asia/Tokyo'))::date;
  insert into public.daily_study_stats(
    user_id, study_date, solved_count, correct_count, duration_seconds, source
  ) values (
    v_user_id, v_study_date, 1, case when v_is_correct then 1 else 0 end,
    case when p_duration_ms is null then null else ceil(p_duration_ms / 1000.0)::integer end,
    'study-os'
  )
  on conflict (user_id, study_date, source) do update
    set solved_count = public.daily_study_stats.solved_count + 1,
        correct_count = public.daily_study_stats.correct_count
          + case when v_is_correct then 1 else 0 end,
        duration_seconds = case
          when public.daily_study_stats.duration_seconds is null
               and excluded.duration_seconds is null then null
          else coalesce(public.daily_study_stats.duration_seconds, 0)
               + coalesce(excluded.duration_seconds, 0) end;

  if v_is_correct is not null then
    -- TODO(product): confirm XP amounts before launch; values are provisional.
    v_xp_delta := public.award_xp(
      v_user_id, 'answer_submitted', 'question_attempt', v_attempt.id::text,
      case when v_is_correct then 10 else 2 end,
      'submit-answer:' || p_client_mutation_id::text
    );
  end if;

  return jsonb_build_object(
    'attempt_id', v_attempt.id, 'duplicate', false,
    'is_correct', v_is_correct, 'score', v_score,
    'correct_answer', v_correct_answer, 'explanation', v_question.explanation,
    'next_review_at', v_due_at, 'xp_delta', v_xp_delta
  );
end;
$$;

create or replace function public.get_review_queue(p_limit integer default 20)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_items jsonb;
begin
  select coalesce(jsonb_agg(item order by due_at), '[]'::jsonb) into v_items
  from (
    select r.due_at, jsonb_build_object(
      'review_id', r.id, 'target_type', r.target_type,
      'question_id', r.question_id, 'flashcard_id', r.flashcard_id,
      'level', r.level, 'due_at', r.due_at, 'last_result', r.last_result,
      'question', case when q.id is null then null else jsonb_build_object(
        'id', q.id, 'subject_id', q.subject_id, 'unit_id', q.unit_id,
        'question_type', q.question_type, 'difficulty', q.difficulty,
        'prompt', q.prompt, 'hints', q.hints,
        'choices', coalesce((
          select jsonb_agg(jsonb_build_object('key', c.choice_key, 'body', c.body)
                           order by c.sort_order, c.choice_key)
          from public.question_choices c where c.question_id = q.id
        ), '[]'::jsonb)
      ) end,
      'flashcard', case when f.id is null then null else jsonb_build_object(
        'id', f.id, 'deck_id', f.deck_id, 'front', f.front,
        'front_image_path', f.front_image_path
      ) end
    ) as item
    from public.reviews r
    left join public.questions q on q.id = r.question_id and q.status = 'published'
    left join public.flashcards f on f.id = r.flashcard_id and f.status = 'published'
    where r.user_id = v_user_id and r.state <> 'suspended' and r.due_at <= now()
      and (r.target_type <> 'question' or q.id is not null)
      and (r.target_type <> 'flashcard' or f.id is not null)
    order by r.due_at
    limit least(greatest(coalesce(p_limit, 20), 1), 100)
  ) queue;
  return jsonb_build_object('items', v_items);
end;
$$;

create or replace function public.record_review_result(
  p_client_mutation_id uuid,
  p_target_type text,
  p_target_id uuid,
  p_result text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_review public.reviews;
  v_inserted boolean;
  v_level smallint;
  v_due_at timestamptz;
begin
  if p_target_type not in ('question','flashcard')
     or p_result not in ('again','hard','good','easy','correct','incorrect') then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;

  insert into public.sync_mutations(
    user_id, client_mutation_id, entity_type, entity_id, operation, status
  ) values (v_user_id, p_client_mutation_id, 'review', p_target_id, 'record', 'applied')
  on conflict (user_id, client_mutation_id) do nothing
  returning true into v_inserted;

  select * into v_review from public.reviews
  where user_id = v_user_id
    and ((p_target_type = 'question' and question_id = p_target_id)
      or (p_target_type = 'flashcard' and flashcard_id = p_target_id));

  if not coalesce(v_inserted, false) then
    return jsonb_build_object('duplicate', true, 'review_id', v_review.id,
                              'next_review_at', v_review.due_at, 'level', v_review.level);
  end if;

  if v_review.id is null then
    if p_target_type = 'question' and not exists (
      select 1 from public.questions where id = p_target_id and status = 'published') then
      raise exception 'NOT_FOUND' using errcode = 'P0002';
    end if;
    if p_target_type = 'flashcard' and not exists (
      select 1 from public.flashcards f
      where f.id = p_target_id and f.status = 'published'
        and (f.owner_id = v_user_id or public.can_read_flashcard_deck(f.deck_id))) then
      raise exception 'NOT_FOUND' using errcode = 'P0002';
    end if;
    insert into public.reviews(user_id, target_type, question_id, flashcard_id)
    values (v_user_id, p_target_type,
            case when p_target_type = 'question' then p_target_id end,
            case when p_target_type = 'flashcard' then p_target_id end)
    returning * into v_review;
  end if;

  v_level := case p_result
    when 'again' then 0
    when 'incorrect' then 0
    when 'hard' then v_review.level
    when 'good' then least(v_review.level + 1, 10)
    when 'correct' then least(v_review.level + 1, 10)
    when 'easy' then least(v_review.level + 2, 10)
  end;
  v_due_at := now() + case
    when p_result in ('again','incorrect') then interval '10 minutes'
    when p_result = 'hard' then interval '1 day'
    when v_level <= 1 then interval '1 day'
    when v_level = 2 then interval '3 days'
    when v_level = 3 then interval '7 days'
    when v_level = 4 then interval '14 days'
    else interval '30 days' end;

  update public.reviews
  set level = v_level,
      state = case when v_level >= 5 then 'mastered' else 'learning' end,
      interval_days = greatest(extract(epoch from (v_due_at - now())) / 86400, 0),
      repetitions = repetitions + 1,
      lapses = lapses + case when p_result in ('again','incorrect') then 1 else 0 end,
      due_at = v_due_at, last_reviewed_at = now(), last_result = p_result
  where id = v_review.id
  returning * into v_review;

  return jsonb_build_object('duplicate', false, 'review_id', v_review.id,
                            'next_review_at', v_review.due_at, 'level', v_review.level);
end;
$$;

create or replace function public.get_dashboard_summary(p_timezone text default 'Asia/Tokyo')
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_today date := (now() at time zone coalesce(p_timezone, 'Asia/Tokyo'))::date;
  v_result jsonb;
begin
  select jsonb_build_object(
    'today', coalesce((select jsonb_build_object(
        'solved_count', sum(solved_count), 'correct_count', sum(correct_count),
        'duration_seconds', sum(duration_seconds))
      from public.daily_study_stats
      where user_id = v_user_id and study_date = v_today), '{}'::jsonb),
    'week', coalesce((select jsonb_build_object(
        'solved_count', sum(solved_count), 'correct_count', sum(correct_count),
        'duration_seconds', sum(duration_seconds))
      from public.daily_study_stats
      where user_id = v_user_id and study_date > v_today - 7 and study_date <= v_today), '{}'::jsonb),
    'month', coalesce((select jsonb_build_object(
        'solved_count', sum(solved_count), 'correct_count', sum(correct_count),
        'duration_seconds', sum(duration_seconds))
      from public.daily_study_stats
      where user_id = v_user_id and study_date >= date_trunc('month', v_today)::date
        and study_date <= v_today), '{}'::jsonb),
    'review_due_count', (select count(*) from public.reviews
      where user_id = v_user_id and due_at <= now() and state <> 'suspended'),
    'xp', coalesce((select jsonb_build_object(
        'total_xp', total_xp, 'level', level,
        'current_streak', current_streak, 'longest_streak', longest_streak)
      from public.user_xp where user_id = v_user_id), '{}'::jsonb),
    'today_tasks', jsonb_build_object(
      'total', (select count(*) from public.study_tasks
                where user_id = v_user_id and scheduled_on = v_today),
      'done', (select count(*) from public.study_tasks
               where user_id = v_user_id and scheduled_on = v_today and status = 'done')
    )
  ) into v_result;
  return v_result;
end;
$$;

create or replace function public.get_weakness_summary(p_days integer default 90)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_items jsonb;
begin
  select coalesce(jsonb_agg(item order by accuracy nulls last, attempts desc), '[]'::jsonb)
  into v_items
  from (
    select jsonb_build_object(
      'subject_id', q.subject_id, 'unit_id', q.unit_id,
      'attempts', count(*) filter (where a.is_correct is not null),
      'correct_count', count(*) filter (where a.is_correct),
      'accuracy', case when count(*) filter (where a.is_correct is not null) = 0 then null
        else round(count(*) filter (where a.is_correct)::numeric
                   / count(*) filter (where a.is_correct is not null), 4) end,
      'judgement_ready', count(*) filter (where a.is_correct is not null) >= 5
    ) as item,
    case when count(*) filter (where a.is_correct is not null) = 0 then null
      else count(*) filter (where a.is_correct)::numeric
           / count(*) filter (where a.is_correct is not null) end as accuracy,
    count(*) filter (where a.is_correct is not null) as attempts
    from public.question_attempts a
    join public.questions q on q.id = a.question_id
    where a.user_id = v_user_id
      and a.answered_at >= now() - make_interval(days => least(greatest(coalesce(p_days, 90), 1), 730))
    group by q.subject_id, q.unit_id
  ) summary;
  return jsonb_build_object('items', v_items, 'minimum_attempts_for_judgement', 5);
end;
$$;

create or replace function public.request_friendship(p_target_user_id uuid)
returns public.friendships
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_friendship public.friendships;
begin
  if p_target_user_id = v_user_id then
    raise exception 'VALIDATION_ERROR: cannot friend yourself' using errcode = '22023';
  end if;
  if public.is_blocked_between(p_target_user_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if not exists (select 1 from public.profiles
                 where id = p_target_user_id and status = 'active') then
    raise exception 'NOT_FOUND' using errcode = 'P0002';
  end if;
  if (select count(*) from public.friendships
      where requester_id = v_user_id and requested_at >= now() - interval '1 day') >= 20 then
    raise exception 'RATE_LIMITED' using errcode = 'P0001';
  end if;

  select * into v_friendship from public.friendships
  where least(requester_id, addressee_id) = least(v_user_id, p_target_user_id)
    and greatest(requester_id, addressee_id) = greatest(v_user_id, p_target_user_id)
  for update;

  if found then
    if v_friendship.status in ('pending','accepted') then
      return v_friendship;
    end if;
    update public.friendships
    set requester_id = v_user_id, addressee_id = p_target_user_id,
        status = 'pending', requested_at = now(), responded_at = null
    where id = v_friendship.id
    returning * into v_friendship;
    return v_friendship;
  end if;

  insert into public.friendships(requester_id, addressee_id)
  values (v_user_id, p_target_user_id)
  returning * into v_friendship;
  return v_friendship;
end;
$$;

create or replace function public.respond_friendship(
  p_friendship_id uuid,
  p_action text
)
returns public.friendships
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_friendship public.friendships;
begin
  select * into v_friendship from public.friendships
  where id = p_friendship_id for update;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;

  if p_action = 'accept' and v_friendship.addressee_id = v_user_id
     and v_friendship.status = 'pending'
     and not public.is_blocked_between(v_friendship.requester_id) then
    update public.friendships set status = 'accepted', responded_at = now()
    where id = p_friendship_id returning * into v_friendship;
  elsif p_action = 'reject' and v_friendship.addressee_id = v_user_id
        and v_friendship.status = 'pending' then
    update public.friendships set status = 'rejected', responded_at = now()
    where id = p_friendship_id returning * into v_friendship;
  elsif p_action = 'cancel' and v_friendship.requester_id = v_user_id
        and v_friendship.status = 'pending' then
    update public.friendships set status = 'cancelled', responded_at = now()
    where id = p_friendship_id returning * into v_friendship;
  else
    raise exception 'FORBIDDEN_OR_CONFLICT' using errcode = '42501';
  end if;
  return v_friendship;
end;
$$;

create or replace function public.block_user(p_target_user_id uuid, p_reason text default null)
returns public.blocks
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_block public.blocks;
begin
  if p_target_user_id = v_user_id then
    raise exception 'VALIDATION_ERROR: cannot block yourself' using errcode = '22023';
  end if;
  insert into public.blocks(blocker_id, blocked_id, reason)
  values (v_user_id, p_target_user_id, left(p_reason, 500))
  on conflict (blocker_id, blocked_id) do update set reason = excluded.reason
  returning * into v_block;
  update public.friendships
  set status = 'cancelled', responded_at = now()
  where status in ('pending','accepted')
    and least(requester_id, addressee_id) = least(v_user_id, p_target_user_id)
    and greatest(requester_id, addressee_id) = greatest(v_user_id, p_target_user_id);
  return v_block;
end;
$$;

create or replace function public.create_group(p_name text, p_description text default null)
returns public.groups
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_group public.groups;
begin
  if (select count(*) from public.groups
      where owner_id = v_user_id and created_at >= now() - interval '1 day') >= 5 then
    raise exception 'RATE_LIMITED' using errcode = 'P0001';
  end if;
  insert into public.groups(owner_id, name, description)
  values (v_user_id, trim(p_name), left(p_description, 2000))
  returning * into v_group;
  insert into public.group_members(group_id, user_id, role)
  values (v_group.id, v_user_id, 'owner');
  return v_group;
end;
$$;

create or replace function public.create_group_invite(
  p_group_id uuid,
  p_expires_at timestamptz default now() + interval '7 days',
  p_max_uses integer default 1
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_code text;
  v_invite public.group_invites;
begin
  if not public.has_group_role(p_group_id, array['owner','admin']) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_expires_at <= now() or p_expires_at > now() + interval '30 days'
     or p_max_uses < 1 or p_max_uses > 100 then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  v_code := translate(encode(public.gen_random_bytes(24), 'base64'), '+/=', '-_');
  insert into public.group_invites(
    group_id, created_by, invite_code_hash, expires_at, max_uses
  ) values (
    p_group_id, v_user_id,
    encode(public.digest(convert_to(v_code, 'UTF8'), 'sha256'), 'hex'),
    p_expires_at, p_max_uses
  ) returning * into v_invite;
  -- Raw code is returned once and never stored.
  return jsonb_build_object(
    'invite_id', v_invite.id, 'invite_code', v_code,
    'expires_at', v_invite.expires_at, 'max_uses', v_invite.max_uses
  );
end;
$$;

create or replace function public.join_group_with_invite(p_invite_code text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_invite public.group_invites;
  v_group public.groups;
  v_member public.group_members;
  v_active_count integer;
begin
  select * into v_invite from public.group_invites
  where invite_code_hash = encode(public.digest(convert_to(coalesce(p_invite_code, ''), 'UTF8'), 'sha256'), 'hex')
  for update;
  if not found or v_invite.revoked_at is not null
     or v_invite.expires_at <= now() or v_invite.used_count >= v_invite.max_uses then
    raise exception 'NOT_FOUND_OR_EXPIRED' using errcode = 'P0002';
  end if;
  select * into v_group from public.groups where id = v_invite.group_id;
  if v_group.status <> 'active' or v_group.deleted_at is not null
     or public.is_blocked_between(v_group.owner_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select * into v_member from public.group_members
  where group_id = v_group.id and user_id = v_user_id for update;
  if found and v_member.status = 'active' then
    return jsonb_build_object('group_id', v_group.id, 'already_member', true);
  end if;
  select count(*) into v_active_count from public.group_members
  where group_id = v_group.id and status = 'active';
  if v_active_count >= v_group.member_limit then
    raise exception 'CONFLICT: group is full' using errcode = 'P0001';
  end if;

  if found then
    update public.group_members
    set status = 'active', role = 'member', joined_at = now(), left_at = null
    where id = v_member.id returning * into v_member;
  else
    insert into public.group_members(group_id, user_id, role)
    values (v_group.id, v_user_id, 'member') returning * into v_member;
  end if;
  update public.group_invites set used_count = used_count + 1 where id = v_invite.id;
  return jsonb_build_object('group_id', v_group.id, 'already_member', false);
end;
$$;

create or replace function public.report_content(
  p_target_type text,
  p_target_id uuid,
  p_reason_code text,
  p_detail text default null
)
returns public.reports
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_report public.reports;
begin
  select * into v_report from public.reports
  where reporter_id = v_user_id and target_type = p_target_type
    and target_id = p_target_id and reason_code = p_reason_code
    and status in ('open','reviewing')
  order by created_at desc limit 1;
  if found then return v_report; end if;
  if (select count(*) from public.reports
      where reporter_id = v_user_id and created_at >= now() - interval '1 day') >= 20 then
    raise exception 'RATE_LIMITED' using errcode = 'P0001';
  end if;
  insert into public.reports(reporter_id, target_type, target_id, reason_code, detail)
  values (v_user_id, p_target_type, p_target_id, p_reason_code, left(p_detail, 4000))
  returning * into v_report;
  return v_report;
end;
$$;

create or replace function public.claim_mission_reward(
  p_user_mission_id uuid,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_user_mission public.user_missions;
  v_reward_xp integer;
  v_awarded integer;
begin
  select um into v_user_mission
  from public.user_missions um
  where um.id = p_user_mission_id and um.user_id = v_user_id
  for update;
  if found then
    select reward_xp into v_reward_xp from public.missions
    where id = v_user_mission.mission_id;
  end if;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if v_user_mission.status = 'claimed' then
    return jsonb_build_object('duplicate', true, 'xp_delta', 0);
  end if;
  if v_user_mission.status <> 'completed' then
    raise exception 'CONFLICT: mission is not completed' using errcode = 'P0001';
  end if;
  v_awarded := public.award_xp(
    v_user_id, 'mission_reward', 'user_mission', v_user_mission.id::text,
    v_reward_xp, coalesce(nullif(p_idempotency_key, ''), 'mission-claim:' || v_user_mission.id::text)
  );
  update public.user_missions
  set status = 'claimed', reward_claimed_at = now()
  where id = v_user_mission.id;
  return jsonb_build_object('duplicate', false, 'xp_delta', v_awarded);
end;
$$;

create or replace function public.get_ranking(
  p_period text default 'all_time',
  p_scope text default 'global',
  p_limit integer default 50
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_items jsonb;
begin
  if p_period <> 'all_time' or p_scope <> 'global' then
    raise exception 'VALIDATION_ERROR: only all_time/global ranking is implemented in this draft'
      using errcode = '22023';
  end if;
  select coalesce(jsonb_agg(item order by rank), '[]'::jsonb) into v_items
  from (
    select row_number() over (order by x.total_xp desc, x.level desc, p.id) as rank,
      jsonb_build_object(
        'rank', row_number() over (order by x.total_xp desc, x.level desc, p.id),
        'user_id', p.id,
        'display_name', coalesce(nullif(p.display_name, ''), p.username::text, '学習者'),
        'total_xp', x.total_xp, 'level', x.level,
        'is_me', p.id = v_user_id
      ) as item
    from public.user_xp x
    join public.profiles p on p.id = x.user_id
    join public.user_privacy_settings ps on ps.user_id = p.id
    where ps.ranking_opt_in and p.status = 'active'
      and not public.is_blocked_between(p.id)
    order by x.total_xp desc, x.level desc, p.id
    limit least(greatest(coalesce(p_limit, 50), 1), 100)
  ) ranking;
  return jsonb_build_object('items', v_items, 'period', p_period, 'scope', p_scope);
end;
$$;

create or replace function public.import_zero_study(
  p_payload jsonb,
  p_source_hash text,
  p_client_mutation_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_existing public.legacy_imports;
  v_key text;
  v_value jsonb;
  v_question_id uuid;
  v_attempts integer;
  v_correct integer;
  v_level smallint;
  v_last_wrong boolean;
  v_due_at timestamptz;
  v_last_answered_at timestamptz;
  v_imported_questions integer := 0;
  v_skipped_questions integer := 0;
  v_imported_days integer := 0;
  v_summary jsonb;
begin
  if p_payload is null or jsonb_typeof(p_payload) <> 'object'
     or pg_column_size(p_payload) > 1048576
     or p_source_hash is null or char_length(p_source_hash) < 16 then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;

  select * into v_existing from public.legacy_imports
  where user_id = v_user_id and source = 'zero-study' and source_hash = p_source_hash;
  if found then
    return jsonb_build_object('duplicate', true, 'summary', v_existing.summary);
  end if;

  -- answers is aggregate data. Do not fabricate individual attempts.
  for v_key, v_value in
    select key, value from jsonb_each(coalesce(p_payload->'answers', '{}'::jsonb))
  loop
    select id into v_question_id from public.questions where legacy_key = v_key;
    if v_question_id is null then
      v_skipped_questions := v_skipped_questions + 1;
      continue;
    end if;
    v_attempts := least(greatest(coalesce((v_value->>'attempts')::integer, 0), 0), 100000);
    v_correct := least(greatest(coalesce((v_value->>'correct')::integer, 0), 0), v_attempts);
    v_level := least(greatest(coalesce((v_value->>'level')::integer, 0), 0), 10)::smallint;
    v_last_wrong := coalesce((v_value->>'lastWrong')::boolean, false);
    v_due_at := case when v_value ? 'due'
      then to_timestamp((v_value->>'due')::double precision / 1000.0) else now() end;
    v_last_answered_at := case when v_value ? 'lastAnsweredAt'
      then to_timestamp((v_value->>'lastAnsweredAt')::double precision / 1000.0) else null end;

    insert into public.user_question_progress(
      user_id, question_id, attempts, correct_count, level, last_wrong,
      last_answered_at, source
    ) values (
      v_user_id, v_question_id, v_attempts, v_correct, v_level, v_last_wrong,
      v_last_answered_at, 'zero-study-import'
    )
    on conflict (user_id, question_id) do update
      set attempts = greatest(public.user_question_progress.attempts, excluded.attempts),
          correct_count = least(
            greatest(public.user_question_progress.correct_count, excluded.correct_count),
            greatest(public.user_question_progress.attempts, excluded.attempts)),
          level = greatest(public.user_question_progress.level, excluded.level),
          last_wrong = case
            when excluded.last_answered_at is not null
             and (public.user_question_progress.last_answered_at is null
                  or excluded.last_answered_at >= public.user_question_progress.last_answered_at)
            then excluded.last_wrong else public.user_question_progress.last_wrong end,
          last_answered_at = greatest(
            coalesce(public.user_question_progress.last_answered_at, excluded.last_answered_at),
            coalesce(excluded.last_answered_at, public.user_question_progress.last_answered_at));

    insert into public.reviews(
      user_id, target_type, question_id, state, level, due_at,
      last_reviewed_at, last_result
    ) values (
      v_user_id, 'question', v_question_id,
      case when v_level >= 5 then 'mastered' else 'learning' end,
      v_level, v_due_at, v_last_answered_at,
      case when v_last_wrong then 'incorrect' else 'correct' end
    )
    on conflict (user_id, question_id) where question_id is not null do update
      set level = greatest(public.reviews.level, excluded.level),
          state = case when greatest(public.reviews.level, excluded.level) >= 5
                       then 'mastered' else 'learning' end,
          due_at = least(public.reviews.due_at, excluded.due_at),
          last_reviewed_at = greatest(
            coalesce(public.reviews.last_reviewed_at, excluded.last_reviewed_at),
            coalesce(excluded.last_reviewed_at, public.reviews.last_reviewed_at));
    v_imported_questions := v_imported_questions + 1;
  end loop;

  for v_key, v_value in
    select key, value from jsonb_each(coalesce(p_payload->'days', '{}'::jsonb))
  loop
    if v_key !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then
      continue;
    end if;
    v_attempts := least(greatest(coalesce((v_value->>'solved')::integer, 0), 0), 100000);
    v_correct := least(greatest(coalesce((v_value->>'correct')::integer, 0), 0), v_attempts);
    insert into public.daily_study_stats(
      user_id, study_date, solved_count, correct_count, duration_seconds, source
    ) values (v_user_id, v_key::date, v_attempts, v_correct, null, 'zero-study-import')
    on conflict (user_id, study_date, source) do update
      set solved_count = greatest(public.daily_study_stats.solved_count, excluded.solved_count),
          correct_count = least(
            greatest(public.daily_study_stats.correct_count, excluded.correct_count),
            greatest(public.daily_study_stats.solved_count, excluded.solved_count));
    v_imported_days := v_imported_days + 1;
  end loop;

  v_summary := jsonb_build_object(
    'imported_questions', v_imported_questions,
    'skipped_questions', v_skipped_questions,
    'imported_days', v_imported_days,
    'client_mutation_id', p_client_mutation_id
  );
  insert into public.legacy_imports(
    user_id, source, source_hash, record_count, status, summary
  ) values (
    v_user_id, 'zero-study', p_source_hash,
    v_imported_questions + v_imported_days, 'completed', v_summary
  );
  return jsonb_build_object('duplicate', false, 'summary', v_summary);
end;
$$;

create or replace function public.admin_grant_role(
  p_user_id uuid,
  p_role text,
  p_permissions text[] default '{}',
  p_expires_at timestamptz default null,
  p_reason text default null,
  p_request_id uuid default null
)
returns public.admin_roles
language plpgsql
security definer
set search_path = ''
as $$
declare v_role public.admin_roles;
begin
  perform public.require_authenticated_user();
  if not public.has_admin_permission('admin.roles.manage') then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  insert into public.admin_roles(user_id, role, permissions, granted_by, expires_at)
  values (p_user_id, p_role, coalesce(p_permissions, '{}'), auth.uid(), p_expires_at)
  on conflict (user_id, role) where revoked_at is null do update
    set permissions = excluded.permissions, expires_at = excluded.expires_at,
        granted_by = excluded.granted_by, granted_at = now()
  returning * into v_role;
  perform public.write_admin_log('admin_role.grant', 'profile', p_user_id::text,
    p_reason, null, jsonb_build_object('role', p_role, 'permissions', p_permissions),
    p_request_id);
  return v_role;
end;
$$;

create or replace function public.admin_revoke_role(
  p_user_id uuid,
  p_role text,
  p_reason text default null,
  p_request_id uuid default null
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare v_count integer;
begin
  perform public.require_authenticated_user();
  if not public.has_admin_permission('admin.roles.manage') then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  -- TODO(operations): prevent revoking the last super_admin after the initial
  -- operator/bootstrap procedure is decided.
  update public.admin_roles set revoked_at = now()
  where user_id = p_user_id and role = p_role and revoked_at is null;
  get diagnostics v_count = row_count;
  if v_count > 0 then
    perform public.write_admin_log('admin_role.revoke', 'profile', p_user_id::text,
      p_reason, jsonb_build_object('role', p_role), null, p_request_id);
  end if;
  return v_count > 0;
end;
$$;

create or replace function public.admin_set_system_setting(
  p_key text,
  p_value jsonb,
  p_is_public boolean default false,
  p_description text default null,
  p_reason text default null,
  p_request_id uuid default null
)
returns public.system_settings
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_before public.system_settings;
  v_setting public.system_settings;
begin
  perform public.require_authenticated_user();
  if not public.has_admin_permission('system.settings.update') then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select * into v_before from public.system_settings where key = p_key;
  insert into public.system_settings(key, value, is_public, description, updated_by)
  values (p_key, p_value, p_is_public, p_description, auth.uid())
  on conflict (key) do update
    set value = excluded.value, is_public = excluded.is_public,
        description = coalesce(excluded.description, public.system_settings.description),
        updated_by = excluded.updated_by
  returning * into v_setting;
  perform public.write_admin_log('system_setting.update', 'system_setting', p_key,
    p_reason,
    case when v_before.key is null then null else to_jsonb(v_before) end,
    to_jsonb(v_setting), p_request_id);
  return v_setting;
end;
$$;

create or replace function public.admin_publish_question(
  p_question_id uuid,
  p_reason text default null,
  p_request_id uuid default null
)
returns public.questions
language plpgsql
security definer
set search_path = ''
as $$
declare v_question public.questions;
begin
  perform public.require_authenticated_user();
  if not public.has_admin_permission('questions.publish') then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  select * into v_question from public.questions where id = p_question_id for update;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if v_question.source_id is not null and not exists (
    select 1 from public.content_sources
    where id = v_question.source_id and rights_status = 'approved') then
    raise exception 'CONFLICT: content rights are not approved' using errcode = 'P0001';
  end if;
  if v_question.question_type = 'multiple_choice' and (
    select count(*) from public.question_choices
    where question_id = p_question_id and is_correct) <> 1 then
    raise exception 'CONFLICT: multiple-choice question must have exactly one correct choice'
      using errcode = 'P0001';
  end if;
  update public.questions
  set status = 'published', published_at = coalesce(published_at, now()),
      version = version + 1
  where id = p_question_id
  returning * into v_question;
  perform public.write_admin_log('question.publish', 'question', p_question_id::text,
    p_reason, null, jsonb_build_object('status', 'published', 'version', v_question.version),
    p_request_id);
  return v_question;
end;
$$;

create or replace function public.admin_resolve_report(
  p_report_id uuid,
  p_status text,
  p_resolution text,
  p_request_id uuid default null
)
returns public.reports
language plpgsql
security definer
set search_path = ''
as $$
declare v_report public.reports;
begin
  perform public.require_authenticated_user();
  if not public.has_admin_permission('reports.resolve') then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_status not in ('reviewing','resolved','dismissed') then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  update public.reports
  set status = p_status, resolution = left(p_resolution, 4000),
      assigned_admin_id = auth.uid(),
      resolved_at = case when p_status in ('resolved','dismissed') then now() else null end
  where id = p_report_id
  returning * into v_report;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  perform public.write_admin_log('report.resolve', 'report', p_report_id::text,
    p_resolution, null, jsonb_build_object('status', p_status), p_request_id);
  return v_report;
end;
$$;

-- Function privileges: no public/anon execution. Internal helpers stay private.
do $$
declare r record;
begin
  for r in
    select p.oid::regprocedure as signature, p.proname
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in (
        'require_authenticated_user','write_admin_log','award_xp','ensure_profile',
        'get_public_profile','get_catalog','get_question_batch','submit_answer',
        'get_review_queue','record_review_result','get_dashboard_summary',
        'get_weakness_summary','request_friendship','respond_friendship','block_user',
        'create_group','create_group_invite','join_group_with_invite','report_content',
        'claim_mission_reward','get_ranking','import_zero_study','admin_grant_role',
        'admin_revoke_role','admin_set_system_setting','admin_publish_question',
        'admin_resolve_report'
      )
  loop
    execute format('revoke all on function %s from public, anon, authenticated', r.signature);
    if r.proname not in ('require_authenticated_user','write_admin_log','award_xp') then
      execute format('grant execute on function %s to authenticated', r.signature);
    end if;
  end loop;
end;
$$;

-- TODO(sync): generic sync_mutations(mutations[]) is intentionally not
-- implemented yet. Define per-entity payload schemas, version/conflict rules
-- and payload-size limits before adding it; never accept scoring/XP/admin
-- operations through generic sync.
-- TODO(rate-limit): add server-side frequency limits for question batches,
-- answer submission, posts/comments and exports. Some friend/group/report
-- daily limits are enforced in RPCs above.
