import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lounes_store/core/utils/version_compare.dart';
import 'package:lounes_store/features/store/presentation/store_providers.dart';
import 'package:lounes_store/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('VersionCompare detects newer GitHub release tags accurately', () {
    expect(VersionCompare.isNewer('v1.0.1', '1.0.0'), isTrue);
    expect(VersionCompare.isNewer('v1.2.0', 'v1.1.9'), isTrue);
    expect(VersionCompare.isNewer('v2.0', '1.9.9+5'), isTrue);
    expect(VersionCompare.isNewer('v1.0.0', '1.0.0'), isFalse);
    expect(VersionCompare.isNewer('v0.9.5', '1.0.0'), isFalse);
    expect(VersionCompare.formatBytes(27921326), '26.6 MB');
  });

  testWidgets('Lounes Store boots cleanly with GYMY pre-loaded', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [storePrefsProvider.overrideWithValue(prefs)],
        child: const LounesStoreApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('LOUNES STORE'), findsOneWidget);
    expect(find.text('GYMY'), findsWidgets);
    expect(find.text('STORE'), findsOneWidget);
    expect(find.text('UPDATES'), findsOneWidget);
    expect(find.text('MY APPS'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
  });
}
