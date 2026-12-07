# 보안 진단 (OWASP 기준, 간단 점검)

- 진단일: 2026-12-07 · 대상 브랜치: `my-jeju` (8b46a9a)
- 기준: 웹 = OWASP Top 10 (2021/2025) · 앱 = OWASP Mobile Top 10 (2024) · 서버 = OWASP API Security Top 10 (2023)
- 방법: 코드 읽기, `git log --all -p` 전체(249개 커밋)에서 키 모양 검색, `npm audit`, `flutter pub outdated`,
  배포 주소(웹·API)에 **읽기 요청(GET/OPTIONS) 몇 번**만 보내 응답 머리글 확인. 공격성 스캔·대량 요청·로그인은 하지 않았습니다.
- **진단만 했고 코드는 고치지 않았습니다.**

## 한눈에 보기

| 심각도 | 개수 |
|---|---|
| 높음 | 0 |
| 중간 | 4 |
| 낮음 | 9 |

큰 구멍은 찾지 못했습니다. 비밀 키 유출, 권한 우회(BOLA/IDOR), SQL 주입에 해당하는 것은 없습니다.
가장 먼저 손볼 것은 **웹 보안 머리글(CSP 등) 추가**와 **릴리스 앱이 debug 열쇠로 서명되는 대비책**입니다.

## 찾은 것

