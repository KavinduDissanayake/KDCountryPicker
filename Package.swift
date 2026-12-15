// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "KDCountryPicker",
    platforms: [
        .macOS(.v12), .iOS(.v15), .tvOS(.v15)
    ],
    products: [
        .library(
            name: "KDCountryPicker",
            targets: ["KDCountryPicker"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "KDCountryPicker",
            dependencies: [],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .testTarget(
            name: "KDCountryPickerTests",
            dependencies: ["KDCountryPicker"]
        )
    ]
)
