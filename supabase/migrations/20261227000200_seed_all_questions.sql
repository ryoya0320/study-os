insert into public.content_sources (name, source_type, rights_status, license_note)
select 'Study OSオリジナル教材','original','approved','ゼロ勉180問＋Study OSオリジナル120問'
where not exists (select 1 from public.content_sources where name='Study OSオリジナル教材');
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-1',s.id,'multiple_choice',1,'{"text":"「顕著」の読み方はどれ？","unit":"漢字の読み"}'::jsonb,'{"choice_key":"a","value":"けんちょ"}'::jsonb,'顕著は「けんちょ」。目立ってはっきりしているという意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','けんちょ',true,0 from public.questions where legacy_key='japanese-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','けんじゃく',false,1 from public.questions where legacy_key='japanese-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','あらちょ',false,2 from public.questions where legacy_key='japanese-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','けんしょ',false,3 from public.questions where legacy_key='japanese-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-2',s.id,'multiple_choice',1,'{"text":"「頻繁」の読み方はどれ？","unit":"漢字の読み"}'::jsonb,'{"choice_key":"a","value":"ひんぱん"}'::jsonb,'頻繁は「ひんぱん」。何度も繰り返されることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','ひんぱん',true,0 from public.questions where legacy_key='japanese-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ひんはん',false,1 from public.questions where legacy_key='japanese-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','びんぱん',false,2 from public.questions where legacy_key='japanese-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ひんばん',false,3 from public.questions where legacy_key='japanese-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-3',s.id,'multiple_choice',1,'{"text":"「妥当」の読み方はどれ？","unit":"漢字の読み"}'::jsonb,'{"choice_key":"a","value":"だとう"}'::jsonb,'妥当は「だとう」。無理がなく、ちょうどよいという意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','だとう',true,0 from public.questions where legacy_key='japanese-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','あんとう',false,1 from public.questions where legacy_key='japanese-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','だと',false,2 from public.questions where legacy_key='japanese-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','たとう',false,3 from public.questions where legacy_key='japanese-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-4',s.id,'multiple_choice',1,'{"text":"「遂行」の読み方はどれ？","unit":"漢字の読み"}'::jsonb,'{"choice_key":"a","value":"すいこう"}'::jsonb,'遂行は「すいこう」。物事を最後までやり遂げることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','すいこう',true,0 from public.questions where legacy_key='japanese-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ついこう',false,1 from public.questions where legacy_key='japanese-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','すいぎょう',false,2 from public.questions where legacy_key='japanese-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','とげこう',false,3 from public.questions where legacy_key='japanese-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-5',s.id,'multiple_choice',1,'{"text":"「懸念」の読み方はどれ？","unit":"漢字の読み"}'::jsonb,'{"choice_key":"a","value":"けねん"}'::jsonb,'懸念は「けねん」。心配して気にかけることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','けねん',true,0 from public.questions where legacy_key='japanese-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','けんねん',false,1 from public.questions where legacy_key='japanese-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','かねん',false,2 from public.questions where legacy_key='japanese-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','けんおもい',false,3 from public.questions where legacy_key='japanese-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-6',s.id,'multiple_choice',1,'{"text":"「措置」の読み方はどれ？","unit":"漢字の読み"}'::jsonb,'{"choice_key":"a","value":"そち"}'::jsonb,'措置は「そち」。状況に応じて取る処置のことです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','そち',true,0 from public.questions where legacy_key='japanese-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','しょち',false,1 from public.questions where legacy_key='japanese-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','そじ',false,2 from public.questions where legacy_key='japanese-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','おきち',false,3 from public.questions where legacy_key='japanese-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-7',s.id,'multiple_choice',1,'{"text":"「ぎむを果たす」の「ぎむ」はどれ？","unit":"漢字の書き"}'::jsonb,'{"choice_key":"a","value":"義務"}'::jsonb,'義務は、しなければならない務めという意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','義務',true,0 from public.questions where legacy_key='japanese-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','議務',false,1 from public.questions where legacy_key='japanese-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','技務',false,2 from public.questions where legacy_key='japanese-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','義夢',false,3 from public.questions where legacy_key='japanese-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-8',s.id,'multiple_choice',1,'{"text":"「かんきょうを守る」の「かんきょう」はどれ？","unit":"漢字の書き"}'::jsonb,'{"choice_key":"a","value":"環境"}'::jsonb,'環境は、周囲の状態や条件を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','環境',true,0 from public.questions where legacy_key='japanese-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','観境',false,1 from public.questions where legacy_key='japanese-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','環競',false,2 from public.questions where legacy_key='japanese-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','感境',false,3 from public.questions where legacy_key='japanese-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-9',s.id,'multiple_choice',1,'{"text":"「品質をほしょうする」の「ほしょう」はどれ？","unit":"漢字の書き"}'::jsonb,'{"choice_key":"a","value":"保証"}'::jsonb,'品質や責任を引き受ける場合は「保証」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','保証',true,0 from public.questions where legacy_key='japanese-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','補償',false,1 from public.questions where legacy_key='japanese-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','保障',false,2 from public.questions where legacy_key='japanese-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','保章',false,3 from public.questions where legacy_key='japanese-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-10',s.id,'multiple_choice',1,'{"text":"「健康をいじする」の「いじ」はどれ？","unit":"漢字の書き"}'::jsonb,'{"choice_key":"a","value":"維持"}'::jsonb,'維持は、よい状態を保ち続けることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','維持',true,0 from public.questions where legacy_key='japanese-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','意持',false,1 from public.questions where legacy_key='japanese-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','維持る',false,2 from public.questions where legacy_key='japanese-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','異持',false,3 from public.questions where legacy_key='japanese-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-11',s.id,'multiple_choice',1,'{"text":"「物語がてんかいする」の「てんかい」はどれ？","unit":"漢字の書き"}'::jsonb,'{"choice_key":"a","value":"展開"}'::jsonb,'展開は、物事が広がったり進んだりすることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','展開',true,0 from public.questions where legacy_key='japanese-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','転開',false,1 from public.questions where legacy_key='japanese-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','展会',false,2 from public.questions where legacy_key='japanese-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','天開',false,3 from public.questions where legacy_key='japanese-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-12',s.id,'multiple_choice',1,'{"text":"「情報をしゅうしゅうする」の「しゅうしゅう」はどれ？","unit":"漢字の書き"}'::jsonb,'{"choice_key":"a","value":"収集"}'::jsonb,'情報を集める場合は「収集」。混乱を収める場合は「収拾」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','収集',true,0 from public.questions where legacy_key='japanese-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','収拾',false,1 from public.questions where legacy_key='japanese-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','集収',false,2 from public.questions where legacy_key='japanese-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','週集',false,3 from public.questions where legacy_key='japanese-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-13',s.id,'multiple_choice',1,'{"text":"「私は昨日、図書館で本を読んだ。」の主語はどれ？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"私は"}'::jsonb,'「だれが」に当たる「私は」が主語です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','私は',true,0 from public.questions where legacy_key='japanese-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','昨日',false,1 from public.questions where legacy_key='japanese-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','図書館で',false,2 from public.questions where legacy_key='japanese-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','本を',false,3 from public.questions where legacy_key='japanese-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-14',s.id,'multiple_choice',1,'{"text":"「私は昨日、図書館で本を読んだ。」の述語はどれ？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"読んだ"}'::jsonb,'主語の動作を表す「読んだ」が述語です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','読んだ',true,0 from public.questions where legacy_key='japanese-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','私は',false,1 from public.questions where legacy_key='japanese-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','昨日',false,2 from public.questions where legacy_key='japanese-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','本を',false,3 from public.questions where legacy_key='japanese-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-15',s.id,'multiple_choice',1,'{"text":"「とても速く走る」で、「とても」が修飾している語はどれ？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"速く"}'::jsonb,'「とても」は、速さの程度を強める「速く」を修飾しています。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','速く',true,0 from public.questions where legacy_key='japanese-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','走る',false,1 from public.questions where legacy_key='japanese-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','とても',false,2 from public.questions where legacy_key='japanese-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','文全体',false,3 from public.questions where legacy_key='japanese-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-16',s.id,'multiple_choice',1,'{"text":"接続詞「しかし」が表す関係はどれ？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"逆接"}'::jsonb,'しかしは、前の内容と反対の内容をつなぐ逆接の接続詞です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','逆接',true,0 from public.questions where legacy_key='japanese-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','順接',false,1 from public.questions where legacy_key='japanese-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','並列',false,2 from public.questions where legacy_key='japanese-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','説明',false,3 from public.questions where legacy_key='japanese-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-17',s.id,'multiple_choice',1,'{"text":"「学校へ行く」の「へ」が表すものはどれ？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"方向"}'::jsonb,'「へ」は進む方向を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','方向',true,0 from public.questions where legacy_key='japanese-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','場所',false,1 from public.questions where legacy_key='japanese-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','手段',false,2 from public.questions where legacy_key='japanese-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','原因',false,3 from public.questions where legacy_key='japanese-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-18',s.id,'multiple_choice',1,'{"text":"「美しい花」の「美しい」の品詞はどれ？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"形容詞"}'::jsonb,'言い切りの形が「い」で終わる「美しい」は形容詞です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','形容詞',true,0 from public.questions where legacy_key='japanese-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','形容動詞',false,1 from public.questions where legacy_key='japanese-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','副詞',false,2 from public.questions where legacy_key='japanese-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','連体詞',false,3 from public.questions where legacy_key='japanese-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-19',s.id,'multiple_choice',1,'{"text":"「書かない」の「書か」は何形？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"未然形"}'::jsonb,'打消しの「ない」につながる形は未然形です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','未然形',true,0 from public.questions where legacy_key='japanese-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','連用形',false,1 from public.questions where legacy_key='japanese-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','終止形',false,2 from public.questions where legacy_key='japanese-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','連体形',false,3 from public.questions where legacy_key='japanese-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-20',s.id,'multiple_choice',1,'{"text":"「先生がおっしゃる」の「おっしゃる」はどの敬語？","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"尊敬語"}'::jsonb,'相手の動作を高める「おっしゃる」は尊敬語です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','尊敬語',true,0 from public.questions where legacy_key='japanese-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','謙譲語',false,1 from public.questions where legacy_key='japanese-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','丁寧語',false,2 from public.questions where legacy_key='japanese-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','美化語',false,3 from public.questions where legacy_key='japanese-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-21',s.id,'multiple_choice',3,'{"text":"古語「をかし」の意味に最も近いものはどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"趣がある"}'::jsonb,'をかしは、趣深い・美しいと感じる気持ちを表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','趣がある',true,0 from public.questions where legacy_key='japanese-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','おかしくて笑える',false,1 from public.questions where legacy_key='japanese-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','恐ろしい',false,2 from public.questions where legacy_key='japanese-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','悲しい',false,3 from public.questions where legacy_key='japanese-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-22',s.id,'multiple_choice',3,'{"text":"古語「あはれ」の意味に最も近いものはどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"しみじみとした感動"}'::jsonb,'あはれは、物事に触れてしみじみ感じる感動を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','しみじみとした感動',true,0 from public.questions where legacy_key='japanese-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','怒り',false,1 from public.questions where legacy_key='japanese-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','驚きだけ',false,2 from public.questions where legacy_key='japanese-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','退屈',false,3 from public.questions where legacy_key='japanese-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-23',s.id,'multiple_choice',1,'{"text":"古語「いと」の意味はどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"とても"}'::jsonb,'いとは程度が大きいことを表し、「とても」と訳します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','とても',true,0 from public.questions where legacy_key='japanese-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','少し',false,1 from public.questions where legacy_key='japanese-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','決して',false,2 from public.questions where legacy_key='japanese-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','すでに',false,3 from public.questions where legacy_key='japanese-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-24',s.id,'multiple_choice',1,'{"text":"助動詞「けり」が主に表すものはどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"過去・詠嘆"}'::jsonb,'けりは過去や、気づき・感動を表す詠嘆に使われます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','過去・詠嘆',true,0 from public.questions where legacy_key='japanese-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','打消し',false,1 from public.questions where legacy_key='japanese-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','推量だけ',false,2 from public.questions where legacy_key='japanese-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','使役',false,3 from public.questions where legacy_key='japanese-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-25',s.id,'multiple_choice',1,'{"text":"助動詞「ず」が表すものはどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"打消し"}'::jsonb,'ずは「〜ない」という打消しを表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','打消し',true,0 from public.questions where legacy_key='japanese-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','完了',false,1 from public.questions where legacy_key='japanese-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','受身',false,2 from public.questions where legacy_key='japanese-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','尊敬',false,3 from public.questions where legacy_key='japanese-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-26',s.id,'multiple_choice',1,'{"text":"「明日は晴るべし」の「べし」の意味はどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"推量"}'::jsonb,'ここでは「晴れるだろう」という推量を表しています。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','推量',true,0 from public.questions where legacy_key='japanese-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','打消し',false,1 from public.questions where legacy_key='japanese-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','過去',false,2 from public.questions where legacy_key='japanese-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','使役',false,3 from public.questions where legacy_key='japanese-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-27',s.id,'multiple_choice',3,'{"text":"係助詞「ぞ・なむ・や・か」を受けて文末が変化する形はどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"連体形"}'::jsonb,'ぞ・なむ・や・かは連体形で結ぶ係り結びを作ります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','連体形',true,0 from public.questions where legacy_key='japanese-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','終止形',false,1 from public.questions where legacy_key='japanese-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','未然形',false,2 from public.questions where legacy_key='japanese-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','命令形',false,3 from public.questions where legacy_key='japanese-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-28',s.id,'multiple_choice',1,'{"text":"歴史的仮名遣い「けふ」の現代仮名遣いはどれ？","unit":"古文"}'::jsonb,'{"choice_key":"a","value":"きょう"}'::jsonb,'けふは「きょう」と発音し、現代仮名遣いでも「きょう」と書きます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','きょう',true,0 from public.questions where legacy_key='japanese-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','けふ',false,1 from public.questions where legacy_key='japanese-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','けう',false,2 from public.questions where legacy_key='japanese-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','きよう',false,3 from public.questions where legacy_key='japanese-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-29',s.id,'multiple_choice',1,'{"text":"「月が鏡のように光る」で使われている表現はどれ？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"直喩"}'::jsonb,'「ように」を使ってたとえる表現は直喩です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','直喩',true,0 from public.questions where legacy_key='japanese-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','隠喩',false,1 from public.questions where legacy_key='japanese-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','擬人法',false,2 from public.questions where legacy_key='japanese-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','倒置法',false,3 from public.questions where legacy_key='japanese-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-30',s.id,'multiple_choice',1,'{"text":"「風がささやく」で使われている表現はどれ？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"擬人法"}'::jsonb,'人間でないものを人間のように表す表現は擬人法です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','擬人法',true,0 from public.questions where legacy_key='japanese-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','直喩',false,1 from public.questions where legacy_key='japanese-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','反復法',false,2 from public.questions where legacy_key='japanese-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','体言止め',false,3 from public.questions where legacy_key='japanese-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-31',s.id,'multiple_choice',1,'{"text":"体験や考えを自由に書いた文章を何という？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"随筆"}'::jsonb,'随筆は、筆者の体験や感想を自由な形式で書いた文章です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','随筆',true,0 from public.questions where legacy_key='japanese-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','伝記',false,1 from public.questions where legacy_key='japanese-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','戯曲',false,2 from public.questions where legacy_key='japanese-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','評論だけ',false,3 from public.questions where legacy_key='japanese-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-32',s.id,'multiple_choice',1,'{"text":"短歌の音数の並びはどれ？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"5・7・5・7・7"}'::jsonb,'短歌は五・七・五・七・七の三十一音です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5・7・5・7・7',true,0 from public.questions where legacy_key='japanese-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','5・7・5',false,1 from public.questions where legacy_key='japanese-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','7・7・7・5',false,2 from public.questions where legacy_key='japanese-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','5・5・7・7・7',false,3 from public.questions where legacy_key='japanese-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-33',s.id,'multiple_choice',1,'{"text":"俳句に入れる、季節を表す言葉を何という？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"季語"}'::jsonb,'俳句では季節を表す季語を入れるのが基本です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','季語',true,0 from public.questions where legacy_key='japanese-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','枕詞',false,1 from public.questions where legacy_key='japanese-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','序詞',false,2 from public.questions where legacy_key='japanese-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','掛詞',false,3 from public.questions where legacy_key='japanese-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-34',s.id,'multiple_choice',1,'{"text":"『枕草子』の作者はだれ？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"清少納言"}'::jsonb,'枕草子は清少納言が書いた随筆です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','清少納言',true,0 from public.questions where legacy_key='japanese-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','紫式部',false,1 from public.questions where legacy_key='japanese-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','小野小町',false,2 from public.questions where legacy_key='japanese-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','和泉式部',false,3 from public.questions where legacy_key='japanese-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-35',s.id,'multiple_choice',1,'{"text":"『源氏物語』の作者はだれ？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"紫式部"}'::jsonb,'源氏物語は紫式部によって書かれました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','紫式部',true,0 from public.questions where legacy_key='japanese-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','清少納言',false,1 from public.questions where legacy_key='japanese-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','紀貫之',false,2 from public.questions where legacy_key='japanese-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','藤原道長',false,3 from public.questions where legacy_key='japanese-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'japanese-36',s.id,'multiple_choice',1,'{"text":"『おくのほそ道』の作者はだれ？","unit":"表現・文学"}'::jsonb,'{"choice_key":"a","value":"松尾芭蕉"}'::jsonb,'おくのほそ道は松尾芭蕉の紀行文です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='japanese' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','松尾芭蕉',true,0 from public.questions where legacy_key='japanese-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','小林一茶',false,1 from public.questions where legacy_key='japanese-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','与謝蕪村',false,2 from public.questions where legacy_key='japanese-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','正岡子規',false,3 from public.questions where legacy_key='japanese-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-1',s.id,'multiple_choice',1,'{"text":"(x + 3)(x - 5) を展開すると？","unit":"式の計算"}'::jsonb,'{"choice_key":"a","value":"x² - 2x - 15"}'::jsonb,'x²-5x+3x-15 = x²-2x-15 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x² - 2x - 15',true,0 from public.questions where legacy_key='math-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x² + 2x - 15',false,1 from public.questions where legacy_key='math-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x² - 8x - 15',false,2 from public.questions where legacy_key='math-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x² - 2x + 15',false,3 from public.questions where legacy_key='math-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-2',s.id,'multiple_choice',1,'{"text":"x² + 7x + 12 を因数分解すると？","unit":"因数分解"}'::jsonb,'{"choice_key":"a","value":"(x + 3)(x + 4)"}'::jsonb,'和が7、積が12になる2数は3と4です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','(x + 3)(x + 4)',true,0 from public.questions where legacy_key='math-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','(x + 2)(x + 6)',false,1 from public.questions where legacy_key='math-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','(x - 3)(x - 4)',false,2 from public.questions where legacy_key='math-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','(x + 1)(x + 12)',false,3 from public.questions where legacy_key='math-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-3',s.id,'multiple_choice',1,'{"text":"x² - 16 を因数分解すると？","unit":"因数分解"}'::jsonb,'{"choice_key":"a","value":"(x + 4)(x - 4)"}'::jsonb,'a²-b²=(a+b)(a-b) を使います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','(x + 4)(x - 4)',true,0 from public.questions where legacy_key='math-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','(x - 4)²',false,1 from public.questions where legacy_key='math-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','(x + 8)(x - 8)',false,2 from public.questions where legacy_key='math-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','(x + 16)(x - 1)',false,3 from public.questions where legacy_key='math-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-4',s.id,'multiple_choice',1,'{"text":"3x² - 12x を因数分解すると？","unit":"因数分解"}'::jsonb,'{"choice_key":"a","value":"3x(x - 4)"}'::jsonb,'共通因数3xでくくります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3x(x - 4)',true,0 from public.questions where legacy_key='math-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','3(x² - 4x)',false,1 from public.questions where legacy_key='math-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x(3x - 12)',false,2 from public.questions where legacy_key='math-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3x(x + 4)',false,3 from public.questions where legacy_key='math-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-5',s.id,'multiple_choice',1,'{"text":"√50 を簡単にすると？","unit":"平方根"}'::jsonb,'{"choice_key":"a","value":"5√2"}'::jsonb,'√50=√(25×2)=5√2 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5√2',true,0 from public.questions where legacy_key='math-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','25√2',false,1 from public.questions where legacy_key='math-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','2√5',false,2 from public.questions where legacy_key='math-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','10√5',false,3 from public.questions where legacy_key='math-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-6',s.id,'multiple_choice',1,'{"text":"√12 + √27 の値は？","unit":"平方根"}'::jsonb,'{"choice_key":"a","value":"5√3"}'::jsonb,'√12=2√3、√27=3√3なので合計5√3です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5√3',true,0 from public.questions where legacy_key='math-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','√39',false,1 from public.questions where legacy_key='math-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','6√3',false,2 from public.questions where legacy_key='math-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3√5',false,3 from public.questions where legacy_key='math-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-7',s.id,'multiple_choice',1,'{"text":"√3 × √15 の値は？","unit":"平方根"}'::jsonb,'{"choice_key":"a","value":"3√5"}'::jsonb,'√45=√(9×5)=3√5 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3√5',true,0 from public.questions where legacy_key='math-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','√18',false,1 from public.questions where legacy_key='math-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','5√3',false,2 from public.questions where legacy_key='math-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3√3',false,3 from public.questions where legacy_key='math-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-8',s.id,'multiple_choice',1,'{"text":"6/√3 を有理化すると？","unit":"平方根"}'::jsonb,'{"choice_key":"a","value":"2√3"}'::jsonb,'分母と分子に√3をかけると6√3/3=2√3です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','2√3',true,0 from public.questions where legacy_key='math-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','6√3',false,1 from public.questions where legacy_key='math-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','3√3',false,2 from public.questions where legacy_key='math-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','2/√3',false,3 from public.questions where legacy_key='math-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-9',s.id,'multiple_choice',1,'{"text":"x² = 49 の解は？","unit":"二次方程式"}'::jsonb,'{"choice_key":"a","value":"x = ±7"}'::jsonb,'2乗して49になる数は7と-7です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x = ±7',true,0 from public.questions where legacy_key='math-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x = 7',false,1 from public.questions where legacy_key='math-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x = ±49',false,2 from public.questions where legacy_key='math-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x = 24.5',false,3 from public.questions where legacy_key='math-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-10',s.id,'multiple_choice',3,'{"text":"x² - 5x + 6 = 0 の解は？","unit":"二次方程式"}'::jsonb,'{"choice_key":"a","value":"x = 2, 3"}'::jsonb,'(x-2)(x-3)=0 と因数分解できます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x = 2, 3',true,0 from public.questions where legacy_key='math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x = -2, -3',false,1 from public.questions where legacy_key='math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x = 1, 6',false,2 from public.questions where legacy_key='math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x = -1, -6',false,3 from public.questions where legacy_key='math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-11',s.id,'multiple_choice',3,'{"text":"x² + 4x - 5 = 0 の解は？","unit":"二次方程式"}'::jsonb,'{"choice_key":"a","value":"x = 1, -5"}'::jsonb,'(x+5)(x-1)=0 なので x=-5, 1 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x = 1, -5',true,0 from public.questions where legacy_key='math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x = -1, 5',false,1 from public.questions where legacy_key='math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x = 5, -1',false,2 from public.questions where legacy_key='math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x = 2, -2',false,3 from public.questions where legacy_key='math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-12',s.id,'multiple_choice',3,'{"text":"(x - 3)² = 25 の解は？","unit":"二次方程式"}'::jsonb,'{"choice_key":"a","value":"x = 8, -2"}'::jsonb,'x-3=±5 なので x=8, -2 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x = 8, -2',true,0 from public.questions where legacy_key='math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x = 8, 2',false,1 from public.questions where legacy_key='math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x = 5, -5',false,2 from public.questions where legacy_key='math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x = 28, -22',false,3 from public.questions where legacy_key='math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-13',s.id,'multiple_choice',3,'{"text":"y = 2x² で x = -3 のとき y は？","unit":"関数"}'::jsonb,'{"choice_key":"a","value":"18"}'::jsonb,'y=2×(-3)²=2×9=18です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','18',true,0 from public.questions where legacy_key='math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','-18',false,1 from public.questions where legacy_key='math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','12',false,2 from public.questions where legacy_key='math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','-12',false,3 from public.questions where legacy_key='math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-14',s.id,'multiple_choice',3,'{"text":"y = -x² + 4 の頂点は？","unit":"関数"}'::jsonb,'{"choice_key":"a","value":"(0, 4)"}'::jsonb,'x=0のとき最大値4になるため頂点は(0,4)です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','(0, 4)',true,0 from public.questions where legacy_key='math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','(0, -4)',false,1 from public.questions where legacy_key='math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','(4, 0)',false,2 from public.questions where legacy_key='math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','(-4, 0)',false,3 from public.questions where legacy_key='math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-15',s.id,'multiple_choice',3,'{"text":"y = 3x² で x が1から3まで増えるとき、yの増加量は？","unit":"関数"}'::jsonb,'{"choice_key":"a","value":"24"}'::jsonb,'x=1でy=3、x=3でy=27なので増加量は24です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','24',true,0 from public.questions where legacy_key='math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','18',false,1 from public.questions where legacy_key='math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','27',false,2 from public.questions where legacy_key='math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','8',false,3 from public.questions where legacy_key='math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-16',s.id,'multiple_choice',3,'{"text":"y = x² と y = x + 2 の交点のx座標は？","unit":"関数"}'::jsonb,'{"choice_key":"a","value":"x = -1, 2"}'::jsonb,'x²=x+2よりx²-x-2=0、(x-2)(x+1)=0です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x = -1, 2',true,0 from public.questions where legacy_key='math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x = 1, -2',false,1 from public.questions where legacy_key='math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x = 0, 2',false,2 from public.questions where legacy_key='math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x = -2, 2',false,3 from public.questions where legacy_key='math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-17',s.id,'multiple_choice',3,'{"text":"2点(1, 2)、(3, 8)を通る直線の傾きは？","unit":"関数"}'::jsonb,'{"choice_key":"a","value":"3"}'::jsonb,'傾きは(8-2)/(3-1)=3です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3',true,0 from public.questions where legacy_key='math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2',false,1 from public.questions where legacy_key='math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','6',false,2 from public.questions where legacy_key='math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1/3',false,3 from public.questions where legacy_key='math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-18',s.id,'multiple_choice',1,'{"text":"2点(2, 5)、(6, 9)の中点は？","unit":"図形"}'::jsonb,'{"choice_key":"a","value":"(4, 7)"}'::jsonb,'x座標とy座標をそれぞれ平均します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','(4, 7)',true,0 from public.questions where legacy_key='math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','(3, 7)',false,1 from public.questions where legacy_key='math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','(4, 6)',false,2 from public.questions where legacy_key='math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','(8, 14)',false,3 from public.questions where legacy_key='math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-19',s.id,'multiple_choice',1,'{"text":"原点と点(3, 4)の距離は？","unit":"図形"}'::jsonb,'{"choice_key":"a","value":"5"}'::jsonb,'三平方の定理より√(3²+4²)=5です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5',true,0 from public.questions where legacy_key='math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','7',false,1 from public.questions where legacy_key='math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','12',false,2 from public.questions where legacy_key='math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','√7',false,3 from public.questions where legacy_key='math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-20',s.id,'multiple_choice',1,'{"text":"相似比が2:1の図形の面積比は？","unit":"図形"}'::jsonb,'{"choice_key":"a","value":"4:1"}'::jsonb,'面積比は相似比の2乗になるため4:1です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','4:1',true,0 from public.questions where legacy_key='math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2:1',false,1 from public.questions where legacy_key='math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','8:1',false,2 from public.questions where legacy_key='math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1:4',false,3 from public.questions where legacy_key='math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-21',s.id,'multiple_choice',1,'{"text":"三角形の2辺の中点を結ぶ線分は、残りの辺の何倍？","unit":"図形"}'::jsonb,'{"choice_key":"a","value":"1/2倍"}'::jsonb,'中点連結定理により、残りの辺と平行で長さは半分です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2倍',true,0 from public.questions where legacy_key='math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2倍',false,1 from public.questions where legacy_key='math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1/3倍',false,2 from public.questions where legacy_key='math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','同じ長さ',false,3 from public.questions where legacy_key='math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-22',s.id,'multiple_choice',1,'{"text":"中心角が80°のとき、同じ弧に対する円周角は？","unit":"円"}'::jsonb,'{"choice_key":"a","value":"40°"}'::jsonb,'円周角は中心角の半分です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','40°',true,0 from public.questions where legacy_key='math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','80°',false,1 from public.questions where legacy_key='math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','160°',false,2 from public.questions where legacy_key='math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','20°',false,3 from public.questions where legacy_key='math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-23',s.id,'multiple_choice',1,'{"text":"円の接線と、接点を通る半径の関係は？","unit":"円"}'::jsonb,'{"choice_key":"a","value":"垂直に交わる"}'::jsonb,'接点を通る半径は接線に垂直です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','垂直に交わる',true,0 from public.questions where legacy_key='math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','平行である',false,1 from public.questions where legacy_key='math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','45°で交わる',false,2 from public.questions where legacy_key='math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','必ず一致する',false,3 from public.questions where legacy_key='math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-24',s.id,'multiple_choice',1,'{"text":"直径に対する円周角の大きさは？","unit":"円"}'::jsonb,'{"choice_key":"a","value":"90°"}'::jsonb,'直径を弦とする円周角は直角になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','90°',true,0 from public.questions where legacy_key='math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','45°',false,1 from public.questions where legacy_key='math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','180°',false,2 from public.questions where legacy_key='math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','60°',false,3 from public.questions where legacy_key='math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-25',s.id,'multiple_choice',1,'{"text":"直角三角形の2辺が6、8のとき斜辺は？","unit":"三平方・三角比"}'::jsonb,'{"choice_key":"a","value":"10"}'::jsonb,'√(6²+8²)=√100=10です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','10',true,0 from public.questions where legacy_key='math-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','14',false,1 from public.questions where legacy_key='math-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','12',false,2 from public.questions where legacy_key='math-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','√28',false,3 from public.questions where legacy_key='math-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-26',s.id,'multiple_choice',1,'{"text":"sin 30° の値は？","unit":"三平方・三角比"}'::jsonb,'{"choice_key":"a","value":"1/2"}'::jsonb,'30°・60°・90°の三角形からsin30°=1/2です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2',true,0 from public.questions where legacy_key='math-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','√3/2',false,1 from public.questions where legacy_key='math-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1',false,2 from public.questions where legacy_key='math-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','√2/2',false,3 from public.questions where legacy_key='math-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-27',s.id,'multiple_choice',1,'{"text":"cos 60° の値は？","unit":"三平方・三角比"}'::jsonb,'{"choice_key":"a","value":"1/2"}'::jsonb,'cos60°はsin30°と同じく1/2です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2',true,0 from public.questions where legacy_key='math-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','√3/2',false,1 from public.questions where legacy_key='math-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1',false,2 from public.questions where legacy_key='math-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','0',false,3 from public.questions where legacy_key='math-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-28',s.id,'multiple_choice',1,'{"text":"tan 45° の値は？","unit":"三平方・三角比"}'::jsonb,'{"choice_key":"a","value":"1"}'::jsonb,'45°の直角二等辺三角形では向かい合う辺と隣の辺が等しくなります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1',true,0 from public.questions where legacy_key='math-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/2',false,1 from public.questions where legacy_key='math-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','√3',false,2 from public.questions where legacy_key='math-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','√2/2',false,3 from public.questions where legacy_key='math-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-29',s.id,'multiple_choice',1,'{"text":"さいころを1回投げて偶数が出る確率は？","unit":"確率"}'::jsonb,'{"choice_key":"a","value":"1/2"}'::jsonb,'偶数は2、4、6の3通りで3/6=1/2です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2',true,0 from public.questions where legacy_key='math-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/3',false,1 from public.questions where legacy_key='math-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','2/3',false,2 from public.questions where legacy_key='math-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1/6',false,3 from public.questions where legacy_key='math-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-30',s.id,'multiple_choice',1,'{"text":"硬貨を2回投げて2回とも表が出る確率は？","unit":"確率"}'::jsonb,'{"choice_key":"a","value":"1/4"}'::jsonb,'表・表の1通りで、全4通り中の1/4です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/4',true,0 from public.questions where legacy_key='math-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/2',false,1 from public.questions where legacy_key='math-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1/3',false,2 from public.questions where legacy_key='math-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3/4',false,3 from public.questions where legacy_key='math-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-31',s.id,'multiple_choice',1,'{"text":"赤玉3個、青玉2個から1個取り出して赤玉である確率は？","unit":"確率"}'::jsonb,'{"choice_key":"a","value":"3/5"}'::jsonb,'全5個のうち赤玉は3個なので3/5です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3/5',true,0 from public.questions where legacy_key='math-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2/5',false,1 from public.questions where legacy_key='math-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1/3',false,2 from public.questions where legacy_key='math-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3/2',false,3 from public.questions where legacy_key='math-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-32',s.id,'multiple_choice',1,'{"text":"4、6、8、10の平均値は？","unit":"データ"}'::jsonb,'{"choice_key":"a","value":"7"}'::jsonb,'合計28を4で割ると7です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','7',true,0 from public.questions where legacy_key='math-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','6',false,1 from public.questions where legacy_key='math-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','8',false,2 from public.questions where legacy_key='math-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','28',false,3 from public.questions where legacy_key='math-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-33',s.id,'multiple_choice',1,'{"text":"2、5、9、11の中央値は？","unit":"データ"}'::jsonb,'{"choice_key":"a","value":"7"}'::jsonb,'中央の2数5と9の平均は7です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','7',true,0 from public.questions where legacy_key='math-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','5',false,1 from public.questions where legacy_key='math-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','9',false,2 from public.questions where legacy_key='math-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','6.5',false,3 from public.questions where legacy_key='math-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-34',s.id,'multiple_choice',1,'{"text":"データで最も多く現れる値を何という？","unit":"データ"}'::jsonb,'{"choice_key":"a","value":"最頻値"}'::jsonb,'最頻値はモードとも呼ばれます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','最頻値',true,0 from public.questions where legacy_key='math-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','中央値',false,1 from public.questions where legacy_key='math-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','平均値',false,2 from public.questions where legacy_key='math-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','範囲',false,3 from public.questions where legacy_key='math-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-35',s.id,'multiple_choice',1,'{"text":"箱ひげ図で第2四分位数と等しいものは？","unit":"データ"}'::jsonb,'{"choice_key":"a","value":"中央値"}'::jsonb,'第2四分位数はデータを半分に分ける中央値です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','中央値',true,0 from public.questions where legacy_key='math-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','最大値',false,1 from public.questions where legacy_key='math-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','最小値',false,2 from public.questions where legacy_key='math-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','平均値',false,3 from public.questions where legacy_key='math-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'math-36',s.id,'multiple_choice',1,'{"text":"対象すべてを調べる調査を何という？","unit":"データ"}'::jsonb,'{"choice_key":"a","value":"全数調査"}'::jsonb,'対象全体を調べる方法が全数調査です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','全数調査',true,0 from public.questions where legacy_key='math-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','標本調査',false,1 from public.questions where legacy_key='math-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','抽出調査',false,2 from public.questions where legacy_key='math-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','実験調査',false,3 from public.questions where legacy_key='math-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-1',s.id,'multiple_choice',1,'{"text":"environment の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"環境"}'::jsonb,'environmentは周囲の環境を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','環境',true,0 from public.questions where legacy_key='english-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','政府',false,1 from public.questions where legacy_key='english-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','経験',false,2 from public.questions where legacy_key='english-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','道具',false,3 from public.questions where legacy_key='english-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-2',s.id,'multiple_choice',1,'{"text":"necessary の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"必要な"}'::jsonb,'necessaryは「必要な」という形容詞です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','必要な',true,0 from public.questions where legacy_key='english-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','有名な',false,1 from public.questions where legacy_key='english-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','危険な',false,2 from public.questions where legacy_key='english-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','可能な',false,3 from public.questions where legacy_key='english-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-3',s.id,'multiple_choice',1,'{"text":"decide の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"決める"}'::jsonb,'decideは物事を決めるという意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','決める',true,0 from public.questions where legacy_key='english-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','増やす',false,1 from public.questions where legacy_key='english-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','比べる',false,2 from public.questions where legacy_key='english-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','集める',false,3 from public.questions where legacy_key='english-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-4',s.id,'multiple_choice',1,'{"text":"improve の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"改善する"}'::jsonb,'improveはより良くするという意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','改善する',true,0 from public.questions where legacy_key='english-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','想像する',false,1 from public.questions where legacy_key='english-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','招待する',false,2 from public.questions where legacy_key='english-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','説明する',false,3 from public.questions where legacy_key='english-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-5',s.id,'multiple_choice',1,'{"text":"experience の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"経験"}'::jsonb,'experienceは経験を表します。実験はexperimentです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','経験',true,0 from public.questions where legacy_key='english-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','実験だけ',false,1 from public.questions where legacy_key='english-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','表現',false,2 from public.questions where legacy_key='english-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','期待',false,3 from public.questions where legacy_key='english-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-6',s.id,'multiple_choice',1,'{"text":"however の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"しかし"}'::jsonb,'howeverは前と反対の内容をつなぎます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','しかし',true,0 from public.questions where legacy_key='english-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','だから',false,1 from public.questions where legacy_key='english-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','例えば',false,2 from public.questions where legacy_key='english-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ついに',false,3 from public.questions where legacy_key='english-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-7',s.id,'multiple_choice',1,'{"text":"especially の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"特に"}'::jsonb,'especiallyは「特に」という意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','特に',true,0 from public.questions where legacy_key='english-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','最近',false,1 from public.questions where legacy_key='english-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ゆっくり',false,2 from public.questions where legacy_key='english-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ほとんど',false,3 from public.questions where legacy_key='english-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-8',s.id,'multiple_choice',1,'{"text":"available の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"利用できる"}'::jsonb,'availableは使える・手に入るという意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','利用できる',true,0 from public.questions where legacy_key='english-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','責任がある',false,1 from public.questions where legacy_key='english-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','快適な',false,2 from public.questions where legacy_key='english-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','正確な',false,3 from public.questions where legacy_key='english-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-9',s.id,'multiple_choice',1,'{"text":"increase の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"増える・増やす"}'::jsonb,'increaseは数量などが増えることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','増える・増やす',true,0 from public.questions where legacy_key='english-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','減る',false,1 from public.questions where legacy_key='english-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','選ぶ',false,2 from public.questions where legacy_key='english-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','続ける',false,3 from public.questions where legacy_key='english-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-10',s.id,'multiple_choice',1,'{"text":"reduce の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"減らす"}'::jsonb,'reduceは量や程度を減らすことです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','減らす',true,0 from public.questions where legacy_key='english-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','繰り返す',false,1 from public.questions where legacy_key='english-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','届ける',false,2 from public.questions where legacy_key='english-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','思い出す',false,3 from public.questions where legacy_key='english-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-11',s.id,'multiple_choice',1,'{"text":"purpose の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"目的"}'::jsonb,'purposeは目的を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','目的',true,0 from public.questions where legacy_key='english-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','約束',false,1 from public.questions where legacy_key='english-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','方法',false,2 from public.questions where legacy_key='english-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','結果',false,3 from public.questions where legacy_key='english-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-12',s.id,'multiple_choice',1,'{"text":"according to の意味は？","unit":"英単語"}'::jsonb,'{"choice_key":"a","value":"〜によると"}'::jsonb,'according toは情報源を示す表現です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','〜によると',true,0 from public.questions where legacy_key='english-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','〜の代わりに',false,1 from public.questions where legacy_key='english-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','〜のおかげで',false,2 from public.questions where legacy_key='english-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','〜にもかかわらず',false,3 from public.questions where legacy_key='english-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-13',s.id,'multiple_choice',1,'{"text":"I have lived here ___ 2020.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"since"}'::jsonb,'sinceの後には開始時点が来ます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','since',true,0 from public.questions where legacy_key='english-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','for',false,1 from public.questions where legacy_key='english-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','from',false,2 from public.questions where legacy_key='english-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','until',false,3 from public.questions where legacy_key='english-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-14',s.id,'multiple_choice',1,'{"text":"This bridge was ___ in 1990.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"built"}'::jsonb,'受動態はbe動詞＋過去分詞で、buildの過去分詞はbuiltです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','built',true,0 from public.questions where legacy_key='english-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','build',false,1 from public.questions where legacy_key='english-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','building',false,2 from public.questions where legacy_key='english-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','builds',false,3 from public.questions where legacy_key='english-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-15',s.id,'multiple_choice',1,'{"text":"The girl ___ is singing is my sister.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"who"}'::jsonb,'人を先行詞とする主格の関係代名詞はwhoです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','who',true,0 from public.questions where legacy_key='english-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','which',false,1 from public.questions where legacy_key='english-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','whose',false,2 from public.questions where legacy_key='english-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','whom',false,3 from public.questions where legacy_key='english-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-16',s.id,'multiple_choice',1,'{"text":"This is the book ___ I bought yesterday.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"which"}'::jsonb,'物を先行詞とする目的格の関係代名詞はwhichです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','which',true,0 from public.questions where legacy_key='english-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','who',false,1 from public.questions where legacy_key='english-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','whose',false,2 from public.questions where legacy_key='english-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','where',false,3 from public.questions where legacy_key='english-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-17',s.id,'multiple_choice',1,'{"text":"I went to the library ___ books.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"to read"}'::jsonb,'目的を表すにはto＋動詞の原形を使います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','to read',true,0 from public.questions where legacy_key='english-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','read',false,1 from public.questions where legacy_key='english-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','reading',false,2 from public.questions where legacy_key='english-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','reads',false,3 from public.questions where legacy_key='english-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-18',s.id,'multiple_choice',1,'{"text":"He enjoys ___ soccer.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"playing"}'::jsonb,'enjoyの後には動名詞が来ます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','playing',true,0 from public.questions where legacy_key='english-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','to play',false,1 from public.questions where legacy_key='english-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','play',false,2 from public.questions where legacy_key='english-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','plays',false,3 from public.questions where legacy_key='english-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-19',s.id,'multiple_choice',1,'{"text":"English is ___ than math for me.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"more interesting"}'::jsonb,'長い形容詞の比較級はmore＋形容詞です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','more interesting',true,0 from public.questions where legacy_key='english-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','interesting',false,1 from public.questions where legacy_key='english-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','most interesting',false,2 from public.questions where legacy_key='english-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','interestinger',false,3 from public.questions where legacy_key='english-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-20',s.id,'multiple_choice',1,'{"text":"This is the ___ popular song in Japan.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"most"}'::jsonb,'the＋most＋形容詞で最上級を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','most',true,0 from public.questions where legacy_key='english-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','more',false,1 from public.questions where legacy_key='english-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','much',false,2 from public.questions where legacy_key='english-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','many',false,3 from public.questions where legacy_key='english-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-21',s.id,'multiple_choice',1,'{"text":"You ___ finish your homework today.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"must"}'::jsonb,'mustの後には動詞の原形が来ます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','must',true,0 from public.questions where legacy_key='english-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','musts',false,1 from public.questions where legacy_key='english-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','must to',false,2 from public.questions where legacy_key='english-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','musted',false,3 from public.questions where legacy_key='english-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-22',s.id,'multiple_choice',1,'{"text":"If it rains tomorrow, we ___ at home.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"will stay"}'::jsonb,'未来の結果はwill＋動詞の原形で表せます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','will stay',true,0 from public.questions where legacy_key='english-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','stays',false,1 from public.questions where legacy_key='english-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','stayed yesterday',false,2 from public.questions where legacy_key='english-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','stay yesterday',false,3 from public.questions where legacy_key='english-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-23',s.id,'multiple_choice',1,'{"text":"I don''t know ___ to use this machine.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"how"}'::jsonb,'how to＋動詞で「〜の仕方」を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','how',true,0 from public.questions where legacy_key='english-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','what',false,1 from public.questions where legacy_key='english-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','who',false,2 from public.questions where legacy_key='english-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','when',false,3 from public.questions where legacy_key='english-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-24',s.id,'multiple_choice',1,'{"text":"The box is too heavy for me ___.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"to carry"}'::jsonb,'too〜to...は「〜すぎて...できない」という意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','to carry',true,0 from public.questions where legacy_key='english-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','carry',false,1 from public.questions where legacy_key='english-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','carrying',false,2 from public.questions where legacy_key='english-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','carries',false,3 from public.questions where legacy_key='english-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-25',s.id,'multiple_choice',1,'{"text":"He was so tired ___ he went to bed early.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"that"}'::jsonb,'so〜that...は「とても〜なので...」を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','that',true,0 from public.questions where legacy_key='english-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','than',false,1 from public.questions where legacy_key='english-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','because of',false,2 from public.questions where legacy_key='english-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','but',false,3 from public.questions where legacy_key='english-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-26',s.id,'multiple_choice',1,'{"text":"I ___ to play outside every day when I was a child.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"used"}'::jsonb,'used to＋動詞で過去の習慣を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','used',true,0 from public.questions where legacy_key='english-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','use',false,1 from public.questions where legacy_key='english-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','using',false,2 from public.questions where legacy_key='english-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','uses',false,3 from public.questions where legacy_key='english-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-27',s.id,'multiple_choice',1,'{"text":"She is interested ___ Japanese history.","unit":"文法"}'::jsonb,'{"choice_key":"a","value":"in"}'::jsonb,'be interested inで「〜に興味がある」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','in',true,0 from public.questions where legacy_key='english-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','at',false,1 from public.questions where legacy_key='english-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','on',false,2 from public.questions where legacy_key='english-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','for',false,3 from public.questions where legacy_key='english-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-28',s.id,'multiple_choice',3,'{"text":"「どのくらい長く日本に住んでいますか」に対する質問は？","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"How long have you lived in Japan?"}'::jsonb,'期間を聞くときはHow longを使います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','How long have you lived in Japan?',true,0 from public.questions where legacy_key='english-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','How many have you lived in Japan?',false,1 from public.questions where legacy_key='english-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','How far have you lived in Japan?',false,2 from public.questions where legacy_key='english-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','How often have you lived in Japan?',false,3 from public.questions where legacy_key='english-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-29',s.id,'multiple_choice',3,'{"text":"Would you like some tea? への自然な返答は？","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"Yes, please."}'::jsonb,'Would you like〜?にはYes, please.と答えられます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','Yes, please.',true,0 from public.questions where legacy_key='english-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','Yes, I would like yesterday.',false,1 from public.questions where legacy_key='english-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','No, I am tea.',false,2 from public.questions where legacy_key='english-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Thank you for tea yesterday.',false,3 from public.questions where legacy_key='english-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-30',s.id,'multiple_choice',1,'{"text":"I''m looking forward to ___ you.","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"seeing"}'::jsonb,'look forward toのtoは前置詞なので後ろは動名詞です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','seeing',true,0 from public.questions where legacy_key='english-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','see',false,1 from public.questions where legacy_key='english-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','saw',false,2 from public.questions where legacy_key='english-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','sees',false,3 from public.questions where legacy_key='english-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-31',s.id,'multiple_choice',1,'{"text":"Thank you for ___ me.","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"helping"}'::jsonb,'forは前置詞なので後ろには動名詞が来ます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','helping',true,0 from public.questions where legacy_key='english-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','help',false,1 from public.questions where legacy_key='english-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','helped',false,2 from public.questions where legacy_key='english-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','helps',false,3 from public.questions where legacy_key='english-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-32',s.id,'multiple_choice',1,'{"text":"Could you tell me where the station ___?","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"is"}'::jsonb,'間接疑問文では主語＋動詞の語順になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','is',true,0 from public.questions where legacy_key='english-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','does',false,1 from public.questions where legacy_key='english-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','did',false,2 from public.questions where legacy_key='english-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','are',false,3 from public.questions where legacy_key='english-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-33',s.id,'multiple_choice',1,'{"text":"It takes ten minutes ___ to school.","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"to walk"}'::jsonb,'It takes＋時間＋to＋動詞で所要時間を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','to walk',true,0 from public.questions where legacy_key='english-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','walk',false,1 from public.questions where legacy_key='english-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','walking yesterday',false,2 from public.questions where legacy_key='english-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','walks',false,3 from public.questions where legacy_key='english-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-34',s.id,'multiple_choice',1,'{"text":"Both A ___ B are important.","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"and"}'::jsonb,'both A and Bで「AもBも両方」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','and',true,0 from public.questions where legacy_key='english-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','or',false,1 from public.questions where legacy_key='english-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','but',false,2 from public.questions where legacy_key='english-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','nor',false,3 from public.questions where legacy_key='english-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-35',s.id,'multiple_choice',1,'{"text":"Either you ___ I must go.","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"or"}'::jsonb,'either A or Bで「AかBのどちらか」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','or',true,0 from public.questions where legacy_key='english-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','and',false,1 from public.questions where legacy_key='english-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','but',false,2 from public.questions where legacy_key='english-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','so',false,3 from public.questions where legacy_key='english-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'english-36',s.id,'multiple_choice',1,'{"text":"I have ___ finished my homework.","unit":"表現"}'::jsonb,'{"choice_key":"a","value":"already"}'::jsonb,'肯定文で「すでに」を表すalreadyが入ります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','already',true,0 from public.questions where legacy_key='english-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','yet',false,1 from public.questions where legacy_key='english-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ever',false,2 from public.questions where legacy_key='english-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','since',false,3 from public.questions where legacy_key='english-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-1',s.id,'multiple_choice',1,'{"text":"ナトリウム原子が電子を1個失うと何になる？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"Na⁺"}'::jsonb,'電子を失うと正の電気を帯び、陽イオンになります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','Na⁺',true,0 from public.questions where legacy_key='science-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','Na⁻',false,1 from public.questions where legacy_key='science-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Na²⁺',false,2 from public.questions where legacy_key='science-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Na²⁻',false,3 from public.questions where legacy_key='science-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-2',s.id,'multiple_choice',1,'{"text":"塩素原子が電子を1個受け取ると何になる？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"Cl⁻"}'::jsonb,'電子を受け取ると負の電気を帯び、陰イオンになります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','Cl⁻',true,0 from public.questions where legacy_key='science-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','Cl⁺',false,1 from public.questions where legacy_key='science-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Cl²⁻',false,2 from public.questions where legacy_key='science-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Cl²⁺',false,3 from public.questions where legacy_key='science-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-3',s.id,'multiple_choice',1,'{"text":"酸性の水溶液に多く含まれるイオンは？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"H⁺"}'::jsonb,'酸性は水素イオンH⁺が多い状態です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','H⁺',true,0 from public.questions where legacy_key='science-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','OH⁻',false,1 from public.questions where legacy_key='science-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Na⁺',false,2 from public.questions where legacy_key='science-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Cl⁻',false,3 from public.questions where legacy_key='science-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-4',s.id,'multiple_choice',1,'{"text":"アルカリ性の水溶液に多く含まれるイオンは？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"OH⁻"}'::jsonb,'アルカリ性は水酸化物イオンOH⁻が多い状態です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','OH⁻',true,0 from public.questions where legacy_key='science-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','H⁺',false,1 from public.questions where legacy_key='science-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Cu²⁺',false,2 from public.questions where legacy_key='science-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','SO₄²⁻',false,3 from public.questions where legacy_key='science-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-5',s.id,'multiple_choice',1,'{"text":"中性の水溶液のpHはおよそいくつ？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"7"}'::jsonb,'pH7が中性、7より小さいと酸性、大きいとアルカリ性です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','7',true,0 from public.questions where legacy_key='science-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','0',false,1 from public.questions where legacy_key='science-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1',false,2 from public.questions where legacy_key='science-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','14',false,3 from public.questions where legacy_key='science-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-6',s.id,'multiple_choice',1,'{"text":"酸とアルカリが反応して水と塩ができる反応は？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"中和"}'::jsonb,'H⁺とOH⁻が結びついて水ができ、塩も生成します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','中和',true,0 from public.questions where legacy_key='science-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','酸化',false,1 from public.questions where legacy_key='science-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','還元',false,2 from public.questions where legacy_key='science-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','燃焼',false,3 from public.questions where legacy_key='science-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-7',s.id,'multiple_choice',1,'{"text":"塩酸と水酸化ナトリウム水溶液の中和でできる塩は？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"塩化ナトリウム"}'::jsonb,'HCl＋NaOH→NaCl＋H₂Oです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','塩化ナトリウム',true,0 from public.questions where legacy_key='science-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','硫酸ナトリウム',false,1 from public.questions where legacy_key='science-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','炭酸ナトリウム',false,2 from public.questions where legacy_key='science-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','塩化水素',false,3 from public.questions where legacy_key='science-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-8',s.id,'multiple_choice',1,'{"text":"水の電気分解で発生する水素と酸素の体積比は？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"2:1"}'::jsonb,'陰極の水素が陽極の酸素の約2倍発生します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','2:1',true,0 from public.questions where legacy_key='science-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1:2',false,1 from public.questions where legacy_key='science-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1:1',false,2 from public.questions where legacy_key='science-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3:1',false,3 from public.questions where legacy_key='science-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-9',s.id,'multiple_choice',1,'{"text":"塩化銅水溶液の電気分解で陰極に付く物質は？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"銅"}'::jsonb,'Cu²⁺が電子を受け取り、銅として付着します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','銅',true,0 from public.questions where legacy_key='science-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','塩素',false,1 from public.questions where legacy_key='science-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','水素',false,2 from public.questions where legacy_key='science-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','酸素',false,3 from public.questions where legacy_key='science-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-10',s.id,'multiple_choice',1,'{"text":"塩化銅水溶液の電気分解で陽極から発生する気体は？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"塩素"}'::jsonb,'Cl⁻が電子を失い、塩素が発生します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','塩素',true,0 from public.questions where legacy_key='science-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','水素',false,1 from public.questions where legacy_key='science-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','酸素',false,2 from public.questions where legacy_key='science-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','二酸化炭素',false,3 from public.questions where legacy_key='science-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-11',s.id,'multiple_choice',1,'{"text":"亜鉛板と銅板の電池で、電子が流れ出すのはどちら？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"亜鉛板"}'::jsonb,'亜鉛が電子を失って溶け、電子は導線を通って銅板へ流れます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','亜鉛板',true,0 from public.questions where legacy_key='science-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','銅板',false,1 from public.questions where legacy_key='science-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','両方同時',false,2 from public.questions where legacy_key='science-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','どちらでもない',false,3 from public.questions where legacy_key='science-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-12',s.id,'multiple_choice',1,'{"text":"物質が酸素と結びつく変化を何という？","unit":"化学"}'::jsonb,'{"choice_key":"a","value":"酸化"}'::jsonb,'酸素と結びつく変化は酸化です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','酸化',true,0 from public.questions where legacy_key='science-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','還元',false,1 from public.questions where legacy_key='science-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','中和',false,2 from public.questions where legacy_key='science-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','蒸発',false,3 from public.questions where legacy_key='science-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-13',s.id,'multiple_choice',1,'{"text":"速さを求める式はどれ？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"距離 ÷ 時間"}'::jsonb,'速さは単位時間に進む距離です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','距離 ÷ 時間',true,0 from public.questions where legacy_key='science-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','時間 ÷ 距離',false,1 from public.questions where legacy_key='science-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','距離 × 時間',false,2 from public.questions where legacy_key='science-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','力 × 距離',false,3 from public.questions where legacy_key='science-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-14',s.id,'multiple_choice',3,'{"text":"物体の速さが時間とともに変化する割合を何という？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"加速度"}'::jsonb,'加速度は速さの変化量を時間で割ったものです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','加速度',true,0 from public.questions where legacy_key='science-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','慣性',false,1 from public.questions where legacy_key='science-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','仕事率',false,2 from public.questions where legacy_key='science-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','密度',false,3 from public.questions where legacy_key='science-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-15',s.id,'multiple_choice',1,'{"text":"物体がそのままの運動を続けようとする性質は？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"慣性"}'::jsonb,'力が働かなければ、物体は静止または等速直線運動を続けます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','慣性',true,0 from public.questions where legacy_key='science-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','摩擦',false,1 from public.questions where legacy_key='science-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','重力',false,2 from public.questions where legacy_key='science-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','浮力',false,3 from public.questions where legacy_key='science-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-16',s.id,'multiple_choice',3,'{"text":"壁を押すと壁から押し返される力は、どの法則の例？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"作用・反作用の法則"}'::jsonb,'作用と反作用は大きさが等しく、向きが反対です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','作用・反作用の法則',true,0 from public.questions where legacy_key='science-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','慣性の法則',false,1 from public.questions where legacy_key='science-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','エネルギー保存',false,2 from public.questions where legacy_key='science-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','オームの法則',false,3 from public.questions where legacy_key='science-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-17',s.id,'multiple_choice',1,'{"text":"地球が物体を引きつける力を何という？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"重力"}'::jsonb,'重力によって物体は地球の中心方向へ引かれます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','重力',true,0 from public.questions where legacy_key='science-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','磁力',false,1 from public.questions where legacy_key='science-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','摩擦力',false,2 from public.questions where legacy_key='science-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','弾性力',false,3 from public.questions where legacy_key='science-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-18',s.id,'multiple_choice',3,'{"text":"仕事を求める式はどれ？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"力 × 力の向きに動いた距離"}'::jsonb,'仕事の単位はジュール（J）です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','力 × 力の向きに動いた距離',true,0 from public.questions where legacy_key='science-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','力 ÷ 距離',false,1 from public.questions where legacy_key='science-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','距離 ÷ 時間',false,2 from public.questions where legacy_key='science-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','質量 × 速さ',false,3 from public.questions where legacy_key='science-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-19',s.id,'multiple_choice',1,'{"text":"仕事率を求める式はどれ？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"仕事 ÷ 時間"}'::jsonb,'仕事率は1秒あたりの仕事を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','仕事 ÷ 時間',true,0 from public.questions where legacy_key='science-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','仕事 × 時間',false,1 from public.questions where legacy_key='science-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','力 ÷ 質量',false,2 from public.questions where legacy_key='science-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','距離 ÷ 力',false,3 from public.questions where legacy_key='science-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-20',s.id,'multiple_choice',3,'{"text":"運動エネルギーが大きくなる条件はどれ？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"質量が大きく、速さが大きい"}'::jsonb,'運動エネルギーは質量と速さの2乗に比例します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','質量が大きく、速さが大きい',true,0 from public.questions where legacy_key='science-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','質量が小さく、速さが小さい',false,1 from public.questions where legacy_key='science-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','高さだけが高い',false,2 from public.questions where legacy_key='science-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','温度だけが高い',false,3 from public.questions where legacy_key='science-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-21',s.id,'multiple_choice',3,'{"text":"位置エネルギーが大きくなる条件はどれ？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"質量が大きく、位置が高い"}'::jsonb,'位置エネルギーは質量と高さに比例します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','質量が大きく、位置が高い',true,0 from public.questions where legacy_key='science-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','質量が小さく、位置が低い',false,1 from public.questions where legacy_key='science-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','速さだけが小さい',false,2 from public.questions where legacy_key='science-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','面積だけが大きい',false,3 from public.questions where legacy_key='science-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-22',s.id,'multiple_choice',3,'{"text":"ジェットコースターが下るとき、位置エネルギーは主に何に変わる？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"運動エネルギー"}'::jsonb,'高さが下がる分、速さが増して運動エネルギーになります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','運動エネルギー',true,0 from public.questions where legacy_key='science-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','電気エネルギー',false,1 from public.questions where legacy_key='science-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','化学エネルギー',false,2 from public.questions where legacy_key='science-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','光エネルギー',false,3 from public.questions where legacy_key='science-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-23',s.id,'multiple_choice',3,'{"text":"摩擦があると、運動エネルギーの一部は主に何になる？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"熱エネルギー"}'::jsonb,'摩擦によって熱が発生し、力学的エネルギーは減少します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','熱エネルギー',true,0 from public.questions where legacy_key='science-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','位置エネルギーだけ',false,1 from public.questions where legacy_key='science-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','核エネルギー',false,2 from public.questions where legacy_key='science-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','化学エネルギーだけ',false,3 from public.questions where legacy_key='science-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-24',s.id,'multiple_choice',3,'{"text":"エネルギーが形を変えても全体量が変わらないことを何という？","unit":"運動とエネルギー"}'::jsonb,'{"choice_key":"a","value":"エネルギー保存の法則"}'::jsonb,'エネルギーは変換されても総量は保存されます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','エネルギー保存の法則',true,0 from public.questions where legacy_key='science-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','慣性の法則',false,1 from public.questions where legacy_key='science-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','作用・反作用の法則',false,2 from public.questions where legacy_key='science-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','質量保存の法則',false,3 from public.questions where legacy_key='science-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-25',s.id,'multiple_choice',1,'{"text":"遺伝情報を伝える物質はどれ？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"DNA"}'::jsonb,'DNAには遺伝情報が記録されています。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','DNA',true,0 from public.questions where legacy_key='science-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ATPだけ',false,1 from public.questions where legacy_key='science-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','デンプン',false,2 from public.questions where legacy_key='science-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','脂肪',false,3 from public.questions where legacy_key='science-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-26',s.id,'multiple_choice',1,'{"text":"DNAのうち、特定の形質を決める部分を何という？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"遺伝子"}'::jsonb,'遺伝子はDNAの特定の領域です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','遺伝子',true,0 from public.questions where legacy_key='science-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','細胞膜',false,1 from public.questions where legacy_key='science-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','染色体全体だけ',false,2 from public.questions where legacy_key='science-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','核小体',false,3 from public.questions where legacy_key='science-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-27',s.id,'multiple_choice',1,'{"text":"生殖細胞を作るときに染色体数が半分になる分裂は？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"減数分裂"}'::jsonb,'減数分裂で精子や卵などの生殖細胞が作られます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','減数分裂',true,0 from public.questions where legacy_key='science-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','体細胞分裂',false,1 from public.questions where legacy_key='science-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','二分裂',false,2 from public.questions where legacy_key='science-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','出芽',false,3 from public.questions where legacy_key='science-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-28',s.id,'multiple_choice',1,'{"text":"対立形質のうち、子に現れやすい形質を何という？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"優性形質"}'::jsonb,'優性形質は、優性の遺伝子を1つ持つだけでも現れます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','優性形質',true,0 from public.questions where legacy_key='science-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','劣性形質',false,1 from public.questions where legacy_key='science-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','中間形質',false,2 from public.questions where legacy_key='science-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','突然変異',false,3 from public.questions where legacy_key='science-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-29',s.id,'multiple_choice',1,'{"text":"光合成をして有機物を作る生物を生態系で何という？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"生産者"}'::jsonb,'植物などの生産者が生態系の出発点になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','生産者',true,0 from public.questions where legacy_key='science-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','消費者',false,1 from public.questions where legacy_key='science-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','分解者',false,2 from public.questions where legacy_key='science-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','捕食者',false,3 from public.questions where legacy_key='science-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-30',s.id,'multiple_choice',1,'{"text":"死んだ生物を分解して無機物に戻す生物は？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"分解者"}'::jsonb,'細菌や菌類などが分解者として働きます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','分解者',true,0 from public.questions where legacy_key='science-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','生産者',false,1 from public.questions where legacy_key='science-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','一次消費者',false,2 from public.questions where legacy_key='science-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','二次消費者',false,3 from public.questions where legacy_key='science-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-31',s.id,'multiple_choice',1,'{"text":"生物同士の食べる・食べられる関係を何という？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"食物連鎖"}'::jsonb,'食物連鎖が複雑につながると食物網になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','食物連鎖',true,0 from public.questions where legacy_key='science-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','共生だけ',false,1 from public.questions where legacy_key='science-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','競争だけ',false,2 from public.questions where legacy_key='science-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','物質循環だけ',false,3 from public.questions where legacy_key='science-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-32',s.id,'multiple_choice',1,'{"text":"季節が変化する主な原因はどれ？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"地軸が傾いたまま公転する"}'::jsonb,'地軸の傾きにより、太陽光の当たり方が季節で変わります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','地軸が傾いたまま公転する',true,0 from public.questions where legacy_key='science-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','地球と太陽の距離だけ',false,1 from public.questions where legacy_key='science-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','月の満ち欠け',false,2 from public.questions where legacy_key='science-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','自転が止まる',false,3 from public.questions where legacy_key='science-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-33',s.id,'multiple_choice',1,'{"text":"月が満ち欠けして見える理由はどれ？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"太陽光が当たる部分の見え方が変わる"}'::jsonb,'月の公転により、地球から見える明るい部分が変化します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','太陽光が当たる部分の見え方が変わる',true,0 from public.questions where legacy_key='science-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','月自体が形を変える',false,1 from public.questions where legacy_key='science-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','雲が月を削る',false,2 from public.questions where legacy_key='science-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','地球の影が毎回かかる',false,3 from public.questions where legacy_key='science-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-34',s.id,'multiple_choice',1,'{"text":"太陽・月・地球の順に並ぶと起こる現象は？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"日食"}'::jsonb,'月が太陽を隠すと日食になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','日食',true,0 from public.questions where legacy_key='science-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','月食',false,1 from public.questions where legacy_key='science-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','満月',false,2 from public.questions where legacy_key='science-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','流星群',false,3 from public.questions where legacy_key='science-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-35',s.id,'multiple_choice',1,'{"text":"太陽・地球・月の順に並ぶと起こる現象は？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"月食"}'::jsonb,'月が地球の影に入ると月食になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','月食',true,0 from public.questions where legacy_key='science-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','日食',false,1 from public.questions where legacy_key='science-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','新月',false,2 from public.questions where legacy_key='science-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','金環日食',false,3 from public.questions where legacy_key='science-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'science-36',s.id,'multiple_choice',1,'{"text":"地震が多く起こる場所に共通する特徴は？","unit":"生命・地球"}'::jsonb,'{"choice_key":"a","value":"プレートの境界付近"}'::jsonb,'プレート同士が押し合う境界付近で地震が多く起こります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','プレートの境界付近',true,0 from public.questions where legacy_key='science-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','赤道付近だけ',false,1 from public.questions where legacy_key='science-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','砂漠の中心',false,2 from public.questions where legacy_key='science-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','大陸の中央だけ',false,3 from public.questions where legacy_key='science-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-1',s.id,'multiple_choice',1,'{"text":"赤道を0度として南北を表す線を何という？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"緯線"}'::jsonb,'緯線は東西に引かれ、緯度を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','緯線',true,0 from public.questions where legacy_key='social-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','経線',false,1 from public.questions where legacy_key='social-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','本初子午線',false,2 from public.questions where legacy_key='social-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','日付変更線',false,3 from public.questions where legacy_key='social-1'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-2',s.id,'multiple_choice',1,'{"text":"本初子午線を0度として東西を表す線を何という？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"経線"}'::jsonb,'経線は南北に引かれ、経度を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','経線',true,0 from public.questions where legacy_key='social-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','緯線',false,1 from public.questions where legacy_key='social-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','赤道',false,2 from public.questions where legacy_key='social-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','回帰線',false,3 from public.questions where legacy_key='social-2'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-3',s.id,'multiple_choice',1,'{"text":"経度15度で生じる時差はおよそ何時間？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"1時間"}'::jsonb,'地球は24時間で360度自転するため、15度で1時間です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1時間',true,0 from public.questions where legacy_key='social-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','15分',false,1 from public.questions where legacy_key='social-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','2時間',false,2 from public.questions where legacy_key='social-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','24時間',false,3 from public.questions where legacy_key='social-3'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-4',s.id,'multiple_choice',1,'{"text":"季節によって風向きが変わる風を何という？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"季節風"}'::jsonb,'季節風はモンスーンとも呼ばれます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','季節風',true,0 from public.questions where legacy_key='social-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','偏西風',false,1 from public.questions where legacy_key='social-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','貿易風',false,2 from public.questions where legacy_key='social-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','台風',false,3 from public.questions where legacy_key='social-4'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-5',s.id,'multiple_choice',1,'{"text":"人口密度を求める式はどれ？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"人口 ÷ 面積"}'::jsonb,'人口密度は1km²あたりの人口で表すことが多いです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','人口 ÷ 面積',true,0 from public.questions where legacy_key='social-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','面積 ÷ 人口',false,1 from public.questions where legacy_key='social-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','人口 × 面積',false,2 from public.questions where legacy_key='social-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','人口 ÷ 世帯数',false,3 from public.questions where legacy_key='social-5'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-6',s.id,'multiple_choice',1,'{"text":"65歳以上の人口割合が高くなる現象を何という？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"高齢化"}'::jsonb,'高齢化が進むと医療や介護の負担が課題になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','高齢化',true,0 from public.questions where legacy_key='social-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','都市化',false,1 from public.questions where legacy_key='social-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','過疎化だけ',false,2 from public.questions where legacy_key='social-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','国際化',false,3 from public.questions where legacy_key='social-6'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-7',s.id,'multiple_choice',1,'{"text":"原料を輸入し、製品を輸出する貿易を何という？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"加工貿易"}'::jsonb,'加工貿易は原料を加工して輸出する形です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','加工貿易',true,0 from public.questions where legacy_key='social-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','中継貿易',false,1 from public.questions where legacy_key='social-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','自由貿易',false,2 from public.questions where legacy_key='social-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','保護貿易',false,3 from public.questions where legacy_key='social-7'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-8',s.id,'multiple_choice',1,'{"text":"稲作に適した日本の地形・気候の組み合わせは？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"平野と高温多湿な夏"}'::jsonb,'稲は生育期に多くの水と高温を必要とします。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','平野と高温多湿な夏',true,0 from public.questions where legacy_key='social-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','高原と乾燥した夏',false,1 from public.questions where legacy_key='social-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','砂漠と少雨',false,2 from public.questions where legacy_key='social-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','寒冷地と短い夏だけ',false,3 from public.questions where legacy_key='social-8'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-9',s.id,'multiple_choice',1,'{"text":"ヨーロッパの政治・経済統合を進める組織は？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"EU"}'::jsonb,'EUは欧州連合です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','EU',true,0 from public.questions where legacy_key='social-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ASEAN',false,1 from public.questions where legacy_key='social-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','OPEC',false,2 from public.questions where legacy_key='social-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','APEC',false,3 from public.questions where legacy_key='social-9'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-10',s.id,'multiple_choice',1,'{"text":"東南アジア諸国の地域協力組織は？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"ASEAN"}'::jsonb,'ASEANは東南アジア諸国連合です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','ASEAN',true,0 from public.questions where legacy_key='social-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','EU',false,1 from public.questions where legacy_key='social-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','NATO',false,2 from public.questions where legacy_key='social-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','OECD',false,3 from public.questions where legacy_key='social-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-11',s.id,'multiple_choice',1,'{"text":"石油輸出国の利益を守るために作られた組織は？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"OPEC"}'::jsonb,'OPECは石油輸出国機構です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','OPEC',true,0 from public.questions where legacy_key='social-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','WHO',false,1 from public.questions where legacy_key='social-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','UNESCO',false,2 from public.questions where legacy_key='social-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','WTO',false,3 from public.questions where legacy_key='social-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-12',s.id,'multiple_choice',1,'{"text":"持続可能な開発目標の略称は？","unit":"地理"}'::jsonb,'{"choice_key":"a","value":"SDGs"}'::jsonb,'SDGsは2030年までの国際目標です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','SDGs',true,0 from public.questions where legacy_key='social-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','GDP',false,1 from public.questions where legacy_key='social-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ICT',false,2 from public.questions where legacy_key='social-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ODA',false,3 from public.questions where legacy_key='social-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-13',s.id,'multiple_choice',1,'{"text":"1868年に始まった日本の近代化改革を何という？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"明治維新"}'::jsonb,'明治維新により近代国家づくりが進められました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','明治維新',true,0 from public.questions where legacy_key='social-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','大化の改新',false,1 from public.questions where legacy_key='social-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','建武の新政',false,2 from public.questions where legacy_key='social-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','文明開化だけ',false,3 from public.questions where legacy_key='social-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-14',s.id,'multiple_choice',1,'{"text":"明治政府が政治方針を示した文書は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"五箇条の御誓文"}'::jsonb,'五箇条の御誓文は1868年に出されました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','五箇条の御誓文',true,0 from public.questions where legacy_key='social-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','十七条の憲法',false,1 from public.questions where legacy_key='social-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','御成敗式目',false,2 from public.questions where legacy_key='social-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','武家諸法度',false,3 from public.questions where legacy_key='social-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-15',s.id,'multiple_choice',1,'{"text":"明治時代に土地所有者へ地券を交付し、税を現金で納めさせた改革は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"地租改正"}'::jsonb,'地租改正で政府の財政基盤が安定しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','地租改正',true,0 from public.questions where legacy_key='social-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','太閤検地',false,1 from public.questions where legacy_key='social-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','班田収授',false,2 from public.questions where legacy_key='social-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','楽市・楽座',false,3 from public.questions where legacy_key='social-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-16',s.id,'multiple_choice',1,'{"text":"1894年に始まった日本と清の戦争は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"日清戦争"}'::jsonb,'日清戦争は朝鮮をめぐる対立が背景にありました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','日清戦争',true,0 from public.questions where legacy_key='social-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','日露戦争',false,1 from public.questions where legacy_key='social-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','西南戦争',false,2 from public.questions where legacy_key='social-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','第一次世界大戦',false,3 from public.questions where legacy_key='social-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-17',s.id,'multiple_choice',1,'{"text":"1904年に始まった日本とロシアの戦争は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"日露戦争"}'::jsonb,'日露戦争は満州や朝鮮をめぐる対立から起こりました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','日露戦争',true,0 from public.questions where legacy_key='social-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','日清戦争',false,1 from public.questions where legacy_key='social-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','満州事変',false,2 from public.questions where legacy_key='social-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','太平洋戦争',false,3 from public.questions where legacy_key='social-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-18',s.id,'multiple_choice',1,'{"text":"1914年に始まった世界規模の戦争は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"第一次世界大戦"}'::jsonb,'第一次世界大戦は1914年から1918年まで続きました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','第一次世界大戦',true,0 from public.questions where legacy_key='social-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','第二次世界大戦',false,1 from public.questions where legacy_key='social-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','冷戦',false,2 from public.questions where legacy_key='social-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','朝鮮戦争',false,3 from public.questions where legacy_key='social-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-19',s.id,'multiple_choice',1,'{"text":"1929年にアメリカから始まった世界的な不況は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"世界恐慌"}'::jsonb,'株価大暴落をきっかけに世界恐慌が広がりました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','世界恐慌',true,0 from public.questions where legacy_key='social-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','石油危機',false,1 from public.questions where legacy_key='social-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','バブル崩壊',false,2 from public.questions where legacy_key='social-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','リーマン・ショック',false,3 from public.questions where legacy_key='social-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-20',s.id,'multiple_choice',1,'{"text":"1931年に日本軍が満州で起こした事件は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"満州事変"}'::jsonb,'満州事変後、満州国が建国されました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','満州事変',true,0 from public.questions where legacy_key='social-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','盧溝橋事件',false,1 from public.questions where legacy_key='social-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','二・二六事件',false,2 from public.questions where legacy_key='social-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','五・一五事件',false,3 from public.questions where legacy_key='social-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-21',s.id,'multiple_choice',1,'{"text":"日本がポツダム宣言を受け入れて第二次世界大戦が終わった年は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"1945年"}'::jsonb,'1945年8月に日本はポツダム宣言を受諾しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1945年',true,0 from public.questions where legacy_key='social-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1939年',false,1 from public.questions where legacy_key='social-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1951年',false,2 from public.questions where legacy_key='social-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1960年',false,3 from public.questions where legacy_key='social-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-22',s.id,'multiple_choice',1,'{"text":"日本が独立を回復した1951年の条約は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"サンフランシスコ平和条約"}'::jsonb,'条約は1952年に発効し、日本は独立を回復しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','サンフランシスコ平和条約',true,0 from public.questions where legacy_key='social-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','日米和親条約',false,1 from public.questions where legacy_key='social-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ポーツマス条約',false,2 from public.questions where legacy_key='social-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','下関条約',false,3 from public.questions where legacy_key='social-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-23',s.id,'multiple_choice',1,'{"text":"1950年代後半から1970年代初めの急速な経済成長を何という？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"高度経済成長"}'::jsonb,'産業発展と生活水準の向上が急速に進みました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','高度経済成長',true,0 from public.questions where legacy_key='social-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','バブル経済',false,1 from public.questions where legacy_key='social-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','安定成長',false,2 from public.questions where legacy_key='social-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','明治維新',false,3 from public.questions where legacy_key='social-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-24',s.id,'multiple_choice',1,'{"text":"1973年に石油価格が高騰して起こった混乱は？","unit":"歴史"}'::jsonb,'{"choice_key":"a","value":"石油危機"}'::jsonb,'石油危機により高度経済成長は終わりました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','石油危機',true,0 from public.questions where legacy_key='social-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','世界恐慌',false,1 from public.questions where legacy_key='social-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','米騒動',false,2 from public.questions where legacy_key='social-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','金融危機',false,3 from public.questions where legacy_key='social-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-25',s.id,'multiple_choice',3,'{"text":"日本国憲法の三大原則に含まれないものは？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"天皇主権"}'::jsonb,'三大原則は国民主権、基本的人権の尊重、平和主義です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','天皇主権',true,0 from public.questions where legacy_key='social-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','国民主権',false,1 from public.questions where legacy_key='social-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','基本的人権の尊重',false,2 from public.questions where legacy_key='social-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','平和主義',false,3 from public.questions where legacy_key='social-25'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-26',s.id,'multiple_choice',3,'{"text":"国の政治のあり方を最終的に決める力が国民にある原則は？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"国民主権"}'::jsonb,'国民主権は民主政治の基本です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','国民主権',true,0 from public.questions where legacy_key='social-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','地方分権',false,1 from public.questions where legacy_key='social-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','三権分立',false,2 from public.questions where legacy_key='social-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','法治主義',false,3 from public.questions where legacy_key='social-26'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-27',s.id,'multiple_choice',3,'{"text":"戦争の放棄などを定めた日本国憲法の条文は？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"第9条"}'::jsonb,'第9条は平和主義を具体化した条文です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','第9条',true,0 from public.questions where legacy_key='social-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','第1条',false,1 from public.questions where legacy_key='social-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','第25条',false,2 from public.questions where legacy_key='social-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','第96条',false,3 from public.questions where legacy_key='social-27'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-28',s.id,'multiple_choice',1,'{"text":"国の唯一の立法機関はどれ？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"国会"}'::jsonb,'国会は法律を作る立法機関です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','国会',true,0 from public.questions where legacy_key='social-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','内閣',false,1 from public.questions where legacy_key='social-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','裁判所',false,2 from public.questions where legacy_key='social-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','地方議会',false,3 from public.questions where legacy_key='social-28'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-29',s.id,'multiple_choice',1,'{"text":"国の行政を担当する機関はどれ？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"内閣"}'::jsonb,'内閣は法律に基づいて行政を行います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','内閣',true,0 from public.questions where legacy_key='social-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','国会',false,1 from public.questions where legacy_key='social-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','最高裁判所',false,2 from public.questions where legacy_key='social-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','会計検査院',false,3 from public.questions where legacy_key='social-29'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-30',s.id,'multiple_choice',3,'{"text":"法律や行政が憲法に合っているか判断する権限を何という？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"違憲審査権"}'::jsonb,'裁判所が違憲審査権を持ちます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','違憲審査権',true,0 from public.questions where legacy_key='social-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','立法権',false,1 from public.questions where legacy_key='social-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','予算編成権',false,2 from public.questions where legacy_key='social-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','条約締結権',false,3 from public.questions where legacy_key='social-30'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-31',s.id,'multiple_choice',3,'{"text":"立法・行政・司法を分ける仕組みを何という？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"三権分立"}'::jsonb,'権力の集中を防ぐための仕組みです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','三権分立',true,0 from public.questions where legacy_key='social-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','地方自治',false,1 from public.questions where legacy_key='social-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','議院内閣制',false,2 from public.questions where legacy_key='social-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','二院制',false,3 from public.questions where legacy_key='social-31'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-32',s.id,'multiple_choice',3,'{"text":"都道府県や市町村が住民の意思で政治を行う仕組みは？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"地方自治"}'::jsonb,'地方自治は民主主義の学校とも呼ばれます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','地方自治',true,0 from public.questions where legacy_key='social-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','中央集権',false,1 from public.questions where legacy_key='social-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','三権分立',false,2 from public.questions where legacy_key='social-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','議院内閣制',false,3 from public.questions where legacy_key='social-32'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-33',s.id,'multiple_choice',3,'{"text":"国や地方公共団体の活動に必要なお金を国民などが納めるものは？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"税金"}'::jsonb,'税金は公共サービスを支える財源です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','税金',true,0 from public.questions where legacy_key='social-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','保険料だけ',false,1 from public.questions where legacy_key='social-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','寄付金だけ',false,2 from public.questions where legacy_key='social-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','手数料だけ',false,3 from public.questions where legacy_key='social-33'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-34',s.id,'multiple_choice',1,'{"text":"価格が上がると一般に需要量はどうなる？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"減る"}'::jsonb,'他の条件が同じなら、価格上昇で需要量は減少します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','減る',true,0 from public.questions where legacy_key='social-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','増える',false,1 from public.questions where legacy_key='social-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','必ず同じ',false,2 from public.questions where legacy_key='social-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','無限に増える',false,3 from public.questions where legacy_key='social-34'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-35',s.id,'multiple_choice',3,'{"text":"物価が継続的に上がり、お金の価値が下がる現象は？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"インフレーション"}'::jsonb,'インフレーションは略してインフレと呼ばれます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','インフレーション',true,0 from public.questions where legacy_key='social-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','デフレーション',false,1 from public.questions where legacy_key='social-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','スタグフレーションだけ',false,2 from public.questions where legacy_key='social-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','デノミネーション',false,3 from public.questions where legacy_key='social-35'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'social-36',s.id,'multiple_choice',1,'{"text":"日本の中央銀行はどれ？","unit":"公民"}'::jsonb,'{"choice_key":"a","value":"日本銀行"}'::jsonb,'日本銀行は金融政策や通貨発行などを担います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','日本銀行',true,0 from public.questions where legacy_key='social-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','財務省',false,1 from public.questions where legacy_key='social-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','東京証券取引所',false,2 from public.questions where legacy_key='social-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ゆうちょ銀行',false,3 from public.questions where legacy_key='social-36'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-01',s.id,'multiple_choice',1,'{"text":"y=(x-2)²+3 の頂点はどれ？","unit":"高校数学・二次関数"}'::jsonb,'{"choice_key":"a","value":"(2, 3)"}'::jsonb,'y=(x-p)²+q の頂点は (p, q) です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','(2, 3)',true,0 from public.questions where legacy_key='hs-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','(−2, 3)',false,1 from public.questions where legacy_key='hs-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','(2, −3)',false,2 from public.questions where legacy_key='hs-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','(−2, −3)',false,3 from public.questions where legacy_key='hs-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-02',s.id,'multiple_choice',1,'{"text":"(x+3)(x-5) を展開したものはどれ？","unit":"高校数学・数と式"}'::jsonb,'{"choice_key":"a","value":"x²-2x-15"}'::jsonb,'x²-5x+3x-15=x²-2x-15 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x²+2x-15',false,0 from public.questions where legacy_key='hs-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x²-2x-15',true,1 from public.questions where legacy_key='hs-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x²-2x+15',false,2 from public.questions where legacy_key='hs-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x²+8x-15',false,3 from public.questions where legacy_key='hs-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-03',s.id,'multiple_choice',1,'{"text":"A={1,2,3}、B={2,3,4} のとき A∩B はどれ？","unit":"高校数学・集合と命題"}'::jsonb,'{"choice_key":"a","value":"{2, 3}"}'::jsonb,'共通部分は両方に含まれる 2 と 3 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','{1, 4}',false,0 from public.questions where legacy_key='hs-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','{1, 2, 3, 4}',false,1 from public.questions where legacy_key='hs-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','{2, 3}',true,2 from public.questions where legacy_key='hs-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','{2}',false,3 from public.questions where legacy_key='hs-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-04',s.id,'multiple_choice',1,'{"text":"sin 30° の値はどれ？","unit":"高校数学・三角比"}'::jsonb,'{"choice_key":"a","value":"1/2"}'::jsonb,'30°-60°-90° の直角三角形から sin30°=1/2 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','√3/2',false,0 from public.questions where legacy_key='hs-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/√2',false,1 from public.questions where legacy_key='hs-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','√3',false,2 from public.questions where legacy_key='hs-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1/2',true,3 from public.questions where legacy_key='hs-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-05',s.id,'multiple_choice',1,'{"text":"2, 4, 6, 8 の平均値はどれ？","unit":"高校数学・データの分析"}'::jsonb,'{"choice_key":"a","value":"5"}'::jsonb,'(2+4+6+8)÷4=5 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5',true,0 from public.questions where legacy_key='hs-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','4',false,1 from public.questions where legacy_key='hs-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','6',false,2 from public.questions where legacy_key='hs-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','20',false,3 from public.questions where legacy_key='hs-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-06',s.id,'multiple_choice',1,'{"text":"硬貨を2回投げて、2回とも表が出る確率はどれ？","unit":"高校数学・場合の数と確率"}'::jsonb,'{"choice_key":"a","value":"1/4"}'::jsonb,'(1/2)×(1/2)=1/4 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2',false,0 from public.questions where legacy_key='hs-math-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/4',true,1 from public.questions where legacy_key='hs-math-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1/3',false,2 from public.questions where legacy_key='hs-math-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3/4',false,3 from public.questions where legacy_key='hs-math-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-07',s.id,'multiple_choice',1,'{"text":"三角形の内角の和はどれ？","unit":"高校数学・図形の性質"}'::jsonb,'{"choice_key":"a","value":"180°"}'::jsonb,'三角形の内角の和は180°です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','90°',false,0 from public.questions where legacy_key='hs-math-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','270°',false,1 from public.questions where legacy_key='hs-math-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','180°',true,2 from public.questions where legacy_key='hs-math-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','360°',false,3 from public.questions where legacy_key='hs-math-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-08',s.id,'multiple_choice',1,'{"text":"84と60の最大公約数はどれ？","unit":"高校数学・整数の性質"}'::jsonb,'{"choice_key":"a","value":"12"}'::jsonb,'84=12×7、60=12×5 で、最大公約数は12です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','6',false,0 from public.questions where legacy_key='hs-math-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','20',false,1 from public.questions where legacy_key='hs-math-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','420',false,2 from public.questions where legacy_key='hs-math-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','12',true,3 from public.questions where legacy_key='hs-math-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-09',s.id,'multiple_choice',3,'{"text":"y=x²-6x+5 の最小値はどれ？","unit":"高校数学・二次関数"}'::jsonb,'{"choice_key":"a","value":"-4"}'::jsonb,'y=(x-3)²-4 なので、x=3 で最小値 -4 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','-4',true,0 from public.questions where legacy_key='hs-math-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','-5',false,1 from public.questions where legacy_key='hs-math-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','3',false,2 from public.questions where legacy_key='hs-math-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','5',false,3 from public.questions where legacy_key='hs-math-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-10',s.id,'multiple_choice',3,'{"text":"x²-5x+6=0 の解はどれ？","unit":"高校数学・二次方程式"}'::jsonb,'{"choice_key":"a","value":"x=2, 3"}'::jsonb,'(x-2)(x-3)=0 より x=2, 3 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x=-2, -3',false,0 from public.questions where legacy_key='hs-math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x=2, 3',true,1 from public.questions where legacy_key='hs-math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','x=1, 6',false,2 from public.questions where legacy_key='hs-math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x=-1, -6',false,3 from public.questions where legacy_key='hs-math-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-11',s.id,'multiple_choice',3,'{"text":"cos 120° の値はどれ？","unit":"高校数学・三角比"}'::jsonb,'{"choice_key":"a","value":"-1/2"}'::jsonb,'cos120°=-cos60°=-1/2 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2',false,0 from public.questions where legacy_key='hs-math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','-√3/2',false,1 from public.questions where legacy_key='hs-math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','-1/2',true,2 from public.questions where legacy_key='hs-math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','√3/2',false,3 from public.questions where legacy_key='hs-math-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-12',s.id,'multiple_choice',3,'{"text":"1から10までの整数から1つ選ぶとき、3の倍数である確率はどれ？","unit":"高校数学・場合の数と確率"}'::jsonb,'{"choice_key":"a","value":"3/10"}'::jsonb,'3の倍数は3,6,9の3個なので 3/10 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/3',false,0 from public.questions where legacy_key='hs-math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2/5',false,1 from public.questions where legacy_key='hs-math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','7/10',false,2 from public.questions where legacy_key='hs-math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3/10',true,3 from public.questions where legacy_key='hs-math-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-13',s.id,'multiple_choice',3,'{"text":"あるデータの分散が9のとき、標準偏差はどれ？","unit":"高校数学・データの分析"}'::jsonb,'{"choice_key":"a","value":"3"}'::jsonb,'標準偏差は分散の正の平方根なので √9=3 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3',true,0 from public.questions where legacy_key='hs-math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','81',false,1 from public.questions where legacy_key='hs-math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','4.5',false,2 from public.questions where legacy_key='hs-math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','9',false,3 from public.questions where legacy_key='hs-math-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-14',s.id,'multiple_choice',3,'{"text":"初項2、公差3の等差数列の第10項はどれ？","unit":"高校数学・数列"}'::jsonb,'{"choice_key":"a","value":"29"}'::jsonb,'2+(10-1)×3=29 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','26',false,0 from public.questions where legacy_key='hs-math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','29',true,1 from public.questions where legacy_key='hs-math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','30',false,2 from public.questions where legacy_key='hs-math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','32',false,3 from public.questions where legacy_key='hs-math-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-15',s.id,'multiple_choice',3,'{"text":"2³×2⁴ の値はどれ？","unit":"高校数学・指数関数"}'::jsonb,'{"choice_key":"a","value":"128"}'::jsonb,'2³×2⁴=2⁷=128 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','64',false,0 from public.questions where legacy_key='hs-math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2¹²',false,1 from public.questions where legacy_key='hs-math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','128',true,2 from public.questions where legacy_key='hs-math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','14',false,3 from public.questions where legacy_key='hs-math-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-16',s.id,'multiple_choice',3,'{"text":"log₂32 の値はどれ？","unit":"高校数学・対数関数"}'::jsonb,'{"choice_key":"a","value":"5"}'::jsonb,'2⁵=32 なので log₂32=5 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','4',false,0 from public.questions where legacy_key='hs-math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','6',false,1 from public.questions where legacy_key='hs-math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','16',false,2 from public.questions where legacy_key='hs-math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','5',true,3 from public.questions where legacy_key='hs-math-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-17',s.id,'multiple_choice',5,'{"text":"x²-4x-5<0 の解はどれ？","unit":"高校数学・二次不等式"}'::jsonb,'{"choice_key":"a","value":"-1<x<5"}'::jsonb,'(x+1)(x-5)<0 より -1<x<5 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','-1<x<5',true,0 from public.questions where legacy_key='hs-math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','x<-1, 5<x',false,1 from public.questions where legacy_key='hs-math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','-5<x<1',false,2 from public.questions where legacy_key='hs-math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1<x<5',false,3 from public.questions where legacy_key='hs-math-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-18',s.id,'multiple_choice',5,'{"text":"θが鋭角で sinθ=3/5 のとき cosθ はどれ？","unit":"高校数学・三角比"}'::jsonb,'{"choice_key":"a","value":"4/5"}'::jsonb,'sin²θ+cos²θ=1 と cosθ>0 から cosθ=4/5 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3/4',false,0 from public.questions where legacy_key='hs-math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','4/5',true,1 from public.questions where legacy_key='hs-math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','5/4',false,2 from public.questions where legacy_key='hs-math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','-4/5',false,3 from public.questions where legacy_key='hs-math-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-19',s.id,'multiple_choice',5,'{"text":"大小2つのさいころを投げて、目の和が7になる確率はどれ？","unit":"高校数学・場合の数と確率"}'::jsonb,'{"choice_key":"a","value":"1/6"}'::jsonb,'和が7になる組合せは6通り、全36通りなので 6/36=1/6 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/12',false,0 from public.questions where legacy_key='hs-math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','5/36',false,1 from public.questions where legacy_key='hs-math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1/6',true,2 from public.questions where legacy_key='hs-math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','7/36',false,3 from public.questions where legacy_key='hs-math-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-20',s.id,'multiple_choice',5,'{"text":"5人が横一列に並ぶ並び方は何通り？","unit":"高校数学・場合の数と確率"}'::jsonb,'{"choice_key":"a","value":"120通り"}'::jsonb,'5!=5×4×3×2×1=120通りです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','25通り',false,0 from public.questions where legacy_key='hs-math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','60通り',false,1 from public.questions where legacy_key='hs-math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','3125通り',false,2 from public.questions where legacy_key='hs-math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','120通り',true,3 from public.questions where legacy_key='hs-math-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-21',s.id,'multiple_choice',5,'{"text":"1+2+4+8+16+32+64 の値はどれ？","unit":"高校数学・数列"}'::jsonb,'{"choice_key":"a","value":"127"}'::jsonb,'初項1、公比2、7項の等比数列の和は 2⁷-1=127 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','127',true,0 from public.questions where legacy_key='hs-math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','128',false,1 from public.questions where legacy_key='hs-math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','126',false,2 from public.questions where legacy_key='hs-math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','255',false,3 from public.questions where legacy_key='hs-math-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-22',s.id,'multiple_choice',5,'{"text":"三角形で A=30°、対辺 a=5 のとき外接円の半径 R はどれ？","unit":"高校数学・図形と計量"}'::jsonb,'{"choice_key":"a","value":"5"}'::jsonb,'正弦定理 a=2RsinA より 5=2R×(1/2)、R=5 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','2.5',false,0 from public.questions where legacy_key='hs-math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','5',true,1 from public.questions where legacy_key='hs-math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','10',false,2 from public.questions where legacy_key='hs-math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','5√3',false,3 from public.questions where legacy_key='hs-math-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-23',s.id,'multiple_choice',5,'{"text":"3⁴ を5で割った余りはどれ？","unit":"高校数学・整数の性質"}'::jsonb,'{"choice_key":"a","value":"1"}'::jsonb,'3⁴=81=5×16+1 なので余りは1です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','2',false,0 from public.questions where legacy_key='hs-math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','3',false,1 from public.questions where legacy_key='hs-math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1',true,2 from public.questions where legacy_key='hs-math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','4',false,3 from public.questions where legacy_key='hs-math-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-math-24',s.id,'multiple_choice',5,'{"text":"f(x)=2x-1 のとき f(f(3)) はどれ？","unit":"高校数学・関数"}'::jsonb,'{"choice_key":"a","value":"9"}'::jsonb,'f(3)=5、f(5)=9 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_math' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5',false,0 from public.questions where legacy_key='hs-math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','11',false,1 from public.questions where legacy_key='hs-math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','7',false,2 from public.questions where legacy_key='hs-math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','9',true,3 from public.questions where legacy_key='hs-math-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-01',s.id,'multiple_choice',1,'{"text":"The girl ___ is singing is my sister. 空所に入るのはどれ？","unit":"高校英語・関係詞"}'::jsonb,'{"choice_key":"a","value":"who"}'::jsonb,'先行詞が人で主格なので who を使います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','who',true,0 from public.questions where legacy_key='hs-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','which',false,1 from public.questions where legacy_key='hs-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','whom',false,2 from public.questions where legacy_key='hs-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','whose',false,3 from public.questions where legacy_key='hs-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-02',s.id,'multiple_choice',1,'{"text":"This book was ___ by a famous writer.","unit":"高校英語・受動態"}'::jsonb,'{"choice_key":"a","value":"written"}'::jsonb,'受動態は be動詞＋過去分詞 written です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','wrote',false,0 from public.questions where legacy_key='hs-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','written',true,1 from public.questions where legacy_key='hs-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','write',false,2 from public.questions where legacy_key='hs-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','writing',false,3 from public.questions where legacy_key='hs-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-03',s.id,'multiple_choice',1,'{"text":"He is taller ___ his brother.","unit":"高校英語・比較"}'::jsonb,'{"choice_key":"a","value":"than"}'::jsonb,'比較級 taller の後ろは than です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','then',false,0 from public.questions where legacy_key='hs-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','to',false,1 from public.questions where legacy_key='hs-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','than',true,2 from public.questions where legacy_key='hs-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','as',false,3 from public.questions where legacy_key='hs-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-04',s.id,'multiple_choice',1,'{"text":"I want ___ abroad someday.","unit":"高校英語・不定詞"}'::jsonb,'{"choice_key":"a","value":"to study"}'::jsonb,'want to do で「〜したい」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','studying to',false,0 from public.questions where legacy_key='hs-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','study to',false,1 from public.questions where legacy_key='hs-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','to studying',false,2 from public.questions where legacy_key='hs-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','to study',true,3 from public.questions where legacy_key='hs-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-05',s.id,'multiple_choice',1,'{"text":"I ___ here since 2020.","unit":"高校英語・時制"}'::jsonb,'{"choice_key":"a","value":"have lived"}'::jsonb,'since 2020 と続く状態は現在完了 have lived です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','have lived',true,0 from public.questions where legacy_key='hs-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','live yesterday',false,1 from public.questions where legacy_key='hs-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','am live',false,2 from public.questions where legacy_key='hs-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','lives',false,3 from public.questions where legacy_key='hs-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-06',s.id,'multiple_choice',1,'{"text":"You ___ wear a seat belt in a car.","unit":"高校英語・助動詞"}'::jsonb,'{"choice_key":"a","value":"must"}'::jsonb,'義務を表す助動詞 must の後ろは原形です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','must to',false,0 from public.questions where legacy_key='hs-eng-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','must',true,1 from public.questions where legacy_key='hs-eng-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','are must',false,2 from public.questions where legacy_key='hs-eng-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','musts',false,3 from public.questions where legacy_key='hs-eng-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-07',s.id,'multiple_choice',1,'{"text":"increase の反対の意味はどれ？","unit":"高校英語・語彙"}'::jsonb,'{"choice_key":"a","value":"decrease"}'::jsonb,'increase（増える）の反対は decrease（減る）です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','improve',false,0 from public.questions where legacy_key='hs-eng-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','include',false,1 from public.questions where legacy_key='hs-eng-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','decrease',true,2 from public.questions where legacy_key='hs-eng-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','invite',false,3 from public.questions where legacy_key='hs-eng-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-08',s.id,'multiple_choice',1,'{"text":"___ it was raining, we went out.","unit":"高校英語・接続詞"}'::jsonb,'{"choice_key":"a","value":"Although"}'::jsonb,'Although＋文で「〜だけれども」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','Because of',false,0 from public.questions where legacy_key='hs-eng-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','Despite of',false,1 from public.questions where legacy_key='hs-eng-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Unless of',false,2 from public.questions where legacy_key='hs-eng-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Although',true,3 from public.questions where legacy_key='hs-eng-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-09',s.id,'multiple_choice',3,'{"text":"The house ___ roof is red is mine.","unit":"高校英語・関係詞"}'::jsonb,'{"choice_key":"a","value":"whose"}'::jsonb,'所有を表す関係詞は whose です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','whose',true,0 from public.questions where legacy_key='hs-eng-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','who',false,1 from public.questions where legacy_key='hs-eng-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','which of',false,2 from public.questions where legacy_key='hs-eng-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','what',false,3 from public.questions where legacy_key='hs-eng-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-10',s.id,'multiple_choice',3,'{"text":"If I ___ you, I would apologize.","unit":"高校英語・仮定法"}'::jsonb,'{"choice_key":"a","value":"were"}'::jsonb,'現在の事実に反する仮定法過去では were を使います。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','am',false,0 from public.questions where legacy_key='hs-eng-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','were',true,1 from public.questions where legacy_key='hs-eng-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','will be',false,2 from public.questions where legacy_key='hs-eng-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','have been',false,3 from public.questions where legacy_key='hs-eng-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-11',s.id,'multiple_choice',3,'{"text":"I enjoy ___ tennis on Sundays.","unit":"高校英語・動名詞"}'::jsonb,'{"choice_key":"a","value":"playing"}'::jsonb,'enjoy の目的語は動名詞 playing です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','to play to',false,0 from public.questions where legacy_key='hs-eng-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','play to',false,1 from public.questions where legacy_key='hs-eng-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','playing',true,2 from public.questions where legacy_key='hs-eng-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','played to',false,3 from public.questions where legacy_key='hs-eng-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-12',s.id,'multiple_choice',3,'{"text":"The man ___ over there is our teacher.","unit":"高校英語・分詞"}'::jsonb,'{"choice_key":"a","value":"standing"}'::jsonb,'現在分詞 standing が man を後ろから修飾します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','stands to',false,0 from public.questions where legacy_key='hs-eng-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','stood to',false,1 from public.questions where legacy_key='hs-eng-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','stand to',false,2 from public.questions where legacy_key='hs-eng-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','standing',true,3 from public.questions where legacy_key='hs-eng-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-13',s.id,'multiple_choice',3,'{"text":"She is not as tall ___ her sister.","unit":"高校英語・比較"}'::jsonb,'{"choice_key":"a","value":"as"}'::jsonb,'not as ... as で「〜ほど…ない」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','as',true,0 from public.questions where legacy_key='hs-eng-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','than',false,1 from public.questions where legacy_key='hs-eng-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','to',false,2 from public.questions where legacy_key='hs-eng-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','from',false,3 from public.questions where legacy_key='hs-eng-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-14',s.id,'multiple_choice',3,'{"text":"He said, \"I am busy.\" の間接話法はどれ？","unit":"高校英語・話法"}'::jsonb,'{"choice_key":"a","value":"He said that he was busy."}'::jsonb,'伝達動詞が過去なので am は was に、I は he になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','He said that he is busy yesterday.',false,0 from public.questions where legacy_key='hs-eng-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','He said that he was busy.',true,1 from public.questions where legacy_key='hs-eng-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','He said that I am busy.',false,2 from public.questions where legacy_key='hs-eng-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','He said that he will busy.',false,3 from public.questions where legacy_key='hs-eng-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-15',s.id,'multiple_choice',3,'{"text":"inevitable の意味に最も近いのはどれ？","unit":"高校英語・語彙"}'::jsonb,'{"choice_key":"a","value":"unavoidable"}'::jsonb,'inevitable は「避けられない」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','invisible',false,0 from public.questions where legacy_key='hs-eng-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','unnecessary',false,1 from public.questions where legacy_key='hs-eng-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','unavoidable',true,2 from public.questions where legacy_key='hs-eng-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','impossible to see',false,3 from public.questions where legacy_key='hs-eng-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-16',s.id,'multiple_choice',3,'{"text":"I am interested ___ history.","unit":"高校英語・前置詞"}'::jsonb,'{"choice_key":"a","value":"in"}'::jsonb,'be interested in 〜で「〜に興味がある」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','at',false,0 from public.questions where legacy_key='hs-eng-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','on',false,1 from public.questions where legacy_key='hs-eng-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','for',false,2 from public.questions where legacy_key='hs-eng-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','in',true,3 from public.questions where legacy_key='hs-eng-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-17',s.id,'multiple_choice',5,'{"text":"If I had known that, I ___ you.","unit":"高校英語・仮定法"}'::jsonb,'{"choice_key":"a","value":"would have helped"}'::jsonb,'過去の事実に反する仮定法過去完了です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','would have helped',true,0 from public.questions where legacy_key='hs-eng-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','will help yesterday',false,1 from public.questions where legacy_key='hs-eng-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','would helps',false,2 from public.questions where legacy_key='hs-eng-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','helped to',false,3 from public.questions where legacy_key='hs-eng-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-18',s.id,'multiple_choice',5,'{"text":"___ he said is true.","unit":"高校英語・関係詞"}'::jsonb,'{"choice_key":"a","value":"What"}'::jsonb,'What は「〜すること・もの」という名詞節を作ります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','That of',false,0 from public.questions where legacy_key='hs-eng-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','What',true,1 from public.questions where legacy_key='hs-eng-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Which thing',false,2 from public.questions where legacy_key='hs-eng-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Whose',false,3 from public.questions where legacy_key='hs-eng-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-19',s.id,'multiple_choice',5,'{"text":"Never ___ such a beautiful view.","unit":"高校英語・倒置"}'::jsonb,'{"choice_key":"a","value":"have I seen"}'::jsonb,'否定語 Never が文頭に来ると助動詞が主語の前に出ます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','I have seen never',false,0 from public.questions where legacy_key='hs-eng-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','seen I have',false,1 from public.questions where legacy_key='hs-eng-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','have I seen',true,2 from public.questions where legacy_key='hs-eng-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','I seen have',false,3 from public.questions where legacy_key='hs-eng-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-20',s.id,'multiple_choice',5,'{"text":"I had my hair ___ yesterday.","unit":"高校英語・使役"}'::jsonb,'{"choice_key":"a","value":"cut"}'::jsonb,'have＋目的語＋過去分詞で「〜してもらう」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','cutting to',false,0 from public.questions where legacy_key='hs-eng-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','to cut me',false,1 from public.questions where legacy_key='hs-eng-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','cuts',false,2 from public.questions where legacy_key='hs-eng-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','cut',true,3 from public.questions where legacy_key='hs-eng-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-21',s.id,'multiple_choice',5,'{"text":"It was yesterday ___ I met her.","unit":"高校英語・強調構文"}'::jsonb,'{"choice_key":"a","value":"that"}'::jsonb,'It is ... that ... の強調構文です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','that',true,0 from public.questions where legacy_key='hs-eng-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','what',false,1 from public.questions where legacy_key='hs-eng-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','which of',false,2 from public.questions where legacy_key='hs-eng-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','whose',false,3 from public.questions where legacy_key='hs-eng-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-22',s.id,'multiple_choice',5,'{"text":"ambiguous の意味に最も近いのはどれ？","unit":"高校英語・語彙"}'::jsonb,'{"choice_key":"a","value":"having more than one possible meaning"}'::jsonb,'ambiguous は「意味が複数にとれる、あいまいな」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','very clear',false,0 from public.questions where legacy_key='hs-eng-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','having more than one possible meaning',true,1 from public.questions where legacy_key='hs-eng-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','extremely loud',false,2 from public.questions where legacy_key='hs-eng-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','completely empty',false,3 from public.questions where legacy_key='hs-eng-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-23',s.id,'multiple_choice',5,'{"text":"Unless you hurry, you will miss the train. と同じ意味はどれ？","unit":"高校英語・接続詞"}'::jsonb,'{"choice_key":"a","value":"If you do not hurry, you will miss the train."}'::jsonb,'unless は if ... not と同じ意味です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','If you hurry, you will miss the train.',false,0 from public.questions where legacy_key='hs-eng-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','Because you hurry, you will miss the train.',false,1 from public.questions where legacy_key='hs-eng-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','If you do not hurry, you will miss the train.',true,2 from public.questions where legacy_key='hs-eng-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Although you hurry, you will miss the train.',false,3 from public.questions where legacy_key='hs-eng-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-eng-24',s.id,'multiple_choice',5,'{"text":"The number of students ___ increasing.","unit":"高校英語・主語と動詞の一致"}'::jsonb,'{"choice_key":"a","value":"is"}'::jsonb,'The number of 〜は単数扱いで is です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_english' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','are',false,0 from public.questions where legacy_key='hs-eng-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','were yesterday',false,1 from public.questions where legacy_key='hs-eng-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','be',false,2 from public.questions where legacy_key='hs-eng-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','is',true,3 from public.questions where legacy_key='hs-eng-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-01',s.id,'multiple_choice',1,'{"text":"100mを20秒で進む速さはどれ？","unit":"高校理科・物理"}'::jsonb,'{"choice_key":"a","value":"5m/s"}'::jsonb,'速さ=距離÷時間=100÷20=5m/s です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','5m/s',true,0 from public.questions where legacy_key='hs-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2m/s',false,1 from public.questions where legacy_key='hs-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','20m/s',false,2 from public.questions where legacy_key='hs-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','2000m/s',false,3 from public.questions where legacy_key='hs-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-02',s.id,'multiple_choice',1,'{"text":"力の単位はどれ？","unit":"高校理科・物理"}'::jsonb,'{"choice_key":"a","value":"N（ニュートン）"}'::jsonb,'力のSI単位はニュートンです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','J（ジュール）',false,0 from public.questions where legacy_key='hs-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','N（ニュートン）',true,1 from public.questions where legacy_key='hs-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','W（ワット）',false,2 from public.questions where legacy_key='hs-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Pa（パスカル）',false,3 from public.questions where legacy_key='hs-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-03',s.id,'multiple_choice',3,'{"text":"初速度0、加速度2m/s²で3秒後の速さはどれ？","unit":"高校理科・物理"}'::jsonb,'{"choice_key":"a","value":"6m/s"}'::jsonb,'v=at=2×3=6m/s です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1.5m/s',false,0 from public.questions where legacy_key='hs-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','5m/s',false,1 from public.questions where legacy_key='hs-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','6m/s',true,2 from public.questions where legacy_key='hs-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','9m/s',false,3 from public.questions where legacy_key='hs-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-04',s.id,'multiple_choice',3,'{"text":"10Nの力で物体を力の向きに3m動かした仕事はどれ？","unit":"高校理科・物理"}'::jsonb,'{"choice_key":"a","value":"30J"}'::jsonb,'仕事=力×距離=10×3=30J です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','3J',false,0 from public.questions where legacy_key='hs-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','13J',false,1 from public.questions where legacy_key='hs-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','7J',false,2 from public.questions where legacy_key='hs-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','30J',true,3 from public.questions where legacy_key='hs-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-05',s.id,'multiple_choice',5,'{"text":"重力加速度を10m/s²として、静止から自由落下した物体が2秒間に落ちる距離はどれ？","unit":"高校理科・物理"}'::jsonb,'{"choice_key":"a","value":"20m"}'::jsonb,'(1/2)gt²=(1/2)×10×4=20m です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','20m',true,0 from public.questions where legacy_key='hs-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','10m',false,1 from public.questions where legacy_key='hs-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','40m',false,2 from public.questions where legacy_key='hs-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','5m',false,3 from public.questions where legacy_key='hs-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-06',s.id,'multiple_choice',5,'{"text":"振動数5Hz、波長2mの波の速さはどれ？","unit":"高校理科・物理"}'::jsonb,'{"choice_key":"a","value":"10m/s"}'::jsonb,'波の速さ=振動数×波長=5×2=10m/s です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','2.5m/s',false,0 from public.questions where legacy_key='hs-sci-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','10m/s',true,1 from public.questions where legacy_key='hs-sci-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','7m/s',false,2 from public.questions where legacy_key='hs-sci-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','25m/s',false,3 from public.questions where legacy_key='hs-sci-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-07',s.id,'multiple_choice',1,'{"text":"水の化学式はどれ？","unit":"高校理科・化学"}'::jsonb,'{"choice_key":"a","value":"H₂O"}'::jsonb,'水は水素原子2個と酸素原子1個からなります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','CO₂',false,0 from public.questions where legacy_key='hs-sci-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','O₂',false,1 from public.questions where legacy_key='hs-sci-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','H₂O',true,2 from public.questions where legacy_key='hs-sci-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','NaCl',false,3 from public.questions where legacy_key='hs-sci-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-08',s.id,'multiple_choice',1,'{"text":"元素記号 Na が表す元素はどれ？","unit":"高校理科・化学"}'::jsonb,'{"choice_key":"a","value":"ナトリウム"}'::jsonb,'Na はナトリウムです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','窒素',false,0 from public.questions where legacy_key='hs-sci-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ニッケル',false,1 from public.questions where legacy_key='hs-sci-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ネオン',false,2 from public.questions where legacy_key='hs-sci-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ナトリウム',true,3 from public.questions where legacy_key='hs-sci-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-09',s.id,'multiple_choice',3,'{"text":"水18gはおよそ何molか（水のモル質量18g/mol）？","unit":"高校理科・化学"}'::jsonb,'{"choice_key":"a","value":"1mol"}'::jsonb,'18g÷18g/mol=1mol です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1mol',true,0 from public.questions where legacy_key='hs-sci-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','0.5mol',false,1 from public.questions where legacy_key='hs-sci-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','2mol',false,2 from public.questions where legacy_key='hs-sci-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','18mol',false,3 from public.questions where legacy_key='hs-sci-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-10',s.id,'multiple_choice',3,'{"text":"塩酸と水酸化ナトリウム水溶液の中和でできる塩はどれ？","unit":"高校理科・化学"}'::jsonb,'{"choice_key":"a","value":"塩化ナトリウム"}'::jsonb,'HCl+NaOH→NaCl+H₂O です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','硫酸ナトリウム',false,0 from public.questions where legacy_key='hs-sci-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','塩化ナトリウム',true,1 from public.questions where legacy_key='hs-sci-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','炭酸ナトリウム',false,2 from public.questions where legacy_key='hs-sci-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','硝酸ナトリウム',false,3 from public.questions where legacy_key='hs-sci-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-11',s.id,'multiple_choice',5,'{"text":"0.50mol/Lの溶液2.0Lに含まれる溶質は何molか？","unit":"高校理科・化学"}'::jsonb,'{"choice_key":"a","value":"1.0mol"}'::jsonb,'0.50×2.0=1.0mol です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','0.25mol',false,0 from public.questions where legacy_key='hs-sci-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','2.5mol',false,1 from public.questions where legacy_key='hs-sci-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1.0mol',true,2 from public.questions where legacy_key='hs-sci-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','4.0mol',false,3 from public.questions where legacy_key='hs-sci-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-12',s.id,'multiple_choice',5,'{"text":"CO₂中の炭素の酸化数はどれ？","unit":"高校理科・化学"}'::jsonb,'{"choice_key":"a","value":"+4"}'::jsonb,'酸素を-2とすると x+2×(-2)=0 より x=+4 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','+2',false,0 from public.questions where legacy_key='hs-sci-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','-4',false,1 from public.questions where legacy_key='hs-sci-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','0',false,2 from public.questions where legacy_key='hs-sci-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','+4',true,3 from public.questions where legacy_key='hs-sci-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-13',s.id,'multiple_choice',1,'{"text":"光合成が行われる細胞小器官はどれ？","unit":"高校理科・生物"}'::jsonb,'{"choice_key":"a","value":"葉緑体"}'::jsonb,'光合成は葉緑体で行われます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','葉緑体',true,0 from public.questions where legacy_key='hs-sci-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ミトコンドリア',false,1 from public.questions where legacy_key='hs-sci-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','核',false,2 from public.questions where legacy_key='hs-sci-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','液胞',false,3 from public.questions where legacy_key='hs-sci-13'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-14',s.id,'multiple_choice',1,'{"text":"DNAでアデニン（A）と対になる塩基はどれ？","unit":"高校理科・生物"}'::jsonb,'{"choice_key":"a","value":"チミン（T）"}'::jsonb,'DNAではA-T、G-Cが対になります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','グアニン（G）',false,0 from public.questions where legacy_key='hs-sci-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','チミン（T）',true,1 from public.questions where legacy_key='hs-sci-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','シトシン（C）',false,2 from public.questions where legacy_key='hs-sci-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ウラシル（U）',false,3 from public.questions where legacy_key='hs-sci-14'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-15',s.id,'multiple_choice',3,'{"text":"呼吸でATPを多く作る細胞小器官はどれ？","unit":"高校理科・生物"}'::jsonb,'{"choice_key":"a","value":"ミトコンドリア"}'::jsonb,'ミトコンドリアは呼吸によるATP合成の場です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','葉緑体',false,0 from public.questions where legacy_key='hs-sci-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','リボソーム',false,1 from public.questions where legacy_key='hs-sci-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ミトコンドリア',true,2 from public.questions where legacy_key='hs-sci-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ゴルジ体',false,3 from public.questions where legacy_key='hs-sci-15'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-16',s.id,'multiple_choice',3,'{"text":"減数分裂で染色体数はどうなる？","unit":"高校理科・生物"}'::jsonb,'{"choice_key":"a","value":"半分になる"}'::jsonb,'配偶子形成の減数分裂で染色体数は半減します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','2倍になる',false,0 from public.questions where legacy_key='hs-sci-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','変わらない',false,1 from public.questions where legacy_key='hs-sci-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','4倍になる',false,2 from public.questions where legacy_key='hs-sci-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','半分になる',true,3 from public.questions where legacy_key='hs-sci-16'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-17',s.id,'multiple_choice',5,'{"text":"遺伝子型Aa同士を交配したとき、aaが生まれる確率はどれ？","unit":"高校理科・生物"}'::jsonb,'{"choice_key":"a","value":"1/4"}'::jsonb,'子の遺伝子型はAA:Aa:aa=1:2:1です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/4',true,0 from public.questions where legacy_key='hs-sci-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/2',false,1 from public.questions where legacy_key='hs-sci-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','3/4',false,2 from public.questions where legacy_key='hs-sci-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1/16',false,3 from public.questions where legacy_key='hs-sci-17'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-18',s.id,'multiple_choice',5,'{"text":"酵素を高温にすると働きが失われる主な理由はどれ？","unit":"高校理科・生物"}'::jsonb,'{"choice_key":"a","value":"タンパク質の立体構造が壊れるため"}'::jsonb,'高温で酵素タンパク質が変性し、活性部位の形が失われます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','酵素がすべて蒸発するため',false,0 from public.questions where legacy_key='hs-sci-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','タンパク質の立体構造が壊れるため',true,1 from public.questions where legacy_key='hs-sci-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','基質が必ず凍るため',false,2 from public.questions where legacy_key='hs-sci-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','DNAが増えるため',false,3 from public.questions where legacy_key='hs-sci-18'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-19',s.id,'multiple_choice',1,'{"text":"昼と夜ができる主な原因はどれ？","unit":"高校理科・地学"}'::jsonb,'{"choice_key":"a","value":"地球の自転"}'::jsonb,'地球が自転することで昼夜が入れ替わります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','地球の公転',false,0 from public.questions where legacy_key='hs-sci-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','月の自転',false,1 from public.questions where legacy_key='hs-sci-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','地球の自転',true,2 from public.questions where legacy_key='hs-sci-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','太陽の自転',false,3 from public.questions where legacy_key='hs-sci-19'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-20',s.id,'multiple_choice',1,'{"text":"地震が発生した地下の場所を何という？","unit":"高校理科・地学"}'::jsonb,'{"choice_key":"a","value":"震源"}'::jsonb,'地下の発生場所が震源、その真上が震央です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','震央',false,0 from public.questions where legacy_key='hs-sci-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','震度',false,1 from public.questions where legacy_key='hs-sci-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','マグニチュード',false,2 from public.questions where legacy_key='hs-sci-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','震源',true,3 from public.questions where legacy_key='hs-sci-20'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-21',s.id,'multiple_choice',3,'{"text":"海洋プレートが大陸プレートの下に沈み込む場所にできやすい地形はどれ？","unit":"高校理科・地学"}'::jsonb,'{"choice_key":"a","value":"海溝"}'::jsonb,'沈み込み帯では深い海溝ができます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','海溝',true,0 from public.questions where legacy_key='hs-sci-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','中央海嶺',false,1 from public.questions where legacy_key='hs-sci-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','砂丘',false,2 from public.questions where legacy_key='hs-sci-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','カルデラ',false,3 from public.questions where legacy_key='hs-sci-21'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-22',s.id,'multiple_choice',3,'{"text":"日本付近で夏に吹く季節風の向きとして代表的なのはどれ？","unit":"高校理科・地学"}'::jsonb,'{"choice_key":"a","value":"南東の風"}'::jsonb,'夏は太平洋高気圧から南東の湿った風が吹きます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','北西の風',false,0 from public.questions where legacy_key='hs-sci-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','南東の風',true,1 from public.questions where legacy_key='hs-sci-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','北東の風',false,2 from public.questions where legacy_key='hs-sci-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','南西の風',false,3 from public.questions where legacy_key='hs-sci-22'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-23',s.id,'multiple_choice',5,'{"text":"地震波について正しいのはどれ？","unit":"高校理科・地学"}'::jsonb,'{"choice_key":"a","value":"P波はS波より速く伝わる"}'::jsonb,'P波が先に届いて初期微動、S波が主要動を起こします。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','S波はP波より速く伝わる',false,0 from public.questions where legacy_key='hs-sci-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','P波は液体中を伝わらない',false,1 from public.questions where legacy_key='hs-sci-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','P波はS波より速く伝わる',true,2 from public.questions where legacy_key='hs-sci-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','S波だけが初期微動を起こす',false,3 from public.questions where legacy_key='hs-sci-23'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-sci-24',s.id,'multiple_choice',5,'{"text":"星の色と表面温度の関係で正しいのはどれ？","unit":"高校理科・地学"}'::jsonb,'{"choice_key":"a","value":"青い星ほど表面温度が高い"}'::jsonb,'表面温度が高い星ほど青く見えます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='high_science' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','赤い星ほど表面温度が高い',false,0 from public.questions where legacy_key='hs-sci-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','色と温度は無関係',false,1 from public.questions where legacy_key='hs-sci-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','白い星が最も低温である',false,2 from public.questions where legacy_key='hs-sci-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','青い星ほど表面温度が高い',true,3 from public.questions where legacy_key='hs-sci-24'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-01',s.id,'multiple_choice',1,'{"text":"世界で最も大きい海洋はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"太平洋"}'::jsonb,'太平洋は地球の表面の約3分の1を占める最大の海洋です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','太平洋',true,0 from public.questions where legacy_key='hs-geo-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','大西洋',false,1 from public.questions where legacy_key='hs-geo-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','インド洋',false,2 from public.questions where legacy_key='hs-geo-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','北極海',false,3 from public.questions where legacy_key='hs-geo-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-02',s.id,'multiple_choice',1,'{"text":"赤道の緯度はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"0度"}'::jsonb,'赤道は緯度0度です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','23.4度',false,0 from public.questions where legacy_key='hs-geo-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','0度',true,1 from public.questions where legacy_key='hs-geo-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','45度',false,2 from public.questions where legacy_key='hs-geo-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','90度',false,3 from public.questions where legacy_key='hs-geo-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-03',s.id,'multiple_choice',1,'{"text":"サハラ砂漠がある大陸はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"アフリカ大陸"}'::jsonb,'サハラ砂漠はアフリカ北部に広がります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','南アメリカ大陸',false,0 from public.questions where legacy_key='hs-geo-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','オーストラリア大陸',false,1 from public.questions where legacy_key='hs-geo-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','アフリカ大陸',true,2 from public.questions where legacy_key='hs-geo-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ユーラシア大陸',false,3 from public.questions where legacy_key='hs-geo-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-04',s.id,'multiple_choice',1,'{"text":"日本で最も長い川はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"信濃川"}'::jsonb,'信濃川は長さ約367kmで日本最長です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','利根川',false,0 from public.questions where legacy_key='hs-geo-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','石狩川',false,1 from public.questions where legacy_key='hs-geo-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','天竜川',false,2 from public.questions where legacy_key='hs-geo-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','信濃川',true,3 from public.questions where legacy_key='hs-geo-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-05',s.id,'multiple_choice',3,'{"text":"季節によって向きが変わる風を何という？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"モンスーン（季節風）"}'::jsonb,'モンスーンは季節で向きが逆転する風です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','モンスーン（季節風）',true,0 from public.questions where legacy_key='hs-geo-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','偏西風',false,1 from public.questions where legacy_key='hs-geo-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','貿易風',false,2 from public.questions where legacy_key='hs-geo-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','フェーン',false,3 from public.questions where legacy_key='hs-geo-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-06',s.id,'multiple_choice',3,'{"text":"EU（欧州連合）の本部機関が多く置かれる都市はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"ブリュッセル"}'::jsonb,'欧州委員会などはベルギーのブリュッセルにあります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','パリ',false,0 from public.questions where legacy_key='hs-geo-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','ブリュッセル',true,1 from public.questions where legacy_key='hs-geo-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ベルリン',false,2 from public.questions where legacy_key='hs-geo-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ローマ',false,3 from public.questions where legacy_key='hs-geo-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-07',s.id,'multiple_choice',3,'{"text":"経度15度で生じる時差はおよそどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"1時間"}'::jsonb,'地球は24時間で360度回るため15度で1時間です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','15分',false,0 from public.questions where legacy_key='hs-geo-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','30分',false,1 from public.questions where legacy_key='hs-geo-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1時間',true,2 from public.questions where legacy_key='hs-geo-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','2時間',false,3 from public.questions where legacy_key='hs-geo-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-08',s.id,'multiple_choice',3,'{"text":"砂漠気候の特徴として正しいのはどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"降水量が非常に少ない"}'::jsonb,'砂漠気候は降水量が少なく乾燥しています。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','一年中雨が多い',false,0 from public.questions where legacy_key='hs-geo-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','冬だけ雪が多い',false,1 from public.questions where legacy_key='hs-geo-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','湿度が常に高い',false,2 from public.questions where legacy_key='hs-geo-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','降水量が非常に少ない',true,3 from public.questions where legacy_key='hs-geo-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-09',s.id,'multiple_choice',5,'{"text":"地中海性気候の特徴はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"夏に乾燥し、冬に雨が多い"}'::jsonb,'地中海性気候は夏乾燥・冬湿潤です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','夏に乾燥し、冬に雨が多い',true,0 from public.questions where legacy_key='hs-geo-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','夏に雨が多く、冬に乾燥する',false,1 from public.questions where legacy_key='hs-geo-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','一年中高温多雨である',false,2 from public.questions where legacy_key='hs-geo-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','一年中低温で乾燥する',false,3 from public.questions where legacy_key='hs-geo-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-10',s.id,'multiple_choice',5,'{"text":"アンデス山脈が形成された主な要因はどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"海洋プレートの沈み込み"}'::jsonb,'ナスカプレートの沈み込みでアンデス山脈が隆起しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','大陸同士の衝突のみ',false,0 from public.questions where legacy_key='hs-geo-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','海洋プレートの沈み込み',true,1 from public.questions where legacy_key='hs-geo-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','氷河の侵食のみ',false,2 from public.questions where legacy_key='hs-geo-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','火山灰の堆積のみ',false,3 from public.questions where legacy_key='hs-geo-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-11',s.id,'multiple_choice',5,'{"text":"人口ピラミッドで底辺が狭く上部が広い形が示すのはどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"少子高齢化が進んでいる"}'::jsonb,'若年層が少なく高齢層の割合が高い形です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','出生数が非常に多い',false,0 from public.questions where legacy_key='hs-geo-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','若年層だけが多い',false,1 from public.questions where legacy_key='hs-geo-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','少子高齢化が進んでいる',true,2 from public.questions where legacy_key='hs-geo-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','人口が急増している',false,3 from public.questions where legacy_key='hs-geo-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-geo-12',s.id,'multiple_choice',5,'{"text":"再生可能エネルギーに含まれるのはどれ？","unit":"高校地理"}'::jsonb,'{"choice_key":"a","value":"太陽光"}'::jsonb,'太陽光は繰り返し利用できる再生可能エネルギーです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','石炭',false,0 from public.questions where legacy_key='hs-geo-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','石油',false,1 from public.questions where legacy_key='hs-geo-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','天然ガス',false,2 from public.questions where legacy_key='hs-geo-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','太陽光',true,3 from public.questions where legacy_key='hs-geo-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-01',s.id,'multiple_choice',1,'{"text":"明治維新が始まった年として一般的なのはどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"1868年"}'::jsonb,'1868年に明治政府が成立し、近代化が進みました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1868年',true,0 from public.questions where legacy_key='hs-hist-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1603年',false,1 from public.questions where legacy_key='hs-hist-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1945年',false,2 from public.questions where legacy_key='hs-hist-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1192年',false,3 from public.questions where legacy_key='hs-hist-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-02',s.id,'multiple_choice',1,'{"text":"第二次世界大戦が終わった年はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"1945年"}'::jsonb,'1945年にドイツと日本が降伏し終戦しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1918年',false,0 from public.questions where legacy_key='hs-hist-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1945年',true,1 from public.questions where legacy_key='hs-hist-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1939年',false,2 from public.questions where legacy_key='hs-hist-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1951年',false,3 from public.questions where legacy_key='hs-hist-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-03',s.id,'multiple_choice',1,'{"text":"日本最初の武家政権とされる幕府はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"鎌倉幕府"}'::jsonb,'源頼朝が開いた鎌倉幕府が最初の武家政権です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','室町幕府',false,0 from public.questions where legacy_key='hs-hist-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','江戸幕府',false,1 from public.questions where legacy_key='hs-hist-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','鎌倉幕府',true,2 from public.questions where legacy_key='hs-hist-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','平氏政権',false,3 from public.questions where legacy_key='hs-hist-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-04',s.id,'multiple_choice',1,'{"text":"古代エジプト文明が栄えた川の流域はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"ナイル川"}'::jsonb,'エジプト文明はナイル川流域で栄えました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','チグリス川',false,0 from public.questions where legacy_key='hs-hist-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','インダス川',false,1 from public.questions where legacy_key='hs-hist-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','黄河',false,2 from public.questions where legacy_key='hs-hist-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','ナイル川',true,3 from public.questions where legacy_key='hs-hist-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-05',s.id,'multiple_choice',3,'{"text":"産業革命が最初に起こった国はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"イギリス"}'::jsonb,'18世紀後半のイギリスで蒸気機関などが発達しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','イギリス',true,0 from public.questions where legacy_key='hs-hist-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','フランス',false,1 from public.questions where legacy_key='hs-hist-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ドイツ',false,2 from public.questions where legacy_key='hs-hist-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','アメリカ',false,3 from public.questions where legacy_key='hs-hist-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-06',s.id,'multiple_choice',3,'{"text":"フランス革命が始まった年はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"1789年"}'::jsonb,'1789年にバスティーユ牢獄襲撃などが起こりました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1688年',false,0 from public.questions where legacy_key='hs-hist-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1789年',true,1 from public.questions where legacy_key='hs-hist-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1848年',false,2 from public.questions where legacy_key='hs-hist-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1917年',false,3 from public.questions where legacy_key='hs-hist-06'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-07',s.id,'multiple_choice',3,'{"text":"江戸幕府が大名に江戸と領地を往復させた制度はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"参勤交代"}'::jsonb,'参勤交代は大名統制の制度でした。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','検地',false,0 from public.questions where legacy_key='hs-hist-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','刀狩',false,1 from public.questions where legacy_key='hs-hist-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','参勤交代',true,2 from public.questions where legacy_key='hs-hist-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','楽市楽座',false,3 from public.questions where legacy_key='hs-hist-07'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-08',s.id,'multiple_choice',3,'{"text":"冷戦で対立した二大陣営の中心国はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"アメリカとソ連"}'::jsonb,'資本主義のアメリカと社会主義のソ連が対立しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','イギリスとフランス',false,0 from public.questions where legacy_key='hs-hist-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','中国とインド',false,1 from public.questions where legacy_key='hs-hist-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ドイツとイタリア',false,2 from public.questions where legacy_key='hs-hist-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','アメリカとソ連',true,3 from public.questions where legacy_key='hs-hist-08'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-09',s.id,'multiple_choice',5,'{"text":"第一次世界大戦の講和条約はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"ヴェルサイユ条約"}'::jsonb,'1919年のヴェルサイユ条約でドイツとの講和が結ばれました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','ヴェルサイユ条約',true,0 from public.questions where legacy_key='hs-hist-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','サンフランシスコ平和条約',false,1 from public.questions where legacy_key='hs-hist-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','ポーツマス条約',false,2 from public.questions where legacy_key='hs-hist-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','下関条約',false,3 from public.questions where legacy_key='hs-hist-09'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-10',s.id,'multiple_choice',5,'{"text":"645年に始まった政治改革はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"大化の改新"}'::jsonb,'中大兄皇子らによる改革が大化の改新です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','大宝律令',false,0 from public.questions where legacy_key='hs-hist-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','大化の改新',true,1 from public.questions where legacy_key='hs-hist-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','承久の乱',false,2 from public.questions where legacy_key='hs-hist-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','建武の新政',false,3 from public.questions where legacy_key='hs-hist-10'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-11',s.id,'multiple_choice',5,'{"text":"1215年にイングランドで出された、王権を制限した文書はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"マグナ・カルタ"}'::jsonb,'マグナ・カルタは王の権力を法で制限しました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','権利章典',false,0 from public.questions where legacy_key='hs-hist-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','独立宣言',false,1 from public.questions where legacy_key='hs-hist-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','マグナ・カルタ',true,2 from public.questions where legacy_key='hs-hist-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','人権宣言',false,3 from public.questions where legacy_key='hs-hist-11'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'hs-hist-12',s.id,'multiple_choice',5,'{"text":"シルクロードの東の起点として知られる中国の都市はどれ？","unit":"高校歴史"}'::jsonb,'{"choice_key":"a","value":"長安（現在の西安）"}'::jsonb,'長安はシルクロードの東端として栄えました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='social' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','北京',false,0 from public.questions where legacy_key='hs-hist-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','南京',false,1 from public.questions where legacy_key='hs-hist-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','広州',false,2 from public.questions where legacy_key='hs-hist-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','長安（現在の西安）',true,3 from public.questions where legacy_key='hs-hist-12'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-jp-01',s.id,'multiple_choice',1,'{"text":"「抽象」の反対の意味に近い語はどれ？","unit":"大学受験基礎・現代文"}'::jsonb,'{"choice_key":"a","value":"具体"}'::jsonb,'抽象は性質を抜き出すこと、具体は実際に形があることです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','具体',true,0 from public.questions where legacy_key='exam-jp-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','普遍',false,1 from public.questions where legacy_key='exam-jp-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','客観',false,2 from public.questions where legacy_key='exam-jp-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','主観',false,3 from public.questions where legacy_key='exam-jp-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-jp-02',s.id,'multiple_choice',1,'{"text":"「したがって」が表す関係はどれ？","unit":"大学受験基礎・現代文"}'::jsonb,'{"choice_key":"a","value":"結論・帰結"}'::jsonb,'したがっては前の内容から結論を導きます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','逆接',false,0 from public.questions where legacy_key='exam-jp-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','結論・帰結',true,1 from public.questions where legacy_key='exam-jp-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','並列',false,2 from public.questions where legacy_key='exam-jp-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','例示',false,3 from public.questions where legacy_key='exam-jp-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-jp-03',s.id,'multiple_choice',3,'{"text":"古語の助動詞「けり」が主に表す意味はどれ？","unit":"大学受験基礎・古文"}'::jsonb,'{"choice_key":"a","value":"過去・詠嘆"}'::jsonb,'けりは過去や詠嘆を表します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','未来の推量',false,0 from public.questions where legacy_key='exam-jp-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','打消',false,1 from public.questions where legacy_key='exam-jp-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','過去・詠嘆',true,2 from public.questions where legacy_key='exam-jp-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','使役',false,3 from public.questions where legacy_key='exam-jp-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-jp-04',s.id,'multiple_choice',3,'{"text":"漢文の返り点「レ点」の働きはどれ？","unit":"大学受験基礎・漢文"}'::jsonb,'{"choice_key":"a","value":"直後の1字を先に読む"}'::jsonb,'レ点は下の字を先に読んでから上の字に戻ります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','文全体を逆に読む',false,0 from public.questions where legacy_key='exam-jp-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','読まない字を示す',false,1 from public.questions where legacy_key='exam-jp-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','主語を省略する',false,2 from public.questions where legacy_key='exam-jp-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','直後の1字を先に読む',true,3 from public.questions where legacy_key='exam-jp-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-jp-05',s.id,'multiple_choice',5,'{"text":"文章の要約として最も適切なのはどれ？","unit":"大学受験基礎・現代文"}'::jsonb,'{"choice_key":"a","value":"筆者の主張と根拠を短くまとめる"}'::jsonb,'要約では主張と根拠を中心に圧縮します。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','筆者の主張と根拠を短くまとめる',true,0 from public.questions where legacy_key='exam-jp-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','例をすべて写す',false,1 from public.questions where legacy_key='exam-jp-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','感想だけを書く',false,2 from public.questions where legacy_key='exam-jp-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','難しい語を増やす',false,3 from public.questions where legacy_key='exam-jp-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-math-01',s.id,'multiple_choice',1,'{"text":"x³ を x で微分したものはどれ？","unit":"大学受験基礎・微分"}'::jsonb,'{"choice_key":"a","value":"3x²"}'::jsonb,'(xⁿ)''=nxⁿ⁻¹ より 3x² です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','x²',false,0 from public.questions where legacy_key='exam-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','3x²',true,1 from public.questions where legacy_key='exam-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','3x',false,2 from public.questions where legacy_key='exam-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','x⁴/4',false,3 from public.questions where legacy_key='exam-math-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-math-02',s.id,'multiple_choice',1,'{"text":"∫₀¹ x dx の値はどれ？","unit":"大学受験基礎・積分"}'::jsonb,'{"choice_key":"a","value":"1/2"}'::jsonb,'[x²/2]₀¹=1/2 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1',false,0 from public.questions where legacy_key='exam-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1/3',false,1 from public.questions where legacy_key='exam-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1/2',true,2 from public.questions where legacy_key='exam-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','2',false,3 from public.questions where legacy_key='exam-math-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-math-03',s.id,'multiple_choice',3,'{"text":"ベクトル (1,2) と (3,4) の内積はどれ？","unit":"大学受験基礎・ベクトル"}'::jsonb,'{"choice_key":"a","value":"11"}'::jsonb,'1×3+2×4=11 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','7',false,0 from public.questions where legacy_key='exam-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','10',false,1 from public.questions where legacy_key='exam-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','14',false,2 from public.questions where legacy_key='exam-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','11',true,3 from public.questions where legacy_key='exam-math-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-math-04',s.id,'multiple_choice',5,'{"text":"袋に赤玉3個・白玉2個がある。1個取り出して赤玉だったとき、それを戻さずもう1個取り出して赤玉である確率はどれ？","unit":"大学受験基礎・確率"}'::jsonb,'{"choice_key":"a","value":"1/2"}'::jsonb,'残りは赤2個・白2個なので 2/4=1/2 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1/2',true,0 from public.questions where legacy_key='exam-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','3/5',false,1 from public.questions where legacy_key='exam-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','2/5',false,2 from public.questions where legacy_key='exam-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3/10',false,3 from public.questions where legacy_key='exam-math-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-math-05',s.id,'multiple_choice',5,'{"text":"log₂x=3 を満たす x はどれ？","unit":"大学受験基礎・対数"}'::jsonb,'{"choice_key":"a","value":"8"}'::jsonb,'x=2³=8 です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','6',false,0 from public.questions where legacy_key='exam-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','8',true,1 from public.questions where legacy_key='exam-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','9',false,2 from public.questions where legacy_key='exam-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','3',false,3 from public.questions where legacy_key='exam-math-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-eng-01',s.id,'multiple_choice',1,'{"text":"significant の意味に最も近いのはどれ？","unit":"大学受験基礎・語彙"}'::jsonb,'{"choice_key":"a","value":"important"}'::jsonb,'significant は「重要な、意味のある」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','silent',false,0 from public.questions where legacy_key='exam-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','similar',false,1 from public.questions where legacy_key='exam-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','important',true,2 from public.questions where legacy_key='exam-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','simple',false,3 from public.questions where legacy_key='exam-eng-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-eng-02',s.id,'multiple_choice',3,'{"text":"___ the rain, the game continued.","unit":"大学受験基礎・文法"}'::jsonb,'{"choice_key":"a","value":"Despite"}'::jsonb,'Despite＋名詞で「〜にもかかわらず」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','Although of',false,0 from public.questions where legacy_key='exam-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','Because',false,1 from public.questions where legacy_key='exam-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','Unless',false,2 from public.questions where legacy_key='exam-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','Despite',true,3 from public.questions where legacy_key='exam-eng-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-eng-03',s.id,'multiple_choice',3,'{"text":"\"The library opens at nine, so students who arrive earlier must wait outside.\" から分かるのはどれ？","unit":"大学受験基礎・読解"}'::jsonb,'{"choice_key":"a","value":"9時前に着いた生徒は外で待つ"}'::jsonb,'earlier than nine の生徒は wait outside と書かれています。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','9時前に着いた生徒は外で待つ',true,0 from public.questions where legacy_key='exam-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','図書館は9時に閉まる',false,1 from public.questions where legacy_key='exam-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','生徒は中に入れる',false,2 from public.questions where legacy_key='exam-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','図書館は休みである',false,3 from public.questions where legacy_key='exam-eng-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-eng-04',s.id,'multiple_choice',5,'{"text":"take into account の意味はどれ？","unit":"大学受験基礎・熟語"}'::jsonb,'{"choice_key":"a","value":"考慮に入れる"}'::jsonb,'take A into account で「Aを考慮する」です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','計算を間違える',false,0 from public.questions where legacy_key='exam-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','考慮に入れる',true,1 from public.questions where legacy_key='exam-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','口座を開く',false,2 from public.questions where legacy_key='exam-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','数え直す',false,3 from public.questions where legacy_key='exam-eng-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-eng-05',s.id,'multiple_choice',5,'{"text":"The more you practice, ___ you become.","unit":"大学受験基礎・比較"}'::jsonb,'{"choice_key":"a","value":"the better"}'::jsonb,'The 比較級 ..., the 比較級 ... の構文です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','more better',false,0 from public.questions where legacy_key='exam-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','the best of',false,1 from public.questions where legacy_key='exam-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','the better',true,2 from public.questions where legacy_key='exam-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','better than',false,3 from public.questions where legacy_key='exam-eng-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-sci-01',s.id,'multiple_choice',1,'{"text":"質量2kgの物体が速さ3m/sで動くとき運動量の大きさはどれ？","unit":"大学受験基礎・物理"}'::jsonb,'{"choice_key":"a","value":"6kg·m/s"}'::jsonb,'運動量=mv=2×3=6kg·m/s です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1.5kg·m/s',false,0 from public.questions where legacy_key='exam-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','5kg·m/s',false,1 from public.questions where legacy_key='exam-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','9kg·m/s',false,2 from public.questions where legacy_key='exam-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','6kg·m/s',true,3 from public.questions where legacy_key='exam-sci-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-sci-02',s.id,'multiple_choice',3,'{"text":"1molの粒子数はおよそどれ？","unit":"大学受験基礎・化学"}'::jsonb,'{"choice_key":"a","value":"6.0×10²³個"}'::jsonb,'アボガドロ定数は約6.0×10²³/molです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','6.0×10²³個',true,0 from public.questions where legacy_key='exam-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','6.0×10¹²個',false,1 from public.questions where legacy_key='exam-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1.0×10²³個',false,2 from public.questions where legacy_key='exam-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','22.4個',false,3 from public.questions where legacy_key='exam-sci-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-sci-03',s.id,'multiple_choice',3,'{"text":"自然選択の説明として正しいのはどれ？","unit":"大学受験基礎・生物"}'::jsonb,'{"choice_key":"a","value":"環境に適した形質を持つ個体が子孫を残しやすい"}'::jsonb,'適した形質が世代を重ねて広がります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','生物が望めば形質が変わる',false,0 from public.questions where legacy_key='exam-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','環境に適した形質を持つ個体が子孫を残しやすい',true,1 from public.questions where legacy_key='exam-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','すべての個体が同じ形質になる',false,2 from public.questions where legacy_key='exam-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','獲得した形質が必ず遺伝する',false,3 from public.questions where legacy_key='exam-sci-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-sci-04',s.id,'multiple_choice',5,'{"text":"温室効果ガスに含まれるのはどれ？","unit":"大学受験基礎・地学"}'::jsonb,'{"choice_key":"a","value":"二酸化炭素"}'::jsonb,'二酸化炭素は赤外線を吸収する温室効果ガスです。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','酸素',false,0 from public.questions where legacy_key='exam-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','窒素',false,1 from public.questions where legacy_key='exam-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','二酸化炭素',true,2 from public.questions where legacy_key='exam-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','アルゴン',false,3 from public.questions where legacy_key='exam-sci-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-sci-05',s.id,'multiple_choice',5,'{"text":"摩擦がない場合、落下する物体で保存されるのはどれ？","unit":"大学受験基礎・物理"}'::jsonb,'{"choice_key":"a","value":"力学的エネルギー"}'::jsonb,'運動エネルギーと位置エネルギーの和が一定です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','運動エネルギーだけ',false,0 from public.questions where legacy_key='exam-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','位置エネルギーだけ',false,1 from public.questions where legacy_key='exam-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','速さ',false,2 from public.questions where legacy_key='exam-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','力学的エネルギー',true,3 from public.questions where legacy_key='exam-sci-05'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-soc-01',s.id,'multiple_choice',1,'{"text":"日本国憲法第9条が定めるのはどれ？","unit":"大学受験基礎・公民"}'::jsonb,'{"choice_key":"a","value":"戦争の放棄"}'::jsonb,'第9条は戦争放棄と戦力不保持を定めます。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','戦争の放棄',true,0 from public.questions where legacy_key='exam-soc-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','納税の義務',false,1 from public.questions where legacy_key='exam-soc-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','教育を受ける権利',false,2 from public.questions where legacy_key='exam-soc-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','地方自治',false,3 from public.questions where legacy_key='exam-soc-01'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-soc-02',s.id,'multiple_choice',3,'{"text":"需要が増え供給が変わらないとき、価格は一般にどうなる？","unit":"大学受験基礎・経済"}'::jsonb,'{"choice_key":"a","value":"上がる"}'::jsonb,'買いたい人が増えると価格は上がりやすくなります。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','下がる',false,0 from public.questions where legacy_key='exam-soc-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','上がる',true,1 from public.questions where legacy_key='exam-soc-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','必ず0になる',false,2 from public.questions where legacy_key='exam-soc-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','変わらない',false,3 from public.questions where legacy_key='exam-soc-02'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-soc-03',s.id,'multiple_choice',1,'{"text":"日本の標準時子午線はどれ？","unit":"大学受験基礎・地理"}'::jsonb,'{"choice_key":"a","value":"東経135度"}'::jsonb,'明石市を通る東経135度が標準時子午線です。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','東経140度',false,0 from public.questions where legacy_key='exam-soc-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','東経120度',false,1 from public.questions where legacy_key='exam-soc-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','東経135度',true,2 from public.questions where legacy_key='exam-soc-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','東経150度',false,3 from public.questions where legacy_key='exam-soc-03'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.questions (legacy_key,subject_id,question_type,difficulty,prompt,answer_key,explanation,source_id,status,published_at)
select 'exam-soc-04',s.id,'multiple_choice',5,'{"text":"大日本帝国憲法が発布された年はどれ？","unit":"大学受験基礎・歴史"}'::jsonb,'{"choice_key":"a","value":"1889年"}'::jsonb,'1889年に発布され、翌年施行されました。',cs.id,'published',now()
from public.subjects s cross join public.content_sources cs
where s.code='university' and cs.name='Study OSオリジナル教材'
on conflict (legacy_key) do update set prompt=excluded.prompt,answer_key=excluded.answer_key,explanation=excluded.explanation,status='published',published_at=now();
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'a','1868年',false,0 from public.questions where legacy_key='exam-soc-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'b','1912年',false,1 from public.questions where legacy_key='exam-soc-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'c','1946年',false,2 from public.questions where legacy_key='exam-soc-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;
insert into public.question_choices (question_id,choice_key,body,is_correct,sort_order)
select id,'d','1889年',true,3 from public.questions where legacy_key='exam-soc-04'
on conflict (question_id,choice_key) do update set body=excluded.body,is_correct=excluded.is_correct,sort_order=excluded.sort_order;

