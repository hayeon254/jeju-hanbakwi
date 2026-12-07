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
  "amenity_note": "",
  "companions": ["친구와", "연인과"],
  "purposes": ["해수욕", "물놀이"],
  "side": "서쪽",
  "water_type": "해수"
}
```

- `image_url` 은 `null` 일 수 있습니다(화면은 "사진 준비 중" 그림을 보여 줍니다). 지금은 사진이 웹의 `web/public/photos/` 에 있어서 **웹 기준 경로**(`/photos/파일.jpg`)로 옵니다. 서버가 사진을 직접 내주게 되면 `http` 로 시작하는 완성된 주소로 바뀝니다.
- `image_credit` 은 사진의 저작자와 라이선스입니다(예: `"홍길동 · CC BY-SA 4.0"`). 값이 있으면 **상세 화면의 사진 아래에 반드시 보여 줍니다.** `image_source_url` 이 있으면 그 글자를 원본 쪽으로 가는 링크로 만듭니다. 둘 다 `null` 일 수 있습니다.
- `category`: 해수욕장(지정 해수욕장) · 해변 · 포구 · 바위 해안 · 용천수 물놀이장 · 계곡(바다가 아닌 민물 물놀이 명소, 예: 돈내코) · 물놀이 체험(해녀·투명카약·테우·낚시·요트·잠수함 같은 체험 마을·업체) · 지질 명소(물에 들어가지 않고 바라보는 화산 지형, 예: 산방산·용머리해안) · 해안 드라이브(바다를 끼고 달리는 해안도로)
- `area`: 제주시 · 서귀포시 — 섬의 어느 쪽 해안인지는 `coast`("서쪽 해안" 등)
- `theme_tags`: 해수욕 · 스노쿨링 · 아이와 · 주차 편한 · 해녀 체험 · 카약·배 체험 · 낚시 체험 · 바다 풍경(바라보며 걷는 해변·포구·지질 명소) · 드라이브
- `level`: `beginner`(초보) · `intermediate`(중급) · `advanced`(상급). 해안 드라이브는 물에 들어가는 곳이 아니어서 `beginner` 로 두고, 화면은 난이도·수심·안전 요원 칸을 보여 주지 않습니다.
- `depth`, `season` 은 글자, `activities`(할 수 있는 물놀이) · `facilities`(시설) · `cautions`(안전 주의 사항)는 글자 목록입니다.
- `official_beach` 는 지정 해수욕장(개장 기간에 안전 요원이 있는 곳)인지입니다.
- `lat`, `lng` 는 공공 자료에 좌표가 없으면 `null` 입니다(화면은 지도에 찍지 않습니다).
- `phone`, `info_url` 은 공공 관광 정보에서 확인한 문의 전화와 그 정보의 주소입니다. 없으면 빈 글자입니다.
- `has_parking` · `has_toilet` · `has_shower` · `has_store`(편의점·매점): 공공 관광 정보(TourAPI)에 있다고 적혀 있으면 `true`, 자료에 없으면 `null`("확인 필요"). 없다고 적힌 자료가 없어서 `false` 는 아직 쓰지 않습니다. `amenity_note` 는 "샤워실은 개장 기간에만" 같은 덧붙임(없으면 빈 글자).
- 여행 꼬리표 (화면은 `#친구와 #해수욕` 처럼 보여 줍니다. 값 출처: `supabase/migrations/006_trip_tags.sql`)
  - `companions`(누구랑): 부모님과 · 아이랑 · 가족과 · 연인과 · 친구와
  - `purposes`(뭐할 때): 드라이브 · 물놀이 · 해수욕 · 산책 · 스노쿨링 · 해녀체험 · 낚시체험 · 카약체험 · 계곡
  - `side`: 한라산 기준 `서쪽` · `동쪽` (경도 126.53 기준). 제주시·서귀포시는 `area`.
  - `water_type`: `해수`(바닷물) · `담수`(민물) · `해수+담수`(민물과 바닷물이 만나는 곳). 드라이브처럼 물에 들어가지 않는 곳은 `null`.
  - 누구랑·뭐할 때는 시설·난이도·소개를 보고 정한 안내용 값입니다.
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
| POST | `/chat` | - | 물놀이 도우미 챗봇: 명소 추천·오늘 바다·안전 질문에 답함 (my-jeju) |
| POST | `/agent/plan` | - | AI 일정 짜기 |
| GET | `/me` | 필요 | 로그인한 사용자 |
| GET | `/me/favorites` | 필요 | 찜한 관광지 목록 |
| POST | `/me/favorites` | 필요 | 찜 추가 |
| DELETE | `/me/favorites/{spot_id}` | 필요 | 찜 삭제 |
| GET | `/me/trips` | 필요 | 저장한 일정 목록 |
| POST | `/me/trips` | 필요 | 일정 저장 |
| DELETE | `/me/trips/{id}` | 필요 | 일정 삭제 |
| GET | `/admin/spots` | 관리자 | 명소 목록·검색 (숨긴 곳 포함) (my-jeju) |
| GET | `/admin/spots/{id}` | 관리자 | 명소 한 곳 (숨긴 곳 포함) (my-jeju) |
| POST | `/admin/spots` | 관리자 | 명소 추가 (my-jeju) |
| PATCH | `/admin/spots/{id}` | 관리자 | 명소 수정 · 숨기기 · 다시 보이기 (my-jeju) |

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
  "themes": ["해수욕", "스노쿨링", "아이와", "주차 편한", "해녀 체험", "카약·배 체험", "낚시 체험", "바다 풍경", "드라이브"],
  "areas": ["제주시", "서귀포시"],
  "categories": ["해수욕장", "해변", "포구", "바위 해안", "용천수 물놀이장", "계곡", "물놀이 체험", "지질 명소", "해안 드라이브"],
  "levels": ["beginner", "intermediate", "advanced"],
  "sides": ["서쪽", "동쪽"],
  "companions": ["부모님과", "아이랑", "가족과", "연인과", "친구와"],
  "purposes": ["드라이브", "물놀이", "해수욕", "산책", "스노쿨링", "해녀체험", "낚시체험", "카약체험", "계곡"],
  "water_types": ["해수", "담수", "해수+담수"]
}
```

- 관리자 화면의 추가·수정 폼은 이 선택지만 고를 수 있게 만듭니다. 서버도 이 목록 밖의 값은 `422` 로 막습니다.

### GET /spots

쿼리(모두 선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `협재` | 찾을 말(50자까지). 이름·주소·한 줄 소개·분류·지역(제주시/서귀포시)·서쪽/동쪽에 들어 있거나, 꼬리표(테마·누구랑·뭐할 때)와 같으면 나옵니다. (my-jeju 에서 서버가 실제로 거르는 것은 `q`·`cursor`·`size` 뿐입니다) |
| `theme` | `바다` | 테마 태그 하나 |
| `area` | `동부` | 지역 |
| `category` | `관광지` | 분류 |
| `indoor` | `true` / `false` | 실내 / 실외 |
| `cursor` | `20` | 앞 응답의 `next_cursor`. 빼면 처음부터 (커서 방식, my-jeju) |
| `size` | `20` | 한 번에 받을 개수(1~50, 기본 20) |

응답:

```json
{ "items": [ Spot, ... ], "total": 42, "size": 20, "next_cursor": 20 }
```

- **커서 방식 페이지 나눔:** id 순서로, `cursor` 보다 id 가 큰 곳부터 `size` 개를 줍니다. 더 있으면 `next_cursor`(이번 쪽 마지막 id), 끝이면 `null`.
  다음 쪽은 `?cursor={next_cursor}` 로 부릅니다. 같은 `q`(와 `hidden`)를 함께 보내야 합니다.
- 쪽 번호(`page`)로 건너뛰는 방식과 달리, 넘기는 사이에 명소가 더해지거나 숨겨져도 겹치거나 빠지는 곳이 없습니다.
- `total` 은 `cursor` 와 상관없이 조건(`q`·`hidden`)에 맞는 전체 개수입니다.
- 웹·앱은 명소 전체가 필요할 때 `next_cursor` 가 `null` 이 될 때까지 이어 받습니다.

- 관리자가 숨긴 명소는 `/spots`, `/spots/{id}`(404), 챗봇 추천(`POST /chat`)에 나오지 않습니다.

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

### POST /chat

"윤슬 도우미" 챗봇. 화면은 지난 대화를 들고 있다가 질문할 때마다 함께 보냅니다. (서버는 대화를 저장하지 않습니다)
서버가 Gemini 에게 **DB 에 있는 명소 목록과 오늘의 바다 예보**를 함께 주고 답하게 합니다. Gemini 키는 서버(`api/.env` 의 `GEMINI_API_KEY`)에만 있습니다.

요청:

```json
{
  "messages": [
    { "role": "user", "text": "아이랑 갈 만한 얕은 해변 있어?" },
    { "role": "model", "text": "김녕해수욕장을 추천해요..." },
    { "role": "user", "text": "거기 오늘 파도는 어때?" }
  ]
}
```

- `messages` 는 1~20개, 마지막은 꼭 `user`. `role` 은 `user`(사람) · `model`(챗봇). `text` 는 1~500자.
- 틀리면 `422`.

머리글(둘 다 선택):

- `Authorization: Bearer <구글 로그인 토큰>` — 로그인한 사람만 AI 를 씁니다. 없거나 틀리면 로그인 안 한 사람으로 봅니다(401 을 내지 않음).
- `X-Gemini-Key: <본인 키>` — 무료 횟수를 다 쓴 뒤 본인 AI Studio 키로 묻습니다. 영문·숫자·`_-.` 20~200자, 틀린 모양이면 `422`. **서버는 이 키를 저장하지도, 기록에 남기지도 않습니다.** 화면은 키를 기기에만 보관합니다.

누가 AI 를 쓰나 (위에서부터 먼저 맞는 것):

| 경우 | 답 | `usage.key_source` |
|---|---|---|
| `X-Gemini-Key` 있음 (로그인 안 해도 됨) | 본인 키로 AI (무료 횟수 안 줄어듦) | `user` |
| 로그인 안 함 | 낱말 찾기(`rule`) + 로그인 안내 | `none` |
| 로그인 + 무료 남음(1인 3번) | 서버 키로 AI, AI 가 답했을 때만 1번 줄어듦 | `server` |
| 로그인 + 무료 다 씀, 또는 서버 키의 오늘 전체 한도(`CHAT_SERVER_DAILY_LIMIT`, 기본 200) 다 참 | 낱말 찾기 + 키 입력 안내 | `none` |

- 같은 사람(로그인)·같은 IP(로그인 안 함)는 **1분에 10번**까지. 넘으면 `429` (`detail` 에 안내 글).
- 사용 기록은 `chat_usage` 표에 한 줄씩(누가·어떤 키·ai/rule·시각). 질문 글과 키는 적지 않습니다. 표가 없거나 읽지 못하면 서버 키는 쓰지 않고(무료 횟수를 셀 수 없어서) 낱말 찾기로 답합니다.

응답:

```json
{
  "mode": "ai",
  "reply": "김녕해수욕장은 수심이 얕아 아이와 놀기 좋아요. 오늘 제주시 앞바다는 파도 0.6m로 잔잔한 편이에요.",
  "conditions": ["아이랑", "해수욕"],
  "spots": [ Spot, ... ],
  "usage": { "logged_in": true, "key_source": "server", "free_total": 3, "free_left": 2, "notice": null }
}
```

- `usage.free_left`: 남은 무료 횟수. 로그인 안 했거나 셀 수 없으면 `null`.
- `usage.notice`: 화면이 답 아래에 보여 줄 안내(로그인하세요 · 무료를 다 썼어요, 키를 넣어 주세요 · 넣은 키를 쓸 수 없어요 등). 없으면 `null`.

- `conditions` 는 마지막 질문에서 **정해 둔 낱말**로 알아들은 조건입니다. 화면은 `#아이랑 #해수욕` 처럼 보여 줍니다. 알아들은 것이 없으면 빈 목록.
  - 누구랑: 남자친구·여자친구·애인·데이트 → 연인과, 엄마·아빠·부모님 → 부모님과, 아이·애들·아기 → 아이랑, 가족 → 가족과, 친구 → 친구와
  - 뭐할 때: 드라이브·해안도로, 물놀이, 해수욕·수영, 산책·걷기, 스노쿨링·스노클링, 해녀, 낚시, 카약·배 타, 계곡
  - 위치: 서쪽·서부, 동쪽·동부, 제주시, 서귀포 / 물: 담수·민물·용천수, 해수·바닷물
