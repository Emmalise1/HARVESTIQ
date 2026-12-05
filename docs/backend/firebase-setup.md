# Firebase setup

The application code is ready for Firebase, but it is not connected. Cloud
features only activate after a real Firebase project is created and its Android
configuration is added to this repository. Until then the app runs in local-only
mode and says so in Settings.

Existing Android identity, which must be registered in Firebase unchanged:

- Application id: `com.example.fertiliser_calculator`
- Namespace: `com.example.fertiliser_calculator`

## 1. Create the project

1. Open the Firebase console and create a project (for example `harvestiq-prod`).
2. Google Analytics is not required for the features used here.
3. Enable Authentication, then the Email/Password sign-in provider.

## 2. Register the Android application

1. Add an Android app with the exact application id above.
2. Give it a nickname such as `HARVESTIQ Android`.
3. Download `google-services.json`.
4. Place it at `android/app/google-services.json`.
5. Do not add it to version control. It is already listed in `.gitignore`.

`android/app/build.gradle.kts` applies the Google Services Gradle plugin only when
that file exists, so the project builds before and after configuration.

## 3. Create the Firestore database

1. Create a Cloud Firestore database in production mode.
2. Choose a region close to the farmers you serve.
3. Deploy the rules in `firebase/firestore.rules` before opening the app to users.

## 4. Optional: FlutterFire CLI

The Android build reads its Firebase options from `google-services.json`, so the
generated `lib/firebase_options.dart` file is not required for this application.
If you also target iOS, web, macOS or Windows, run:

```
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>
```

Then pass the generated options to `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
inside `HarvestBackend.create()` in `lib/services/backend/harvest_backend.dart`.
Keep the generated file out of version control if your team prefers.

## 5. Deploy rules

Install the Firebase CLI once, then from the repository root:

```
firebase login
firebase use --add
firebase deploy --only firestore:rules
```

The rules file path is declared in `firebase/firebase.json`.

## 6. Verify the connection

1. Rebuild the application: `flutter run` or `flutter build apk --debug`.
2. In the app, open Settings, then Storage and sync.
3. The card should say cloud backup is ready. If it still reports local storage,
   check the debug log for the `HARVESTIQ cloud backend unavailable` line, which
   includes the Firebase initialisation error.
4. Create an account, add a plot, and confirm the document appears under
   `users/<uid>/plots` in the Firestore console.
5. Sign out, sign in again, and confirm the plot is still present.

## What cannot be completed without you

Creating the project, enabling the sign-in provider, downloading
`google-services.json` and deploying rules require access to your Firebase
account. Tell me when the file is in place and I will run the build and walk
through the connection checks with real project configuration.
