import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

typedef Phone = ({String name, Size size, FakeViewPadding safeArea});

const Phone proMax = (
  name: 'iPhone 15 Pro Max',
  size: Size(430, 932),
  safeArea: FakeViewPadding(top: 59, bottom: 34),
);
const Phone landscape = (
  name: 'iPhone 15 Pro Max in landscape',
  size: Size(932, 430),
  safeArea: FakeViewPadding(left: 59, right: 59, bottom: 21),
);
const Phone small = (
  name: 'iPhone SE',
  size: Size(375, 667),
  safeArea: FakeViewPadding(top: 20),
);

void usePhone(WidgetTester tester, Phone phone) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = phone.size
    ..padding = phone.safeArea
    ..viewPadding = phone.safeArea;
  addTearDown(tester.view.reset);
}

void expectInSafeArea(WidgetTester tester, Finder finder, Phone phone) {
  final rect = tester.getRect(finder);
  final safeArea = phone.safeArea;
  expect(rect.left, greaterThanOrEqualTo(safeArea.left));
  expect(rect.top, greaterThanOrEqualTo(safeArea.top));
  expect(rect.right, lessThanOrEqualTo(phone.size.width - safeArea.right));
  expect(rect.bottom, lessThanOrEqualTo(phone.size.height - safeArea.bottom));
}
