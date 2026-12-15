# Notification Settings

- Screen: 123
- Folder: screens/123_Notification-Settings
- JSON: screens/123_Notification-Settings/Notification-Settings.json
- Preview: screens/123_Notification-Settings/Notification-Settings@2x.png
- Size: 390 × 844
- Layout root: NONE
- Logical screen: Notification Settings - Default (default)

## Central components used

- Repeated section 138 — medium · Notification Settings / Frame 1000003334
- Repeated section 139 — medium · Notification Settings / Frame 1000003334 / Frame 1000003336

## Assets

- svg/icon: assets/svg/vector-b7fb1284ef59.svg (PNG: assets/png/vector-b7fb1284ef59@2x.png)
- svg/icon: assets/svg/vector-690c65a2ffa1.svg (PNG: assets/png/vector-690c65a2ffa1@2x.png)
- svg/icon: assets/svg/vector-f12df55a396e.svg (PNG: assets/png/vector-f12df55a396e@2x.png)
- svg/icon: assets/svg/vector-3ba66942a779.svg (PNG: assets/png/vector-3ba66942a779@2x.png)
- svg/icon: assets/svg/vector-56f92e2aa3bc.svg (PNG: assets/png/vector-56f92e2aa3bc@2x.png)
- svg/icon: assets/svg/vector-6953da7ddff6.svg (PNG: assets/png/vector-6953da7ddff6@2x.png)

## Shared assets

- shared/assets/png/Vector-310f004d.png: ../../shared/assets/png/Vector-310f004d.png (1 placements)

## Node outline

```
Notification Settings [FRAME · absolute]
  Notification Settings / Frame 1261154190 [FRAME · flex-column]
    Notification Settings / Frame 1261154190 / Frame 1261154499 [FRAME · flex-column]
    Notification Settings / Frame 1261154190 / Frame 1261154423 [FRAME · flex-column]
  Notification Settings / Frame 1000003334 [FRAME · flex-column] → Repeated section 138 (medium)
    Notification Settings / Frame 1000003334 / Frame 1000003336 [FRAME · flex-row] → Repeated section 139 (medium)
```

## Coverage warnings

- None.

## Build notes

- Prefer the centralized components above over rebuilding the same subtree.
- Use `css` on each node for layout, box, visual, typography and asset hints.
- Use `assets` and `sharedAssets` paths exactly; do not redraw icons.
- Check `fonts.json` for missing fonts and fallbacks.

## Font warnings

- Font Quicksand has mixed weights across text runs. Resolve weights from styledSegments when rendering.
