# Frontend Implementation Guide

Generated: 2026-12-14T18:02:10.557Z
Screens: 134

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

322 asset files are reused across screens and live in shared/assets/.

| File | Kind | Screens | Placements |
| --- | --- | --- | --- |
| shared/assets/png/screen-c01c1aef.png | svg | 4 | 4 |
| shared/assets/png/Vector-7abcb140.png | svg | 7 | 7 |
| shared/assets/svg/Path-1cb5a565.svg | svg | 7 | 7 |
| shared/assets/png/Path-f05d5a90.png | svg | 7 | 7 |
| shared/assets/svg/Path-2f612e01.svg | svg | 7 | 7 |
| shared/assets/png/Path-f74de5e1.png | svg | 7 | 7 |
| shared/assets/composed/Group-b8cea05f.svg | composed-svg | 7 | 7 |
| shared/assets/png/Group-099b2527.png | composed-svg | 7 | 7 |
| shared/assets/composed/bell-8b712e8a.svg | composed-svg | 7 | 7 |
| shared/assets/png/bell-691a85a2.png | composed-svg | 7 | 7 |
| shared/assets/svg/Vector-544f6f7c.svg | svg | 11 | 11 |
| shared/assets/png/Vector-a78550b3.png | svg | 11 | 11 |
| shared/assets/png/Vector-0a055130.png | svg | 11 | 11 |
| shared/assets/svg/Line-11-2c290e55.svg | svg | 11 | 11 |
| shared/assets/png/Line-11-32b16f5d.png | svg | 11 | 11 |
| shared/assets/svg/Vector-4b2458a1.svg | svg | 11 | 11 |
| shared/assets/png/Vector-dfa28a42.png | svg | 11 | 11 |
| shared/assets/png/Vector-576b0162.png | svg | 11 | 11 |
| shared/assets/png/Group-66182509.png | composed-svg | 6 | 6 |
| shared/assets/png/ri-mic-2-line-93658e38.png | composed-svg | 6 | 6 |
| shared/assets/png/mic-6e7c5820.png | composed-svg | 6 | 6 |
| shared/assets/png/Line-9-3298d7b0.png | svg | 4 | 4 |
| shared/assets/svg/Ellipse-1-72ed81c0.svg | svg | 60 | 118 |
| shared/assets/png/Ellipse-1-37e57677.png | svg | 60 | 118 |
| shared/assets/png/Vector-76b31ea8.png | svg | 4 | 4 |
| shared/assets/svg/Vector-ff6bbd90.svg | svg | 7 | 7 |
| shared/assets/png/Vector-47230ec2.png | svg | 7 | 7 |
| shared/assets/svg/Vector-c82a8904.svg | svg | 7 | 7 |
| shared/assets/png/Vector-b0d4ab6a.png | svg | 7 | 7 |
| shared/assets/composed/Group-1000006147-e6f1c68d.svg | composed-svg | 4 | 4 |
| shared/assets/png/Group-1000006147-53f778d7.png | composed-svg | 7 | 7 |
| shared/assets/composed/Home-c46e426f.svg | composed-svg | 4 | 4 |
| shared/assets/png/Home-684361de.png | composed-svg | 7 | 7 |
| shared/assets/svg/Ellipse-3-5944c7bb.svg | svg | 17 | 17 |
| shared/assets/png/Ellipse-3-8b45347f.png | svg | 17 | 17 |
| shared/assets/svg/Rectangle-2-eaab05c3.svg | svg | 13 | 31 |
| shared/assets/png/Rectangle-2-01a3692c.png | svg | 13 | 31 |
| shared/assets/svg/Line-342d0949.svg | svg | 13 | 31 |
| shared/assets/png/Line-8582a377.png | svg | 13 | 31 |
| shared/assets/svg/Line-a5184846.svg | svg | 13 | 124 |
| ... | ... | ... | 282 more |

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

