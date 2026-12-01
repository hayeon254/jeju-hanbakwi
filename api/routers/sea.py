"""오늘의 제주 바다 주소. 누구나 볼 수 있습니다. (받아서 넘기고 돌려주기만 합니다)"""

from fastapi import APIRouter, Depends, HTTPException

from deps import get_sea_service
from schemas import SeaToday
from services.sea import SeaUnavailable

router = APIRouter(tags=["바다"])


@router.get("/sea/today", response_model=SeaToday)
def sea_today(get_sea=Depends(get_sea_service)):
    try:
        return get_sea()
    except SeaUnavailable:
        raise HTTPException(status_code=503, detail="바다 예보를 잠시 가져올 수 없습니다.")
