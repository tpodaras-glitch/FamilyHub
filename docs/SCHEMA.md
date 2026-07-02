# Firestore Schema

## Collections

### `families/{familyId}`

| Field | Type | Description |
|-------|------|-------------|
| name | string | Display name, e.g. "Smith Family" |
| inviteCode | string | 6-char code for joining |
| createdBy | string | UID of creating parent |
| createdAt | timestamp | Creation time |
| locationRetentionDays | int | History retention (default 30) |

### `members/{uid}`

Document ID = Firebase Auth UID.

| Field | Type | Description |
|-------|------|-------------|
| familyId | string | Reference to family |
| displayName | string | Member name |
| email | string | Account email |
| role | string | `parent`, `child`, `guest` |
| photoUrl | string? | Profile photo |
| latitude | number? | Current latitude |
| longitude | number? | Current longitude |
| batteryLevel | int? | 0–100 |
| lastSeen | timestamp? | Last location upload |
| currentPlaceId | string? | Place member is inside |
| currentPlaceName | string? | Denormalized place name |
| fcmToken | string? | Device token for push notifications |
| sosActive | bool | True while SOS is unresolved |
| sosTriggeredAt | timestamp? | When SOS was sent |

### `places/{placeId}`

| Field | Type | Description |
|-------|------|-------------|
| familyId | string | Owning family |
| name | string | e.g. "Home", "School" |
| latitude | number | Center point |
| longitude | number | Center point |
| radius | number | Meters (50–1000) |
| type | string | `home`, `school`, `activities`, `friends`, `emergency`, `other` |
| arrivalAlerts | bool | Notify on enter |
| departureAlerts | bool | Notify on leave |
| createdAt | timestamp | Creation time |

### `locationHistory/{pointId}`

| Field | Type | Description |
|-------|------|-------------|
| familyId | string | Owning family |
| memberId | string | Member UID |
| latitude | number | GPS latitude |
| longitude | number | GPS longitude |
| timestamp | timestamp | When recorded |
| placeId | string? | Place at time of recording |
| placeName | string? | Denormalized |
| batteryLevel | int? | Battery at time |

### `alerts/{alertId}`

| Field | Type | Description |
|-------|------|-------------|
| familyId | string | Owning family |
| memberId | string | Who triggered alert |
| memberName | string | Denormalized name |
| type | string | `arrival`, `departure`, `missedArrival`, `sos`, `checkIn` |
| message | string | Human-readable text |
| placeId | string? | Related place |
| placeName | string? | Denormalized |
| latitude | number? | SOS location |
| longitude | number? | SOS location |
| timestamp | timestamp | When fired |
| read | bool | Seen by parent |

## Security Model

- All reads/writes require authentication
- Users can only access data where `familyId` matches their member document
- Parents can update member roles and delete members
- Members can only write their own location data
- Alerts are created by Cloud Functions only (clients cannot create alerts)

## Example Alert Messages

- `"Anna arrived at School"`
- `"John left Home"`
- `"Emma did not arrive at Football practice"` (Phase 2)
