// swift-tools-version: 5.9
// SPDX-License-Identifier: MIT OR Apache-2.0

import PackageDescription

let package = Package(
    name: "LuxUI",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(name: "LuxUI", targets: ["LuxUI"]),
        .library(name: "LuxTokens", targets: ["LuxTokens"]),
        .library(name: "LuxCore", targets: ["LuxCore"]),
        .library(name: "LuxSuite", targets: ["LuxSuite"]),
        .library(name: "LuxWatch", targets: ["LuxWatch"]),
        .library(name: "LuxTV", targets: ["LuxTV"]),
        .library(name: "LuxShowcase", targets: ["LuxShowcase"]),
        .executable(name: "LuxShowcaseRenderer", targets: ["LuxShowcaseRenderer"]),
    ],
    targets: [
        .target(
            name: "LuxTokens",
            path: "Sources/LuxTokens"
        ),
        .target(
            name: "LuxCore",
            dependencies: ["LuxTokens"],
            path: "Sources/LuxCore"
        ),
        .target(
            name: "LuxSuite",
            dependencies: ["LuxTokens", "LuxCore"],
            path: "Sources/LuxSuite"
        ),
        .target(
            name: "LuxWatch",
            dependencies: ["LuxTokens"],
            path: "Sources/LuxWatch"
        ),
        .target(
            name: "LuxTV",
            dependencies: ["LuxTokens"],
            path: "Sources/LuxTV"
        ),
        .target(
            name: "LuxUI",
            dependencies: ["LuxTokens", "LuxCore", "LuxSuite", "LuxWatch", "LuxTV"],
            path: "Sources/LuxUI"
        ),
        .target(
            name: "LuxShowcase",
            dependencies: ["LuxTokens", "LuxCore", "LuxSuite"],
            path: "Sources/LuxShowcase"
        ),
        .executableTarget(
            name: "LuxShowcaseRenderer",
            dependencies: ["LuxTokens", "LuxCore", "LuxSuite", "LuxShowcase"],
            path: "Sources/LuxShowcaseRenderer"
        ),
        .testTarget(
            name: "LuxUITests",
            dependencies: ["LuxTokens", "LuxCore", "LuxSuite", "LuxWatch", "LuxTV", "LuxShowcase"],
            path: "Tests/LuxUITests"
        ),
    ]
)
