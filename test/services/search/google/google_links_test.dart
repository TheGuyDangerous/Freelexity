import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/google_links.dart';

void main() {
  test('knows a check by its address', () {
    for (final address in [
      'https://www.google.com/sorry/index?continue=x',
      'https://ipv4.google.com/sorry/index',
      'https://consent.google.com/ml?continue=x',
      'https://consent.google.co.uk/m',
    ]) {
      expect(isGoogleCheck(Uri.parse(address)), isTrue, reason: address);
    }
    for (final address in [
      'https://www.google.com/search?q=/sorry/',
      'https://sorry.example/sorry/index',
    ]) {
      expect(isGoogleCheck(Uri.parse(address)), isFalse, reason: address);
    }
  });

  test('only lets Google itself in', () {
    for (final address in [
      'https://www.google.com/',
      'https://google.co.in/search',
      'https://policies.google.com/terms',
    ]) {
      expect(isGoogleAddress(Uri.parse(address)), isTrue, reason: address);
    }
    for (final address in [
      'http://www.google.com/',
      'https://google.com.evil.example/',
      'https://google.evil.com/',
      'https://notgoogle.com/',
      'https://google.xyz/',
    ]) {
      expect(isGoogleAddress(Uri.parse(address)), isFalse, reason: address);
    }
  });
}
