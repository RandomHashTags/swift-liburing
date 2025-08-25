// swift-tools-version:6.0

import PackageDescription

let package = Package(
    name: "swift-liburing",
    products: [
        .library(
            name: "CLiburing",
            targets: ["CLiburing"]
        ),
        .library(
            name: "IOURing",
            targets: ["IOURing"]
        )
    ],
    targets: [
        .systemLibrary(
            name: "CLiburing",
            pkgConfig: "liburing",
            providers: [
                .apt(["liburing-dev"]),
                .brew(["liburing"])
            ]
        ),

        .target(
            name: "IOURing",
            dependencies: [
                "CLiburing"
            ]
        ),
        .testTarget(
            name: "swift-liburingTests",
            dependencies: [
                "CLiburing",
                "IOURing"
            ]
        )
    ]
)
