-- 008_spot_hidden.sql — 관리자가 명소를 "숨기기" 할 수 있게 하는 칸
-- 007 다음에 실행합니다. 여러 번 실행해도 안전합니다.
--
-- 지우지 않고 숨기는 까닭: 잘못 숨겨도 다시 보이게 되돌릴 수 있고, 찜(favorites) 같은 기록이 끊기지 않습니다.
-- 숨긴 명소는 서버가 일반 목록·상세·챗봇 추천에서 뺍니다. (관리자 화면에서만 보입니다)
-- 고친 시각은 001 에서 만든 updated_at 칸을 서버가 고칠 때마다 바꿔 씁니다.

alter table public.spots add column if not exists hidden boolean not null default false;

-- 일반 화면은 늘 "숨기지 않은 곳"만 찾으므로 그 조건에 맞춘 색인입니다.
create index if not exists spots_visible_idx on public.spots (id) where hidden = false;
