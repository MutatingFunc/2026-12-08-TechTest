// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "ProductsUI",
    platforms: [.iOS(.v26)],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "ProductsUI",
            targets: ["ProductsUI"]
        ),
    ],
    dependencies: [
        .package(path: "../ProductsService"),
        .package(path: "../Shared"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "ProductsUI",
            dependencies: [
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "Shared", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "ProductsUITests",
            dependencies: [
                "ProductsUI",
                .product(name: "ProductsServiceInterface", package: "ProductsService"),
                .product(name: "ProductsServiceMocks", package: "ProductsService"),
                .product(name: "Shared", package: "Shared"),
                .product(name: "SharedMocks", package: "Shared"),
            ],
            swiftSettings: swiftSettings,
        ),
    ]
)
