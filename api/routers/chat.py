"""윤슬 도우미 챗봇 주소. (받아서 넘기고 돌려주기만 합니다)

누가 AI 를 쓰는지(로그인·무료 3번·본인 키·1분 10번)는 services/chat_limits.py 가 정합니다.
X-Gemini-Key 머리글: 사용자가 화면에 넣은 본인 AI 키. 이 요청에만 쓰고 저장하지도, 기록에 남기지도 않습니다.
"""

from typing import Annotated

from fastapi import APIRouter, Depends, Header, Request

from auth import get_optional_user
from config import settings
from deps import get_chat_ai, get_sea_service
from repo import get_repo
from schemas import ChatReply, ChatRequest, User
from services.chat import chat
from services.chat_limits import client_ip

router = APIRouter(tags=["챗봇"])

# 키의 모양만 봅니다(영문·숫자·_·-·. 20~200자). 맞는 키인지는 Gemini 가 판단합니다.
KEY_PATTERN = r"^[A-Za-z0-9_.\-]{20,200}$"
UserKey = Annotated[str | None, Header(alias="X-Gemini-Key", pattern=KEY_PATTERN)]


@router.post("/chat", response_model=ChatReply)
def post_chat(
    body: ChatRequest,
    request: Request,
    user_key: UserKey = None,
    repo=Depends(get_repo),
    get_sea=Depends(get_sea_service),
    ask_ai=Depends(get_chat_ai),
    user: User | None = Depends(get_optional_user),
):
    messages = [m.model_dump() for m in body.messages]
    ip = client_ip(request.headers, request.client.host if request.client else None, behind_proxy=settings.behind_proxy)
    return chat(messages, repo, get_sea, ask_ai, user_id=user.id if user else None, user_key=user_key, ip=ip)
