// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "private-frameworks",
    targets: [
        .executableTarget(
            name: "private-frameworks",
            path: "Sources",
            linkerSettings: [.linkedFramework("CommerceKit")]
        )
    ]
)
