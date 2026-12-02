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

/// 해녀: 물안경 쓴 머리가 물 위로 나오고, 옆에 물에 반쯤 뜬 둥근 테왁(해녀가 붙잡는 부표).
class _HaenyeoPainter extends _LinePainter {
  _HaenyeoPainter(super.color);

  @override
  void draw(Canvas canvas, Paint stroke) {
    canvas.drawCircle(const Offset(7, 9.6), 3.6, stroke);
    canvas.drawRRect(RRect.fromLTRBR(4.2, 8.2, 9.8, 10.8, const Radius.circular(1.3)), stroke);
    final float = Path()
      ..moveTo(13, 14)
      ..arcToPoint(const Offset(21, 14), radius: const Radius.circular(4));
    canvas.drawPath(float, stroke);
    canvas.drawLine(const Offset(13.6, 12), const Offset(20.4, 12), stroke);
    canvas.drawLine(const Offset(10.4, 12.3), const Offset(13.2, 12.8), stroke);
    canvas.drawPath(_wave(2, 14.5, 4.5, 1.5, 4), stroke);
    canvas.drawPath(_wave(4, 19, 4, 1.4, 3), stroke);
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
