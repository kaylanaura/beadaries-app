import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

import 'package:beadaries_prototype/screens/auth/auth_screen.dart';

void main() {
  group('AuthScreen Widget Tests', () {
    // Initial screen
    testWidgets('displays customer sign in screen', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      expect(find.text('beadaries'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Customer'), findsOneWidget);
    });

    testWidgets('shows customer email hint', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    });

    testWidgets('shows welcome back subtitle for customer', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      expect(find.text('Welcome back'), findsOneWidget);
    });

    // Registration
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

    testWidgets('shows registration subtitle', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Create your account'), findsOneWidget);
    });

    testWidgets('returns to sign in when Register is tapped again', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Full name'), findsOneWidget);

      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Full name'), findsNothing);
      expect(find.text('Welcome back'), findsOneWidget);
    });

    // Sign-in validation
    testWidgets('shows validation errors when sign in fields are empty', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('shows error for invalid email', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('rejects email containing spaces', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'ailin @gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('rejects whitespace-only email', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.enterText(find.byType(TextFormField).at(0), '   ');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email'), findsOneWidget);
    });

    // Registration validation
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

    testWidgets('rejects whitespace-only registration name', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), '   ');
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

    testWidgets('shows error when confirm password is empty', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Ailin');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'ailin@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');

      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    // Role switching
    testWidgets('hides guest access when Admin is selected', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Enter Studio'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsNothing);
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

    testWidgets('shows admin email hint when Admin is selected', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextFormField, 'Admin email'), findsOneWidget);
    });

    testWidgets('shows admin subtitle', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Owner Studio • Inventory & Approvals'), findsOneWidget);
    });

    testWidgets('resets form fields when switching roles', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'test@gmail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Customer'));
      await tester.pumpAndSettle();

      final emailField = tester.widget<TextFormField>(
        find.byType(TextFormField).at(0),
      );

      final passwordField = tester.widget<TextFormField>(
        find.byType(TextFormField).at(1),
      );

      expect(emailField.controller!.text, isEmpty);
      expect(passwordField.controller!.text, isEmpty);
    });

    // Password visibility
    testWidgets('toggles password visibility', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('password visibility can be toggled twice', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });
  });
  testWidgets('shows error when guest access fails', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    await tester.tap(find.text('Continue as Guest'));
    await tester.pump();

    expect(
      find.text('Unable to continue as guest. Please try again.'),
      findsOneWidget,
    );
  });
  testWidgets('handles sign-in failure', (tester) async {
    final mockAuth = MockFirebaseAuth();

    await tester.pumpWidget(MaterialApp(home: AuthScreen(auth: mockAuth)));

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'unknown@gmail.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');

    await tester.tap(find.text('Sign In'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
  });
}
