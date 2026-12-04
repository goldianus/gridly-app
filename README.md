# Gridly: Art Ratio Helper

Gridly helps artists transfer proportions from a reference photo to real paper. Choose your paper, crop a photo, and measure two points in millimetres.

**Status:** Functional, free MVP for validation with the art community.

Product decisions and measurement semantics: [MVP specification](docs/MVP.md).

## Features

### MVP

- [x] Paper presets A5–A2 and custom dimensions in mm
- [x] Import with PhotosPicker and crop to the selected paper ratio
- [x] Reference opacity, rule of thirds, and 8 × 8 grid
- [x] Two-point measuring with paper distance in mm and labeled ratios
- [x] Zoom/pan for precision and copyable measurement results
- [x] Six-step Loomis lesson with original illustrations and front/three-quarter/profile examples
- [x] Adjustable Loomis overlay on any imported reference, with step progress and landmark checks

### Planned

- [ ] Multi-point measurements
- [ ] Saved projects and measurement history
- [ ] Print-ready PNG/PDF export
- [ ] Additional proportional guides and grid styling

## Tech Stack

- Swift
- SwiftUI
- Minimum iOS: 18.0; iPhone and iPad
- Swift 6, native SwiftUI, no external dependencies

## Getting Started

The Xcode project is generated with [XcodeGen](https://github.com/yonsm/XcodeGen) from `project.yml` and is not committed to the repo.

```bash
git clone https://github.com/goldianus/gridly-app.git
cd gridly-app
brew install xcodegen   # only needed once
xcodegen
open Gridly.xcodeproj
```

1. Open the project in Xcode.
2. Select an iPhone simulator or a connected device.
3. Build and run (Cmd + R).

After changing `project.yml`, re-run `xcodegen` to regenerate the project.

For a physical device, choose your development team in Xcode's Signing & Capabilities.
Set `DEVELOPMENT_TEAM` in a local XcodeGen configuration if you want it to survive regeneration.

## Try the MVP

1. Choose the size of your real paper. Custom dimensions accept a decimal point or comma.
2. Choose a photo, then drag or use the crop sliders to frame it.
3. Tap **Use crop**, then tap the reference twice to place A and B.
4. Pinch to zoom and drag to pan. Select A or B before tapping to reposition it.
5. Use the arrow buttons for 0.1 mm adjustments and **Copy measurement** to copy the result.
6. **Fit** restores the full paper view without changing the measurement.

Measurements refer to the cropped photo filling the entire paper, without margins.
The screen is not a life-size ruler. Results display to 0.1 mm; placement accuracy depends on
the photo and selected points. Confirming a new crop clears the measurement.
Back returns to paper setup. Photos and measurements are not saved between sessions.

## Draw a portrait with Loomis

You can open **Learn the Loomis method** from the home screen before importing anything.
The illustrated lesson works offline; its three tutorial links open externally when tapped.

After choosing paper and cropping a portrait, select **Loomis** above the canvas:

For each step, read the panel in order: **find the landmark on your photo → match the
blue construction guide → draw lightly on your paper → check before continuing**.
The new blue lines show the current construction; earlier lines remain as context.
**How to spot it** expands the landmark explanation; the illustrated example is
optional and is not fitted to your subject.

1. **Cranial ball:** tap the skull centre and adjust the circle size. Follow the skull beneath
   the hair or hat, leaving room for the chin below.
2. **Side plane:** choose a front, three-quarter, or profile view and fine-tune the turn.
   Left/right describe the direction the face points in the photo.
3. **Face direction:** match the head tilt and up/down angle. The horizontal construction
   line marks the brow, not the eyes.
4. **Facial thirds:** compare hairline–brow, brow–nose, and nose–chin; adjust each interval.
   Equal thirds are a starting estimate, not a rule for every face.
5. **Jaw and chin:** adjust the jaw width, then refine the contour on paper to match the person.
6. **Check:** tap **Measure the landmarks**. Measure actual features on the photo in mm,
   transfer them to paper with a ruler, and then add facial details and shading.

Each step explains what to do on paper and what to check before continuing. **Illustrated
example** shows the corresponding construction. Previous/Next keep the same sequence for
every reference. Alignment stays attached to the paper while zooming or changing modes.

The overlay is a manually aligned construction guide, not automatic face detection.
Use **Measure** for objects and landscapes. Guide settings let you hide the overlay, adjust
opacity, or reset alignment without restarting the lesson. Confirming another crop resets
the guide to step one; canceling the crop preserves your work.

See [Loomis design and sources](docs/LOOMIS.md).

## Tests

```bash
xcodegen
xcrun simctl list devices available
# Set this to an available iPhone or iPad simulator UUID:
SIMULATOR_ID="<simulator UUID>"
xcodebuild -project Gridly.xcodeproj -scheme Gridly \
  -destination "platform=iOS Simulator,id=$SIMULATOR_ID" test
```

UI tests use the real system photo picker. Add a reference image to the simulator first
(the existing app icon is a convenient deterministic fixture):

```bash
# Boot the simulator first if it is not running.
xcrun simctl bootstatus "$SIMULATOR_ID" -b
xcrun simctl addmedia "$SIMULATOR_ID" \
  Gridly/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
xcodebuild -project Gridly.xcodeproj -scheme Gridly-UI \
  -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
  -parallel-testing-enabled NO test
```

The unit suite covers paper validation, physical distances, crop bounds and aspect ratios,
point lifecycle, import errors/cancellation, and EXIF orientation. UI tests cover importing,
cropping, measuring a known paper span, zoom, copying, crop cancellation, and crop reset.
The flow also checks grid/opacity updates, device rotation, and return navigation.
Loomis tests cover lesson navigation, overlay progression, facing selection, mode switching,
and preserving/resetting progress when a crop is canceled/confirmed.
See [manual validation](docs/VALIDATION.md) for the device and community checklist.

## Project Structure

```
Gridly/
├── App/            # App entry point and composition
├── Features/       # Paper setup, reference crop, measurement workspace
├── Core/           # Pure paper/geometry/measurement models
└── Resources/      # Asset catalog
GridlyTests/        # Geometry and state tests
GridlyUITests/      # End-to-end tests with the system photo picker
```

Structure is a starting point and may change as the app grows.

## Roadmap

1. Build paper → import → crop → measure → copy
2. Validate accuracy and usability on iPhone and iPad
3. Test the MVP with the art community
4. Prioritize further development from observed use

## Contributing

This is currently a personal project. Issues and suggestions are welcome.

## License

TBD

## Author

Made by Goldy.