01. Home
   - JSON: screens/01_Home/Home.json
   - Preview: screens/01_Home/Home@2x.png
   - Assets: 68

02. Home - Today's Match
   - JSON: screens/02_Home-Today-s-Match/Home-Today-s-Match.json
   - Preview: screens/02_Home-Today-s-Match/Home-Today-s-Match@2x.png
   - Assets: 85

03. Home - Today's Match
   - JSON: screens/03_Home-Today-s-Match/Home-Today-s-Match.json
   - Preview: screens/03_Home-Today-s-Match/Home-Today-s-Match@2x.png
   - Assets: 90

04. Home - Today's Match
   - JSON: screens/04_Home-Today-s-Match/Home-Today-s-Match.json
   - Preview: screens/04_Home-Today-s-Match/Home-Today-s-Match@2x.png
   - Assets: 88

05. Home
   - JSON: screens/05_Home/Home.json
   - Preview: screens/05_Home/Home@2x.png
   - Assets: 0

06. Home - Schedule
   - JSON: screens/06_Home-Schedule/Home-Schedule.json
   - Preview: screens/06_Home-Schedule/Home-Schedule@2x.png
   - Assets: 65

07. Incoming Requests
   - JSON: screens/07_Incoming-Requests/Incoming-Requests.json
   - Preview: screens/07_Incoming-Requests/Incoming-Requests@2x.png
   - Assets: 15

08. Incoming Requests Details
   - JSON: screens/08_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/08_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

09. Incoming Requests Details
   - JSON: screens/09_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/09_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 25

10. BOOKING CONFIRMED
   - JSON: screens/10_BOOKING-CONFIRMED/BOOKING-CONFIRMED.json
   - Preview: screens/10_BOOKING-CONFIRMED/BOOKING-CONFIRMED@2x.png
   - Assets: 29

11. Incoming Requests Details
   - JSON: screens/11_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/11_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 25

12. Incoming Requests Details
   - JSON: screens/12_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/12_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

13. Incoming Requests Details
   - JSON: screens/13_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/13_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 35

14. Incoming Requests Details
   - JSON: screens/14_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/14_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

15. Home - Schedule
   - JSON: screens/15_Home-Schedule/Home-Schedule.json
   - Preview: screens/15_Home-Schedule/Home-Schedule@2x.png
   - Assets: 67

16. Incoming Requests Details
   - JSON: screens/16_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/16_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

17. Incoming Requests Details
   - JSON: screens/17_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/17_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

18. Verify Teams - Start Match
   - JSON: screens/18_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/18_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 8

19. Incoming Requests Details
   - JSON: screens/19_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/19_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

20. Incoming Requests Details
   - JSON: screens/20_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/20_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

21. Verify Teams - Start Match
   - JSON: screens/21_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/21_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 8

22. Partner Extend Booking Updated on 04 Dec
   - JSON: screens/22_Partner-Extend-Booking-Updated-on-04-Dec/Partner-Extend-Booking-Updated-on-04-Dec.json
   - Preview: screens/22_Partner-Extend-Booking-Updated-on-04-Dec/Partner-Extend-Booking-Updated-on-04-Dec@2x.png
   - Assets: 0

23. User Extend Booking Updated on 04 Dec
   - JSON: screens/23_User-Extend-Booking-Updated-on-04-Dec/User-Extend-Booking-Updated-on-04-Dec.json
   - Preview: screens/23_User-Extend-Booking-Updated-on-04-Dec/User-Extend-Booking-Updated-on-04-Dec@2x.png
   - Assets: 0

24. Needs Attention Booking Requests
   - JSON: screens/24_Needs-Attention-Booking-Requests/Needs-Attention-Booking-Requests.json
   - Preview: screens/24_Needs-Attention-Booking-Requests/Needs-Attention-Booking-Requests@2x.png
   - Assets: 0

