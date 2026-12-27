insert into public.subjects (code, name, category, school_level, sort_order, is_published) values
('japanese','国語','主要5教科','junior_high',1,true),
('math','数学','主要5教科','junior_high',2,true),
('english','英語','主要5教科','junior_high',3,true),
('science','理科','主要5教科','junior_high',4,true),
('social','社会','主要5教科','junior_high',5,true),
('high_math','高校数学','高校','high_school',6,true),
('high_english','高校英語','高校','high_school',7,true),
('high_science','高校理科','高校','high_school',8,true),
('high_history','高校地理歴史','高校','high_school',9,true),
('university','大学受験対策','受験','university_entrance',10,true)
on conflict (code) do update set name=excluded.name, category=excluded.category,
  school_level=excluded.school_level, sort_order=excluded.sort_order, is_published=true;

insert into public.units (subject_id, code, name, sort_order, is_published)
select s.id, u.code, u.name, u.sort_order, true
from (values
('japanese','kanji','漢字',1),('japanese','reading','読解',2),('japanese','grammar','文法',3),
('math','calculation','計算',1),('math','factorization','因数分解',2),('math','function','関数',3),('math','geometry','図形',4),
('english','vocabulary','英単語',1),('english','grammar','英文法',2),('english','reading','長文読解',3),
('science','physics','物理',1),('science','chemistry','化学',2),('science','biology','生物',3),('science','earth','地学',4),
('social','geography','地理',1),('social','history','歴史',2),('social','civics','公民',3),
('high_math','algebra','数と式',1),('high_math','calculus','微分・積分',2),
('high_english','grammar','英文法',1),('high_english','reading','長文読解',2),
('high_science','physics','物理基礎',1),('high_science','chemistry','化学基礎',2),
('high_history','japan','日本史',1),('high_history','world','世界史',2),('high_history','geography','地理',3),
('university','basics','受験基礎',1),('university','mock','模擬試験',2)
) as u(subject_code, code, name, sort_order)
join public.subjects s on s.code = u.subject_code
on conflict (subject_id, code) do update set name=excluded.name, sort_order=excluded.sort_order, is_published=true;

insert into public.missions (code, title, description, period_type, criteria, reward_xp, is_published) values
('daily_10','今日10問','今日10問解く','daily','{"solved":10}'::jsonb,20,true),
('daily_review','復習を終わらせる','今日の復習を全部終わらせる','daily','{"review_due":0}'::jsonb,30,true),
('weekly_100','今週100問','今週100問解く','weekly','{"solved":100}'::jsonb,100,true),
('monthly_streak','30日続ける','30日連続で学習する','monthly','{"streak":30}'::jsonb,300,true)
on conflict (code) do update set title=excluded.title, description=excluded.description,
  period_type=excluded.period_type, criteria=excluded.criteria, reward_xp=excluded.reward_xp, is_published=true;

insert into public.tutor_templates (code, version, template_type, definition, status) values
('hint_steps',1,'hint','{"steps":["条件を整理する","使う公式を確認する","途中式を書く"]}'::jsonb,'published'),
('explanation_steps',1,'explanation','{"steps":["結論","理由","途中式","確認"]}'::jsonb,'published'),
('study_plan',1,'plan','{"steps":["弱点を選ぶ","復習を入れる","時間を分ける"]}'::jsonb,'published')
on conflict (code, version) do update set template_type=excluded.template_type,
  definition=excluded.definition, status='published';

insert into public.announcements (title, body, announcement_type, is_published)
select 'Study OSへようこそ','課金なしで勉強できるStudy OSです。今日の10問から始めよう。','notice',true
where not exists (select 1 from public.announcements where title='Study OSへようこそ');
