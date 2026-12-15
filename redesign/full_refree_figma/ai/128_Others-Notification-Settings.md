# Others - Notification Settings

- Screen: 128
- Folder: screens/128_Others-Notification-Settings
- JSON: screens/128_Others-Notification-Settings/Others-Notification-Settings.json
- Preview: screens/128_Others-Notification-Settings/Others-Notification-Settings@2x.png
- Size: 390 × 844
- Layout root: NONE
- Logical screen: Others - Notification Settings - Default (default)

## Central components used

- Property 1=Off — high · Others - Notification Settings / Frame 1261154190 / Frame 1261154500 / SIGNATURE: MATCH TICKET / Toggle
- Property 1=Off — high · Others - Notification Settings / Frame 1261154190 / Frame 1261154500 / SIGNATURE: MATCH TICKET / Toggle
- Repeated section 138 — medium · Others - Notification Settings / Frame 1000003334
- Repeated section 139 — medium · Others - Notification Settings / Frame 1000003334 / Frame 1000003336

## Assets

- svg/icon: assets/svg/line_5_stroke-d8b6db2363ef.svg (PNG: assets/png/line_5_stroke-d8b6db2363ef@2x.png)
- svg/icon: assets/svg/ellipse_816-a86bdb2ae910.svg (PNG: assets/png/ellipse_816-a86bdb2ae910@2x.png)
- svg/icon: assets/svg/line_5_stroke-2988565bbc99.svg (PNG: assets/png/line_5_stroke-2988565bbc99@2x.png)
- svg/icon: assets/svg/ellipse_816-ca04126db297.svg (PNG: assets/png/ellipse_816-ca04126db297@2x.png)
- svg/icon: assets/svg/vector-1d04a2d35375.svg (PNG: assets/png/vector-1d04a2d35375@2x.png)

## Shared assets

- shared/assets/png/Vector-310f004d.png: ../../shared/assets/png/Vector-310f004d.png (1 placements)
- shared/assets/png/Ellipse-816-d8dbaa94.png: ../../shared/assets/png/Ellipse-816-d8dbaa94.png (2 placements)
- shared/assets/png/Line-5-Stroke-70815fb9.png: ../../shared/assets/png/Line-5-Stroke-70815fb9.png (2 placements)

## Node outline

```
Others - Notification Settings [FRAME · absolute]
  Others - Notification Settings / Frame 1261154190 [FRAME · flex-column]
    Others - Notification Settings / Frame 1261154190 / Frame 1261154499 [FRAME · flex-column]
    Others - Notification Settings / Frame 1261154190 / Frame 1261154500 [FRAME · flex-column]
  Others - Notification Settings / Frame 1000003334 [FRAME · flex-column] → Repeated section 138 (medium)
    Others - Notification Settings / Frame 1000003334 / Frame 1000003336 [FRAME · flex-row] → Repeated section 139 (medium)
```

## Coverage warnings

- CONSTRAINT_LAYOUT: Stretch/scale constraints need responsive checks. (Others - Notification Settings / Frame 1261154190 / Frame 1261154500 / SIGNATURE: MATCH TICKET / Toggle / Line 5 (Stroke))
- CONSTRAINT_LAYOUT: Stretch/scale constraints need responsive checks. (Others - Notification Settings / Frame 1261154190 / Frame 1261154500 / SIGNATURE: MATCH TICKET / Toggle / Ellipse 816)
- CONSTRAINT_LAYOUT: Stretch/scale constraints need responsive checks. (Others - Notification Settings / Frame 1261154190 / Frame 1261154500 / SIGNATURE: MATCH TICKET / Toggle / Line 5 (Stroke))
- CONSTRAINT_LAYOUT: Stretch/scale constraints need responsive checks. (Others - Notification Settings / Frame 1261154190 / Frame 1261154500 / SIGNATURE: MATCH TICKET / Toggle / Ellipse 816)

## Build notes

- Prefer the centralized components above over rebuilding the same subtree.
- Use `css` on each node for layout, box, visual, typography and asset hints.
- Use `assets` and `sharedAssets` paths exactly; do not redraw icons.
- Check `fonts.json` for missing fonts and fallbacks.

## Font warnings

- Font Quicksand has mixed weights across text runs. Resolve weights from styledSegments when rendering.
