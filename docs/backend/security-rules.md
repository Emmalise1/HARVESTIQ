# Security rules

Rules live in `firebase/firestore.rules` and are referenced by
`firebase/firebase.json`.

## Model

- Only authenticated users can read or write anything.
- A user can only reach `users/{uid}` where `uid` equals their own token uid.
- Every record must carry `ownerUid` equal to the authenticated uid, so a user
  cannot create a record owned by somebody else.
- On update the same check applies, so an existing record cannot be transferred
  to another owner or reclaimed by a different account.
- Updates and creates validate `id`, `ownerUid`, `schemaVersion` and
  `clientUpdatedAt`, plus the subcollection name whitelist.
- Deletes require ownership as well.
- A catch-all rule denies everything else, including unauthenticated reads.

## Profile validation

`users/{uid}` accepts only documents whose `uid` matches the path, with a string
`fullName` shorter than 120 characters, a string `email` shorter than 254
characters, and a `preferences` map.

## Applying the rules

```
firebase use --add
firebase deploy --only firestore:rules
```

Rules must be deployed before the first real user signs in. A rejected write is
surfaced in the app as a synchronisation failure and the record stays on the
device.

## Credentials

No service account key, admin credential or private key belongs in this
repository or in the Flutter application. The Android configuration file
`google-services.json` identifies the project but is kept out of version control
and contains no server secret.

## Storage

Firebase Storage is not used in this integration. The application records a
bundled asset path for plot photographs and never uploads images, so no Storage
rules or buckets are required. If photo upload is added later, upload to
`users/{uid}/plots/{plotId}/...` and require matching ownership in Storage rules.
