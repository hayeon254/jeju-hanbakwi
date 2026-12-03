-- 006_trip_tags.sql — 명소마다 "누구랑 · 뭐할 때 · 어느 쪽 · 어떤 물" 꼬리표
-- seed_water_spots.sql, seed_drive_spots.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
--
-- companions  누구랑:   부모님과 · 아이랑 · 가족과 · 연인과 · 친구와
-- purposes    뭐할 때:  드라이브 · 물놀이 · 해수욕 · 산책 · 스노쿨링 · 해녀체험 · 낚시체험 · 카약체험 · 계곡
-- side        한라산을 가운데 두고 서쪽 · 동쪽 (경도 126.53 기준. 제주시·서귀포시는 area 칸)
-- water_type  해수(바닷물) · 담수(민물) · 해수+담수(민물과 바닷물이 만나는 곳). 물에 들어가지 않는 드라이브는 null
--
-- 누구랑·뭐할 때는 시설·난이도·소개 글을 보고 정한 안내용 값입니다. 고칠 곳은 아래 표에서 한 줄만 바꾸면 됩니다.

alter table public.spots add column if not exists companions text[] not null default '{}';
alter table public.spots add column if not exists purposes   text[] not null default '{}';
alter table public.spots add column if not exists side       text   not null default '';
alter table public.spots add column if not exists water_type text;

-- 서쪽 · 동쪽은 좌표로 정합니다. (좌표가 없으면 비워 둡니다)
update public.spots set side = case when lng < 126.53 then '서쪽' else '동쪽' end where lng is not null;

update public.spots as s
set companions = t.companions, purposes = t.purposes, water_type = t.water_type
from (values
  -- source,  source_id,        누구랑,                          뭐할 때,                         물
  ('water', 'panpo',            array['친구와','아이랑'],         array['스노쿨링','물놀이'],       '해수'),
  ('water', 'beophwan',         array['친구와'],                  array['스노쿨링','해녀체험'],     '해수'),
  ('water', 'gimnyeong',        array['가족과','아이랑'],         array['해수욕','스노쿨링'],       '해수'),
  ('water', 'segial',           array['아이랑','친구와'],         array['스노쿨링','물놀이'],       '해수'),
  ('water', 'gwakji',           array['친구와','연인과'],         array['해수욕','물놀이'],         '해수'),
  ('water', 'hyeopjae',         array['가족과','연인과'],         array['해수욕','산책'],           '해수'),
  ('water', 'hamdeok',          array['가족과','아이랑'],         array['해수욕','산책'],           '해수'),
  ('water', 'geumneung',        array['아이랑','가족과'],         array['해수욕','물놀이'],         '해수'),
  ('water', 'iho',              array['친구와','연인과'],         array['해수욕','산책'],           '해수'),
  ('water', 'hwangwooji',       array['친구와'],                  array['스노쿨링'],                '해수'),
  ('water', 'nonjitmul',        array['아이랑','가족과'],         array['물놀이'],                  '담수'),
  ('water', 'woljeong',         array['연인과','친구와'],         array['해수욕','산책'],           '해수'),
  ('water', 'sehwa',            array['연인과','아이랑'],         array['물놀이','산책'],           '해수'),
  ('water', 'samyang',          array['부모님과','가족과'],       array['해수욕','산책'],           '해수'),
  ('water', 'udo-seobin',       array['연인과','친구와'],         array['물놀이','스노쿨링'],       '해수'),
  ('water', 'sinyang',          array['가족과','아이랑'],         array['해수욕','물놀이'],         '해수'),
  ('water', 'pyoseon',          array['아이랑','부모님과'],       array['해수욕','산책'],           '해수'),
  ('water', 'jungmun',          array['친구와','연인과'],         array['해수욕'],                  '해수'),
  ('water', 'hwasun',           array['아이랑','가족과'],         array['해수욕','물놀이'],         '해수'),
  ('water', 'donnaeko',         array['가족과','친구와'],         array['계곡','물놀이'],           '담수'),
  ('water', 'hado-haenyeo',     array['아이랑','가족과'],         array['해녀체험','낚시체험'],     '해수'),
  ('water', 'city-haenyeo',     array['친구와','연인과'],         array['해녀체험'],                '해수'),
  ('water', 'handam-kayak',     array['연인과','아이랑'],         array['카약체험'],                '해수'),
  ('water', 'gwideok-kayak',    array['아이랑','가족과'],         array['카약체험'],                '해수'),
  ('water', 'soesokkak',        array['연인과','부모님과'],       array['카약체험','산책'],         '해수+담수'),
  ('water', 'gueom',            array['아이랑','가족과'],         array['낚시체험'],                '해수'),
  ('drive', 'sinchang',         array['연인과','친구와'],         array['드라이브','산책'],         null),
  ('drive', 'yongduam',         array['부모님과','연인과'],       array['드라이브','산책'],         null),
  ('drive', 'dodu-rainbow',     array['친구와','연인과'],         array['드라이브','산책'],         null),
  ('drive', 'hagwi-aewol',      array['연인과','부모님과'],       array['드라이브'],                null),
  ('drive', 'jocheon-hamdeok',  array['가족과','부모님과'],       array['드라이브','산책'],         null),
  ('drive', 'woljeong-road',    array['연인과','친구와'],         array['드라이브'],                null),
  ('drive', 'seongsan-sehwa',   array['부모님과','친구와'],       array['드라이브'],                null),
  ('drive', 'pyoseon-road',     array['부모님과','가족과'],       array['드라이브','산책'],         null),
  ('drive', 'sagye',            array['연인과','부모님과'],       array['드라이브','산책'],         null),
  ('drive', 'gosan-ilgwa',      array['연인과','부모님과'],       array['드라이브'],                null)
) as t(source, source_id, companions, purposes, water_type)
where s.source = t.source and s.source_id = t.source_id;