25. Bookings
   - JSON: screens/25_Bookings/Bookings.json
   - Preview: screens/25_Bookings/Bookings@2x.png
   - Assets: 0

26. ExtenD Booking Requests
   - JSON: screens/26_ExtenD-Booking-Requests/ExtenD-Booking-Requests.json
   - Preview: screens/26_ExtenD-Booking-Requests/ExtenD-Booking-Requests@2x.png
   - Assets: 0

27. Home - Schedule
   - JSON: screens/27_Home-Schedule/Home-Schedule.json
   - Preview: screens/27_Home-Schedule/Home-Schedule@2x.png
   - Assets: 46

28. Verify Teams - Start Match
   - JSON: screens/28_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/28_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

29. Home - Schedule
   - JSON: screens/29_Home-Schedule/Home-Schedule.json
   - Preview: screens/29_Home-Schedule/Home-Schedule@2x.png
   - Assets: 50

30. Incoming Requests Details
   - JSON: screens/30_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/30_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 7

31. Verify Teams - Start Match
   - JSON: screens/31_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/31_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

32. Verify Teams - Start Match
   - JSON: screens/32_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/32_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

33. Home - Schedule
   - JSON: screens/33_Home-Schedule/Home-Schedule.json
   - Preview: screens/33_Home-Schedule/Home-Schedule@2x.png
   - Assets: 44

34. Incoming Requests Details
   - JSON: screens/34_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/34_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 6

35. Cricket Match
   - JSON: screens/35_Cricket-Match/Cricket-Match.json
   - Preview: screens/35_Cricket-Match/Cricket-Match@2x.png
   - Assets: 50

36. Live Booking
   - JSON: screens/36_Live-Booking/Live-Booking.json
   - Preview: screens/36_Live-Booking/Live-Booking@2x.png
   - Assets: 0

37. Upcoming Booking
   - JSON: screens/37_Upcoming-Booking/Upcoming-Booking.json
   - Preview: screens/37_Upcoming-Booking/Upcoming-Booking@2x.png
   - Assets: 0

38. Completed Booking
   - JSON: screens/38_Completed-Booking/Completed-Booking.json
   - Preview: screens/38_Completed-Booking/Completed-Booking@2x.png
   - Assets: 0

39. Home - Schedule
   - JSON: screens/39_Home-Schedule/Home-Schedule.json
   - Preview: screens/39_Home-Schedule/Home-Schedule@2x.png
   - Assets: 52

40. Cricket Score Entry - Cricket Match
   - JSON: screens/40_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/40_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 8

41. Cricket Score Entry - Cricket Match
   - JSON: screens/41_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/41_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 7

42. Cricket Score Entry - Cricket Match
   - JSON: screens/42_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/42_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 8

43. Final Result - Cricket Match
   - JSON: screens/43_Final-Result-Cricket-Match/Final-Result-Cricket-Match.json
   - Preview: screens/43_Final-Result-Cricket-Match/Final-Result-Cricket-Match@2x.png
   - Assets: 12

44. Final Result - Cricket Match
   - JSON: screens/44_Final-Result-Cricket-Match/Final-Result-Cricket-Match.json
   - Preview: screens/44_Final-Result-Cricket-Match/Final-Result-Cricket-Match@2x.png
   - Assets: 17

45. Result Submitted
   - JSON: screens/45_Result-Submitted/Result-Submitted.json
   - Preview: screens/45_Result-Submitted/Result-Submitted@2x.png
   - Assets: 11

46. Scoring Live
   - JSON: screens/46_Scoring-Live/Scoring-Live.json
   - Preview: screens/46_Scoring-Live/Scoring-Live@2x.png
   - Assets: 0

47. Live Score
   - JSON: screens/47_Live-Score/Live-Score.json
   - Preview: screens/47_Live-Score/Live-Score@2x.png
   - Assets: 0

48. Home - Matches
   - JSON: screens/48_Home-Matches/Home-Matches.json
   - Preview: screens/48_Home-Matches/Home-Matches@2x.png
   - Assets: 60

