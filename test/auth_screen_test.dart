import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beadaries_prototype/screens/auth/auth_screen.dart';

void main() {
  group('AuthScreen Widget Tests', () {
    testWidgets('displays customer sign in screen', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      expect(find.text('beadaries'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
    });

    testWidgets('shows registration fields when Register is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
    });

    testWidgets('shows validation errors when sign in fields are empty', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('hides guest access when Admin is selected', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Enter Studio'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsNothing);
    });
  });
}
