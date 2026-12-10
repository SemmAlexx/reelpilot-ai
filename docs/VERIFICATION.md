# Verification of the portfolio snapshot

Checked on 2026-12-10 on the connected Mac with Flutter 3.44.5 and Dart 3.12.2.
The original dependency lockfile is unchanged. Source edits were made in a
separate copy; original Desktop project files were not modified.

| Check | Result |
| --- | --- |
| Locked dependency resolution | `flutter pub get --offline --enforce-lockfile` completed |
| Static analysis | `flutter analyze --no-pub`: no issues found |
| Flutter tests | 3 passed: home smoke test, creation-to-result flow, history settings persistence |
| Separate Flutter HTTP contract tests | 4 passed against a real controlled loopback server |
| Python backend tests | 11 passed against the actual local HTTP handler |
| Browser-target build | `flutter build web --no-pub --no-web-resources-cdn` completed |
| Android debug build | `flutter build apk --debug --no-pub` completed |
| Package advisory lookup | OSV query for 51 locked Pub package versions returned no advisories |

The HTTP tests use explicit fixtures for provider success; **no live AI call was
made**. They prove request/response handling, demo provenance, failure behavior,
required fields, request size/type validation and safe provider error handling.
They do not prove current provider availability, output quality or model behavior.

The separate Dart contract suite lives outside the default test directory and
requires an unused loopback port:

```sh
flutter test test_backend/backend_contract_test.dart \
  --dart-define=USE_BACKEND_AI=true \
  --dart-define=BACKEND_GENERATE_URL=http://127.0.0.1:42187/generate
```

Choose another unused port if necessary. The suite starts its own controlled
server on that address. Its fake `source: openai` value tests the transport field
and is not evidence of real provider output.

## Browser demo and screenshots

The screenshot walkthrough runs the compiled Flutter web app at a 390×844 viewport
in Chromium. It opens the creation screen, enters `coffee shop promo`, generates
local content and captures Home, Creation and Result. The permanent demo banner
identifies template content. These are genuine running-app browser captures,
not image-generated mockups or device screenshots.

The first visual inspection found missing text when remote fallback fonts were
unavailable. The snapshot now bundles four Roboto weights and the original
SDK-supplied license. Both the web and Android builds and the affected Flutter
tests were rerun after this change. Captures were replaced after inspection.

## Scope and limitations

The installed SDK initially lacked its `flutter_tester` executable. The standard
Flutter cache component was restored; subsequent tests completed successfully.
That environment failure is not reported as an application-test pass.

The Android artifact is a **debug build**, not a signed store release, and was
not installed on a device. The inherited Android release signing block still uses
the template debug signing configuration. Production signing, application IDs,
transport policy, privacy terms and platform permissions require separate work.
Full Xcode is unavailable on this Mac, so iOS and native macOS builds were not run.
Linux and Windows scaffolds are retained but untested.

No cloud login, history synchronization, subscriptions, video rendering or social
publishing is implemented. Backend mode is a local native-platform development
integration; production API authentication, quotas and TLS are not implemented.
Browser backend mode is not supported by the current `dart:io` client. Accessibility
conformance, a complete responsive matrix and production readiness are not claimed.

The [OSV lookup](https://api.osv.dev/v1/querybatch) covers the 51 hosted package
versions in the lockfile at query time. It is not a complete audit of Flutter,
Dart, Android/Gradle, the external service or the application itself.
