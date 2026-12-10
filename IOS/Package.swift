// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Motivador",
    platforms: [
        .iOS(.v16),
    ],
    products: [
        .library(
            name: "Motivador",
            targets: ["Motivador"]
        ),
    ],
    targets: [
        .target(
            name: "Motivador",
            path: "Motivador",
            exclude: [
                "Info.plist",
                "PrivacyInfo.xcprivacy",
                "Assets.xcassets",
            ]
        ),
    ],
    swiftLanguageModes: [.v5]
)
