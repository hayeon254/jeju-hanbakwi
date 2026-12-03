-- 007_chat_usage.sql — 윤슬 도우미 사용 기록 (1인 무료 3번 · 1분 10번 · 서버 키 하루 한도를 세는 데 씀)
-- 006 다음에 실행합니다. 여러 번 실행해도 안전합니다.
--
-- 질문 글과 사용자의 AI 키는 적지 않습니다. 누가 · 어떤 키로 · AI/규칙 중 무엇으로 답했는지만 남깁니다.
create table if not exists public.chat_usage (
  id bigint generated always as identity primary key,
  user_id uuid,                                                  -- 로그인 안 한 요청은 null
  key_source text not null check (key_source in ('server', 'user', 'none')),
  mode text not null check (mode in ('ai', 'rule')),
  created_at timestamptz not null default now()
);

-- 무료 횟수·1분 횟수를 사람별로 자주 셉니다.
create index if not exists chat_usage_user_time on public.chat_usage (user_id, created_at);
create index if not exists chat_usage_key_time on public.chat_usage (key_source, created_at);

-- 화면(anon 키)은 이 표를 읽거나 쓸 수 없습니다. 서버만(비밀 키) 다룹니다.
alter table public.chat_usage enable row level security;
