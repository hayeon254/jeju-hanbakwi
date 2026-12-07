"""관리자만 쓰는 주소: 명소 목록·검색 · 한 곳 · 추가 · 수정(숨기기·다시 보이기).

모든 주소에 get_admin_user 를 붙입니다(아래 router 의 dependencies).
관리자인지는 서버가 정합니다 — 환경 변수 ADMIN_EMAILS 에 적힌 이메일로 로그인한 사람만 통과합니다.
지우는 주소는 일부러 만들지 않았습니다. 숨기면 DB 에 남아 다시 보이게 되돌릴 수 있습니다.
"""

from fastapi import APIRouter, Depends, Query

from auth import get_admin_user
from repo import get_repo
from schemas import AdminSpot, AdminSpotList, SpotCreate, SpotPatch
from services import admin_spots

router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(get_admin_user)])


@router.get("/spots", response_model=AdminSpotList)
def list_spots(
    q: str | None = Query(default=None, max_length=50),
    hidden: bool | None = Query(default=None, description="true = 숨긴 곳만, false = 보이는 곳만, 없으면 모두"),
    cursor: int | None = Query(default=None, ge=0, description="앞 응답의 next_cursor. 빼면 처음부터"),
    size: int = Query(default=20, ge=1, le=50),
    repo=Depends(get_repo),
):
    return admin_spots.cursor_page(repo, q, hidden, cursor, size)


@router.get("/spots/{spot_id}", response_model=AdminSpot)
def get_spot(spot_id: int, repo=Depends(get_repo)):
    return admin_spots.get_spot(repo, spot_id)


@router.post("/spots", response_model=AdminSpot, status_code=201)
def add_spot(body: SpotCreate, repo=Depends(get_repo)):
    return admin_spots.add_spot(repo, body.model_dump())


@router.patch("/spots/{spot_id}", response_model=AdminSpot)
def update_spot(spot_id: int, body: SpotPatch, repo=Depends(get_repo)):
    return admin_spots.update_spot(repo, spot_id, body.model_dump(exclude_unset=True))  # 보낸 칸만
