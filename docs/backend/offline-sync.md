# Offline-first synchronisation

The calculator, plotting, scheduling, application records and seasonal records
never wait for the network. Only the upload step does.

## Write path

1. A user action changes `AppState` in memory.
2. The change is written to SharedPreferences immediately.
3. One pending operation is queued as `type` plus `recordId`.
4. If a cloud account is signed in, a background push starts.

Nothing in steps 1 to 3 depends on Firebase. A device that has never been online
behaves exactly like the original application.

## Pending operations

Operations are stored inside the same per-user dataset, so they survive restarts
and force-closes. Types are explicit (`plot.upsert`, `plot.delete`,
`calculation.upsert`, `schedule.delete`, `application.upsert` and so on), and
legacy type names from earlier builds are still understood.

- Repeating the same operation replaces the older queue entry instead of stacking.
- Deleting a calculation or plot also queues deletion of its schedule entries.
- The queue is capped at 200 entries, oldest first, to bound storage.

## Push rules

- The document id is the record id. A retry updates the same document, so a
  repeated sync cannot duplicate a record.
- Before writing, the existing document is read. If its `clientUpdatedAt` is
  newer than the local record, the write is refused and counted as a conflict.
  The cloud copy and the local copy are both kept; nothing is overwritten.
- If the timestamps match, the document is treated as already up to date.
- A delete is skipped when the cloud copy has been modified more recently than
  the moment the local delete happened.
- Validation runs before every write. Invalid records are reported and never sent.
- A failed record does not block the rest of the queue.
- Pending operations are only cleared when the whole push reports success with
  no failures. Failed operations stay queued for the next attempt.

## When synchronisation starts

- After a local change, when a cloud account is signed in.
- When connectivity returns, through `connectivity_plus`.
- On app start after a cloud session is restored, if the queue is not empty.
- When the dashboard is pulled to refresh, or Settings reports Sync now is pressed.
- Immediately after a successful cloud sign-in that adopts guest data.

The dashboard pull-to-refresh already called `syncNow()`; it now reaches the cloud
service when one is configured.

## Status reporting

`SyncStatus` is `idle`, `notConfigured`, `offline`, `syncing`, `synced` or
`failed`. `SyncReport` also counts uploaded, unchanged, skipped, conflicting and
failed records. Settings shows the message from the last attempt, and the pending
count comes from the queue itself.

## Conflict policy

Last local write wins only when it is genuinely newer. A newer cloud document is
never replaced, a record with an equal timestamp is not rewritten, and unrelated
records are never touched by a single-record conflict. There is no merge prompt
because the application has no UI for one; the conflict is reported in the sync
message instead.

## Current limit

Synchronisation uploads local changes. It does not download cloud records into a
new device yet. Adding a safe download requires a merge review screen and is
tracked as future work in the top-level README.