| # | 심각도 | 기준 | 위치 | 내용 | 고치는 방법 |
|---|---|---|---|---|---|
| 1 | 중간 | Web A05 보안 설정 오류 | `web/next.config.ts:4` · 배포 웹 응답 | 배포 웹 응답에 `Content-Security-Policy`, `X-Frame-Options`(또는 `frame-ancestors`), `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy` 가 없습니다. HSTS 만 있습니다. 브라우저 `localStorage` 에 Gemini 키와 로그인 세션이 있어(#2) XSS 가 생기면 피해가 커지고, 다른 사이트가 화면을 iframe 으로 덮어 누르게 하는 클릭재킹도 막지 못합니다. | `next.config.ts` 에 `headers()` 를 더해 위 머리글을 모든 경로에 붙입니다. CSP 는 `default-src 'self'` 에서 시작해 API·Supabase·지도 타일 주소만 `connect-src`/`img-src` 에 더하고, `frame-ancestors 'none'` 을 넣습니다. |
| 2 | 중간 | Web A02 암호화 실패 / A04 | `web/src/lib/aiKey.ts:2`, `web/src/lib/supabase.ts:25` | 사용자 본인 Gemini 키와 Supabase 로그인 세션(토큰)이 브라우저 `localStorage` 에 평문으로 남습니다. 같은 도메인에서 스크립트가 한 번만 실행돼도 둘 다 읽힙니다. (지금 코드에는 `dangerouslySetInnerHTML` 이 없어 당장 XSS 경로는 찾지 못했습니다) | 설계상 선택이라면 화면에 "공용 PC에서는 키를 저장하지 마세요" 안내 + "이번만 쓰기(sessionStorage)" 선택지를 둡니다. #1 의 CSP 를 먼저 넣는 것이 가장 효과적입니다. |
| 3 | 중간 | Mobile M8 보안 설정 오류 / M7 바이너리 보호 부족 | `app/android/app/build.gradle.kts:50` | `key.properties` 가 없으면 **release 빌드가 debug 열쇠로 서명**됩니다. 실수로 그 APK 를 배포하면 누구나 같은 debug 열쇠로 "업데이트"를 만들 수 있습니다. 또 `isMinifyEnabled`(코드 줄이기·난독화) 설정이 없습니다. | release 에서 열쇠가 없으면 `debug` 로 넘어가지 말고 빌드를 멈추게(`throw GradleException`) 합니다. 필요하면 `isMinifyEnabled = true` + `isShrinkResources = true` 를 켭니다. |
| 4 | 중간 | API4 자원 소비 제한 없음 | `api/services/chat_limits.py:37`, `:50` | 로그인 안 한 사람의 1분 10번 제한이 **서버 메모리**에만 있어, Vercel 서버리스에서는 인스턴스가 바뀔 때마다 초기화돼 사실상 거의 막지 못합니다. 또 IP 를 `X-Forwarded-For` 첫 칸에서 읽어, 앞단이 이 머리글을 덮어쓰지 않는 환경(직접 실행 등)에서는 머리글만 바꿔 제한을 피할 수 있습니다. 서버 키는 로그인 사용자만 쓰므로 AI 비용 위험은 작지만, 본인 키 요청·낱말 찾기 요청이 DB 조회를 계속 일으킬 수 있습니다. | 배포에서는 Vercel 의 방화벽 속도 제한(Rate limit) 규칙을 `/chat` 에 겁니다. 코드에서는 Vercel 이 넣는 `x-real-ip`/`x-vercel-forwarded-for` 를 우선 쓰고, 횟수는 DB(`chat_usage`)나 외부 저장소에서 세게 바꿉니다. |
| 5 | 낮음 | API8 보안 설정 오류 | `api/main.py:25` | 배포 서버도 `http://localhost:*`, `http://127.0.0.1:*` 출처를 CORS 로 허용합니다(실제 확인: `Origin: http://localhost:5555` → 허용). 인증이 쿠키가 아닌 Bearer 토큰이고 `allow_credentials` 가 꺼져 있어 위험은 작습니다. | `allow_origin_regex` 를 개발일 때만(예: 환경 변수 `DEV_CORS=1`) 켭니다. |
| 6 | 낮음 | API9 자산 관리 부족 | `api/main.py:18` | 배포 API 의 `/docs`, `/openapi.json` 이 공개돼(200) 관리자 주소 목록·요청 모양이 그대로 보입니다. 관리자 주소는 서버에서 막혀(#권한 확인 참고) 직접 위험은 없습니다. | 교재용으로 남겨도 됩니다. 숨기려면 배포에서 `FastAPI(docs_url=None, redoc_url=None, openapi_url=None)` 로 둡니다. |
| 7 | 낮음 | Web A05 | 배포 웹 응답 | `X-Powered-By: Next.js` 머리글이 버전 단서를 줍니다. | `next.config.ts` 에 `poweredByHeader: false`. |
| 8 | 낮음 | LLM 프롬프트 주입 (API10 성격) | `api/schemas.py:182` | `/chat` 은 대화 기록을 화면이 보낸 그대로 받아, 사용자가 `role: "model"` 줄을 지어내 AI 가 "앞서 이렇게 말했다"고 믿게 할 수 있습니다. 다만 AI 답에서 추천 명소는 DB 후보 안의 번호만 남기고(`services/chat.py` `pick_spots`), 답 글은 React 가 글자로만 그려 피해는 "이상한 답 글" 정도입니다. | 현재 방어(후보 밖 번호 버리기, JSON 모양 강제, 500자·20줄 제한)를 유지합니다. 필요하면 서버가 `model` 줄 길이를 더 줄이거나 마지막 몇 줄만 씁니다(이미 `recent_turns`). |
| 9 | 낮음 | Web A03 주입(XSS) | `web/src/app/spots/[id]/page.tsx:104`, `:227` | `image_source_url`, `info_url` 을 `href` 에 그대로 넣습니다. 관리자 입력의 `image_source_url` 은 `^https://` 로 검사돼 안전하고, `info_url` 은 관리자 화면에서 고칠 수 없는 칸(공공 자료에서 받은 값)이라 지금은 위험이 없습니다. 나중에 편집 칸이 되면 `javascript:` 주소가 들어갈 수 있습니다. | 화면에서 `href` 를 넣기 전 `https://` 로 시작하는지 확인하는 작은 순수 함수(`lib/`)를 쓰거나, 서버 스키마에 같은 `pattern` 을 둡니다. |
| 10 | 낮음 | Mobile M9 안전하지 않은 저장 | `app/android/app/src/main/AndroidManifest.xml:6` | `android:allowBackup` 을 정하지 않아 기본값(true)입니다. Supabase 로그인 세션은 기본 저장소(SharedPreferences)에 있어 기기 백업에 함께 담길 수 있습니다. (Gemini 키는 `flutter_secure_storage` 로 암호화돼 괜찮습니다) | `<application android:allowBackup="false">` 또는 `dataExtractionRules` 로 세션 파일을 백업에서 뺍니다. |
| 11 | 낮음 | Web/API A06 취약 구성요소 | `web/package-lock.json` | `npm audit`: 운영 의존성 **0건**. 개발용에서 `cross-spawn` 7.0.0~7.1.0(위험 높음, Windows 명령 주입), `minimatch` 11.0.6~11.0.9(낮음). 개발 도구에만 쓰여 배포 웹에는 들어가지 않습니다. | `npm audit fix` 후 `npm run lint`/`npm test`/`npm run build` 확인. |
| 12 | 낮음 | API A06 | `api/requirements.txt:1` | 버전이 `>=` 로만 적혀 있어 배포 때마다 다른 버전이 깔릴 수 있고, `pip-audit` 가 설치돼 있지 않아 파이썬 의존성 취약점은 **확인하지 못했습니다(⏳)**. | `pip install pip-audit` 후 `pip-audit -r requirements.txt` 실행(설치는 사용자 확인 후). 배포용은 `pip freeze` 로 고정한 잠금 파일을 둡니다. |
| 13 | 낮음 | Mobile M2 공급망 | `app/pubspec.lock` | `flutter pub outdated`: 보안 공지가 걸린 패키지는 보이지 않으나 `flutter_map` 8.3.2→8.4.0, `url_launcher` 6.3.2→6.3.3 등 16개가 잠금 버전보다 새 버전이 있습니다. | `flutter pub upgrade` 후 `flutter analyze`/`flutter test`. |

## 조치 상태

| # | 상태 | 한 일 · 확인한 것 |
|---|---|---|
| 1 | ✅ 코드 · ⏳ 배포 | `web/src/lib/securityHeaders.ts`(CSP·X-Frame-Options·nosniff·Referrer-Policy·Permissions-Policy)를 `next.config.ts` 의 `headers()` 로 모든 경로에 붙임. CSP 의 connect-src 는 `NEXT_PUBLIC_API_URL`·`NEXT_PUBLIC_SUPABASE_URL`(+wss) 에서 만듦. #7 `poweredByHeader: false` 도 함께. vitest 5건 추가. 로컬 dev 서버에서 머리글 5개 확인, 홈(사진·OSM 지도 타일 24장)·목록·상세·윤슬 도우미(POST /chat)·관리자(/admin/spots) 콘솔 오류 0. ⏳ 배포 웹 머리글은 푸시 후 Vercel 배포가 끝나야 확인 가능. ⏳ 진짜 구글 로그인(Supabase 로 이동했다 돌아오기)은 로컬에 진짜 Supabase 설정이 없어 안 해 봄 — 페이지 이동은 CSP 가 막지 않아 영향이 없을 것으로 봄 |
| 2 | ✅ (Gemini 키) · 그대로 (로그인 세션) | 키 칸 아래 "이 브라우저에 계속 저장" 체크(기본 켜짐 = 예전과 같음)와 "여럿이 쓰는 컴퓨터라면 체크를 풀어 이번만 쓰세요" 안내. 풀면 `sessionStorage`(탭을 닫으면 사라짐)에 두고 localStorage 의 예전 키는 지움, 지우기는 둘 다 지움. `lib/aiKey.ts` `saveKeyTo`·`loadKeyFirst` + vitest 4건. 로컬 `/chat`: 체크를 풀고 가짜 키 저장 → session 에만 있음·local 없음, 지우기 → 둘 다 없음, 콘솔 오류 0. Supabase 로그인 세션은 supabase-js 기본 저장(localStorage)을 그대로 둠 — 바꾸면 로그인 흐름이 크게 바뀌어서, #1 의 CSP(connect-src 제한)로 새어 나갈 길을 줄이는 것으로 대신함 |
| 3 | ✅ | `build.gradle.kts`: release 결과물(packageRelease·signReleaseBundle) 직전에 `key.properties` 가 없고 `ALLOW_DEBUG_SIGNING=1` 도 없으면 빌드를 멈춤(debug 빌드·flutter run 은 그대로). `isMinifyEnabled`·`isShrinkResources` 를 분명히 켬. `flutter build apk --release`: 열쇠 없이 → 안내 문구와 함께 실패, `ALLOW_DEBUG_SIGNING=1` → app-release.apk 생성. flutter analyze 0. flutter test 105 모두 통과(막던 테스트는 4559065 에서 고침) |
| 4 | ✅ 코드(IP 읽기) · ⏳ 속도 제한(대시보드) | `client_ip(headers, host, behind_proxy)`: Vercel(`VERCEL=1` → `settings.behind_proxy`)에서는 Vercel 이 채우는 `x-vercel-forwarded-for` → `x-real-ip` → `x-forwarded-for` 순서로, 직접 실행에서는 머리글을 믿지 않고 연결한 곳(host)만 씀. pytest 114(머리글 위조 테스트 3건 포함). 로컬 서버(8001, 로컬 Supabase)에 머리글 3개를 매번 바꿔 12번 보냄 → 10번 200, 11번째부터 429. 참고: uvicorn 은 기본으로 127.0.0.1 에서 온 X-Forwarded-For 를 믿어 접속 IP 를 바꾸므로, 같은 PC 에서 시험할 땐 `--no-proxy-headers` 로 켜야 함(바깥 요청에는 영향 없음). ⏳ 서버리스라 메모리 횟수는 인스턴스마다 따로라서, **Vercel 대시보드 → Firewall → Rate Limiting 에 `/chat` 규칙(예: IP 당 1분 20번)을 사용자가 직접 추가해야 함**. 횟수를 DB 에 IP 로 남기는 방법은 개인정보(IP 보관)와 Supabase 표 변경이 필요해 이번에는 하지 않음 |

## 문제없음으로 확인한 것

| 항목 | 기준 | 확인 내용 |
|---|---|---|
| 비밀 키 유출 | A02 / M1 | 지금 파일과 `git log --all -p` 전체에서 Google API 키(`AIza…`), JWT(`eyJ…`), Supabase `sb_secret_`/`sb_publishable_`, GitHub 토큰, 개인 키 블록, `*_KEY=값` 모양을 찾았으나 **0건**. (64자리 16진수는 모두 `pubspec.lock` 의 sha256) `.env`, `env.json`, `key.properties`, `*.jks` 는 한 번도 커밋된 적이 없고 `.gitignore` 에 있습니다. |
| `NEXT_PUBLIC_` 변수 | A02 | `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` 3개뿐이고 모두 공개돼도 되는 값입니다. service_role 키는 웹·앱 코드에 없습니다. |
| 인증 | API2 | `api/auth.py:42` `get_current_user` 가 Supabase `/auth/v1/user` 로 토큰을 확인하고, 화면이 보낸 사용자 ID 는 받지 않습니다. `/chat` 은 `get_optional_user` 로 확인된 `user.id` 만 씁니다. |
| 관리자 권한 | API5 BFLA | `api/routers/admin.py:15` 라우터 전체에 `Depends(get_admin_user)`. 이메일은 Supabase 가 확인해 준 값과 `ADMIN_EMAILS` 를 비교(`auth.py:53`). 테스트(`tests/test_admin.py`)에 401/403 경우가 있습니다. |
| BOLA/IDOR | API1 | 현재 서버에 `favorites`/`trips` 를 다루는 주소·`repo.py` 함수가 **없습니다**(표만 `001_init.sql` 에 있음). 사용자별 데이터는 `chat_usage` 뿐이고, `count_chat_usage` 는 인증된 `user_id` 로만 셉니다. 나중에 즐겨찾기·일정을 만들 때 `user_id` 조건을 꼭 붙여야 합니다(AGENTS.md 규칙). |
| 지나친 칸 노출/변경 | API3 | 관리자 추가·수정은 `SpotCreate`/`SpotPatch` 로 받은 칸만 저장하고, `source`·`hidden`·`updated_at` 은 서버가 정합니다. 선택지 칸은 `constants.py` 목록 밖이면 422. 공개 `/spots` 는 숨긴 곳을 빼고 줍니다. |
| DB 주입 | API8 / A03 | `repo.py` 는 SQL 문자열을 만들지 않고 Supabase(PostgREST) 질의 함수만 씁니다. 검색어 `q` 는 `clean_query`(`services/admin_spots.py:28`)가 `,()*{}"\%:` 를 빼서 `or_()` 필터를 깨지 못하게 하고, 길이 50자 제한. |
| AI 응답 처리 | API10 | 응답을 JSON 스키마로 받고(`services/gemini.py:48` `read_reply`), 추천 번호는 DB 후보 안의 것만 남깁니다. 지어낸 장소는 버려집니다. Gemini 키는 쿼리가 아닌 머리글로 보내고 로그에 남기지 않습니다. 사용자 키는 저장하지 않고 모양(`^[A-Za-z0-9_.\-]{20,200}$`)만 검사합니다. |
| Supabase RLS | A01 | `spots`/`favorites`/`trips`/`chat_usage` 모두 RLS 켜짐, 정책 없음 → 화면의 anon 키로는 읽기·쓰기 불가. `001_init.sql:54` 에서 anon·authenticated 권한도 회수. |
| 전송 암호화 | A02 / M5 | 배포 웹·API 모두 HTTPS + HSTS(`max-age=63072000; includeSubDomains; preload`). 앱의 `usesCleartextTraffic="true"` 는 `src/debug` 매니페스트에만 있고 release(main)에는 없습니다. |
| 앱 권한 | M8 | `INTERNET`, `ACCESS_COARSE_LOCATION` 두 가지뿐. 위치는 기기 안에서 거리 계산에만 쓰고 서버로 보내지 않습니다. |
| 앱 키 저장 | M9 | 본인 Gemini 키는 `flutter_secure_storage`(Android Keystore 암호화, `app/lib/storage/key_store.dart:12`). 토큰·키를 `print`/로그로 남기는 코드 없음. |
| 로그인 딥링크 | M3 | 사용자 지정 스킴 `com.goldmagnet.jejuhanbakwi://login-callback`. supabase_flutter 기본 PKCE 흐름이라 다른 앱이 코드를 가로채도 토큰으로 바꿀 수 없습니다. |

## 확인하지 못한 것 (⏳)

- 파이썬 의존성 취약점: `pip-audit` 미설치(#12).
- Supabase 대시보드 쪽 설정(구글 로그인 허용 리디렉션 주소 목록, 이메일 확인 설정)은 저장소 밖이라 보지 못했습니다.
- Vercel 이 `X-Forwarded-For` 를 덮어쓰는지는 실제 위조 요청을 보내야 알 수 있어 시험하지 않았습니다(#4).
- iOS 설정은 저장소에 `ios/` 폴더가 없어 보지 않았습니다.
