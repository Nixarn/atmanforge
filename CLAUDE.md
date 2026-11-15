# AtmanForge

## Overview
AtmanForge is a macOS app for generating images with AI models. Users bring their own API keys (BYOK) — no backend or
subscription required. Replicate runs every model; an optional OpenAI platform key sends the GPT Image models to
OpenAI directly.

## Tech Stack
- SwiftUI, `@Observable` (not Combine/ObservableObject)
- Xcode project (not SPM-based), no external dependencies
- Swift language mode 5, deployment target macOS 15.0

**macOS only.** `SUPPORTED_PLATFORMS` in the project file still lists iOS and xrOS, but the app does not build for them
— `AppState.notifyJobCompleted` and `AtmanForgeApp` use `NSApplication`, `NSFont`, and `NSColor` without `#if os(macOS)`
guards. Some other call sites are guarded; the platform list is aspirational, not real.

## Architecture
- `AtmanForge/Models/` — `ModelRegistry` (model definitions), `GenerationJob` + `ActivityRecord` (job state and its
  on-disk form), `CanvasModel` (`AspectRatio`, `ImageResolution`), `ProjectModel`
- `AtmanForge/ViewModels/AppState.swift` — the hub. Generation params, job list, library selection, undo/redo, toasts.
  Every generation funnels through the private `runGeneration(...)`.
- `AtmanForge/Services/` — `ReplicateProvider` and `OpenAIProvider` (the `AIProvider`s), `ProjectManager` (disk I/O), `KeychainManager`,
  `ThumbnailCache`
- `AtmanForge/Views/` — sidebar (`AIGenerationPanel`) / center (Activity | Library tabs) / inspector
- `AtmanForge/Resources/Models.json` — the bundled model list

## Key Concepts

- **BYOK (Bring Your Own Keys):** Users configure their own API keys for AI providers, stored locally on-device.

- **Key storage is not the Keychain**, despite the type name `KeychainManager`. `KeychainManager.swift` imports only
  Foundation and CryptoKit — there is no `SecItem` call anywhere in the codebase. Keys are AES-GCM encrypted with a key
  derived from `SHA256(IOPlatformUUID + bundleID)` and written as a plain file. Don't describe this as Keychain storage
  in user-facing copy.

- **Models are data, not code.** `ModelRegistry` loads `Resources/Models.json`, then merges a user override from
  `Application Support/AtmanForge/Models.json` by `id` (matching id replaces, new id appends). It validates parameter
  specs and falls back to the bundled list on error. Adding a model normally means editing JSON, not Swift. Note the
  two Application Support subdirectories differ: keys live under `com.turbolynx.AtmanForge`, the model override under
  plain `AtmanForge`.

- **Size matrix.** Most models take `aspect_ratio` plus an optional `resolution`. A model can instead declare `sizeKey`
  + `sizeMatrix` (aspect ratio -> resolution -> literal value, e.g. `"16:9" -> "4K" -> "3840x2160"`) and the provider
  sends that one string under `sizeKey`. `openai/gpt-image-2` needs this: its `aspect_ratio` enum accepts *either* a
  ratio or explicit `WIDTHxHEIGHT`, and the sizes it offers are a sparse matrix — 4K exists at 16:9 and 9:16 but not at
  1:1. Hence `ModelDefinition.resolutions(for:)`, which is per-aspect-ratio, and `AppState.onAspectRatioChanged()`,
  which reclamps the resolution when the ratio changes. Models that take a separate resolution but spell it differently
  use `resolutionKey` (e.g. Seedream's `"size"`) and/or `resolutionValues` (e.g. Krea/Grok want `"1k"`, not `"1K"`).

- **Cost estimates.** `ModelDefinition.cost` (`CostSpec`, optional) holds Replicate's listed USD price per output
  image: a flat number, or `perImage` plus `byResolution` / `parameterKey` + `byParameterValue` tiers, and an
  `approximate` flag for megapixel-billed models. `AppState.runGeneration` stores `unit × imageCount` on the job as
  `estimatedCost` (persisted in `ActivityRecord`), then re-stores `unit × images actually saved` on completion and
  clears it on failure. `showCostEstimates` in Settings hides it in both the panel and Activity. Prices were read
  off replicate.com in September 2026 and will drift; they are estimates, not billing.

- **Provider routing.** `AppState.makeProvider(for:)` picks `OpenAIProvider` when the model has an `openaiModelID`
  *and* an OpenAI key is saved (`APIKey.openai`), otherwise `ReplicateProvider`. `OpenAIProvider` posts JSON to
  `/v1/images/generations`, or `/v1/images/edits` when there are reference images (sent as base64 data URLs), reusing
  the Replicate-named parameter keys from `Models.json` since they match OpenAI's. It is one blocking request with no
  server-side cancel; `cancelJob` cancels the Swift task instead. Background removal is Replicate-only.

- **Batching:** models with a `nativeBatchKey` request N images in one prediction. Models without one get N separate
  predictions, created sequentially with a user-configurable throttle delay, then polled in parallel. Partial failures
  surface as a second, failed job next to the successful one.

- **The app is sandboxed** (`ENABLE_APP_SANDBOX = YES`, verified on the built product) and signed ad-hoc with no Team
  ID. So every `applicationSupportDirectory` path above actually resolves inside
  `~/Library/Containers/com.turbolynx.AtmanForge/Data/`, *not* the user's top-level Library. Check the container when a
  file "isn't there." The lack of a stable signing identity is why the app avoids the Keychain.

- **Generations are files.** Images, thumbnails, reference images, and `.activity.json` all live under the user's chosen
  project folder — outside the container, reached through a security-scoped bookmark
  (`com.apple.security.files.bookmarks.app-scope`).

## Development
- Open `AtmanForge.xcodeproj` in Xcode to build and run.
- Command line: `xcodebuild -project AtmanForge.xcodeproj -scheme AtmanForge -configuration Debug -destination 'platform=macOS' build`
- There is no test target.

## Known dead code
The Canvas layer is unreachable from the UI. `Views/Canvas/CanvasView.swift` and `Views/Canvas/ToolbarView.swift` are
referenced by nothing, and `selectedCanvasID`, `createCanvas`/`deleteCanvas`, `CanvasTool`, `canvasZoom` and the
`zoomIn`/`zoomOut`/`zoomToFit` helpers, `CanvasManifest`, and `GenerationRecord` have no path from any view.
`AspectRatio` and `ImageResolution` live in `CanvasModel.swift` but are load-bearing — don't delete those with the rest.
