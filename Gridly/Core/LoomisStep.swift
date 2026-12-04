import Foundation

internal enum LoomisStep: Int, CaseIterable, Identifiable, Sendable {
  case sphere
  case sidePlane
  case axes
  case thirds
  case jaw
  case check

  internal var id: Self { self }
  internal var number: Int { rawValue + 1 }
  internal var previous: Self? { Self(rawValue: rawValue - 1) }
  internal var next: Self? { Self(rawValue: rawValue + 1) }

  internal var title: String {
    switch self {
    case .sphere: "Find the cranial ball"
    case .sidePlane: "Find the side plane"
    case .axes: "Set the face direction"
    case .thirds: "Compare the facial thirds"
    case .jaw: "Build the jaw and chin"
    case .check: "Check, then add detail"
    }
  }

  internal var photoLandmark: String {
    switch self {
    case .sphere: "Skull silhouette beneath the hair; leave the jaw outside the circle."
    case .sidePlane: "Temple and ear side of the skull, not the cheek or outer hairstyle."
    case .axes: "Centre of forehead to nose to chin; brow ridge, not the eye line."
    case .thirds: "Hairline, brow ridge, base of nose and bottom of chin."
    case .jaw: "Cheek below the ear, jaw corners and tip of chin."
    case .check: "Two visible landmarks on the actual photo, not the guide lines."
    }
  }

  internal var observation: String {
    switch self {
    case .sphere:
      "Look for the rounded skull beneath the hair. The circle describes the cranium, not the whole head or the hairstyle."
    case .sidePlane:
      "Notice which side of the head is visible. The side plane looks narrow from the front and opens into an ellipse as the head turns."
    case .axes:
      "Follow the middle of the forehead, nose and chin. Find the brow direction, then notice whether the head tilts or looks up or down."
    case .thirds:
      "Compare hairline to brow, brow to nose base, and nose base to chin. Equal thirds are a starting estimate; your subject may differ."
    case .jaw:
      "Follow the cheek and jaw from the side plane toward the chin. Compare the jaw's width and corners with the actual reference."
    case .check:
      "Look back at the reference before adding eyes, nose, mouth or shading. Construction lines are guides, not the final contour."
    }
  }

  internal var paperAction: String {
    switch self {
    case .sphere:
      "Sketch a light circle, leaving room below for the jaw. Match its position and size to the guide on your reference."
    case .sidePlane:
      "Flatten the sides of the ball with light side-plane marks. Use the same facing direction as the reference."
    case .axes:
      "Draw a light centre axis and brow line. These describe a turning 3D form, so do not force symmetry in a three-quarter view."
    case .thirds:
      "Mark the hairline, brow, nose base and chin lightly. Compare each interval before committing to the proportions."
    case .jaw:
      "Connect the side plane to the chin with simple lines. Adjust these on paper to follow your subject rather than tracing the template."
    case .check:
      "Switch to Measure. Check brow-to-nose, nose-to-chin and head width in mm; transfer those distances with a ruler. Then place features and shade."
    }
  }

  internal var checkpoint: String {
    switch self {
    case .sphere: "Does the circle follow the skull, with space left for the chin?"
    case .sidePlane: "Does the visible side match the head's turn?"
    case .axes: "Do the centre axis and brow direction match the reference?"
    case .thirds: "Have you compared the three intervals instead of assuming they are equal?"
    case .jaw: "Does the chin position and jaw width resemble this person?"
    case .check: "Do the measured landmarks agree with the marks on your paper?"
    }
  }

  internal var adjustmentHint: String {
    switch self {
    case .sphere: "Tap the skull centre on the photo, then adjust the circle size."
    case .sidePlane: "Match the blue side-plane ellipse to the temple and ear side; choose the facing direction first."
    case .axes: "Match the blue centre axis and brow line to the head's tilt and gaze."
    case .thirds: "Match the blue hairline, nose-base and chin marks; compare the spaces between them."
    case .jaw: "Match the blue jaw outline to the cheek, jaw corners and chin."
    case .check: "Use Measure to tap two real landmarks; the guide is a comparison, not a detected face."
    }
  }
}

internal enum LoomisPose: String, CaseIterable, Identifiable {
  case front = "Front"
  case threeQuarterLeft = "Three-quarter left"
  case threeQuarterRight = "Three-quarter right"
  case profileLeft = "Profile left"
  case profileRight = "Profile right"

  internal var id: Self { self }
  internal var yaw: Double {
    switch self {
    case .front: 0
    case .threeQuarterLeft: -40
    case .threeQuarterRight: 40
    case .profileLeft: -90
    case .profileRight: 90
    }
  }
}