49. Incoming Requests Details
   - JSON: screens/49_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/49_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

50. Verify Player - Start Match
   - JSON: screens/50_Verify-Player-Start-Match/Verify-Player-Start-Match.json
   - Preview: screens/50_Verify-Player-Start-Match/Verify-Player-Start-Match@2x.png
   - Assets: 5

51. Verify Teams - Start Match
   - JSON: screens/51_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/51_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

52. Match Verification - Start Match
   - JSON: screens/52_Match-Verification-Start-Match/Match-Verification-Start-Match.json
   - Preview: screens/52_Match-Verification-Start-Match/Match-Verification-Start-Match@2x.png
   - Assets: 9

53. Flip Coin - Conduct Toss
   - JSON: screens/53_Flip-Coin-Conduct-Toss/Flip-Coin-Conduct-Toss.json
   - Preview: screens/53_Flip-Coin-Conduct-Toss/Flip-Coin-Conduct-Toss@2x.png
   - Assets: 7

54. Conduct Toss
   - JSON: screens/54_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/54_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 7

55. Conduct Toss
   - JSON: screens/55_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/55_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 6

56. Conduct Toss
   - JSON: screens/56_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/56_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 6

57. Conduct Toss
   - JSON: screens/57_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/57_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 6

58. Conduct Toss
   - JSON: screens/58_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/58_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 7

59. Conduct Toss
   - JSON: screens/59_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/59_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 8

60. Conduct Toss
   - JSON: screens/60_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/60_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 5

61. Cricket Score Entry - Cricket Match
   - JSON: screens/61_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/61_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 7

62. Cricket Score Entry - Cricket Match
   - JSON: screens/62_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/62_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 8

63. Cricket Score Entry - Cricket Match
   - JSON: screens/63_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/63_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 7

64. Cricket Score Entry - Cricket Match
   - JSON: screens/64_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/64_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 8

65. Final Result - Cricket Match
   - JSON: screens/65_Final-Result-Cricket-Match/Final-Result-Cricket-Match.json
   - Preview: screens/65_Final-Result-Cricket-Match/Final-Result-Cricket-Match@2x.png
   - Assets: 12

66. Final Result - Cricket Match
   - JSON: screens/66_Final-Result-Cricket-Match/Final-Result-Cricket-Match.json
   - Preview: screens/66_Final-Result-Cricket-Match/Final-Result-Cricket-Match@2x.png
   - Assets: 17

67. Result Submitted
   - JSON: screens/67_Result-Submitted/Result-Submitted.json
   - Preview: screens/67_Result-Submitted/Result-Submitted@2x.png
   - Assets: 11

68. MATCH Upcoming & Completed
   - JSON: screens/68_MATCH-Upcoming-Completed/MATCH-Upcoming-Completed.json
   - Preview: screens/68_MATCH-Upcoming-Completed/MATCH-Upcoming-Completed@2x.png
   - Assets: 0

69. Cricket Score Entry
   - JSON: screens/69_Cricket-Score-Entry/Cricket-Score-Entry.json
   - Preview: screens/69_Cricket-Score-Entry/Cricket-Score-Entry@2x.png
   - Assets: 0

70. Upcoming START MATCH
   - JSON: screens/70_Upcoming-START-MATCH/Upcoming-START-MATCH.json
   - Preview: screens/70_Upcoming-START-MATCH/Upcoming-START-MATCH@2x.png
   - Assets: 0

71. Flip Coin
   - JSON: screens/71_Flip-Coin/Flip-Coin.json
   - Preview: screens/71_Flip-Coin/Flip-Coin@2x.png
   - Assets: 0

72. Enter Result - Conduct Toss
   - JSON: screens/72_Enter-Result-Conduct-Toss/Enter-Result-Conduct-Toss.json
   - Preview: screens/72_Enter-Result-Conduct-Toss/Enter-Result-Conduct-Toss@2x.png
   - Assets: 7

