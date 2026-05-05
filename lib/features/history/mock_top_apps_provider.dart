import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_usage.dart';

final mockWeeklyTopAppsProvider = Provider<List<AppUsage>>((ref) {
  return const [
    AppUsage(
      bundleId: 'com.tiktok',
      displayName: 'TikTok',
      duration: Duration(hours: 14, minutes: 22),
      sessionCount: 87,
    ),
    AppUsage(
      bundleId: 'com.instagram',
      displayName: 'Instagram',
      duration: Duration(hours: 8, minutes: 28),
      sessionCount: 56,
    ),
    AppUsage(
      bundleId: 'com.youtube',
      displayName: 'YouTube',
      duration: Duration(hours: 5, minutes: 32),
      sessionCount: 21,
    ),
    AppUsage(
      bundleId: 'com.kakao.talk',
      displayName: 'KakaoTalk',
      duration: Duration(hours: 3, minutes: 16),
      sessionCount: 124,
    ),
    AppUsage(
      bundleId: 'com.mihoyo.genshinimpact',
      displayName: 'Genshin',
      duration: Duration(hours: 2, minutes: 33),
      sessionCount: 8,
    ),
  ];
});
