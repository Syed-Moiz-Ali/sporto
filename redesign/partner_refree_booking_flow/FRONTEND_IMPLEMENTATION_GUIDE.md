# Frontend Implementation Guide

Generated: 2026-12-15T06:38:54.522Z
Screens: 57

This guide explains how to turn the exported JSON and assets into a working
frontend implementation. It is intentionally framework-neutral; the same
data works for React, Next.js, Vue, Nuxt, Angular, Svelte, Flutter, SwiftUI,
Jetpack Compose, React Native or plain HTML/CSS.

## 1. Package map

- `package-manifest.json` — every screen, totals and recommended read order.
- `central-ui/central-ui.json` — shared tokens, components and screen compositions.
- `fonts.json` — families, styles, fallbacks and missing-font warnings.
- `coverage.json` — items that may need manual verification.
- `node-index.json` — node id to screen/path map.
- `screen-variants.json` — logical screens with state/tab variants grouped together.
- `tokens/` — design tokens as JSON, CSS variables and Tailwind theme.
- `component-index.json` — component usage grouped by screen and source.
- `screen-groups.json` — inferred breakpoints and screen groups.
- `verify/` — Playwright visual verification harness and expected previews.
- `code/` — optional starter code for React, Flutter or HTML/CSS.
- `AI_AGENT_PROMPT.md` + `ai/` — agent handoff instructions per screen.
- `screens/<screen>/<screen>.json` — layout tree, styles, assets and variables.
- `screens/<screen>/<screen>@2x.png` — visual reference for that screen.
- `screens/<screen>/assets/` — screen-local assets + asset catalog.
- `shared/assets/` — identical assets reused by 2+ screens.
- `shared/assets/manifest.json` — shared asset usage references.
- `FRONTEND_IMPLEMENTATION_GUIDE.md` — this document.

## 2. Recommended build order

1. Read `package-manifest.json` and note screen order and totals.
2. Open one screen JSON and read `developerSummary` first.
3. Read `assetIndex` and `sharedAssets` before touching `nodes`.
4. Study the screen preview PNG to understand visual intent.
5. Map `nodes` into components, starting from the outermost frame.
6. Build shared primitives (buttons, inputs, cards) after two screens.
7. Repeat per screen, promoting repeated patterns into shared components.
8. Compare the finished page against the preview at 100% zoom.

## 3. Screen JSON anatomy

- `source` — file, page, screen node id and node counts.
- `guidance` — coordinate system, layer order and asset strategy.
- `developerSummary` — colors, typography, spacing and warnings.
- `assetIndex` — assets grouped by node, role and composed graphics.
- `assetManifest` — asset files, dimensions, roles and format paths.
- `sharedAssets` — shared files plus exact screens/layers where used.
- `variableCollections` / `variables` — tokens and modes.
- `nodes` — serialized layer tree (root is the selected screen).

## 4. Node mapping

- `FRAME` / `GROUP` → layout containers or semantic sections.
- `TEXT` → text element with typography from `text`.
- `RECTANGLE` / `ELLIPSE` → boxes, avatars, dividers or backgrounds.
- `VECTOR` / `BOOLEAN_OPERATION` → inline SVG or exported asset.
- `INSTANCE` → reusable component; check `mainComponent` and overrides.
- `COMPONENT` / `COMPONENT_SET` → component or variant set.
- Do not mirror every Figma wrapper one-to-one. Remove purely structural
  groups when native layout primitives can express the same result.

## 5. Layout and responsiveness

- `x` / `y` are relative to the immediate parent; `absoluteBoundingBox` is page space.
- `layoutMode` (`VERTICAL` / `HORIZONTAL`) maps to flex or stack layouts.
- `primaryAxisAlignItems` → justify-content; `counterAxisAlignItems` → align-items.
- `itemSpacing`, `padding*` and `counterAxisSpacing` map to gap and padding.
- `layoutSizingHorizontal` / `layoutSizingVertical`:
  - `FIXED` → fixed width/height.
  - `HUG` → width/height fit content.
  - `FILL` → flex: 1 / expand.
- `constraints` explain how children pin when a parent resizes.
- `minWidth`, `maxWidth`, `minHeight`, `maxHeight` should not be dropped.
- `clipsContent` maps to overflow hidden.

## 6. Visual styles

