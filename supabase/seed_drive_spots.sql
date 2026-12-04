-- seed_drive_spots.sql — 제주 드라이브(해안도로) 10곳
-- seed_water_spots.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다(같은 곳은 덮어씀).
-- 물놀이 명소(source = 'water')와 섞이지 않게 source = 'drive' 로 따로 넣습니다.
-- 그래서 seed_water_spots.sql 이 물놀이 목록을 정리할 때 이 줄들은 지우지 않습니다.
--
-- 어디서 확인했나 (2026-12-02): 이름·주소·좌표·길이·볼거리는 한국관광공사 TourAPI 자료(info_url 의 미러 페이지).
--   사계해안도로는 TourAPI 에 여행 기사(코스)만 있고 좌표가 없어, 사계리 해안 공개 사진의 좌표(소수점 4자리)를 썼습니다.
--   하귀애월·표선 해안도로도 자료의 좌표가 소수점 4자리라 10m 안팎 차이가 날 수 있습니다.
-- 많이 찾는 순서(search_count): 데이터랩 "인기 관광지 Top100" 2025년 제주시 목록에 이름이 같은 해안도로가 있는 4곳만 넣었습니다
--   (신창풍차 30,307 · 하귀애월 27,280 · 도두동 무지개 23,563 · 용두암 8,604). 나머지 6곳은 Top100 밖이라 null.
-- 해안 드라이브는 물에 들어가는 곳이 아니라 level 은 기본값(beginner)이고, 화면은 난이도·수심·안전 요원 칸을 숨깁니다.
-- 사진은 사용자가 곳마다 후보 10장 중에서 고른 것입니다(web/public/photos/drive-*.jpg, 출처는 docs/water-spots.md).

delete from public.spots where source = 'drive' and source_id not in ('sinchang', 'yongduam', 'dodu-rainbow', 'hagwi-aewol', 'jocheon-hamdeok', 'woljeong-road', 'seongsan-sehwa', 'pyoseon-road', 'sagye', 'gosan-ilgwa');

insert into public.spots
  (source, source_id, title, category, area, address, lat, lng, image_url, image_credit, image_source_url,
   overview, one_liner, theme_tags, indoor,
   coast, level, depth, activities, facilities, season, cautions, official_beach, phone, info_url, search_count,
   has_parking, has_toilet, has_shower, has_store, amenity_note)
