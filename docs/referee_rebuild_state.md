# Referee App UI Rebuild State

**Source of truth:** `redesign/full_refree_figma` (134 variants / 74 logical screens)
**Design size:** 390x844, Quicksand, #090C10 canvas, amber #F4B41A accent, green #2BB673
**API source:** `new_apis/SPORTO_REFEREE_FRONTEND_INTEGRATION_GUIDE.md` + live APIs

## Path

Full rebuild, restricted first wave: **5-tab shell + Home dashboard + Bookings tab**.

## Gate status

| Gate | Status | Evidence |
|---|---|---|
| 0 Audit | PASS (existing) | `docs/REFEREE_FULL_FLOW_AUDIT_2026-12-14.md` |
| 1 Data truth | PASS for live referee API shapes | audit report, live samples in conversation |
| 2 Brief 1 | Deferred (UI-wave in progress) | data layer already has bookings/matches/requests loaders |
| 3 Spec | Using full Figma export as approved spec | `redesign/full_refree_figma/` |
| 4 Architecture | Existing feature-first app kept | no router/business-logic rewrite in wave 1 |
| 5 Visual language | Tokens aligned to Figma `tokens.css` | `referee_figma_theme.dart` |
| 6 Wave 1 | PASS after QA fixes; tests green | 44px targets, AA contrast, strict fields, interactive tabs/search, real-only ads; goldens refreshed |
| 6 Wave 2 | PASS; analyze + full tests green | request flow 07/08/09/10; verify/start/Captain OTP/extension timer 18/21; 6 new goldens |
| 6 Wave 3 | PASS; analyze + full tests green | booking history/details 36-38/100-110; profile/wallet/pricing/tournaments/achievements/sports 91-99/111-113/133-134; toss/scoring/result/scorecard/history 35/40-90/104-105; bank/availability/notifications 114-129 |

## Wave 1 files

- `apps/referee_app/lib/features/matches/presentation/screens/referee_shell_screen.dart`
  - 5 tabs: Home / Bookings / Scoring / Matches / Profile.
  - Exact Figma Navbar assets copied into `packages/ui_kit/assets/home_redesign/icons/`.
- `apps/referee_app/lib/features/matches/presentation/screens/home_dashboard_screen.dart`
  - Figma 01/02/03/04 Home dashboard.
- `apps/referee_app/lib/features/matches/presentation/screens/bookings_screen.dart`
  - Figma 06/15/27/29/33 Bookings tabs (Requests / Live / Upcoming / Completed).

## Kill list (wave 1)

- 4-tab `_FigmaRefereeNavBar` in `referee_shell_screen.dart` (replaced).
- Old Home status/wallet/stats + booking-board mixed layout (replaced by Home dashboard + Bookings tab; old `referee_home_screen.dart` retained only until tests/screens migrate, then deleted).

## Wave 2 files

- `screens/incoming_requests_screen.dart`, `request_details_screen.dart`, `accept_booking_screen.dart`, `booking_confirmed_screen.dart`
- `widgets/requests/*` (region widgets, decline sheet, state views, strict helpers)
- `screens/match_verification_screen.dart`, `start_match_screen.dart`, `booking_session_screen.dart`
- `widgets/verify/*` (Captain A/B OTP, dynamic extension timer, roster/session cards)
- `packages/referee_data`: `RefereeVerifyEndpoints`, captain/session readiness fields, `verifyMatchCaptain`, `startExtendedSession`

## Wave 3 files

- Booking History/Detail: `booking_history_screen.dart`, `booking_detail_screen.dart`, `widgets/booking_history/*`
- Profile/Wallet/Pricing: `profile_screen.dart`, `my_achievements_screen.dart`, `my_sports_screen.dart`, `widgets/profile/*`, wallet screens, `my_pricing_screen.dart`
- Toss/Scoring/Result: `conduct_toss_wizard.dart`, `live_scoring_screen.dart`, `match_result_screen.dart`, `match_summary_screen.dart`, `full_scorecard_screen.dart`, `referee_match_history_screen.dart`, `scoring_redesign_widgets.dart`, `scorecard_redesign_widgets.dart`
- Account: bank screens/widgets, `manage_availability_screen.dart`, notification screens/shared
- Router routes added: `/booking-history`, `/booking-detail`, `/my-achievements`, `/my-sports`
- API wiring: unchanged; existing datasource methods reused. Removed `static_wallet_transactions.dart` fake fallback.

## Verification

- `apps/referee_app`: `flutter analyze` → No issues found; `flutter test` → **381 passed**.
- `packages/referee_data`: `flutter analyze` → No issues found; `flutter test` → **46 passed**.
- New/refreshed goldens across all waves under `apps/referee_app/test/goldens/`.

## Booking API contract wired + tested

- `GET /bookings/requests` + detail + accept/reject, `GET /bookings?filter=...`, `GET /bookings/{id}`, `GET /bookings/{id}/session`, `POST /bookings/{id}/session/start/verify`, `POST /bookings/{id}/session/start-extension`.
- Invitation mapping keeps top-level `fee`, `currency`, `duration_minutes`, `match_id`, `scheduled_start_at`, `scheduled_end_at`, `is_extension`, `original_booking_id`, `extension_of_booking_id`, `expires_at`, `can_accept`, `can_reject` authoritative over nested `booking`.
- Typed getters: `canAccept`, `canReject`, `bookingGroup`/`bookingGroupId`, `originalBookingId`, `extensionOfBookingId`, `originalStartReviewReason`, `paymentStatus`, `earningStatus`, financial fields.
- `RefereeBookingSessionResponse` parses `original_start_review_reason`, `actual_earning_amount`, `earning_record_id`, `referee_wallet_credit_amount` plus extension/start-window fields.
- UI now honours `can_accept`/`can_reject` strictly (`true` required; null/false hides action) on Bookings list, Home request card and Request Details; `original_start_review_reason` shown neutrally on Booking Detail/Session; strict sport/code extraction.
- Live smoke (14 Dec 2026): `/bookings/requests`, `/bookings?filter=all`, `/bookings?filter=cancelled` return `200` Laravel paginator `data.data`; `/bookings/999999` and `/z/session/start-extension` return `404`.
- Tests: `referee_data` **55 passed** (new `referee_booking_api_contract_test.dart` + datasource tests); `referee_app` **384 passed**.

## Remaining cleanup

1. Remove legacy `referee_home_screen.dart` / old home tests and dead mock extension copy (`kExtensionMockEnabled`) after final screen migration.
2. Backend-dependent gaps (no fake data): achievements API, sports role/count fields, notification preferences API, earnings `simulated` filter 422, ad banner source, full account number reveal policy.
3. Optional RTL / text-scale / tablet golden coverage.
