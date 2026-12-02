/// `GET /sea/today` — 오늘의 제주 바다 (docs/api.md). 북쪽·남쪽 앞바다 두 곳이 옵니다.
class SeaToday {
  final String updatedAt; // "2026-12-01T16:15"
  final String source;
  final List<SeaArea> areas;

  const SeaToday({required this.updatedAt, required this.source, required this.areas});

  factory SeaToday.fromJson(Map<String, dynamic> json) => SeaToday(
        updatedAt: json['updated_at'] as String,
        source: (json['source'] ?? '') as String,
        areas: (json['areas'] as List).map((e) => SeaArea.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

/// 앞바다 한 곳의 날씨·바람·파도·물때.
class SeaArea {
  final String area; // "제주시 앞바다"
  final String weatherLabel; // 맑음
  final String weatherIcon; // sun · cloud · rain · snow · fog
  final double temp;
  final double windSpeed; // m/s
  final double windGust;
  final String windDirection; // 바람이 불어오는 쪽(북·북동 …)
  final String windLevel; // 약함 · 보통 · 강함 · 매우 강함
  final double waveHeight; // m
  final double wavePeriod; // 초
  final String waveLevel; // 잔잔 · 보통 · 조금 높음 · 높음
  final List<Tide> tides;
  final String advice;

  const SeaArea({
    required this.area,
    required this.weatherLabel,
    required this.weatherIcon,
    required this.temp,
    required this.windSpeed,
    required this.windGust,
    required this.windDirection,
    required this.windLevel,
    required this.waveHeight,
    required this.wavePeriod,
    required this.waveLevel,
    required this.tides,
    required this.advice,
  });

  factory SeaArea.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;
    final wave = json['wave'] as Map<String, dynamic>;
    double number(Map<String, dynamic> m, String key) => (m[key] as num).toDouble();
    return SeaArea(
      area: json['area'] as String,
      weatherLabel: weather['label'] as String,
      weatherIcon: weather['icon'] as String,
      temp: number(weather, 'temp'),
      windSpeed: number(wind, 'speed'),
      windGust: number(wind, 'gust'),
      windDirection: wind['direction'] as String,
      windLevel: wind['level'] as String,
      waveHeight: number(wave, 'height'),
      wavePeriod: number(wave, 'period'),
      waveLevel: wave['level'] as String,
      tides: (json['tides'] as List).map((e) => Tide.fromJson(e as Map<String, dynamic>)).toList(),
      advice: (json['advice'] ?? '') as String,
    );
  }
}

/// 만조(물이 가장 높을 때) · 간조(가장 낮을 때) 한 번.
class Tide {
  final String time; // "04:00" (한 시간 간격 예보라 대략적인 시각)
  final String type; // 만조 · 간조
  final double height;

  const Tide({required this.time, required this.type, required this.height});

  bool get isHigh => type == '만조';

  factory Tide.fromJson(Map<String, dynamic> json) => Tide(
        time: json['time'] as String,
        type: json['type'] as String,
        height: (json['height'] as num).toDouble(),
      );
}
