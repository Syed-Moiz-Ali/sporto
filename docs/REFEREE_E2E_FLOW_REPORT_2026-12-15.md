# Referee E2E Flow Report — 2026-12-15 (live API)

Base: `https://app.spotoapp.in/api` · Auth: `send-otp` + `verify-otp {mobile_number, otp, session_key, device_id}` (OTP `1234` in this environment).
Note: Python clients need a browser `User-Agent` (Cloudflare error 1010 otherwise).

## Accounts

| Role | Mobile | User ID | Notes |
|---|---|---|---|
| Referee | 8977904104 | 12447 | Existing test referee ("Test Partner") |
| Partner | 8977904104 | 12447 (partner profile 12) | Same mobile, separate role token |
| User (created) | 9000000042 | 13071 | "E2E Test User", profile completed |
| User2 (created) | 9000000043 | 13072 | "E2E Captain Two", profile completed |
| Players (created) | 9000000101–0110, 9000000121–0130 | 13073–13092 | 10 per team, profiles completed |

## Tournament creation (NEW tournament 437) — COMPLETE, awaiting admin scheduling

1. Partner metadata: types (1 Knockout), sports (1 Cricket), formats (7 Super Over chosen for short E2E).
2. `POST /partner/tournaments` draft **437** (code `0RIBWJYOXD`) — requires `minimum_teams` + `maximum_teams` alongside type/sport/format/venues.
3. `PUT` details (name *E2E Flow Tournament 20261215-113402*, registration window, min 2/max 16, match config) — 200.
4. `PUT` rules (fields 1=`2`, 2=`11`) — 200.
5. Budget: first attempt failed (prize needs `tournament_prize_category_id`); after submit the tournament is locked (`Tournaments pending approval or approved cannot be edited`), so budget remained unset (`registration_fee=null`). Submit still succeeded.
6. `POST /submit {confirmation:true}` — 200, `approval_status=2` (pending).
7. **Admin approval (by user)**: `approval_status=4`, `approved_at` set, `approved_by=Administrator`, status flipped to Published (2).
8. Registration before publish: `422 Tournament registration is closed` (expected). After publish:
   - Team registration `POST /user/tournaments/437/register` requires `team_player_ids` = **team-player row ids** (user ids are rejected).
   - **E2E Warriors (2208)** → registration **2603** `REG-IQT25DS6`, XI valid (11).
   - **E2E Titans (2209)** → registration **2604** `REG-PCOCK7PO`, XI valid (11).
   - Both `Pending` (registration + payment). Matches: **0** — admin scheduling pending (user handles approval/schedule in admin).

Teams were created via `POST /user/teams {sport_id, team_name}` (captain auto-added), players invited by mobile
(`POST /user/teams/{id}/invitations {mobile_number}`), accepted via `POST /user/invitations/{id}/accept`.

## Tournament match play (existing QA tournament 434) — COMPLETE ✅

Referee assignment accept needed a Tuesday availability slot covering the match local time
(4211 accept initially `409 outside working hours`; widened Tuesday slot to 00:00–23:59, then accepted).

| Match | Flow | Result |
|---|---|---|
| SF1 **4210** (T20, Team1 2197 vs Team4 2200) | Pre-verified; toss CALL→FLIP→SET_DECISION (BAT_FIRST); session start; innings1 6/10 all out; chase; COMPLETE | **Team 4 won**, POTM 13021 (captain) |
| SF2 **4211** (Team2 2198 vs Team3 2199) | Accept (2543) → verify teams/ground → toss → start; innings1 6/10; chase trap (see quirks) → undo → 4+4 chase; COMPLETE | **Team 3 won**, POTM 13010 (captain) |
| Final **4212** (Team4 vs Team3) | Participants auto-resolved; verify → toss → start; innings1 6/10; chase 4+4; COMPLETE | **Team 3 won (champions)**, POTM 13010 |

Verified live per match: toss state machine, session start/end semantics, ball-by-ball scoring
(SET_BATTERS/SET_BOWLER/ADD_EVENT/END_PERIOD/COMPLETE), result, POTM award.
Smoke GETs 200: session, score, scorecard, commentary, graphs. Referee statistics: completed 2 → **5**.
User views (match detail/score/scorecard/commentary/completed list) and partner tournament match list all reflect completions.
Earnings filters all/expected/pending/paid 200 (empty); **`simulated` still 422** (known backend mismatch).

