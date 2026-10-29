// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "karte_variables",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "karte-variables", targets: ["karte_variables"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        // NOTE: Choose a tag whose bundled module versions match the podspec's pins (`= x.y.z`).
        // NOTE: Use `exact:` to fix the SDK tag and prevent automatic upgrades during dependency resolution.
        .package(url: "https://github.com/plaidev/karte-ios-sdk", exact: "2.38.0")
    ],
    targets: [
        .target(
            name: "karte_variables",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "KarteVariables", package: "karte-ios-sdk")
            ]
        )
    ]
)
