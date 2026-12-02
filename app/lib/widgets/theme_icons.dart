import 'package:flutter/material.dart';

import '../theme.dart';

/// Material 아이콘에 없는 제주 바다 그림을 직접 그립니다(웹 components/ThemeIcons.tsx, public/logo.svg 와 같은 모양).
/// 모두 24칸(로고는 40칸) 좌표로 그리고, 받은 크기에 맞춰 늘립니다. 모양을 바꾸면 웹도 같이 고치세요.

/// 테마 이름에 맞는 아이콘. 직접 그린 것이 있으면 그것을, 없으면 Material 아이콘을 씁니다.
class ThemeIcon extends StatelessWidget {
  const ThemeIcon(this.theme, {super.key, required this.fallback, this.size = 24, this.color = AppColors.muted});
  final String theme;
  final IconData fallback;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final painter = switch (theme) {
      '스노쿨링' => _SnorkelMaskPainter(color),
      '해녀 체험' => _HaenyeoPainter(color),
      '드라이브' => _CarPainter(color),
      _ => null,
    };
    if (painter == null) return Icon(fallback, size: size, color: color);
    return SizedBox.square(dimension: size, child: CustomPaint(painter: painter));
  }
}

/// 선 아이콘 공통: 24칸 좌표, 둥근 선 끝.
abstract class _LinePainter extends CustomPainter {
  _LinePainter(this.color);
  final Color color;

  void draw(Canvas canvas, Paint stroke);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    draw(canvas, stroke);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.color != color;
}

/// 물결 한 줄: (x, y)에서 시작해 반 물결(half 너비, 조절점 높이 amp)을 count 번 잇습니다. 위·아래로 번갈아 굽습니다(SVG 의 q…t…).
Path _wave(double x, double y, double half, double amp, int count) {
  final path = Path()..moveTo(x, y);
  for (var i = 0; i < count; i++) {
    final up = i.isEven;
    path.quadraticBezierTo(x + half * i + half / 2, y + (up ? -amp : amp), x + half * (i + 1), y);
  }
  return path;
}

/// 스노클 마스크: 두 눈 유리 + 옆의 J 모양 숨대롱 + 아래 물결.
class _SnorkelMaskPainter extends _LinePainter {
  _SnorkelMaskPainter(super.color);

  @override
  void draw(Canvas canvas, Paint stroke) {
    final mask = Path()
      ..moveTo(3, 9.5)
      ..arcToPoint(const Offset(5.5, 7), radius: const Radius.circular(2.5))
      ..lineTo(16.5, 7)
      ..arcToPoint(const Offset(19, 9.5), radius: const Radius.circular(2.5))
      ..lineTo(19, 12.5)
      ..arcToPoint(const Offset(16, 15.5), radius: const Radius.circular(3))
      ..lineTo(14, 15.5)
      ..lineTo(12.5, 14)
      ..lineTo(9.5, 14)
      ..lineTo(8, 15.5)
      ..lineTo(6, 15.5)
      ..arcToPoint(const Offset(3, 12.5), radius: const Radius.circular(3))
      ..close();
    canvas.drawPath(mask, stroke);
    canvas.drawLine(const Offset(11, 7), const Offset(11, 10), stroke);
    final tube = Path()
      ..moveTo(21, 2.5)
      ..lineTo(21, 13)
      ..arcToPoint(const Offset(16.5, 17.5), radius: const Radius.circular(4.5))
      ..lineTo(15, 17.5);
    canvas.drawPath(tube, stroke);
    canvas.drawPath(_wave(3, 21, 4, 1.5, 3), stroke);
  }
}

/// 해녀: 동그란 얼굴, 이마 위에 올린 동그란 수경(빗금 = 유리 반짝임), 앞머리, 눈썹, 웃는 입.
class _HaenyeoPainter extends _LinePainter {
  _HaenyeoPainter(super.color);

