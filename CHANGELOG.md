# Changelog

## 0.1.5

- Added English and Chinese READMEs with a focused positioning statement.
- Added GitHub Actions CI and status badges.
- Added a public roadmap covering Grid, responsive updates, animation, and cell reuse.
- Added launch-ready visual assets and repository discovery metadata.

## 0.1.4

- Added `HStack` as a SwiftUI-style alias for `Row`.
- Added `VStack` as a SwiftUI-style alias for `Column`.
- Added alias behavior tests and usage documentation.

## 0.1.3

- Added SnapKit 6.0.0 to the performance comparison through an isolated Benchmark package.
- Published fresh Native, SnapKit, and StructuredLayout XCTest measurements.
- Documented where the API resembles SwiftUI and where its UIKit runtime semantics differ.

## 0.1.2

- Replaced the code-size comparison with a real SnapKit 6.0.0 implementation.
- Added complete SnapKit-only and StructuredLayout code samples to the main README.
- Updated the Example screenshot and measured 48 versus 29 layout lines, a 39.6% reduction.

## 0.1.1

- Added the runnable Example App screenshot to the main README.
- Added benchmark measurements and an XCTest result image to the main README.

## 0.1.0

- Added the first Swift Package MVP.
- Added `Row`, `Column`, `ZStack`, and `Spacer` layout nodes.
- Added padding, dimension, aspect-ratio, expansion, alignment, and equal-size modifiers.
- Added `UIView.sl.layout(pinTo:)` installation API.
- Added `LayoutHandle` activation, deactivation, uninstall, and tree diagnostics.
- Added Result Builder support for conditions and loops.
- Added a runnable UIKit Example App backed by the local Swift Package.
- Added a switchable complex-view comparison showing 35.6% fewer layout lines than Native Auto Layout.
- Added XCTest performance benchmarks against equivalent Native Auto Layout.
- Added iOS Simulator tests and strict Swift 6 compilation verification.