- `fills` / `strokes` include Figma paint data and a `hex` helper for SOLID paints.
- `opacity` and `blendMode` apply to the whole layer.
- `effects` contain shadows, blurs and inner shadows.
- `cornerRadius` or per-corner radii map to border-radius.
- `strokeWeight`, `strokeAlign`, `strokeCap`, `strokeJoin` and `dashPattern`
  describe borders. `strokeAlign: INSIDE` is the default web border box.
- `layoutGrids` and `gridStyleId` are optional hints; check `includeCSS` output
  only when it is enabled.

## 7. Typography

- `text.characters` is the exact copy.
- `fontName`, `fontSize`, `fontWeight`, `lineHeight`, `letterSpacing` drive styles.
- `textAlignHorizontal` / `textAlignVertical` map to text-align and alignment.
- `textAutoResize` tells you whether the text box grows or stays fixed.
- If `styledSegments` exists, apply per-range styles instead of one style.

## 8. Assets

- `vectorAsset` → exact SVG for a vector layer.
- `composedVectorAsset` → merged decorative vector group.
- `imageAssets` → one entry per image fill; check `fillIndex`, `scaleMode`,
  `imageTransform`, `filters` and `rotation`.
- Asset paths inside screen JSON are relative to that screen folder.
- Shared entries also include `relativeFromScreen` (`../../shared/...`).
- Prefer composed SVGs for illustrations and individual SVGs for reusable icons.

## 9. Shared asset library

177 asset files are reused across screens and live in shared/assets/.

| File | Kind | Screens | Placements |
| --- | --- | --- | --- |
| shared/assets/svg/Vector-4a167061.svg | svg | 21 | 29 |
| shared/assets/png/Vector-d7b245fe.png | svg | 21 | 29 |
| shared/assets/png/Vector-eccc7f42.png | svg | 7 | 7 |
| shared/assets/svg/Ellipse-1-5ef44905.svg | svg | 18 | 38 |
| shared/assets/png/Ellipse-1-a65914f9.png | svg | 18 | 38 |
| shared/assets/svg/Ellipse-1-59ee755e.svg | svg | 9 | 116 |
| shared/assets/png/Ellipse-1-a41ca622.png | svg | 9 | 116 |
| shared/assets/svg/Line-7-fa87dd12.svg | svg | 2 | 17 |
| shared/assets/png/Line-7-78700982.png | svg | 2 | 17 |
| shared/assets/png/Vector-310f004d.png | svg | 45 | 45 |
| shared/assets/images/Frame-2-30d5309d.jpg | raster | 25 | 36 |
| shared/assets/png/Frame-2-7f61b1fb.png | raster | 13 | 24 |
| shared/assets/svg/Ellipse-2-72ed81c0.svg | svg | 5 | 64 |
| shared/assets/png/Ellipse-2-37e57677.png | svg | 5 | 64 |
| shared/assets/png/Vector-6e9a109d.png | svg | 5 | 5 |
| shared/assets/png/Vector-584b5d99.png | svg | 5 | 5 |
| shared/assets/png/clock-459eef27.png | composed-svg | 3 | 9 |
| shared/assets/png/Vector-c21a71b5.png | svg | 2 | 3 |
| shared/assets/png/Ellipse-47-261298d7.png | svg | 5 | 10 |
| shared/assets/svg/Subtract-be7d03b4.svg | svg | 2 | 8 |
| shared/assets/png/Subtract-f513d98d.png | svg | 2 | 8 |
| shared/assets/svg/Fill-1-e0ac05fc.svg | svg | 2 | 8 |
| shared/assets/png/Fill-1-701e5df9.png | svg | 2 | 8 |
| shared/assets/svg/Union-54c2ef8e.svg | svg | 2 | 8 |
| shared/assets/png/Union-b825d7d2.png | svg | 2 | 8 |
| shared/assets/png/11-3829aad0.png | composed-svg | 2 | 24 |
| shared/assets/png/Frame-1171275310-5f9653cc.png | composed-svg | 2 | 4 |
| shared/assets/png/Vector-8ed5fc71.png | svg | 9 | 9 |
| shared/assets/png/Vector-6558c3ea.png | svg | 9 | 18 |
| shared/assets/png/Vector-c0f5ab6f.png | svg | 9 | 18 |
| shared/assets/svg/Vector-fe5b06a4.svg | svg | 9 | 9 |
| shared/assets/png/Vector-2df006b4.png | svg | 9 | 9 |
| shared/assets/png/gps-ae859cab.png | composed-svg | 3 | 3 |
| shared/assets/png/gps-ce25beff.png | composed-svg | 3 | 3 |
| shared/assets/png/Vector-8053b726.png | svg | 9 | 9 |
| shared/assets/svg/Vector-0a58b312.svg | svg | 6 | 6 |
| shared/assets/png/Vector-2c452fda.png | svg | 6 | 6 |
| shared/assets/svg/Vector-f152a9ad.svg | svg | 2 | 2 |
| shared/assets/png/Vector-0c2b540c.png | svg | 2 | 2 |
| shared/assets/composed/flash-dc8caaf8.svg | composed-svg | 2 | 2 |
| ... | ... | ... | 137 more |

