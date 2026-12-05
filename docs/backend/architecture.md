# Backend architecture

The backend is additive. `AppState` remains the single source of truth for the UI,
SharedPreferences remains the primary store, and the calculation engine never
touches the network.

```
lib/services/backend/
  harvest_backend.dart       creates Firebase once, or falls back to local-only mode
  cloud_auth.dart            CloudAuth contract, CloudSession, friendly failures
  firebase_cloud_auth.dart   Firebase Authentication implementation and error mapping
  cloud_store.dart           CloudStore contract, collections and operation kinds
  firestore_cloud_store.dart Firestore implementation scoped to users/<uid>
  cloud_documents.dart       record to document mapping, validation, lookup
  cloud_sync_service.dart    push, retry, conflict checks and migration
  sync_types.dart            SyncStatus, SyncReport, SyncService, local-only service
lib/data/
  app_state.dart             UI-facing state, local persistence, queueing
  farm_snapshot.dart         the persisted farm dataset and pending operations
```

## Startup

`main()` calls `HarvestBackend.create()` before `AppState.initialise()`.

1. `Firebase.initializeApp()` is attempted with a 15 second timeout.
2. On success the backend exposes `FirebaseCloudAuth` and `FirestoreCloudStore`,
   and `sync` becomes `CloudSyncService`.
3. On failure the backend keeps `UnavailableCloudAuth` and
   `LocalOnlySyncService`; the failure is logged and summarised in Settings.
   The application still starts and every offline feature still works.

## Session handling

- Cloud sessions are restored from Firebase Authentication persistence on start.
- Guest and demonstration sessions remain local and are never uploaded.
- A local account (the previous salted hash flow) is still available when the
  build has no Firebase configuration, so existing devices are not locked out.
- When Firebase is configured, registration and sign-in no longer create local
  password hashes; Firebase Authentication owns the credentials.

## Storage model

Every record is still written to SharedPreferences first, one dataset per owner
id. Cloud writes happen after the local write succeeds, and only for pending
operations. A failed cloud write therefore cannot lose or block local data.

## Existing screens

The screens were not redesigned. Authentication calls gained cloud-aware
behaviour for registration, login, password reset and account deletion. Settings
keeps its Storage and sync card and adds a backup action and cloud status lines.
Session badges gain a Cloud label.