73. Conduct Toss
   - JSON: screens/73_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/73_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 6

74. Conduct Toss
   - JSON: screens/74_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/74_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 7

75. Conduct Toss
   - JSON: screens/75_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/75_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 8

76. Conduct Toss
   - JSON: screens/76_Conduct-Toss/Conduct-Toss.json
   - Preview: screens/76_Conduct-Toss/Conduct-Toss@2x.png
   - Assets: 5

77. Tied - Cricket Match
   - JSON: screens/77_Tied-Cricket-Match/Tied-Cricket-Match.json
   - Preview: screens/77_Tied-Cricket-Match/Tied-Cricket-Match@2x.png
   - Assets: 12

78. Cricket Score Entry - Cricket Match
   - JSON: screens/78_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/78_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 8

79. Cricket Score Entry - Cricket Match
   - JSON: screens/79_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/79_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 7

80. Cricket Score Entry - Cricket Match
   - JSON: screens/80_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match.json
   - Preview: screens/80_Cricket-Score-Entry-Cricket-Match/Cricket-Score-Entry-Cricket-Match@2x.png
   - Assets: 7

81. Final Result - Cricket Match
   - JSON: screens/81_Final-Result-Cricket-Match/Final-Result-Cricket-Match.json
   - Preview: screens/81_Final-Result-Cricket-Match/Final-Result-Cricket-Match@2x.png
   - Assets: 15

82. Final Result - Cricket Match
   - JSON: screens/82_Final-Result-Cricket-Match/Final-Result-Cricket-Match.json
   - Preview: screens/82_Final-Result-Cricket-Match/Final-Result-Cricket-Match@2x.png
   - Assets: 17

83. Result Submitted
   - JSON: screens/83_Result-Submitted/Result-Submitted.json
   - Preview: screens/83_Result-Submitted/Result-Submitted@2x.png
   - Assets: 11

84. Enter toss Result
   - JSON: screens/84_Enter-toss-Result/Enter-toss-Result.json
   - Preview: screens/84_Enter-toss-Result/Enter-toss-Result@2x.png
   - Assets: 0

85. Tied Cricket Match
   - JSON: screens/85_Tied-Cricket-Match/Tied-Cricket-Match.json
   - Preview: screens/85_Tied-Cricket-Match/Tied-Cricket-Match@2x.png
   - Assets: 0

86. Home - Matches
   - JSON: screens/86_Home-Matches/Home-Matches.json
   - Preview: screens/86_Home-Matches/Home-Matches@2x.png
   - Assets: 66

87. Cricket Match
   - JSON: screens/87_Cricket-Match/Cricket-Match.json
   - Preview: screens/87_Cricket-Match/Cricket-Match@2x.png
   - Assets: 19

88. Cricket Match
   - JSON: screens/88_Cricket-Match/Cricket-Match.json
   - Preview: screens/88_Cricket-Match/Cricket-Match@2x.png
   - Assets: 25

89. Cricket Match
   - JSON: screens/89_Cricket-Match/Cricket-Match.json
   - Preview: screens/89_Cricket-Match/Cricket-Match@2x.png
   - Assets: 24

90. Completed MATCH
   - JSON: screens/90_Completed-MATCH/Completed-MATCH.json
   - Preview: screens/90_Completed-MATCH/Completed-MATCH@2x.png
   - Assets: 0

91. Profile
   - JSON: screens/91_Profile/Profile.json
   - Preview: screens/91_Profile/Profile@2x.png
   - Assets: 113

92. Wallet
   - JSON: screens/92_Wallet/Wallet.json
   - Preview: screens/92_Wallet/Wallet@2x.png
   - Assets: 9

93. Wallet
   - JSON: screens/93_Wallet/Wallet.json
   - Preview: screens/93_Wallet/Wallet@2x.png
   - Assets: 7

