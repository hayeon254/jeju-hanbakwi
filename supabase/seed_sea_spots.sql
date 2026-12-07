-- seed_sea_spots.sql — 제주 바다 체험·풍경 12곳 (해녀 체험 · 배 체험 · 바다 풍경)
-- 006·007 마이그레이션과 seed_water_spots.sql · seed_drive_spots.sql 다음에 실행합니다. 여러 번 실행해도 안전합니다.
-- 다른 seed 가 목록을 정리할 때 지워지지 않게 source = 'sea' 로 따로 넣습니다.
--
-- 어디서 확인했나 (2026-12-04): 트윈쉽스 「제주 해안 관광」 참고자료(2026-11-26)의 공식 링크
--   (비짓제주 상세 페이지, 각 운영처 사이트, 서귀포시 공영관광지 예매 페이지)에서 이름·주소·전화·소개·주의를 확인했습니다.
--   요금·운영 시간은 자주 바뀌어 넣지 않고 info_url 로 안내합니다.
--   좌표: 비짓제주에 좌표가 있는 곳(월정리 투명카약·광치기해변·산방산)은 그 값, 사계항은 비짓제주 값이 마을 안쪽이라 OpenStreetMap 의 사계항 지점, 나머지는 OpenStreetMap 의 같은 이름 지점입니다(수십 m 차이가 날 수 있음).
--   물에 들어가지 않는 곳(해녀 시연 관람·바다 풍경)은 water_type 을 null 로 두어 화면이 난이도·수심 칸을 숨깁니다.
--   주차·화장실·샤워는 자료에 있다고 적힌 것만 true, 없으면 null(확인 필요)입니다.
-- 사진은 사용자가 곳마다 번호 붙인 후보 중에서 고른 것입니다(web/public/photos/sea-*.jpg, 출처는 docs/water-spots.md).

delete from public.spots where source = 'sea' and source_id not in ('seongsan-haenyeo', 'beophwan-haenyeo', 'woljeong-kayak', 'gimnyeong-yacht', 'seogwipo-submarine', 'seogwipo-cruise', 'jungmun-yacht', 'jungmun-jetboat', 'gwangchigi', 'sanbangsan', 'sagye-port', 'yongmeori');

insert into public.spots
  (source, source_id, title, category, area, address, lat, lng, image_url, image_credit, image_source_url,
   overview, one_liner, theme_tags, indoor,
   coast, level, depth, activities, facilities, season, cautions, official_beach, phone, info_url, search_count,
   has_parking, has_toilet, has_shower, has_store, amenity_note, companions, purposes, side, water_type)
