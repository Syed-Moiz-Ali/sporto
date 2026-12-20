# Partner Referee Booking — frontend integration (MD06)

Base: `/api/v1/partner/referee`. All requests need the signed-in Partner's bearer token. Booking/catalog operations require an active approved Partner profile. For POST use `Content-Type: application/json` and raw JSON; for GET use pagination query parameters where supported. The global directory retains its existing access and response contract.

Import [Partner referee collection](../postman/Partner/referee.php.postman_collection.json). Set `partner_base_url` and `base_url` to your server origin (no trailing /api), `token` to the Partner token, and fixture IDs and dates to suitable local values. Responses in the collection are illustrative, not recorded live results.

## Canonical API list

| Method | Path relative to base | Purpose |
| --- | --- | --- |
| GET | /directory | Global referee directory |
| POST | /rates | Sport rates, optional named referee rate |
| POST | /availability | Date chips and available start-time slots |
| POST | /search | Eligible referee discovery, paging and sorting |
| POST | /{referee}/slot-quote | Selected DIRECT referee availability and price |
| POST | /{referee}/profile | Public profile and actual ratings, certification, rates |
| GET | /{referee}/reviews | Visible verified review history |
| GET | /last-assigned | Previously accepted referees; slot availability not guaranteed |
| POST | /quote | Current server-calculated price and eligibility |
| GET | /bookings | Status-filtered booking history and counts |
| POST | /bookings | Create unpaid booking |
| GET | /bookings/{booking} | Booking, session, match and booking-group details |
| POST | /bookings/{booking}/pay-wallet | Debit the actual payer wallet |
| GET | /bookings/{booking}/payments | Stored payment attempts/refunds |
| POST | /bookings/{booking}/assign-match | Assign a match after acceptance |
| GET | /bookings/{booking}/session | Session state and server time |
| POST | /bookings/{booking}/session/otp | Issue Start OTP |
| POST | /bookings/{booking}/session/end | Owner ends verified service |
| POST | /bookings/{booking}/cancel | Cancel under lifecycle rules |
| POST | /bookings/{booking}/extension-quote | Read-only duration eligibility and price |
| POST | /bookings/{booking}/extend | Create a linked unpaid child |
| POST | /bookings/{booking}/review | Submit rating and comment after verified completion |

## Migration from old client URLs

Replace `/api/v1/partner/referees` with `/api/v1/partner/referee/directory`. Replace the old `/api/v1/partner/referee-bookings` prefix with `/api/v1/partner/referee/bookings` for booking operations. Rates, quote and last-assigned are under the new root, not /bookings. Old GET /referee-bookings/referees becomes POST /referee/search; old GET /referee-bookings/referees/{referee} becomes POST /referee/{referee}/slot-quote. Move search parameters to JSON body. Old paths are intentionally removed; there are no compatibility aliases. User, Referee and tournament-specific routes remain unchanged. Wallet top-ups remain in Partner/partner.php.

## Booking flow

1. Rates: POST /rates with `{"sport_id":1}`. DIRECT can include `referee_id`. Never hardcode rates from Figma.
2. Calendar: POST /availability with sport_id, booking_method, booking_type, booking_date (YYYY-MM-DD), duration_minutes for HOURLY, city, timezone (configured Asia/Kolkata), optional coordinates and days (1–7). DIRECT requires selected referee_id. Read calendar_days and slots. Calendar slots are a snapshot, not a reservation.
3. Discovery: POST /search with the following payload. For DIRECT browsing omit referee_id; for a named quote use the selected ID in /{referee}/slot-quote and DIRECT. For quote or create with DIRECT the body requires referee_id. QUICK must omit referee_id.
   
```json
{
  "sport_id": 1,
  "booking_method": "DIRECT",
  "booking_type": "HOURLY",
  "booking_date": "2027-01-04",
  "start_time": "10:00",
  "duration_minutes": 120,
  "venue_name": "Example Arena",
  "city": "Hyderabad",
  "timezone": "Asia/Kolkata",
  "sort": "best_match",
  "page": 1,
  "per_page": 20
}
```

Use a real future date, sport and venue. DAILY uses configured base hours; Partner initial extra hours are not supported. Profile/review reads use actual records; missing ratings are null. Profile accepts optional sport_id and location. Last-assigned is history, not an availability guarantee.
4. Quote then create. The created booking is PENDING_PAYMENT. Pay with `{"idempotency_key":"unique-booking-payment-key"}`; server uses frozen amount; do not submit price or payment evidence. Wallet only. Use existing top-up APIs if needed. Card, Google Pay and UPI shown in Figma are not implemented as direct referee payments.
5. After actual referee acceptance, POST assign-match with either `{"match_id":123}` (eligible owned published fixture) or `{"sport_format_id":1,"team_ids":[2,3]}` (standalone). Never send both. Booking reads return match_id (service match) and match/tournament display metadata where linked; match.teams contains actual existing slots/teams. Child display metadata may refer to original match before service handoff.
6. Owner requests /session/otp using `{"phase":"start"}`; referee verifies their Start OTP. Match readiness/captain checks and score flow remain unchanged. Use server_time, scheduled times, remaining_seconds and can_end_session rather than inventing local state. Match End does not end booking service or settle referee earning. Owner /session/end uses `{}` after match completion; eligible scheduled completion uses existing refresh logic.
7. After verified completion, use `can_review` and review_id from booking detail. Submit `{"rating":5,"comment":"Professional service"}` to /bookings/{booking}/review. One review per booking; real unrefunded wallet debit and verified completed service/earning required. Quick Tags are not stored or supported. A repeated review or ineligible booking returns 409.
8. Extend: send `{"additional_hours":2}` to /bookings/{booking}/extension-quote on the original booking. Response includes available, max_additional_hours (up to 12), unavailability reason, original end, start/end, price and pricing_snapshot. It creates nothing and holds no slot. Only when available, call /extend with the same hours; actual booking revalidates. Pay and accept the linked child separately. Its original Start handoff and end rules remain unchanged.

## Errors and local verification

401 unauthenticated; 404 absent/out-of-scope booking/referee/Partner profile; 409 invalid lifecycle, duplicate review, or conflicting extension; 422 invalid input or eligibility/payment validation. The quote returns available=false for unavailable requested extension durations rather than creating an invalid booking.

No new database tables, migrations, seeders or payment infrastructure. API source and collection were synchronized; owner still needs to run local runtime tests:
```sh
git pull origin main
php artisan route:list --path=api/v1/partner/referee
php artisan test --filter=PartnerRefereeBookingTest
php artisan test --filter=RefereeBookingPostmanContractTest
php artisan test --filter=RefereeAvailabilityPostmanContractTest
php artisan test --filter=RefereePostmanCanonicalCollectionsTest
php artisan test tests/Feature/RefereeBooking
```
Use a disposable testing database. These tests have not been executed by this delivery.
