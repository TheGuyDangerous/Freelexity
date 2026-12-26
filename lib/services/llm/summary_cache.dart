import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../utils/disk_cache.dart';

class SummaryCache extends DiskCache {
  static const String prefsKey = 'summaryCache';

  SummaryCache({super.maxEntries = 50, super.clock})
    : super(prefsKey, maxAge: const Duration(days: 7));

  static String keyFor({
    required String providerId,
    required String query,
    required String content,
  }) {
    final input = utf8.encode('$providerId\u0000$query\u0000$content');
    return sha256.convert(input).toString();
  }
}
