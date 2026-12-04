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

## Loomis extension verification

- 18 unit tests passed (21 executions including the parameterized crop cases).
- Geometry checks cover circularity in physical paper units, facial thirds, mirrored facing,
  extreme angles, unclamped edge coordinates, and the hairline staying on the cranial ball.
- State checks cover guide placement without creating measurement points, preserving progress
  when switching modes, resetting alignment independently, and clearing the guide after a crop.
- The illustrated lesson and imported-reference workflow passed on iPhone 16 and iPad Pro
  11-inch (M4), iOS 18.3.1.
- Both Loomis flows passed on iPhone SE (3rd generation), iOS 18.3.1, in Dark Mode with
  Accessibility Large text. Step changes return to the beginning; navigation buttons stack
  at accessibility sizes rather than breaking their labels across narrow columns.
- Phone/tablet screenshots and sampled frames of the recorded SE flow were inspected.
- The iPad and SE photo-library tests used Vincent van Gogh's public-domain
  [Self-Portrait with a Straw Hat](https://www.metmuseum.org/art/collection/search/436532)
  from The Met. This was a simulator fixture only; the app bundles original vector diagrams.

The UI flow verifies guide controls and state; it does not establish that the default template
fits a particular person. Align the guide manually and compare real landmarks with a ruler.

## Photo-first guidance check (4 December 2026)

- Unit suite passed on iPhone 16, iOS 18.3.1. The imported-reference Loomis UI flow
  passed on iPhone 16 and iPad Pro 11-inch (M4), iOS 18.3.1.
- At every step the UI flow checks that the photo landmark and paper checkpoint are present;
  it checks the side-plane and facial-thirds prompts against their intended features.
- iPhone screenshot attachments were inspected after import and at steps 1 and 4. The
  photo landmark and next alignment task remain visible above the fixed step navigation.
- This automated run used the app icon as a repeatable import fixture, not a portrait.
  It does not verify anatomical fit or actual drawing on paper. Manually test with a
  front, three-quarter and profile portrait before treating the guide as validated
  against real faces.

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
- Loomis: try each facing direction, adjust tilt and thirds, and compare the diagram with the
  overlay. Check Previous/Next boundaries, reset confirmation, mode changes, and recropping.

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
