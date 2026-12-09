# Frontend Implementation Guide

Generated: 2026-12-09T12:05:52.157Z
Screens: 16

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

54 asset files are reused across screens and live in shared/assets/.

| File | Kind | Screens | Placements |
| --- | --- | --- | --- |
| shared/assets/png/Vector-310f004d.png | svg | 16 | 16 |
| shared/assets/images/Frame-2-30d5309d.jpg | raster | 15 | 22 |
| shared/assets/png/Frame-2-7f61b1fb.png | raster | 3 | 10 |
| shared/assets/svg/Ellipse-3-59ee755e.svg | svg | 3 | 46 |
| shared/assets/png/Ellipse-3-a41ca622.png | svg | 3 | 46 |
| shared/assets/svg/Vector-d9fc9d9e.svg | svg | 8 | 8 |
| shared/assets/png/Vector-acfb9505.png | svg | 8 | 8 |
| shared/assets/svg/Vector-0246fb6f.svg | svg | 8 | 8 |
| shared/assets/png/Vector-949c372e.png | svg | 8 | 8 |
| shared/assets/composed/tick-circle-6649049c.svg | composed-svg | 8 | 8 |
| shared/assets/png/tick-circle-eda3ceb5.png | composed-svg | 8 | 16 |
| shared/assets/composed/vuesax-linear-tick-circle-b102f8b3.svg | composed-svg | 8 | 8 |
| shared/assets/svg/Ellipse-2-72ed81c0.svg | svg | 3 | 40 |
| shared/assets/png/Ellipse-2-37e57677.png | svg | 3 | 40 |
| shared/assets/png/Vector-6e9a109d.png | svg | 4 | 4 |
| shared/assets/png/Vector-584b5d99.png | svg | 4 | 4 |
| shared/assets/png/clock-459eef27.png | composed-svg | 2 | 6 |
| shared/assets/png/Vector-eccc7f42.png | svg | 3 | 3 |
| shared/assets/png/Vector-4ff16897.png | svg | 3 | 6 |
| shared/assets/png/Ellipse-47-261298d7.png | svg | 3 | 6 |
| shared/assets/png/Frame-2-5bcb21c3.png | raster | 12 | 12 |
| shared/assets/svg/Ellipse-2-5ef44905.svg | svg | 10 | 10 |
| shared/assets/png/Ellipse-2-a65914f9.png | svg | 10 | 10 |
| shared/assets/svg/Vector-319b6980.svg | svg | 8 | 8 |
| shared/assets/png/Vector-f3801b2c.png | svg | 8 | 8 |
| shared/assets/png/Vector-d37d5b36.png | svg | 8 | 8 |
| shared/assets/png/Line-8-1a6fd33c.png | svg | 11 | 14 |
| shared/assets/png/Vector-5b1c4b31.png | svg | 7 | 7 |
| shared/assets/png/Vector-3be2a6aa.png | svg | 7 | 7 |
| shared/assets/png/Vector-0864d5d4.png | svg | 7 | 7 |
| shared/assets/png/timer-fc0bf9d7.png | composed-svg | 7 | 14 |
| shared/assets/png/clock-87914ad7.png | composed-svg | 2 | 6 |
| shared/assets/svg/Vector-b70fbf7e.svg | svg | 2 | 2 |
| shared/assets/png/Vector-5826e121.png | svg | 2 | 2 |
| shared/assets/svg/Stroke-3-d4812259.svg | svg | 2 | 2 |
| shared/assets/png/Stroke-3-5ac7d179.png | svg | 2 | 2 |
| shared/assets/composed/clock-91545be8.svg | composed-svg | 2 | 2 |
| shared/assets/png/clock-dc1881b6.png | composed-svg | 2 | 6 |
| shared/assets/composed/vuesax-linear-clock-6fe4a371.svg | composed-svg | 2 | 2 |
| shared/assets/composed/clock-27882db6.svg | composed-svg | 2 | 2 |
| ... | ... | ... | 14 more |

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

01. Referees
   - JSON: screens/01_Referees/Referees.json
   - Preview: screens/01_Referees/Referees@2x.png
   - Assets: 28

02. Booking Details - Upcoming
   - JSON: screens/02_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/02_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 15

03. Booking Details - Upcoming
   - JSON: screens/03_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/03_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 15

04. Booking Details - Upcoming
   - JSON: screens/04_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/04_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 15

05. Booking Details - Ongoing
   - JSON: screens/05_Booking-Details-Ongoing/Booking-Details-Ongoing.json
   - Preview: screens/05_Booking-Details-Ongoing/Booking-Details-Ongoing@2x.png
   - Assets: 17

06. Booking Details - Completed
   - JSON: screens/06_Booking-Details-Completed/Booking-Details-Completed.json
   - Preview: screens/06_Booking-Details-Completed/Booking-Details-Completed@2x.png
   - Assets: 14

07. Referees
   - JSON: screens/07_Referees/Referees.json
   - Preview: screens/07_Referees/Referees@2x.png
   - Assets: 21

08. Booking Details - Ongoing
   - JSON: screens/08_Booking-Details-Ongoing/Booking-Details-Ongoing.json
   - Preview: screens/08_Booking-Details-Ongoing/Booking-Details-Ongoing@2x.png
   - Assets: 17

09. Booking Details - Completed
   - JSON: screens/09_Booking-Details-Completed/Booking-Details-Completed.json
   - Preview: screens/09_Booking-Details-Completed/Booking-Details-Completed@2x.png
   - Assets: 14

10. Booking Details - Upcoming
   - JSON: screens/10_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/10_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 20

11. Booking Details - Upcoming
   - JSON: screens/11_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/11_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 12

12. Payment
   - JSON: screens/12_Payment/Payment.json
   - Preview: screens/12_Payment/Payment@2x.png
   - Assets: 33

13. Cricket Match
   - JSON: screens/13_Cricket-Match/Cricket-Match.json
   - Preview: screens/13_Cricket-Match/Cricket-Match@2x.png
   - Assets: 26

14. Booking Details - Upcoming
   - JSON: screens/14_Booking-Details-Upcoming/Booking-Details-Upcoming.json
   - Preview: screens/14_Booking-Details-Upcoming/Booking-Details-Upcoming@2x.png
   - Assets: 20

15. Referees
   - JSON: screens/15_Referees/Referees.json
   - Preview: screens/15_Referees/Referees@2x.png
   - Assets: 20

16. Booking Details - Ongoing
   - JSON: screens/16_Booking-Details-Ongoing/Booking-Details-Ongoing.json
   - Preview: screens/16_Booking-Details-Ongoing/Booking-Details-Ongoing@2x.png
   - Assets: 19
