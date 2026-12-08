# 윤슬 제주 — 반짝이는 제주 바다 물놀이 길잡이

에메랄드빛 해변부터 해녀·카약·낚시 체험까지, 제주 바다에서 놀기 좋은 곳을 골라 보여 주는 서비스입니다.
(윤슬: 햇빛이나 달빛에 비쳐 반짝이는 잔물결)

```
web (Next.js) ─┐
               ├─▶ api (FastAPI) ─▶ Supabase (DB · 구글 로그인)
app (Flutter) ─┘                  ├▶ Gemini (윤슬 도우미 AI 답)
                                  └▶ Open-Meteo (오늘 바다 상태)
```

## 목차

1. [제출물 — 포트폴리오 · 영상 · 배포 주소](#제출물--포트폴리오--영상--배포-주소)
2. [기능 소개](#기능-소개)
3. [폴더 구성](#폴더-구성)
4. [지키는 규칙](#지키는-규칙)
5. [처음 실행하기](#처음-실행하기) — DB · 서버(api) · 웹(web) · 앱(app)
6. [VS Code 에서 작업하기](#vs-code-에서-작업하기)
7. [문서](#문서)

## 제출물 — 포트폴리오 · 영상 · 배포 주소

| 번호 | 무엇 | 어디 |
|---|---|---|
| 1 | 포트폴리오 PPT | [portfolio/yunseul_portfolio.pptx](portfolio/yunseul_portfolio.pptx) (13장 · 바다를 즐기는 다섯 가지 방법) · 기획: [스토리 가이드라인](portfolio/story-guide.md) |
| 2 | 기능 소개 영상 | [portfolio/yunseul_intro.mp4](portfolio/yunseul_intro.mp4) (2분 26초 · 720p · 약 17MB · 다섯 가지 방법 + 배포 사이트 실제 화면 녹화(로그인 없이, 키·이메일 안 보임) · 자막 + 한국어 기계 음성) |
| 3 | Vercel 배포 주소와 QR 코드 | 웹 <https://jeju-water-flax.vercel.app> · 서버 <https://jeju-water-api-sand.vercel.app/docs> · [QR 그림](portfolio/qr_web.png) |
| 4 | 발표 PPT | [portfolio/yunseul_presentation.pptx](portfolio/yunseul_presentation.pptx) (7장 · 왜 → 시연 → 구조 → 내가 한 일 → 막힌 것 → 다음 계획, 장마다 발표자 메모) |
| 5 | 발표 영상 | [portfolio/yunseul_presentation.mp4](portfolio/yunseul_presentation.mp4) (2분 58초 · 720p · 약 7MB · 발표 PPT + 웹·앱 실제 화면 시연 · 자막 + 한국어 기계 음성) |
| 6 | 발표 준비 · 노션 글 | [발표 대본 · 예상 질문](portfolio/presentation-guide.md) · [노션 페이지 글](portfolio/notion-page.md) |

휴대폰 카메라로 찍으면 웹으로 갑니다.

<img src="portfolio/qr_web.png" alt="윤슬 제주 웹으로 가는 QR 코드" width="180">

## 기능 소개

| 화면 | 하는 일 |
|---|---|
| 홈 | 검색 · 테마 고르기, 오늘의 제주 바다(Open-Meteo), 지도, 많이 찾는 곳 10곳 |
| 명소 찾기 (`/spots`) | 물놀이 명소 26곳 + 해안 드라이브 10곳을 지역·테마·검색어로 찾기, 지도에 표시 |
| 명소 상세 (`/spots/[id]`) | 주소·전화·편의 시설·수심·난이도·주의 사항, 사진 |
| 윤슬 도우미 (`/chat`) | "친구랑 서귀포에서 스노쿨링"처럼 물으면 우리 명소 목록 안에서 골라 주는 챗봇. 본인 Gemini 키를 넣으면 로그인 없이 AI 답, 구글 로그인하면 AI 답 3번 무료, 그 밖에는 낱말 찾기로 간단히 답함 |
| 안전 (`/safety`) | 물놀이 안전 수칙과 신고 번호(119 · 바다 사고 122) |

앱(Flutter)도 같은 서버를 불러 같은 화면(홈 · 찾기 · 상세 · 도우미 · 안전)을 보여 줍니다.

## 폴더 구성

| 폴더 | 내용 |
|---|---|
| `api/` | 서버 (FastAPI). 화면이 부르는 모든 주소 |
| `web/` | 웹 화면 (Next.js, Tailwind) |
| `app/` | 앱 화면 (Flutter) |
| `supabase/` | DB 만들기 SQL(`migrations/`)과 명소 데이터(`seed_*.sql`) |
| `dev/` | 내 PC 연습용 DB (Docker) |
| `docs/` | 설계·API·디자인·배포 문서 |
| `portfolio/` | 포트폴리오 PPT · 소개 영상 · 발표 PPT · 발표 영상 · 발표 대본 · 노션 글 · QR 그림 |

## 지키는 규칙

1. 화면(web, app)은 DB·AI·외부 API 를 직접 부르지 않고 **서버(api)를 거칩니다**.
2. 로그인만 예외: 화면에서 Supabase 로 구글 로그인을 하고, 받은 토큰을 서버가 확인합니다.
3. 비밀 키는 `api/.env` 에만 둡니다. `.env`, `.env.local`, `env.json` 은 git 에 올리지 않습니다.
   사용자가 넣은 본인 Gemini 키는 브라우저·폰에만 저장하고, 질문할 때만 서버로 보냅니다.

자세한 규칙은 [AGENTS.md](AGENTS.md).

## 처음 실행하기

준비물: **Node.js 22 이상, Python 3.12 이상, Flutter 3.35 이상**, Supabase 프로젝트(또는 Docker 로 띄우는 연습용 DB).
폴더는 `C:\work\jeju\jeju-hanbakwi` 처럼 **영문 경로**에 두세요. 명령은 Windows 기준입니다(macOS·Linux 는 주석).

### 한 번에 켜기 · 끄기 (Windows)

다시 열었을 때는 저장소 폴더에서 이것만 하면 서버와 웹이 켜집니다. 아래 1~3단계는 그 안에서 일어나는 일을 하나씩 하는 방법입니다.

| 할 일 | 명령 |
|---|---|
| 켜기 | `.\start.cmd` (탐색기에서 두 번 눌러도 됨) → 서버 http://localhost:8000 · 웹 http://localhost:3000 |
| 끄기 | `.\stop.cmd` (웹·서버·로컬 DB 를 끔. 데이터는 남음) |
| 상태 보기 | `powershell -ExecutionPolicy Bypass -File scripts\local.ps1 status` |
| 기록 | `.run\api.log`, `.run\web.log` (git 에 올라가지 않음) |

- 처음이면 `api\.venv`, `web\node_modules` 를 먼저 설치합니다.
- `api\.env`, `web\.env.local` 이 없으면 예시 파일을 복사해 만들고 알려 줍니다(값은 비어 있음). 값을 채운 뒤 `.\stop.cmd` → `.\start.cmd` 로 다시 켜세요.
- `api\.env` 의 `SUPABASE_URL` 이 `localhost` 면 Docker Desktop 과 연습용 DB(`dev/docker-compose.yml`)도 함께 켭니다.

### 1. DB 만들기

**진짜 Supabase** — SQL Editor 에 아래 파일을 순서대로 붙여 넣고 실행합니다.

1. `supabase/migrations/` 의 `001` ~ `005` (번호 순서대로)
2. `supabase/seed_water_spots.sql` (물놀이 명소 26곳), `supabase/seed_drive_spots.sql` (해안 드라이브 10곳)
3. `supabase/migrations/006_trip_tags.sql`, `007_chat_usage.sql`

**연습용 DB (Docker)** — 위 SQL 이 같은 순서로 자동으로 들어갑니다. 로그인은 확인할 수 없습니다.

```bash
docker compose -f dev/docker-compose.yml up -d
# 처음부터 다시 만들 때: docker compose -f dev/docker-compose.yml down -v  뒤에 다시 up
```

### 2. 서버 (api)

```bash
cd api
python -m venv .venv
.venv\Scripts\activate            # macOS·Linux: source .venv/bin/activate
pip install -r requirements-dev.txt
copy .env.example .env            # macOS·Linux: cp .env.example .env
```

`api/.env` 를 열어 값을 채웁니다. (값은 비밀 — 채팅·캡처·커밋에 넣지 않기)

| 이름 | 넣는 값 |
|---|---|
| `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` | Supabase > Project Settings > API. 연습용 DB 면 `http://localhost:54321` / `local.dev.key` |
| `GEMINI_API_KEY` | Google AI Studio 키. 비우면 도우미가 낱말 찾기로만 답함 |
| `GEMINI_MODEL`, `CHAT_SERVER_DAILY_LIMIT` | 비워 두면 기본값 |
| `ALLOWED_ORIGINS` | 서버를 불러도 되는 화면 주소(쉼표로 구분). 로컬은 `http://localhost:3000` |

```bash
python -m pytest -q               # 테스트가 모두 통과하는지 확인
uvicorn main:app --reload         # http://localhost:8000/docs 에서 주소 목록 확인
```

### 3. 웹 (web)

서버를 켠 채로 새 터미널에서:

```bash
cd web
npm install
copy .env.local.example .env.local   # macOS·Linux: cp .env.local.example .env.local
npm run dev                          # http://localhost:3000
```

`web/.env.local` 의 `NEXT_PUBLIC_API_URL` 은 서버 주소(기본 `http://localhost:8000`)입니다.
`NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` 는 구글 로그인용 공개 값이고, 비워 두면 "로그인 준비 중"으로 나옵니다.
**service_role 키는 절대 여기에 넣지 않습니다.**

고친 뒤 검사: `npm run lint`, `npx tsc --noEmit`, `npm test`, `npm run build`

### 4. 앱 (app)

```bash
cd app
flutter pub get
copy env.example.json env.json       # macOS·Linux: cp env.example.json env.json
flutter run -d chrome --dart-define-from-file=env.json
```

`env.json` 의 `API_URL`, `WEB_URL` 은 처음에 **배포 주소**로 적혀 있어서 내 PC 서버 없이도 바로 됩니다.
내 PC 서버를 쓰려면 두 값을 `""`(빈 값)로 바꾸세요. 크롬은 `localhost`, 에뮬레이터는 `10.0.2.2` 를 알아서 고릅니다.

에뮬레이터로 실행할 때:

```bash
flutter emulators                    # 만들어 둔 에뮬레이터 목록
flutter emulators --launch <이름>
flutter devices
flutter run --dart-define-from-file=env.json
```

고친 뒤 검사: `flutter analyze`, `flutter test`

## VS Code 에서 작업하기

1. VS Code 에서 **이 저장소 폴더 하나**를 엽니다(`파일 > 폴더 열기`). 오른쪽 아래 "권장 확장 설치"를 누릅니다.
2. `Ctrl+Shift+P` → `Tasks: Run Task` 에서 고릅니다. (서버는 위 2단계에서 만든 `api/.venv` 를 씁니다)

| 작업 | 하는 일 |
|---|---|
| 서버 + 웹 함께 실행 | localhost:8000 과 localhost:3000 을 한 번에 띄움 |
| 1. 서버 실행 / 2. 웹 실행 | 하나씩 띄움 |
| 검사: 서버 테스트 (pytest) | 서버 테스트 |
| 검사: 웹 (lint · 타입 · 테스트) | 고친 뒤 깨진 곳이 없는지 확인 |

## 문서

| 문서 | 내용 |
|---|---|
| [docs/architecture.md](docs/architecture.md) | 구조와 설계 (routers → services → repo) |
| [docs/api.md](docs/api.md) | 서버 주소와 응답 모양 |
| [docs/design.md](docs/design.md) | 색·글꼴·모서리 디자인 기준 |
| [docs/water-spots.md](docs/water-spots.md) | 물놀이 명소 · 해안 드라이브 데이터 |
| [docs/deploy.md](docs/deploy.md) | Supabase + Vercel 배포 안내 |
| [docs/operations.md](docs/operations.md) | 운영과 수정 |
| [docs/CHECKLIST.md](docs/CHECKLIST.md) | 기능별 확인 기록 |
| [docs/photo-credits.md](docs/photo-credits.md) | 사진 출처 |

쓰는 외부 서비스(모두 무료 등급): 한국관광공사 TourAPI 자료, Open-Meteo, OpenStreetMap, Google Gemini, Supabase, Vercel
