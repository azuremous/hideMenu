// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "HideMenu",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "HideMenu",
            path: "Sources/HideMenu"
        )
    ]
)
