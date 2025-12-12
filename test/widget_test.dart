import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_task/presentation/app/app_widget.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: AppWidget(),
      ),
    );

    // Verify that the app starts with "Hoy"
    expect(find.text('Hoy'), findsOneWidget);
  });
}