94. Wallet & Transactions
   - JSON: screens/94_Wallet-Transactions/Wallet-Transactions.json
   - Preview: screens/94_Wallet-Transactions/Wallet-Transactions@2x.png
   - Assets: 0

95. Profile
   - JSON: screens/95_Profile/Profile.json
   - Preview: screens/95_Profile/Profile@2x.png
   - Assets: 0

96. My Tournaments
   - JSON: screens/96_My-Tournaments/My-Tournaments.json
   - Preview: screens/96_My-Tournaments/My-Tournaments@2x.png
   - Assets: 12

97. Transaction Details
   - JSON: screens/97_Transaction-Details/Transaction-Details.json
   - Preview: screens/97_Transaction-Details/Transaction-Details@2x.png
   - Assets: 17

98. My Achievements
   - JSON: screens/98_My-Achievements/My-Achievements.json
   - Preview: screens/98_My-Achievements/My-Achievements@2x.png
   - Assets: 1

99. My Achievements
   - JSON: screens/99_My-Achievements/My-Achievements.json
   - Preview: screens/99_My-Achievements/My-Achievements@2x.png
   - Assets: 0

100. Booking History
   - JSON: screens/100_Booking-History/Booking-History.json
   - Preview: screens/100_Booking-History/Booking-History@2x.png
   - Assets: 5

101. Booking History
   - JSON: screens/101_Booking-History/Booking-History.json
   - Preview: screens/101_Booking-History/Booking-History@2x.png
   - Assets: 7

102. Incoming Requests Details
   - JSON: screens/102_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/102_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 7

103. Booking History
   - JSON: screens/103_Booking-History/Booking-History.json
   - Preview: screens/103_Booking-History/Booking-History@2x.png
   - Assets: 3

104. Cricket Match
   - JSON: screens/104_Cricket-Match/Cricket-Match.json
   - Preview: screens/104_Cricket-Match/Cricket-Match@2x.png
   - Assets: 25

105. Cricket Match
   - JSON: screens/105_Cricket-Match/Cricket-Match.json
   - Preview: screens/105_Cricket-Match/Cricket-Match@2x.png
   - Assets: 24

106. Booking History
   - JSON: screens/106_Booking-History/Booking-History.json
   - Preview: screens/106_Booking-History/Booking-History@2x.png
   - Assets: 2

107. Incoming Requests Details
   - JSON: screens/107_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/107_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

108. Booking History
   - JSON: screens/108_Booking-History/Booking-History.json
   - Preview: screens/108_Booking-History/Booking-History@2x.png
   - Assets: 2

109. Incoming Requests Details
   - JSON: screens/109_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/109_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

110. Booking History
   - JSON: screens/110_Booking-History/Booking-History.json
   - Preview: screens/110_Booking-History/Booking-History@2x.png
   - Assets: 0

111. My Pricing
   - JSON: screens/111_My-Pricing/My-Pricing.json
   - Preview: screens/111_My-Pricing/My-Pricing@2x.png
   - Assets: 11

112. My Pricing
   - JSON: screens/112_My-Pricing/My-Pricing.json
   - Preview: screens/112_My-Pricing/My-Pricing@2x.png
   - Assets: 12

113. My Pricing
   - JSON: screens/113_My-Pricing/My-Pricing.json
   - Preview: screens/113_My-Pricing/My-Pricing@2x.png
   - Assets: 0

114. On-boarding Screen
   - JSON: screens/114_On-boarding-Screen/On-boarding-Screen.json
   - Preview: screens/114_On-boarding-Screen/On-boarding-Screen@2x.png
   - Assets: 9

115. Add Bank Account
   - JSON: screens/115_Add-Bank-Account/Add-Bank-Account.json
   - Preview: screens/115_Add-Bank-Account/Add-Bank-Account@2x.png
   - Assets: 1