- 조건이 있으면 서버가 먼저 조건에 맞는 명소를 고르고, `spots` 는 그 안에서만 옵니다(AI 를 쓸 때도 같음). 딱 맞는 곳이 없으면 물 → 누구랑 → 시 → 쪽 순서로 조건을 하나씩 빼고 찾고, `reply` 에 뺀 조건을 적습니다. 뭐할 때는 빼지 않습니다.

- `mode`: `ai`(Gemini 가 답함) 또는 `rule`(키가 없거나 Gemini 가 응답하지 않아 낱말 찾기로 답함). 화면은 `rule` 일 때 "간단 답변" 표시를 붙입니다.
- `spots` 는 답에서 추천한 명소(0~3곳)입니다. **DB 에 있는 명소만** 오고, AI 가 지어낸 곳은 버립니다. 화면은 상세 화면으로 가는 카드로 보여 줍니다.
- 챗봇이 하는 일
  1. 조건(지역·아이와·스노쿨링·주차·체험 등)에 맞는 명소 추천 — 목록에 있는 곳만
  2. 오늘 바다(날씨·바람·파도·물때) 질문에 예보로 답하기 — 예보를 못 받으면 "지금은 예보를 볼 수 없다"고 말함
  3. 안전·준비물 질문에 답하고, 위험하면 들어가지 말라고 말하기 (응급은 119 · 해양경찰 122)
  4. 물놀이·제주 바다와 상관없는 질문은 정중히 돌려보내기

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

