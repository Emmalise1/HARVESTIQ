# HARVESTIQ cloud backend documentation

This folder documents the Firebase backend layer that sits alongside the existing
HARVESTIQ local storage. The application keeps working exactly as before on this
device; Firebase is an optional, additive backup and account layer.

## Current status

| Area | State |
| --- | --- |
| Application code for Authentication, Firestore and synchronisation | Implemented |
| Security rules and Firebase CLI configuration | Written in `firebase/` |
| Firebase project created and linked to this application | Not done. This repository contains no project id or credentials |
| `android/app/google-services.json` | Not present |
| Connection tested against a real Firebase project | Not performed |
| Firebase Storage | Not used, because the application has no photo or attachment upload |
| Download/restore of cloud records onto a new device | Not implemented; synchronisation is a local-first upload |

The application detects that Firebase is not configured, reports it in Settings
under Storage and sync, and continues in its original local-only mode. No
placeholder project ids, API keys or fake connection states are used anywhere.

## Documents

- [firebase-setup.md](firebase-setup.md): console steps to create the project, register the Android application and deploy rules.
- [architecture.md](architecture.md): how the backend is layered into the existing code.
- [firestore-schema.md](firestore-schema.md): collections, fields, document ids and timestamps.
- [security-rules.md](security-rules.md): ownership model and rule deployment.
- [offline-sync.md](offline-sync.md): queue, retry, deduplication and conflict handling.
- [data-migration.md](data-migration.md): moving existing local records into an account safely.
- [testing.md](testing.md): what is covered by tests, how to run them, and what still needs a real project.