values
  ('drive', 'sinchang', '신창풍차해안도로', '해안 드라이브', '제주시', '제주특별자치도 제주시 한경면 한경해안로 485', 33.3430957258, 126.1721252383, '/photos/drive-sinchang.jpg', '한국관광공사 · 공공누리 3유형', 'https://tong.visitkorea.or.kr/cms/resource/23/2665323_image2_1.jpg',
   '제주 서쪽 끝 바닷가를 따라 해상 풍력 발전기가 줄지어 서 있는 해안도로입니다. 하얀 풍차와 에메랄드빛 바다 너머로 차귀도가 보이고, 해 질 녘 노을이 아름다워 사진을 찍으러 많이 찾습니다. 바다 위로 난 산책로는 밀물 때 잠길 수 있습니다.',
   '하얀 풍차가 늘어선 바다를 따라 노을을 보며 달려요.', array['드라이브']::text[], false,
   '서쪽 해안', 'beginner', '', array['드라이브','노을 감상','바닷길 산책']::text[], array['주차장']::text[], '연중 (해 질 녘 추천)', array['길가에 차를 세우지 말고 주차장을 이용해요','바다 위 산책로는 밀물 때 잠겨 들어갈 수 없어요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/2663250', 30307, true, null, null, null, ''),
  ('drive', 'yongduam', '용두암해안도로', '해안 드라이브', '제주시', '제주특별자치도 제주시 서해안로 687-8 (용담이동)', 33.5155488078, 126.5120931079, '/photos/drive-yongduam.jpg', '한국관광공사 · 공공누리 3유형', 'https://tong.visitkorea.or.kr/cms/resource/90/3061690_image2_1.jpg',
   '용두암에서 도두봉까지 제주공항 북쪽 바다를 따라 약 6km 이어지는 해안도로입니다. 정식 이름은 서해안로이고 용담해안도로라고도 부릅니다. 밤에는 길가 카페와 가게 불빛으로 야경 드라이브를 즐기기 좋고, 공항과 가까워 여행 첫날이나 마지막 날에 들르기 좋습니다.',
   '공항 바로 옆 바다를 따라 낮에도 밤에도 달리기 좋아요.', array['드라이브']::text[], false,
   '북쪽 해안', 'beginner', '', array['드라이브','야경 감상','올레 17코스']::text[], array['무료 주차','화장실(용담레포츠공원)']::text[], '연중 (야경은 해 진 뒤)', array['길가에 차를 세우지 말고 주차장을 이용해요','걷는 사람·자전거가 많으니 천천히 달려요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/3061701', 8604, true, true, null, null, '화장실은 용담레포츠공원'),
  ('drive', 'dodu-rainbow', '도두동 무지개해안도로', '해안 드라이브', '제주시', '제주특별자치도 제주시 도두일동 1734', 33.5093895815, 126.4724745846, '/photos/drive-dodu-rainbow.jpg', '한국관광공사 · 공공누리 3유형', 'https://tong.visitkorea.or.kr/cms/resource/01/2800201_image2_1.jpg',
   '차가 바다로 떨어지지 않게 세운 낮은 돌담을 무지개색으로 칠해 이름이 붙은 해안도로입니다. 파란 바다와 알록달록한 담이 어우러져 사진 명소가 되었고, 공항에서 차로 10분쯤 걸립니다. 가까운 도두봉에 오르면 공항과 바다가 한눈에 보입니다.',
   '알록달록 무지개 돌담과 파란 바다가 이어지는 길이에요.', array['드라이브']::text[], false,
   '북쪽 해안', 'beginner', '', array['드라이브','사진 찍기','도두봉 산책']::text[], array['무료 주차']::text[], '연중 (아침이나 해 지기 전이 한산해요)', array['차도 옆이라 사진은 인도 쪽에서 찍어요','길가에 차를 세우지 말고 주차장을 이용해요']::text[], false, '064-740-6000', 'https://ktriptips.com/eng/tourspot/2949197', 23563, true, null, null, null, '관광공사 자료에 화장실 없음'),
  ('drive', 'hagwi-aewol', '하귀애월해안도로', '해안 드라이브', '제주시', '제주특별자치도 제주시 애월읍 구엄리', 33.4825, 126.3754, '/photos/drive-hagwi-aewol.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/44/4073544_image2_1.jpg',
   '제주공항에서 서쪽으로 10km쯤 가면 만나는 약 9km의 해안도로로, 흔히 애월해안도로라고 부릅니다. 구엄포구에서 시작해 바다 전망 카페와 펜션을 지나며, 구엄 돌염전·고내포구처럼 내려서 쉬어 갈 곳이 많습니다. 올레 16코스의 일부입니다.',
   '구엄포구부터 애월까지 바다 전망 카페를 지나며 달려요.', array['드라이브']::text[], false,
   '북쪽 해안', 'beginner', '', array['드라이브','카페','올레 16코스']::text[], array['주차장','화장실']::text[], '연중 (해 질 녘 추천)', array['길가에 차를 세우지 말고 주차장·쉼터를 이용해요','길이 좁고 굽은 곳이 있어 천천히 달려요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/2791501', 27280, true, true, null, null, ''),
  ('drive', 'jocheon-hamdeok', '조천함덕 해안도로', '해안 드라이브', '제주시', '제주특별자치도 제주시 조천읍 조함해안로 일대', 33.542789, 126.670523, '/photos/drive-jocheon-hamdeok.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/87/4130887_image2_1.jpg',
   '조천과 함덕을 잇는 약 4.5km의 해안도로입니다. 함덕에서 출발하면 바다와 길이 더 가까워 풍경을 즐기기 좋습니다. 함덕해수욕장과 서우봉이 가까워 물놀이와 함께 둘러보기 좋습니다.',
   '함덕 바다와 가장 가까이 붙어 달리는 짧은 해안도로예요.', array['드라이브']::text[], false,
   '북동쪽 해안', 'beginner', '', array['드라이브','함덕해수욕장','서우봉 산책']::text[], array[]::text[], '연중', array['길가에 주차하기 어려워요. 함덕해수욕장 주차장을 이용해요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/2792568', null, null, null, null, null, '관광공사 자료: 주차가 어려움'),
  ('drive', 'woljeong-road', '월정리해안도로', '해안 드라이브', '제주시', '제주특별자치도 제주시 구좌읍 월정리 일대', 33.5565802339, 126.7949200402, '/photos/drive-woljeong-road.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/01/3553601_image2_1.jpg',
   '정식 이름은 김녕-오조 해안도로로, 김녕에서 성산 오조리까지 길게 이어집니다. 월정리 바닷가의 풍차와 에메랄드빛 바다를 보며 달릴 수 있고, 월정리 카페 거리 주변만 붐비고 나머지 구간은 한적한 편입니다.',
   '풍차와 에메랄드빛 바다를 보며 동쪽 해안을 달려요.', array['드라이브']::text[], false,
   '북동쪽 해안', 'beginner', '', array['드라이브','카페','풍차']::text[], array[]::text[], '연중', array['월정리 카페 거리 주변은 붐벼요. 길가에 차를 세우지 말아요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/2738701', null, null, null, null, null, ''),
  ('drive', 'seongsan-sehwa', '종달리해안도로 (해맞이해안로)', '해안 드라이브', '제주시', '제주특별자치도 제주시 구좌읍 종달리 112-1 (시작점)', 33.5100596893, 126.9065135348, '/photos/drive-seongsan-sehwa.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/33/3355633_image2_1.jpg',
   '구좌읍 세화리에서 서귀포시 성산읍 성산리까지 섬 동쪽 끝을 따라가는 해안도로로, 길이 15.8km로 제주 해안도로 가운데 가장 깁니다. 해맞이해안로의 일부이고, 우도와 성산일출봉이 번갈아 보입니다. 자전거 전용도로도 있습니다.',
   '우도와 성산일출봉을 번갈아 보며 가장 긴 해안도로를 달려요.', array['드라이브']::text[], false,
   '동쪽 해안', 'beginner', '', array['드라이브','자전거','해돋이']::text[], array[]::text[], '연중 (해 뜰 무렵 추천, 종달리 수국은 5월 말~6월)', array['자전거 도로와 함께 쓰는 구간이 있어 자전거를 조심해요','길가에 차를 세우지 말아요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/2791450', null, null, null, null, null, ''),
  ('drive', 'pyoseon-road', '표선해안도로', '해안 드라이브', '서귀포시', '제주특별자치도 서귀포시 표선면 세화리', 33.3033, 126.8087, '/photos/drive-pyoseon-road.jpg', '한국관광공사 · 공공누리 3유형', 'https://tong.visitkorea.or.kr/cms/resource/52/3528452_image2_1.jpg',
   '제주 남동쪽 표선 바닷가를 따라 표선해수욕장 쪽으로 이어지는 해안도로로, 바다를 아주 가까이서 볼 수 있습니다. 세화2리 해녀의집부터 당케포구까지는 올레 4코스의 휠체어 구간이라 길이 평탄합니다.',
   '표선 바다를 눈앞에 두고 한적하게 달려요.', array['드라이브']::text[], false,
   '남동쪽 해안', 'beginner', '', array['드라이브','올레 4코스','표선해수욕장']::text[], array[]::text[], '연중', array['걷는 사람·자전거가 있으니 천천히 달려요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/leisure/2704452', null, null, null, null, null, ''),
  ('drive', 'sagye', '사계해안도로', '해안 드라이브', '서귀포시', '제주특별자치도 서귀포시 안덕면 사계리 일대', 33.2298, 126.3086, '/photos/drive-sagye.jpg', 'Grapesurgeon · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Sagye_Beach_02.jpg',
   '산방산이 있는 안덕면 사계리에서 송악산이 있는 대정읍 상모리까지 이어지는 해안도로입니다. 낮은 땅을 따라 달려 바다가 눈높이에 보이고, 형제섬과 멀리 마라도·가파도가 보입니다. 용머리해안과 사계 사람 발자국 화석 발견지(천연기념물)가 가까이 있고 노을도 아름답습니다.',
   '산방산과 송악산 사이, 형제섬을 보며 낮게 달려요.', array['드라이브']::text[], false,
   '남서쪽 해안', 'beginner', '', array['드라이브','노을 감상','용머리해안']::text[], array[]::text[], '연중 (해 질 녘 추천)', array['길가에 차를 세우지 말고 주차장을 이용해요','발자국 화석 발견지는 보호 구역이라 들어가지 않아요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/course/2717306', null, null, null, null, null, '좌표는 사계리 해안 공개 사진의 위치(대략)'),
  ('drive', 'gosan-ilgwa', '고산일과해안도로 (노을해안로)', '해안 드라이브', '서귀포시', '제주특별자치도 서귀포시 대정읍 영락하동로 9-6', 33.2563967683, 126.2099333386, '/photos/drive-gosan-ilgwa.jpg', 'Jjw · CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Suwolbong_Volcanic_Deposits.JPG',
   '차귀도항에서 신도리를 거쳐 일과 사거리까지 약 12km 이어지는 해안도로로, 해가 지는 쪽을 보고 있어 "노을해안로"라고도 부릅니다. 가는 길에 수월봉과 엉알해안을 만날 수 있습니다.',
   '해 지는 쪽 바다를 보며 노을을 따라 달려요.', array['드라이브']::text[], false,
   '서쪽 해안', 'beginner', '', array['드라이브','노을 감상','수월봉']::text[], array[]::text[], '연중 (해 질 녘 추천)', array['길가에 차를 세우지 말고 쉼터·주차장을 이용해요']::text[], false, '064-740-6000', 'https://www.ktriptips.com/kor/tourspot/2779522', null, null, null, null, null, '')
on conflict (source, source_id) do update set
  title = excluded.title, category = excluded.category, area = excluded.area, address = excluded.address,
  lat = excluded.lat, lng = excluded.lng, image_url = excluded.image_url, image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url, overview = excluded.overview, one_liner = excluded.one_liner,
  theme_tags = excluded.theme_tags, indoor = excluded.indoor, coast = excluded.coast, level = excluded.level,
  depth = excluded.depth, activities = excluded.activities, facilities = excluded.facilities, season = excluded.season,
  cautions = excluded.cautions, official_beach = excluded.official_beach, phone = excluded.phone,
  info_url = excluded.info_url, search_count = excluded.search_count,
  has_parking = excluded.has_parking, has_toilet = excluded.has_toilet, has_shower = excluded.has_shower,
  has_store = excluded.has_store, amenity_note = excluded.amenity_note, updated_at = now();
