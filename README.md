# Gridly: Art Ratio Helper

Gridly helps pencil artists and sketchers keep their drawings in proportion. Import a reference photo, overlay a measured grid, and draw one square at a time with confidence.

**Status:** Early development (pre-MVP)

## Features

### MVP

- [ ] Import a reference photo from Photos or Camera
- [ ] Grid overlay with adjustable rows and columns
- [ ] Customizable line color, thickness, and opacity
- [ ] Crop reference to common paper ratios (A4, A3, custom)
- [ ] Save or export the image with the grid included

### Planned

- [ ] Measurement-based grid (mm / cm / inch) to match real paper size
- [ ] Diagonal and center guides
- [ ] Golden ratio guide
- [ ] Zoom into a single grid cell
- [ ] Face and body proportion guides

## Tech Stack

- Swift
- SwiftUI
- Minimum iOS: TBD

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
├── App/            # App entry point and configuration
├── Features/       # Feature modules (Import, Grid, Export)
├── Core/           # Shared models, utilities, extensions
├── Resources/      # Assets, localization
└── Tests/
```

Structure is a starting point and may change as the app grows.

## Roadmap

1. Define MVP scope and core grid engine
2. Build the import → grid → export flow
3. Add measurement-based grids and guides
4. Polish UI and prepare for TestFlight
5. App Store release

## Contributing

This is currently a personal project. Issues and suggestions are welcome.

## License

TBD

## Author

Made by Goldy.
