# 윤슬 제주 — 앱 (Flutter)

웹(`web/`)의 화면을 그대로 옮긴 휴대폰 앱입니다. 제주 바다 물놀이 명소를 찾고, 오늘의 바다(날씨·바람·파도·물때)를 보고, 안전 수칙을 확인합니다.
강사님 샘플 앱(`main` 브랜치의 `app/`)을 가져와 `my-jeju` 서버(`/spots`, `/sea/today`)에 맞게 바꿨습니다.

## 실행 방법

```bash
flutter pub get
cp env.example.json env.json        # Windows PowerShell 은 copy 를 쓰세요
flutter run --dart-define-from-file=env.json                 # 안드로이드 에뮬레이터·연결한 폰
flutter run -d chrome --dart-define-from-file=env.json       # 크롬
```

## 설정 값 (`env.json`)

비밀 값이 아니라서 `env.example.json` 에 배포 주소를 적어 두었습니다. 그대로 복사하면 바로 됩니다.
관리자 화면(구글 로그인)을 쓰려면 `SUPABASE_URL`·`SUPABASE_ANON_KEY` 도 채웁니다. 웹의 `NEXT_PUBLIC_SUPABASE_URL`·`NEXT_PUBLIC_SUPABASE_ANON_KEY` 와 같은 공개 값입니다(비밀 키 `service_role` 은 절대 넣지 않습니다). 비워 두면 "로그인 준비 중" 안내만 나옵니다.

- `API_URL`: 서버(FastAPI) 주소. 기본은 배포 서버. 내 PC 의 서버를 쓰려면 에뮬레이터는 `http://10.0.2.2:8000`, 크롬은 `http://localhost:8000`, 실제 폰은 `http://내PC의IP:8000`.
- `WEB_URL`: 웹 주소. **명소 사진이 웹의 `web/public/photos/` 에 있어서** 사진 주소를 만들 때 씁니다(서버는 `/photos/파일.jpg` 처럼 웹 기준 경로를 줍니다).

## 검사 명령

```bash
flutter analyze   # 정적 분석
flutter test      # 단위·위젯 테스트
```

## 화면 (웹과 같은 순서)

| 탭 | 웹 주소 | 내용 |
|---|---|---|
| 홈 | `/` | 성산일출봉 새벽 사진 + 검색바 → 테마 아이콘 줄 → 오늘의 제주 바다 → 지도(번호·이름 표시) → 많이 찾는 곳 → 안전 안내 → 체험 |
| 명소 | `/spots` | 검색 · 테마 칩 · 지역 칩 → 카드 목록 ↔ 지도 전환 |
| (상세) | `/spots/[id]` | 사진(+출처) → 핵심 네 가지 → 편의시설 → 추천 대상 → 소개 → 안전 정보 → 위치 → 기본 정보(전화·출처) |
| 안전·준비물 | `/safety` | 준비물 · 물때 · 들어가지 말아야 할 때 → 물때·날씨 공식 사이트 → 응급 연락처 |

샘플에 있던 로그인 · AI 플래너 · 기업 주제 · 내 여행은 뺐습니다. `my-jeju` 서버와 웹에 없는 기능이기 때문입니다.

## 폴더 안내 (`lib/`)

화면은 "그리기"만, 상태와 데이터 불러오기는 "컨트롤러"가, 계산은 "순수 함수"가 맡습니다.

| 폴더·파일 | 하는 일 |
|---|---|
| `main.dart`, `app.dart` | 앱 시작점과 기본 틀. `app_scope.dart` 는 화면 어디서든 api·명소 목록·탭 이동을 꺼내 쓰는 통로 |
| `screens/` | 화면: 홈 · 명소 · 상세 · 안전. `home_shell.dart` 가 하단 탭(넓은 화면은 왼쪽 메뉴) |
| `controllers/` | `spots_controller`(명소 전체 + 지역·테마·검색 조건, 홈과 명소 탭이 함께 씀), `sea_controller`(오늘의 바다), `spot_detail_controller`(상세) |
| `widgets/` | 명소 카드, 지도(번호 점·범례), 오늘의 바다 카드, 사진, 링크, 상태 화면(불러오는 중·없음·오류) |
| `models/` | 서버 응답 모양: `spot.dart`(명소), `sea.dart`(오늘의 바다) |
| `api/api_client.dart` | 서버와 통하는 **유일한 문**. 화면과 컨트롤러는 http 를 직접 부르지 않음 |
| `water.dart`, `amenities.dart` | 순수 함수: 거르기·인기순·짧은 이름·꼬리표·체험 묶기 / 편의시설·추천 대상. 웹의 `lib/water.ts` · `experiences.ts` · `amenities.ts` 와 같은 규칙 |
| `safety_links.dart` | 물때·날씨 공식 사이트 주소 (웹의 `lib/safety-links.ts` 와 같음) |
| `config.dart`, `brand.dart`, `theme.dart` | 설정 값·사진 주소 만들기 / 서비스 이름·문구 / 색·모서리 (웹의 `brand.ts` · `globals.css` 와 같은 값) |

## 이걸 바꾸려면 어디를 고치나

| 바꾸고 싶은 것 | 고칠 곳 |
|---|---|
| 서비스 이름, 화면 문구 | `lib/brand.dart` (웹 `web/src/lib/brand.ts` 도 함께) |
| 색, 모서리 | `lib/theme.dart` (웹 `web/src/app/globals.css` 도 함께) |
| 테마 순서, 거르기·정렬 규칙 | `lib/water.dart` (웹 `web/src/lib/water.ts` 도 함께, 테스트는 `test/water_test.dart`) |
| 물때·날씨 링크 | `lib/safety_links.dart` |
| 새 API 메서드 | ① `docs/api.md` ② `lib/models/` ③ `lib/api/api_client.dart` ④ 컨트롤러 ⑤ `test/api_client_test.dart` |