116. Back Account
   - JSON: screens/116_Back-Account/Back-Account.json
   - Preview: screens/116_Back-Account/Back-Account@2x.png
   - Assets: 5

117. Bank Account Details
   - JSON: screens/117_Bank-Account-Details/Bank-Account-Details.json
   - Preview: screens/117_Bank-Account-Details/Bank-Account-Details@2x.png
   - Assets: 13

118. Back Account
   - JSON: screens/118_Back-Account/Back-Account.json
   - Preview: screens/118_Back-Account/Back-Account@2x.png
   - Assets: 0

119. Manage Availability
   - JSON: screens/119_Manage-Availability/Manage-Availability.json
   - Preview: screens/119_Manage-Availability/Manage-Availability@2x.png
   - Assets: 22

120. Manage Availability
   - JSON: screens/120_Manage-Availability/Manage-Availability.json
   - Preview: screens/120_Manage-Availability/Manage-Availability@2x.png
   - Assets: 13

121. Manage Availability
   - JSON: screens/121_Manage-Availability/Manage-Availability.json
   - Preview: screens/121_Manage-Availability/Manage-Availability@2x.png
   - Assets: 14

122. Manage Availability
   - JSON: screens/122_Manage-Availability/Manage-Availability.json
   - Preview: screens/122_Manage-Availability/Manage-Availability@2x.png
   - Assets: 0

123. Notification Settings
   - JSON: screens/123_Notification-Settings/Notification-Settings.json
   - Preview: screens/123_Notification-Settings/Notification-Settings@2x.png
   - Assets: 6

124. Match Notifications - Notification Settings
   - JSON: screens/124_Match-Notifications-Notification-Settings/Match-Notifications-Notification-Settings.json
   - Preview: screens/124_Match-Notifications-Notification-Settings/Match-Notifications-Notification-Settings@2x.png
   - Assets: 9

125. Tournament Updates - Notification Settings
   - JSON: screens/125_Tournament-Updates-Notification-Settings/Tournament-Updates-Notification-Settings.json
   - Preview: screens/125_Tournament-Updates-Notification-Settings/Tournament-Updates-Notification-Settings@2x.png
   - Assets: 7

126. Team & Requests - Notification Settings
   - JSON: screens/126_Team-Requests-Notification-Settings/Team-Requests-Notification-Settings.json
   - Preview: screens/126_Team-Requests-Notification-Settings/Team-Requests-Notification-Settings@2x.png
   - Assets: 7

127. Registration & Payments - Notification Settings
   - JSON: screens/127_Registration-Payments-Notification-Settings/Registration-Payments-Notification-Settings.json
   - Preview: screens/127_Registration-Payments-Notification-Settings/Registration-Payments-Notification-Settings@2x.png
   - Assets: 5

128. Others - Notification Settings
   - JSON: screens/128_Others-Notification-Settings/Others-Notification-Settings.json
   - Preview: screens/128_Others-Notification-Settings/Others-Notification-Settings@2x.png
   - Assets: 5

129. Notification Setting
   - JSON: screens/129_Notification-Setting/Notification-Setting.json
   - Preview: screens/129_Notification-Setting/Notification-Setting@2x.png
   - Assets: 0

130. Home
   - JSON: screens/130_Home/Home.json
   - Preview: screens/130_Home/Home@2x.png
   - Assets: 53

131. Home
   - JSON: screens/131_Home/Home.json
   - Preview: screens/131_Home/Home@2x.png
   - Assets: 56

132. Home
   - JSON: screens/132_Home/Home.json
   - Preview: screens/132_Home/Home@2x.png
   - Assets: 58

133. My Sports
   - JSON: screens/133_My-Sports/My-Sports.json
   - Preview: screens/133_My-Sports/My-Sports@2x.png
   - Assets: 29

134. My Sports
   - JSON: screens/134_My-Sports/My-Sports.json
   - Preview: screens/134_My-Sports/My-Sports@2x.png
   - Assets: 0
