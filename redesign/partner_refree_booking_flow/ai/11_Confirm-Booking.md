# Confirm Booking

- Screen: 11
- Folder: screens/11_Confirm-Booking
- JSON: screens/11_Confirm-Booking/Confirm-Booking.json
- Preview: screens/11_Confirm-Booking/Confirm-Booking@2x.png
- Size: 390 × 935
- Layout root: NONE
- Logical screen: Confirm Booking - Default (default)

## Central components used

- SIGNATURE: MATCH TICKET — medium · Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET
- SIGNATURE: MATCH TICKET — medium · Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET / SIGNATURE: MATCH TICKET
- Repeated section 77 — medium · Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET / Frame 1261154758
- Card 73 — medium · Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET / Frame 1261154758 / Frame 1261154776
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

- svg/icon: assets/svg/vector-4a1670614357.svg (PNG: assets/png/vector-4a1670614357@2x.png)
- svg/icon: assets/svg/vector-0a58b312985f.svg (PNG: assets/png/vector-0a58b312985f@2x.png)
- svg/icon: assets/svg/line_9-6886b2465723.svg (PNG: assets/png/line_9-6886b2465723@2x.png)
- svg/icon: assets/svg/line_8-ff4d4ff20df6.svg (PNG: assets/png/line_8-ff4d4ff20df6@2x.png)
- svg/icon: assets/svg/vector-4ae85cca0df5.svg (PNG: assets/png/vector-4ae85cca0df5@2x.png)
- svg/vector: assets/svg/line_8-e02f91f0f766.svg (PNG: assets/png/line_8-e02f91f0f766@2x.png)
- svg/icon: assets/svg/vector-eac35cd349e4.svg (PNG: assets/png/vector-eac35cd349e4@2x.png)

## Shared assets

- shared/assets/svg/Vector-4a167061.svg: ../../shared/assets/svg/Vector-4a167061.svg (1 placements)
- shared/assets/png/Vector-d7b245fe.png: ../../shared/assets/png/Vector-d7b245fe.png (1 placements)
- shared/assets/png/Vector-310f004d.png: ../../shared/assets/png/Vector-310f004d.png (1 placements)
- shared/assets/svg/Vector-0a58b312.svg: ../../shared/assets/svg/Vector-0a58b312.svg (1 placements)
- shared/assets/png/Vector-2c452fda.png: ../../shared/assets/png/Vector-2c452fda.png (1 placements)
- shared/assets/png/Line-9-8d0e6f97.png: ../../shared/assets/png/Line-9-8d0e6f97.png (2 placements)
- shared/assets/png/Vector-96399cc6.png: ../../shared/assets/png/Vector-96399cc6.png (1 placements)
- shared/assets/png/Line-8-1a6fd33c.png: ../../shared/assets/png/Line-8-1a6fd33c.png (1 placements)

## Node outline

```
Confirm Booking [FRAME · absolute]
  Confirm Booking / Frame 1261154190 [FRAME · flex-column]
    Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET [FRAME · flex-column] → SIGNATURE: MATCH TICKET (medium)
    Confirm Booking / Frame 1261154190 / Section [FRAME · flex-column]
    Confirm Booking / Frame 1261154190 / DocCard [FRAME · flex-column] → DocCard (medium)
    Confirm Booking / Frame 1261154190 / Frame 1261154750 [FRAME · flex-column] → Repeated section 110 (medium)
    Confirm Booking / Frame 1261154190 / Frame 1261154751 [FRAME · flex-column] → Repeated section 100 (medium)
  Confirm Booking / Frame 1000003334 [FRAME · flex-column] → Repeated section 101 (medium)
    Confirm Booking / Frame 1000003334 / Frame 1000003336 [FRAME · flex-row] → Repeated section 102 (medium)
```

## Coverage warnings

- FIXED_TEXT_BOX: Text box is fixed. Verify overflow and wrapping behavior. (Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET / Frame 1261154758 / Frame 1261154776 / KPHB Indoor Stadium)
- FIXED_TEXT_BOX: Text box is fixed. Verify overflow and wrapping behavior. (Confirm Booking / Frame 1261154190 / SIGNATURE: MATCH TICKET / Frame 1261154758 / Frame 1261154776 / Kompally, Hyderabad)

## Build notes

- Prefer the centralized components above over rebuilding the same subtree.
- Use `css` on each node for layout, box, visual, typography and asset hints.
- Use `assets` and `sharedAssets` paths exactly; do not redraw icons.
- Check `fonts.json` for missing fonts and fallbacks.

## Font warnings

- Font Quicksand has mixed weights across text runs. Resolve weights from styledSegments when rendering.
