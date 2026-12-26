-- Study OS helper functions, grants and RLS policies (draft; not applied)
-- Default posture: RLS on every public table, no anon table access, and only
-- explicit authenticated grants. Security-definer helpers return booleans or
-- minimal data and always derive the caller from auth.uid().

create or replace function public.current_profile_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid();
$$;

create or replace function public.has_admin_permission(p_permission text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.admin_roles ar
    where ar.user_id = auth.uid()
      and ar.revoked_at is null
      and (ar.expires_at is null or ar.expires_at > now())
      and (
        ar.role = 'super_admin'
        or '*' = any(ar.permissions)
        or p_permission = any(ar.permissions)
        or (ar.role = 'admin' and p_permission in (
          'users.read','users.suspend','community.read','community.moderate',
          'notifications.manage','missions.manage','ranking.manage','announcements.manage'
        ))
        or (ar.role = 'content_admin' and p_permission in (
          'content.read','content.write','questions.publish','subjects.write',
          'units.write','tutor_templates.write','missions.manage'
        ))
        or (ar.role = 'support_admin' and p_permission in (
          'users.read','reports.read','reports.resolve','community.read'
        ))
        or (ar.role = 'viewer_admin' and p_permission in (
          'analytics.read','audit.read','community.read','content.read'
        ))
      )
  );
$$;

create or replace function public.is_blocked_between(p_other_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.blocks b
    where (b.blocker_id = auth.uid() and b.blocked_id = p_other_user_id)
       or (b.blocker_id = p_other_user_id and b.blocked_id = auth.uid())
  );
$$;

create or replace function public.are_friends(p_other_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.friendships f
    where f.status = 'accepted'
      and ((f.requester_id = auth.uid() and f.addressee_id = p_other_user_id)
        or (f.requester_id = p_other_user_id and f.addressee_id = auth.uid()))
  ) and not public.is_blocked_between(p_other_user_id);
$$;

create or replace function public.is_group_member(p_group_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1
    from public.group_members gm
    join public.groups g on g.id = gm.group_id
    where gm.group_id = p_group_id
      and gm.user_id = auth.uid()
      and gm.status = 'active'
      and g.status = 'active'
      and g.deleted_at is null
  );
$$;

