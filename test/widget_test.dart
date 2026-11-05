import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expense_tracker/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Expense Tracker shows login when unauthenticated', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();
    expect(find.text('ExpenseTracker+'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
  });
}
