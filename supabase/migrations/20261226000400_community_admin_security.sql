-- Study OS PHASE 7-9 connection layer (draft; not applied)
-- Community is private/invite-only. Admin authority is checked server-side.
-- Free tutor policy: no external AI provider/model/token/cost data is stored.

create table public.group_goals (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  created_by uuid not null references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  description text check (description is null or char_length(description) <= 2000),
  target_value numeric not null check (target_value > 0),
  current_value numeric not null default 0 check (current_value >= 0),
  unit text not null default '問' check (char_length(unit) between 1 and 30),
  starts_on date not null default current_date,
  ends_on date,
  status text not null default 'active' check (status in ('active','completed','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_on is null or ends_on >= starts_on)
);

create table public.group_challenges (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  created_by uuid not null references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 200),
  metric text not null check (char_length(metric) between 1 and 50),
  target_value numeric not null check (target_value > 0),
  starts_at timestamptz not null default now(),
  ends_at timestamptz not null,
  status text not null default 'active' check (status in ('active','completed','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at)
);

create table public.group_challenge_participants (
  challenge_id uuid not null references public.group_challenges(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  progress numeric not null default 0 check (progress >= 0),
  joined_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (challenge_id, user_id)
);

create table public.study_rooms (
  id uuid primary key default gen_random_uuid(),
  group_id uuid references public.groups(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 100),
  visibility text not null default 'private' check (visibility = 'private'),
  focus_minutes integer not null default 25 check (focus_minutes between 5 and 180),
  status text not null default 'open' check (status in ('open','closed','suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.study_room_members (
  room_id uuid not null references public.study_rooms(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'active' check (status in ('active','left','removed')),
  joined_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  primary key (room_id, user_id)
);

create table public.direct_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  status text not null default 'published' check (status in ('published','hidden','deleted')),
  read_at timestamptz,
  created_at timestamptz not null default now(),
  check (sender_id <> recipient_id)
);

create table public.login_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  event_type text not null default 'login' check (event_type in ('login','logout','password_change')),
  device_label text check (device_label is null or char_length(device_label) <= 100),
  created_at timestamptz not null default now()
);

create table public.account_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  request_type text not null check (request_type in ('export','delete')),
  status text not null default 'pending' check (status in ('pending','processing','completed','cancelled','rejected')),
  requested_by_admin uuid references public.profiles(id) on delete set null,
  note text check (note is null or char_length(note) <= 1000),
  requested_at timestamptz not null default now(),
  completed_at timestamptz,
  updated_at timestamptz not null default now()
);
create unique index account_requests_one_pending_idx
  on public.account_requests(user_id, request_type) where status in ('pending','processing');

create table public.system_errors (
  id uuid primary key default gen_random_uuid(),
  source text not null check (char_length(source) between 1 and 100),
  severity text not null default 'error' check (severity in ('info','warning','error','critical')),
  message text not null check (char_length(message) between 1 and 2000),
  context jsonb not null default '{}'::jsonb check (jsonb_typeof(context) = 'object'),
  status text not null default 'open' check (status in ('open','reviewing','resolved','ignored')),
  reported_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  updated_at timestamptz not null default now()
);

create table public.backup_jobs (
  id uuid primary key default gen_random_uuid(),
  requested_by uuid references public.profiles(id) on delete set null,
  job_type text not null check (job_type in ('backup','restore')),
  status text not null default 'pending' check (status in ('pending','running','completed','failed','cancelled')),
  storage_path text,
  checksum text,
  note text check (note is null or char_length(note) <= 1000),
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  updated_at timestamptz not null default now()
);

create table public.question_set_shares (
  id uuid primary key default gen_random_uuid(),
  question_set_id uuid not null references public.question_sets(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  recipient_user_id uuid references public.profiles(id) on delete cascade,
  recipient_group_id uuid references public.groups(id) on delete cascade,
  invite_code_hash text unique,
  expires_at timestamptz,
  accepted_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (recipient_user_id is null or recipient_group_id is null)
);

create table public.rate_limit_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  action text not null check (char_length(action) between 1 and 100),
  created_at timestamptz not null default now()
);

create table public.image_attachments (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  parent_type text not null check (parent_type in ('flashcard','note','profile')),
  parent_id uuid,
  storage_path text not null check (char_length(storage_path) between 1 and 500),
  mime_type text not null check (mime_type in ('image/jpeg','image/png','image/webp','image/gif')),
  size_bytes integer not null check (size_bytes between 1 and 2097152),
  width integer check (width is null or width between 1 and 4096),
  height integer check (height is null or height between 1 and 4096),
  status text not null default 'pending' check (status in ('pending','ready','rejected','deleted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.reports drop constraint if exists reports_target_type_check;
alter table public.reports add constraint reports_target_type_check
  check (target_type in ('profile','group','group_post','post_comment','flashcard_deck','question','ai_feedback','direct_message','study_room','group_challenge','question_set','other'));

create index group_goals_group_idx on public.group_goals(group_id, status);
create index group_challenges_group_idx on public.group_challenges(group_id, status, ends_at);
create index study_rooms_group_idx on public.study_rooms(group_id, status);
create index study_rooms_owner_idx on public.study_rooms(owner_id, status);
create index direct_messages_pair_idx on public.direct_messages(sender_id, recipient_id, created_at desc);
create index direct_messages_recipient_idx on public.direct_messages(recipient_id, read_at, created_at desc);
create index login_history_user_idx on public.login_history(user_id, created_at desc);
create index account_requests_status_idx on public.account_requests(status, requested_at);
create index system_errors_status_idx on public.system_errors(status, severity, created_at desc);
create index backup_jobs_status_idx on public.backup_jobs(status, created_at desc);
create index question_set_shares_set_idx on public.question_set_shares(question_set_id, revoked_at);
create index question_set_shares_recipient_idx on public.question_set_shares(recipient_user_id, recipient_group_id);
create index rate_limit_events_user_action_idx on public.rate_limit_events(user_id, action, created_at desc);
create index image_attachments_owner_idx on public.image_attachments(owner_id, parent_type, created_at desc);

do $$
declare t text;
begin
  foreach t in array array[
    'group_goals','group_challenges','group_challenge_participants','study_rooms',
    'study_room_members','direct_messages','login_history','account_requests',
    'system_errors','backup_jobs','question_set_shares','rate_limit_events','image_attachments'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from public, anon, authenticated', t);
    execute format('grant select on table public.%I to authenticated', t);
  end loop;
end;
$$;

create policy group_goals_select_member on public.group_goals for select to authenticated
  using (public.is_group_member(group_id) or public.has_admin_permission('community.read'));
create policy group_challenges_select_member on public.group_challenges for select to authenticated
  using (public.is_group_member(group_id) or public.has_admin_permission('community.read'));
create policy group_challenge_participants_select_member on public.group_challenge_participants for select to authenticated
  using (exists (select 1 from public.group_challenges c where c.id = challenge_id and public.is_group_member(c.group_id))
    or public.has_admin_permission('community.read'));
create policy study_rooms_select_member on public.study_rooms for select to authenticated
  using (owner_id = auth.uid()
    or (group_id is not null and public.is_group_member(group_id))
    or exists (select 1 from public.study_room_members m where m.room_id = id and m.user_id = auth.uid() and m.status = 'active')
    or public.has_admin_permission('community.read'));
create policy study_room_members_select_member on public.study_room_members for select to authenticated
  using (user_id = auth.uid()
    or exists (select 1 from public.study_room_members mine where mine.room_id = room_id and mine.user_id = auth.uid() and mine.status = 'active')
    or public.has_admin_permission('community.read'));
create policy direct_messages_select_party on public.direct_messages for select to authenticated
  using ((sender_id = auth.uid() or recipient_id = auth.uid()) and status = 'published'
    or public.has_admin_permission('community.read'));
create policy login_history_select_own on public.login_history for select to authenticated
  using (user_id = auth.uid() or public.has_admin_permission('users.read'));
create policy account_requests_select_own_or_admin on public.account_requests for select to authenticated
  using (user_id = auth.uid() or public.has_admin_permission('users.read'));
create policy system_errors_select_admin on public.system_errors for select to authenticated
  using (public.has_admin_permission('system.errors.read') or public.has_admin_permission('analytics.read'));
create policy backup_jobs_select_admin on public.backup_jobs for select to authenticated
  using (public.has_admin_permission('backup.manage'));
create policy question_set_shares_select_party on public.question_set_shares for select to authenticated
  using (owner_id = auth.uid() or recipient_user_id = auth.uid()
    or (recipient_group_id is not null and public.is_group_member(recipient_group_id))
    or public.has_admin_permission('content.read'));
create policy rate_limit_events_select_own on public.rate_limit_events for select to authenticated
  using (user_id = auth.uid());
create policy image_attachments_select_own on public.image_attachments for select to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('community.read'));

-- Shared question sets become readable only to named recipients/group members.
create or replace function public.can_read_question_set(p_question_set_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null and exists (
    select 1 from public.question_sets qs
    where qs.id = p_question_set_id and (
      qs.owner_id = auth.uid()
      or (qs.visibility = 'public' and qs.status = 'published')
      or public.has_admin_permission('content.read')
      or exists (
        select 1 from public.question_set_shares s
        where s.question_set_id = qs.id and s.revoked_at is null
          and (s.expires_at is null or s.expires_at > now())
          and (s.recipient_user_id = auth.uid()
            or (s.recipient_group_id is not null and public.is_group_member(s.recipient_group_id)))
      )
    )
  );
$$;

create or replace function public.check_rate_limit(p_action text, p_limit integer, p_window_seconds integer)
returns void language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user();
begin
  if (select count(*) from public.rate_limit_events
      where user_id = v_user_id and action = p_action
        and created_at >= now() - make_interval(secs => greatest(p_window_seconds, 1))) >= greatest(p_limit, 1) then
    raise exception 'RATE_LIMITED' using errcode = 'P0001';
  end if;
  insert into public.rate_limit_events(user_id, action) values (v_user_id, left(p_action, 100));
end;
$$;

create or replace function public.require_admin_permission(p_permission text)
returns uuid language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user();
begin
  if not public.has_admin_permission(p_permission) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  return v_user_id;
end;
$$;

create or replace function public.get_my_admin_context()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_roles text[];
  v_permissions text[] := array[
    'analytics.read','users.read','users.suspend','users.delete','content.read','content.write',
    'questions.publish','subjects.write','units.write','tutor_templates.write','tutor.read',
    'tutor.limits','notifications.manage','missions.manage','ranking.manage','reports.read',
    'reports.resolve','community.read','community.moderate','announcements.manage','theme.manage',
    'security.manage','admin.roles.manage','audit.read','backup.manage','system.errors.read',
    'system.settings.update'
  ];
  v_granted text[];
begin
  select coalesce(array_agg(distinct role), '{}') into v_roles
  from public.admin_roles
  where user_id = v_user_id and revoked_at is null and (expires_at is null or expires_at > now());
  select coalesce(array_agg(p), '{}') into v_granted
  from unnest(v_permissions) p where public.has_admin_permission(p);
  return jsonb_build_object(
    'is_admin', cardinality(v_roles) > 0,
    'roles', to_jsonb(v_roles),
    'permissions', to_jsonb(v_granted)
  );
end;
$$;

create or replace function public.search_profile_by_username(p_username text)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_items jsonb;
begin
  -- Exact username only: no broad people search for minors.
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', p.id, 'username', p.username::text,
    'display_name', coalesce(nullif(p.display_name,''), p.username::text, '学習者'),
    'is_me', p.id = v_user_id
  )), '[]'::jsonb) into v_items
  from public.profiles p
  where p.username = trim(p_username)::public.citext and p.status = 'active'
    and not public.is_blocked_between(p.id);
  return v_items;
end;
$$;

create or replace function public.get_community_state()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user();
begin
  return jsonb_build_object(
    'profile', (select to_jsonb(p) - 'target_school' - 'bio' from public.profiles p where p.id = v_user_id),
    'privacy', coalesce((select to_jsonb(ps) from public.user_privacy_settings ps where ps.user_id = v_user_id),
      jsonb_build_object('profile_visibility','private','ranking_opt_in',false,'share_study_summary',false,'tutor_history_sync',false,'notification_preferences','{}'::jsonb)),
    'friendships', coalesce((select jsonb_agg(to_jsonb(item) order by requested_at desc) from (
      select f.*, jsonb_build_object(
        'id', other.id, 'username', other.username::text,
        'display_name', coalesce(nullif(other.display_name,''), other.username::text, '学習者')
      ) as other_profile,
      case when ps.share_study_summary and f.status = 'accepted' then (
        select jsonb_build_object('total_xp', x.total_xp, 'level', x.level, 'current_streak', x.current_streak)
        from public.user_xp x where x.user_id = other.id
      ) else null end as study_summary
      from public.friendships f
      join public.profiles other on other.id = case when f.requester_id = v_user_id then f.addressee_id else f.requester_id end
      left join public.user_privacy_settings ps on ps.user_id = other.id
      where f.requester_id = v_user_id or f.addressee_id = v_user_id
    ) item), '[]'::jsonb),
    'blocks', coalesce((select jsonb_agg(to_jsonb(b) || jsonb_build_object('display_name', coalesce(nullif(p.display_name,''), p.username::text, '学習者')))
      from public.blocks b join public.profiles p on p.id = b.blocked_id where b.blocker_id = v_user_id), '[]'::jsonb),
    'groups', coalesce((select jsonb_agg(to_jsonb(g) || jsonb_build_object('my_role', gm.role, 'member_count',
        (select count(*) from public.group_members x where x.group_id = g.id and x.status = 'active')) order by g.created_at desc)
      from public.groups g join public.group_members gm on gm.group_id = g.id
      where gm.user_id = v_user_id and gm.status = 'active' and g.status = 'active'), '[]'::jsonb),
    'notifications', coalesce((select jsonb_agg(to_jsonb(n) order by n.created_at desc)
      from (select * from public.notifications where user_id = v_user_id order by created_at desc limit 50) n), '[]'::jsonb),
    'announcements', coalesce((select jsonb_agg(to_jsonb(a) order by a.starts_at desc)
      from public.announcements a where a.is_published and a.starts_at <= now() and (a.ends_at is null or a.ends_at > now())), '[]'::jsonb),
    'rooms', coalesce((select jsonb_agg(to_jsonb(r) || jsonb_build_object('member_count',
        (select count(*) from public.study_room_members m where m.room_id = r.id and m.status = 'active'),
        'joined', exists (select 1 from public.study_room_members m where m.room_id = r.id and m.user_id = v_user_id and m.status = 'active')) order by r.created_at desc)
      from public.study_rooms r
      where r.status = 'open' and (r.owner_id = v_user_id
        or (r.group_id is not null and public.is_group_member(r.group_id))
        or exists (select 1 from public.study_room_members m where m.room_id = r.id and m.user_id = v_user_id and m.status = 'active'))), '[]'::jsonb),
    'shares', coalesce((select jsonb_agg(to_jsonb(s) || jsonb_build_object('title', qs.title) order by s.created_at desc)
      from public.question_set_shares s join public.question_sets qs on qs.id = s.question_set_id
      where s.revoked_at is null and (s.owner_id = v_user_id or s.recipient_user_id = v_user_id
        or (s.recipient_group_id is not null and public.is_group_member(s.recipient_group_id)))), '[]'::jsonb)
  );
end;
$$;

create or replace function public.delete_friendship(p_friendship_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_count integer;
begin
  perform public.check_rate_limit('friendship.delete', 30, 86400);
  delete from public.friendships where id = p_friendship_id
    and (requester_id = v_user_id or addressee_id = v_user_id);
  get diagnostics v_count = row_count;
  if v_count = 0 then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  return true;
end;
$$;

create or replace function public.unblock_user(p_target_user_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_count integer;
begin
  delete from public.blocks where blocker_id = v_user_id and blocked_id = p_target_user_id;
  get diagnostics v_count = row_count;
  return v_count > 0;
end;
$$;

create or replace function public.leave_group(p_group_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_role text;
begin
  select role into v_role from public.group_members
  where group_id = p_group_id and user_id = v_user_id and status = 'active' for update;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if v_role = 'owner' then
    raise exception 'CONFLICT: owner must transfer ownership or delete the group first' using errcode = 'P0001';
  end if;
  update public.group_members set status = 'left', left_at = now()
  where group_id = p_group_id and user_id = v_user_id;
  return true;
end;
$$;

create or replace function public.get_group_detail(p_group_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user();
begin
  if not public.is_group_member(p_group_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  return jsonb_build_object(
    'group', (select to_jsonb(g) from public.groups g where g.id = p_group_id),
    'members', coalesce((select jsonb_agg(jsonb_build_object(
        'user_id', gm.user_id, 'role', gm.role, 'joined_at', gm.joined_at,
        'username', p.username::text,
        'display_name', coalesce(nullif(p.display_name,''), p.username::text, '学習者'),
        'study_summary', case when coalesce(ps.share_study_summary,false) then (
          select jsonb_build_object('total_xp', x.total_xp, 'level', x.level, 'current_streak', x.current_streak)
          from public.user_xp x where x.user_id = p.id) else null end
      ) order by gm.joined_at)
      from public.group_members gm join public.profiles p on p.id = gm.user_id
      left join public.user_privacy_settings ps on ps.user_id = p.id
      where gm.group_id = p_group_id and gm.status = 'active'
        and not public.is_blocked_between(p.id)), '[]'::jsonb),
    'posts', coalesce((select jsonb_agg(to_jsonb(post) || jsonb_build_object(
        'author_name', coalesce(nullif(p.display_name,''), p.username::text, '学習者'),
        'comments', coalesce((select jsonb_agg(to_jsonb(c) || jsonb_build_object(
            'author_name', coalesce(nullif(cp.display_name,''), cp.username::text, '学習者')) order by c.created_at)
          from public.post_comments c join public.profiles cp on cp.id = c.author_id
          where c.post_id = post.id and c.status = 'published' and not public.is_blocked_between(c.author_id)), '[]'::jsonb)
      ) order by post.created_at desc)
      from (select * from public.group_posts where group_id = p_group_id and status = 'published'
        and not public.is_blocked_between(author_id) order by created_at desc limit 50) post
      join public.profiles p on p.id = post.author_id), '[]'::jsonb),
    'goals', coalesce((select jsonb_agg(to_jsonb(g) order by g.created_at desc)
      from public.group_goals g where g.group_id = p_group_id and g.status <> 'archived'), '[]'::jsonb),
    'challenges', coalesce((select jsonb_agg(to_jsonb(c) || jsonb_build_object(
        'participants', coalesce((select jsonb_agg(jsonb_build_object(
            'user_id', cp.user_id, 'progress', cp.progress,
            'display_name', coalesce(nullif(p.display_name,''), p.username::text, '学習者')) order by cp.progress desc)
          from public.group_challenge_participants cp join public.profiles p on p.id = cp.user_id
          where cp.challenge_id = c.id), '[]'::jsonb),
        'joined', exists (select 1 from public.group_challenge_participants cp where cp.challenge_id = c.id and cp.user_id = v_user_id)
      ) order by c.ends_at)
      from public.group_challenges c where c.group_id = p_group_id and c.status = 'active'), '[]'::jsonb),
    'rooms', coalesce((select jsonb_agg(to_jsonb(r) order by r.created_at desc)
      from public.study_rooms r where r.group_id = p_group_id and r.status = 'open'), '[]'::jsonb)
  );
end;
$$;

create or replace function public.create_group_post(p_group_id uuid, p_post_type text, p_body text)
returns public.group_posts language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_post public.group_posts;
begin
  perform public.check_rate_limit('group.post', 30, 3600);
  if not public.is_group_member(p_group_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  if p_post_type not in ('study_report','encouragement','announcement','question') then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  insert into public.group_posts(group_id, author_id, post_type, body)
  values (p_group_id, v_user_id, p_post_type, trim(p_body)) returning * into v_post;
  return v_post;
end;
$$;

create or replace function public.create_post_comment(p_post_id uuid, p_body text)
returns public.post_comments language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_comment public.post_comments; v_post public.group_posts;
begin
  perform public.check_rate_limit('group.comment', 60, 3600);
  select * into v_post from public.group_posts where id = p_post_id and status = 'published';
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if not public.is_group_member(v_post.group_id) or public.is_blocked_between(v_post.author_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  insert into public.post_comments(post_id, author_id, body)
  values (p_post_id, v_user_id, trim(p_body)) returning * into v_comment;
  if v_post.author_id <> v_user_id then
    insert into public.notifications(user_id, notification_type, title, body, link_path, related_type, related_id)
    values (v_post.author_id, 'group_comment', '応援・コメントが届きました', left(trim(p_body), 200), '#/community', 'group_post', p_post_id);
  end if;
  return v_comment;
end;
$$;

create or replace function public.update_privacy_settings(
  p_profile_visibility text, p_ranking_opt_in boolean, p_share_study_summary boolean,
  p_tutor_history_sync boolean, p_notification_preferences jsonb
) returns public.user_privacy_settings language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_row public.user_privacy_settings;
begin
  if p_profile_visibility not in ('private','friends','group') then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  insert into public.user_privacy_settings(
    user_id, profile_visibility, ranking_opt_in, share_study_summary,
    tutor_history_sync, notification_preferences
  ) values (
    v_user_id, p_profile_visibility, coalesce(p_ranking_opt_in,false),
    coalesce(p_share_study_summary,false), coalesce(p_tutor_history_sync,false),
    coalesce(p_notification_preferences, '{}'::jsonb)
  ) on conflict (user_id) do update set
    profile_visibility = excluded.profile_visibility,
    ranking_opt_in = excluded.ranking_opt_in,
    share_study_summary = excluded.share_study_summary,
    tutor_history_sync = excluded.tutor_history_sync,
    notification_preferences = excluded.notification_preferences
  returning * into v_row;
  update public.profiles set visibility = case when p_profile_visibility = 'group' then 'group'
    when p_profile_visibility = 'friends' then 'friends' else 'private' end
  where id = v_user_id;
  return v_row;
end;
$$;

create or replace function public.mark_notifications_read(p_notification_id uuid default null)
returns integer language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_count integer;
begin
  update public.notifications set read_at = coalesce(read_at, now())
  where user_id = v_user_id and (p_notification_id is null or id = p_notification_id);
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

create or replace function public.create_group_goal(
  p_group_id uuid, p_title text, p_target_value numeric, p_unit text
) returns public.group_goals language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_row public.group_goals;
begin
  perform public.check_rate_limit('group.goal', 20, 86400);
  if not public.is_group_member(p_group_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  insert into public.group_goals(group_id, created_by, title, target_value, unit)
  values (p_group_id, v_user_id, trim(p_title), p_target_value, trim(p_unit)) returning * into v_row;
  return v_row;
end;
$$;

create or replace function public.update_group_goal_progress(p_goal_id uuid, p_current_value numeric)
returns public.group_goals language plpgsql security definer set search_path = '' as $$
declare v_row public.group_goals;
begin
  perform public.require_authenticated_user();
  select * into v_row from public.group_goals where id = p_goal_id for update;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if not public.is_group_member(v_row.group_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  update public.group_goals set current_value = greatest(0, p_current_value),
    status = case when p_current_value >= target_value then 'completed' else 'active' end
  where id = p_goal_id returning * into v_row;
  return v_row;
end;
$$;

create or replace function public.create_group_challenge(
  p_group_id uuid, p_title text, p_metric text, p_target_value numeric, p_ends_at timestamptz
) returns public.group_challenges language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_row public.group_challenges;
begin
  perform public.check_rate_limit('group.challenge', 10, 86400);
  if not public.is_group_member(p_group_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  if p_ends_at <= now() or p_ends_at > now() + interval '90 days' then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  insert into public.group_challenges(group_id, created_by, title, metric, target_value, ends_at)
  values (p_group_id, v_user_id, trim(p_title), trim(p_metric), p_target_value, p_ends_at)
  returning * into v_row;
  insert into public.group_challenge_participants(challenge_id, user_id) values (v_row.id, v_user_id);
  return v_row;
end;
$$;

create or replace function public.join_group_challenge(p_challenge_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_challenge public.group_challenges;
begin
  select * into v_challenge from public.group_challenges where id = p_challenge_id and status = 'active';
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if not public.is_group_member(v_challenge.group_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  insert into public.group_challenge_participants(challenge_id, user_id)
  values (p_challenge_id, v_user_id) on conflict do nothing;
  return true;
end;
$$;

create or replace function public.update_group_challenge_progress(p_challenge_id uuid, p_progress numeric)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_count integer;
begin
  update public.group_challenge_participants set progress = greatest(0, p_progress), updated_at = now()
  where challenge_id = p_challenge_id and user_id = v_user_id;
  get diagnostics v_count = row_count;
  if v_count = 0 then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  return true;
end;
$$;

create or replace function public.create_study_room(p_title text, p_group_id uuid default null, p_focus_minutes integer default 25)
returns public.study_rooms language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_room public.study_rooms;
begin
  perform public.check_rate_limit('study.room', 10, 86400);
  if p_group_id is not null and not public.is_group_member(p_group_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  insert into public.study_rooms(group_id, owner_id, title, focus_minutes)
  values (p_group_id, v_user_id, trim(p_title), least(180, greatest(5, p_focus_minutes)))
  returning * into v_room;
  insert into public.study_room_members(room_id, user_id) values (v_room.id, v_user_id);
  return v_room;
end;
$$;

create or replace function public.join_study_room(p_room_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_room public.study_rooms;
begin
  select * into v_room from public.study_rooms where id = p_room_id and status = 'open';
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if v_room.owner_id <> v_user_id and (v_room.group_id is null or not public.is_group_member(v_room.group_id)) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if public.is_blocked_between(v_room.owner_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  insert into public.study_room_members(room_id, user_id) values (p_room_id, v_user_id)
  on conflict (room_id, user_id) do update set status = 'active', joined_at = now(), last_seen_at = now();
  return true;
end;
$$;

create or replace function public.leave_study_room(p_room_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user();
begin
  update public.study_room_members set status = 'left', last_seen_at = now()
  where room_id = p_room_id and user_id = v_user_id;
  return found;
end;
$$;

create or replace function public.send_direct_message(p_recipient_id uuid, p_body text)
returns public.direct_messages language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_message public.direct_messages;
begin
  perform public.check_rate_limit('direct.message', 60, 3600);
  if not public.are_friends(p_recipient_id) then
    raise exception 'FORBIDDEN: messages are friends-only' using errcode = '42501';
  end if;
  insert into public.direct_messages(sender_id, recipient_id, body)
  values (v_user_id, p_recipient_id, trim(p_body)) returning * into v_message;
  insert into public.notifications(user_id, notification_type, title, body, link_path, related_type, related_id)
  values (p_recipient_id, 'direct_message', '友達からメッセージ', left(trim(p_body), 200), '#/community', 'direct_message', v_message.id);
  return v_message;
end;
$$;

create or replace function public.list_direct_messages(p_other_user_id uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_items jsonb;
begin
  if not public.are_friends(p_other_user_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  update public.direct_messages set read_at = coalesce(read_at, now())
  where sender_id = p_other_user_id and recipient_id = v_user_id;
  select coalesce(jsonb_agg(to_jsonb(m) order by m.created_at), '[]'::jsonb) into v_items
  from (select * from public.direct_messages
    where status = 'published' and ((sender_id = v_user_id and recipient_id = p_other_user_id)
      or (sender_id = p_other_user_id and recipient_id = v_user_id))
    order by created_at desc limit 100) m;
  return v_items;
end;
$$;

create or replace function public.share_question_set(
  p_question_set_id uuid, p_visibility text,
  p_recipient_user_id uuid default null, p_recipient_group_id uuid default null,
  p_create_invite boolean default false
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_user_id uuid := public.require_authenticated_user();
  v_set public.question_sets; v_share public.question_set_shares; v_code text;
begin
  perform public.check_rate_limit('question_set.share', 30, 86400);
  select * into v_set from public.question_sets where id = p_question_set_id for update;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  if v_set.owner_id <> v_user_id and not public.has_admin_permission('content.write') then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_visibility not in ('private','shared','public') then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  if p_recipient_user_id is not null and not public.are_friends(p_recipient_user_id) then
    raise exception 'FORBIDDEN: recipient must be a friend' using errcode = '42501';
  end if;
  if p_recipient_group_id is not null and not public.is_group_member(p_recipient_group_id) then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  update public.question_sets set visibility = p_visibility,
    status = case when p_visibility = 'private' then status else 'published' end
  where id = p_question_set_id;
  if p_create_invite then
    v_code := translate(encode(public.gen_random_bytes(24), 'base64'), '+/=', '-_');
  end if;
  insert into public.question_set_shares(
    question_set_id, owner_id, recipient_user_id, recipient_group_id,
    invite_code_hash, expires_at
  ) values (
    p_question_set_id, v_user_id, p_recipient_user_id, p_recipient_group_id,
    case when v_code is null then null else encode(public.digest(convert_to(v_code,'UTF8'),'sha256'),'hex') end,
    case when v_code is null then null else now() + interval '30 days' end
  ) returning * into v_share;
  return jsonb_build_object('share_id', v_share.id, 'invite_code', v_code, 'visibility', p_visibility);
end;
$$;

create or replace function public.accept_question_set_share(p_invite_code text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_share public.question_set_shares;
begin
  perform public.check_rate_limit('question_set.accept', 30, 86400);
  select * into v_share from public.question_set_shares
  where invite_code_hash = encode(public.digest(convert_to(coalesce(p_invite_code,''),'UTF8'),'sha256'),'hex')
    and revoked_at is null and (expires_at is null or expires_at > now()) for update;
  if not found then raise exception 'NOT_FOUND_OR_EXPIRED' using errcode = 'P0002'; end if;
  if public.is_blocked_between(v_share.owner_id) then raise exception 'FORBIDDEN' using errcode = '42501'; end if;
  update public.question_set_shares set recipient_user_id = v_user_id, accepted_at = now()
  where id = v_share.id;
  return jsonb_build_object('question_set_id', v_share.question_set_id, 'accepted', true);
end;
$$;

create or replace function public.record_login_event(p_device_label text default 'Webブラウザ')
returns public.login_history language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_row public.login_history;
begin
  perform public.check_rate_limit('login.history', 30, 86400);
  insert into public.login_history(user_id, device_label)
  values (v_user_id, left(coalesce(p_device_label,'Webブラウザ'), 100)) returning * into v_row;
  update public.profiles set last_seen_at = now() where id = v_user_id;
  return v_row;
end;
$$;

create or replace function public.list_login_history(p_limit integer default 50)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_items jsonb;
begin
  select coalesce(jsonb_agg(to_jsonb(h) order by h.created_at desc), '[]'::jsonb) into v_items
  from (select * from public.login_history where user_id = v_user_id
    order by created_at desc limit least(100, greatest(1, coalesce(p_limit,50)))) h;
  return v_items;
end;
$$;

create or replace function public.request_account_action(p_request_type text)
returns public.account_requests language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_row public.account_requests;
begin
  perform public.check_rate_limit('account.request', 5, 86400);
  if p_request_type not in ('export','delete') then raise exception 'VALIDATION_ERROR' using errcode = '22023'; end if;
  select * into v_row from public.account_requests
  where user_id = v_user_id and request_type = p_request_type and status in ('pending','processing')
  order by requested_at desc limit 1;
  if found then return v_row; end if;
  insert into public.account_requests(user_id, request_type)
  values (v_user_id, p_request_type) returning * into v_row;
  return v_row;
end;
$$;

create or replace function public.cancel_account_request(p_request_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_count integer;
begin
  update public.account_requests set status = 'cancelled', updated_at = now()
  where id = p_request_id and user_id = v_user_id and status = 'pending';
  get diagnostics v_count = row_count;
  return v_count > 0;
end;
$$;

create or replace function public.list_account_requests()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_items jsonb;
begin
  select coalesce(jsonb_agg(to_jsonb(r) order by r.requested_at desc), '[]'::jsonb) into v_items
  from public.account_requests r where r.user_id = v_user_id;
  return v_items;
end;
$$;

create or replace function public.get_maintenance_status()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform public.require_authenticated_user();
  return jsonb_build_object(
    'maintenance', coalesce((select value from public.system_settings where key = 'maintenance' and is_public), '{"enabled":false}'::jsonb),
    'banner', coalesce((select to_jsonb(a) from public.announcements a
      where a.announcement_type in ('banner','maintenance') and a.is_published
        and a.starts_at <= now() and (a.ends_at is null or a.ends_at > now())
      order by a.starts_at desc limit 1), 'null'::jsonb),
    'theme', coalesce((select value from public.system_settings where key = 'theme' and is_public), '{}'::jsonb)
  );
end;
$$;

create or replace function public.admin_dashboard()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('analytics.read');
  return jsonb_build_object(
    'users', (select count(*) from public.profiles),
    'active_users_7d', (select count(*) from public.profiles where last_seen_at >= now() - interval '7 days'),
    'questions', (select count(*) from public.questions),
    'published_questions', (select count(*) from public.questions where status = 'published'),
    'attempts_7d', (select count(*) from public.question_attempts where answered_at >= now() - interval '7 days'),
    'accuracy_7d', (select case when count(*) filter (where is_correct is not null) = 0 then null
      else round(count(*) filter (where is_correct)::numeric / count(*) filter (where is_correct is not null), 4) end
      from public.question_attempts where answered_at >= now() - interval '7 days'),
    'groups', (select count(*) from public.groups where status = 'active'),
    'open_reports', (select count(*) from public.reports where status in ('open','reviewing')),
    'open_errors', (select count(*) from public.system_errors where status in ('open','reviewing')),
    'pending_account_requests', (select count(*) from public.account_requests where status in ('pending','processing')),
    'tutor_executions_7d', (select coalesce(sum(execution_count),0) from public.ai_usage where occurred_on >= current_date - 7),
    'subject_accuracy', coalesce((select jsonb_agg(item) from (
      select jsonb_build_object('subject_id', q.subject_id, 'attempts', count(*),
        'accuracy', case when count(*) filter (where a.is_correct is not null) = 0 then null
          else round(count(*) filter (where a.is_correct)::numeric / count(*) filter (where a.is_correct is not null),4) end) item
      from public.question_attempts a join public.questions q on q.id = a.question_id
      group by q.subject_id) s), '[]'::jsonb)
  );
end;
$$;

create or replace function public.admin_search_users(p_query text default '', p_limit integer default 50)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb;
begin
  perform public.require_admin_permission('users.read');
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', p.id, 'username', p.username::text, 'display_name', p.display_name,
    'status', p.status, 'school_level', p.school_level, 'grade', p.grade,
    'last_seen_at', p.last_seen_at, 'created_at', p.created_at,
    'roles', coalesce((select jsonb_agg(ar.role) from public.admin_roles ar
      where ar.user_id = p.id and ar.revoked_at is null), '[]'::jsonb)
  ) order by p.created_at desc), '[]'::jsonb) into v_items
  from (select * from public.profiles
    where coalesce(p_query,'') = '' or username::text ilike '%' || p_query || '%'
      or display_name ilike '%' || p_query || '%' or id::text = p_query
    order by created_at desc limit least(100, greatest(1, coalesce(p_limit,50)))) p;
  return v_items;
end;
$$;

create or replace function public.admin_user_detail(p_user_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('users.read');
  return jsonb_build_object(
    'profile', (select to_jsonb(p) from public.profiles p where p.id = p_user_id),
    'privacy', (select to_jsonb(ps) from public.user_privacy_settings ps where ps.user_id = p_user_id),
    'xp', (select to_jsonb(x) from public.user_xp x where x.user_id = p_user_id),
    'attempts', (select count(*) from public.question_attempts where user_id = p_user_id),
    'accuracy', (select case when count(*) filter (where is_correct is not null) = 0 then null
      else round(count(*) filter (where is_correct)::numeric / count(*) filter (where is_correct is not null),4) end
      from public.question_attempts where user_id = p_user_id),
    'groups', coalesce((select jsonb_agg(jsonb_build_object('id',g.id,'name',g.name,'role',gm.role))
      from public.group_members gm join public.groups g on g.id = gm.group_id
      where gm.user_id = p_user_id and gm.status = 'active'), '[]'::jsonb),
    'reports_against', (select count(*) from public.reports where target_type = 'profile' and target_id = p_user_id),
    'login_history', coalesce((select jsonb_agg(to_jsonb(h) order by h.created_at desc)
      from (select * from public.login_history where user_id = p_user_id order by created_at desc limit 20) h), '[]'::jsonb),
    'account_requests', coalesce((select jsonb_agg(to_jsonb(r) order by r.requested_at desc)
      from public.account_requests r where r.user_id = p_user_id), '[]'::jsonb)
  );
end;
$$;

create or replace function public.admin_set_user_status(
  p_user_id uuid, p_status text, p_reason text, p_request_id uuid default null
) returns public.profiles language plpgsql security definer set search_path = '' as $$
declare v_before public.profiles; v_after public.profiles;
begin
  perform public.require_admin_permission('users.suspend');
  if p_status not in ('active','suspended') then raise exception 'VALIDATION_ERROR' using errcode = '22023'; end if;
  select * into v_before from public.profiles where id = p_user_id for update;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  update public.profiles set status = p_status where id = p_user_id returning * into v_after;
  perform public.write_admin_log('user.status.update','profile',p_user_id::text,p_reason,
    jsonb_build_object('status',v_before.status), jsonb_build_object('status',v_after.status), p_request_id);
  return v_after;
end;
$$;

create or replace function public.admin_request_user_deletion(
  p_user_id uuid, p_reason text, p_request_id uuid default null
) returns public.account_requests language plpgsql security definer set search_path = '' as $$
declare v_admin uuid := public.require_admin_permission('users.delete'); v_row public.account_requests;
begin
  -- Auth user deletion itself must run in a privileged Edge Function.
  select * into v_row from public.account_requests
  where user_id = p_user_id and request_type = 'delete' and status in ('pending','processing') limit 1;
  if not found then
    insert into public.account_requests(user_id, request_type, requested_by_admin, note)
    values (p_user_id, 'delete', v_admin, left(p_reason,1000)) returning * into v_row;
  end if;
  perform public.write_admin_log('user.deletion.request','profile',p_user_id::text,p_reason,null,
    jsonb_build_object('request_id',v_row.id),p_request_id);
  return v_row;
end;
$$;

create or replace function public.admin_content_overview()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('content.read');
  return jsonb_build_object(
    'subjects', coalesce((select jsonb_agg(to_jsonb(s) order by s.sort_order) from public.subjects s), '[]'::jsonb),
    'units', coalesce((select jsonb_agg(to_jsonb(u) order by u.sort_order) from public.units u), '[]'::jsonb),
    'questions', coalesce((select jsonb_agg(jsonb_build_object(
        'id',q.id,'subject_id',q.subject_id,'unit_id',q.unit_id,'question_type',q.question_type,
        'difficulty',q.difficulty,'status',q.status,'prompt',q.prompt,'explanation',q.explanation,
        'source_id',q.source_id,'version',q.version,'updated_at',q.updated_at) order by q.updated_at desc)
      from (select * from public.questions order by updated_at desc limit 100) q), '[]'::jsonb),
    'sources', coalesce((select jsonb_agg(to_jsonb(s) order by s.created_at desc) from public.content_sources s), '[]'::jsonb),
    'question_sets', coalesce((select jsonb_agg(to_jsonb(qs) order by qs.updated_at desc)
      from (select * from public.question_sets order by updated_at desc limit 100) qs), '[]'::jsonb),
    'missions', coalesce((select jsonb_agg(to_jsonb(m) order by m.created_at desc) from public.missions m), '[]'::jsonb),
    'announcements', coalesce((select jsonb_agg(to_jsonb(a) order by a.starts_at desc) from public.announcements a), '[]'::jsonb),
    'tutor_templates', coalesce((select jsonb_agg(to_jsonb(t) order by t.updated_at desc) from public.tutor_templates t), '[]'::jsonb),
    'settings', coalesce((select jsonb_agg(to_jsonb(s) order by s.key) from public.system_settings s), '[]'::jsonb)
  );
end;
$$;

create or replace function public.admin_tutor_summary()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('tutor.read');
  return jsonb_build_object(
    'policy', 'free_on_device_rules',
    'executions', coalesce((select jsonb_agg(item) from (
      select jsonb_build_object('feature',feature,'rule_version',rule_version,
        'executions',sum(execution_count),'errors',sum(execution_count) filter (where result_status = 'error'),
        'no_match',sum(execution_count) filter (where result_status = 'no_match'),
        'avg_duration_ms',round(avg(duration_ms)::numeric,1)) item
      from public.ai_usage where occurred_on >= current_date - 30
      group by feature, rule_version) s), '[]'::jsonb),
    'feedback', coalesce((select jsonb_agg(to_jsonb(f) order by f.created_at desc)
      from (select * from public.ai_feedback order by created_at desc limit 50) f), '[]'::jsonb),
    'templates', coalesce((select jsonb_agg(to_jsonb(t) order by t.updated_at desc) from public.tutor_templates t), '[]'::jsonb),
    'limits', coalesce((select value from public.system_settings where key = 'tutor.limits'), '{}'::jsonb)
  );
end;
$$;

create or replace function public.admin_list_reports(p_limit integer default 100)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb;
begin
  perform public.require_admin_permission('reports.read');
  select coalesce(jsonb_agg(to_jsonb(r) order by r.created_at desc), '[]'::jsonb) into v_items
  from (select * from public.reports order by created_at desc
    limit least(200, greatest(1, coalesce(p_limit,100)))) r;
  return v_items;
end;
$$;

create or replace function public.admin_community_overview()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('community.read');
  return jsonb_build_object(
    'groups', coalesce((select jsonb_agg(to_jsonb(g) || jsonb_build_object('member_count',
        (select count(*) from public.group_members m where m.group_id = g.id and m.status='active'))
      order by g.created_at desc) from (select * from public.groups order by created_at desc limit 100) g), '[]'::jsonb),
    'recent_posts', coalesce((select jsonb_agg(to_jsonb(p) order by p.created_at desc)
      from (select * from public.group_posts order by created_at desc limit 50) p), '[]'::jsonb),
    'rooms', coalesce((select jsonb_agg(to_jsonb(r) order by r.created_at desc)
      from (select * from public.study_rooms order by created_at desc limit 50) r), '[]'::jsonb),
    'ranking_opt_in_users', (select count(*) from public.user_privacy_settings where ranking_opt_in),
    'open_reports', (select count(*) from public.reports where status in ('open','reviewing'))
  );
end;
$$;

create or replace function public.admin_moderate_content(
  p_target_type text, p_target_id uuid, p_action text, p_reason text, p_request_id uuid default null
) returns boolean language plpgsql security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('community.moderate');
  if p_target_type = 'group_post' then
    update public.group_posts set status = case when p_action = 'restore' then 'published' else 'hidden' end,
      deleted_at = case when p_action = 'restore' then null else now() end where id = p_target_id;
  elsif p_target_type = 'post_comment' then
    update public.post_comments set status = case when p_action = 'restore' then 'published' else 'hidden' end,
      deleted_at = case when p_action = 'restore' then null else now() end where id = p_target_id;
  elsif p_target_type = 'direct_message' then
    update public.direct_messages set status = case when p_action = 'restore' then 'published' else 'hidden' end
    where id = p_target_id;
  elsif p_target_type = 'group' then
    update public.groups set status = case when p_action = 'restore' then 'active' else 'suspended' end
    where id = p_target_id;
  elsif p_target_type = 'study_room' then
    update public.study_rooms set status = case when p_action = 'restore' then 'open' else 'suspended' end
    where id = p_target_id;
  else
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  perform public.write_admin_log('community.moderate',p_target_type,p_target_id::text,p_reason,null,
    jsonb_build_object('action',p_action),p_request_id);
  return true;
end;
$$;

create or replace function public.admin_send_notification(
  p_title text, p_body text, p_audience text default 'all', p_request_id uuid default null
) returns integer language plpgsql security definer set search_path = '' as $$
declare v_count integer;
begin
  perform public.require_admin_permission('notifications.manage');
  perform public.check_rate_limit('admin.notification', 10, 86400);
  insert into public.notifications(user_id, notification_type, title, body, link_path)
  select p.id, 'admin_notice', trim(p_title), trim(p_body), '#/community'
  from public.profiles p
  left join public.user_privacy_settings ps on ps.user_id = p.id
  where p.status = 'active'
    and (p_audience = 'all' or (p_audience = 'ranking_opt_in' and coalesce(ps.ranking_opt_in,false)));
  get diagnostics v_count = row_count;
  perform public.write_admin_log('notification.send','notification',null,p_title,null,
    jsonb_build_object('audience',p_audience,'recipients',v_count),p_request_id);
  return v_count;
end;
$$;

create or replace function public.admin_list_logs(p_limit integer default 100)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb;
begin
  perform public.require_admin_permission('audit.read');
  select coalesce(jsonb_agg(to_jsonb(l) order by l.created_at desc), '[]'::jsonb) into v_items
  from (select * from public.admin_logs order by created_at desc
    limit least(200, greatest(1, coalesce(p_limit,100)))) l;
  return v_items;
end;
$$;

create or replace function public.report_system_error(
  p_source text, p_message text, p_severity text default 'error', p_context jsonb default '{}'::jsonb
) returns public.system_errors language plpgsql security definer set search_path = '' as $$
declare v_user_id uuid := public.require_authenticated_user(); v_row public.system_errors;
begin
  perform public.check_rate_limit('system.error.report', 20, 3600);
  insert into public.system_errors(source, severity, message, context, reported_by)
  values (left(p_source,100), case when p_severity in ('info','warning','error','critical') then p_severity else 'error' end,
    left(p_message,2000), coalesce(p_context,'{}'::jsonb), v_user_id)
  returning * into v_row;
  return v_row;
end;
$$;

create or replace function public.admin_list_system_errors(p_limit integer default 100)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb;
begin
  perform public.require_admin_permission('system.errors.read');
  select coalesce(jsonb_agg(to_jsonb(e) order by e.created_at desc), '[]'::jsonb) into v_items
  from (select * from public.system_errors order by created_at desc
    limit least(200, greatest(1, coalesce(p_limit,100)))) e;
  return v_items;
end;
$$;

create or replace function public.admin_resolve_system_error(
  p_error_id uuid, p_status text, p_request_id uuid default null
) returns boolean language plpgsql security definer set search_path = '' as $$
begin
  perform public.require_admin_permission('system.errors.read');
  if p_status not in ('reviewing','resolved','ignored') then
    raise exception 'VALIDATION_ERROR' using errcode = '22023';
  end if;
  update public.system_errors set status = p_status,
    resolved_at = case when p_status in ('resolved','ignored') then now() else null end
  where id = p_error_id;
  if not found then raise exception 'NOT_FOUND' using errcode = 'P0002'; end if;
  perform public.write_admin_log('system_error.update','system_error',p_error_id::text,null,null,
    jsonb_build_object('status',p_status),p_request_id);
  return true;
end;
$$;

create or replace function public.admin_list_backup_jobs(p_limit integer default 50)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb;
begin
  perform public.require_admin_permission('backup.manage');
  select coalesce(jsonb_agg(to_jsonb(j) order by j.created_at desc), '[]'::jsonb) into v_items
  from (select * from public.backup_jobs order by created_at desc
    limit least(100, greatest(1, coalesce(p_limit,50)))) j;
  return v_items;
end;
$$;

create or replace function public.admin_create_backup_job(
  p_job_type text, p_note text default null, p_request_id uuid default null
) returns public.backup_jobs language plpgsql security definer set search_path = '' as $$
declare v_admin uuid := public.require_admin_permission('backup.manage'); v_row public.backup_jobs;
begin
  if p_job_type not in ('backup','restore') then raise exception 'VALIDATION_ERROR' using errcode = '22023'; end if;
  insert into public.backup_jobs(requested_by, job_type, note)
  values (v_admin, p_job_type, left(p_note,1000)) returning * into v_row;
  perform public.write_admin_log('backup_job.create','backup_job',v_row.id::text,p_note,null,
    jsonb_build_object('job_type',p_job_type,'status','pending'),p_request_id);
  return v_row;
end;
$$;

create or replace function public.admin_list_roles()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_items jsonb;
begin
  perform public.require_admin_permission('admin.roles.manage');
  select coalesce(jsonb_agg(to_jsonb(ar) || jsonb_build_object(
      'username', p.username::text, 'display_name', p.display_name) order by ar.granted_at desc), '[]'::jsonb)
  into v_items
  from public.admin_roles ar join public.profiles p on p.id = ar.user_id
  where ar.revoked_at is null;
  return v_items;
end;
$$;

-- Function privileges for this migration.
do $$
declare r record;
begin
  for r in
    select p.oid::regprocedure as signature, p.proname
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname in (
      'check_rate_limit','require_admin_permission','get_my_admin_context',
      'search_profile_by_username','get_community_state','delete_friendship','unblock_user',
      'leave_group','get_group_detail','create_group_post','create_post_comment',
      'update_privacy_settings','mark_notifications_read','create_group_goal',
      'update_group_goal_progress','create_group_challenge','join_group_challenge',
      'update_group_challenge_progress','create_study_room','join_study_room','leave_study_room',
      'send_direct_message','list_direct_messages','share_question_set','accept_question_set_share',
      'record_login_event','list_login_history','request_account_action','cancel_account_request',
      'list_account_requests','get_maintenance_status','admin_dashboard','admin_search_users',
      'admin_user_detail','admin_set_user_status','admin_request_user_deletion',
      'admin_content_overview','admin_tutor_summary','admin_list_reports','admin_community_overview',
      'admin_moderate_content','admin_send_notification','admin_list_logs','report_system_error',
      'admin_list_system_errors','admin_resolve_system_error','admin_list_backup_jobs',
      'admin_create_backup_job','admin_list_roles'
    )
  loop
    execute format('revoke all on function %s from public, anon, authenticated', r.signature);
    if r.proname not in ('check_rate_limit','require_admin_permission') then
      execute format('grant execute on function %s to authenticated', r.signature);
    end if;
  end loop;
end;
$$;

-- TODO(storage): create private buckets for profile/flashcard/note images and
-- storage.objects policies keyed by owner id. Do not expose personal photos.
-- TODO(edge): account export/delete, backup/restore execution and push
-- dispatch require privileged Edge Functions and operational review.


-- Expand role-to-permission mapping for PHASE 8 menus. Explicit permissions
-- in admin_roles.permissions still work; super_admin retains all permissions.
create or replace function public.has_admin_permission(p_permission text)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.admin_roles ar
    where ar.user_id = auth.uid()
      and ar.revoked_at is null
      and (ar.expires_at is null or ar.expires_at > now())
      and (
        ar.role = 'super_admin'
        or '*' = any(ar.permissions)
        or p_permission = any(ar.permissions)
        or (ar.role = 'admin' and p_permission in (
          'analytics.read','users.read','users.suspend','community.read','community.moderate',
          'notifications.manage','missions.manage','ranking.manage','announcements.manage',
          'reports.read','reports.resolve','tutor.read','tutor.limits','theme.manage',
          'security.manage','system.errors.read'
        ))
        or (ar.role = 'content_admin' and p_permission in (
          'content.read','content.write','questions.publish','subjects.write',
          'units.write','tutor_templates.write','tutor.read','missions.manage'
        ))
        or (ar.role = 'support_admin' and p_permission in (
          'users.read','reports.read','reports.resolve','community.read','community.moderate'
        ))
        or (ar.role = 'viewer_admin' and p_permission in (
          'analytics.read','audit.read','community.read','content.read','tutor.read','system.errors.read'
        ))
      )
  );
$$;

-- Community writes go through rate-limited RPCs, not direct table inserts.
revoke insert on public.group_posts, public.post_comments from authenticated;

-- Audit direct catalog CRUD performed through RLS-protected admin screens.
create or replace function public.audit_catalog_change()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_row jsonb := case when tg_op = 'DELETE' then to_jsonb(old) else to_jsonb(new) end;
begin
  if auth.uid() is not null then
    insert into public.admin_logs(admin_user_id, action, target_type, target_id, before_data, after_data)
    values (
      auth.uid(),
      tg_table_name || '.' || lower(tg_op),
      tg_table_name,
      v_row ->> 'id',
      case when tg_op in ('UPDATE','DELETE') then to_jsonb(old) else null end,
      case when tg_op in ('INSERT','UPDATE') then to_jsonb(new) else null end
    );
  end if;
  return case when tg_op = 'DELETE' then old else new end;
end;
$$;
revoke all on function public.audit_catalog_change() from public, anon, authenticated;

do $$
declare t text;
begin
  foreach t in array array[
    'subjects','units','questions','content_sources','missions',
    'announcements','tutor_templates'
  ] loop
    execute format('drop trigger if exists audit_catalog_change_trigger on public.%I', t);
    execute format(
      'create trigger audit_catalog_change_trigger after insert or update or delete on public.%I for each row execute function public.audit_catalog_change()',
      t
    );
  end loop;
end;
$$;
