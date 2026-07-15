// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "StructuredLayout",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "StructuredLayout",
            targets: ["StructuredLayout"]
        )
    ],
    targets: [
        .target(
            name: "StructuredLayout"
        ),
        .testTarget(
            name: "StructuredLayoutTests",
            dependencies: ["StructuredLayout"]
        )
    ]
)
