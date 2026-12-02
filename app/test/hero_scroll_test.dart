import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/hero_text.dart';
import 'package:jeju_hanbakwi/scroll_math.dart';

void main() {
  group('fitParagraphs (첫 화면 소개 글 줄 나누기)', () {
    test('넓은 화면: 문단마다 한 줄', () {
      expect(fitParagraphs(Brand.descriptionParagraphs, (_) => true), [
        '에메랄드빛 해변부터 해녀·카약·낚시 체험까지,',
        '제주 바다에서 놀기 좋은 곳을 골라 모았어요.',
      ]);
    });

    test('좁은 화면: 구절 경계에서만 끊는다', () {
      // 18글자보다 긴 줄은 넘친다고 칩니다.
      expect(fitParagraphs(Brand.descriptionParagraphs, (line) => line.length <= 18), [
        '에메랄드빛 해변부터',
        '해녀·카약·낚시 체험까지,',
        '제주 바다에서 놀기 좋은 곳을',
        '골라 모았어요.',
      ]);
    });

    test('구절 하나가 넘쳐도 버리지 않고 그 구절만 한 줄로 둔다', () {
      expect(fitParagraphs([['아주 긴 구절', '짧음']], (_) => false), ['아주 긴 구절', '짧음']);
    });

    test('웹과 같은 글: 문단을 이으면 description 과 같다', () {
      final joined = Brand.descriptionParagraphs.map((p) => p.join(' ')).join(' ');
      expect(joined, Brand.description);
    });
  });

  group('scrollEdges · nextOffset (화살표 규칙은 웹 lib/scroll.ts 와 같음)', () {
    test('맨 앞에서는 뒤로만, 가운데에서는 양쪽, 끝(소수점 오차 포함)에서는 앞으로만', () {
      expect(scrollEdges(0, 700), (canPrev: false, canNext: true));
      expect(scrollEdges(300, 700), (canPrev: true, canNext: true));
      expect(scrollEdges(699.5, 700), (canPrev: true, canNext: false));
    });

    test('카드가 한 화면에 다 들어가면 화살표가 없다', () {
      expect(scrollEdges(0, 0), (canPrev: false, canNext: false));
    });

    // 카드 220 + 간격 16 = 236
    test('휴대폰 폭: 한 장씩, 카드 시작에 맞춰 넘긴다', () {
      expect(nextOffset(current: 0, viewport: 343, itemExtent: 236, maxExtent: 2000, direction: 1), 236);
      expect(nextOffset(current: 236, viewport: 343, itemExtent: 236, maxExtent: 2000, direction: -1), 0);
    });

    test('손가락으로 어중간하게 밀어 둔 곳에서도 가까운 카드 시작에 맞춘다', () {
      expect(nextOffset(current: 250, viewport: 343, itemExtent: 236, maxExtent: 2000, direction: 1), 472);
    });

    test('넓은 화면: 80% 안에 들어가는 만큼 여러 장, 끝과 처음을 넘지 않는다', () {
      expect(nextOffset(current: 0, viewport: 1000, itemExtent: 236, maxExtent: 2000, direction: 1), 708);
      expect(nextOffset(current: 1900, viewport: 1000, itemExtent: 236, maxExtent: 2000, direction: 1), 2000);
      expect(nextOffset(current: 100, viewport: 1000, itemExtent: 236, maxExtent: 2000, direction: -1), 0);
    });
  });

  test('pageOffset: 카테고리 줄은 보이는 폭의 70% 씩, 처음과 끝을 넘지 않는다', () {
    expect(pageOffset(current: 0, viewport: 300, maxExtent: 500, direction: 1), 210);
    expect(pageOffset(current: 400, viewport: 300, maxExtent: 500, direction: 1), 500);
    expect(pageOffset(current: 100, viewport: 300, maxExtent: 500, direction: -1), 0);
  });
}
