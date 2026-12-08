// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "Shared",
    platforms: [.iOS(.v26)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "Shared",
            targets: ["Shared"]
        ),
        .library(
            name: "SharedUI",
            targets: ["SharedUI"]
        ),
        .library(
            name: "SharedMocks",
            targets: ["SharedMocks"]
        ),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "Shared",
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "SharedUI",
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "SharedMocks",
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "SharedMocksTests",
            dependencies: ["SharedMocks"],
            swiftSettings: swiftSettings,
        ),
    ]
)
