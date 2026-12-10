import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickie_share/app.dart';
import 'package:quickie_share/core/di/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('first launch shows the welcome screen, then permissions (no profile step)', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(configureDependencies);
    await tester.pumpWidget(const ProviderScope(child: QuickieApp()));
    await tester.pumpAndSettle();

    expect(find.text('Share files in a flash'), findsOneWidget);
    expect(find.text('No ads'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Allow access to share'), findsOneWidget);
    expect(find.text('Set up your profile'), findsNothing);

    await sl.reset();
  });
}
