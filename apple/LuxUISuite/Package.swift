// swift-tools-version: 5.9
// SPDX-License-Identifier: MIT OR Apache-2.0

import PackageDescription

let package = Package(
    name: "LuxUISuite",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "LuxUISuite",
            targets: ["LuxUISuite"]
        )
    ],
    targets: [
        .target(
            name: "LuxUISuite",
            path: "Sources/LuxUISuite"
        ),
        .testTarget(
            name: "LuxUISuiteTests",
            dependencies: ["LuxUISuite"],
            path: "Tests/LuxUISuiteTests"
        )
    ]
)
