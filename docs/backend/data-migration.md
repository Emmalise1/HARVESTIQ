# Data migration

Existing HARVESTIQ data is never deleted or replaced during Firebase setup.

## What stays the same

- SharedPreferences keeps its keys and JSON structure.
- Local records remain readable without a cloud account.
- Demonstration records stay local and are excluded from uploads.

## Guest data when an account is created

A guest session stores data under the owner id `guest`. When the guest signs up
or signs in with the cloud, the existing records are re-keyed to the new uid and
queued for upload. This happens in memory and is then persisted under the new
uid, so a failed cloud upload still leaves the records on the device.

Only non-demonstration plots, calculations, schedule entries, applications and
seasons are adopted. Locally added products and crops are adopted when their ids
do not clash with the bundled library.

## Backing up an existing account

An account created before this integration has local records under a local uid.
After signing in with a cloud account, Settings shows "Back up records on this
device". This calls `AppState.migrateToCloud()`, which:

1. Requires a signed-in cloud account and refuses demonstration sessions.
2. Builds one operation for every non-demonstration record in every collection.
3. Validates each record before sending it (plot name and area, calculation crop
   and area, schedule date and quantity, application plot and quantity, season
   plot and yield, product name and bag size, crop name).
4. Uploads through the same idempotent push used by normal synchronisation.
5. Clears the pending queue only when the whole run succeeds.
6. Records the successful migration time under
   `harvestiq.migration.v1.<uid>` for the current account.

## Failure handling

- An invalid record is counted as failed, reported in the migration message, and
  kept locally. It is not uploaded.
- A network failure leaves the records and the queue untouched.
- Repeating the migration is safe: documents are keyed by record id and records
  already up to date are counted as unchanged.
- Signing out does not remove local data. Deleting an account removes that
  account's local dataset and migration flag, and asks Firebase to delete the
  cloud documents and the authentication user.

## Users who have never connected

The application opens without a network, without Firebase, and without a cloud
account. Local records, calculations and schedules behave exactly as before, and
the sync card states that cloud backup is not configured for the installation.
