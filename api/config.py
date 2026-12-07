"""환경변수(.env)를 한 곳에서 읽습니다.

비밀 값은 코드에 적지 않고 api/.env 파일에 둡니다. (.env 는 git 에 올라가지 않습니다)
처음에는 .env.example 을 .env 로 복사해서 값을 채우세요.
"""

import os
from pathlib import Path

from dotenv import load_dotenv

# 어디서 실행하든 api/.env 를 읽도록 이 파일 위치를 기준으로 찾습니다.
load_dotenv(Path(__file__).parent / ".env")


def _env(name: str, default: str = "") -> str:
    return os.getenv(name, default).strip()


class Settings:
    # Supabase (DB)
    supabase_url = _env("SUPABASE_URL").rstrip("/")
    supabase_service_role_key = _env("SUPABASE_SERVICE_ROLE_KEY")

    # Gemini (AI 챗봇). Google AI Studio 에서 받은 키. 비어 있으면 챗봇은 낱말 찾기로만 답합니다.
    gemini_api_key = _env("GEMINI_API_KEY")
    # 모델 이름은 바뀔 수 있어 코드 대신 .env 에서 바꿉니다.
    gemini_model = _env("GEMINI_MODEL") or "gemini-3.8-flash"  # .env 에 빈 칸으로 있어도 기본값 (2.5-flash 는 2026-12-01 종료)
    # 서버 키로 하루(한국 날짜)에 답할 수 있는 AI 답의 전체 한도. 무료 사용량이 바닥나지 않게 막습니다.
    chat_server_daily_limit = int(_env("CHAT_SERVER_DAILY_LIMIT") or 200)

    # 관리자 이메일(쉼표로 구분). 이 이메일로 구글 로그인한 사람만 /admin 주소를 쓸 수 있습니다.
    admin_emails = [e.strip().lower() for e in _env("ADMIN_EMAILS").split(",") if e.strip()]

    # Vercel 에서 돌면 Vercel 이 VERCEL=1 을 넣어 줍니다. 그때만 앞단이 채운 IP 머리글을 믿습니다(services/chat_limits.client_ip).
    behind_proxy = _env("VERCEL") == "1"

    # 이 서버를 불러도 되는 화면 주소들(쉼표로 구분). 배포한 웹·앱 주소를 여기에 추가합니다.
    allowed_origins = [o.strip() for o in _env("ALLOWED_ORIGINS", "http://localhost:3000").split(",") if o.strip()]


settings = Settings()
