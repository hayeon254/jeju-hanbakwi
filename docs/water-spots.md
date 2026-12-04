# 제주 물놀이 명소 자료 — 어디서 확인했나

데이터: [`supabase/seed_water_spots.sql`](../supabase/seed_water_spots.sql) (26곳) · 칸 정의: [`003_water_spots.sql`](../supabase/migrations/003_water_spots.sql) · [`004_search_count.sql`](../supabase/migrations/004_search_count.sql)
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

- **도리빨**(대포연대 아래): TourAPI·공공데이터포털·비짓제주에서 찾지 못했고 좌표도 없어 **목록에서 뺐습니다**(2026-12-01 요청).
- **수심·난이도·일부 주의 사항**은 안내용 예시 값입니다. 화면에도 이 점을 밝힙니다.

## 꼭 알려야 할 안전 정보 (자료에 있던 것)

- 황우지해안: 낙석 위험으로 서귀포시가 출입 제한을 알린 적이 있습니다.
- 금능해수욕장: 입구 모래에 부서진 조개껍데기가 섞여 있어 아쿠아슈즈가 필요합니다.
- 중문색달해수욕장: 파도가 잦고 높으며, 날씨에 따라 출입이 통제될 수 있습니다.
- 논짓물: 둑 바깥 바다는 파도가 셀 수 있습니다.

## 사진

26곳 모두 사진이 있습니다(2026-12-02). 두 곳에서 가져왔습니다.

- **위키미디어 공용**의 공개 라이선스 사진(CC0 · CC BY · CC BY-SA): 저작자와 라이선스를 표시합니다.
- **플리커 자유 이용 사진**([Openverse](https://openverse.org) 로 찾음): 저작자와 라이선스를 표시합니다.
  - 삼양해수욕장 사진은 **CC BY-NC(비영리만 허용)** 입니다. 자유 이용 사진 중 모래와 바다가 함께 보이는 것을 사용자가 골랐고, 학습용(비영리) 결과물이라 쓸 수 있습니다. 상업적으로 쓰게 되면 다른 사진으로 바꿔야 합니다.
- **한국관광공사 TourAPI 사진**(공공누리): 각 명소의 `info_url` 페이지에 실린 사진과 사진마다 적힌 이용 조건(`cpyrhtDivCd`)을 확인했습니다.
  - 공공누리 1유형: 출처만 밝히면 자유롭게 쓸 수 있습니다.
  - 공공누리 3유형: 출처를 밝히고, **사진을 고치면 안 됩니다**. 그래서 내려받은 원본을 크기도 줄이지 않고 그대로 넣었습니다(화면에서 잘라 보이는 것은 파일을 고친 것이 아닙니다). 사진 귀퉁이의 관광공사 표시도 지우지 않습니다.

화면의 모든 사진에 "사진: 저작자 · 라이선스" 를 적고, 상세 화면에 원본 링크를 둡니다. 작은 포구·체험 장소는 위키미디어에 사진이 거의 없어 관광공사 사진을 썼고, 이미 위키미디어 사진이 있던 곳도 더 맑은 사진이 있으면 바꿨습니다.

| 파일 | 명소 | 저작자 | 라이선스 | 원본 |
|---|---|---|---|---|
| `gwakji.jpg` | 곽지해수욕장 | Jeong seolah | CC0 | [보기](https://commons.wikimedia.org/wiki/File:Gwakji_Beach_in_Jeju_Island,_2022.jpg) |
| `hamdeok.jpg` | 함덕해수욕장 | Hong Da Hyeon | CC0 | [보기](https://commons.wikimedia.org/wiki/File:Hamdeok_Beach.jpg) |
| `sehwa.jpg` | 세화해변 | Bohyunlee | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:%EC%84%B8%ED%99%94%ED%95%B4%EC%88%98%EC%9A%95%EC%9E%A52.JPG) |
| `samyang.jpg` | 삼양해수욕장 | gadgetdan | CC BY-NC 2.0 (플리커, 비영리만) | [보기](https://www.flickr.com/photos/35187642@N00/5775987654) |
| `hero-seongsan-dawn.jpg` | 홈 첫 인사 배경 (성산일출봉의 새벽 바다) | Sukkim1996 | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Sunrise_with_Seongsan_Ilchulbong.jpg) |
| `panpo.jpg` | 판포포구 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/14/2792114_image2_1.jpg) |
| `beophwan.jpg` | 법환포구 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/16/3550916_image2_1.jpg) |
| `segial.jpg` | 세기알해변 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/73/3535973_image2_1.jpg) |
| `hwangwooji.jpg` | 황우지해안 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/37/3585237_image2_1.jpg) |
| `nonjitmul.jpg` | 논짓물 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/60/2740560_image2_1.jpg) |
| `hwasun.jpg` | 화순금모래해수욕장 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/35/197735_image2_1.jpg) |
| `hado-haenyeo.jpg` | 하도어촌체험마을 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/28/2502728_image2_1.jpg) |
| `city-haenyeo.jpg` | 도시해녀 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/19/2759019_image2_1.jpg) |
| `handam-kayak.jpg` | 한담해변 투명카약 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/44/3037944_image2_1.jpg) |
| `gwideok-kayak.jpg` | 귀덕바다투명카약 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/33/3066933_image2_1.jpg) |
| `soesokkak.jpg` | 쇠소깍 (테우) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/02/3536102_image2_1.jpg) |
| `gueom.jpg` | 구엄어촌체험마을 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/09/3384809_image2_1.jpg) |
| `gimnyeong.jpg` | 김녕해수욕장 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/52/3011852_image2_1.jpg) |
| `hyeopjae.jpg` | 협재해수욕장 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/17/3096517_image2_1.jpg) |
| `geumneung.jpg` | 금능해수욕장 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/55/2877155_image2_1.jpg) |
| `iho.jpg` | 이호테우해수욕장 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/39/4096639_image2_1.jpg) |
| `woljeong.jpg` | 월정리해수욕장 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/41/3011841_image2_1.jpg) |
| `udo.jpg` | 우도 산호해변(서빈백사) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/75/3011875_image2_1.jpg) |
| `sinyang.jpg` | 신양섭지해수욕장 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/51/1617251_image2_1.jpg) |
| `pyoseon.jpg` | 표선해수욕장 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/13/3034613_image2_1.jpg) |
| `jungmun.jpg` | 중문색달해수욕장 | mia! | CC BY-SA 2.0 (플리커) | [보기](https://www.flickr.com/photos/12383598@N00/49278935547) |
| `donnaeko.jpg` | 돈내코 (원앙폭포) | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/23/1620323_image2_1.jpg) |

