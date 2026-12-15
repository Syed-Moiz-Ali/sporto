# My Achievements

- Screen: 98
- Folder: screens/98_My-Achievements
- JSON: screens/98_My-Achievements/My-Achievements.json
- Preview: screens/98_My-Achievements/My-Achievements@2x.png
- Size: 390 × 844
- Layout root: NONE
- Logical screen: My Achievements - Default (default)

## Central components used

- Repeated section 138 — medium · My Achievements / Frame 1000003334
- Repeated section 139 — medium · My Achievements / Frame 1000003334 / Frame 1000003336

## Assets

- svg/icon: assets/svg/vector-ee2c191691b1.svg (PNG: assets/png/vector-ee2c191691b1@2x.png)

## Shared assets

- shared/assets/png/Vector-310f004d.png: ../../shared/assets/png/Vector-310f004d.png (1 placements)

## Node outline

```
My Achievements [FRAME · absolute]
  My Achievements / Frame 1261154190 [FRAME · flex-column]
    My Achievements / Frame 1261154190 / 2 of 10 badges earned [TEXT · text]
    My Achievements / Frame 1261154190 / Frame 1261154633 [FRAME · flex-row]
  My Achievements / Frame 1000003334 [FRAME · flex-column] → Repeated section 138 (medium)
    My Achievements / Frame 1000003334 / Frame 1000003336 [FRAME · flex-row] → Repeated section 139 (medium)
```

## Coverage warnings

- MULTIPLE_FILLS: Multiple fills are stacked; verify background layering. (My Achievements / Frame 1261154190 / Frame 1261154633 / SIGNATURE: MATCH TICKET)
- MULTIPLE_FILLS: Multiple fills are stacked; verify background layering. (My Achievements / Frame 1261154190 / Frame 1261154633 / SIGNATURE: MATCH TICKET)

## Build notes

- Prefer the centralized components above over rebuilding the same subtree.
- Use `css` on each node for layout, box, visual, typography and asset hints.
- Use `assets` and `sharedAssets` paths exactly; do not redraw icons.
- Check `fonts.json` for missing fonts and fallbacks.

## Font warnings

- Font Quicksand has mixed weights across text runs. Resolve weights from styledSegments when rendering.
