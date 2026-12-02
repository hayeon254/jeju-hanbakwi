import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

/// 바깥 주소(공식 사이트, 전화 tel:)를 기기의 브라우저·전화 앱으로 엽니다.
/// 열 수 없으면 앱이 멈추지 않고 아래쪽에 짧은 안내를 띄웁니다.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger?.showSnackBar(SnackBar(content: Text('열 수 없어요: $url')));
  }
}

/// 밑줄 친 작은 링크 글자.
class LinkText extends StatelessWidget {
  const LinkText(this.text, {super.key, required this.url, this.color = AppColors.muted, this.fontSize = 12});
  final String text;
  final String url;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openLink(context, url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: fontSize, decoration: TextDecoration.underline, decorationColor: color),
        ),
      ),
    );
  }
}
