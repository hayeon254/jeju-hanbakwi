"""주소(라우터)들이 함께 쓰는 "주입할 것"들. (의존성 주입)

FastAPI 의 Depends(...) 에 넣는 함수입니다. 주소는 "무엇이 필요한지"만 적고,
실제로 무엇을 줄지는 여기서 정합니다. 그래서 테스트에서는 가짜로 바꿔 끼울 수 있습니다.

  DB          → repo.get_repo
  오늘의 바다 → get_sea_service (테스트에서는 가짜 함수로 바꿉니다)
  챗봇 AI     → get_chat_ai     (테스트에서는 가짜 AI 로 바꿉니다)
  로그인 확인 → auth.get_optional_user · get_current_user · get_admin_user

앞으로 주소들이 함께 쓸 것이 생기면 여기에 함수를 더합니다.
"""


def get_sea_service():
    """오늘의 바다 정보를 주는 함수를 돌려줍니다. (주소 파일이 바깥 서비스를 직접 알지 않게)"""
    from services.sea import get_sea_today

    return get_sea_today


def get_chat_ai():
    """챗봇이 쓸 AI 부르기 함수 ask(system, messages, api_key). 서버 키를 쓸지 본인 키를 쓸지는 services/chat_limits.py 가 정합니다."""
    from services.gemini import ask_gemini

    return ask_gemini
