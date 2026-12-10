# ReelPilot AI — Flutter Content Planning Prototype

A Flutter application for planning short-form video content: choose a topic,
platform, style and duration, then review a hook, script, caption and hashtags.
This is a portfolio snapshot of an existing development project.

**The default build is an explicitly labeled offline demo.** It uses local
templates, requires no API key and makes no AI-provider calls. The existing Python
backend integration is included separately; live model output is not claimed as
verified in this snapshot.

| Home | Creation form | Local template result |
| --- | --- | --- |
| ![Home in the Flutter web demo](docs/images/home-web-demo.png) | ![Creation form in the Flutter web demo](docs/images/create-web-demo.png) | ![Local template result in the Flutter web demo](docs/images/result-web-demo.png) |

These are real captures of the Flutter **web demo**, not Android/iOS device captures.

## Implemented

- Home, creation, result, history and profile screens with a shared dark UI.
- Reels, TikTok and Shorts content settings, niches, durations and style selection.
- Hook, script, caption and hashtag tabs with clipboard actions.
- Local history of generation settings, duplicate detection, deletion and clearing.
- English, Ukrainian and Russian application text with a saved language preference.
- A configurable Flutter-to-Python HTTP boundary for the existing AI integration.
- Explicit demo provenance and visible backend failures.

History stores the generation **settings**, rather than immutable copies of model
responses. Reopening a history item generates content again from those settings.
Sign-in, account synchronization and Pro controls are presentation-only placeholders.
This application does not render or publish videos, process payments, or provide
working Google/Apple authentication. There is no Firebase integration in this snapshot.

## Run the local demo

The source lockfile uses Flutter 3.44.5 / Dart 3.12.2. Install a compatible Flutter
SDK and the platform tooling for your chosen target.

```sh
flutter pub get --enforce-lockfile
flutter run
```

The demo banner stays visible across routes. No backend is needed. Use the
creation form with a sample topic such as `coffee shop promo`, generate a local
template, inspect each result tab and copy a section. See the
[demo walkthrough](docs/DEMO.md) and [verification notes](docs/VERIFICATION.md)
for what was actually checked and how demonstration captures were produced.

For the browser demonstration, use `flutter run -d chrome`. Roboto text fonts are
bundled with the app so the demo does not need a font CDN.

## Optional backend mode

`backend/server.py` uses only Python's standard library. The legacy JavaScript
mock server and private `.env` from the original project are excluded.

```sh
cp backend/.env.example backend/.env
# Configure your own API key only in backend/.env, then:
python3 backend/server.py
```

The development server binds to `127.0.0.1:8787` by default. It is not a production
API and has no user authentication, quotas or TLS. Do not expose it publicly.
The AI path can perform generation, quality review and optional hashtag repair;
one user action can therefore make multiple billable provider requests.

For the Android emulator:

```sh
flutter run --dart-define=USE_BACKEND_AI=true \
  --dart-define=BACKEND_GENERATE_URL=http://10.0.2.2:8787/generate
```

For a native target on the same computer, configure the URL as
`http://127.0.0.1:8787/generate` instead. Platform network permissions and transport
policies still apply. Backend mode currently uses `dart:io` and targets native
Flutter platforms; browser demonstrations cover offline mode only.

Never put provider keys in Dart source, `--dart-define`, screenshots or Git.
Missing keys and provider errors return an error; they are not replaced by an
unlabeled local result.

## Repository map

| Location | Purpose |
| --- | --- |
| `lib/app/` | Application shell, shared text and language preference |
| `lib/screens/` | Creation flow, result tabs, local history and profile preview |
| `lib/services/ai_generator_service.dart` | Offline templates and optional backend client |
| `lib/widgets/` | Shared visual components |
| `backend/server.py` | Existing Responses API integration and response validation |
| `test/`, `backend/tests/` | UI, persistence and controlled backend checks |
| Platform directories | Existing Flutter platform scaffolding |

## Check the snapshot

```sh
flutter analyze
flutter test
python3 -m unittest discover -s backend/tests -v
```

See [architecture](docs/ARCHITECTURE.md), [verification scope](docs/VERIFICATION.md)
and [third-party notices](THIRD_PARTY_NOTICES.md). Platform scaffolding does not
establish that every native target has been built or tested. Signing, store
submission, production service operation and a complete accessibility audit are
outside this portfolio snapshot.

No project-wide open-source license has been selected. Original application code,
branding and artwork remain subject to [the license status](LICENSE.md).
