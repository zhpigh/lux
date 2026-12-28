// swift-tools-version: 5.9
// Copyright (c) 2026 Lux UI Contributors. Dual-licensed under MIT or Apache-2.0.

import PackageDescription

let package = Package(
    name: "LuxUIApple",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
    ],
    products: [
        .library(name: "LuxTokens", targets: ["LuxTokens"]),
        .library(name: "LuxCore", targets: ["LuxCore"]),
        .executable(name: "LuxShowcaseMac", targets: ["LuxShowcaseMac"]),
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
        .executableTarget(
            name: "LuxShowcaseMac",
            dependencies: ["LuxTokens", "LuxCore"],
            path: "Sources/LuxShowcaseMac"
        ),
        .testTarget(
            name: "LuxUIAppleTests",
            dependencies: ["LuxTokens", "LuxCore"],
            path: "Tests/LuxUIAppleTests"
        ),
    ]
)
