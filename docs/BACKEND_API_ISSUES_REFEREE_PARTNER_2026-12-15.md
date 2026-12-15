# Backend API Issues — Referee + Partner E2E Test Findings (15 Dec 2026)

**Environment:** `https://app.spotoapp.in/api` (live)
**Test account (both roles):** mobile `8977904104` — Referee user `12447` ("Test Partner"), Partner profile `12`
**Context:** Full live flow tested via Postman collections — tournament creation/submit/registration, match play (toss → scoring → result → POTM all working), partner referee booking creation. Issues below are the only failures found.

---

## 1. 🔴 Partner booking mock payment routes missing (404)

- `POST /api/v1/partner/referee-bookings/{booking_id}/payment/initiate` → **404** `{"success":false,"message":"Resource not found."}`
- `POST /api/v1/partner/referee-bookings/{booking_id}/payment/verify` → **404** (same)
- Tried payment methods `MOCK_EXTERNAL`, `MOCK_WALLET`, `UPI`; also the `payments/initiate` path variant — all 404.
- These routes are documented in the Postman collection (`partner.php` — "Initiate Payment (Simulated)" / "Verify Payment (Simulated)") and are called by the Flutter partner app (`initiatePartnerBookingPayment` / `verifyPartnerBookingPayment`), but appear **not registered server-side**.
- Repro: Partner booking **21** created successfully (DIRECT, ₹200.20, `PENDING_PAYMENT`); initiate payment → 404.
- **Request:** deploy these routes, or confirm they were intentionally removed and update the collection/app contract.

## 2. 🔴 No partner payer-wallet funding path (pay-wallet always insufficient)

- The only working partner booking payment endpoint is `POST /v1/partner/referee-bookings/{id}/pay-wallet {idempotency_key}`, but:
  - `GET /v1/partner/wallet` → `payer_wallet {status:"EMPTY", available_balance:"0.00"}`
  - `pay-wallet` → `422 {"message":"Insufficient available balance.","errors":{"payment_id":...}}` (creates a FAILED payment attempt, e.g. attempt 15 on booking 21)
- No top-up endpoint exists in any Postman collection. Probed and all **404**: `/v1/partner/wallet/topup`, `/add-funds`, `/credit`, `/simulate-credit`, `/fund`.
- **Request (any one):** seed a simulated balance for the partner payer wallet (user 12447), **or** provide a mock top-up/credit endpoint for dev/test, **or** fix issue #1.

**Impact of #1 + #2:** partner bookings cannot be paid end-to-end, so downstream flow (referee accept → session OTPs → assign-match → captain OTP → extension → end) cannot be E2E-tested live. All downstream code is implemented in the apps.

## 3. 🟠 Referee earnings `simulated` filter rejected (422)

- `GET /api/v1/referee/earnings?status=simulated` → **422** `{"status":["The selected status is invalid."]}`
- `all`, `expected`, `pending`, `paid` all work (200, empty lists on this account). The integration guide §14.1 documents `simulated` (`SIMULATED_UNFUNDED`).
- **Request:** add `simulated` to the allowed status values (or correct the guide).

## 4. 🟠 Referee scoring: premature `SUPER_OVER_REQUIRED` when totals are level

- Repro (match 4210, T20): first-ball WICKET at 0–0 → `result.status = "SUPER_OVER_REQUIRED"`, `allowed_actions = [START_SUPER_OVER, UNDO_LAST]`, `innings_complete = false`.
- `START_SUPER_OVER` then fails: **409** `"Super Over can only be started if the regulation innings are complete."` → scoring deadlocked except UNDO_LAST.
- Same trap at 6–6 at the start of a chase (match 4211) — worked around in testing via UNDO + scoring 4+4 to jump over equality.
- **Expected:** `SUPER_OVER_REQUIRED` only after regulation innings are complete with tied scores — not whenever team totals happen to be level mid-innings. Normal dot balls/wickets at 0–0 in innings 1 will trigger this in the real app too.

## 5. 🟡 Partner referee discover: city match is exact-string against referee `preferred_city`

- `GET /v1/partner/referee-bookings/referees?...&city=Hyderabad` → **0 results** for referee 12447 whose `preferred_city` is `hyd`; `city=hyd` → referee found.
- Full city names selected in the app will miss referees stored with abbreviated/differently-cased city values.
- **Request:** normalize city comparison server-side (case/whitespace/full-name vs stored value), or confirm seed data must always store canonical city names.
- Note: discover also requires the referee's weekly availability slot + `PUT /referee/location` to be set — both work correctly once configured.

## 6. Minor notes (likely by design — just confirming)

- `POST /v1/referee/matches/{id}/session/end` after score `COMPLETE` → `409 Match is already completed` (guide says choose one completion action; flagging in case clients double-call).
- Partner tournament `PUT .../budget` after submit → `422 Tournaments pending approval or approved cannot be edited` (prize category must be set before submit).

---

**Working fine (for contrast):** referee/partner auth (send/verify OTP), profiles, availability slots + online status, referee location update, partner tournament create/details/rules/submit + admin approve/publish, registrations, schedule assign-referee, referee match-request accept, verify teams/ground, toss (CALL/FLIP/SET_DECISION), session start, ball-by-ball scoring, match complete, result, Player-of-the-Match award, scorecard/commentary/graphs/leaderboards, partner booking discover/quote/create, wallet/earnings (except #3), bank APIs.