구글 이미지 검색에 나오는 사진은 대부분 저작권이 있어 쓰지 않았습니다. `web/public/photos/` 의 다른 사진(송악산·수월봉, 예전 용머리해안 사진)은 쓰지 않습니다. 용머리해안은 아래 "바다 체험·풍경"에서 사용자가 고른 새 사진을 씁니다.

## 바다 체험·풍경 (12곳, 2026-12-04)

데이터: [`supabase/seed_sea_spots.sql`](../supabase/seed_sea_spots.sql) — 다른 시드의 정리(delete)에 지워지지 않게 `source = 'sea'` 입니다. 배·요트·잠수함 체험은 테마 "카약·배 체험", 해녀는 "해녀 체험", 풍경 4곳(광치기해변·산방산·사계항·용머리해안)은 테마 "바다 풍경"입니다. 물에 들어가지 않는 곳(풍경 4곳과 보기만 하는 해녀 물질 시연)은 물 종류(`water_type`)를 비워 난이도·수심·안전 요원 칸을 숨깁니다. 산방산·용머리해안의 종류는 "지질 명소"입니다.

| 이름 | 종류 · 지역 | 확인한 자료 |
|---|---|---|
| 성산일출봉 해녀 물질 시연 | 물놀이 체험 · 서귀포시 | [자료](https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_300000000013390) |
| 법환해녀체험센터 | 물놀이 체험 · 서귀포시 | [자료](https://cms.seantour.com/beophwan/index.do) |
| 월정리 투명카약 | 물놀이 체험 · 제주시 | [자료](https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018444) |
| 김녕 요트투어 | 물놀이 체험 · 제주시 | [자료](http://www.gimnyeongyacht.co.kr/) |
| 서귀포 잠수함 | 물놀이 체험 · 서귀포시 | [자료](https://www.submarine.co.kr/submarine/egovSubmarineList.do) |
| 서귀포 유람선 | 물놀이 체험 · 서귀포시 | [자료](https://seogwipocruise.com/) |
| 중문 요트투어 | 물놀이 체험 · 서귀포시 | [자료](https://www.resom.co.kr/pacific/) |
| 중문 제트보트 | 물놀이 체험 · 서귀포시 | [자료](http://www.resom.co.kr/pacific/jetboat/divingzet.asp) |
| 광치기해변 | 해변 · 서귀포시 | [자료](https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018413) |
| 산방산 | 지질 명소 · 서귀포시 | [자료](https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500285) |
| 사계항 | 포구 · 서귀포시 | [자료](https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000021530) |
| 용머리해안 | 지질 명소 · 서귀포시 | [자료](https://eticket.seogwipo.go.kr/contents?bmcode=dragon) |

- 요금·운영 시간은 자주 바뀌어 넣지 않고 정보 주소로 안내합니다. 법환해녀체험센터는 공식 사이트에 체험 종료 안내가 올라온 적이 있어 "가기 전에 꼭 전화로 확인"을 주의에 넣었습니다.
- 좌표는 자료에 없으면 오픈스트리트맵 위치(대략)를 썼습니다.
- 사진은 사용자가 곳마다 번호 붙인 후보 중에서 골랐습니다(공공누리 1유형 · CC0 만). 체험 업체 사진은 모두 공공누리 3유형 이상(제한)이라, 체험하는 곳·출발하는 곳의 사진으로 대신한 곳은 괄호에 적었습니다. 1유형은 고쳐도 되어 가로 960px 이하로 줄였습니다.

| 파일 | 명소 (사진 속 장소) | 저작자 | 라이선스 | 원본 |
|---|---|---|---|---|
| `sea-seongsan-haenyeo.jpg` | 성산일출봉 해녀 물질 시연 (우뭇개해안(시연 장소)) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/74/4058174_image2_1.jpg) |
| `sea-beophwan-haenyeo.jpg` | 법환해녀체험센터 (법환포구) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/10/3550910_image2_1.jpg) |
| `sea-woljeong-kayak.jpg` | 월정리 투명카약 (월정리해변) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/93/4075293_image2_1.jpg) |
| `sea-gimnyeong-yacht.jpg` | 김녕 요트투어 (김녕해변) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/48/3011848_image2_1.jpg) |
| `sea-seogwipo-submarine.jpg` | 서귀포 잠수함 (서귀포항(출발 항구)) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/44/3550944_image2_1.jpg) |
| `sea-seogwipo-cruise.jpg` | 서귀포 유람선 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/39/3551839_image2_1.jpg) |
| `sea-jungmun-yacht.jpg` | 중문 요트투어 (대포주상절리(투어에서 보이는 곳)) | Bernard Gagnon | CC0 | [보기](https://commons.wikimedia.org/wiki/File:Daepo_Jusangjeolli_Cliff_03.jpg) |
| `sea-jungmun-jetboat.jpg` | 중문 제트보트 (중문색달해변) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/13/3552513_image2_1.jpg) |
| `sea-gwangchigi.jpg` | 광치기해변 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/98/4098398_image2_1.JPG) |
| `sea-sanbangsan.jpg` | 산방산 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/61/3536261_image2_1.jpg) |
| `sea-sagye-port.jpg` | 사계항 (형제해안도로(사계항 옆)) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/76/3552076_image2_1.jpg) |
| `sea-yongmeori.jpg` | 용머리해안 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/12/3011812_image2_1.jpg) |

