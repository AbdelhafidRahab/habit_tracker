import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/di/dependency_injection.dart';
import 'package:habit_tracker/my_app.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await getIt.reset();
    await setupDependencyInjection();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('app mounts and shows splash', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    expect(find.text('Habit Tracker'), findsWidgets);
    // Flush splash timer so no pending timers remain.
    await tester.pump(const Duration(seconds: 2));
  });
}
