// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "GestureCommander",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "GestureCommander", targets: ["GestureCommander"])
    ],
    targets: [
        .executableTarget(
            name: "GestureCommander",
            path: "Sources",
            linkerSettings: [
                .unsafeFlags(["-F/System/Library/PrivateFrameworks"]),
                .linkedFramework("MultitouchSupport")
            ]
        )
    ]
)
