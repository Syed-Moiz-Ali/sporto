# Referee App — Full Flow & UI Audit

**Date:** 14 Dec 2026  
**Figma source:** `redesign/full_refree_figma` — 134 variants / 74 logical screens  
**API source:** `new_apis/SPORTO_REFEREE_FRONTEND_INTEGRATION_GUIDE.md` + live referee API  
**Audited account:** `8977904104` / OTP `1234`

Read-only audit. No app files changed.

---

## Live API check

Working live:
- Dashboard / statistics / availability
- `GET /match-requests` → 2 independent tournament requests
- `GET /matches` → 11 matches
- `GET /matches/4210` → accepted tournament match
- `GET /wallet`
- `GET /earnings?status=all|expected|pending|paid`
- `GET /wallet/statement` → CSV 200
- `GET /wallet/transactions` → empty
- `POST /bookings/999999/session/start-extension` → 404 (route exists)
- `POST /matches/4210/captains/verify` → 404 (not applicable to independent tournament match)

Empty on this account:
- `GET /bookings/requests` → 0
- `GET /bookings?filter=all|upcoming|ongoing|completed|cancelled` → all 0

Contract mismatch found live:
- `GET /earnings?status=simulated` → `422 The selected status is invalid` although the updated guide documents `simulated`.

---

## Module matrix

| Module | Figma | Current UI | Current API wiring | Status |
|---|---|---|---|---|
| Onboarding | 114 | Present | N/A | ✅ |
| Home / Bookings shell | 01, 06, 15, 17, 19, 23, 27, 29, 33, 39, 130–132 | Partial — old status/wallet/stats remain; 4-tab nav | Dashboard + bookings/matches | ⚠️ Gap |
| Bookings tabs | 17, 19, 23, 25 | Missing 5th Bookings tab | `/bookings?filter=...` exists | ❌ Gap |
| Incoming Requests | 07 | Present | `/match-requests`, `/bookings/requests` | ⚠️ Mock extension cards |
| Request details | 08, 09, 11–14, 16–17, 20, 30, 34, 49, 102, 107, 109 | Partial | Booking/match request APIs | ⚠️ Missing states |
| Extension booking | 22, 23, 26 | Mock only | `start-extension` exists | ❌ Gap |
| Booking Confirmed | 10 | Present | Accept booking API | ✅ |
| Booking History / groups | 100, 101, 103, 106, 108, 110 | Missing | `/bookings?filter=...`, `booking_group` | ❌ Gap |
| Live / Upcoming / Completed booking detail | 36, 37, 38 | Missing dedicated screens | `/bookings/{id}`, `/session` | ❌ Gap |
| Verify Teams / Start Match | 18, 21, 28, 31, 32, 50–52 | Partial | Match readiness APIs | ⚠️ Captain OTP missing |
| Captain OTP Team A/B | New API contract | Missing | `POST /matches/{id}/captains/verify` | ❌ Gap |
| Toss | 53–60, 71–76, 84 | Present | Toss APIs | ⚠️ Must follow new flags |
| Scoring | 40–42, 61–64, 69, 78–80 | Present | Score APIs | ⚠️ Service cutoff not handled |
| Result / awards | 43–45, 65–67, 77, 81–83, 85, 90 | Present | Result + POTM APIs | ⚠️ Check new eligibility flags |
| Match History | 104–105, 88–89 | Present | Matches + bookings | ✅ |
| Profile | 91, 95 | Present | Profile API | ⚠️ New menu gaps |
| Wallet | 92–94 | Present | Wallet + statement | ⚠️ Statement/receipt not wired |
| Transactions / receipts | 97 | Partial | `/wallet/transactions/{id}` exists | ❌ Gap |
| Earnings filters | Guide | Missing | `/earnings?status=...` exists | ❌ Gap |
| My Tournaments | 96 | Present | Tournaments API | ✅ |
| My Pricing | 111–113 | Present local-only | No pricing API | ⚠️ Local mock |
| My Achievements | 98, 99 | Missing | No API found | ❌ UI + API gap |
| My Sports | 133, 134 | Missing | No dedicated API found | ❌ UI + API gap |
| Availability | 119–122 | Present | Availability CRUD | ✅ |
| Notifications | 123–129 | Present (local prefs) | Notification prefs API | ⚠️ Check sync |
| Bank | 115–118 | Present | Bank APIs | ✅ |
| Onboarding location → distance | 114 | Missing location save | `PUT /referee/location` exists | ❌ Gap |

