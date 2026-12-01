# 제주 물놀이 명소 자료 — 어디서 확인했나

데이터: [`supabase/seed_water_spots.sql`](../supabase/seed_water_spots.sql) (27곳) · 칸 정의: [`003_water_spots.sql`](../supabase/migrations/003_water_spots.sql) · [`004_search_count.sql`](../supabase/migrations/004_search_count.sql)
확인한 날: 2026-12-01

## 공공 자료

- **한국관광공사 TourAPI**: 이름·주소·좌표(WGS84)·문의 전화·시설을 확인했습니다. TourAPI 를 날마다 옮겨 싣는 미러 페이지(ktriptips.com)를 읽었고, 각 명소의 `info_url` 이 그 페이지입니다.
  - 법환포구·세기알해변은 소수점 4자리 좌표라 10m 안팎 차이가 날 수 있습니다.
  - 세화해변은 한국어 TourAPI 자료를 찾지 못해 영문 TourAPI 자료를 썼고, 번지가 없어 "세화길 일대"로 적었습니다.
  - 돈내코(원앙폭포)는 바다가 아닌 계곡이라 종류를 "계곡"으로 두었습니다. 좌표는 TourAPI 값(33.30050, 126.58200)입니다.
  - 해녀·카약 체험 5곳(하도어촌체험마을·도시해녀·한담해변 투명카약·귀덕바다투명카약·쇠소깍)은 TourAPI 관광지·레포츠 자료로 확인했고 종류는 "물놀이 체험"입니다. 요금·운영 시간은 업체 사정으로 바뀔 수 있고, 쇠소깍은 소수점 4자리 좌표, 도시해녀는 전화가 자료에 없어 비워 두었습니다. 구엄어촌체험마을은 투명카약 요금·운영 여부가 자료에 없어 카약이 아닌 **낚시 체험**(선상낚시·구멍낚시·바릇잡이, 요금은 TourAPI 자료)으로만 넣었습니다.
  - 신양섭지해수욕장은 TourAPI 주소(섭지코지로 107)와 다른 사이트 주소(섭지코지로 88)가 엇갈립니다. TourAPI 값을 썼습니다.
