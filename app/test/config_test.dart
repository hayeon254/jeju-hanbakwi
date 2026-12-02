import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/config.dart';

void main() {
  group('resolveApiUrl', () {
    test('비어 있으면 크롬은 localhost, 에뮬레이터는 10.0.2.2', () {
      expect(resolveApiUrl('', isWeb: true), 'http://localhost:8000');
      expect(resolveApiUrl('', isWeb: false), 'http://10.0.2.2:8000');
    });

    test('크롬에서 10.0.2.2 를 적었으면 localhost 로 바꾼다', () {
      expect(resolveApiUrl('http://10.0.2.2:8000', isWeb: true), 'http://localhost:8000');
    });

    test('배포 주소는 끝의 / 만 떼고 그대로', () {
      expect(resolveApiUrl('https://jeju-water-api-sand.vercel.app/', isWeb: false), 'https://jeju-water-api-sand.vercel.app');
    });

    test('웹 주소는 기본 포트가 3000', () {
      expect(resolveWebUrl('', isWeb: false), 'http://10.0.2.2:3000');
    });
  });

  group('resolvePhotoUrl', () {
    const web = 'https://jeju-water-flax.vercel.app';

    test('웹 기준 경로는 웹 주소를 붙인다', () {
      expect(resolvePhotoUrl('/photos/gwakji.jpg', webUrl: web), '$web/photos/gwakji.jpg');
      expect(resolvePhotoUrl('photos/gwakji.jpg', webUrl: web), '$web/photos/gwakji.jpg');
    });

    test('완성된 주소는 그대로, 비어 있으면 null', () {
      expect(resolvePhotoUrl('https://cdn.example.com/a.jpg', webUrl: web), 'https://cdn.example.com/a.jpg');
      expect(resolvePhotoUrl(null, webUrl: web), isNull);
      expect(resolvePhotoUrl('  ', webUrl: web), isNull);
    });
  });
}