## 관리자 (my-jeju)

- 모든 `/admin/...` 주소는 로그인이 필요합니다. 토큰이 없거나 틀리면 `401`, 로그인했지만 서버 환경 변수 `ADMIN_EMAILS`(쉼표로 구분)에 없는 이메일이면 `403`.
- 화면에서 관리자 메뉴를 숨기는 것은 편의일 뿐이고, 막는 일은 서버가 합니다. 화면은 `GET /admin/spots?size=1` 이 `200` 이면 관리자 메뉴를 보여 줍니다.
- 지우는 주소는 없습니다. 숨기기(`hidden: true`)는 DB 에 남기고, `hidden: false` 로 다시 보이게 할 수 있습니다.

### AdminSpot

`Spot` 의 모든 칸 + 아래 두 칸.

```json
{ "...Spot 의 칸...": "", "hidden": false, "updated_at": "2026-12-07T03:00:00+00:00" }
```

### GET /admin/spots

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `협재` | 찾을 말. `GET /spots` 의 `q` 와 같은 칸에서 찾습니다 |
| `hidden` | `true` / `false` | `true` = 숨긴 곳만, `false` = 보이는 곳만, 없으면 모두 |
| `cursor` | `20` | 앞 응답의 `next_cursor`. 빼면 처음부터 |
| `size` | `20` | 한 번에 받을 개수(1~50, 기본 20) |