create or replace function public.has_group_role(p_group_id uuid, p_roles text[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.group_members gm
    where gm.group_id = p_group_id
      and gm.user_id = auth.uid()
      and gm.status = 'active'
      and gm.role = any(p_roles)
  );
$$;

create or replace function public.share_active_group(p_other_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1
    from public.group_members mine
    join public.group_members theirs on theirs.group_id = mine.group_id
    join public.groups g on g.id = mine.group_id
    where mine.user_id = auth.uid()
      and theirs.user_id = p_other_user_id
      and mine.status = 'active'
      and theirs.status = 'active'
      and g.status = 'active'
      and g.deleted_at is null
  );
$$;

create or replace function public.can_view_profile(p_target_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null
    and not public.is_blocked_between(p_target_user_id)
    and exists (
      select 1
      from public.profiles p
      left join public.user_privacy_settings ps on ps.user_id = p.id
      where p.id = p_target_user_id
        and p.status = 'active'
        and (
          p.id = auth.uid()
          or coalesce(ps.profile_visibility, 'private') = 'friends'
             and public.are_friends(p.id)
          or coalesce(ps.profile_visibility, 'private') = 'group'
             and public.share_active_group(p.id)
        )
    );
$$;

create or replace function public.can_read_question_set(p_question_set_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.question_sets qs
    where qs.id = p_question_set_id
      and (
        qs.owner_id = auth.uid()
        or (qs.visibility = 'public' and qs.status = 'published')
        or public.has_admin_permission('content.read')
      )
  );
$$;

create or replace function public.can_read_flashcard_deck(p_deck_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.flashcard_decks d
    where d.id = p_deck_id
      and (
        d.owner_id = auth.uid()
        or (d.visibility = 'public' and d.status = 'published')
        or public.has_admin_permission('content.read')
      )
  );
$$;

create or replace function public.owns_note(p_note_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.notes n
    where n.id = p_note_id and n.user_id = auth.uid() and n.deleted_at is null
  );
$$;

create or replace function public.owns_ai_conversation(p_conversation_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.ai_conversations c
    where c.id = p_conversation_id and c.user_id = auth.uid() and c.deleted_at is null
  );
$$;

-- Enable RLS on every public table created by this project. The explicit list
-- makes review easier than silently depending on catalog state.
do $$
declare t text;
begin
  foreach t in array array[
    'profiles','content_sources','subjects','units','questions','question_choices',
    'question_sets','question_set_items','question_attempts','question_bookmarks',
    'user_question_progress','daily_study_stats','flashcard_decks','flashcards',
    'reviews','study_sessions','study_plans','study_tasks','test_results','notes',
    'note_tags','note_tag_links','achievements','user_achievements','user_xp',
    'xp_events','missions','user_missions','blocks','friendships','groups',
    'group_members','group_invites','group_posts','post_comments','notifications',
    'ai_conversations','ai_messages','ai_feedback','ai_usage','tutor_templates',
    'admin_roles','admin_logs','reports','system_settings','user_privacy_settings',
    'announcements','legacy_imports','sync_mutations'
  ]
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from public, anon, authenticated', t);
  end loop;
end;
$$;

-- Helper execution is needed by RLS policies. They expose only caller-relative
-- booleans; anon receives no execute grant.
revoke all on function public.current_profile_id() from public, anon;
revoke all on function public.has_admin_permission(text) from public, anon;
revoke all on function public.is_blocked_between(uuid) from public, anon;
revoke all on function public.are_friends(uuid) from public, anon;
revoke all on function public.is_group_member(uuid) from public, anon;
revoke all on function public.has_group_role(uuid, text[]) from public, anon;
revoke all on function public.share_active_group(uuid) from public, anon;
revoke all on function public.can_view_profile(uuid) from public, anon;
revoke all on function public.can_read_question_set(uuid) from public, anon;
revoke all on function public.can_read_flashcard_deck(uuid) from public, anon;
revoke all on function public.owns_note(uuid) from public, anon;
revoke all on function public.owns_ai_conversation(uuid) from public, anon;
grant execute on function public.current_profile_id() to authenticated;
grant execute on function public.has_admin_permission(text) to authenticated;
grant execute on function public.is_blocked_between(uuid) to authenticated;
grant execute on function public.are_friends(uuid) to authenticated;
grant execute on function public.is_group_member(uuid) to authenticated;
grant execute on function public.has_group_role(uuid, text[]) to authenticated;
grant execute on function public.share_active_group(uuid) to authenticated;
grant execute on function public.can_view_profile(uuid) to authenticated;
grant execute on function public.can_read_question_set(uuid) to authenticated;
grant execute on function public.can_read_flashcard_deck(uuid) to authenticated;
grant execute on function public.owns_note(uuid) to authenticated;
grant execute on function public.owns_ai_conversation(uuid) to authenticated;

-- Profiles: direct table access is self-only (plus users.read admins). Safe
-- friend/group profile fields are returned by get_public_profile() RPC.
grant select on public.profiles to authenticated;
grant update (username, display_name, avatar_path, school_level, grade,
              target_school, bio, visibility, timezone, last_seen_at, version)
  on public.profiles to authenticated;
create policy profiles_select_self_or_admin on public.profiles
  for select to authenticated
  using (id = auth.uid() or public.has_admin_permission('users.read'));
create policy profiles_update_self on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

-- Catalog/content definitions.
grant select, insert, update, delete on public.subjects, public.units,
  public.achievements, public.missions, public.tutor_templates,
  public.announcements to authenticated;
create policy subjects_select_published_or_content_admin on public.subjects
  for select to authenticated
  using (is_published or public.has_admin_permission('content.read'));
create policy subjects_write_content_admin on public.subjects
  for all to authenticated
  using (public.has_admin_permission('subjects.write'))
  with check (public.has_admin_permission('subjects.write'));

create policy units_select_published_or_content_admin on public.units
  for select to authenticated
  using (is_published or public.has_admin_permission('content.read'));
create policy units_write_content_admin on public.units
  for all to authenticated
  using (public.has_admin_permission('units.write'))
  with check (public.has_admin_permission('units.write'));

create policy achievements_select_published_or_admin on public.achievements
  for select to authenticated
  using (is_published or public.has_admin_permission('content.read'));
create policy achievements_write_content_admin on public.achievements
  for all to authenticated
  using (public.has_admin_permission('content.write'))
  with check (public.has_admin_permission('content.write'));

create policy missions_select_published_or_admin on public.missions
  for select to authenticated
  using (
    (is_published and (starts_at is null or starts_at <= now())
      and (ends_at is null or ends_at > now()))
    or public.has_admin_permission('missions.manage')
  );
create policy missions_write_admin on public.missions
  for all to authenticated
  using (public.has_admin_permission('missions.manage'))
  with check (public.has_admin_permission('missions.manage'));

create policy tutor_templates_select_published_or_admin on public.tutor_templates
  for select to authenticated
  using (status = 'published' or public.has_admin_permission('content.read'));
create policy tutor_templates_write_content_admin on public.tutor_templates
  for all to authenticated
  using (public.has_admin_permission('tutor_templates.write'))
  with check (public.has_admin_permission('tutor_templates.write'));

create policy announcements_select_current_or_admin on public.announcements
  for select to authenticated
  using (
    (is_published and starts_at <= now() and (ends_at is null or ends_at > now()))
    or public.has_admin_permission('announcements.manage')
  );
create policy announcements_write_admin on public.announcements
  for all to authenticated
  using (public.has_admin_permission('announcements.manage'))
  with check (public.has_admin_permission('announcements.manage'));

-- Questions and choices contain secrets. Only authors/content admins may use
-- direct table access; learners use get_question_batch/submit_answer RPCs.
grant select, insert, update, delete on public.questions, public.question_choices to authenticated;
create policy questions_author_or_content_admin on public.questions
  for all to authenticated
  using (author_id = auth.uid() or public.has_admin_permission('content.read'))
  with check (
    (author_id = auth.uid() and status in ('draft','review'))
    or public.has_admin_permission('content.write')
  );
create policy question_choices_author_or_content_admin on public.question_choices
  for all to authenticated
  using (exists (
    select 1 from public.questions q
    where q.id = question_id
      and (q.author_id = auth.uid() or public.has_admin_permission('content.read'))
  ))
  with check (exists (
    select 1 from public.questions q
    where q.id = question_id
      and ((q.author_id = auth.uid() and q.status in ('draft','review'))
        or public.has_admin_permission('content.write'))
  ));

grant select, insert, update, delete on public.content_sources to authenticated;
create policy content_sources_content_admin on public.content_sources
  for all to authenticated
  using (public.has_admin_permission('content.read'))
  with check (public.has_admin_permission('content.write'));

-- Question sets: private by default; shared visibility is not granted until a
-- sharing-recipient model is designed (TODO).
grant select, insert, update, delete on public.question_sets, public.question_set_items to authenticated;
create policy question_sets_select_readable on public.question_sets
  for select to authenticated
  using (owner_id = auth.uid()
    or (visibility = 'public' and status = 'published')
    or public.has_admin_permission('content.read'));
create policy question_sets_insert_own on public.question_sets
  for insert to authenticated
  with check (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy question_sets_update_own_or_admin on public.question_sets
  for update to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('content.write'))
  with check (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy question_sets_delete_own_or_admin on public.question_sets
  for delete to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy question_set_items_select_readable_set on public.question_set_items
  for select to authenticated using (public.can_read_question_set(question_set_id));
create policy question_set_items_write_owner_or_admin on public.question_set_items
  for all to authenticated
  using (exists (select 1 from public.question_sets qs
                 where qs.id = question_set_id
                   and (qs.owner_id = auth.uid() or public.has_admin_permission('content.write'))))
  with check (exists (select 1 from public.question_sets qs
                      where qs.id = question_set_id
                        and (qs.owner_id = auth.uid() or public.has_admin_permission('content.write'))));

-- Server-scored / server-maintained learning records: read own only.
grant select on public.question_attempts, public.user_question_progress,
  public.daily_study_stats, public.reviews, public.user_xp, public.xp_events,
  public.user_missions, public.user_achievements, public.legacy_imports,
  public.sync_mutations to authenticated;
create policy question_attempts_select_own on public.question_attempts
  for select to authenticated using (user_id = auth.uid());
create policy user_question_progress_select_own on public.user_question_progress
  for select to authenticated using (user_id = auth.uid());
create policy daily_study_stats_select_own on public.daily_study_stats
  for select to authenticated using (user_id = auth.uid());
create policy reviews_select_own on public.reviews
  for select to authenticated using (user_id = auth.uid());
create policy user_xp_select_own on public.user_xp
  for select to authenticated using (user_id = auth.uid());
create policy xp_events_select_own on public.xp_events
  for select to authenticated using (user_id = auth.uid());
create policy user_missions_select_own on public.user_missions
  for select to authenticated using (user_id = auth.uid());
create policy user_achievements_select_own on public.user_achievements
  for select to authenticated using (user_id = auth.uid());
create policy legacy_imports_select_own on public.legacy_imports
  for select to authenticated using (user_id = auth.uid());
create policy sync_mutations_select_own on public.sync_mutations
  for select to authenticated using (user_id = auth.uid());

-- Ordinary owner CRUD.
grant select, insert, update, delete on public.question_bookmarks,
  public.study_sessions, public.study_plans, public.study_tasks,
  public.test_results, public.notes, public.note_tags, public.blocks,
  public.user_privacy_settings to authenticated;

create policy question_bookmarks_own on public.question_bookmarks
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy study_sessions_own on public.study_sessions
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy study_plans_own on public.study_plans
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy study_tasks_own on public.study_tasks
  for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid() and (plan_id is null or exists (
    select 1 from public.study_plans p where p.id = plan_id and p.user_id = auth.uid()
  )));
create policy test_results_own on public.test_results
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
-- Notes sharing is intentionally disabled until recipients/permissions exist.
create policy notes_own on public.notes
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy note_tags_own on public.note_tags
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy blocks_own on public.blocks
  for all to authenticated using (blocker_id = auth.uid()) with check (blocker_id = auth.uid());
create policy user_privacy_settings_own on public.user_privacy_settings
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on public.note_tag_links to authenticated;
create policy note_tag_links_own_note_and_tag on public.note_tag_links
  for all to authenticated
  using (public.owns_note(note_id) and exists (
    select 1 from public.note_tags t where t.id = tag_id and t.user_id = auth.uid()))
  with check (public.owns_note(note_id) and exists (
    select 1 from public.note_tags t where t.id = tag_id and t.user_id = auth.uid()));

-- Flashcards: owner or explicitly public published deck. Shared recipients TODO.
grant select, insert, update, delete on public.flashcard_decks, public.flashcards to authenticated;
create policy flashcard_decks_select_readable on public.flashcard_decks
  for select to authenticated
  using (owner_id = auth.uid()
    or (visibility = 'public' and status = 'published')
    or public.has_admin_permission('content.read'));
create policy flashcard_decks_insert_own on public.flashcard_decks
  for insert to authenticated
  with check (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy flashcard_decks_update_own_or_admin on public.flashcard_decks
  for update to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('content.write'))
  with check (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy flashcard_decks_delete_own_or_admin on public.flashcard_decks
  for delete to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy flashcards_select_readable_deck on public.flashcards
  for select to authenticated
  using (owner_id = auth.uid()
    or (status = 'published' and visibility = 'public'
      and public.can_read_flashcard_deck(deck_id)));
create policy flashcards_insert_own_deck on public.flashcards
  for insert to authenticated
  with check ((owner_id = auth.uid() or public.has_admin_permission('content.write'))
    and exists (select 1 from public.flashcard_decks d
                where d.id = deck_id
                  and (d.owner_id = auth.uid() or public.has_admin_permission('content.write'))));
create policy flashcards_update_own_or_admin on public.flashcards
  for update to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('content.write'))
  with check (owner_id = auth.uid() or public.has_admin_permission('content.write'));
create policy flashcards_delete_own_or_admin on public.flashcards
  for delete to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('content.write'));

-- Friendships: direct access is party-only; request/respond RPCs enforce
-- state transitions, blocking and rate limits.
grant select, delete on public.friendships to authenticated;
create policy friendships_select_party on public.friendships
  for select to authenticated
  using (requester_id = auth.uid() or addressee_id = auth.uid());
create policy friendships_delete_party on public.friendships
  for delete to authenticated
  using (requester_id = auth.uid() or addressee_id = auth.uid());

-- Groups are private/invite-only. Creation/join/role changes use RPCs.
grant select, delete on public.groups to authenticated;
grant update (name, description, status, deleted_at, version) on public.groups to authenticated;
create policy groups_select_member_or_moderator on public.groups
  for select to authenticated
  using (public.is_group_member(id) or public.has_admin_permission('community.read'));
create policy groups_update_owner_or_moderator on public.groups
  for update to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('community.moderate'))
  with check (visibility = 'private' and join_policy = 'invite_only'
    and (owner_id = auth.uid() or public.has_admin_permission('community.moderate')));
