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
In the reference workspace, those tasks appear in execution order: find the named feature
on the actual photo, match the highlighted construction using manual controls, draw it
lightly on paper, then compare the checkpoint before advancing. Earlier construction
remains visible as context; the guide does not identify landmarks automatically.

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
- The guide starts without a grid to avoid clutter; its grid setting is independent of Measure.
- Landmark names stay in the lesson diagrams and instructions so photo labels do not cover
  the real features the user is aligning or measuring.

## Practical use

Keep the skull and chin in the crop. Open Loomis mode, then adjust the cranial ball before
advancing. Use the observation/action/checkpoint at each step and return to earlier steps
whenever the fit needs refinement. An illustrated example is available within every step.
On regular-size phones and iPads, the photo remains visible while the instruction panel
scrolls. At accessibility text sizes the entire layout scrolls, returning to the top when
the step changes so the new instructions do not start halfway down the page.

The construction supports frontal, three-quarter and profile examples. Yaw/pitch/roll rotate
a simplified 3D framework, not an anatomical head scan. Jaw shape and individual proportions
still need observation and measurement. A hidden or cropped landmark must be estimated by
the artist; the app does not infer it.

## Delivery

Commit separately: lesson specification → tested geometry → illustrated lesson → workspace
integration → simulator checks and documentation.
