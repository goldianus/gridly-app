# MVP validation

## Verified on 1 December 2026

- 11 Swift Testing tests passed, with 14 executions including parameterized image ratios.
- iPhone 16, iOS 18.3.1: import/crop/measure/copy flow and invalid custom-paper input passed.
- iPhone SE (3rd generation), iOS 18.3.1: the full flow passed in Dark Mode with
  Accessibility Large text, including portrait/landscape rotation.
- iPad Pro 11-inch (M4), iOS 18.3.1: the full flow passed in Dark Mode, including rotation,
  grid selection, opacity, canceling a crop, confirming a crop, and returning to paper setup.
- Screenshots were inspected for phone and tablet layouts; the SE flow was recorded and
  sampled frames inspected through photo picking, crop, measurement, zoom, and navigation.

This is simulator verification, not a physical-device performance or precision benchmark.

## Accuracy

- On A4 portrait, the entire horizontal span is 210 mm and vertical span is 297 mm.
- The middle 50% of the width is 105 mm, regardless of photo crop or screen zoom.
- A 300 × 400 mm custom paper diagonal is 500 mm.
- Reversing endpoints preserves distance. Coincident points produce 0 mm.
- The grid has three or eight divisions per axis, including on non-square papers.
- Copy includes paper dimensions and labeled horizontal, vertical, and distance ratios.
- Confirming a crop clears both points; canceling a crop keeps them.

Automated domain tests use full numerical precision. UI tests allow 1 mm tolerance when
tapping relative screen coordinates because XCTest rounds taps to physical screen pixels.

## Device checks

Run the `Gridly-UI` scheme after seeding a photo (see README). Inspect the screenshot
attachments in Xcode's test report.

- iPhone portrait: paper form → Photos → crop → two taps → zoom → copy → recrop.
- iPad: canvas and controls beside each other; narrow windows switch to stacked controls.
- Dark Mode: app chrome follows the system; the paper stays white beneath the reference.
- Accessibility text sizes: controls remain scrollable and results wrap.
- Rotate the device while zoomed: the canvas refits; measurements stay tied to paper.
- Try photo picker cancel, crop cancel, invalid custom dimensions, and an unavailable image.
- Try wide, tall, and rotated photos, zero opacity, every grid mode, and paper-edge points.
- Use VoiceOver: point A/B center placement and 0.1 mm arrows provide an alternative to tapping.

## Release limits

- This prototype does not persist sessions or export images.
- Import uses PhotosPicker, which does not need full photo-library permission.
- Images are orientation-corrected and downsampled to at most 2400 pixels on the longest side.
- Measurements express the cropped composition on paper; they do not measure the physical
  size of a subject in the original photograph.
- Device signing, TestFlight distribution, physical-device performance, and real-world
  ruler comparisons are separate from simulator validation.

## Community session

Ask a participant to choose their paper, crop a reference, measure a landmark, and mark
the distance with a ruler. Observe without coaching. Ask what was confusing, whether the
measurement helped, and whether they would use the app for another drawing.
Record feedback manually; there is no analytics or uploaded photo data.