create policy groups_delete_owner_or_moderator on public.groups
  for delete to authenticated
  using (owner_id = auth.uid() or public.has_admin_permission('community.moderate'));

grant select, delete on public.group_members to authenticated;
create policy group_members_select_member_or_moderator on public.group_members
  for select to authenticated
  using (user_id = auth.uid() or public.is_group_member(group_id)
    or public.has_admin_permission('community.read'));
create policy group_members_delete_self_or_group_admin on public.group_members
  for delete to authenticated
  using ((user_id = auth.uid() and role <> 'owner')
    or (user_id <> auth.uid() and public.has_group_role(group_id, array['owner','admin']))
    or public.has_admin_permission('community.moderate'));

grant select on public.group_invites to authenticated;
create policy group_invites_select_group_admin on public.group_invites
  for select to authenticated
  using (public.has_group_role(group_id, array['owner','admin'])
    or public.has_admin_permission('community.moderate'));

grant select, insert, delete on public.group_posts, public.post_comments to authenticated;
grant update (body, attachment_paths, edited_at) on public.group_posts to authenticated;
grant update (body) on public.post_comments to authenticated;
create policy group_posts_select_member_not_blocked on public.group_posts
  for select to authenticated
  using ((public.is_group_member(group_id) and status = 'published'
      and deleted_at is null and not public.is_blocked_between(author_id))
    or author_id = auth.uid()
    or public.has_admin_permission('community.read'));
