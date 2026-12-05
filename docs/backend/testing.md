# Testing the backend

## Commands

```
flutter analyze
flutter test
flutter build apk --debug
```

## Automated coverage in this repository

`test/backend_sync_test.dart` runs the real `AppState` and `CloudSyncService`
against an in-memory `CloudStore` and `CloudAuth`:

- registration adopts guest records and rewrites ownership to the cloud uid;
- changes upload once and repeated migration creates no duplicate documents;
- a newer cloud document is not overwritten and is reported as a conflict;
- offline writes stay queued, then upload when the connection returns;
- invalid records are refused and kept on the device;
- failed cloud writes keep local records and leave the queue intact;
- cloud authentication errors reach the sign-in screen as a readable message;
- password reset uses the cloud service;
- signing out and back in restores the account's device records;
- cloud documents carry owner, schema and timestamp metadata.

Existing suites continue to cover the local account flow, the calculator, demo
data, layout and the offline application start.

## Not covered yet

- A real Firebase project. No project id or credentials exist in this
  repository, so a live connection has not been tested.
- Firebase Emulator Suite authentication, Firestore and rules tests. The CLI is
  not installed in this environment and rules unit testing needs its own Node
  setup.

## Adding emulator tests

1. Install the Firebase CLI and Java, then run from the repository root:

```
firebase emulators:start --only auth,firestore
```

2. In a dedicated test, call `Firebase.initializeApp()` for the emulator host,
   then point `FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099)` and
   `FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080)`.
3. Reuse `CloudSyncService` with `FirestoreCloudStore`; the rest of the app code
   does not change.
4. Run the same scenarios as `backend_sync_test.dart` and assert that a second
   user cannot read or write the first user's documents.

Rules unit tests can be added with `@firebase/rules-unit-testing` in the
`firebase/` folder; they need `npm install` there, which this repository does not
include.
