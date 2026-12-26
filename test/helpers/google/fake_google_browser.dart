import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:freelexity/services/search/google/google_browser.dart';
import 'package:freelexity/services/search/google/google_search_service.dart';

import '../app/fake_time.dart';

class FakeGoogleBrowser implements GoogleBrowser {
  final FakeTime time = FakeTime();
  final List<Uri> opened = [];
  final List<Map<String, Object>?> pages = [];
  int timesLeft = 0;
  int timesBack = 0;
  int timesReset = 0;
  Object? failure;
  bool isSilent = false;
  Completer<void>? closing;

  @override
  bool hasFailed = false;

  @override
  Widget get view => const Placeholder(key: Key('googlePage'));

  late final GoogleSearchService service = GoogleSearchService(
    browser: this,
    clock: time.clock,
    sleep: time.sleep,
    random: FixedRandom(0),
  );

  @override
  Future<void> open(Uri address) async {
    if (failure != null) throw failure!;
    opened.add(address);
    if (isSilent) await Completer<void>().future;
  }

  @override
  Future<String?> run(String scriptName) async {
    if (scriptName == 'fit_to_screen' || pages.isEmpty) return null;
    final page = pages.length > 1 ? pages.removeAt(0) : pages.first;
    return page == null ? null : jsonEncode(page);
  }

  @override
  Future<void> goBack() async => timesBack++;

  @override
  Future<void> leave() async {
    timesLeft++;
    await closing?.future;
  }

  @override
  Future<void> reset() async {
    if (failure != null) throw failure!;
    timesReset++;
  }
}

GoogleSearchService silentGoogle() =>
    (FakeGoogleBrowser()..isSilent = true).service;

GoogleSearchService offlineGoogle() =>
    (FakeGoogleBrowser()..failure = StateError('offline')).service;