### Backend quirks found (worth reporting upstream)
1. **Premature SUPER_OVER_REQUIRED**: when team totals become level mid-innings (e.g. 0–0 after a first-ball wicket, or 6–6 at chase start), `result.status` flips to `SUPER_OVER_REQUIRED` and `allowed_actions` collapses to `[START_SUPER_OVER, UNDO_LAST]`; `START_SUPER_OVER` then 409s ("regulation innings complete" required). Workaround used: UNDO_LAST + jump over equality (4+4 chase). Innings completed via wickets after scoring first is safe only while totals unequal.
2. `POST /matches/{id}/session/end` after score `COMPLETE` returns `409 Match is already completed` — use exactly one completion path (per guide this is expected; client should not also call end).
3. `GET /earnings?status=simulated` → 422 despite guide documenting it.

## Referee bookings — created, payment BLOCKED (admin action needed)

Discover prerequisites found the hard way:
- Referee location must be set (`PUT /referee/location {latitude, longitude}` — stored on profile).
- Weekly slot for the booking weekday must cover the window (`POST /referee/availability`).
- Discover `city` must exactly match the referee's `preferred_city` (`hyd` here, not `Hyderabad`) — exact-string CITY_MATCH.

| Booking | Created | Payment | State |
|---|---|---|---|
| Partner DIRECT **21** (`RB-7674C3AE...`, 60m, ₹200.20) | Quote + create 201 | `payment/initiate` **404** (all variants/methods); `pay-wallet` → 422 insufficient (attempt 15 FAILED) | `PENDING_PAYMENT` |
| User DIRECT **22** (`RB-75BF4ABC...`, 60m, ₹200.20) | Browse (referee found) + quote + create 201 | `payment/initiate` **404** (all variants); `pay-wallet` → 422 insufficient (attempt 16 FAILED) | `PENDING_PAYMENT` |

Both payer wallets are `EMPTY / 0.00` (partner user 12447, user 13071) and no wallet funding/topup endpoint exists in any Postman collection.
**To unblock:** admin seeds both payer wallets (≥ ₹200.20) **or** backend deploys the documented mock `payment/initiate` + `payment/verify` routes for partner/user bookings.
Downstream booking steps (referee accept → start OTP verify → assign-match/captain OTPs → extension start → end OTP) therefore could not be exercised live for bookings; they are covered by app/widget + datasource contract tests. Independent-tournament captain OTP is exempt (null fields), so the Captain A/B live flow awaits a paid partner-linked booking.

## Booking payment fix (app side, done 2026-12-15)

Live probing proved the documented mock `payment/initiate` + `payment/verify` routes return **404 for both partner and user bookings**, while `POST .../pay-wallet {idempotency_key}` exists and fails only with `422 Insufficient available balance` (creating a FAILED payment attempt).

Partner app changes (this repo):
- `packages/core`: `PartnerRefereeBookingApiEndpoints.payWallet(bookingId)`.
- `packages/partner_data`: `payPartnerBookingWallet(bookingId, idempotencyKey)`.
- Partner `booking_repository.payBooking`: wallet method → pay-wallet; external method keeps initiate+verify (works once backend deploys those routes).
- Partner live booking details `_pay`: now pay-wallet.
- Verified: core/partner_data analyze clean; partner_data tests 23 passed; partner booking tests 18 passed.

To finish booking E2E live, admin must seed payer wallets (suggested ₹5,000 simulated balance each):
- Partner payer wallet — user **12447** (booking 21 needs ₹200.20)
- User payer wallet — user **13071** (booking 22 needs ₹200.20; user app is a separate codebase and needs the same pay-wallet switch, or backend deploys mock initiate)

## Summary

- ✅ Auth (all roles) + user creation + profiles + teams + players (invites/accepts)
- ✅ Tournament create → submit → admin approve/publish → team registrations (437 ready for admin scheduling)
- ✅ Full knockout played live: toss, scoring, completion, result, POTM (4210/4211/4212)
- ✅ Cross-role smoke: referee stats/wallet/tournaments, user match views, partner match lists
- ❌ Booking payments blocked: mock initiate routes 404 + EMPTY payer wallets (bookings 21/22 created, unpaid)
- ⚠️ Backend quirks: premature SUPER_OVER_REQUIRED on level totals; earnings `simulated` 422; budget locked post-submit