create policy group_posts_insert_member on public.group_posts
  for insert to authenticated
  with check (author_id = auth.uid() and public.is_group_member(group_id) and status = 'published');
create policy group_posts_update_author_or_moderator on public.group_posts
  for update to authenticated
  using (author_id = auth.uid() or public.has_group_role(group_id, array['owner','admin'])
    or public.has_admin_permission('community.moderate'))
  with check (author_id = auth.uid() or public.has_group_role(group_id, array['owner','admin'])
    or public.has_admin_permission('community.moderate'));
create policy group_posts_delete_author_or_moderator on public.group_posts
  for delete to authenticated
  using (author_id = auth.uid() or public.has_group_role(group_id, array['owner','admin'])
    or public.has_admin_permission('community.moderate'));

create policy post_comments_select_member_not_blocked on public.post_comments
  for select to authenticated
  using ((status = 'published' and deleted_at is null
      and not public.is_blocked_between(author_id)
      and exists (select 1 from public.group_posts p
                  where p.id = post_id and public.is_group_member(p.group_id)))
    or author_id = auth.uid()
    or public.has_admin_permission('community.read'));
create policy post_comments_insert_member on public.post_comments
  for insert to authenticated
  with check (author_id = auth.uid() and status = 'published' and exists (
    select 1 from public.group_posts p
    where p.id = post_id and p.status = 'published' and p.deleted_at is null
      and public.is_group_member(p.group_id)
      and not public.is_blocked_between(p.author_id)
  ));
