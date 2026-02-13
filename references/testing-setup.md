# Testing Setup Guide

This file contains instructions for setting up testing infrastructure in the Flutter project.

## Overview

When testing is enabled, the skill sets up:
- Unit tests for business logic
- Widget tests for UI components
- Integration tests for end-to-end flows
- Test utilities and helpers

## Test Folder Structure

Create the following test structure:

```bash
# Remove default test file
rm -rf test/widget_test.dart

# Create test structure
mkdir -p test/unit
mkdir -p test/unit/core/utils
mkdir -p test/unit/core/services
mkdir -p test/unit/features/INITIAL_FEATURE/presentation/bloc
mkdir -p test/widget
mkdir -p test/widget/features/INITIAL_FEATURE
mkdir -p test/integration
mkdir -p test/helpers
mkdir -p test/mocks
mkdir -p test/fixtures
```

## Test Types

### Unit Tests (`test/unit/`)

Unit tests verify business logic, repositories, and BLoC/cubit state management.

**Location**: `test/unit/`

**Example test file** (reference: `templates/test_helper.dart` for utilities):
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:PROJECT_NAME/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('email', () {
      test('should return error message for invalid email', () {
        // Arrange
        const value = 'invalid-email';

        // Act
        final result = Validators.email(value);

        // Assert
        expect(result, isNotNull);
        expect(result, contains('valid'));
      });

      test('should return null for valid email', () {
        // Arrange
        const value = 'test@example.com';

        // Act
        final result = Validators.email(value);

        // Assert
        expect(result, isNull);
      });
    });
  });
}
```

### Widget Tests (`test/widget/`)

Widget tests verify UI components and screens.

**Location**: `test/widget/`

**Example widget test**:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:PROJECT_NAME/features/home/presentation/screens/home_screen.dart';
import 'package:PROJECT_name/features/home/presentation/bloc/home_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockHomeBloc extends MockBloc<HomeEvent, HomeState> implements HomeBloc {}

void main() {
  late HomeBloc mockHomeBloc;

  setUp(() {
    mockHomeBloc = MockHomeBloc();
  });

  tearDown(() {
    mockHomeBloc.close();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<HomeBloc>.value(
        value: mockHomeBloc,
        child: const HomeScreen(),
      ),
    );
  }

  testWidgets('displays loading indicator when state is loading', (tester) async {
    // Arrange
    when(() => mockHomeBloc.state).thenReturn(const HomeState.loading());

    // Act
    await tester.pumpWidget(createWidgetUnderTest());

    // Assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
```

### Integration Tests (`integration_test/`)

Integration tests verify complete user flows.

**Location**: `integration_test/`

**Setup**:
```bash
# Create integration test folder
mkdir -p integration_test
```

**Example integration test**:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:PROJECT_NAME/main_dev.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Home Screen', () {
    testWidgets('should display home screen', (tester) async {
      // Arrange
      app.main();

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Home'), findsOneWidget);
    });
  });
}
```

## Test Utilities

### Using test_helper.dart

Reference `templates/test_helper.dart` for common test utilities:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Helper to wrap widget with necessary providers
Widget createTestableWidget(Widget child) {
  return MaterialApp(
    home: child,
  );
}

// Helper for pumpAndSettle with timeout
Future<void> pumpAndSettleTestWidget(WidgetTester tester, Widget widget, {Duration timeout = const Duration(seconds: 5)}) {
  return tester.pumpWidget(widget).then((_) {
    return tester.pumpAndSettle(timeout);
  });
}
```

### Mocking with mocktail

Use mocktail for mocking:

```dart
import 'package:mocktail/mocktail.dart';

class MockRepository extends Mock implements Repository {}

class FakeEntity extends Fake implements Entity {}

// Register fallbacks
setUpAll(() {
  registerFallbackValue(FakeEntity());
});
```

### Bloc/Cubit Testing with bloc_test

For flutter_bloc, use bloc_test:

```dart
import 'package:bloc_test/bloc_test.dart';

blocTest<MyBloc, MyState>(
  'emits [Loading, Loaded] when successful',
  build: () => MyBloc(),
  act: (bloc) => bloc.add(LoadData()),
  expect: () => [
    MyState.loading(),
    MyState.loaded(data),
  ],
);
```

## Running Tests

### Run all tests
```bash
flutter test
```

### Run specific test type
```bash
flutter test test/unit/
flutter test test/widget/
flutter test integration_test/
```

### Run with coverage
```bash
flutter test --coverage
```

### Run specific test file
```bash
flutter test test/unit/core/utils/validators_test.dart
```

## Test Best Practices

1. **Name tests descriptively**: `testWidgets('should display error message when login fails', ...)`
2. **Use AAA pattern**: Arrange, Act, Assert
3. **Mock external dependencies**: Use mocktail for repositories, services
4. **Test states, not implementation**: Focus on observable behavior
5. **Keep tests independent**: Each test should run in isolation
6. **Use descriptive matchers**: `expect(find.text('Hello'), findsOneWidget)`

## Golden Tests (Optional)

If including golden tests:

1. Add to `pubspec.yaml`:
   ```yaml
   dev_dependencies:
     golden_toolkit: ^0.15.0
   ```

2. Create golden tests in `test/widget/golden/`:

   ```dart
   import 'package:flutter/material.dart';
   import 'package:flutter_test/flutter_test.dart';
   import 'package:golden_toolkit/golden_toolkit.dart';
   
   void main() {
     testGoldens('Button renders correctly', (tester) async {
       await tester.pumpWidget(
         MaterialApp(
           home: Scaffold(
             body: ElevatedButton(
               onPressed: () {},
               child: const Text('Click Me'),
             ),
           ),
         ),
       );
       
       await tester.pump();
       await expectLater(find.byType(ElevatedButton), matchesGoldenFile('button.png'));
     });
   }
   ```

## CI/CD Integration

For automated testing in CI:

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test
      - run: flutter analyze
```