  @override
  void draw(Canvas canvas, Paint stroke) {
    canvas.drawCircle(const Offset(12, 12.6), 9.4, stroke);
    // 앞머리: 양옆으로 내려오는 선
    final hair = Path()
      ..moveTo(4.6, 15.4)
      ..quadraticBezierTo(5.2, 10.6, 9, 9.6)
      ..moveTo(15, 9.6)
      ..quadraticBezierTo(18.8, 10.6, 19.4, 15.4);
    canvas.drawPath(hair, stroke);
    // 이마 위 수경과 유리 반짝임
    canvas.drawOval(Rect.fromCenter(center: const Offset(12, 7.4), width: 8.6, height: 6), stroke);
    canvas.drawLine(const Offset(10.3, 9.2), const Offset(12.9, 5.8), stroke);
    canvas.drawLine(const Offset(12.9, 9.6), const Offset(14.5, 7.5), stroke);
    // 눈썹
    final brows = Path()
      ..moveTo(8.4, 12.9)
      ..quadraticBezierTo(9.4, 12.1, 10.4, 12.9)
      ..moveTo(13.6, 12.9)
      ..quadraticBezierTo(14.6, 12.1, 15.6, 12.9);
    canvas.drawPath(brows, stroke);
    // 눈: 선 굵기만 한 점
    final dot = Paint()..color = color;
    canvas.drawCircle(const Offset(9.4, 14.6), stroke.strokeWidth / 2, dot);
    canvas.drawCircle(const Offset(14.6, 14.6), stroke.strokeWidth / 2, dot);
    // 살짝 벌린 웃는 입
    final mouth = Path()
      ..moveTo(10.9, 17)
      ..lineTo(13.1, 17)
      ..quadraticBezierTo(12.9, 18.6, 12, 18.6)
      ..quadraticBezierTo(11.1, 18.6, 10.9, 17)
      ..close();
    canvas.drawPath(mouth, stroke);
  }
}

/// 드라이브: 동글동글한 작은 자동차(옆모습), 창문 두 칸과 앞 전조등 점.
class _CarPainter extends _LinePainter {
  _CarPainter(super.color);

  @override
  void draw(Canvas canvas, Paint stroke) {
    final body = Path()
      ..moveTo(4.6, 17)
      ..lineTo(3.4, 17)
      ..lineTo(3.4, 13.9)
      ..arcToPoint(const Offset(5.4, 11.4), radius: const Radius.circular(2.6))
      ..lineTo(7.2, 10.9)
      ..lineTo(9.6, 6.9)
      ..arcToPoint(const Offset(11.8, 5.6), radius: const Radius.circular(2.6))
      ..lineTo(13.4, 5.6)
      ..arcToPoint(const Offset(15.5, 6.7), radius: const Radius.circular(2.6))
      ..lineTo(18.4, 10.8)
      ..lineTo(19.9, 11.3)
      ..arcToPoint(const Offset(21.4, 13.4), radius: const Radius.circular(2.2))
      ..lineTo(21.4, 17)
      ..lineTo(20.3, 17);
    canvas.drawPath(body, stroke);
    canvas.drawLine(const Offset(9.6, 17), const Offset(14.4, 17), stroke);
    canvas.drawCircle(const Offset(7.1, 17), 2.2, stroke);
    canvas.drawCircle(const Offset(16.9, 17), 2.2, stroke);
    canvas.drawLine(const Offset(8.3, 11), const Offset(17.7, 11), stroke);
    canvas.drawLine(const Offset(12.8, 6), const Offset(12.8, 11), stroke);
    canvas.drawCircle(const Offset(19.6, 13.6), stroke.strokeWidth / 2, Paint()..color = color);
  }
}

/// 윤슬 제주 로고: 한라산(흰 산, 꼭대기 백록담) 아래 물결과 반짝이는 윤슬.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true, // 이름 글자가 옆에 있어 그림은 읽지 않습니다
      child: SizedBox.square(dimension: size, child: CustomPaint(painter: _LogoPainter())),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    canvas.clipPath(Path()..addOval(const Rect.fromLTWH(0, 0, 40, 40)));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 40, 40), Paint()..color = AppColors.primary);
    canvas.drawRect(const Rect.fromLTWH(0, 25, 40, 15), Paint()..color = AppColors.secondary);
    final mountain = Path()
      ..moveTo(4, 25.5)
      ..cubicTo(10, 24, 13.5, 16, 17.3, 14.6)
      ..quadraticBezierTo(20, 15.8, 22.7, 14.6)
      ..cubicTo(26.5, 16, 30, 24, 36, 25.5)
      ..close();
    canvas.drawPath(mountain, Paint()..color = AppColors.surface);
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_wave(3, 29, 6.8, 2.2, 5), line(AppColors.seaLight, 1.8));
    canvas.drawPath(_wave(6, 33.5, 6.8, 2.2, 4), line(AppColors.sea, 1.6));
    _sparkle(canvas, const Offset(28, 29.4), 2.2);
    _sparkle(canvas, const Offset(12.5, 32), 1.4);
  }

  /// 네 갈래 반짝임.
  void _sparkle(Canvas canvas, Offset c, double r) {
    final s = r * 0.27;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + s, c.dy - s)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + s, c.dy + s)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - s, c.dy + s)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - s, c.dy - s)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.sparkle);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
