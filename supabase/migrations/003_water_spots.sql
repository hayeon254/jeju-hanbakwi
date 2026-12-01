-- 003_water_spots.sql — 물놀이 명소에 필요한 칸 추가
-- Supabase 대시보드 > SQL Editor 에서 001 · 002 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 관광지 표(spots)를 그대로 쓰고, 물놀이 명소에만 있는 정보를 칸으로 더합니다.
-- 표를 새로 만들지 않는 까닭: 찜(favorites)·일정(trips)이 spots 를 가리키고 있어서
-- 같은 표를 쓰면 다음 날 만드는 기능을 고치지 않고 그대로 쓸 수 있습니다.

alter table public.spots add column if not exists coast          text    not null default '';          -- 섬의 어느 쪽 해안 ("서쪽 해안")
alter table public.spots add column if not exists level          text    not null default 'beginner';  -- beginner · intermediate · advanced
alter table public.spots add column if not exists depth          text    not null default '';          -- 대략적인 수심 ("1~3m")
alter table public.spots add column if not exists activities     text[]  not null default '{}';        -- 할 수 있는 물놀이 (해수욕, 스노클링 …)
alter table public.spots add column if not exists facilities     text[]  not null default '{}';        -- 주차장·화장실 같은 시설
alter table public.spots add column if not exists season         text    not null default '';          -- 개장·추천 시기
alter table public.spots add column if not exists cautions       text[]  not null default '{}';        -- 안전 주의 사항
alter table public.spots add column if not exists official_beach boolean not null default false;       -- 지정 해수욕장인가 (개장 때 안전 요원 있음)
alter table public.spots add column if not exists phone          text    not null default '';          -- 문의 전화 (공공 관광 정보)
alter table public.spots add column if not exists info_url       text    not null default '';          -- 정보를 확인한 공공 자료 주소

-- 난이도에 엉뚱한 글자가 들어가지 않게 막습니다. (이미 있으면 건너뜀)
do $$
begin
  if not exists (select from pg_constraint where conname = 'spots_level_check') then
    alter table public.spots add constraint spots_level_check
      check (level in ('beginner', 'intermediate', 'advanced'));
  end if;
end $$;
