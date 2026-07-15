// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "StructuredLayoutBenchmarks",
    platforms: [
        .iOS(.v14)
    ],
    dependencies: [
        .package(path: ".."),
        .package(
            url: "https://github.com/SnapKit/SnapKit.git",
            exact: "6.0.0"
        )
    ],
    targets: [
        .testTarget(
            name: "StructuredLayoutBenchmarks",
            dependencies: [
                .product(name: "StructuredLayout", package: "StructuredLayout"),
                .product(name: "SnapKit", package: "SnapKit")
            ],
            path: "StructuredLayoutBenchmarks"
        )
    ]
)
