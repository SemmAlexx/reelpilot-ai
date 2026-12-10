# Third-party notices

The project uses Flutter and packages resolved by `pubspec.lock`. Dependency source
trees and compiled application bundles are excluded from this repository.

| Component | Version | License |
| --- | --- | --- |
| Flutter framework and platform template portions | 3.44.5 | BSD-3-Clause |
| Shared Preferences | 2.5.5 | BSD-3-Clause |
| Cupertino Icons | 1.0.9 | MIT |
| Flutter Launcher Icons (development tool) | 0.14.4 | MIT |
| Flutter Lints (development tool) | 6.0.0 | BSD-3-Clause |
| Bundled Roboto font files from the installed Flutter SDK | SDK-supplied files | Apache-2.0 |
| Flutter Material Icons font, supplied by the SDK at build time | SDK-supplied font | CC-BY-4.0 |

The original installed dependency tree supplied 53 package/SDK license notices.
Those notices are preserved under `third_party/`; their hashes and classifications
are listed in `docs/DEPENDENCY_LICENSES.csv`. The inventory includes transitive
BSD, MIT and Apache-2.0 components and is not a substitute for the full notices.

The bundled Roboto text font preserves its SDK-supplied license in
`assets/fonts/Roboto_LICENSE.txt`. The SDK's Material Icons license is additionally
preserved in `third_party/material_icons.LICENSE.txt`. These are separate from the
53 package/SDK notices above.

The `flutter_test` and `flutter_web_plugins` SDK packages are covered by the
preserved Flutter SDK license; they do not provide separate package-local notices
in the installed SDK. The original application package uses `LICENSE.md`.

The Python backend uses the standard library and installs no third-party Python
packages. The optional AI provider is an external service with separate account,
usage and content terms; no account credentials are bundled.

The ReelPilot name, original Dart application code and custom application icon
are not assigned a new open-source license. The icon is present in the original
local project, but its authorship and external rights have not been independently
established. Publication of the code and branding requires owner approval.

Google/Apple account labels in the profile are interface placeholders and do not
imply a working integration or endorsement. Source and generated platform files
retain their existing notices. Creating or distributing signed applications
requires a separate platform, signing and license review.