insert into public.question_sets (title,description,set_type,visibility,status)
select '中3・5教科180問','ゼロ勉の全問題','official','public','published'
where not exists (select 1 from public.question_sets where title='中3・5教科180問');
insert into public.question_sets (title,description,set_type,visibility,status)
select '高校・大学受験基礎120問','Study OSオリジナル問題','official','public','published'
where not exists (select 1 from public.question_sets where title='高校・大学受験基礎120問');
insert into public.question_set_items (question_set_id,question_id,sort_order)
select qs.id,q.id,row_number() over (order by q.legacy_key)
from public.question_sets qs join public.questions q on q.legacy_key not like 'hs-%' and q.legacy_key not like 'uni-%'
where qs.title='中3・5教科180問'
on conflict (question_set_id,question_id) do nothing;
insert into public.question_set_items (question_set_id,question_id,sort_order)
select qs.id,q.id,row_number() over (order by q.legacy_key)
from public.question_sets qs join public.questions q on q.legacy_key like 'hs-%' or q.legacy_key like 'uni-%'
where qs.title='高校・大学受験基礎120問'
on conflict (question_set_id,question_id) do nothing;
insert into public.announcements (title,body,announcement_type,is_published)
select '今日も10問から','無理せず、今日の10問から始めよう。','banner',true
where not exists (select 1 from public.announcements where title='今日も10問から');

insert into public.system_settings (key,value,is_public,description) values
('ranking','{"enabled":true,"opt_in_only":true,"limit":50}'::jsonb,true,'ランキング設定'),
('theme','{"brand_color":"#2563eb","default_mode":"system","radius":"rounded"}'::jsonb,true,'テーマ設定'),
('maintenance','{"enabled":false,"message":""}'::jsonb,true,'メンテナンス表示'),
('tutor.limits','{"daily_executions":200,"history_items":100,"generated_questions":50,"external_ai":false}'::jsonb,false,'無料家庭教師の制限'),
('security.policy','{"community_visibility":"private","join_policy":"invite_only","messages":"friends_only","friend_requests_per_day":20,"posts_per_hour":30,"messages_per_hour":60}'::jsonb,false,'セキュリティ設定')
on conflict (key) do update set value=excluded.value,is_public=excluded.is_public,description=excluded.description;
