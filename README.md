# Beadaries: Online Reservation and Visual Catalogue System

Beadaries is a Flutter app for a handmade bead accessories business. Customers browse a visual catalogue, ask an AI stylist for design ideas and request reservations. The owner manages products and approves or rejects reservations.

TMA3084 Software Engineering Laboratory, Group 28 (WinX), Semester 1, 2026/2027, UNIMAS. Client: Aryanna Arabella Binti Arwan (owner of Beadaries).

Requirement IDs in this repository follow SRS v2.0 (Section 3.2). Admin product management is **FR-09**. Some older branch names and file headers still say FR-06, which refers to the same requirement.

## What works

| Area | Status | Requirements |
|---|---|---|
| Sign-in, customer registration, role-checked admin entry, guest browsing | Implemented. Reserving needs a signed-in account. | FR-08 |
| Catalogue with live four-state availability badges (Available, Pending, Reserved, Sold Out) | Implemented | FR-01 |
| Search and filters: category, material, price range, available only, with Clear Filters | Implemented | FR-02 |
| Product details with image gallery and Reserve button that follows availability | Implemented | FR-03 |
| Admin inventory: add, edit, stock toggle, archive, image upload (Cloud Firestore and Firebase Storage) | Implemented | FR-09 |
| AI design recommender using Gemini through Firebase AI Logic | Implemented | FR-AI-01 to FR-AI-04 |
| Reservation request, stock lock, status tracking and admin approval | **Demo only**: kept in memory in `ReservationStore`, so it resets when the app restarts. The Firestore rules for reservations are ready. Moving the data to Firestore is the next step. | FR-04 to FR-07 |

### AI recommender

- Model: `gemini-3.5-flash-lite`, called with `firebase_ai` (Firebase AI Logic). There is no Gemini API key in the app or in this repository.
- The customer picks occasion, style, colours, accessory type and budget from fixed options. Only these choices are sent, with no personal data (NFR-AI-04).
- The prompt is grounded in the pieces that are currently Available and within budget. The answer must be valid JSON, and product IDs that are not in the catalogue are dropped.
- Limits: 5 second timeout and 10 requests per hour (the hourly count is kept in memory and resets when the app restarts).
- If Gemini fails, times out or the app is offline, the screen shows a fallback message with matching available pieces (or a connection message when the catalogue cannot load) and a Retry AI button.
- Customers can rate a suggestion and send the design notes to the reservation form. Each recommendation is logged in `ai_recommendations`.

## Requirements

- Flutter 3.50.0 and a compatible Dart SDK (see `pubspec.yaml`).
- A Firebase project with Email/Password Authentication, Cloud Firestore, Cloud Storage and Firebase AI Logic (Gemini Developer API) enabled.
- Firebase App Check: Play Integrity on Android release builds, the debug provider on debug builds, and reCAPTCHA Enterprise on web.
- Firebase CLI for deploying rules and hosting.

`lib/firebase_options.dart` holds the public Firebase project identifiers. They are not secrets. Data is protected by the security rules and App Check. To add or change a platform, run FlutterFire:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

Do not commit service-account files, keystores, `key.properties` or any API key.

## Run locally

```powershell
flutter pub get
flutter run -d chrome
```

For Android, start an emulator or connect a phone, then run `flutter run`. On a debug build, register the App Check debug token shown in the log in the Firebase console, otherwise AI requests are refused.

Inventory uses Firestore by default. For a UI-only inventory demo:

```powershell
flutter run -d chrome --dart-define=USE_MOCK_DATA=true
```

Firebase Authentication is still required in mock mode.

## Firebase setup

1. Enable Email/Password in Firebase Authentication. Create a Firestore database and a Storage bucket. Enable Firebase AI Logic.
2. Select the project with `firebase use --add`.
3. Create an admin account in Firebase Authentication. In Firestore, create `users/{uid}` with that account's `email`, `displayName` and `role: "admin"`. Customer accounts get a `customer` profile when they register. Clients cannot give themselves admin access.
4. Deploy the rules:

```powershell
firebase deploy --only firestore:rules,storage
```

Security rules in short:

- `products`: anyone can read, only admin can create or update, nobody can delete (products are archived instead).
- `reservations`: a signed-in customer can create a Pending reservation for themselves and read their own. Admin can read all and set a Pending reservation to Approved or Rejected.
- `ai_recommendations`: a signed-in user can create their own log and update only `feedbackRating` (+1 or -1).
- Storage product images: only admin can upload (JPG or PNG, under 5 MB). Images can only be read by signed-in users, so the guest catalogue uses the bundled images in `assets/images/products/`.

## Validation and CI

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
flutter build web --release
```

GitHub Actions (`.github/workflows/flutter.yml`) runs on every push and pull request:

1. format check, `flutter analyze`, tests with coverage, and a **60% line coverage gate**
2. web release build
3. on push to `main`: deploy the web build to Firebase Hosting, then build the release APK (signing details come from GitHub Secrets) and upload it as the `beadaries-apk` artifact

The `test/` folder has 17 test files covering the admin provider and form, validators, catalogue search and filters, product details, login, the AI recommender and fallback, and the reservation store.

## Architecture

Layered client on a serverless backend (Firebase):

- **Screens and widgets** (`lib/screens`, `lib/widgets`) show state and forward user actions.
- **State** (`lib/providers`, `lib/services/reservation_store.dart`): `AdminProductProvider` owns the shared inventory stream used by the Admin Inventory tab and the Catalogue. `ReservationStore` holds the reservation demo state.
- **Data access** (`lib/services`): `ProductRepository` (Firestore and mock versions) and `AiRecommenderService` (Gemini and mock versions), so the app and tests can run without Firebase.
- **Models and validators** (`lib/models`, `lib/utils`).
- **Backend**: Firebase Authentication, Cloud Firestore, Firebase Storage, Firebase AI Logic and App Check.

## Project documents

The SRS (v2.0) and SDS are kept in `docs/`. The SDS design decisions that differ from the SRS wording (Firebase AI Logic instead of a Cloud Functions proxy, Android as the target platform) are recorded as change requests under SRS Section 4.4.

Stakeholder acceptance, peer-contribution records and AI-use logs (LOGAI) must come from genuine project activity. This repository does not replace them.