Use `shared/assets/manifest.json` for the exact layer path of every placement.

## 10. Variables and tokens

- `variableCollections` and `variables` contain resolved Figma variables and modes.
- `boundVariables` on a node tells you which token drives a property.
- Create a token layer in the target project (CSS variables, Tailwind theme,
  SwiftUI Environment, Compose MaterialTheme, etc.) and map tokens once.

## 11. Components and variants

- `INSTANCE.mainComponent` points back to the component name and key.
- `componentProperties` and `variantProperties` describe configurable props.
- `overrides` shows instance-level changes that must become props or slots.

## 12. Interactions

- `reactions` and overlay properties describe prototype links.
- Convert them into routing, navigation or modal state in the target app.

## 13. Framework notes

- React / Next.js: one component per repeated frame pattern, CSS modules or
  Tailwind, an `assets/` folder for shared files.
- Vue / Nuxt: define props from component properties and slots for children.
- Flutter: Widget tree from frames, `Row`/`Column` from auto layout, `Image.asset`.
- SwiftUI: VStack/HStack/ZStack, `Image(uiImage:)` or symbols for icons.
- HTML/CSS: flexbox or grid for layout; SVG inline for icons when possible.

## 14. Quality checklist

- [ ] Every screen matches its preview at 1× and 2× zoom.
- [ ] Text styles use the project's typography scale.
- [ ] Colors come from tokens, not ad-hoc hex values.
- [ ] Shared assets are imported once, not duplicated per screen.
- [ ] Auto layout behavior survives content changes.
- [ ] Fixed/hug/fill sizing matches the JSON.
- [ ] Interactive elements have hover, focus and disabled states added.
- [ ] Hidden-layer decisions match the export option.
- [ ] No raw Figma node names leak into user-facing copy.

## 15. Exported screens

01. New Referee Booking
   - JSON: screens/01_New-Referee-Booking/New-Referee-Booking.json
   - Preview: screens/01_New-Referee-Booking/New-Referee-Booking@2x.png
   - Assets: 0

02. Line 19
   - JSON: screens/02_Line-19/Line-19.json
   - Preview: screens/02_Line-19/Line-19@2x.png
   - Assets: 1

03. Home
   - JSON: screens/03_Home/Home.json
   - Preview: screens/03_Home/Home@2x.png
   - Assets: 99

04. Referees
   - JSON: screens/04_Referees/Referees.json
   - Preview: screens/04_Referees/Referees@2x.png
   - Assets: 29

05. Referees
   - JSON: screens/05_Referees/Referees.json
   - Preview: screens/05_Referees/Referees@2x.png
   - Assets: 16

06. Referees
   - JSON: screens/06_Referees/Referees.json
   - Preview: screens/06_Referees/Referees@2x.png
   - Assets: 11

07. Referees
   - JSON: screens/07_Referees/Referees.json
   - Preview: screens/07_Referees/Referees@2x.png
   - Assets: 12

08. Referees
   - JSON: screens/08_Referees/Referees.json
   - Preview: screens/08_Referees/Referees@2x.png
   - Assets: 12

09. Referees
   - JSON: screens/09_Referees/Referees.json
   - Preview: screens/09_Referees/Referees@2x.png
   - Assets: 18

10. Your Sponsorship
   - JSON: screens/10_Your-Sponsorship/Your-Sponsorship.json
   - Preview: screens/10_Your-Sponsorship/Your-Sponsorship@2x.png
   - Assets: 3