- **지정 해수욕장**: TourAPI 에는 지정 여부 칸이 없습니다. 제주도 지정 해수욕장 12곳 보도(협재·금능·곽지·이호테우·삼양·함덕·김녕·월정·중문색달·화순금모래·신양섭지·표선)로 확인했습니다. 12곳 모두 우리 자료에 있습니다.
- **개장 기간**: 보도마다 날짜가 달라(2026년 6월 24일~9월 6일이라는 보도와 8월 31일 폐장이라는 표가 함께 있음) "6월 말~8월 말 무렵 개장 (해마다 제주도가 공고)"으로 적었습니다.
- **많이 찾는 순서**: [한국관광 데이터랩](https://datalab.visitkorea.or.kr) "인기 관광지 Top100"(제주시·서귀포시)의 T map 내비게이션 목적지 검색 건수, 2025년 1~12월 합계입니다(`search_count`). 26곳 중 16곳이 Top100 안에 있고, 나머지는 그해 100위(제주시 8,091건·서귀포시 8,929건)보다 적어 값이 없습니다(null). 웹 검색량이 아니라 내비 목적지 검색이라는 점에 주의하세요. 홈 화면에도 출처를 적었습니다.
- 쓰지 못한 것: 공공데이터포털의 해양수산부 해수욕장 정보 오픈 API(15058519)는 인증키가 필요하고, 해수욕장 좌표·개장 일정 파일(15148911, 15148173)은 내려받아야 해서 아직 쓰지 않았습니다. 키를 받거나 파일을 내려받으면 좌표와 개장일을 더 정확히 맞출 수 있습니다.

## 공공 자료에 없는 것

- **도리빨**(대포연대 아래): TourAPI·공공데이터포털·비짓제주에서 찾지 못했습니다. 잡지 기사(얼루어 코리아, 2024-07-23)를 참고했고 **좌표는 비워 두었습니다**(지도에 나오지 않음).
- **수심·난이도·일부 주의 사항**은 안내용 예시 값입니다. 화면에도 이 점을 밝힙니다.

## 꼭 알려야 할 안전 정보 (자료에 있던 것)

- 황우지해안: 낙석 위험으로 서귀포시가 출입 제한을 알린 적이 있습니다.
- 금능해수욕장: 입구 모래에 부서진 조개껍데기가 섞여 있어 아쿠아슈즈가 필요합니다.
- 중문색달해수욕장: 파도가 잦고 높으며, 날씨에 따라 출입이 통제될 수 있습니다.
- 논짓물: 둑 바깥 바다는 파도가 셀 수 있습니다.

## 사진

[위키미디어 공용](https://commons.wikimedia.org)의 공개 라이선스 사진입니다(`web/public/photos/`). CC BY · CC BY-SA 는 저작자와 라이선스를 표시해야 해서, 화면의 모든 사진에 "사진: 저작자 · 라이선스" 를 적고 상세 화면에 원본 링크를 둡니다.

| 파일 | 명소 | 저작자 | 라이선스 | 원본 |
|---|---|---|---|---|
| `gwakji.jpg` | 곽지해수욕장 | Jeong seolah | CC0 | [보기](https://commons.wikimedia.org/wiki/File:Gwakji_Beach_in_Jeju_Island,_2022.jpg) |
| `hyeopjae.jpg` | 협재해수욕장 | Lcarrion88 | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Hyeopjae_Beach_Scenery.jpg) |
| `hamdeok.jpg` | 함덕해수욕장 | Hong Da Hyeon | CC0 | [보기](https://commons.wikimedia.org/wiki/File:Hamdeok_Beach.jpg) |
| `iho.jpg` | 이호테우해수욕장 | Grapesurgeon | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Iho_Tewoo_Beach_05.jpg) |
| `woljeong.jpg` | 월정리해수욕장 | Sgroey | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Jeju_woljeongri_beach_2.jpg) |
| `sehwa.jpg` | 세화해변 | Bohyunlee | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:%EC%84%B8%ED%99%94%ED%95%B4%EC%88%98%EC%9A%95%EC%9E%A52.JPG) |
| `udo.jpg` | 우도 산호해변(서빈백사) | Integral | CC BY-SA 2.0 KR | [보기](https://commons.wikimedia.org/wiki/File:Red_algal_nodule_beach.JPG) |
| `pyoseon.jpg` | 표선해수욕장 | Jocelyndurrey | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:%ED%91%9C%EC%84%A0%ED%95%B4%EB%B9%84%EC%B9%98%ED%95%B4%EB%B3%80_(1).jpg) |
| `jungmun.jpg` | 중문색달해수욕장 | Jisoo-U | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Jungmun_Beach_2.jpg) |
| `gimnyeong.jpg` | 김녕해수욕장 | Bohyunlee | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:%EA%B9%80%EB%85%95%EC%84%B1%EC%84%B8%EA%B8%B0%ED%95%B4%EB%B3%80.JPG) |
| `geumneung.jpg` | 금능해수욕장 | Jeju Olle Foundation | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Jeju_Olle_Route_14_(2).jpg) |
| `samyang.jpg` | 삼양해수욕장 | Grapesurgeon | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Samyang_Beach_01.jpg) |
| `sinyang.jpg` | 신양섭지해수욕장 | Grapesurgeon | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Sinyang_Seopji_Beach_01.jpg) |
| `hero-yunseul.jpg` | 홈 첫 인사 배경(윤슬) | Dmddo | CC0 | [보기](https://commons.wikimedia.org/wiki/File:%EB%B0%94%EB%8B%A4%EC%99%80_%EB%93%B1%EB%8C%80%EC%99%80_%EC%9C%A4%EC%8A%AC.jpg) — 제주가 아닌 바다(부산 추정). 등대가 나오지 않게 오른쪽 윤슬 부분만 잘라 씀 |
| `donnaeko.jpg` | 돈내코 (원앙폭포) | SEUNGMIN WOO | CC BY-SA 3.0 | [보기](https://commons.wikimedia.org/wiki/File:%EC%A0%9C%EC%A3%BC_%EB%8F%88%EB%82%B4%EC%BD%94_%EC%9B%90%EC%95%99%ED%8F%AD%ED%8F%AC.jpg) |

구글 이미지 검색에 나오는 사진은 대부분 저작권이 있어 쓰지 않았습니다. 자유 이용 허락(CC0 · CC BY · CC BY-SA)이 있는 사진만, 그 장소를 찍은 것이 확인될 때만 넣었습니다.
판포포구 · 법환포구 · 도리빨 · 세기알해변 · 황우지해안 · 논짓물 · 화순금모래해수욕장은 맞는 사진을 찾지 못해 "사진 준비 중" 그림이 나옵니다. (도리빨·세기알은 근처 다른 곳 사진만 있어 헷갈리지 않게 넣지 않았습니다) `web/public/photos/` 의 다른 사진(용머리해안·송악산·수월봉)은 지금 명소 목록에 없는 곳이라 쓰지 않습니다.
