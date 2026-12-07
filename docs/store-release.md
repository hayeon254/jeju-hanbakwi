# 앱 스토어에 올리기 — 구글 플레이 · 앱 스토어

윤슬 제주 앱(Flutter, `app/`)을 스토어에 올리는 순서입니다. **2026-12-04 기준**으로 확인한 조건이며, 비용·규칙은 자주 바뀌니 올리기 전에 맨 아래 출처에서 한 번 더 확인하세요.

## 한눈에 비교

| | 구글 플레이 (안드로이드) | 앱 스토어 (iOS) |
|---|---|---|
| 개발자 등록 | Google Play Console 계정 | Apple Developer Program |
| 비용 | **25달러, 한 번만** | **99달러, 해마다** |
| 필요한 컴퓨터 | 윈도우 PC 로 됨 (지금 이 PC) | **Mac + Xcode 26 이상** (윈도우로는 빌드·업로드 불가) |
| 신원 확인 | 신분증·연락처 확인 | Apple 계정 2단계 인증, 신원 확인 |
| 올리는 파일 | `.aab` (앱 번들) | `.ipa` (Xcode 또는 Transporter 로 업로드) |
| 꼭 맞춰야 할 버전 | **Android 16 (API 36) 이상을 목표로** 빌드 — 지금 Flutter 3.50 기본값이 36 이라 이미 맞음 | **Xcode 26 · iOS 26 SDK 이상**으로 빌드 |
| 처음 출시 전 조건 | **개인 계정은 비공개 테스트 12명 이상 × 14일 연속** 뒤에야 정식 출시 신청 가능 (회사 계정은 면제) | TestFlight 테스트는 선택. 심사는 보통 며칠 |
| 개인정보 | 처리방침 주소 + "데이터 보안" 양식 | 처리방침 주소 + "앱 개인정보(영양 라벨)" |

## 먼저 정할 것 (두 스토어 공통)

| 항목 | 지금 값 | 할 일 |
|---|---|---|
| 앱 고유 이름(패키지 · Bundle ID) | `com.goldmagnet.jeju_hanbakwi` | **한 번 올리면 바꿀 수 없습니다.** 내 것으로 정해 바꿉니다(예: `kr.내도메인.yunseul`). `app/android/app/build.gradle.kts` 의 `namespace`·`applicationId` 두 곳 |
| 앱 이름 | 윤슬 제주 | 그대로 |
| 버전 | `1.0.0+1` (`app/pubspec.yaml`) | 올릴 때마다 `+` 뒤 숫자를 1씩 올립니다(같은 번호는 다시 못 올림) |
| 개인정보 처리방침 주소 | https://jeju-water-flax.vercel.app/privacy | 스토어 양식에 그대로 적습니다 |
| 문의처 | `BRAND.privacyContact` = "운영자 연락처 준비 중" | 이메일 등 진짜 연락처로 바꿉니다(`web/src/lib/brand.ts`). 스토어도 연락용 이메일을 요구합니다 |
| 서버 주소 | `app/env.json` 의 `API_URL` | 배포 서버 `https://jeju-water-api-sand.vercel.app` 인지 확인 |

## 안드로이드 — 구글 플레이

### 1) 개발자 계정 만들기

1. https://play.google.com/console 에서 구글 계정으로 가입합니다.
2. 계정 종류: **개인**(혼자) 또는 **조직**(사업자). 개인은 아래 5)의 테스트 조건이 붙습니다.
3. 등록비 25달러를 결제하고 신원 확인(신분증·전화번호)을 마칩니다. 확인에 며칠 걸릴 수 있습니다.

### 2) 출시용 서명 열쇠 만들기 (처음 한 번)

스토어에 올리는 앱은 내 열쇠로 서명해야 합니다. **열쇠 파일과 비밀번호를 잃어버리면 업데이트가 어려우니** 안전한 곳에 따로 백업하세요. git 에는 절대 올리지 않습니다(`.jks`, `key.properties` 는 이미 무시 목록에 있음).

PowerShell 에서 (Android Studio 에 든 `keytool` 사용):