11. Confirm Booking
   - JSON: screens/11_Confirm-Booking/Confirm-Booking.json
   - Preview: screens/11_Confirm-Booking/Confirm-Booking@2x.png
   - Assets: 7

12. Payment
   - JSON: screens/12_Payment/Payment.json
   - Preview: screens/12_Payment/Payment@2x.png
   - Assets: 27

13. Cricket Match
   - JSON: screens/13_Cricket-Match/Cricket-Match.json
   - Preview: screens/13_Cricket-Match/Cricket-Match@2x.png
   - Assets: 30

14. Referees Bookings
   - JSON: screens/14_Referees-Bookings/Referees-Bookings.json
   - Preview: screens/14_Referees-Bookings/Referees-Bookings@2x.png
   - Assets: 0

15. Quick Booking
   - JSON: screens/15_Quick-Booking/Quick-Booking.json
   - Preview: screens/15_Quick-Booking/Quick-Booking@2x.png
   - Assets: 0

16. Referees
   - JSON: screens/16_Referees/Referees.json
   - Preview: screens/16_Referees/Referees@2x.png
   - Assets: 16

17. Referees
   - JSON: screens/17_Referees/Referees.json
   - Preview: screens/17_Referees/Referees@2x.png
   - Assets: 11

18. Referees
   - JSON: screens/18_Referees/Referees.json
   - Preview: screens/18_Referees/Referees@2x.png
   - Assets: 12

19. Referees
   - JSON: screens/19_Referees/Referees.json
   - Preview: screens/19_Referees/Referees@2x.png
   - Assets: 12

20. Referees
   - JSON: screens/20_Referees/Referees.json
   - Preview: screens/20_Referees/Referees@2x.png
   - Assets: 18

21. Your Sponsorship
   - JSON: screens/21_Your-Sponsorship/Your-Sponsorship.json
   - Preview: screens/21_Your-Sponsorship/Your-Sponsorship@2x.png
   - Assets: 3

22. Your Sponsorship
   - JSON: screens/22_Your-Sponsorship/Your-Sponsorship.json
   - Preview: screens/22_Your-Sponsorship/Your-Sponsorship@2x.png
   - Assets: 16

23. Confirm Booking
   - JSON: screens/23_Confirm-Booking/Confirm-Booking.json
   - Preview: screens/23_Confirm-Booking/Confirm-Booking@2x.png
   - Assets: 24

24. Confirm Booking
   - JSON: screens/24_Confirm-Booking/Confirm-Booking.json
   - Preview: screens/24_Confirm-Booking/Confirm-Booking@2x.png
   - Assets: 6

25. Payment
   - JSON: screens/25_Payment/Payment.json
   - Preview: screens/25_Payment/Payment@2x.png
   - Assets: 27

26. Cricket Match
   - JSON: screens/26_Cricket-Match/Cricket-Match.json
   - Preview: screens/26_Cricket-Match/Cricket-Match@2x.png
   - Assets: 30

27. Choose Your Referee Booking
   - JSON: screens/27_Choose-Your-Referee-Booking/Choose-Your-Referee-Booking.json
   - Preview: screens/27_Choose-Your-Referee-Booking/Choose-Your-Referee-Booking@2x.png
   - Assets: 0

28. Referees
   - JSON: screens/28_Referees/Referees.json
   - Preview: screens/28_Referees/Referees@2x.png
   - Assets: 11

29. Referees
   - JSON: screens/29_Referees/Referees.json
   - Preview: screens/29_Referees/Referees@2x.png
   - Assets: 12

30. Referees
   - JSON: screens/30_Referees/Referees.json
   - Preview: screens/30_Referees/Referees@2x.png
   - Assets: 12

31. Your Sponsorship
   - JSON: screens/31_Your-Sponsorship/Your-Sponsorship.json
   - Preview: screens/31_Your-Sponsorship/Your-Sponsorship@2x.png
   - Assets: 3

32. Confirm Booking
   - JSON: screens/32_Confirm-Booking/Confirm-Booking.json
   - Preview: screens/32_Confirm-Booking/Confirm-Booking@2x.png
   - Assets: 24

