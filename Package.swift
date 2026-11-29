// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "wallpapper",
    platforms: [.macOS(.v12)],
    products: [
        .library(name: "WallpapperLib", targets: ["WallpapperLib"]),
        .executable(name: "wallpapper", targets: ["Wallpapper"]),
        .executable(name: "wallpapper-exif", targets: ["WallpapperExif"])
    ],
    dependencies: [],
    targets: [
        .target(name: "WallpapperLib", dependencies: []),
        .executableTarget(name: "Wallpapper", dependencies: ["WallpapperLib"]),
        .executableTarget(name: "WallpapperExif", dependencies: ["WallpapperLib"])
    ]
)
