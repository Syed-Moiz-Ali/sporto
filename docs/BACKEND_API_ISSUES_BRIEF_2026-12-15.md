# Backend API Issues — E2E Test Findings (15 Dec 2026)

**Environment:** `https://app.spotoapp.in/api` (live)
**Test accounts:** Referee/Partner mobile `8977904104` (user 12447, partner profile 12) · User `9000000042` (user 13071)
**Context:** Full live flow tested via Postman collections — tournament creation/registration, match play (toss/scoring/result/POTM all working), partner + user referee bookings. Issues below are the only failures found.

---

## 1. 🔴 Partner booking mock payment routes missing (404)

- `POST /api/v1/partner/referee-bookings/{booking_id}/payment/initiate` → **404** `{"success":false,"message":"Resource not found."}`
- `POST /api/v1/partner/referee-bookings/{booking_id}/payment/verify` → **404** (same)
- Tried methods `MOCK_EXTERNAL`, `MOCK_WALLET`, `UPI`; also `payments/initiate` variant — all 404.
- These routes are documented in the Postman collection (`partner.php` — "Initiate Payment (Simulated)" / "Verify Payment (Simulated)") and used by the Flutter partner app, but appear **not registered server-side**.
- Repro: Partner booking **21** created successfully (DIRECT, ₹200.20, `PENDING_PAYMENT`); initiate payment → 404.
- **Request:** deploy these routes (or confirm they were intentionally removed and update collections/app contract).

## 2. 🔴 User booking mock payment routes missing (404)

- `POST /api/v1/user/referee-booking/{booking_id}/payment/initiate` → **404**
- `POST /api/v1/user/referee-booking/{booking_id}/payment/verify` → **404** (documented in user referee-booking collection)
- Repro: User booking **22** created successfully (DIRECT, ₹200.20, `PENDING_PAYMENT`); initiate with `{payment_method:"UPI", idempotency_key}` → 404.
- **Request:** same as above.

## 3. 🔴 No payer-wallet funding path (both roles blocked at pay-wallet)

- The only working payment endpoint on both booking types is `POST .../pay-wallet {idempotency_key}`, but:
  - Partner wallet (`GET /v1/partner/wallet`): `payer_wallet {status:"EMPTY", available_balance:"0.00"}`
  - User wallet (`GET /v1/user/wallet`): `balance "0.00", status "EMPTY"`
  - `pay-wallet` → `422 {"message":"Insufficient available balance.","errors":{"payment_id":...}}` (creates a FAILED payment attempt)
- No top-up endpoint exists in any Postman collection. Probed and all **404**: `/partner/wallet/topup`, `/add-funds`, `/credit`, `/simulate-credit`, `/fund`.
- **Request (either):** seed simulated balances for test payer accounts (partner user 12447, user 13071), **or** provide a mock top-up/credit endpoint for dev/test, **or** deploy fixes for issues 1–2.

Impact of 1–3: referee bookings cannot be paid end-to-end (partner or user), so downstream booking flow (referee accept → session OTPs → assign-match → captain OTP → extension → end) cannot be E2E-tested live. Everything downstream of payment is implemented in the apps and contract-tested.

## 4. 🟠 Earnings `simulated` filter rejected (422)

- `GET /api/v1/referee/earnings?status=simulated` → **422** `{"status":["The selected status is invalid."]}`
- `all`, `expected`, `pending`, `paid` all work (200). The integration guide §14.1 documents `simulated` (`SIMULATED_UNFUNDED`).
- **Request:** add `simulated` to the allowed status values (or correct the guide).

## 5. 🟠 Scoring: premature `SUPER_OVER_REQUIRED` when totals are level

- Repro (match 4210): first ball WICKET at 0–0 → `result.status = "SUPER_OVER_REQUIRED"`, `allowed_actions = [START_SUPER_OVER, UNDO_LAST]`, `innings_complete=false`.
- `START_SUPER_OVER` then fails: **409** `"Super Over can only be started if the regulation innings are complete."` → scoring is deadlocked except UNDO.
- Same trap at 6–6 at the start of a chase (match 4211) — worked around in testing via UNDO + scoring 4+4 to jump over equality.
- **Expected:** `SUPER_OVER_REQUIRED` only after regulation innings are complete with tied scores — not whenever totals happen to be level mid-innings.
- Note: normal dot balls/wickets at 0–0 in innings 1 can trigger this, so real referees in the app will hit it too.

## 6. 🟡 Referee discover: city match is exact-string against `preferred_city`

- `GET /partner/referee-bookings/referees?city=Hyderabad` → **0 results** for the test referee whose `preferred_city` is `hyd`; `city=hyd` → found.
- Full city names from the app's location picker will miss referees seeded with abbreviated/differently-cased city values.
- **Request:** normalize city comparison server-side (case/whitespace/full-name vs stored value), or confirm seed data should always store canonical city names.

## 7. Minor notes (likely by design — just confirming)

- `POST /matches/{id}/session/end` after score `COMPLETE` → `409 Match is already completed` (guide says choose one completion action; flagging in case clients double-call).
- Tournament `PUT .../budget` after submit → `422 Tournaments pending approval or approved cannot be edited` (prize category id must be set pre-submit).

---

**Working fine (for contrast):** all auth roles, tournament create/details/rules/submit + admin approve/publish, team create/invite/accept, tournament registration, schedule assign-referee, match-request accept, verify teams/ground, toss (CALL/FLIP/SET_DECISION), session start, ball-by-ball scoring, match complete, result, POTM award, scorecard/commentary/graphs/leaderboards, wallet/earnings (except #4), bank, availability.
