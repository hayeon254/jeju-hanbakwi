"""윤슬 도우미 챗봇 주소. 누구나 쓸 수 있습니다. (받아서 넘기고 돌려주기만 합니다)"""

from fastapi import APIRouter, Depends

from deps import get_chat_ai, get_sea_service
from repo import get_repo
from schemas import ChatReply, ChatRequest
from services.chat import chat

router = APIRouter(tags=["챗봇"])


@router.post("/chat", response_model=ChatReply)
def post_chat(
    body: ChatRequest,
    repo=Depends(get_repo),
    get_sea=Depends(get_sea_service),
    ask_ai=Depends(get_chat_ai),
):
    messages = [m.model_dump() for m in body.messages]
    return chat(messages, repo, get_sea, ask_ai)