33. Confirm Booking
   - JSON: screens/33_Confirm-Booking/Confirm-Booking.json
   - Preview: screens/33_Confirm-Booking/Confirm-Booking@2x.png
   - Assets: 9

34. Payment
   - JSON: screens/34_Payment/Payment.json
   - Preview: screens/34_Payment/Payment@2x.png
   - Assets: 27

35. Cricket Match
   - JSON: screens/35_Cricket-Match/Cricket-Match.json
   - Preview: screens/35_Cricket-Match/Cricket-Match@2x.png
   - Assets: 30

36. Rebooking Referee
   - JSON: screens/36_Rebooking-Referee/Rebooking-Referee.json
   - Preview: screens/36_Rebooking-Referee/Rebooking-Referee@2x.png
   - Assets: 0

37. Group 1000007056
   - JSON: screens/37_Group-1000007056/Group-1000007056.json
   - Preview: screens/37_Group-1000007056/Group-1000007056@2x.png
   - Assets: 0

38. Referees
   - JSON: screens/38_Referees/Referees.json
   - Preview: screens/38_Referees/Referees@2x.png
   - Assets: 28

39. Booking Details - Upcoming
   - JSON: screens/39_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/39_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 15

40. Booking Details - Upcoming
   - JSON: screens/40_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/40_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 15

41. Booking Details - Upcoming
   - JSON: screens/41_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/41_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 15

42. Booking Details - Ongoing
   - JSON: screens/42_Booking-Details-Ongoing/Booking-Details-Ongoing.json
   - Preview: screens/42_Booking-Details-Ongoing/Booking-Details-Ongoing@2x.png
   - Assets: 17

43. Booking Details - Completed
   - JSON: screens/43_Booking-Details-Completed/Booking-Details-Completed.json
   - Preview: screens/43_Booking-Details-Completed/Booking-Details-Completed@2x.png
   - Assets: 14

44. Group 1000007054
   - JSON: screens/44_Group-1000007054/Group-1000007054.json
   - Preview: screens/44_Group-1000007054/Group-1000007054@2x.png
   - Assets: 0

45. Referees
   - JSON: screens/45_Referees/Referees.json
   - Preview: screens/45_Referees/Referees@2x.png
   - Assets: 21

46. Booking Details - Ongoing
   - JSON: screens/46_Booking-Details-Ongoing/Booking-Details-Ongoing.json
   - Preview: screens/46_Booking-Details-Ongoing/Booking-Details-Ongoing@2x.png
   - Assets: 17

47. Booking Details - Completed
   - JSON: screens/47_Booking-Details-Completed/Booking-Details-Completed.json
   - Preview: screens/47_Booking-Details-Completed/Booking-Details-Completed@2x.png
   - Assets: 14

48. Booking Details - Upcoming
   - JSON: screens/48_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/48_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 20

49. Ongoing
   - JSON: screens/49_Ongoing/Ongoing.json
   - Preview: screens/49_Ongoing/Ongoing@2x.png
   - Assets: 0

50. Booking Details - Upcoming
   - JSON: screens/50_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/50_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 12

51. Payment
   - JSON: screens/51_Payment/Payment.json
   - Preview: screens/51_Payment/Payment@2x.png
   - Assets: 33

52. Cricket Match
   - JSON: screens/52_Cricket-Match/Cricket-Match.json
   - Preview: screens/52_Cricket-Match/Cricket-Match@2x.png
   - Assets: 26

53. Booking Details - Upcoming
   - JSON: screens/53_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/53_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 20

54. Extend Booking
   - JSON: screens/54_Extend-Booking/Extend-Booking.json
   - Preview: screens/54_Extend-Booking/Extend-Booking@2x.png
   - Assets: 0

55. Referees
   - JSON: screens/55_Referees/Referees.json
   - Preview: screens/55_Referees/Referees@2x.png
   - Assets: 20

56. Booking Details - Ongoing
   - JSON: screens/56_Booking-Details-Ongoing/Booking-Details-Ongoing.json
   - Preview: screens/56_Booking-Details-Ongoing/Booking-Details-Ongoing@2x.png
   - Assets: 19

57. Group 1000007055
   - JSON: screens/57_Group-1000007055/Group-1000007055.json
   - Preview: screens/57_Group-1000007055/Group-1000007055@2x.png
   - Assets: 0
