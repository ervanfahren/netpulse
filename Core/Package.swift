// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NetpulseCore",
    platforms: [.macOS(.v15)],
    products: [.library(name: "NetpulseCore", targets: ["NetpulseCore"])],
    targets: [
        .target(name: "NetpulseCore"),
        .testTarget(name: "NetpulseCoreTests", dependencies: ["NetpulseCore"]),
    ]
)
