// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:beadaries_prototype/screens/auth/auth_screen.dart';

class FakeDb implements FirebaseFirestore {
  FakeDb({this.profile, this.fail = false});

  Map<String, dynamic>? profile;
  final bool fail;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      FakeCollection(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCollection implements CollectionReference<Map<String, dynamic>> {
  FakeCollection(this.db);
  final FakeDb db;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => FakeDoc(db);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeDoc implements DocumentReference<Map<String, dynamic>> {
  FakeDoc(this.db);
  final FakeDb db;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    if (db.fail) {
      throw FirebaseException(plugin: 'firestore', message: 'No access');
    }
    return FakeSnapshot(db.profile);
  }

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    db.profile = data;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  FakeSnapshot(this.value);
  final Map<String, dynamic>? value;

  @override
  bool get exists => value != null;

  @override
  Map<String, dynamic>? data() => value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> open(WidgetTester tester, FakeDb db) async {
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: AuthScreen(
        auth: MockFirebaseAuth(),
        firestore: db,
        homeBuilder: (role) => Scaffold(body: Text('home ${role.name}')),
      ),
    ),
  );
}

Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'a@test.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  final label = find.text('Sign In').evaluate().isEmpty
      ? 'Enter Studio'
      : 'Sign In';
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('registers a customer and saves the profile', (tester) async {
    final db = FakeDb();
    await open(tester, db);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ailin');
    await tester.enterText(fields.at(1), 'a@test.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('home customer'), findsOneWidget);
    expect(db.profile?['role'], 'customer');
  });

  testWidgets('creates a missing customer profile', (tester) async {
    final db = FakeDb();
    await open(tester, db);
    await signIn(tester);

    expect(find.text('home customer'), findsOneWidget);
    expect(db.profile?['role'], 'customer');
  });

  testWidgets('lets an admin into the studio', (tester) async {
    await open(tester, FakeDb(profile: {'role': 'admin'}));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await signIn(tester);

    expect(find.text('home admin'), findsOneWidget);
  });

  testWidgets('blocks a customer from the studio', (tester) async {
    await open(tester, FakeDb(profile: {'role': 'customer'}));
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await signIn(tester);

    expect(find.text('Unauthorized access.'), findsOneWidget);
  });

  testWidgets('shows a profile loading error', (tester) async {
    await open(tester, FakeDb(fail: true));
    await signIn(tester);

    expect(
      find.text('Could not load your account profile. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('continues as guest', (tester) async {
    await open(tester, FakeDb());
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('home customer'), findsOneWidget);
  });
}
