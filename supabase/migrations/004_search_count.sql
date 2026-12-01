-- 004_search_count.sql — 홈 화면 "많이 찾는 곳" 순서를 정하는 검색 건수
-- 003 다음에 실행합니다. 여러 번 실행해도 안전합니다.
--
-- 값의 출처: 한국관광 데이터랩 "인기 관광지 Top100" (T map 내비게이션 목적지 검색 건수, 2025년 1~12월 합계).
-- 제주시·서귀포시 Top100 에 없는 곳은 null 입니다(그 해 100위보다 적게 검색됨).
alter table public.spots add column if not exists search_count integer;  -- null = 순위권 밖
