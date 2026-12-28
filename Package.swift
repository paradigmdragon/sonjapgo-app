// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SonjapgoApp",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "SonjapgoDesign", targets: ["SonjapgoDesign"]),
        .library(name: "SonjapgoPalette", targets: ["SonjapgoPalette"]),
        .executable(name: "PaletteDemo", targets: ["PaletteDemo"])
    ],
    targets: [
        .target(name: "SonjapgoDesign"),
        .target(name: "SonjapgoPalette", dependencies: ["SonjapgoDesign"]),
        .executableTarget(name: "PaletteDemo", dependencies: ["SonjapgoDesign", "SonjapgoPalette"]),
        .testTarget(name: "SonjapgoPaletteTests", dependencies: ["SonjapgoPalette"])
    ]
)
