-- 005_amenities.sql — 상세 화면의 편의시설 표 (주차장·화장실·샤워시설·편의점)
-- 004 다음에 실행합니다. 여러 번 실행해도 안전합니다.
--
-- true  = 공공 관광 정보(TourAPI)에 있다고 적혀 있음
-- null  = 자료에 없음(없다는 뜻이 아니라 "확인 필요")
-- 없다고 적힌 자료는 없어서 false 는 아직 쓰지 않습니다.
alter table public.spots add column if not exists has_parking  boolean;
alter table public.spots add column if not exists has_toilet   boolean;
alter table public.spots add column if not exists has_shower   boolean;
alter table public.spots add column if not exists has_store    boolean;
alter table public.spots add column if not exists amenity_note text not null default '';  -- 개장 기간에만·유료 같은 덧붙임