create policy post_comments_update_author_or_moderator on public.post_comments
  for update to authenticated
  using (author_id = auth.uid() or public.has_admin_permission('community.moderate')
    or exists (select 1 from public.group_posts p
               where p.id = post_id and public.has_group_role(p.group_id, array['owner','admin'])))
  with check (author_id = auth.uid() or public.has_admin_permission('community.moderate')
    or exists (select 1 from public.group_posts p
               where p.id = post_id and public.has_group_role(p.group_id, array['owner','admin'])));
create policy post_comments_delete_author_or_moderator on public.post_comments
  for delete to authenticated
  using (author_id = auth.uid() or public.has_admin_permission('community.moderate')
    or exists (select 1 from public.group_posts p
               where p.id = post_id and public.has_group_role(p.group_id, array['owner','admin'])));

-- Notifications are created server-side; recipients may only mark read.
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;
create policy notifications_select_own on public.notifications
  for select to authenticated using (user_id = auth.uid());
create policy notifications_mark_read_own on public.notifications
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- On-device tutor history/evaluation/aggregates.
grant select, insert, update, delete on public.ai_conversations, public.ai_messages to authenticated;
grant select, insert, delete on public.ai_feedback to authenticated;
grant update (rating, reason_code, comment) on public.ai_feedback to authenticated;
grant select, insert on public.ai_usage to authenticated;
create policy ai_conversations_own on public.ai_conversations
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy ai_messages_own_conversation on public.ai_messages
  for all to authenticated
  using (public.owns_ai_conversation(conversation_id))
  with check (public.owns_ai_conversation(conversation_id));
