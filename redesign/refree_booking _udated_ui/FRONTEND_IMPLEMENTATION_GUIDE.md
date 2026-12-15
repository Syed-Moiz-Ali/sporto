# Frontend Implementation Guide

Generated: 2026-12-14T17:46:16.428Z
Screens: 24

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

149 asset files are reused across screens and live in shared/assets/.

| File | Kind | Screens | Placements |
| --- | --- | --- | --- |
| shared/assets/svg/Vector-544f6f7c.svg | svg | 2 | 2 |
| shared/assets/png/Vector-a78550b3.png | svg | 2 | 2 |
| shared/assets/png/Vector-0a055130.png | svg | 2 | 2 |
| shared/assets/png/search-normal-8643bf38.png | composed-svg | 2 | 6 |
| shared/assets/svg/Line-11-2c290e55.svg | svg | 2 | 2 |
| shared/assets/png/Line-11-32b16f5d.png | svg | 2 | 2 |
| shared/assets/svg/Vector-4b2458a1.svg | svg | 2 | 2 |
| shared/assets/png/Vector-dfa28a42.png | svg | 2 | 2 |
| shared/assets/png/Vector-576b0162.png | svg | 2 | 2 |
| shared/assets/png/Group-6618858f.png | composed-svg | 2 | 2 |
| shared/assets/png/ri-mic-2-line-75e23427.png | composed-svg | 2 | 2 |
| shared/assets/png/mic-87d5c4e0.png | composed-svg | 2 | 2 |
| shared/assets/png/Line-2-b2e87adf.png | svg | 2 | 2 |
| shared/assets/png/Ellipse-46-b5cb58e9.png | svg | 2 | 2 |
| shared/assets/svg/Ellipse-1-72ed81c0.svg | svg | 24 | 56 |
| shared/assets/png/Ellipse-1-37e57677.png | svg | 24 | 56 |
| shared/assets/svg/Ellipse-1-95f9936b.svg | svg | 2 | 2 |
| shared/assets/png/Ellipse-1-554f06b0.png | svg | 2 | 2 |
| shared/assets/png/Ellipse-1-64680581.png | svg | 9 | 12 |
| shared/assets/png/Line-9-1a6fd33c.png | svg | 7 | 17 |
| shared/assets/svg/Vector-a502e719.svg | svg | 6 | 18 |
| shared/assets/png/Vector-6c6c3677.png | svg | 6 | 18 |
| shared/assets/svg/Icon-2600bc95.svg | svg | 18 | 30 |
| shared/assets/png/Icon-b175e905.png | svg | 18 | 30 |
| shared/assets/png/Vector-c32924f0.png | svg | 18 | 22 |
| shared/assets/svg/Vector-4014d28b.svg | svg | 5 | 5 |
| shared/assets/png/Vector-e13044d5.png | svg | 5 | 5 |
| shared/assets/svg/Vector-bc2b0b5b.svg | svg | 5 | 5 |
| shared/assets/png/Vector-d7ce6b4b.png | svg | 5 | 5 |
| shared/assets/composed/Group-1000006146-755b8189.svg | composed-svg | 2 | 2 |
| shared/assets/png/Group-1000006146-40e7ae1d.png | composed-svg | 5 | 5 |
| shared/assets/composed/Home-38dc0671.svg | composed-svg | 2 | 2 |
| shared/assets/png/Home-c1aced4d.png | composed-svg | 5 | 5 |
| shared/assets/svg/Rectangle-3-Stroke-320a92ec.svg | svg | 5 | 5 |
| shared/assets/png/Rectangle-3-Stroke-544e7b52.png | svg | 5 | 5 |
| shared/assets/svg/Line-Stroke-235c4003.svg | svg | 5 | 20 |
| shared/assets/png/Line-Stroke-623f9dbd.png | svg | 5 | 20 |
| shared/assets/svg/Subtract-e7385fe6.svg | svg | 5 | 5 |
| shared/assets/png/Subtract-a801e014.png | svg | 5 | 5 |
| shared/assets/composed/Calendar-6f533ac5.svg | composed-svg | 2 | 2 |
| ... | ... | ... | 109 more |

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

01. Home - Schedule
   - JSON: screens/01_Home-Schedule/Home-Schedule.json
   - Preview: screens/01_Home-Schedule/Home-Schedule@2x.png
   - Assets: 65

02. Incoming Requests
   - JSON: screens/02_Incoming-Requests/Incoming-Requests.json
   - Preview: screens/02_Incoming-Requests/Incoming-Requests@2x.png
   - Assets: 15

03. Incoming Requests Details
   - JSON: screens/03_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/03_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

04. Incoming Requests Details
   - JSON: screens/04_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/04_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 25

05. BOOKING CONFIRMED
   - JSON: screens/05_BOOKING-CONFIRMED/BOOKING-CONFIRMED.json
   - Preview: screens/05_BOOKING-CONFIRMED/BOOKING-CONFIRMED@2x.png
   - Assets: 29

06. Incoming Requests Details
   - JSON: screens/06_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/06_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 25

07. Incoming Requests Details
   - JSON: screens/07_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/07_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

08. Incoming Requests Details
   - JSON: screens/08_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/08_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 35

09. Incoming Requests Details
   - JSON: screens/09_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/09_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 5

10. Home - Schedule
   - JSON: screens/10_Home-Schedule/Home-Schedule.json
   - Preview: screens/10_Home-Schedule/Home-Schedule@2x.png
   - Assets: 67

11. Incoming Requests Details
   - JSON: screens/11_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/11_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

12. Incoming Requests Details
   - JSON: screens/12_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/12_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

13. Verify Teams - Start Match
   - JSON: screens/13_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/13_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 8

14. Incoming Requests Details
   - JSON: screens/14_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/14_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

15. Incoming Requests Details
   - JSON: screens/15_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/15_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 8

16. Verify Teams - Start Match
   - JSON: screens/16_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/16_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 8

17. Home - Schedule
   - JSON: screens/17_Home-Schedule/Home-Schedule.json
   - Preview: screens/17_Home-Schedule/Home-Schedule@2x.png
   - Assets: 46

18. Verify Teams - Start Match
   - JSON: screens/18_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/18_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

19. Home - Schedule
   - JSON: screens/19_Home-Schedule/Home-Schedule.json
   - Preview: screens/19_Home-Schedule/Home-Schedule@2x.png
   - Assets: 50

20. Incoming Requests Details
   - JSON: screens/20_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/20_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 7

21. Verify Teams - Start Match
   - JSON: screens/21_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/21_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

22. Verify Teams - Start Match
   - JSON: screens/22_Verify-Teams-Start-Match/Verify-Teams-Start-Match.json
   - Preview: screens/22_Verify-Teams-Start-Match/Verify-Teams-Start-Match@2x.png
   - Assets: 7

23. Home - Schedule
   - JSON: screens/23_Home-Schedule/Home-Schedule.json
   - Preview: screens/23_Home-Schedule/Home-Schedule@2x.png
   - Assets: 44

24. Incoming Requests Details
   - JSON: screens/24_Incoming-Requests-Details/Incoming-Requests-Details.json
   - Preview: screens/24_Incoming-Requests-Details/Incoming-Requests-Details@2x.png
   - Assets: 6
