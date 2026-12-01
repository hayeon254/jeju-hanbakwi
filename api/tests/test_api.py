"""주소별 동작. docs/api.md 의 약속을 지키는지 확인합니다."""


def test_health_and_meta(client):
    assert client.get("/health").json() == {"status": "ok"}
    meta = client.get("/meta").json()
    assert "해수욕" in meta["themes"]
    assert meta["areas"] == ["제주시", "서귀포시"]
    assert "해수욕장" in meta["categories"]
    assert meta["levels"] == ["beginner", "intermediate", "advanced"]


# ---------------------------------------------------------------- 물놀이 명소

def test_spots_default_page(client):
    body = client.get("/spots").json()
    assert body["page"] == 1 and body["size"] == 20
    assert len(body["items"]) == 12
    assert body["total"] == 12
    first = body["items"][0]
    assert set(first) == {"id", "title", "category", "area", "address", "lat", "lng", "image_url", "image_credit", "image_source_url", "overview", "one_liner", "theme_tags", "indoor",
                          "coast", "level", "depth", "activities", "facilities", "season", "cautions",
                          "official_beach", "phone", "info_url"}


def test_spots_paging(client):
    last = client.get("/spots", params={"page": 3, "size": 5}).json()
    assert [s["id"] for s in last["items"]] == [11, 12]
    assert last["total"] == 12
    assert client.get("/spots", params={"page": 4, "size": 5}).json()["items"] == []


def test_spots_bad_query_is_rejected(client):
    assert client.get("/spots", params={"size": 0}).status_code == 422
    assert client.get("/spots", params={"size": 51}).status_code == 422
    assert client.get("/spots", params={"page": 0}).status_code == 422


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
