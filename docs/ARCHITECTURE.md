# Architecture

Flutter renders the screens and navigation. Shared Preferences stores a small
local history of generation settings and the selected UI language; it is not a
cloud account or an encrypted credentials store.

```mermaid
flowchart LR
  Form[Flutter creation form] --> Mode{Build configuration}
  Mode -->|default demo| Templates[Local Dart templates]
  Mode -->|explicit backend mode| Python[Loopback Python development server]
  Python --> Provider[External AI provider]
  Templates --> Tabs[Hook / script / caption / hashtags]
  Python --> Tabs
  Form --> History[Local generation settings]
```

The original `MockAiGenerator` contains local language, niche and tone rules.
It is retained as a demo implementation and is explicitly identified in the UI.
Backend mode uses the existing HTTP request/response contract. Its failures remain
visible and do not silently switch to templates. HTTP clients are closed on both
success and error.

The Python backend retains the existing prompt construction, Responses API calls,
quality-review and hashtag normalization logic. The portfolio copy adds loopback
binding and bounded, typed JSON request handling and removes provider response
text from diagnostic output. Live model calls were not run for this publication.

One response has this transport shape:

```json
{
  "ok": true,
  "source": "openai",
  "result": {
    "hook": "…",
    "script": "…",
    "caption": "…",
    "hashtags": "…"
  }
}
```

`source` is a transport provenance flag, not independent proof of provider output.
Controlled test fixtures must never be described as live AI verification.

The profile's sign-in and Pro affordances remain placeholders and are marked as
such. No authentication provider, subscription system, video renderer or social
publishing API is implemented in this snapshot.
