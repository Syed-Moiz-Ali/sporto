# SPORTO — Referee App Frontend Integration Guide

**Date:** 09 December 2026  
**Audience:** Referee mobile/web frontend developers  
**Repository:** [spvn81/sporto-backend](https://github.com/spvn81/sporto-backend)  
**Branch:** `main`  
**Backend snapshot:** [`76c036d1760d7c4bf34cee73a48fd848b6a45fb0`](https://github.com/spvn81/sporto-backend/commit/76c036d1760d7c4bf34cee73a48fd848b6a45fb0)  
**Comparison baseline:** `0f5f0eea2f8ee957e2b02c5e25c1a27f39d9be47` (06 December handover)  
**Deployment:** [Run 48363311360 — successful](https://github.com/spvn81/sporto-backend/actions/runs/48363311360)

> This is the Referee-role frontend integration delta, not a new backend specification. It is based on the pinned Laravel routes, controllers, resources, services, and Postman collections. The actual frontend repository and its last integrated backend commit were not supplied. Check existing integrations before editing. JSON responses below are illustrative excerpts, not full live captures. The backend remains the authority for eligibility, financial state, and all mutations.

## 1. Updated Postman collections

Import these three updated collections. The counts include separate request scenarios for the same route, not just unique endpoints.

| Collection and download location | Previous requests | Current requests | New request | Other changes |
|---|---:|---:|---|---|
| [postman/Referee/referee-booking.postman_collection.json](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/postman/Referee/referee-booking.postman_collection.json) | 13 | 14 | Start Extended Session | Invitations, accept/reject, booking tabs, details, session state, Start OTP examples |
| [postman/Referee/match.php.postman_collection.json](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/postman/Referee/match.php.postman_collection.json) | 22 | 23 | Verify Captain OTP | Match details, readiness, Toss, scoring, delay/resume, results and awards |
| [postman/Referee/referee.php.postman_collection.json](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/postman/Referee/referee.php.postman_collection.json) | 31 | 31 | None | Dashboard, statistics, match request list, wallet, earnings, receipts and CSV statements |
| **Total** | **66** | **68** | **2** | No request removals in these collections in this comparison |

The Referee bank and weekly availability collections did not change in this comparison. Do not overwrite unrelated collections, environment values, saved scripts, or authentication settings. Maintain one route-file collection rather than merging the three collections.

### Environment and authentication

- Download the actual JSON using GitHub's Raw/Download action and import into Postman.
- Set the existing `base_url` and/or `referee_base_url` to the API server origin, consistent with the imported requests. Do not append `/api/v1/referee` twice.
- Use the authenticated **Referee** bearer token in the existing environment. User and Partner tokens/actions have separate purposes.
- Set the correct `booking_id`, `assignment_id`, `match_id` or `matchId`, `booking_otp`, `captain_team_slot`, `captain_match_otp`, `wallet_transaction_id` and sport/roster IDs as required by the collection. The path names `match_id` and `matchId` are merely Postman variable names for the same match identity.
- Use valid fixture data and a valid future booking date for development requests. Saved examples are not credentials or guarantees of current availability.
- Send `Accept: application/json`, `Authorization: Bearer <referee_token>`, and `Content-Type: application/json` for JSON mutations. Do not send JSON bodies on normal GET reads. Real file-upload contracts remain unchanged.

## 2. Frontend integration priorities

| Priority | Screen / module | Required integration change |
|---|---|---|
| P0 | Requests | Separate booking invitations from independent tournament assignments. Use `assignment_id` for accept/reject, and respect the current action flags. |
| P0 | Booking details and session | Read real service state, timing, extension eligibility and safe match context. |
| P0 | Original booking Start | Verify the original owner's six-digit Start OTP; no OTP for accepting invitations. |
| P0 | Extension Start | Use the child booking ID and the dedicated OTP-free Start endpoint. |
| P0 | Partner match readiness | Add two independent captain-code verification controls after team/ground readiness. |
| P0 | Toss and scoring | Consume actual match action flags and service authorization. Keep the original match ID across extensions. |
| P0 | Service cutoff | Block scoring writes when the booked service is inactive, without resetting the match or fabricating completion. |
| P0 | Match End | Complete the match through canonical scoring; do not end the customer's booking from the Referee app. |
| P0 | Dashboard and tabs | Use matching list predicates and separate booking versus match counts. |
| P1 | Booking history | Render `booking_group` without changing individual-booking pagination or action IDs. |
| P1 | Earnings and wallet | Separate expected fees, recorded earnings, actual wallet credits, and transaction history. |
| P1 | Review and error states | Show actual backend conflict, expiry and neutral service-review information. |

### New APIs only

```http
POST /api/v1/referee/bookings/{booking}/session/start-extension
POST /api/v1/referee/matches/{matchId}/captains/verify
```

The remaining relevant Referee routes already existed at the comparison baseline. Their validation, eligibility or response contracts changed. No new Referee API version is required.

## 3. API inventory for the changed screens

Every relative path in the following tables is prefixed with `/api/v1/referee`.

### Dashboard and financial history — `referee.php`

| Method | Path | Purpose |
|---|---|---|
| GET | `/dashboard` | Home identity, wallet, stats, today's matches/bookings, recent request previews |
| GET | `/statistics` | Current match and booking totals and service-review counts |
| GET | `/match-requests` | Independent tournament assignment requests, page/per_page |
| POST | `/match-requests/{assignmentId}/accept` | Accept independent match invitation |
| POST | `/match-requests/{assignmentId}/reject` | Reject independent match invitation; optional reason |
| GET | `/wallet` | Actual wallet and earnings summaries |
| GET | `/earnings` | Fee/earning rows, `status`, `page`, `per_page` |
| GET | `/wallet/transactions` | Own ledger transactions, paginated |
| GET | `/wallet/transactions/{transaction}` | Receipt for an actual owned transaction |
| GET | `/wallet/statement` | CSV statement; preserve existing filters and download handling |
| GET | `/tournaments` | Own accepted tournament participation and history |
| GET | `/tournaments/{tournament}` | Existing scoped tournament detail |

Existing profile, authentication, personal rates, onboarding, availability and bank APIs remain outside this delta unless a current frontend integration needs correction.

### Booking requests and sessions — `referee-booking.php`

| Method | Path | Input / meaning |
|---|---|---|
| GET | `/bookings/requests` | Actionable booking invitations, query `page`, `per_page` |
| GET | `/bookings/requests/{assignment}` | Invitation detail by assignment ID |
| POST | `/bookings/requests/{assignment}/accept` | `{}`; no OTP |
| POST | `/bookings/requests/{assignment}/reject` | `{}` or `{"reason":"Unavailable"}` |
| GET | `/bookings` | `filter=all/upcoming/ongoing/completed/cancelled`, `page`, `per_page` |
| GET | `/bookings/{booking}` | Individual accepted booking and group presentation |
| GET | `/bookings/{booking}/session` | Current service state and role-specific action flags |
| POST | `/bookings/{booking}/session/start/verify` | `{"otp":"123456"}`; original booking only |
| POST | `/bookings/{booking}/session/start-extension` | `{}`; **new**, linked child only |

Do not add a Referee booking End or owner cancellation endpoint. The three existing personal rate operations remain in the booking collection but were not changed in this delta.

### Matches and scoring — `match.php`

| Method | Path | Input / meaning |
|---|---|---|
| GET | `/matches` | Accepted match list; `status`, `include_pending`, pagination |
| GET | `/matches/{matchId}` | Assigned match details and authoritative participants |
| GET | `/matches/{matchId}/session` | Match-operation state, readiness, delay and applicable service context |
| GET | `/matches/{matchId}/verify` | Same match readiness state |
| POST | `/matches/{matchId}/verify` | `{"teams_verified":true,"ground_ready":true}` |
| POST | `/matches/{matchId}/captains/verify` | `{"team_slot":"A","otp":"482730"}`; **new** |
| GET / PUT | `/matches/{matchId}/toss` | Read / perform configured Toss actions |
| POST | `/matches/{matchId}/session/start` | `{}` or supported starting-player fields |
| GET / PUT | `/matches/{matchId}/score` | Read / mutate canonical scoring state |
| GET | `/matches/{matchId}/score/events` | Persistent score-event history |
| GET | `/matches/{matchId}/scorecard` | Authoritative scorecard |
| GET | `/matches/{matchId}/commentary` | Commentary feed |
| GET | `/matches/{matchId}/graphs` | Existing score graphs |
| GET | `/matches/{matchId}/leaderboards/{category}` | Existing supported categories |
| PUT | `/matches/{matchId}/status` | Operational delay/resume only |
| POST | `/matches/{matchId}/session/end` | `{}`; canonical Match End |
| GET | `/matches/{matchId}/result` | Recorded match result and award eligibility |
| POST | `/matches/{matchId}/player-of-match` | `{"player_user_id":123}` |

## 4. Identity model: do not confuse these IDs

| Field | What it identifies | Where to use it |
|---|---|---|
| `assignment_id` | An individual invitation or referee assignment | Accept, reject, invitation detail |
| `booking_id` (or booking resource `id`) | One paid/unpaid service booking | Booking detail, session read, original Start verification or child Start |
| `extension_of_booking_id` | Original booking referenced by the child; null for originals | Group relationship, not the child action ID |
| `original_booking_id` | Root booking in match/earnings/group context | Navigation and visual grouping |
| `booking_group_id` | Derived root booking ID for display | Stable group-card key |
| `active_service_booking_id` | Currently authorized service, original or child; nullable | Service handoff and timer/action selection |
| `match_id` / `matchId` | One actual match | Match readiness, captain verification, Toss, score, result |
| `team_slot` | Canonical participant slot `A` or `B` | Captain verification only |
| `player_user_id` / scoring player IDs | User identity in an eligible roster | Award or sport-specific player actions |
| `wallet_transaction_id` | Actual ledger transaction | Receipt lookup |

**Example:** Original booking 101, linked child 102, child invitation 37, Partner match 501. Accept invitation 37, start child booking 102, and continue scoring match 501. Never substitute 101 or 102 for the match ID. The extension is not a second match.

### State domains

| Domain | Values / meaning |
|---|---|
| Booking `booking_status` | `PENDING_PAYMENT`, `SEARCHING`, `REQUESTED`, `CONFIRMED`, `ONGOING`, `COMPLETED`, `CANCELLED`, `EXPIRED`, `NO_REFEREE_AVAILABLE` |
| Booking `session_status` | `NOT_STARTED`, `STARTED`, `ENDED` |
| Booking `payment_status` | `PENDING`, `SUCCESS`, `FAILED`, `REFUNDED` |
| Assignment status | Numeric codes and supplied label: `ASSIGNED` (1), `ACCEPTED` (2), `REJECTED` (3), `CANCELLED` (4) |
| Match numeric `status` | 1 Pending/Upcoming, 2 Live, 3 Completed, 4 Cancelled |
| Match-operation `session_status` | `NOT_STARTED`, `STARTED`, `ENDED`; not the booking service session |
| Match operational delay status | `normal` or `delayed`; independent of numeric match status |

Never infer service Start from `CONFIRMED`, successful payment, an accepted invitation, or the scheduled start time. A match can remain LIVE when no service is authorized. A service can remain ONGOING after its match completes. Treat each domain independently.

## 5. Booking invitations and request detail

The Referee app has two request feeds:

- `GET /api/v1/referee/bookings/requests`: paid independent User and Partner booking invitations, including linked children.
- `GET /api/v1/referee/match-requests`: independent tournament match assignments.

Use separate accept/reject URLs for these feeds. Do not pass a match assignment to a booking invitation endpoint. Neither acceptance path requires OTP.

Booking invitation list response, selected fields:

```json
{
  "success": true,
  "message": "Booking invitations retrieved.",
  "data": {
    "current_page": 1,
    "per_page": 20,
    "total": 1,
    "data": [
      {
        "request_type": "REFEREE_BOOKING",
        "assignment_id": 37,
        "booking_id": 102,
        "original_booking_id": 101,
        "extension_of_booking_id": 101,
        "is_extension": true,
        "booking_source": "PARTNER",
        "fee": "500.00",
        "currency": "INR",
        "duration_minutes": 60,
        "match_id": 501,
        "expires_at": "2026-12-08T12:05:00+00:00",
        "can_accept": true,
        "can_reject": true,
        "timezone": "Asia/Kolkata",
        "scheduled_start_at": "2026-12-08T13:30:00+00:00",
        "scheduled_end_at": "2026-12-08T14:30:00+00:00"
      }
    ]
  }
}
```

The normal invitation resource also includes the assignment status/label, dates, owner display fields, sport, location, nested venue and nested `booking` resource. Use returned names, photos and prices, not locally invented placeholders. `distance_km` and match context can be null. An extension may show its original Partner match for display before the child starts; the match ID alone grants no scoring permission.

Accept the invitation by assignment ID:

```http
POST /api/v1/referee/bookings/requests/37/accept
```

```json
{}
```

Reject the invitation:

```http
POST /api/v1/referee/bookings/requests/37/reject
```

```json
{"reason":"Unavailable for this request"}
```

**UI behavior:** Enable Accept/Reject according to `can_accept` and `can_reject`. After a mutation reload the request and relevant lists/dashboard. Detail may still expose a historical invitation even after it leaves the actionable feed. Handle a `409` by re-reading the current state, not by forcing acceptance. The eligible feed requires a paid, still-open invitation and applicable payment, availability and parent checks. Dashboard pending booking request counts use the same predicates. Confirmed booking history uses booking IDs, not invitation IDs.

## 6. Original booking Start OTP

### 6.1 User and Partner service booking flows

For a User independent booking:

```text
Paid booking -> Referee accepts -> Customer issues Start OTP
  -> Referee verifies original OTP -> Booking ONGOING / service STARTED
  -> Owner End or scheduled automatic completion
```

There is no required match, Toss, scoring or Captain OTP for a User independent service booking.

For a Partner booking:

```text
Paid booking -> Referee accepts -> Partner assigns/configures match
  -> Owner issues Start OTP -> Referee verifies original OTP
  -> Verify teams and ground -> Verify Team A and Team B captains
  -> Toss where enabled -> Match Start -> Score -> Match completion
  -> Owner End or scheduled automatic service completion
```

Partner must configure a valid pending linked match before the original service can start. A Partner linked to a tournament fixture uses that existing match; do not create another match in the Referee app.

### 6.2 Read before displaying Start

```http
GET /api/v1/referee/bookings/101/session
```

Use `can_start_session` for the original booking Start action. It reflects current server-side prerequisites, including an unexpired owner-issued OTP. When false, show the appropriate waiting state and refresh after the owner obtains a valid code. Do not interpret it as an instruction for the referee to request the secret from a backend owner endpoint.

### 6.3 Verify original Start

```http
POST /api/v1/referee/bookings/101/session/start/verify
```

```json
{"otp":"123456"}
```

The OTP must be a six-digit string. The owner obtains it through their authorized User/Partner app and shares it with the confirmed referee. The referee has no issuance or read access to the secret. Original OTP defaults to 10-minute expiry and five wrong attempts; the existing verification endpoint is throttled to 10 requests/minute. The original Start window opens 15 minutes before scheduled start by default and closes at scheduled end. Do not apply the child's 15-minute late-Start deadline to originals.

Successful response, selected fields:

```json
{
  "success": true,
  "message": "Referee service OTP verified.",
  "data": {
    "booking_id": 101,
    "booking_source": "USER",
    "extension_of_booking_id": null,
    "booking_status": "ONGOING",
    "payment_status": "SUCCESS",
    "session_status": "STARTED",
    "start_authorization_method": "INITIAL_OTP_START",
    "timezone": "Asia/Kolkata",
    "started_at": "2026-12-06T04:20:00+00:00",
    "scheduled_start_at": "2026-12-06T04:30:00+00:00",
    "scheduled_end_at": "2026-12-06T06:30:00+00:00",
    "server_time": "2026-12-06T04:20:00+00:00",
    "remaining_seconds": 7800,
    "can_start_session": false
  }
}
```

After verification, refresh booking detail/session and dashboard. For Partner service also refresh original match readiness. Do not start a match automatically on successful booking OTP verification. Never log or retain OTP inputs in analytics, crash reports, persistent app storage or screenshots of secrets.

## 7. Linked extension — new OTP-free Start

The User or Partner initiates and pays for a separate child booking. It is assigned to the same referee. The child uses the existing accept/reject invitation flow, not an automatic continuation. Each booking retains its own payment, assignment, scheduled time, service session and earning. The original duration and price do not change.

### 7.1 Display the extension invitation

Show `is_extension`, `original_booking_id`, child `booking_id`, `duration_minutes`, the new service window and fee. A child is a distinct invitation. Do not offer the original Start OTP dialog for the child.

### 7.2 Read the child's session

```http
GET /api/v1/referee/bookings/102/session
```

| Field | Frontend interpretation |
|---|---|
| `extension_start_deadline_at` | Exclusive child Start cutoff; null for originals |
| `extension_start_window_open` | Clock window is open for the unstarted child; not sufficient authorization |
| `extension_parent_service_completed` | Persisted, proved original completion; advisory, nullable for original |
| `extension_start_window_expired` | Child missed its Start window; retained for the specific automatic expiry outcome |
| `extension_start_review_reason` | Null or an applicable review/blocking reason |
| `can_start_extended_session` | Authoritative Start Extension action flag for the eligible referee |
| `can_start_session` | Original-only Start OTP flag; do not use for the child |
| `start_authorization_method` | Null until proved Start; `INITIAL_OTP_START` or `LINKED_EXTENSION_START` |

Possible extension review reasons: `MISSED_START_WINDOW`, `INCONSISTENT_SERVICE_EVIDENCE`, `PARENT_INVALID`, `CHILD_PAYMENT_INVALID`. Display the server message where applicable. Never infer a refund or cancellation merely from a review reason.

The parent must have genuinely started with OTP and validly completed, with its earning obligation recorded. Pending parent payout does not prevent valid continuation. A valid due parent may be automatically completed by the child Start operation itself. Therefore do not independently require `extension_parent_service_completed === true` if the server already says `can_start_extended_session === true`.

### 7.3 Start the child (new endpoint)

```http
POST /api/v1/referee/bookings/102/session/start-extension
Content-Type: application/json
```

```json
{}
```

Send an **empty JSON object**. Do not send an OTP, parent ID, payment IDs, null, an array, or query parameters. The path uses the child booking ID. The backend revalidates the same referee, independent child payment and acceptance, valid parent relationship and completion, referee approval, and Start window.

For an extension booked 19:00–20:00 IST:

| Time / state | Expected action |
|---|---|
| 18:59 | Too early; no child Start |
| 19:00 | Start may be eligible if all requirements pass |
| 19:14:59 | Still within the allowed Start window |
| 19:15 | New Start blocked; exclusive deadline |
| 20:00 | Child service cutoff; no further active service |

If the original ends early, the child retains its own scheduled start. If the child starts at 19:10, the paid end remains 20:00. The clock does not restart for a fresh hour. A retry after a successful Start returns the recorded start while the child is active; do not duplicate local sessions.

Example successful response excerpt (Partner match 501):

```json
{
  "success": true,
  "message": "Extended booking session started.",
  "data": {
    "booking_id": 102,
    "extension_of_booking_id": 101,
    "booking_source": "PARTNER",
    "match_id": 501,
    "booking_status": "ONGOING",
    "payment_status": "SUCCESS",
    "session_status": "STARTED",
    "start_authorization_method": "LINKED_EXTENSION_START",
    "timezone": "Asia/Kolkata",
    "started_at": "2026-12-08T13:40:00+00:00",
    "scheduled_start_at": "2026-12-08T13:30:00+00:00",
    "scheduled_end_at": "2026-12-08T14:30:00+00:00",
    "server_time": "2026-12-08T13:40:00+00:00",
    "remaining_seconds": 3000,
    "extension_start_deadline_at": "2026-12-08T13:45:00+00:00",
    "extension_start_window_expired": false,
    "can_start_extended_session": false
  }
}
```

The corresponding User independent child has no match requirement and normally returns `match_id: null`.

### 7.4 Expiry, cancellation and service completion

If a genuinely unstarted confirmed child misses its Start window, the backend expires it and processes its own eligible full refund (both frozen fee components). The original remains independent. A failed refund can leave the persisted status pending recovery; do not display "Refunded" before the server confirms it. A child with inconsistent service evidence remains subject to review. The owner can cancel an unstarted child, including after its scheduled start; the Referee app cannot perform this owner operation. Parent cancellation is not an immediate child cascade in the current contract.

Example after a successful child expiry:

```json
{
  "booking_id": 102,
  "extension_of_booking_id": 101,
  "booking_status": "EXPIRED",
  "payment_status": "REFUNDED",
  "session_status": "NOT_STARTED",
  "remaining_seconds": 0,
  "earning_status": null,
  "extension_start_window_expired": true,
  "extension_start_review_reason": null,
  "can_start_extended_session": false
}
```

At the child scheduled end an eligible started service is completed by the existing scheduler, including an independent earning record. The customer's owner End can also complete the child. Referee Match End does not complete the child booking. Never issue a second OTP or mark the original complete locally to force Start.

## 8. Countdown and local time

Read `server_time`, `scheduled_start_at`, `scheduled_end_at`, `scheduled_start_local`, `scheduled_end_local`, `timezone`, `started_at`, `ended_at`, and `remaining_seconds` from the relevant booking/session response. UTC instants and local display timestamps are not interchangeable.

- `remaining_seconds: null` means there is no active countdown (for example a not-yet-started service). Do not turn null into a running timer.
- `remaining_seconds > 0` is an authorized active service countdown at the returned server snapshot.
- `remaining_seconds: 0` is the end/cutoff state. It does not by itself prove completion or wallet settlement.
- Maintain a UI-only elapsed timer from the server snapshot. Re-read state when a timer reaches zero, on app resume, after important mutations, and after a lifecycle conflict.
- A stored booking may temporarily remain `ONGOING` / `STARTED` at its scheduled cutoff. Do not enable service writes based only on those stored statuses. Scheduler completion records the actual scheduled end even if refresh executes later.
- Use `extension_start_deadline_at` for an unstarted child Start countdown; it is distinct from the service countdown.
- The dashboard includes valid overnight bookings that overlap the booking's local calendar day. Its match preview uses the India date. Do not filter them using device UTC midnight.

**Illustrative frontend-only pseudocode:**

```ts
function displayedRemaining(snapshot: { remaining_seconds: number | null }, elapsedSeconds: number) {
  if (snapshot.remaining_seconds === null) return null;
  return Math.max(0, snapshot.remaining_seconds - Math.floor(Math.max(0, elapsedSeconds)));
}
```

A client-side timer never authorizes an API call. Use current server action flags and let each endpoint recheck its own prerequisites.

## 9. Match readiness and Captain OTP — new integration

### 9.1 Applicable matches

Both captains are mandatory before Toss/Match Start for pending Partner-linked matches, including Partner standalone matches and eligible booked tournament fixtures. Independent tournament matches retain their existing readiness and scoring contract. User independent service has no captain flow. Already LIVE or COMPLETED matches are not required to reverify; preserve recorded evidence across continuation.

### 9.2 Verify teams and ground

```http
POST /api/v1/referee/matches/501/verify
```

```json
{"teams_verified":true,"ground_ready":true}
```

Use only the resolved, distinct eligible Team A and Team B participants. Readiness cannot be changed after the match is live. Toss and Start recheck readiness, participants and the applicable published schedule/start window. The readiness booleans do not mark either captain verified.

### 9.3 Obtain codes from the actual captains

Each eligible captain uses their own authenticated **User app** to request or retrieve the code at `POST /api/v1/user/matches/{matchId}/captain-otp` with `{}`. This is cross-app context only: do not call this endpoint using the Referee token or expose an issuance button in the Referee app. The User API derives the captain's slot; no SMS dependency. Missing or unlinked captain accounts, multiple active captains, or the same account acting for both teams block the flow. The referee cannot self-verify as a captain.

### 9.4 Verify either side using the same endpoint

Team A:

```http
POST /api/v1/referee/matches/501/captains/verify
```

```json
{"team_slot":"A","otp":"482730"}
```

Team B:

```http
POST /api/v1/referee/matches/501/captains/verify
```

```json
{"team_slot":"B","otp":"693205"}
```

The examples show placeholder codes, not usable production OTPs. Both sides are independently verified; either may verify first. The referee must be assigned, active and approved, with authorized booking service. The match must be eligible for pre-match verification. The backend rechecks the actual captain, challenge, slot, expiry and remaining attempts. Codes expire after ten minutes. Five wrong checks exhaust a challenge; referee verification throttle is 12 requests/minute. Consumed codes cannot be reused. Refresh from the backend after a verification conflict or replacement of a captain before Match Start.

### 9.5 Read safe readiness state

Read `GET /api/v1/referee/matches/501/verify` or `/session`. The verify mutation also returns the updated state. Example after Team A succeeds:

```json
{
  "success": true,
  "message": "Captain verified.",
  "data": {
    "match_id": 501,
    "teams_verified": true,
    "ground_ready": true,
    "original_booking_id": 101,
    "active_service_booking_id": 101,
    "active_service_is_extension": false,
    "service_authorized": true,
    "captain_verification_required": true,
    "captains": {
      "A": {
        "team_id": 10,
        "verified": true,
        "verified_at": "2026-12-08T12:30:00+00:00",
        "blocking_reason": null
      },
      "B": {
        "team_id": 11,
        "verified": false,
        "verified_at": null,
        "blocking_reason": null
      }
    },
    "captain_verification_complete": false,
    "can_start_toss": false,
    "can_start_match": false
  }
}
```

UI mapping:

| Field | Behavior |
|---|---|
| `captain_verification_required` | Show applicable pre-match verification requirement; do not retroactively block historical LIVE matches |
| `captains.A` / `captains.B` | Independent side, identity, verified badge, timestamp and optional blocking reason |
| `captain_verification_complete` | Both current sides proved; not the only Start prerequisite |
| `can_start_toss` | The configured Toss has an available action under current prerequisites |
| `can_start_match` | Current Start eligibility, including Toss completion where enabled and scoring configuration |
| `service_authorized` | For linked matches, whether active booked service currently authorizes operations |

Do not assume independent matches return these Partner-specific fields. Treat missing fields as not applicable, not as a failed Captain OTP. Never infer the actual OTP from a readiness response. Display a clear prompt for the appropriate captain to obtain a new code when the server reports expiry or exhausted attempts. A roster change before Start can invalidate the previous verification; refresh instead of retaining stale local badges.

## 10. Toss, Match Start, scoring and Match End

### 10.1 Match lists and detail

```http
GET /api/v1/referee/matches?status=live&page=1&per_page=20
GET /api/v1/referee/matches/501
```

Match list filters: `all`, `upcoming`, `live`, `completed`, `cancelled` (also existing numeric status values `1`–`4`). Default list contains accepted assignments; `include_pending=1` explicitly includes assigned/pending invitations. The list response uses `data.items` plus `current_page`, `last_page`, `total`. Use the separate `/match-requests` feed for pending independent assignments. Render real match status and separate operational access. Match detail retains rosters, schedule and venue; unresolved participants and unavailable fee/distance fields remain nullable or have an explicit blocking reason.

### 10.2 Toss

```http
GET /api/v1/referee/matches/501/toss
PUT /api/v1/referee/matches/501/toss
```

Illustrative current Toss action (only if returned as allowed):

```json
{"action":"CALL","calling_team_id":10,"called_side":"HEADS"}
```

Follow the existing sport-configured `data.toss` contract: `enabled`, `state`, `next_action`, `allowed_actions`, runtime and configuration. Existing actions include `CALL`, `FLIP`, `ENTER_RESULT`, `SET_DECISION`, `SET_STARTING_PLAYERS`; do not hardcode one action order for every format. Use the actual team IDs and returned sport-specific payload contract. For a Partner-linked pending match both captain proofs, team/ground readiness, service authorization and start window must be valid before Toss mutations. Toss-disabled formats skip Toss rather than generating a fake result. Do not add a separate Toss OTP.

### 10.3 Match Start

```http
POST /api/v1/referee/matches/501/session/start
```

```json
{}
```

Existing canonical scoring Start alternative:

```http
PUT /api/v1/referee/matches/501/score
```

```json
{"action":"START"}
```

Both routes use the canonical scoring lifecycle and the same prerequisites. Do not call both for a single Start. The session/start endpoint also accepts supported optional integer player fields `striker_user_id`, `non_striker_user_id`, `bowler_user_id`, `wicket_keeper_user_id` where appropriate. Use the configured roster and sport state. For Partner-linked matches respect `can_start_match`. For independent matches preserve existing Toss/scoring requirements and actions. Do not introduce Match Start OTP. Refresh match session and score after success.

### 10.4 Scoring changes

```http
GET /api/v1/referee/matches/501/score
PUT /api/v1/referee/matches/501/score
```

Use the server-provided `data.scoring` configuration, `available_events`, `allowed_actions`, `next_action`, runtime and score. Render only eligible actions; do not force an action from cached state after a service cutoff. The existing scoring ledger and sport-specific runtime remain authoritative. Use exact current request fields from the imported `Update Score` examples.

Representative existing action bodies:

```json
{"action":"SET_BATTERS","striker_user_id":101,"non_striker_user_id":102}
```

```json
{"action":"SET_BOWLER","bowler_user_id":201}
```

```json
{"action":"ADD_EVENT","event_code":"RUN","team_id":10,"player_id":101,"value":4}
```

For event submission, preserve the existing supported `event_uuid` retry mechanism when used; use the same UUID for a retry of the same event, not for another delivery. Do not invent duplicate events when a request times out. Supplied scoring players must belong to the appropriate eligible active, accepted roster. Current Cricket batters and bowler are revalidated for deliveries; a removed player must not continue scoring. Follow the sport-specific payload rules for wickets, no-balls, extras and Super Over. Invalid actions must not be applied optimistically as completed score changes. On a rejected event reload current score and roster.

### 10.5 Delay and resume

```http
PUT /api/v1/referee/matches/501/status
```

```json
{"status":"delayed","delay_reason":"Heavy rain","weather":"Rain","resume_at":"2026-12-08T19:30:00+05:30"}
```

```json
{"status":"resumed"}
```

Delay is an operational flag. It preserves the actual match status and score, and does not extend the paid service end. Do not create an extra numeric match status or auto-extend the booking on delay. Current scoring rules still apply during a delay; use returned allowed actions rather than inventing a universal prohibition. Resume clears delay fields; it does not grant service authorization after cutoff.

### 10.6 Match End

```http
POST /api/v1/referee/matches/501/session/end
```

```json
{}
```

Existing scoring alternative:

```json
{"action":"COMPLETE"}
```

The latter is sent to `PUT /api/v1/referee/matches/501/score`. Choose one completion action. The match must be LIVE and all applicable periods finished. Cricket cannot complete after only the first innings of a two-innings match; the final regulation innings or deciding Super Over must finish. Match End records the result and applicable tournament progression. **Match End is not Booking End**. Do not request Match End OTP, issue an owner End request from Referee app, or display a referee wallet credit just because scoring completed. Owner End or automatic service cutoff handles booking completion and earnings.

### 10.7 Result and Player of the Match

Read `GET /api/v1/referee/matches/501/result`. For an eligible completed Cricket match, use returned `can_award_player_of_match` for linked match awards; the referee must still have authorized service. The accepted referee can select an eligible active roster player using:

```http
POST /api/v1/referee/matches/501/player-of-match
```

```json
{"player_user_id":123}
```

Do not automatically award a player or infer a result margin. A same-player retry is idempotent; a conflicting selection is rejected. Use the persisted result and nullable award/margin fields. The award is not an earning or wallet transaction. Existing independent tournament award rules remain separate.

## 11. Continue the same Partner match through a linked extension

This is the highest-risk scoring migration. Do not create a second match, reset scores, repeat Toss, reinitialize innings, duplicate an assignment, or repeat completed captain verification when the child service starts.

A linked Partner match exposes its service context at the top level of relevant match detail, readiness/session, Toss, score and result data. The booking card/session may expose it nested under `match_operations`.

```json
{
  "original_booking_id": 101,
  "active_service_booking_id": 102,
  "active_service_is_extension": true,
  "service_authorized": true,
  "service_remaining_seconds": 3000
}
```

During a gap:

```json
{
  "original_booking_id": 101,
  "active_service_booking_id": null,
  "active_service_is_extension": false,
  "service_authorized": false,
  "service_remaining_seconds": 0
}
```

Booking detail and session may also include `can_officiate_match` for that particular booking ID. Match cards expose `can_officiate` plus the applicable blocking code/reason and action flags. Do not use either generic officiating flag as permission for every action; a completed match cannot restart, and award eligibility is separate. `match_operations.match_id` is the same original match ID. Prefer a fresh match/session/score read for action authorization.

### Handoff example

Original booking 101 ends at 19:00. Extension 102 is scheduled 19:00–20:00. Match 501 is already LIVE.

| Time | Booking/service | Match state and UI |
|---|---|---|
| 18:55 | Original 101 active | Continue existing score in match 501 |
| 19:00 | Original cutoff; child not started | Match remains LIVE; read allowed, mutations blocked |
| 19:05 | Child 102 starts through `start-extension` | Re-read match 501 and continue its existing score |
| 20:00 | Child cutoff | Writes blocked again; recorded score and match state preserved |

During either gap or final cutoff, mutations may return `409` even if the scheduler has not persisted the service completion yet. Do not send queued/offline score writes automatically after a service gap. Reconcile the existing event history and active service before retrying a legitimate event. A gap is not a new match status. If the match is still pending when an eligible child starts, complete applicable remaining readiness/captain/Toss requirements; do not bypass them. Existing LIVE/COMPLETED matches do not need new Captain OTPs. A completed match remains completed.

## 12. Dashboard, requests, and booking tabs

### 12.1 Dashboard response mapping

```http
GET /api/v1/referee/dashboard
GET /api/v1/referee/statistics
```

Dashboard `data` keys include:

| Key | Meaning |
|---|---|
| `profile` | Identity, profile photo, nullable rating |
| `availability` | Actual global accepting-matches status |
| `stats` and `statistics` | Same statistics projection; use one, do not add them |
| `wallet` | Actual wallet/earning summaries |
| `today_match` | First today match or null |
| `today_matches.items`, `.total` | Today match preview (up to 20), separate total |
| `today_bookings.items`, `.total` | Eligible local-day-overlapping booking preview (up to 20) |
| `recent_requests` | Up to five independent match assignment requests |
| `recent_booking_requests` | Up to five actionable booking invitations |

`GET /statistics` returns statistics directly within its `data` envelope, not `data.stats`. The separate `rating` field is null when unrated.

Illustrative statistics excerpt:

```json
{
  "live_matches": 1,
  "upcoming_matches": 0,
  "completed_matches": 0,
  "pending_requests": 1,
  "pending_tournament_requests": 0,
  "pending_booking_requests": 1,
  "bookings": {
    "confirmed": 0,
    "ongoing": 0,
    "completed": 1,
    "cancelled": 0
  },
  "original_service_review": {
    "service_not_started": 0,
    "inconsistent_evidence": 0
  },
  "total_matches": 1,
  "disputes_count": null
}
```

Do not add match counts and booking counts together as one job total: one Partner match may relate to two individual service bookings. A LIVE match can be counted during a service gap even when the active booking count is zero. `pending_requests` already includes the independent tournament and booking counts. Dashboard previews are not the full list. `disputes_count: null` indicates that there is no current dispute data source; do not invent a count or call a guessed endpoint.

### 12.2 Booking tabs

| UI tab | GET request | Matching dashboard count |
|---|---|---|
| Requests | `/bookings/requests?page=1&per_page=20` | `pending_booking_requests` |
| Upcoming | `/bookings?filter=upcoming&page=1&per_page=20` | `bookings.confirmed` |
| Active/Live service | `/bookings?filter=ongoing&page=1&per_page=20` | `bookings.ongoing` |
| Completed | `/bookings?filter=completed&page=1&per_page=20` | `bookings.completed` |
| Cancelled/Expired | `/bookings?filter=cancelled&page=1&per_page=20` | `bookings.cancelled` |
| All history | `/bookings?filter=all&page=1&per_page=20` | Individual booking list total, not a sum of match counts |

All paths in this table have the `/api/v1/referee` prefix. The upcoming list requires a genuine paid, accepted, eligible unstarted service within its remaining window. A child with a closed Start deadline is excluded. Active requires proved Start and current authorization; completed requires proved persisted completion and earning. Terminal bookings retain their actual cancellation/expiry reasons. Unresolved overdue originals or overdue services awaiting processing can remain in All even when not actionable in other tabs.

### 12.3 Pagination contracts are not identical

- Booking list and booking request list: Laravel paginator under `data`, rows at **`data.data`**, with `total`, `current_page`, `last_page`, `per_page` and other standard paginator metadata.
- Match list, independent match requests, earnings, tournament history, wallet transactions: rows at **`data.items`**, with the returned page metadata.
- Dashboard today previews: `items` and `total` under their respective keys; recent requests are arrays.

Use the endpoint's actual shape. Page starts at 1; `per_page` supports 1–100 with default 20 for the paginated list endpoints. Do not send GET bodies. Preserve filters during paging. Use returned totals rather than counting only loaded items or deriving totals from grouped cards.

## 13. Booking history and linked group presentation

The existing booking list and detail APIs now return a derived `booking_group` when the group can be resolved within authorized scope. It is not a new booking database entity. It may be null; do not assume every mutation response or dashboard preview includes a group. Re-read the list/detail endpoint after a mutation when the full group is needed.

Example group excerpt:

```json
{
  "booking_id": 102,
  "extension_of_booking_id": 101,
  "booking_status": "ONGOING",
  "payment_status": "SUCCESS",
  "session_status": "STARTED",
  "booking_group": {
    "booking_group_id": 101,
    "original_booking_id": 101,
    "original_match_id": 501,
    "active_service_booking_id": 102,
    "original_duration_minutes": 120,
    "extension_duration_minutes": 60,
    "total_confirmed_duration_minutes": 180,
    "original": {
      "booking_id": 101,
      "duration_minutes": 120,
      "confirmed_duration_minutes": 120,
      "actual_service_duration_seconds": 7200,
      "booking_status": "COMPLETED",
      "session_status": "ENDED",
      "earning_status": "PAID"
    },
    "extensions": [
      {
        "booking_id": 102,
        "extension_of_booking_id": 101,
        "duration_minutes": 60,
        "confirmed_duration_minutes": 60,
        "actual_service_duration_seconds": 600,
        "service_active": true,
        "booking_status": "ONGOING",
        "session_status": "STARTED",
        "earning_status": null
      }
    ]
  }
}
```

The full group service rows carry schedule and timezone, actual start/end, assignment information, individual amounts and currency, refund/cancellation outcome, and applicable earning state. Referee views do not expose customer wallet references. Use each actual booking ID for session actions.

- `total` and pagination count **individual bookings**. The same group may occur on different pages because both parent and child are independently listed.
- Use `booking_group_id` to visually group/deduplicate related cards, while maintaining individual item IDs and backend pagination. Merge refreshed group data rather than silently dropping a child.
- `original_duration_minutes` never grows because of a child. `extension_duration_minutes` reflects qualifying confirmed purchased child time. `total_confirmed_duration_minutes` sums qualifying purchased duration, not every attempted extension.
- Pending, rejected, expired, cancelled or refunded attempts may be in the group with zero confirmed purchased duration. Preserve their true outcome.
- `actual_service_duration_seconds` is measured from the proved service timestamps, not necessarily equal to purchased duration. A late Start can reduce actual time without changing the frozen fee.
- `active_service_booking_id: null` means no single proved active service. Do not assume the parent remains active.
- `original_match_id` is nullable for User independent bookings and refers to the original match for Partner continuations.

### Original booking service review

The current backend exposes `original_start_review_reason` on booking cards, session state and group service rows. `SERVICE_NOT_STARTED` means a confirmed original reached scheduled end without evidence of delivered service. `INCONSISTENT_BOOKING_EVIDENCE` means conflicting service/payment/assignment data needs review. Null means no applicable original review reason. Display a neutral message such as "Service not started — review required"; do not assign fault to the referee or customer. This read-only review does not automatically refund the original or create an earning. An original with a review reason may remain `CONFIRMED`. Do not introduce a new persistent status, dispute API or refund button based on this flag.

## 14. Earnings, wallet, transaction history and receipts

### 14.1 Earnings filters — important changed semantics

```http
GET /api/v1/referee/earnings?status=all&page=1&per_page=20
GET /api/v1/referee/earnings?status=expected&page=1&per_page=20
GET /api/v1/referee/earnings?status=pending&page=1&per_page=20
GET /api/v1/referee/earnings?status=paid&page=1&per_page=20
GET /api/v1/referee/earnings?status=simulated&page=1&per_page=20
```

| Filter | Row status | Meaning |
|---|---|---|
| `all` | Any eligible state below | All applicable earning/expected rows, paginated by booking |
| `expected` | `EXPECTED_NOT_PAID` | Frozen projected referee fee; no recorded earning or credit yet |
| `pending` | `PAYOUT_PENDING` | Recorded funded earning awaiting settlement; no actual credit yet |
| `paid` | `PAID` | Recorded valid funded settlement; a positive amount requires matching completed wallet credit |
| `simulated` | `SIMULATED_UNFUNDED` | Recorded simulated earning, not a spendable settlement |

The previous broad `pending` interpretation is obsolete. Do not combine expected fees or simulated earnings with actual pending payouts. Do not use expected fee as current balance.

Example settled child earning row and summaries:

```json
{
  "success": true,
  "message": "Referee earnings retrieved.",
  "data": {
    "items": [
      {
        "booking_id": 102,
        "original_booking_id": 101,
        "match_id": 501,
        "match_code": "SP-501",
        "source_type": "PARTNER",
        "expected_fee": "500.00",
        "amount": "500.00",
        "status": "PAID",
        "currency": "INR",
        "direction": "CREDIT",
        "wallet_credit_amount": "500.00",
        "wallet_transaction_id": 206,
        "wallet_transaction_reference": "c3ae65f2-1ab3-4c70-a3d5-e4c52b36d044"
      }
    ],
    "current_page": 1,
    "last_page": 1,
    "total": 1,
    "currency": "INR",
    "total_earned": "1500.00",
    "pending_earnings": "0.00",
    "simulated_unfunded_earnings": "0.00",
    "totals_by_currency": [
      {"currency":"INR","total_earned":"1500.00","pending_earnings":"0.00","simulated_unfunded_earnings":"0.00"}
    ]
  }
}
```

This illustrates a filtered page with historical global totals, not a sum calculated from the single displayed row. A Partner child earning resolves its original match/tournament where available. It must not be displayed as a separate match. A standalone booking can have null tournament context.

### 14.2 Financial fields

| Booking/session field | Meaning |
|---|---|
| `referee_fee` / booking card `expected_referee_fee` | Frozen contractual referee fee |
| `platform_fee` | Customer fee component, not referee earnings |
| `total_amount` | Frozen customer payment amount (both components) |
| `actual_earning_amount` | Recorded valid earning amount, nullable before earning evidence exists |
| `earning_status` | Valid recorded settlement state, nullable before completion |
| `earning_record_id` | Actual earning identity, nullable |
| `referee_wallet_credit_amount` | **Actual settled ledger credit**, nullable if none; no longer a copy of the expected fee |
| `earning_wallet_transaction_id` | Actual settled wallet transaction ID, nullable |
| `refund` | Actual recorded refund presentation, nullable; do not use expected fees as refund evidence |

On earnings rows, use `expected_fee`, `amount`, `status`, `wallet_credit_amount`, and `wallet_transaction_id`. These names differ from booking resource names. A settled zero-fee record can have no wallet transaction; do not fabricate one. A simulated earning can have a recorded amount but no spendable credit. Render money from decimal strings with its currency, not floating-point arithmetic or guessed INR conversion.

Example: a confirmed booking can show expected ₹500, actual earning null, credit null. A valid pending payout can show recorded ₹500, credit null. A settled ₹500 credit is shown only once the recorded evidence exists. The owner paying ₹550 (including ₹50 platform fee) does not mean the referee earns ₹550. The original and child fees and settlements remain separate.

### 14.3 Wallet

```http
GET /api/v1/referee/wallet
```

Use `balance`, `reserved_balance`, `currency`, `wallet_exists`, `total_earned`, `pending_earnings`, `simulated_unfunded_earnings`, `earnings_available`, and `totals_by_currency` as returned. The INR wallet balance and reserved balance are the existing ledger values. Earnings summaries span history and are independent of filters or the currently loaded page. Do not add currencies together or derive spendable balance from earnings totals.

### 14.4 Ledger transactions and receipts

```http
GET /api/v1/referee/wallet/transactions?page=1&per_page=20
GET /api/v1/referee/wallet/transactions/206
GET /api/v1/referee/wallet/statement
```

Only call a receipt URL for a returned genuine transaction ID. An earning record or booking ID is not a wallet transaction ID. Transaction resources retain `id`, `reference`, `type`, `category`, `direction`, `amount`, `currency`, `balance_before`, `balance_after`, `status`, `status_label`, `created_at` and nullable earning-linked context such as `booking_id`, `original_booking_id`, `earning_record_id`, `match_id`, `match_code`, `paid_at`, `booked_by`, `tournament`. Render the ledger's status and actual amount. Do not infer credit from customer payment or award completion. Receipt views expose only the authenticated referee's ledger rows. Customer payer-wallet details are not part of this role's refund presentation.

The CSV statement retains its existing columns and appends `booking_id`, `original_booking_id`, `earning_record_id`, `match_id`. Preserve the existing download handling rather than treating a CSV response as JSON. Do not generate or expose a receipt for an expected/pending/simulated row with no genuine credit.

## 15. Frontend error handling and refresh strategy

Common success envelope:

```json
{"success":true,"message":"Operation completed.","data":{}}
```

Representative conflict envelope:

```json
{"success":false,"message":"The 15-minute extension start window has expired.","errors":null}
```

| HTTP status | Frontend handling |
|---|---|
| 200 | Parse actual returned state; update relevant screen and re-read related lists when necessary |
| 401 | Use existing authentication recovery/login flow |
| 403 | Show permission/profile restriction; do not bypass with another role's route |
| 404 | Resource missing or outside caller's scope; do not substitute IDs or reveal private details |
| 409 | State, eligibility, timing, readiness or evidence conflict; display message and refresh the resource |
| 422 | Display validation errors or invalid OTP feedback; do not retry blindly |
| 429 | Respect rate/attempt limits; for exhausted OTP wait for the correct reissue conditions |

Network failures are not evidence that a mutation failed or succeeded. For Start, acceptance, Captain verification, final scoring and awards, refresh the relevant session/resource after an uncertain response before allowing a retry. Preserve the existing event-specific idempotency behavior. Disable duplicate taps while a mutation is in flight. Do not repeatedly submit OTPs or unconditionally retry scoring mutations. Keep the UI truthful when a status or amount is missing; never default nullable permission to allowed.

## 16. Integration checklist for the frontend developer

This is a migration checklist for existing screens and normal verification during integration, not a separate backend testing project.

- [ ] Import the three changed Referee Postman collections; preserve existing environment and unrelated requests.
- [ ] Confirm each screen uses the correct role prefix and HTTP method.
- [ ] Keep assignment IDs, booking IDs, parent IDs, and match IDs separate.
- [ ] Map booking invitations and tournament match requests separately; no OTP for accept/reject.
- [ ] Display original Start OTP input only for an eligible original; consume `can_start_session`.
- [ ] Add new child Start action with strict `{}` and `can_start_extended_session`; never request a repeated OTP.
- [ ] Show the correct Start deadline and active service countdown; keep UTC/local conversion consistent.
- [ ] Respect the same match ID across a valid Partner extension. Refresh authorization and score after handoff.
- [ ] Add Team A/B Captain OTP controls only for applicable pending Partner-linked matches. Read both independent verification states.
- [ ] Enable Toss/Start from authoritative readiness and action flags, not from a local optimistic flag.
- [ ] Preserve scoring runtime, roster validation, event history, result and existing award controls.
- [ ] Keep Match End separate from Booking End; do not add an owner-only mutation to Referee app.
- [ ] Preserve LIVE match state while service writes are blocked at cutoff or during a gap.
- [ ] Use actual dashboard counts and API pagination. Do not count group cards or previews as total bookings.
- [ ] Render optional `booking_group` with separate individual booking actions and actual service durations.
- [ ] Distinguish `expected`, `pending`, `paid`, `simulated` earnings filters and nullable settled credits.
- [ ] Open receipts only with genuine ledger transaction IDs. Keep CSV downloads compatible.
- [ ] Show neutral original service-review information and actual refund outcomes; do not invent unsupported actions.

## 17. Scope and source references

The two new Referee endpoints are `start-extension` and `captains/verify`. Other changes are integration of existing routes, returned data and action eligibility. Do not modify backend routes, create new API aliases, or add speculative product screens based on this guide. The Partner alias cleanup at the latest commit does not change Referee URLs. Existing onboarding, bank, weekly availability, notification-preference and unrelated feature contracts stay unchanged in this delta.

Pinned sources (repository read-only review):

- [Referee booking routes](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/routes/api/Referee/referee-booking.php)
- [Referee match routes](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/routes/api/Referee/match.php)
- [Referee main routes](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/routes/api/Referee/referee.php)
- [Booking resource](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Http/Resources/RefereeBookingResource.php)
- [Booking session service](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Services/RefereeBooking/RefereeBookingSessionService.php)
- [Booking invitation list service](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Services/RefereeBooking/RefereeBookingInvitationListService.php)
- [Booking history service](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Services/RefereeBooking/RefereeBookingHistory.php)
- [Match operation service](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Services/Referee/RefereeMatchOperationService.php)
- [Captain verification service](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Services/Referee/MatchCaptainVerificationService.php)
- [Referee home controller](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Http/Controllers/Api/Referee/RefereeHomeController.php)
- [Referee home service](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Services/Referee/RefereeHomeService.php)
- [Referee wallet transaction resource](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/app/Http/Resources/RefereeWalletTransactionResource.php)
- [Referee API contracts](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/docs/REFEREE_API_CONTRACTS.md)
- [Booking service sessions](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/docs/REFEREE_BOOKING_SERVICE_SESSIONS.md)
- [Referee match operations](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/docs/REFEREE_MATCH_OPERATIONS_API.md)
- [Referee score frontend contract](https://github.com/spvn81/sporto-backend/blob/76c036d1760d7c4bf34cee73a48fd848b6a45fb0/docs/REFEREE_MATCH_SCORE_FRONTEND.md)

**Verification boundary:** The Git comparison and deployment outcome were verified, and the relevant source and saved examples were reviewed. This guide does not establish that the current Referee frontend already consumes these contracts. No live API request, production database inspection, device UI test, or backend modification was performed for this deliverable. Integrate the current backend contracts in the existing frontend; use the Postman examples and actual responses to resolve any legacy-client mismatch.
