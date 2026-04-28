// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "CxxOperatorEqLinkBug",
  platforms: [.macOS(.v13)],
  targets: [
    .target(
      name: "CxxLib",
      publicHeadersPath: "include"
    ),
    .executableTarget(
      name: "CxxRepro",
      dependencies: ["CxxLib"],
      swiftSettings: [
        .interoperabilityMode(.Cxx)
      ]
    ),
  ],
  cxxLanguageStandard: .cxx20
)
