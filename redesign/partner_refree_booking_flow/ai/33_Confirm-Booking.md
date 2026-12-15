# Confirm Booking

- Screen: 33
- Folder: screens/33_Confirm-Booking
- JSON: screens/33_Confirm-Booking/Confirm-Booking.json
- Preview: screens/33_Confirm-Booking/Confirm-Booking@2x.png
- Size: 390 × 935
- Layout root: NONE
- Logical screen: Confirm Booking - Default (default)

## Central components used

- Card 103 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154780 / Frame 1261154480
- Card 103 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154780 / Frame 1261154487
- Card 103 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154780 / Frame 1261154665
- Repeated section 104 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154781
- Repeated section 105 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154781 / Frame 1261154663
- Card 106 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154781 / Frame 1261154663 / Frame 1261154488
- Card 106 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154781 / Frame 1261154663 / Frame 1261154490
- Card 107 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154781 / Frame 1261154663 / Frame 1261154489
- Card 108 — medium · Confirm Booking / Frame 1261154190 / Section / Frame 1261154781 / Frame 1261154664
- DocCard — medium · Confirm Booking / Frame 1261154190 / DocCard
- Repeated section 110 — medium · Confirm Booking / Frame 1261154190 / Frame 1261154750
- DocCard — medium · Confirm Booking / Frame 1261154190 / Frame 1261154750 / DocCard
- Card 112 — medium · Confirm Booking / Frame 1261154190 / Frame 1261154750 / DocCard / Frame 1261154285
- Card 112 — medium · Confirm Booking / Frame 1261154190 / Frame 1261154750 / DocCard / Frame 1261154283
- Card 113 — medium · Confirm Booking / Frame 1261154190 / Frame 1261154750 / DocCard / Frame 1261154284
- Repeated section 100 — medium · Confirm Booking / Frame 1261154190 / Frame 1261154751
- Repeated section 101 — medium · Confirm Booking / Frame 1000003334
- Repeated section 102 — medium · Confirm Booking / Frame 1000003334 / Frame 1000003336

## Assets

- raster/image: assets/images/original/image-1-c0944a2003.jpg (PNG: assets/images/rendered_png/frame_2-c0944a20038b@2x.png)
- svg/icon: assets/svg/ellipse_47-e0594c6743c3.svg (PNG: assets/png/ellipse_47-e0594c6743c3@2x.png)
- svg/icon: assets/svg/ellipse_3-5ef449057fcb.svg (PNG: assets/png/ellipse_3-5ef449057fcb@2x.png)
- svg/icon: assets/svg/ellipse_4-5ef449057fcb.svg (PNG: assets/png/ellipse_4-5ef449057fcb@2x.png)
- svg/icon: assets/svg/line_9-2ffffc087e0b.svg (PNG: assets/png/line_9-2ffffc087e0b@2x.png)
- svg/icon: assets/svg/line_8-2f8cc23452e1.svg (PNG: assets/png/line_8-2f8cc23452e1@2x.png)
- svg/icon: assets/svg/vector-2c44272a0cba.svg (PNG: assets/png/vector-2c44272a0cba@2x.png)
- svg/vector: assets/svg/line_8-e93a4d158fb2.svg (PNG: assets/png/line_8-e93a4d158fb2@2x.png)
- svg/icon: assets/svg/vector-9d5986c8516a.svg (PNG: assets/png/vector-9d5986c8516a@2x.png)

## Shared assets

- shared/assets/svg/Ellipse-1-5ef44905.svg: ../../shared/assets/svg/Ellipse-1-5ef44905.svg (2 placements)
- shared/assets/png/Ellipse-1-a65914f9.png: ../../shared/assets/png/Ellipse-1-a65914f9.png (2 placements)
- shared/assets/png/Vector-310f004d.png: ../../shared/assets/png/Vector-310f004d.png (1 placements)
- shared/assets/images/Frame-2-30d5309d.jpg: ../../shared/assets/images/Frame-2-30d5309d.jpg (1 placements)
- shared/assets/png/Frame-2-7f61b1fb.png: ../../shared/assets/png/Frame-2-7f61b1fb.png (1 placements)
- shared/assets/png/Line-9-8d0e6f97.png: ../../shared/assets/png/Line-9-8d0e6f97.png (2 placements)
- shared/assets/png/Vector-96399cc6.png: ../../shared/assets/png/Vector-96399cc6.png (1 placements)
- shared/assets/png/Line-8-1a6fd33c.png: ../../shared/assets/png/Line-8-1a6fd33c.png (1 placements)
- shared/assets/png/Ellipse-47-0a21dfba.png: ../../shared/assets/png/Ellipse-47-0a21dfba.png (1 placements)

## Node outline

```
Confirm Booking [FRAME · absolute]
  Confirm Booking / Frame 1261154190 [FRAME · flex-column]
    Confirm Booking / Frame 1261154190 / DocCard [FRAME · flex-column]
    Confirm Booking / Frame 1261154190 / Section [FRAME · flex-column]
    Confirm Booking / Frame 1261154190 / DocCard [FRAME · flex-column] → DocCard (medium)
    Confirm Booking / Frame 1261154190 / Frame 1261154750 [FRAME · flex-column] → Repeated section 110 (medium)
    Confirm Booking / Frame 1261154190 / Frame 1261154751 [FRAME · flex-column] → Repeated section 100 (medium)
  Confirm Booking / Frame 1000003334 [FRAME · flex-column] → Repeated section 101 (medium)
    Confirm Booking / Frame 1000003334 / Frame 1000003336 [FRAME · flex-row] → Repeated section 102 (medium)
```

## Coverage warnings

- MULTIPLE_FILLS: Multiple fills are stacked; verify background layering. (Confirm Booking / Frame 1261154190 / DocCard / Frame 1261154258 / Frame 2)

## Build notes

- Prefer the centralized components above over rebuilding the same subtree.
- Use `css` on each node for layout, box, visual, typography and asset hints.
- Use `assets` and `sharedAssets` paths exactly; do not redraw icons.
- Check `fonts.json` for missing fonts and fallbacks.

## Font warnings

- Font Quicksand has mixed weights across text runs. Resolve weights from styledSegments when rendering.