values
  ('sea', 'seongsan-haenyeo', '성산일출봉 해녀 물질 시연', '물놀이 체험', '서귀포시', '제주특별자치도 서귀포시 성산읍 일출로 284-34', 33.4619, 126.9387, '/photos/sea-seongsan-haenyeo.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/74/4058174_image2_1.jpg',
   '성산어촌계 해녀들이 성산일출봉 아래 우뭇개해안에서 보여 주는 물질 공연입니다. 해녀복을 입고 태왁을 들고 나와 노래로 시작한 뒤 바다에 들어가 잠수하는 모습을 보여 줍니다. 얕은 바다에서 해서 해산물을 캐는 모습까지는 보기 어렵습니다.',
   '성산일출봉 아래에서 해녀의 노래와 물질을 가까이 봐요.', array['해녀 체험','주차 편한']::text[], false,
   '동쪽 해안', 'beginner', '', array['해녀 물질 시연 관람','해녀 노래 공연','우뭇개해안 산책']::text[], array['성산일출봉 주차장']::text[], '연중 (날씨에 따라 바뀜)', array['날씨에 따라 공연이 바뀌거나 취소될 수 있어 전화로 확인하고 가요','해녀의 작업 공간에는 들어가지 않고 안내된 자리에서 봐요']::text[], false, '064-783-1135', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_300000000013390', null,
   true, null, null, null, '', array['가족과','아이랑','부모님과']::text[], array['해녀체험','산책']::text[], '동쪽', null),
  ('sea', 'beophwan-haenyeo', '법환해녀체험센터', '물놀이 체험', '서귀포시', '제주특별자치도 서귀포시 최영로 10', 33.2341, 126.5135, '/photos/sea-beophwan-haenyeo.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/10/3550910_image2_1.jpg',
   '범섬을 품은 법환마을의 어촌체험휴양마을이 운영하는 해녀 체험 시설입니다. 마을은 해녀학교를 열어 해녀 문화를 이어 가고 있고, 공식 사이트에 해녀 물질 체험·해녀 공방 체험·해녀 문화 공연 안내가 있습니다.',
   '범섬이 보이는 해녀 마을에서 해녀 문화를 체험해요.', array['해녀 체험']::text[], false,
   '남쪽 해안', 'beginner', '체험 장소에 따라 다름', array['해녀 물질 체험','해녀 공방 체험','해녀 문화 공연']::text[], array[]::text[], '운영처 확인', array['공식 사이트에 체험 종료·태풍 안내가 올라온 적이 있어 가기 전에 꼭 전화로 확인해요','강사의 안내를 따르고 장비를 바르게 입어요']::text[], false, '064-739-7508', 'https://cms.seantour.com/beophwan/index.do', null,
   null, null, null, null, '', array['친구와','가족과']::text[], array['해녀체험']::text[], '서쪽', '해수'),
  ('sea', 'woljeong-kayak', '월정리 투명카약', '물놀이 체험', '제주시', '제주특별자치도 제주시 구좌읍 월정리 1400-33', 33.5638, 126.7787, '/photos/sea-woljeong-kayak.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/93/4075293_image2_1.jpg',
   '월정리 해변에서 바닥이 투명한 카약을 타고 바닷속을 들여다보는 체험입니다. 비짓제주는 안전 요원이 있다고 소개합니다. 주변에 풍력발전기와 제주올레 20코스가 있습니다.',
   '바닥이 비치는 카약으로 월정 바다를 산책해요.', array['카약·배 체험','아이와']::text[], false,
   '동쪽 해안', 'beginner', '배 위 체험', array['투명카약','월정리 해변 산책']::text[], array['안전 요원']::text[], '계절·날씨에 따라 다름 (업체 확인)', array['구명조끼를 꼭 입고 정해진 구역 안에서만 타요','계절과 날씨에 따라 운영이 달라 미리 문의해요']::text[], false, '010-4144-6492', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018444', null,
   null, null, null, null, '', array['연인과','친구와','아이랑']::text[], array['카약체험','물놀이']::text[], '동쪽', '해수'),
  ('sea', 'gimnyeong-yacht', '김녕 요트투어', '물놀이 체험', '제주시', '제주특별자치도 제주시 구좌읍 구좌해안로 229-16', 33.5582, 126.7372, '/photos/sea-gimnyeong-yacht.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/48/3011848_image2_1.jpg',
   '김녕항 근처 선착장에서 출항하는 요트 투어로, 세일링과 바다낚시 체험을 합니다. 공식 사이트는 낮 투어와 선셋 투어를 소개합니다.',
   '에메랄드빛 김녕 바다를 요트로 가르며 낚시도 해 봐요.', array['카약·배 체험','낚시 체험','주차 편한']::text[], false,
   '동쪽 해안', 'beginner', '배 위 체험', array['요트 세일링','바다낚시','선셋 투어']::text[], array['무료 주차']::text[], '연중 (날씨에 따라 운항)', array['승선하는 사람 모두 신분증을 챙겨요(아이 포함)','굽 높은 신발은 탈 수 없어요. 미끄럽지 않은 신발과 바람막이를 챙겨요','야생 돌고래는 볼 수도, 못 볼 수도 있어요. 쫓아가는 등 방해하면 과태료를 받을 수 있어요']::text[], false, '064-782-5271', 'http://www.gimnyeongyacht.co.kr/', null,
   true, null, null, null, '', array['연인과','가족과','친구와']::text[], array['카약체험','낚시체험']::text[], '동쪽', '해수'),
  ('sea', 'seogwipo-submarine', '서귀포 잠수함', '물놀이 체험', '서귀포시', '제주특별자치도 서귀포시 남성중로 40', 33.2393, 126.5586, '/photos/sea-seogwipo-submarine.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/44/3550944_image2_1.jpg',
   '서귀포항에서 관광 잠수함을 타고 문섬 일대 바닷속을 보는 투어입니다. 문섬 천연보호구역과 제주 연안 연산호 군락 바다를 소개합니다.',
   '물에 젖지 않고 문섬 바닷속 산호와 물고기를 봐요.', array['카약·배 체험','아이와']::text[], false,
   '남쪽 해안', 'beginner', '잠수함 안에서 관람', array['잠수함 바닷속 관람','문섬 바다 둘러보기']::text[], array['서귀포 시내 무료 픽업(운영처 안내)']::text[], '연중 (날씨에 따라 운항)', array['바닷속 시야는 날씨에 따라 달라요','좁은 곳이 힘든 사람은 미리 생각해요','파도가 높으면 운항이 멈출 수 있어요']::text[], false, '064-732-6060', 'https://www.submarine.co.kr/submarine/egovSubmarineList.do', null,
   null, null, null, null, '', array['가족과','아이랑','부모님과']::text[], array['카약체험']::text[], '동쪽', '해수'),
  ('sea', 'seogwipo-cruise', '서귀포 유람선', '물놀이 체험', '서귀포시', '제주특별자치도 서귀포시 남성중로 40', 33.2393, 126.5587, '/photos/sea-seogwipo-cruise.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/39/3551839_image2_1.jpg',
   '서귀포항에서 출항해 범섬·문섬·섶섬·새섬·외돌개 같은 서귀포 바다의 섬과 해안을 둘러보는 유람선입니다.',
   '범섬·문섬·외돌개를 바다 위에서 한 번에 봐요.', array['카약·배 체험']::text[], false,
   '남쪽 해안', 'beginner', '배 위 관람', array['유람선 해안 관광','섬 풍경 감상']::text[], array['전망대(3층)']::text[], '연중 (날씨에 따라 운항)', array['미리 예약하고, 신분증을 챙겨 승선신고서를 써요','날씨나 업체 사정으로 운항이 바뀔 수 있어요','멀미가 걱정되면 가운데 자리에 앉아요']::text[], false, '064-732-1717', 'https://seogwipocruise.com/', null,
   null, null, null, null, '', array['부모님과','가족과']::text[], array['카약체험']::text[], '동쪽', '해수'),
  ('sea', 'jungmun-yacht', '중문 요트투어', '물놀이 체험', '서귀포시', '제주특별자치도 서귀포시 중문관광로 154-17', 33.2434, 126.4163, '/photos/sea-jungmun-yacht.jpg', 'Bernard Gagnon · CC0', 'https://commons.wikimedia.org/wiki/File:Daepo_Jusangjeolli_Cliff_03.jpg',
   '중문 퍼시픽 리솜의 마리나에서 출항하는 요트 투어입니다. 중문 주상절리 같은 해안 절경을 바다에서 보고, 바다낚시도 해 볼 수 있다고 소개합니다.',
   '주상절리 해안을 바다 쪽에서 올려다보는 세일링이에요.', array['카약·배 체험','낚시 체험']::text[], false,
   '남쪽 해안', 'beginner', '배 위 체험', array['요트 해안 절경 감상','바다낚시','선셋 투어']::text[], array[]::text[], '연중 (날씨에 따라 운항)', array['날씨에 따라 낚시·스노클링은 선장 판단으로 빠질 수 있어요','너울이 있으면 멀미할 수 있어요']::text[], false, '1544-2988', 'https://www.resom.co.kr/pacific/', null,
   null, null, null, null, '', array['연인과','가족과','부모님과']::text[], array['카약체험','낚시체험']::text[], '서쪽', '해수'),
  ('sea', 'jungmun-jetboat', '중문 제트보트', '물놀이 체험', '서귀포시', '제주특별자치도 서귀포시 중문관광로 154-17', 33.2434, 126.4163, '/photos/sea-jungmun-jetboat.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/13/3552513_image2_1.jpg',
   '퍼시픽 리솜 마리나에서 출발해 중문 앞바다를 빠르게 달리는 제트보트입니다. 주상절리를 가까이 보고 중문해변과 한라산을 볼 수 있다고 소개합니다.',
   '주상절리 앞바다를 빠르게 달리는 스릴 체험이에요.', array['카약·배 체험']::text[], false,
   '남쪽 해안', 'beginner', '배 위 체험', array['제트보트','주상절리·중문해변 조망']::text[], array['우비 제공','샤워실(잠수제트)']::text[], '연중 (날씨에 따라 운항)', array['옷이 젖어요. 갈아입을 옷을 챙겨요','임산부·허리가 불편한 사람 등은 탈 수 없어요(공식 이용 안내 확인)']::text[], false, '1544-2988', 'http://www.resom.co.kr/pacific/jetboat/divingzet.asp', null,
   null, null, true, null, '', array['친구와','연인과']::text[], array['카약체험']::text[], '서쪽', '해수'),
  ('sea', 'gwangchigi', '광치기해변', '해변', '서귀포시', '제주특별자치도 서귀포시 성산읍 섭지코지로 63', 33.4525, 126.9246, '/photos/sea-gwangchigi.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/98/4098398_image2_1.JPG',
   '성산일출봉과 용암이 굳은 해안 지형을 한눈에 볼 수 있는 해변입니다. 따로 입장 시설 없이 늘 열려 있어 산책과 사진 찍기에 좋고, 아침에는 성산일출봉 쪽으로 떠오르는 해를 볼 수 있습니다.',
   '검은 용암 바위 너머로 성산일출봉을 바라봐요.', array['바다 풍경']::text[], false,
   '동쪽 해안', 'beginner', '', array['해변 산책','해돋이','사진 찍기','제주올레 1·2코스']::text[], array[]::text[], '연중 (해 뜰 무렵 추천)', array['물때에 따라 걸어갈 수 있는 곳이 달라져요','용암 바위가 미끄러우니 조심해요']::text[], false, '', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000018413', null,
   null, null, null, null, '', array['연인과','친구와','부모님과']::text[], array['산책']::text[], '동쪽', null),
  ('sea', 'sanbangsan', '산방산', '지질 명소', '서귀포시', '제주특별자치도 서귀포시 안덕면 사계리 산 16', 33.2366, 126.3129, '/photos/sea-sanbangsan.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/61/3536261_image2_1.jpg',
   '평평한 땅 위에 홀로 솟은 서남부의 상징 같은 산입니다. 설문대할망이 한라산 꼭대기를 뽑아 던졌다는 전설이 전해지고, 명승으로 지정되어 있습니다. 산 아래 산방굴사까지 산책로가 있습니다.',
   '바다 앞에 홀로 우뚝 솟은 산을 올려다봐요.', array['바다 풍경']::text[], false,
   '남서쪽 해안', 'beginner', '', array['산방굴사 산책로','문화관광해설']::text[], array['매표소']::text[], '연중 (이용 시간은 일몰에 따라 바뀜)', array['정상부 등 정해진 곳 밖은 출입이 제한돼요. 매표소~산방굴사 산책로만 걸어요','반려동물은 들어갈 수 없어요']::text[], false, '064-794-2940', 'https://www.visitjeju.net/kr/detail/view?contentsid=CONT_000000000500285', null,
   null, null, null, null, '', array['부모님과','가족과']::text[], array['산책']::text[], '서쪽', null),
  ('sea', 'sagye-port', '사계항', '포구', '서귀포시', '제주특별자치도 서귀포시 안덕면 사계리', 33.2275, 126.3068, '/photos/sea-sagye-port.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/76/3552076_image2_1.jpg',
   '산방산 바로 아래의 작고 한적한 포구입니다. 제주올레 10코스를 따라 걸으면 산방산과 한라산, 용머리해안을 한눈에 볼 수 있고, 앞바다에 형제섬이 보입니다.',
   '산방산 아래 작은 포구에서 형제섬을 바라봐요.', array['바다 풍경']::text[], false,
   '남서쪽 해안', 'beginner', '', array['포구 산책','풍경 감상','제주올레 10코스']::text[], array[]::text[], '연중', array['배가 드나드는 포구라 어업 작업을 방해하지 않아요','방파제 끝은 파도를 조심해요']::text[], false, '', 'https://www.visitjeju.net/kr/detail/view?contentsid=CNTS_000000000021530', null,
   null, null, null, null, '', array['연인과','친구와']::text[], array['산책']::text[], '서쪽', null),
  ('sea', 'yongmeori', '용머리해안', '지질 명소', '서귀포시', '제주특별자치도 서귀포시 안덕면 사계리 112-3', 33.2333, 126.3131, '/photos/sea-yongmeori.jpg', '한국관광공사 · 공공누리 1유형', 'https://tong.visitkorea.or.kr/cms/resource/12/3011812_image2_1.jpg',
   '오랜 세월 쌓인 화산 퇴적층을 파도가 깎아 만든 해안 절벽을 걸어서 보는 서귀포시 공영관광지입니다. 내려가는 길에 하멜표류기념비가 있고, 산방산과 함께 보는 통합 관람권이 있습니다.',
   '파도가 깎은 겹겹의 해안 절벽 사이를 걸어요.', array['바다 풍경','주차 편한']::text[], false,
   '남서쪽 해안', 'beginner', '', array['해안 절벽 탐방','하멜표류기념비']::text[], array['주차장','화장실']::text[], '연중 (만조·날씨에 따라 관람 시간 바뀜)', array['파도와 물때로 관람이 통제될 수 있어 공식 안내를 확인해요','통제 구간에는 들어가지 않아요']::text[], false, '064-794-2940', 'https://eticket.seogwipo.go.kr/contents?bmcode=dragon', null,
   true, true, null, null, '', array['부모님과','가족과','연인과']::text[], array['산책']::text[], '서쪽', null)
on conflict (source, source_id) do update set
  title = excluded.title, category = excluded.category, area = excluded.area, address = excluded.address,
  lat = excluded.lat, lng = excluded.lng, image_url = excluded.image_url, image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url, overview = excluded.overview, one_liner = excluded.one_liner,
  theme_tags = excluded.theme_tags, indoor = excluded.indoor, coast = excluded.coast, level = excluded.level,
  depth = excluded.depth, activities = excluded.activities, facilities = excluded.facilities, season = excluded.season,
  cautions = excluded.cautions, official_beach = excluded.official_beach, phone = excluded.phone,
  info_url = excluded.info_url, search_count = excluded.search_count,
  has_parking = excluded.has_parking, has_toilet = excluded.has_toilet, has_shower = excluded.has_shower,
  has_store = excluded.has_store, amenity_note = excluded.amenity_note,
  companions = excluded.companions, purposes = excluded.purposes, side = excluded.side, water_type = excluded.water_type,
  updated_at = now();
