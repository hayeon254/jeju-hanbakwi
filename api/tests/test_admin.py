"""관리자 명소 관리(/admin/spots)와 숨기기. docs/api.md 의 "관리자" 약속을 확인합니다."""

import pytest

import auth
from config import settings
from constants import COMPANIONS, PURPOSES
from schemas import User
from services.admin_spots import clean_query
from services.conditions import COMPANION_WORDS, PURPOSE_WORDS

ADMIN = {"Authorization": "Bearer admin-token"}
NORMAL = {"Authorization": "Bearer normal-token"}


@pytest.fixture(autouse=True)
def fake_login(monkeypatch):
    """진짜 Supabase 대신 토큰 두 개만 알아듣는 가짜 확인. 관리자 이메일은 대소문자를 섞어 적어 둡니다."""
    users = {"admin-token": User(id="u-admin", email="boss@example.com"), "normal-token": User(id="u-1", email="user@example.com")}
    monkeypatch.setattr(auth, "verify_token", lambda token: users.get(token))
    monkeypatch.setattr(settings, "admin_emails", ["boss@example.com"])


NEW_SPOT = {"title": "새 해변", "category": "해변", "area": "제주시", "side": "서쪽", "theme_tags": ["해수욕"], "companions": ["가족과"], "purposes": ["해수욕"], "water_type": "해수"}


# ---------------------------------------------------------------- 문지기

def test_admin_needs_login_and_admin_email(client):
    assert client.get("/admin/spots").status_code == 401
    assert client.get("/admin/spots", headers={"Authorization": "Bearer wrong"}).status_code == 401
    assert client.get("/admin/spots", headers=NORMAL).status_code == 403
    assert client.post("/admin/spots", json=NEW_SPOT, headers=NORMAL).status_code == 403
    assert client.patch("/admin/spots/1", json={"hidden": True}, headers=NORMAL).status_code == 403
    assert client.get("/admin/spots", headers=ADMIN).status_code == 200


