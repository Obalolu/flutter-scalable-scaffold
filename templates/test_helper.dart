import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

Widget createTestableWidget(Widget child, {List<Override>? overrides}) {
  return MaterialApp(
    home: child,
  );
}

Future<void> pumpAndSettleTestWidget(
  WidgetTester tester,
  Widget widget, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle(timeout);
}

class MockRepository extends Mock {}

class FakeEntity extends Fake {}

setUpAll(() {
  registerFallbackValue(FakeEntity());
});
