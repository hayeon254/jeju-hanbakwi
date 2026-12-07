"""주소별 동작. docs/api.md 의 약속을 지키는지 확인합니다."""


def test_health_and_meta(client):
    assert client.get("/health").json() == {"status": "ok"}
    meta = client.get("/meta").json()
    assert "해수욕" in meta["themes"]
    assert meta["areas"] == ["제주시", "서귀포시"]
    assert "해수욕장" in meta["categories"]
    # 다이빙은 초보 물놀이 안내에 맞지 않아 테마에서 뺐고, 돈내코 때문에 계곡이 생겼습니다.
    assert "다이빙" not in meta["themes"]
    assert "계곡" in meta["categories"]
    # 테마 칩 순서: 물놀이 테마 먼저, 체험 테마는 뒤에
    assert meta["themes"] == ["해수욕", "스노쿨링", "아이와", "주차 편한", "해녀 체험", "카약·배 체험", "낚시 체험", "바다 풍경", "드라이브"]
    # 해녀·카약 체험을 따로 찾을 수 있게 테마와 종류를 더했습니다.
    assert {"해녀 체험", "카약·배 체험", "낚시 체험"} <= set(meta["themes"])
    assert "물놀이 체험" in meta["categories"]
    # 해안도로 10곳을 위해 테마·종류를 더했습니다(맨 뒤에 붙여 기존 순서는 그대로).
    assert meta["themes"][-1] == "드라이브"
    assert meta["categories"][-1] == "해안 드라이브"
    assert meta["levels"] == ["beginner", "intermediate", "advanced"]


# ---------------------------------------------------------------- 물놀이 명소

def test_spots_default_page(client):
    body = client.get("/spots").json()
    assert body["size"] == 20 and body["next_cursor"] is None  # 14곳이 한 쪽에 다 들어가 다음 쪽이 없음
    assert len(body["items"]) == 14
    assert body["total"] == 14
    first = body["items"][0]
    assert set(first) == {"id", "title", "category", "area", "address", "lat", "lng", "image_url", "image_credit", "image_source_url", "overview", "one_liner", "theme_tags", "indoor",
                          "coast", "level", "depth", "activities", "facilities", "season", "cautions",
                          "official_beach", "phone", "info_url", "search_count",
                          "has_parking", "has_toilet", "has_shower", "has_store", "amenity_note",
                          "companions", "purposes", "side", "water_type"}


def test_spots_cursor_paging_walks_every_spot_once(client):
    """next_cursor 를 따라가면 14곳을 겹치지 않고 빠짐없이 받고, 끝에서 null 이 됩니다."""
    seen, cursor, pages = [], None, 0
    while True:
        params = {"size": 5} | ({"cursor": cursor} if cursor is not None else {})
        body = client.get("/spots", params=params).json()
        assert body["total"] == 14  # 커서와 상관없이 전체 개수
        seen += [s["id"] for s in body["items"]]
        cursor, pages = body["next_cursor"], pages + 1
        if cursor is None:
            break
        assert cursor == body["items"][-1]["id"]
    assert seen == list(range(1, 15)) and pages == 3


def test_spots_cursor_is_last_seen_id_not_position(client, repo):
    """커서는 '몇 번째'가 아니라 '마지막으로 본 id' — 그 사이 앞쪽이 숨겨져도 다음 쪽이 밀리지 않습니다."""
    first = client.get("/spots", params={"size": 5}).json()
    assert first["next_cursor"] == 5
    repo.update_spot(2, {"hidden": True})  # 넘기는 사이에 앞쪽 한 곳이 숨겨짐
    second = client.get("/spots", params={"size": 5, "cursor": first["next_cursor"]}).json()
    assert [s["id"] for s in second["items"]] == [6, 7, 8, 9, 10]
    assert second["total"] == 13


def test_spots_cursor_with_search_and_end(client):
    body = client.get("/spots", params={"q": "제주시", "size": 50}).json()
    assert body["next_cursor"] is None and len(body["items"]) == body["total"]
    assert client.get("/spots", params={"cursor": 14}).json() == {"items": [], "total": 14, "size": 20, "next_cursor": None}


def test_spots_bad_query_is_rejected(client):
    assert client.get("/spots", params={"size": 0}).status_code == 422
    assert client.get("/spots", params={"size": 51}).status_code == 422
    assert client.get("/spots", params={"cursor": -1}).status_code == 422
    assert client.get("/spots", params={"cursor": "abc"}).status_code == 422


def test_spot_detail_and_404(client):
    assert client.get("/spots/1").json()["title"] == "판포포구"
    missing = client.get("/spots/9999")
    assert missing.status_code == 404
    assert "detail" in missing.json()


def test_spot_has_water_fields(client):
    """물놀이 화면(상세·안전)에 필요한 칸이 그대로 넘어오는지 봅니다."""
    spot = client.get("/spots/11").json()
    assert spot["category"] == "바위 해안"
    assert spot["level"] == "advanced"
    assert spot["official_beach"] is False
    assert spot["cautions"] == ["혼자 들어가지 마세요"]
    assert client.get("/spots/4").json()["official_beach"] is True


def test_spot_search_count(client):
    # 많이 찾는 곳 순서에 쓰는 값. 순위권 밖이면 null 로 온다.
    assert client.get("/spots/8").json()["search_count"] == 121832
    assert client.get("/spots/1").json()["search_count"] is None


def test_spot_amenities(client):
    # 편의시설: 자료에 있으면 true, 없으면 null(확인 필요)
    spot = client.get("/spots/1").json()
    assert spot["has_parking"] is True
    assert spot["has_shower"] is None
    assert spot["amenity_note"] == ""
