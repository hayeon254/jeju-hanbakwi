"""DB(Supabase)에 묻고 답을 받아 오는 곳. (저장소 패턴)

서버의 다른 파일은 DB 를 직접 만지지 않고 여기 있는 함수만 부릅니다.
=> DB 가 바뀌어도 이 파일만 고치면 되고, 테스트에서는 가짜(tests/fakes.py)로 바꿔 끼울 수 있습니다.

다른 파일이 기대하는 함수는 아래가 전부입니다. 가짜 DB 도 이 이름과 모양만 맞추면 됩니다.
  list_spots(after, limit, q, hidden) → (목록, 전체 개수)   id 가 after 보다 큰 곳부터 limit 개(커서 방식)
                                        hidden: False=보이는 곳만(기본) · True=숨긴 곳만 · None=모두
  get_spot(spot_id, include_hidden) → 한 곳 또는 None    (기본은 숨긴 곳을 없는 것으로 봅니다)
  add_spot(row) → 추가한 줄 · update_spot(spot_id, changes) → 고친 줄 또는 None
  add_chat_usage(row) · count_chat_usage(since, user_id, key_source, mode) → 챗봇 사용 기록
"""

from functools import lru_cache

from supabase import Client, create_client

from config import settings

# 찾을 말(q)을 견줄 칸. 글자 칸은 "들어 있으면", 꼬리표(목록) 칸은 "같은 꼬리표가 있으면" 찾은 것으로 봅니다.
SEARCH_TEXT = ("title", "address", "one_liner", "category", "area", "side")
SEARCH_TAGS = ("theme_tags", "companions", "purposes")


@lru_cache
def get_client() -> Client:
    """Supabase 연결은 한 번만 만들어 계속 씁니다."""
    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise RuntimeError("api/.env 에 SUPABASE_URL 과 SUPABASE_SERVICE_ROLE_KEY 를 넣어 주세요.")
    return create_client(settings.supabase_url, settings.supabase_service_role_key)


class SupabaseRepo:
    def __init__(self, client: Client):
        self.db = client

    # ---------- 관광지 ----------
    def _filtered(self, columns, q, hidden, **select):
        query = self.db.table("spots").select(columns, **select)
        if hidden is not None:
            query = query.eq("hidden", hidden)
        if q:
            conditions = [f"{col}.ilike.*{q}*" for col in SEARCH_TEXT] + [f"{col}.cs.{{{q}}}" for col in SEARCH_TAGS]
            query = query.or_(",".join(conditions))
        return query

    def list_spots(self, after=None, limit=20, q=None, hidden=False):
        """관광지를 id 순서로, id 가 after 보다 큰 곳부터 limit 개 돌려줍니다(커서 방식). → (목록, 전체 개수)

        몇 번째부터 자르는(offset) 대신 "마지막으로 본 id 다음부터" 찾아서, 넘기는 사이에 줄이 더해지거나
        숨겨져도 겹치거나 빠지지 않고, 뒤쪽 쪽도 id 색인으로 바로 찾습니다.
        전체 개수는 커서와 상관없이 조건(q·hidden)에 맞는 수라서 따로 셉니다.
        q 는 services/admin_spots.clean_query 로 질의를 깨는 글자(쉼표·괄호 등)를 뺀 말이어야 합니다.
        """
        query = self._filtered("*", q, hidden)
        if after is not None:
            query = query.gt("id", after)
        rows = query.order("id").limit(limit).execute().data
        total = self._filtered("id", q, hidden, count="exact").limit(1).execute().count or 0
        return rows, total

    def get_spot(self, spot_id: int, include_hidden=False):
        query = self.db.table("spots").select("*").eq("id", spot_id)
        if not include_hidden:
            query = query.eq("hidden", False)
        result = query.limit(1).execute()
        return result.data[0] if result.data else None

    def add_spot(self, row: dict) -> dict:
        return self.db.table("spots").insert(row).execute().data[0]

    def update_spot(self, spot_id: int, changes: dict):
        result = self.db.table("spots").update(changes).eq("id", spot_id).execute()
        return result.data[0] if result.data else None

    # ---------- 챗봇 사용 기록 (chat_usage) ----------
    def add_chat_usage(self, row: dict) -> None:
        """한 줄 적기. row = {user_id, key_source, mode}"""
        self.db.table("chat_usage").insert(row).execute()

    def count_chat_usage(self, since: str, user_id: str | None = None, key_source: str | None = None, mode: str | None = None) -> int:
        """since(ISO 시각) 이후의 줄 수. 주어진 조건만 붙여 셉니다. (줄 내용은 받지 않고 개수만)"""
        query = self.db.table("chat_usage").select("id", count="exact").gte("created_at", since)
        if user_id is not None:
            query = query.eq("user_id", user_id)
        if key_source is not None:
            query = query.eq("key_source", key_source)
        if mode is not None:
            query = query.eq("mode", mode)
        return query.limit(1).execute().count or 0


def get_repo() -> SupabaseRepo:
    return SupabaseRepo(get_client())