---

## BLOCKER / MAJOR gaps

### 1. Home / Bookings shell is not the full Figma design
- `referee_shell_screen.dart` still has 4 tabs; new Figma has 5:
  `Home / Bookings / Scoring / Matches / Profile`.
- `referee_home_screen.dart` still renders old blocks above the booking board:
  `Referee Status`, `Needs Attention`, `Wallet Balance`, `Stats`.
- New `01/17/19/23` starts with `Bookings` and Requests/Live/Upcoming/Completed.

### 2. Extension flow is mock data
`extension_regions.dart`:
```dart
const bool kExtensionMockEnabled = true;
```
Hardcoded values are used in:
- `ExtendRequestCard`
- `RequestedExtensionCard`
- `ExtendedSessionBanner`

Current app does not read/use:
- `is_extension`
- `original_booking_id`
- `extension_of_booking_id`
- `remaining_seconds`
- `server_time`
- `extension_start_deadline_at`
- `can_start_extended_session`

No `POST /bookings/{booking}/session/start-extension` call is implemented.

### 3. Captain OTP verification missing
No app code calls:
```http
POST /api/v1/referee/matches/{matchId}/captains/verify
```
No UI for:
- Team A OTP
- Team B OTP
- independent `captains.A` / `captains.B` states
- `captain_verification_complete`
- `can_start_toss`
- `can_start_match`

Live check: independent tournament match `4210` returns `404` for this endpoint, so UI must be gated by Partner-linked match context, not shown for every match.

### 4. Booking tabs / history / `booking_group` missing
Current app has no:
- Bookings tab list from `/bookings?filter=...`
- `booking_group` model/rendering
- parent + extension child grouping
- Live / Upcoming / Completed booking detail screens

### 5. Request states missing
Current app lacks:
- Decline reason sheet (`06`)
- Declined detail (`07`)
- Expired dialog (`08`)
- Expired detail (`09`)
- `can_accept` / `can_reject` flags
- real extension request states (11/14/15)

Current decline uses fixed:
```dart
reason: 'Unavailable for this request'
```

### 6. Service gap / cutoff not handled
No app mapping for:
- `service_authorized`
- `active_service_booking_id`
- `active_service_is_extension`
- `service_remaining_seconds`

Scoring writes are not gated by active service state/gap.

### 7. Wallet / earnings
Current:
- `wallet_screen.dart` still says `Statement downloads are not available yet.`
- `TransactionDetailsScreen` uses passed data, not `/wallet/transactions/{id}`
- no earnings filters for `expected`, `pending`, `paid`, `simulated`

Live backend:
- statement CSV works
- `/earnings?status=simulated` currently returns 422 despite guide

### 8. Missing UI modules from full Figma
No references found for:
- Booking History (`100, 101, 103, 106, 108, 110`)
- My Achievements (`98, 99`)
- My Sports (`133, 134`)
- My Pricing is present but local-only
- dedicated Live/Upcoming/Completed booking detail screens

### 9. Contextual issue on tournament match
`GET /matches/4210` returns Partner-specific fields as `null` for an independent tournament match:
- `original_booking_id: null`
- `active_service_booking_id: null`
- `service_authorized: null`
- `captain_verification_required: null`
- `captains: null`

UI must treat these as **not applicable**, not failed, and must not show Captain OTP/extension UI for these matches.

---

## What is already working

- Referee auth / OTP
- Dashboard/stats/availability/profile
- Match list, match detail, schedule/venue/local times
- Incoming requests and accept/decline API
- Match scoring/toss/session/result/POM APIs
- Match History screen
- My Tournaments screen
- Wallet screen (basic balance/transactions)
- Bank screen
- Manage Availability
- Notification preferences
- My Pricing UI (local only)
- Fixed-width centred layout

---

## Recommended priority

1. Add **Bookings** fifth tab and align Home/Bookings with 01/17/19/23.
2. Remove `kExtensionMockEnabled` mock copy and wire real extension data.
3. Implement `start-extension` and dynamic session timers.
4. Implement Team A/B Captain OTP + readiness flags.
5. Wire booking tabs/history/`booking_group`.
6. Implement decline reason/expired states and `can_accept`/`can_reject`.
7. Wire service authorization/cutoff around scoring.
8. Wire earnings filters, receipt, and CSV statement.
9. Add My Achievements / My Sports screens only after backend contracts exist.
