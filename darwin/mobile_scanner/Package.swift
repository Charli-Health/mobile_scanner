// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "mobile_scanner",
    platforms: [
        .iOS("15.6"),
        .macOS("12.0")
    ],
    products: [
        .library(name: "mobile-scanner", targets: ["mobile_scanner"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "mobile_scanner",
            dependencies: [],
            resources: [
                .process("Resources"),
            ]
        )
    ]
)