응답: `{ "items": [ AdminSpot, ... ], "total": 70, "size": 20, "next_cursor": 20 }` (id 순, 커서 방식은 `GET /spots` 와 같음. 화면은 "더 보기"로 이어 붙입니다)

### POST /admin/spots

요청(필수: `title`, `category`, `area`, `side`. 나머지는 빼면 기본값):

```json
{
  "title": "새 해변", "category": "해변", "area": "제주시", "side": "서쪽",
  "address": "제주특별자치도 제주시 ...", "lat": 33.45, "lng": 126.30,
  "one_liner": "한 줄 소개", "overview": "설명",
  "level": "beginner", "official_beach": false,
  "theme_tags": ["해수욕"], "companions": ["가족과"], "purposes": ["해수욕"], "water_type": "해수",
  "has_parking": true, "has_toilet": null, "has_shower": null, "has_store": null, "amenity_note": "",
  "image_url": "https://...", "image_credit": "저작자 · 라이선스", "image_source_url": "https://..."
}
```

→ `201` AdminSpot (`hidden: false`)

- 고를 수 있는 값: `category`·`area`·`level`·`theme_tags` 는 `GET /meta` 의 목록, `side` 는 서쪽·동쪽, `companions`·`purposes`·`water_type`(또는 `null`)은 `GET /meta` 의 목록. 밖의 값이면 `422`.
- 글자 길이: `title` 1~60, `address`·`one_liner` 120, `overview` 2000, `amenity_note` 200. 좌표는 제주 근처(위도 32.5~34.5, 경도 125.5~127.5)만.
- `image_url` 은 `https://...` 또는 `/photos/파일.jpg`. `image_source_url` 은 `https://...`.

### PATCH /admin/spots/{id}

보낸 칸만 고칩니다(POST 의 칸 + `hidden`). → `200` AdminSpot

- 숨기기 `{ "hidden": true }`, 다시 보이기 `{ "hidden": false }`
- 보낸 칸이 없으면 `400`, 없는 명소면 `404`, 선택지 밖의 값이면 `422`.
- `title`·`category`·`area`·`side`·`level`·목록 칸·`official_beach`·`hidden` 은 `null` 로 보낼 수 없습니다(`422`). 좌표·사진·출처·편의시설·`water_type` 은 `null` 로 지울 수 있습니다.
