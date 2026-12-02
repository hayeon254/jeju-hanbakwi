# API 명세 — 제주 한 바퀴

웹(Next.js)과 앱(Flutter)이 함께 쓰는 약속입니다. 서버(FastAPI)는 이 문서대로 응답합니다.

- 로컬 주소: `http://localhost:8000` (안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`)
- 직접 눌러 보기: `http://localhost:8000/docs`
- 모든 응답은 JSON, 오류는 `{ "detail": "설명" }`
- 로그인이 필요한 주소는 `Authorization: Bearer <Supabase 액세스 토큰>` 헤더가 있어야 하고, 없거나 틀리면 `401`

## 자료 모양

### Spot (물놀이 명소)

```json
{
  "id": 1,
  "title": "곽지해수욕장",
  "category": "해수욕장",
  "area": "제주시",
  "address": "제주특별자치도 제주시 애월읍 곽지리",
  "lat": 33.4505,
  "lng": 126.3048,
  "image_url": "/photos/gwakji.jpg",
  "image_credit": "Jeong seolah · CC0",
  "image_source_url": "https://commons.wikimedia.org/wiki/File:Gwakji_Beach_in_Jeju_Island,_2022.jpg",
  "overview": "긴 소개 글",
  "one_liner": "한 줄 소개",
  "theme_tags": ["해수욕", "아이와", "주차 편한"],
  "indoor": false,
  "coast": "서쪽 해안",
  "level": "beginner",
  "depth": "0.5~2m",
  "activities": ["해수욕", "패들보드"],
  "facilities": ["주차장", "화장실", "샤워장"],
  "season": "7~8월 (개장 기간은 해마다 공고)",
  "cautions": ["안전 요원이 없는 시간에는 들어가지 마세요"],
  "official_beach": true,
  "phone": "064-728-3989",
  "info_url": "https://korean.visitkorea.or.kr/...",
  "search_count": 121832,
  "has_parking": true,
  "has_toilet": true,
  "has_shower": null,
  "has_store": true,
  "amenity_note": ""
}
```

- `image_url` 은 `null` 일 수 있습니다(화면은 "사진 준비 중" 그림을 보여 줍니다). 지금은 사진이 웹의 `web/public/photos/` 에 있어서 **웹 기준 경로**(`/photos/파일.jpg`)로 옵니다. 서버가 사진을 직접 내주게 되면 `http` 로 시작하는 완성된 주소로 바뀝니다.
- `image_credit` 은 사진의 저작자와 라이선스입니다(예: `"홍길동 · CC BY-SA 4.0"`). 값이 있으면 **상세 화면의 사진 아래에 반드시 보여 줍니다.** `image_source_url` 이 있으면 그 글자를 원본 쪽으로 가는 링크로 만듭니다. 둘 다 `null` 일 수 있습니다.
- `category`: 해수욕장(지정 해수욕장) · 해변 · 포구 · 바위 해안 · 용천수 물놀이장 · 계곡(바다가 아닌 민물 물놀이 명소, 예: 돈내코) · 물놀이 체험(해녀·투명카약·테우·낚시 같은 체험 마을·업체) · 해안 드라이브(바다를 끼고 달리는 해안도로)
- `area`: 제주시 · 서귀포시 — 섬의 어느 쪽 해안인지는 `coast`("서쪽 해안" 등)
- `theme_tags`: 해수욕 · 스노쿨링 · 아이와 · 주차 편한 · 해녀 체험 · 카약·배 체험 · 낚시 체험 · 바다 드라이브
- `level`: `beginner`(초보) · `intermediate`(중급) · `advanced`(상급). 해안 드라이브는 물에 들어가는 곳이 아니어서 `beginner` 로 두고, 화면은 난이도·수심·안전 요원 칸을 보여 주지 않습니다.
- `depth`, `season` 은 글자, `activities`(할 수 있는 물놀이) · `facilities`(시설) · `cautions`(안전 주의 사항)는 글자 목록입니다.
- `official_beach` 는 지정 해수욕장(개장 기간에 안전 요원이 있는 곳)인지입니다.
- `lat`, `lng` 는 공공 자료에 좌표가 없으면 `null` 입니다(화면은 지도에 찍지 않습니다).
- `phone`, `info_url` 은 공공 관광 정보에서 확인한 문의 전화와 그 정보의 주소입니다. 없으면 빈 글자입니다.
- `has_parking` · `has_toilet` · `has_shower` · `has_store`(편의점·매점): 공공 관광 정보(TourAPI)에 있다고 적혀 있으면 `true`, 자료에 없으면 `null`("확인 필요"). 없다고 적힌 자료가 없어서 `false` 는 아직 쓰지 않습니다. `amenity_note` 는 "샤워실은 개장 기간에만" 같은 덧붙임(없으면 빈 글자).
- `search_count` 는 한국관광 데이터랩 "인기 관광지 Top100" 의 T map 내비게이션 검색 건수(2025년 1~12월 합계)입니다. 제주시·서귀포시 Top100 에 없으면 `null`(그 해 100위보다 적음). 홈 화면 "많이 찾는 곳" 순서에 씁니다.
- 이름·주소·좌표·전화·시설은 공공 관광 정보에서 확인한 값이고, 수심·난이도·주의 사항은 안내용 예시 값입니다. 실제와 다를 수 있습니다.

### Itinerary (일정)

```json
[
  {
    "day": 1,
    "date": "2026-12-01",
    "weather": "비",
    "items": [
      { "time": "오전", "spot_id": 12, "title": "아쿠아플라넷 제주", "reason": "비가 와도 즐길 수 있는 실내 코스" }
    ]
  }
]
```

- `time`: 오전 · 점심 · 오후 · 저녁
- `date`, `weather` 는 `null` 일 수 있습니다.

## 주소 목록

| 방법 | 주소 | 로그인 | 설명 |
|---|---|---|---|
| GET | `/health` | - | `{ "status": "ok" }` |
| GET | `/status` | - | 무엇이 연결됐는지 (운영 확인용) |
| GET | `/meta` | - | 화면에서 쓰는 선택지 |
| GET | `/spots` | - | 관광지 목록 |
| GET | `/spots/{id}` | - | 관광지 한 곳 (없으면 404) |
| GET | `/weather` | - | 제주시·서귀포시 오늘부터 4일 날씨 |
| GET | `/sea/today` | - | 오늘의 제주 바다: 북쪽·남쪽 앞바다의 날씨·바람·파도·물때 (my-jeju) |
| POST | `/agent/plan` | - | AI 일정 짜기 |
| GET | `/me` | 필요 | 로그인한 사용자 |
| GET | `/me/favorites` | 필요 | 찜한 관광지 목록 |
| POST | `/me/favorites` | 필요 | 찜 추가 |
| DELETE | `/me/favorites/{spot_id}` | 필요 | 찜 삭제 |
| GET | `/me/trips` | 필요 | 저장한 일정 목록 |
| POST | `/me/trips` | 필요 | 일정 저장 |
| DELETE | `/me/trips/{id}` | 필요 | 일정 삭제 |

### GET /status

배포한 뒤 문제가 생기면 가장 먼저 여는 주소입니다. 키 값은 나오지 않고 "있다/없다"만 나옵니다.

```json
{ "database": "ok", "spots": 68, "ai": "ai", "login": "on", "photos": 55 }
```

- `database`: `ok` 또는 `error`(DB 주소·키가 틀렸거나 테이블이 없음). `error` 면 `spots` 는 `null`.
- `spots`: 관광지 수. `0` 이면 데이터를 아직 넣지 않은 것.
- `ai`: `ai`(AI 키가 있어 AI 로 일정을 짬) 또는 `rule`(키가 없어 규칙으로만 짬).
- `login`: `on` 또는 `off`(Supabase 설정이 비어 있음).
- `photos`: 서버에 들어 있는 사진 수.

### GET /meta

```json
{
  "themes": ["해수욕", "스노쿨링", "아이와", "주차 편한", "해녀 체험", "카약·배 체험", "낚시 체험", "바다 드라이브"],
  "areas": ["제주시", "서귀포시"],
  "categories": ["해수욕장", "해변", "포구", "바위 해안", "용천수 물놀이장", "계곡", "물놀이 체험", "해안 드라이브"],
  "levels": ["beginner", "intermediate", "advanced"]
}
```

### GET /spots

쿼리(모두 선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `폭포` | 이름·한 줄 소개에서 찾기 |
| `theme` | `바다` | 테마 태그 하나 |
| `area` | `동부` | 지역 |
| `category` | `관광지` | 분류 |
| `indoor` | `true` / `false` | 실내 / 실외 |
| `page` | `1` | 쪽 번호(1부터) |
| `size` | `20` | 한 쪽 개수(1~50, 기본 20) |

응답:

```json
{ "items": [ Spot, ... ], "total": 42, "page": 1, "size": 20 }
```

### GET /weather

```json
{
  "rainy_today": true,
  "message": "오늘 제주는 비 소식이 있어요. 실내 코스를 추천해요.",
  "areas": [
    {
      "area": "제주시",
      "days": [
        { "date": "2026-12-01", "label": "비", "icon": "rain", "temp_min": 8.1, "temp_max": 12.4, "rain_prob": 80 }
      ]
    },
    { "area": "서귀포시", "days": [ ... ] }
  ]
}
```

- `icon`: `sun` · `cloud` · `rain` · `snow` · `fog`
- `days` 는 오늘부터 4일. 날씨 서비스가 응답하지 않으면 `503`.

### GET /sea/today

홈 화면 "오늘의 제주 바다" 카드에 씁니다. 값은 [Open-Meteo](https://open-meteo.com)(무료, 키 없음)의 날씨 예보와 해양 예보(Marine)를 받아 바꾼 **참고용 예보**입니다. 서버는 10분 동안 같은 값을 다시 씁니다.

```json
{
  "updated_at": "2026-12-01T16:15",
  "source": "Open-Meteo 날씨·해양 예보 (참고용)",
  "areas": [
    {
      "area": "제주시 앞바다",
      "weather": { "label": "맑음", "icon": "sun", "temp": 16.1 },
      "wind": { "speed": 2.6, "gust": 5.1, "direction": "북", "level": "약함" },
      "wave": { "height": 0.6, "period": 5.2, "level": "잔잔" },
      "tides": [
        { "time": "04:00", "type": "만조", "height": 0.4 },
        { "time": "10:00", "type": "간조", "height": -0.75 }
      ],
      "advice": "잔잔한 편이에요. 그래도 구명조끼는 꼭 챙기세요."
    },
    { "area": "서귀포 앞바다", "...": "..." }
  ]
}
```

- `wind.speed`·`gust` 는 m/s, `direction` 은 바람이 **불어오는** 쪽(북·북동·동·남동·남·남서·서·북서).
- `wind.level`: 약함(4 미만) · 보통(4~9) · 강함(9~14) · 매우 강함(14 이상)
- `wave.height` 는 m, `period` 는 초. `wave.level`: 잔잔(0.5 미만) · 보통(0.5~1) · 조금 높음(1~1.5) · 높음(1.5 이상)
- `tides` 는 오늘(한국 시각) 해수면 예보에서 찾은 만조·간조 시각입니다. 한 시간 간격 예보라 **대략적인 시각**이고, 높이는 평균 해수면 기준 m 입니다. 정확한 물때는 국립해양조사원 조석예보를 봐야 합니다.
- 예보 서비스가 응답하지 않으면 `503`.

### POST /agent/plan

요청:

```json
{ "message": "부모님과 2박 3일, 많이 걷지 않는 코스", "days": 2, "companions": "부모님", "start_date": "2026-12-01" }
```

- `message` 필수(1~500자). `days` 1~3(기본 2). `companions`, `start_date` 는 선택.

응답:

```json
{
  "mode": "ai",
  "answer": "짧은 설명 글",
  "itinerary": [ ... Itinerary ... ],
  "sources": [ Spot, ... ]
}
```

- `mode`: `ai`(AI 가 짠 일정) 또는 `rule`(AI 를 쓸 수 없을 때 규칙으로 짠 일정). 화면은 `rule` 일 때 "간단 추천" 표시를 붙입니다.
- `sources` 는 일정에 나온 관광지입니다. 일정의 `spot_id` 는 항상 `sources` 안에 있습니다.
- 하루 안의 항목은 오전 → 점심 → 오후 → 저녁 순으로 옵니다.
- 글에서 말한 관광지는 먼저 넣습니다(규칙 방식은 하루 3곳까지). 다 넣지 못하면 `answer` 에 넣지 못한 곳을 적어 줍니다.

### GET /me

```json
{ "id": "사용자 UUID", "email": "user@example.com" }
```

### 찜

- `GET /me/favorites` → `[ Spot, ... ]` (최근에 찜한 순)
- `POST /me/favorites` 요청 `{ "spot_id": 12 }` → `201` `{ "spot_id": 12 }` (이미 찜했어도 201, 없는 관광지면 404)
- `DELETE /me/favorites/12` → `204` (본문 없음)

### 저장한 일정

- `GET /me/trips` → `[ { "id": 3, "title": "부모님과 제주", "itinerary": [ ... ], "created_at": "2026-12-01T03:00:00+00:00" } ]`
- `POST /me/trips` 요청 `{ "title": "부모님과 제주", "itinerary": [ ... ] }` → `201` 저장된 일정
- `DELETE /me/trips/3` → `204` (내 일정이 아니면 404)
