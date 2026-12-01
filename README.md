# Gridly: Art Ratio Helper

Gridly helps artists transfer proportions from a reference photo to real paper. Choose your paper, crop a photo, and measure two points in millimetres.

**Status:** Building a free MVP for validation with the art community.

Product decisions and measurement semantics: [MVP specification](docs/MVP.md).

## Features

### MVP

- [ ] Paper presets A5–A2 and custom dimensions in mm
- [ ] Import with PhotosPicker and crop to the selected paper ratio
- [ ] Reference opacity, rule of thirds, and 8 × 8 grid
- [ ] Two-point measuring with paper distance in mm and labeled ratios
- [ ] Zoom/pan for precision and copyable measurement results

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

## Project Structure

```
Gridly/
├── App/            # App entry point and composition
├── Features/       # Paper setup, reference crop, measurement workspace
├── Core/           # Pure paper/geometry/measurement models
└── Resources/      # Asset catalog
GridlyTests/        # Geometry and state tests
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
