// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BudgeWorld",
    defaultLocalization: "vi",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "BudgeWorld",
            targets: ["BudgeWorld"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "BudgeWorld",
            dependencies: [],
            path: "BudgeWorld",
            exclude: ["Info.plist"],
            resources: [
                .process("Assets.xcassets")
            ]
        )
    ]
)
