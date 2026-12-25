// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
// #endif
import 'package:flutter_test/flutter_test.dart';
// #if bloc
import 'package:get_it/get_it.dart';
// #endif
import 'package:material_ui/material_ui.dart';
import 'package:scaffold_app/core/error/failure.dart';
import 'package:scaffold_app/core/error/result.dart';
import 'package:scaffold_app/features/sample/data/memory_sample_repository.dart';
import 'package:scaffold_app/features/sample/domain/sample_item.dart';
// #if bloc
import 'package:scaffold_app/features/sample/domain/sample_repository.dart';
// #endif
import 'package:scaffold_app/features/sample/presentation/sample_screen.dart';
// #if riverpod
import 'package:scaffold_app/features/sample/sample_providers.dart';

// #endif

/// Works until [offline] is set.
class FlakyRepository extends MemorySampleRepository {
  bool offline = false;

  Future<Result<T>> _try<T>(Future<Result<T>> Function() work) async =>
      offline ? const Err(Offline()) : await work();

  @override
  Future<Result<List<SampleItem>>> all() => _try(super.all);

  @override
  Future<Result<SampleItem>> add(String title) => _try(() => super.add(title));

  @override
  Future<Result<void>> remove(String id) => _try(() => super.remove(id));
}

void main() {
  late FlakyRepository repository;

  setUp(() => repository = FlakyRepository());

  /// The real screen, with only the data swapped.
  Future<void> open(WidgetTester tester) async {
    // #if bloc
    addTearDown(GetIt.instance.reset);
    GetIt.instance.registerSingleton<SampleRepository>(repository);
    await tester.pumpWidget(const MaterialApp(home: SampleScreen()));
    // #endif
    // #if riverpod
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sampleRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: SampleScreen()),
      ),
    );
    // #endif
    await tester.pumpAndSettle();
  }

  Future<void> add(WidgetTester tester, String title) async {
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), title);
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
  }

  testWidgets('add an item, then remove it', (tester) async {
    await open(tester);
    await add(tester, 'Water the plants');
    expect(find.text('Water the plants'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove Water the plants'));
    await tester.pumpAndSettle();
    expect(find.text('Water the plants'), findsNothing);
  });

  testWidgets('an empty title is refused', (tester) async {
    await open(tester);
    await add(tester, '  ');
    expect(find.text('This can’t be empty.'), findsOneWidget);
  });

  testWidgets('failing to load offers another go', (tester) async {
    repository.offline = true;
    await open(tester);
    expect(find.text(const Offline().message), findsOneWidget);

    repository.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('failing to add keeps the list', (tester) async {
    await open(tester);
    repository.offline = true;
    await add(tester, 'Never saved');
    expect(find.text(const Offline().message), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the last item says so', (tester) async {
    await open(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Nothing here yet.'), findsOneWidget);
  });
}
