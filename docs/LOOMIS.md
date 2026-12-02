# Guided Loomis construction

## Purpose

Make Gridly's drawing process easier to follow: prepare paper → select and crop a reference →
construct the head in six visible stages → check the subject's proportions with measurements.
Every imported photo offers the same guide. Loomis applies to human heads; other subjects can
continue using the existing measurement and grid tools.

## Research

- [Fine Art Tutorials: Loomis Method](https://finearttutorials.com/guide/loomis-method/):
  sphere, side plane, brow and centre axes, approximate facial thirds, cheek/jaw construction.
  Article sections were available through indexed excerpts; direct retrieval returned HTTP 403.
- [pawan nath ARTS: Head drawing with lumis method // part 1 - Front face](https://www.youtube.com/watch?v=qh5HCbsnOD0):
  front-view practice reference supplied by the user.
- [Sketch & Shade: A Beginners guide to portrait drawing in real-time](https://www.youtube.com/watch?v=GH3_NUbRpCY):
  longer portrait practice reference supplied by the user.

Both video titles/authors were verified via YouTube metadata. Video playback/transcripts were
not accessible during research; no unverified timestamps or video-specific instructions are used.
All in-app diagrams are original vector constructions, not copied article images or video stills.

## Consistent six-step lesson

Each step has an illustration, one observation task, one action on paper, and a checkpoint.

1. **Cranial ball:** find the skull mass beneath the hair; position and scale the circle.
2. **Side plane:** choose front, three-quarter, or profile and orient the side plane.
3. **Face direction:** align the centre axis and brow line; account for head tilt.
4. **Facial thirds:** compare hairline–brow, brow–nose, and nose–chin.
5. **Jaw and chin:** connect the side plane to the chin; compare the subject's silhouette.
6. **Check and transfer:** compare real landmarks in mm before adding features and shading.

Equal thirds are an initial construction convention, not a rule that all faces must match.
The guide is manually aligned; it does not detect faces or claim anatomical accuracy.

## Interaction and coordinate contract

- A reference always starts with a fresh guide, at step one, with neutral proportions.
- Measure and Loomis are explicit workspace modes; a tap never silently places a measurement
  while the user is aligning a head guide.
- Diagrams and photo overlays use the same geometry and step definitions.
- The construction is a sphere with side planes and a simplified jaw, projected with yaw/pitch.
  Controls adjust position, scale, roll, facing, and facial thirds independently.
- Construction uses physical paper coordinates before conversion to normalized coordinates:
  a circular cranial outline stays circular on portrait, landscape, or custom paper.
- Geometry may extend beyond the paper; drawing clips at the edge without clamping/distorting it.
- Zoom/pan only changes the viewport. Guide alignment and measurements remain on the paper.
- Previous/Next never moves outside the six steps; progress survives mode changes in a session.
- Confirming a new crop resets the guide and measurements. Cancel preserves both.
- Resetting alignment is separate from restarting the lesson, and requires confirmation.
- Learning content is available offline. Source links open externally only when tapped.

## Delivery

Commit separately: lesson specification → tested geometry → illustrated lesson → workspace
integration → simulator checks and documentation.
