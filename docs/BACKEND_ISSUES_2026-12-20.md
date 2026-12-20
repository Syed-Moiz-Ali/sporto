# Backend issues - 2026-12-20 (partner referee booking, wallet, tournament flow)

Environment: live `https://app.spotoapp.in/api` - partner app + referee app (Flutter).
Accounts: partner profile 12 / referee user 12447 (same mobile, role-scoped tokens).
Rechecked live on 2026-12-20 evening. Items marked **(verified)** were reproduced today.

---

## P0 - blocks linking a booking to a match

### 1. `assign-match` (booking -> match) always rejects **(verified)**

- Endpoint: `POST /v1/partner/referee/bookings/{booking}/assign-match`
- Tried `{"match_id": 4218}`, `4219`, `4220` (tournament 441, published), `4204`, `4205` (tournament 431), `4208` (unassigned after removing the referee).
- Every call: `409 {"message": "Select an unassigned, pending match in your tournament with two resolved teams of the booked sport."}`
- The matches are in the partner's tournaments, scheduled, with two resolved teams, cricket, and (for 4218/4208) no referee.
- Impact: a referee booking can never be attached to a scoring match, so the booking service and the match run as separate tracks.
- Expected: either accept these matches or document the exact eligibility rule (e.g. match time must overlap the booking service window) and return it in the message.

---

## P1 - match timing / assignment

### 2. Match time appears in two different timezones **(verified)**

- Tournament 441 match 4218 is rendered `Today, 02:36 PM` on the tournament matches list and `Today, 02:36 AM` in the Referees tab / assign screen / referee app.
- The referee working-hours check then rejects the 3 AM interpretation: `409 This match is outside the referee enabled working hours.`
- Expected: one consistent timezone (Asia/Kolkata) across schedule generation and every list/detail DTO, or explicit `*_local` fields everywhere.

### 3. Referee assignment conflicts **(verified)**

- `POST /v1/partner/tournaments/441/matches/4218/referees {"referee_id":12447,"role":"Main Referee"}` -> `409 This referee has an overlapping confirmed assignment.`
- Other matches/referees -> `409 This match is outside the referee enabled working hours.`
- Assignment itself works (4219 and 4220 -> `201 Referee assigned successfully`), so this is the conflict/working-hours rule - see issue 2 for the timezone root cause.

### 4. Standalone match scoring is disabled **(verified)**

- Match created via `assign-match {sport_format_id, team_ids}`: `GET /referee/matches/{id}/score` -> `scoring.enabled=false`, `method: EVENT_BASED` (tournament matches: `BALL_BY_BALL`, enabled).
- `POST /referee/matches/{id}/session/start` -> `409 Scoring is disabled for this match.`
- The match-start OTP endpoint exists only under a tournament (`/partner/tournaments/{t}/matches/{m}/session/otp`), so a standalone match can never start scoring.
- Expected: enable scoring for standalone booking matches, or document the limitation.

### 5. `session/end` returns 404 for an ONGOING booking **(verified)**

- `POST /v1/partner/referee/bookings/26/session/end {}` while booking 26 was `ONGOING` -> `404 Resource not found`.
- Same call on an EXPIRED booking -> `409 An ongoing, verified booking session is required.` (correct shape).
- Expected: lifecycle `409` with a reason, not `404`.

---

## P2 - labels, sessions, missing fields

### 6. New booking labeled "Extend Request" in the referee app **(verified)**

- Booking 32 was created fresh from the partner app (new booking, no extension), but the referee app request list shows `Extend Request ... Extension Details` and the details screen offers `Accept Extended Session`.
- Expected: a normal booking invitation ("Booking Request", "Accept Session").

### 7. One active token per user **(verified)**

- Logging in via `POST /v1/{role}/verify-otp` from a script while the app was logged in made the app's token return `401` on every request.
- If intended, document it; otherwise allow multiple active tokens per user/device.

### 8. Referee directory returns no useful fields **(verified)**

- `GET /v1/partner/referee/directory` returns only `id, name, profile_photo_url, status`.
- The Assign Referee picker shows Level "—", rating "—", matches "—", "Assigned to — matches" and a derived "Available Now" for everyone.
- Expected: include level, rating, matches handled and current availability (or document that the UI must call `/referee/{id}/profile` per referee).

### 9. Partner tournament match detail DTO is sparse **(verified)**

- `GET /v1/partner/tournaments/{id}/matches/{matchId}` returns only `id` and `status` - no teams, schedule time, venue or referee assignment (the list DTO has them).
- Expected: the same fields as the list DTO.

### 10. Partner money APIs missing **(verified)**

- `GET /v1/partner/wallet` works (payer wallet + tournament balances, top-ups work).
- `GET /v1/partner/wallet/transactions`, `/v1/partner/earnings`, `/v1/partner/settlements`, `/v1/partner/bank/*` -> `404`.
- Expected: wallet ledger / earnings / settlements / bank APIs, or an explicit "not planned" note.

---

## Fixed / verified working (no action needed)

- City matching: `POST /partner/referee/search` + `/quote` now accept both `city: "hyd"` and `city: "Hyderabad"` (previously exact-match only).
- Wallet top-ups: `POST /partner/wallet/top-ups` (idempotent) + `/verify` + `GET /top-ups` credit correctly.
- Schedule publish: after publishing, `POST /partner/tournaments/{id}/matches/{mid}/referees` succeeds (`201`).
- Zero-fee tournament registrations settle as paid for new registrations.
- Full partner->referee booking loop works in both app UIs (booking 32: created + paid in the partner app, accepted in the referee app).
- Canonical `/v1/partner/referee/*` root (MD06): search, quote, bookings, pay-wallet, rates, profile, reviews, extension-quote, extend, session, review.
- Toss wizard, live scoring pad, match completion, result and POTM on tournament matches.

## Notes

- The old partner booking root `/v1/partner/referee-bookings` and `/v1/partner/referees` return `404`; both apps were migrated.
- Test IDs: bookings 21/25/26/29/30/31/32, matches 4205/4207/4208/4214/4218/4219/4220, tournaments 439/440/441.
