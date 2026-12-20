# Backend issues - 2026-12-20 (partner referee booking, wallet, tournament flow)

Environment: live `https://app.spotoapp.in/api` - partner app + referee app (Flutter).
Accounts: partner profile 12 / referee user 12447 (same mobile, role-scoped tokens).
All items below were reproduced live today unless marked otherwise.

---

## P0 - blocks the partner referee booking flow

### 1. `city` is matched exactly against the referee's stored `preferred_city`

- Endpoints: `POST /v1/partner/referee/search`, `POST /v1/partner/referee/quote`
- Steps: body with `sport_id: 1, booking_date: 2026-12-22, start_time: 10:00, duration_minutes: 120, venue_name, timezone`.
  - `city: "hyd"` -> `200`, 1 eligible referee (referee 12447, `preferred_city: "hyd"`), quote `₹400.40`.
  - `city: "Hyderabad"` -> `200` with `total: 0` (search) and `422` `{"referee_id": ["No eligible available referee matches this sport, location and time."]}` (quote).
- Impact: the app sends the city taken from a real Google address ("Hyderabad"), so no referee is ever found. Any referee whose stored city differs in spelling/case/alias is invisible.
- Expected: normalize matching (case-insensitive, alias/like match), or return a canonical city and accept it.

### 2. Zero-fee registration stays payment-pending and blocks scheduling

- Tournament with `registration_fee = 0.00` (set via `PUT /partner/tournaments/{id}/budget`).
- Team registration `POST /v1/user/tournaments/{id}/register` -> `201`, but `payment_status = PENDING`.
- Admin panel refuses to generate the schedule while registration payment is pending.
- There is **no** endpoint on the user or partner side to settle a registration payment (checked all Postman collections), and `PUT /partner/tournaments/{id}/registrations/{rid}/approve` succeeds but does not change `payment_status`.
- Expected: auto-settle registrations when the fee is 0/null, or expose a registration payment endpoint.

### 3. Published schedule is still reported as unpublished

- Tournament 441: admin generated and published the schedule; matches exist with teams and times.
- `POST /v1/partner/tournaments/441/matches/4218/referees` -> `409 "Publish the schedule before assigning referees."`
- The partner app Matches tab shows the same message ("Publish the schedule before assigning referees.").
- Expected: confirm what the admin "publish" action sets (`schedule_is_published`), or document the exact publish call the app should use.

---

## P1 - partner booking lifecycle

### 4. Standalone matches cannot be scored

- Booking match created via `POST /partner/referee/bookings/{id}/assign-match` with `{"sport_format_id": 4, "team_ids": [...]}` -> match created.
- `GET /referee/matches/{id}/score` -> `scoring.enabled = false`, `method: EVENT_BASED` (tournament matches return `BALL_BY_BALL`, enabled).
- `POST /referee/matches/{id}/session/start` -> `409 "Scoring is disabled for this match."`
- The match-start OTP endpoint only exists under a tournament (`/partner/tournaments/{tournament}/matches/{match}/session/otp`), so a standalone match can never start a scoring session.
- Expected: enable scoring for standalone booking matches, or document the limitation in MD06.

### 5. `session/end` returns 404 for an ONGOING booking

- `POST /v1/partner/referee/bookings/26/session/end {}` while booking 26 is `ONGOING` -> `404 Resource not found`.
- Same call on an EXPIRED booking 21 -> `409 "An ongoing, verified booking session is required."` (correct shape).
- Expected: lifecycle `409` with a reason (e.g. "match must be completed"), not `404`.

### 6. One active token per user - second login invalidates the first session

- Logging in via `POST /v1/{role}/verify-otp` from a script while the app was logged in made the app's token return `401` on every request.
- If this is intended, document it; otherwise allow multiple active tokens per user/device.

---

## P2 - missing fields / APIs (UI shows "—" or omits sections)

### 7. Referee directory has no useful fields

- `GET /v1/partner/referee/directory` returns only `id, name, profile_photo_url, status`.
- The Assign Referee picker shows Level "—", rating "—", matches "—", "Assigned to — matches" and a derived "Available Now" for every referee.
- Expected: include level, rating, matches handled and current availability - or the UI must call `POST /referee/{id}/profile` per referee (expensive).

### 8. Partner tournament match detail is sparse

- `GET /v1/partner/tournaments/{id}/matches/{matchId}` returns only `id` and `status` - no teams, schedule time, venue or referee assignment.
- Expected: the same fields as the list DTO (teams, scheduled time, assignment).

### 9. Partner money APIs missing

- `GET /v1/partner/wallet` works (payer wallet + tournament balances).
- `GET /v1/partner/wallet/transactions`, `/v1/partner/earnings`, `/v1/partner/settlements`, `/v1/partner/bank/*` -> `404`.
- Expected: wallet ledger / earnings / settlements / bank APIs, or an explicit "not planned" note so the app can show honest unavailable states.

---

## Verified working (no action needed)

- Wallet top-up: `POST /v1/partner/wallet/top-ups` (idempotent) + `POST /top-ups/verify` + `GET /top-ups` - credit applied correctly.
- New canonical booking root `/v1/partner/referee/*`: search, quote, bookings, booking detail, pay-wallet, last-assigned, directory, rates, profile, reviews, extension-quote, extend, session, session OTP, review (lifecycle 409s are correct).
- Booking chain: create -> pay -> referee accept -> assign standalone match -> verify teams/ground -> captain OTPs -> toss -> scoring -> result -> POTM on a tournament match.
- Extension chain: `extension-quote` -> `extend` -> pay child -> referee accepts extension invitation.

## Notes for the reader

- The old partner booking root `/v1/partner/referee-bookings` and `/v1/partner/referees` now return `404`; both apps were migrated.
- Test IDs referenced above: bookings 21/25/26/29/30, child 27, matches 4207/4208/4213/4214/4218, tournaments 439/440/441.