```powershell
New-Item -ItemType Directory -Force $HOME\keys
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore $HOME\keys\yunseul-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

비밀번호와 이름 등을 물으면 직접 넣습니다. 그다음 `app/android/key.properties.example` 을 `app/android/key.properties` 로 복사해 경로와 비밀번호를 채웁니다.

> `key.properties` 가 없으면 release 빌드가 멈춥니다(debug 열쇠로 서명된 앱이 퍼지는 것을 막으려고). 연습용으로 꼭 필요하면 PowerShell 에서 `$env:ALLOW_DEBUG_SIGNING = "1"` 을 켠 뒤 빌드합니다. 그 파일은 스토어에 올릴 수 없습니다.

### 3) 앱 번들 만들기

```powershell
cd app
flutter build appbundle --release --dart-define-from-file=env.json
```

결과: `app/build/app/outputs/bundle/release/app-release.aab`

### 4) Play Console 에 앱 만들고 정보 채우기

**앱 만들기**에서 이름·기본 언어(한국어)·앱/게임(앱)·무료를 고른 뒤, 대시보드의 할 일을 차례로 채웁니다.

| 항목 | 넣을 것 |
|---|---|
| 스토어 등록정보 | 짧은 설명(80자), 자세한 설명(4000자), 아이콘 512×512 PNG, 그래픽 이미지 1024×500, 휴대폰 스크린샷 2장 이상 |
| 개인정보처리방침 | https://jeju-water-flax.vercel.app/privacy |
| 앱 액세스 | 로그인 없이 모든 기능 사용 가능 |
| 광고 | 광고 없음 |
| 콘텐츠 등급 | 설문에 답하면 등급이 나옵니다(폭력·도박 등 없음) |
| 타깃 연령 | 13세 이상 등으로 고릅니다(어린이 대상이면 규칙이 훨씬 엄격해짐) |
| 데이터 보안 | 아래 표 참고 |

**데이터 보안 양식에 적을 내용 (지금 앱 기준)**

| 질문 | 답 |
|---|---|
| 사용자 데이터를 수집·공유하나요? | 예 — 윤슬 도우미에 쓴 **질문 글**을 서버로 보내고, AI 답을 만들 때 Google(Gemini)로 보냄 |
| 저장하나요? | 아니요 — 답을 만드는 데만 쓰고 저장하지 않음(일시적 처리) |
| 전송 중 암호화 | 예 (https) |
| 내 Gemini 키 | 폰 안에만 암호화 저장, 서버에 저장하지 않음 → 수집 아님 |
| 위치·연락처·사진 등 | 수집하지 않음 |
| 삭제 요청 방법 | 앱에 계정이 없어 해당 없음 (웹 로그인 계정은 처리방침의 문의처로) |

### 5) 비공개 테스트 (개인 계정은 필수)

2023-11-13 뒤에 만든 **개인 계정**은 정식 출시 전에 **테스터 12명 이상이 14일 연속** 비공개 테스트에 참여해야 합니다.

1. **테스트 > 비공개 테스트**에서 트랙을 만들고 `.aab` 를 올립니다.
2. 테스터 구글 계정(이메일) 목록을 넣고, 참여 링크를 보내 설치하게 합니다.
3. 14일 동안 빠지지 않게 하고, 실제로 앱을 열어 써 달라고 부탁합니다.
4. 14일이 지나면 대시보드에서 **프로덕션 액세스 신청** → 질문에 답합니다.

### 6) 정식 출시

**프로덕션**에 같은 `.aab`(또는 버전을 올린 새 파일)를 올리고 **검토를 위해 보내기**를 누릅니다. 심사는 보통 며칠, 처음엔 더 걸릴 수 있습니다.

## iOS — 앱 스토어

이 저장소에는 아직 `app/ios/` 폴더가 없습니다. **Mac 이 있어야** 아래를 할 수 있습니다.

### 1) 준비

1. Mac 에 Xcode 26 이상과 Flutter 를 설치하고 이 저장소를 받습니다.
2. https://developer.apple.com/programs/ 에서 Apple Developer Program 에 가입합니다(연 99달러, 신원 확인).
3. iOS 폴더를 만듭니다.

   ```bash
   cd app
   flutter create --platforms=ios .
   ```

4. `open ios/Runner.xcworkspace` 로 Xcode 를 열고 **Runner > Signing & Capabilities** 에서 Team 을 고르고, Bundle Identifier 를 안드로이드와 같은 내 고유 이름으로 정합니다. "Automatically manage signing" 을 켭니다.
5. **Info** 에서 Display Name 을 `윤슬 제주` 로 바꿉니다.

### 2) 빌드와 업로드

```bash
flutter build ipa --release --dart-define-from-file=env.json
```

결과 `build/ios/ipa/*.ipa` 를 **Transporter** 앱(맥 앱스토어에서 무료)으로 끌어다 올리거나, Xcode 의 **Product > Archive > Distribute App** 으로 올립니다.

### 3) App Store Connect 에서 정보 채우기

https://appstoreconnect.apple.com 에서 **나의 앱 > +** 로 앱을 만들고:

| 항목 | 넣을 것 |
|---|---|
| 개인정보 처리방침 URL | https://jeju-water-flax.vercel.app/privacy |
| 앱 개인정보 | 위 "데이터 보안" 표와 같은 내용(사용자 콘텐츠: 질문 글, 추적 안 함) |
| 스크린샷 | 6.9인치(또는 6.5인치) 아이폰 화면 |
| 연령 등급 | 설문으로 정해짐 |
| 심사 메모 | 로그인 없이 모든 기능을 쓸 수 있다고 적어 둡니다 |

TestFlight 로 먼저 내 폰에서 확인한 뒤 **심사에 제출**합니다.

### 알아 둘 심사 규칙

- 앱이 웹사이트를 감싸기만 하면 거절될 수 있습니다(최소 기능). 이 앱은 Flutter 화면이라 괜찮습니다.
- 지금 앱에는 로그인이 없습니다. **나중에 앱에 구글 로그인을 넣으면** ① Apple 로 로그인(Sign in with Apple) 같은 대안 로그인과 ② 앱 안에서 계정 삭제 기능이 필요해집니다.

## 스토어별로 다시 확인할 곳 (출처)

- 구글 플레이 목표 API 수준: https://developer.android.com/google/play/requirements/target-sdk
- 구글 플레이 개인 계정 테스트 조건: https://support.google.com/googleplay/android-developer/answer/14151465
- 구글 플레이 데이터 보안 양식: https://support.google.com/googleplay/android-developer/answer/10787469
- Apple Developer Program 비용: https://developer.apple.com/programs/whats-included/
- 앱 스토어 업로드 SDK 조건: https://developer.apple.com/news/upcoming-requirements/
- 앱 스토어 심사 지침: https://developer.apple.com/app-store/review/guidelines/
