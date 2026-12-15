# Booking History

- Screen: 103
- Folder: screens/103_Booking-History
- JSON: screens/103_Booking-History/Booking-History.json
- Preview: screens/103_Booking-History/Booking-History@2x.png
- Size: 390 × 844
- Layout root: NONE
- Logical screen: Booking History - Default (default)

## Central components used

- Repeated section 74 — medium · Booking History / Frame 1261154190 / Section / Frame 1261154770 / Frame 1261154770 / Frame 1261154770
- Repeated section 137 — medium · Booking History / Frame 1261154402 / Frame 1000003336
- Tab=Default — high · Booking History / Frame 1261154402 / Frame 1261154189 / Frame 1261154419 / Tab
- Tab=Default — high · Booking History / Frame 1261154402 / Frame 1261154189 / Frame 1261154419 / Tab
- Tab=Active — high · Booking History / Frame 1261154402 / Frame 1261154189 / Frame 1261154419 / Tab
- Tab=Default — high · Booking History / Frame 1261154402 / Frame 1261154189 / Frame 1261154419 / Tab
- Tab=Default — high · Booking History / Frame 1261154402 / Frame 1261154189 / Frame 1261154419 / Tab

## Assets

- svg/icon: assets/svg/ellipse_1-72ed81c08d17.svg (PNG: assets/png/ellipse_1-72ed81c08d17@2x.png)
- svg/icon: assets/svg/ellipse_1-59ee755e7e81.svg (PNG: assets/png/ellipse_1-59ee755e7e81@2x.png)
- svg/icon: assets/svg/vector-ed1d19c2ae83.svg (PNG: assets/png/vector-ed1d19c2ae83@2x.png)

## Shared assets

- shared/assets/svg/Ellipse-1-72ed81c0.svg: ../../shared/assets/svg/Ellipse-1-72ed81c0.svg (1 placements)
- shared/assets/png/Ellipse-1-37e57677.png: ../../shared/assets/png/Ellipse-1-37e57677.png (1 placements)
- shared/assets/png/Vector-310f004d.png: ../../shared/assets/png/Vector-310f004d.png (1 placements)
- shared/assets/svg/Ellipse-1-59ee755e.svg: ../../shared/assets/svg/Ellipse-1-59ee755e.svg (1 placements)
- shared/assets/png/Ellipse-1-a41ca622.png: ../../shared/assets/png/Ellipse-1-a41ca622.png (1 placements)

## Node outline

```
Booking History [FRAME · absolute]
  Booking History / Frame 1261154190 [FRAME · flex-column]
    Booking History / Frame 1261154190 / Section [FRAME · flex-column]
    Booking History / Frame 1261154190 / DocCard [FRAME · flex-column]
  Booking History / Frame 1261154402 [FRAME · flex-column]
    Booking History / Frame 1261154402 / Frame 1000003336 [FRAME · flex-row] → Repeated section 137 (medium)
    Booking History / Frame 1261154402 / Frame 1261154192 [FRAME · flex-row]
    Booking History / Frame 1261154402 / Frame 1261154189 [FRAME · flex-row]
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
