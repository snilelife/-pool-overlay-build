# Important note

This builds a clean starter/demo app with the overlay menu and prediction system.

It does not modify the old compiled IPA and does not bypass the old app's protection screen.

To make the overlay exact inside the full original game later, the game must provide live values to the solver:

- cue ball position
- aim direction
- object ball positions
- pocket centers
- table bounds
- ball radius


V5 fix: removed iOS 15-only UIColor.systemCyan so the project can build with iOS 13 deployment target.
