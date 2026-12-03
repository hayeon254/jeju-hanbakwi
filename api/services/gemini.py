"""Gemini(구글 AI)에게 묻는 곳. 바깥 AI 를 부르는 파일은 이것 하나뿐입니다.

라이브러리 없이 httpx 로 REST 주소를 바로 부릅니다. (요청 모양이 눈에 보여 배우기 쉽습니다)
답은 "글자"가 아니라 정해 둔 JSON 모양으로 받습니다. 그래야 서버가 추천 명소 번호를 믿고 꺼낼 수 있습니다.
"""

import json

import httpx

from config import settings

URL = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"

# AI 답은 몇 초 걸립니다. 너무 오래 기다리면 화면이 멈춘 것처럼 보여 20초에서 포기합니다.
_http = httpx.Client(timeout=20)

# 챗봇이 돌려줄 모양: 답 글 + 추천한 명소 번호들
REPLY_SCHEMA = {
    "type": "OBJECT",
    "properties": {
        "reply": {"type": "STRING"},
        "spot_ids": {"type": "ARRAY", "items": {"type": "INTEGER"}},
    },
    "required": ["reply", "spot_ids"],
}


class GeminiUnavailable(Exception):
    """키가 틀렸거나, 사용량이 넘쳤거나, 응답이 없거나, 모양이 이상할 때."""


def build_request(system: str, messages: list[dict]) -> dict:
    """우리 대화 모양({role, text}) → Gemini 요청 본문. 인터넷 없이 테스트할 수 있게 따로 뺐습니다."""
    return {
        "systemInstruction": {"parts": [{"text": system}]},
        "contents": [{"role": m["role"], "parts": [{"text": m["text"]}]} for m in messages],
        "generationConfig": {
            "temperature": 0.4,  # 낮을수록 목록 밖 이야기를 덜 지어냅니다
            # 3.x 모델은 답하기 전에 '생각'을 오래 해서 20초를 넘깁니다. 명소 고르기엔 낮은 단계로 충분합니다.
            "thinkingConfig": {"thinkingLevel": "low"},
            "responseMimeType": "application/json",
            "responseSchema": REPLY_SCHEMA,
        },
    }


def read_reply(body: dict) -> dict:
    """Gemini 응답 → {"reply": 글, "spot_ids": [번호]}. 모양이 다르면 GeminiUnavailable."""
    try:
        parts = body["candidates"][0]["content"]["parts"]
        # 생각 과정(thought) 조각은 빼고 답 조각만 잇습니다.
        text = "".join(p.get("text", "") for p in parts if not p.get("thought"))
        data = json.loads(text)
        reply = str(data["reply"]).strip()
        ids = [int(i) for i in data.get("spot_ids", [])]
    except (KeyError, IndexError, TypeError, ValueError) as error:
        raise GeminiUnavailable(f"응답 모양이 다릅니다: {error}") from error
    if not reply:
        raise GeminiUnavailable("빈 답")
    return {"reply": reply, "spot_ids": ids}


def ask_gemini(system: str, messages: list[dict], api_key: str | None = None) -> dict:
    """Gemini 에게 묻고 {"reply", "spot_ids"} 를 돌려줍니다. api_key 를 주면(사용자 본인 키) 그 키로 묻습니다."""
    try:
        response = _http.post(
            URL.format(model=settings.gemini_model),
            # 키는 주소(쿼리)가 아니라 머리글로 보냅니다. 주소는 기록(로그)에 남기 쉽기 때문입니다.
            headers={"x-goog-api-key": api_key or settings.gemini_api_key},
            json=build_request(system, messages),
        )
        response.raise_for_status()
        return read_reply(response.json())
    except httpx.HTTPStatusError as error:
        # 응답 본문에는 키가 들어 있지 않지만, 혹시 몰라 상태 번호만 남깁니다.
        raise GeminiUnavailable(f"Gemini 가 {error.response.status_code} 을(를) 돌려줬습니다.") from error
    except (httpx.HTTPError, ValueError) as error:
        raise GeminiUnavailable(str(error)) from error
