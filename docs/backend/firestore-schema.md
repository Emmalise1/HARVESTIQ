# Firestore collection structure

All private data lives under the authenticated user's document. Document ids are
the stable ids already used on the device, so repeated uploads update the same
document instead of creating duplicates.

```
users/{uid}
  plots/{plotId}
  calculations/{calculationId}
  schedules/{scheduleId}
  applications/{applicationId}
  seasons/{seasonId}
  products/{productId}
  crops/{cropId}
```

Every record document contains:

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | string | Same value as the document id |
| `ownerUid` | string | Firebase Authentication uid, enforced by rules |
| `schemaVersion` | number | Currently `1` |
| `clientUpdatedAt` | string | ISO-8601 time of the local record, used for conflict checks |
| other fields | mixed | The existing local record JSON, unchanged |

The existing models keep their own `ownerId` field so a record can still be read
back on the device after a local restore. Ownership in the cloud is decided by
`ownerUid` and the document path.

## users/{uid}

| Field | Type |
| --- | --- |
| `uid` | string |
| `fullName` | string |
| `email` | string |
| `updatedAt` | ISO-8601 string |
| `preferences` | map: `areaUnit`, `weightUnit`, `currency`, `language`, `remindersEnabled`, `textScale`, `seenOnboarding` |

The profile document is written with merge so a later partial update cannot erase
preferences.

## plots/{plotId}

`name`, `areaValue`, `areaUnit`, `soilType`, `cropId`, `plantingDate`,
`expectedHarvestDate`, `location`, `notes`, `photoAsset`, `archived`, `isDemo`,
`createdAt`, `updatedAt`.

## calculations/{calculationId}

`plotId`, `plotName`, `areaHectares`, `areaLabel`, `soilType`, `cropId`,
`cropName`, `targets` (n, p2o5, k2o), `lines` (selected products, required kg,
bags, costs, nutrient supply), `balances`, `totalCost`, `totalBags`,
`totalRequiredKg`, `totalPurchasedKg`, `currency`, `method`, `explanation`,
`warnings`, `sourceLabel`, `provenance`, `createdAt`, `plantingDate`, `notes`.

Calculations are stored as immutable snapshots. Editing a product price later does
not rewrite history.

## schedules/{scheduleId}

`calculationId`, `plotId`, `plotName`, `cropName`, `productId`, `productName`,
`productLabel`, `stageKey`, `stageName`, `date`, `quantityKg`, `status`,
`method`, `datesEstimated`, `completedAt`, `reminderEnabled`, `notes`.

## applications/{applicationId}

`scheduleEntryId`, `plotId`, `plotName`, `cropName`, `productId`, `productName`,
`productLabel`, `stageName`, `plannedKg`, `actualKg`, `date`, `createdAt`,
`notes`, `edits` (field, from, to, at).

## seasons/{seasonId}

`name`, `plotId`, `plotName`, `cropName`, `plantingDate`, `harvestDate`,
`harvestQuantity`, `yieldUnit`, `plannedSpend`, `actualSpend`, `observations`,
`createdAt`.

## products and crops

The user-editable libraries are synchronised so a custom product or crop created
on one device is not silently lost. They use the same ownership fields.

## Demonstration data

Records flagged `isDemo` are never uploaded. They exist to make the demo farm
usable and must not appear in a real account.