create policy ai_feedback_select_own_or_support on public.ai_feedback
  for select to authenticated
  using (user_id = auth.uid() or public.has_admin_permission('reports.read'));
create policy ai_feedback_insert_own on public.ai_feedback
  for insert to authenticated with check (user_id = auth.uid() and status = 'open');
create policy ai_feedback_update_own_or_support on public.ai_feedback
  for update to authenticated
  using (user_id = auth.uid() or public.has_admin_permission('reports.resolve'))
  with check (user_id = auth.uid() or public.has_admin_permission('reports.resolve'));
create policy ai_feedback_delete_own on public.ai_feedback
  for delete to authenticated using (user_id = auth.uid());
create policy ai_usage_select_own on public.ai_usage
  for select to authenticated using (user_id = auth.uid());
create policy ai_usage_insert_own on public.ai_usage
  for insert to authenticated with check (user_id = auth.uid());

-- Admin/report/settings tables.
grant select on public.admin_roles, public.admin_logs, public.system_settings to authenticated;
create policy admin_roles_select_own_or_super on public.admin_roles
  for select to authenticated
  using (user_id = auth.uid() or public.has_admin_permission('admin.roles.manage'));
create policy admin_logs_select_audit_admin on public.admin_logs
  for select to authenticated using (public.has_admin_permission('audit.read'));
create policy system_settings_select_public_or_admin on public.system_settings
  for select to authenticated
  using (is_public or public.has_admin_permission('system.settings.update'));

grant select, insert, update on public.reports to authenticated;
create policy reports_select_reporter_or_admin on public.reports
  for select to authenticated
  using (reporter_id = auth.uid() or public.has_admin_permission('reports.read'));
create policy reports_insert_reporter on public.reports
  for insert to authenticated
  with check (reporter_id = auth.uid() and status = 'open'
    and assigned_admin_id is null and resolution is null and resolved_at is null);
create policy reports_update_admin on public.reports
  for update to authenticated
  using (public.has_admin_permission('reports.resolve'))
  with check (public.has_admin_permission('reports.resolve'));

-- TODO(rate-limit): RLS alone cannot enforce request frequency. Add RPC/Edge
-- rate limits for friend requests, group creation, posts, reports, exports
-- and question batches before public launch.
-- TODO(storage): create private buckets and storage.objects policies in a
-- separate reviewed migration; do not make personal buckets public.
