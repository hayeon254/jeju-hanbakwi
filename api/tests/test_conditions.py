"""질문 낱말 → 조건 알아듣기, 조건으로 명소 찾기, 챗봇 답에 조건 붙이기."""

import pytest

from services.chat import answer
from services.conditions import find_spots, labels, read_conditions
from tests.fakes import SPOTS


def ask(text: str) -> list[dict]:
    return [{"role": "user", "text": text}]


# ---------- 낱말 알아듣기 ----------
@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("남자친구랑 서쪽 드라이브하고 싶어", ["연인과", "드라이브", "서쪽"]),
        ("여친이랑 데이트", ["연인과"]),
        ("엄마 아빠 모시고 산책", ["부모님과", "산책"]),
        ("애들 데리고 동부 물놀이", ["아이랑", "물놀이", "동쪽"]),
        ("친구들이랑 스노클링", ["친구와", "스노쿨링"]),
        ("서귀포 민물 계곡", ["계곡", "서귀포시", "담수"]),
        ("해녀 체험이랑 낚시", ["해녀체험", "낚시체험"]),
        ("투명카약 타고 싶어", ["카약체험"]),
        ("안녕하세요", []),
    ],
)
def test_read_conditions(text, expected):
    assert labels(read_conditions(text)) == expected


def test_boyfriend_is_not_counted_as_friend():
    conditions = read_conditions("남자친구와 여자친구")
    assert conditions["companions"] == ["연인과"]


# ---------- 조건으로 찾기 ----------
def test_find_spots_all_conditions_must_match():
    found, dropped = find_spots(SPOTS, read_conditions("연인이랑 서쪽 드라이브"))
    assert [s["id"] for s in found] == [9] and dropped == []


def test_find_spots_relaxes_companion_before_place():
    # 동쪽 + 스노쿨링 + 연인은 없음 → 누구랑을 내려놓고, 동쪽과 스노쿨링은 지킵니다
    found, dropped = find_spots(SPOTS, read_conditions("연인이랑 동쪽 스노쿨링"))
    assert [s["id"] for s in found] == [4, 11]
    assert dropped == ["연인과"]


def test_find_spots_water_type():
    found, _ = find_spots(SPOTS, read_conditions("민물 물놀이"))
    assert {s["id"] for s in found} == {12, 13}


def test_find_spots_nothing_matches():
    found, dropped = find_spots(SPOTS, read_conditions("해녀 체험"))  # 가짜 자료에는 해녀체험 꼬리표가 없음
    assert found == [] and dropped == ["해녀체험"]


# ---------- 챗봇 답 ----------
def test_rule_answer_uses_conditions():
    result = answer(ask("남자친구랑 서쪽 드라이브하고 싶어"), SPOTS, None, None)
    assert result["mode"] == "rule"
    assert result["conditions"] == ["연인과", "드라이브", "서쪽"]
    assert [s["id"] for s in result["spots"]] == [9]
    assert "#연인과 #드라이브 #서쪽" in result["reply"]


def test_rule_answer_says_what_was_dropped():
    result = answer(ask("연인이랑 동쪽 스노쿨링"), SPOTS, None, None)
    assert "빼고 찾았어요" in result["reply"]


def test_ai_answer_keeps_only_candidates():
    def fake_ai(system, messages):
        assert "#연인과 #드라이브 #서쪽" in system and "후보 번호" in system
        return {"reply": "추천해요", "spot_ids": [1, 9]}  # 1 은 조건 밖

    result = answer(ask("남자친구랑 서쪽 드라이브"), SPOTS, None, fake_ai)
    assert result["mode"] == "ai" and [s["id"] for s in result["spots"]] == [9]


def test_ai_answer_shows_candidates_when_ai_picks_none():
    result = answer(ask("남자친구랑 서쪽 드라이브"), SPOTS, None, lambda s, m: {"reply": "음", "spot_ids": []})
    assert [s["id"] for s in result["spots"]] == [9]


def test_chat_api_returns_conditions(client):
    body = client.post("/chat", json={"messages": ask("아이랑 동쪽 물놀이")}).json()
    assert body["conditions"] == ["아이랑", "물놀이", "동쪽"]
    assert body["spots"] and all(s["side"] == "동쪽" for s in body["spots"])