def test_admin_emails_empty_means_nobody(client, monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", [])
    assert client.get("/admin/spots", headers=ADMIN).status_code == 403


def test_admin_email_from_env_is_case_insensitive(monkeypatch):
    assert auth.is_admin(User(id="x", email="BOSS@Example.com"))
    assert not auth.is_admin(User(id="x", email=None))


# ---------------------------------------------------------------- 목록·검색

def test_admin_list_has_hidden_and_paging(client):
    body = client.get("/admin/spots", params={"size": 5, "cursor": 10}, headers=ADMIN).json()
    assert [s["id"] for s in body["items"]] == [11, 12, 13, 14]
    assert body["total"] == 14 and body["next_cursor"] is None
    first = client.get("/admin/spots", params={"size": 5}, headers=ADMIN).json()
    assert first["next_cursor"] == 5
    assert body["items"][0]["hidden"] is False and "updated_at" in body["items"][0]


def test_search_by_name_address_category_area_and_tags(client):
    def ids(q, headers=ADMIN):
        return [s["id"] for s in client.get("/admin/spots", params={"q": q}, headers=headers).json()["items"]]

    assert ids("협재") == [7]                    # 이름
    assert ids("계곡") == [13]                   # 분류(계곡)·뭐할 때(계곡) — 같은 곳
    assert set(ids("서귀포")) == {2, 11, 12, 13}  # 지역·주소
    assert ids("해녀 체험") == [14]              # 테마 꼬리표
    assert set(ids("연인과")) == {6, 7, 9, 10}    # 누구랑 꼬리표
    assert ids("없는말") == []


def test_search_ignores_breaking_characters():
    assert clean_query("  협재,(해변)*  ") == "협재해변"
    assert clean_query(" ,() ") is None
    assert clean_query(None) is None


def test_admin_filter_hidden(client, repo):
    repo.spots[0]["hidden"] = True
    only_hidden = client.get("/admin/spots", params={"hidden": "true"}, headers=ADMIN).json()
    assert [s["id"] for s in only_hidden["items"]] == [1]
    visible = client.get("/admin/spots", params={"hidden": "false"}, headers=ADMIN).json()
    assert visible["total"] == 13
    assert client.get("/admin/spots", headers=ADMIN).json()["total"] == 14


def test_public_spots_search(client):
    body = client.get("/spots", params={"q": "협재"}).json()
    assert [s["id"] for s in body["items"]] == [7] and body["total"] == 1
    assert "hidden" not in body["items"][0]  # 일반 화면에는 관리자 칸을 보내지 않습니다


# ---------------------------------------------------------------- 추가·수정

def test_add_spot(client, repo):
    response = client.post("/admin/spots", json={**NEW_SPOT, "lat": 33.45, "lng": 126.3, "image_url": "/photos/new.jpg"}, headers=ADMIN)
    assert response.status_code == 201
    spot = response.json()
    assert spot["id"] == 15 and spot["title"] == "새 해변" and spot["hidden"] is False
    stored = repo.get_spot(15)
    assert stored["source"] == "admin" and stored["source_id"]
    assert client.get("/spots/15").json()["title"] == "새 해변"  # 일반 화면에도 바로 보입니다


@pytest.mark.parametrize("bad", [
    {"category": "식당"}, {"area": "동부"}, {"side": "남쪽"}, {"level": "expert"}, {"water_type": "온천"},
    {"theme_tags": ["등산"]}, {"companions": ["혼자"]}, {"purposes": ["쇼핑"]},
    {"title": ""}, {"lat": 37.5}, {"image_url": "http://x.com/a.jpg"}, {"image_source_url": "ftp://x"},
])
def test_add_spot_rejects_values_outside_lists(client, bad):
    assert client.post("/admin/spots", json={**NEW_SPOT, **bad}, headers=ADMIN).status_code == 422


def test_add_spot_needs_side(client):
    body = {key: value for key, value in NEW_SPOT.items() if key != "side"}
    assert client.post("/admin/spots", json=body, headers=ADMIN).status_code == 422


def test_update_spot_only_sent_fields(client, repo):
    response = client.patch("/admin/spots/1", json={"one_liner": "바뀐 소개", "purposes": ["물놀이", "물놀이"], "lat": None}, headers=ADMIN)
    assert response.status_code == 200
    spot = response.json()
    assert spot["one_liner"] == "바뀐 소개" and spot["purposes"] == ["물놀이"] and spot["lat"] is None
    assert spot["title"] == "판포포구"  # 보내지 않은 칸은 그대로
    assert spot["updated_at"] != "2026-12-01T00:00:00+00:00"


def test_update_spot_errors(client):
    assert client.patch("/admin/spots/1", json={}, headers=ADMIN).status_code == 400
    assert client.patch("/admin/spots/9999", json={"title": "x"}, headers=ADMIN).status_code == 404
    assert client.patch("/admin/spots/1", json={"title": None}, headers=ADMIN).status_code == 422
    assert client.patch("/admin/spots/1", json={"companions": None}, headers=ADMIN).status_code == 422
    assert client.patch("/admin/spots/1", json={"category": "식당"}, headers=ADMIN).status_code == 422


# ---------------------------------------------------------------- 숨기기

def test_hide_and_unhide(client):
    assert client.patch("/admin/spots/7", json={"hidden": True}, headers=ADMIN).json()["hidden"] is True
    # 일반 목록·검색·상세에서 빠집니다
    assert 7 not in [s["id"] for s in client.get("/spots", params={"size": 50}).json()["items"]]
    assert client.get("/spots").json()["total"] == 13
    assert client.get("/spots", params={"q": "협재"}).json()["items"] == []
    assert client.get("/spots/7").status_code == 404
    # 관리자는 계속 봅니다
    assert client.get("/admin/spots/7", headers=ADMIN).json()["hidden"] is True
    # 다시 보이기
    client.patch("/admin/spots/7", json={"hidden": False}, headers=ADMIN)
    assert client.get("/spots/7").status_code == 200


def test_hidden_spot_not_recommended_by_chat(client, repo):
    question = {"messages": [{"role": "user", "text": "가족과 서쪽 해수욕"}]}
    before = [s["id"] for s in client.post("/chat", json=question).json()["spots"]]
    assert 7 in before
    repo.spots[6]["hidden"] = True
    after = [s["id"] for s in client.post("/chat", json=question).json()["spots"]]
    assert 7 not in after


# ---------------------------------------------------------------- 선택지

def test_meta_has_tag_choices(client):
    meta = client.get("/meta").json()
    assert meta["sides"] == ["서쪽", "동쪽"]
    assert meta["water_types"] == ["해수", "담수", "해수+담수"]
    # 관리자가 고르는 꼬리표와 챗봇이 알아듣는 꼬리표가 같아야 새 명소도 챗봇이 찾습니다.
    assert meta["companions"] == COMPANIONS == list(COMPANION_WORDS)
    assert meta["purposes"] == PURPOSES == list(PURPOSE_WORDS)
