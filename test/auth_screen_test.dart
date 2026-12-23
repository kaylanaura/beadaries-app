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

    testWidgets('shows error for invalid email', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('shows error when registration password is too short', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Ailin');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'ailin@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(2), '123');
      await tester.enterText(find.byType(TextFormField).at(3), '123');

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('At least 6 characters'), findsOneWidget);
    });

    testWidgets('shows error when registration passwords do not match', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Ailin');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'ailin@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'different123');

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('shows error when registration name is empty', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(1),
        'ailin@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'password123');

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your name'), findsOneWidget);
    });

    testWidgets('shows error when registration email is empty', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Ailin');
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'password123');

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('shows error when registration password is empty', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Ailin');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'ailin@gmail.com',
      );

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your password'), findsOneWidget);
    });
  });
  testWidgets('toggles password visibility', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
  });
  testWidgets(
    'shows guest access again when switching from Admin to Customer',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Continue as Guest'), findsNothing);

      await tester.tap(find.text('Customer'));
      await tester.pumpAndSettle();

      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    },
  );
  testWidgets('hides registration fields when switching to Admin', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsNothing);
    expect(find.text('Confirm password'), findsNothing);
    expect(find.text('Enter Studio'), findsOneWidget);
  });
  testWidgets('shows error when confirm password is empty', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Ailin');
    await tester.enterText(find.byType(TextFormField).at(1), 'ailin@gmail.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