## 드라이브 (해안도로 10곳, 2026-12-02)

데이터: [`supabase/seed_drive_spots.sql`](../supabase/seed_drive_spots.sql) — 물놀이 명소와 섞이지 않게 `source = 'drive'`, 종류는 "해안 드라이브", 테마는 "드라이브"입니다. 섬 둘레를 고르게 돌도록 골랐습니다.

| 이름 | 지역 · 해안 | 확인한 자료 |
|---|---|---|
| 신창풍차해안도로 | 제주시 · 서쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/2663250) |
| 용두암해안도로(용담해안도로) | 제주시 · 북쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/3061701) |
| 도두동 무지개해안도로 | 제주시 · 북쪽 | [TourAPI(영문)](https://ktriptips.com/eng/tourspot/2949197) — 좌표는 같은 자료의 불어판 |
| 하귀애월해안도로 | 제주시 · 북쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/2791501) — 좌표 소수점 4자리 |
| 조천함덕 해안도로 | 제주시 · 북동쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/2792568) |
| 월정리해안도로(김녕-오조) | 제주시 · 북동쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/2738701) |
| 종달리해안도로 (해맞이해안로) | 제주시 · 동쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/2791450) |
| 표선해안도로 | 서귀포시 · 남동쪽 | [TourAPI](https://www.ktriptips.com/kor/leisure/2704452) — 좌표 소수점 4자리 |
| 사계해안도로 | 서귀포시 · 남서쪽 | [TourAPI 여행 기사](https://www.ktriptips.com/kor/course/2717306) — 좌표가 없어 사계리 해안 공개 사진의 위치(대략)를 씀 |
| 고산일과해안도로(노을해안로) | 서귀포시 · 서쪽 | [TourAPI](https://www.ktriptips.com/kor/tourspot/2779522) |

- 소개 글은 자료를 읽고 우리 말로 다시 썼습니다. 길이·볼거리·주차는 자료에 적힌 것만 썼습니다.
- 해안 드라이브는 물에 들어가는 곳이 아니라 화면에서 난이도·수심·안전 요원 칸을 숨기고 "추천 시간"만 보여 줍니다. 지도 점은 보라색(드라이브 보라)입니다.
- 사진은 사용자가 곳마다 후보 10장(도두는 무지개 돌담 사진이 5장뿐) 중에서 골랐습니다. 공공누리 3유형은 원본 그대로 넣었습니다.

| 파일 | 해안도로 | 저작자 | 라이선스 | 원본 |
|---|---|---|---|---|
| `drive-sinchang.jpg` | 신창풍차해안도로 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/23/2665323_image2_1.jpg) |
| `drive-yongduam.jpg` | 용두암해안도로 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/90/3061690_image2_1.jpg) |
| `drive-dodu-rainbow.jpg` | 도두동 무지개해안도로 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/01/2800201_image2_1.jpg) |
| `drive-hagwi-aewol.jpg` | 하귀애월해안도로 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/44/4073544_image2_1.jpg) |
| `drive-jocheon-hamdeok.jpg` | 조천함덕 해안도로 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/87/4130887_image2_1.jpg) |
| `drive-woljeong-road.jpg` | 월정리해안도로 | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/01/3553601_image2_1.jpg) |
| `drive-seongsan-sehwa.jpg` | 종달리해안도로 (해맞이해안로) | 한국관광공사 | 공공누리 1유형 | [보기](https://tong.visitkorea.or.kr/cms/resource/33/3355633_image2_1.jpg) |
| `drive-pyoseon-road.jpg` | 표선해안도로 | 한국관광공사 | 공공누리 3유형 (변경 금지) | [보기](https://tong.visitkorea.or.kr/cms/resource/52/3528452_image2_1.jpg) |
| `drive-gosan-ilgwa.jpg` | 고산일과해안도로 | Jjw | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Suwolbong_Volcanic_Deposits.JPG) |
| `drive-sagye.jpg` | 사계해안도로 | Grapesurgeon | CC BY-SA 4.0 | [보기](https://commons.wikimedia.org/wiki/File:Sagye_Beach_02.jpg) |

- 사계해안도로: 처음 고른 관광공사 여행 기사 사진은 이용 조건(공공누리 유형)이 비어 있어 쓰지 않고, 사용자가 위키미디어 사진(9번)으로 다시 골랐습니다.
- 내비 검색 건수(`search_count`): 데이터랩 "인기 관광지 Top100"(2025년, 제주시)에 이름이 같은 해안도로가 있는 4곳만 넣었습니다 — 신창풍차해안도로 30,307 · 하귀애월해안도로 27,280 · 도두동무지개해안도로 23,563 · 용두암해안도로 8,604. 나머지 6곳은 Top100 밖이라 비워 두었습니다. "월정리해변"·"사계해수욕장"처럼 해변 이름의 건수는 도로가 아니라 해변 건수라 쓰지 않았습니다.
