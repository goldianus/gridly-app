# Gridly MVP

Decision record — 1 December 2026.

## Goal

Help people drawing on real paper transfer proportions from a photo into millimetres.
This free, on-device prototype is for validation with the art community on iPhone and iPad.
It has no account, backend, analytics, or purchases.

## User flow

1. Choose A5, A4, A3, A2, or a custom paper size in millimetres, portrait or landscape.
2. Import a photo with the system Photos picker.
3. Adjust a crop locked to the paper ratio; confirm the visible composition.
4. Show the reference on paper with an opacity control and optional thirds or 8 × 8 grid.
5. Tap two points. Read the distance in mm, horizontal/vertical offsets, and ratios.
6. Zoom and pan to refine either point, then copy the result for use with a ruler.

Changing paper or confirming another crop clears measurements to avoid stale results.
Canceling an edit preserves the current session. Sessions are not saved across app launches.

## Measurement contract

- Coordinates are normalized to the **cropped reference / entire target paper**.
- The reference fills the paper without stretching; no margins or letterboxing.
- For paper width W and height H: dx = abs(x2 − x1) × W, dy = abs(y2 − y1) × H.
- Distance = sqrt(dx² + dy²). Compute in paper coordinates, never screen pixels.
- Show horizontal span as % of width and vertical span as % of height.
- Also show distance as % of paper width, explicitly labeled; this may exceed 100%.
- Round display values to 0.1 mm; this is display resolution, not guaranteed tap accuracy.
- An 8 × 8 grid means eight equal divisions per axis; cells need not be square.
- Custom dimensions must be finite and between 10 and 2000 mm.

## Design

Use native SwiftUI navigation, forms, segmented controls, sheets, and PhotosPicker.
Use a neutral system background, one blue accent, SF Symbols, and Dynamic Type.
The reference is the primary content. Wider windows place controls beside the canvas;
narrow windows stack controls below it. Zoom/pan uses the native scroll view.
Do not put implementation details in user-facing screens.

## Deferred

Multi-point measuring, saving projects/history, camera capture, grid styling, export/printing,
draggable proportional guides, media comparisons, AR, paywalls, and drawing tools.

## Guided portrait extension

The subsequent Loomis work adds a six-step illustrated lesson and a manually adjustable
construction overlay to every reference workspace. It follows the same paper-coordinate
contract and keeps the original measurement flow available. See [LOOMIS.md](LOOMIS.md)
for the additional scope, source material, controls, and reset behavior.

## Community validation

Give participants a reference photo and real paper. Ask them to select paper, crop,
measure a landmark, and mark it using a ruler without coaching.
Observe completion, confusion about crop/units, corrections, and whether they use it again.
Ask whether measuring helped more than a plain grid. Gather feedback directly; no telemetry.

## Delivery history

Commit independently: product decisions → tested geometry → paper/import/crop →
grid/measurement → simulator validation and fixes.
