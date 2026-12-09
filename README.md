# AtmanForge

Hey, I'm the creator of AtmanForge. With most text being LLM generated these days I wanted a personal line to start off the read me with. I created this project as I noticed I really only use a few image models when creating assets so I wanted a cheap, fast and convenient way to access the models. And it was a ton of fun to build! All code in Claude Code, Opus 4.5. Hope you find it useful!

**Open source AI image generation app for macOS.**

Generate stunning images with state-of-the-art AI models. Bring your own API keys — no subscription, no backend, complete privacy.

[![Website](https://img.shields.io/badge/Website-atmanforge.com-blue)](https://atmanforge.com)
![macOS](https://img.shields.io/badge/macOS-15.0+-blue?logo=apple)
![License](https://img.shields.io/badge/license-MIT-green)
![Swift](https://img.shields.io/badge/Swift-5-orange?logo=swift)

## Features

- **Multiple AI Models** — Gemini, GPT Image, Qwen, Z-Image, and FLUX.2. Switch between them instantly.
- **Custom Models** — The model list is plain JSON. Add models or tweak parameters yourself, no rebuild required.
- **Cost Estimates** — See what a generation will cost before you run it, and what each one cost afterwards. Can be turned off in Settings.
- **Bring Your Own Keys** — Use your own Replicate and/or OpenAI API key, encrypted on-device and never sent anywhere but that provider.
- **Reference Images** — Guide AI generation with reference images. Sketch directly on them.
- **Background Removal** — One-click background removal powered by [bria/remove-background](https://replicate.com/bria/remove-background).
- **Project Organization** — Keep generations organized with full metadata and activity history.
- **Privacy First** — Everything runs locally. Your data never touches our servers.

## Requirements

- macOS 15.0 or later
- Xcode 16.0 or later (for building)
- A [Replicate](https://replicate.com) API key, which runs every model — and/or an [OpenAI](https://platform.openai.com/api-keys) API key, which runs the GPT Image models directly

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/Nixarn/atmanforge.git
cd atmanforge
```

### 2. Open in Xcode

```bash
open AtmanForge.xcodeproj
```

### 3. Build and run

Select your target device and press `⌘R` to build and run.

### 4. Add your API key(s)

1. Open AtmanForge
2. Go to **Settings** (⌘,)
3. Enter your [Replicate API key](https://replicate.com/account/api-tokens), your [OpenAI API key](https://platform.openai.com/api-keys), or both

## Supported Models

AtmanForge reaches every model through [Replicate](https://replicate.com) with your Replicate API key. If you also
save an OpenAI API key, the GPT Image models are sent straight to OpenAI's Images API instead and billed by OpenAI;
remove the OpenAI key in Settings to route them through Replicate again. Background removal always uses Replicate.
An OpenAI key alone is enough if the GPT Image models are the only ones you use (background removal aside). OpenAI may require [organization verification](https://platform.openai.com/settings/organization/general) before a
key can use its image models.

| Model | Replicate model | Reference images | Price per image* | Notes |
|-------|-----------------|------------------|------------------|-------|
| Gemini 2.5 | `google/nano-banana` | up to 6 | $0.039 | |
| Gemini 3.0 Pro | `google/nano-banana-pro` | up to 14 | $0.15 (1K/2K), $0.30 (4K) | 1K / 2K / 4K output |
| Nano Banana 2.1 | `google/nano-banana-2.1` | up to 14 | $0.0336 (1K), $0.0504 (2K), $0.1134 (4K) | 1K / 2K / 4K output; widest aspect range (1:8 → 8:1); optional Google Search / Image Search grounding |
| Nano Banana 3 | `google/nano-banana-3` | up to 14 | $0.0336 (1K), $0.0504 (2K), $0.1134 (4K), $0.3402 (8K) | 1K / 2K / 4K / 8K output; native transparent backgrounds and subject cutouts; thinking level control |
| GPT Image 1.5 | `openai/gpt-image-1.5` | up to 10 | $0.013 – $0.136 by quality | Quality, background, input fidelity; batches server-side |
| GPT Image 2 | `openai/gpt-image-2` | up to 10 | $0.012 – $0.128 by quality | Quality, background incl. transparent; batches server-side |
| GPT Image 2.5 Sunburst | `openai/gpt-image-2.5-sunburst` | up to 10 | $0.012 – $0.50 by quality | OpenAI's most capable; adds `xhigh` and `max` quality |
| GPT Image 2.5 Flare | `openai/gpt-image-2.5-flare` | up to 10 | $0.012 – $0.50 by quality | OpenAI's fastest; same controls as Sunburst |
| GPT Image 2.6 Sunburst | `openai/gpt-image-2.6-sunburst` | up to 10 | no estimate yet | Adds a complexity control |
| GPT Image 2.6 Flare | `openai/gpt-image-2.6-flare` | up to 10 | $0.05 – $0.50 by quality | Adds a complexity control |
| Qwen Image | `qwen/qwen-image` | 1 | $0.025 | |
| Qwen Image 2512 | `qwen/qwen-image-2512` | 1 | $0.02 | |
| Z-Image Turbo | `prunaai/z-image-turbo` | 1 | ~$0.005 | Billed by output megapixels |
| FLUX.2 Pro | `black-forest-labs/flux-2-pro` | 1 | ~$0.03 | Prompt strength control; billed per run plus megapixels |
| FLUX.2 Max | `black-forest-labs/flux-2-max` | 1 | ~$0.07 | Prompt strength control; billed per run plus megapixels |
| Remove Background | `bria/remove-background` | — | $0.018 | Background removal, not text-to-image |

\* Replicate's listed prices as of September 2026. The app multiplies the per-image price by the number of images
and shows the total next to the Generate button and on each Activity entry. Prices marked `~` depend on the output
size, which the app can't know in advance. These are estimates — your Replicate billing page is the source of truth.
Models sent to OpenAI directly are billed by OpenAI per token, so the figure is rougher still for those.
Turn them off under **Settings → Generation → Show cost estimates**.

Any model can be hidden from the picker under **Settings → Models**.

*More models and providers coming soon!*

## Custom Models

The model list ships as a JSON file (`AtmanForge/Resources/Models.json`) rather than being hardcoded, so you can add
models or change their parameters without touching Swift.

Open **Settings → Custom Models File → Edit File**. That copies the bundled list to:

```
~/Library/Containers/com.turbolynx.AtmanForge/Data/Library/Application Support/AtmanForge/Models.json
```

and opens it in your default editor. Hit **Reload** to pick up your changes. AtmanForge is sandboxed, so that file
lives inside the app's container rather than in your top-level Library — use **Reveal in Finder** to get there instead
of navigating by hand.

Your file is merged over the bundled one **by `id`**: an entry whose `id` matches a bundled model replaces it, and an
entry with a new `id` is appended. Bundled models you don't mention are left alone. If your file fails to parse or
validate, the app falls back to the bundled list and shows the error in Settings. **Revert to Bundled…** deletes your
copy.

### Model fields

| Field | Type | Notes |
|-------|------|-------|
| `id` | string | Unique. Also what a saved generation records, so avoid renaming ids you've already used. |
| `displayName` | string | Shown in the model picker |
| `kind` | `"generation"` or `"background-removal"` | Only one background-removal model is used |
| `replicateModelID` | string | e.g. `"owner/model-name"` |
| `openaiModelID` | string | Optional. The model's id on OpenAI's API, e.g. `"gpt-image-2"`. When set and an OpenAI key is saved, the model is called on OpenAI directly: `quality`, `background` and other parameters are sent under the same keys, the image count as `n`, and the size as `WIDTHxHEIGHT` |
| `aspectRatios` | array of strings | Must be non-empty. From `8:1` down to `1:8` |
| `resolutions` | array of strings | `"512"`, `"1K"`, `"2K"`, `"3K"`, `"4K"`, `"8K"`. Empty means the model has no resolution control |
| `maxImages` | integer ≥ 1 | Upper bound on the image-count stepper |
| `nativeBatchKey` | string or `null` | Input key for server-side batching. `null` means the app fires N separate predictions, spaced by the delay in Settings |
| `maxReferenceImages` | integer ≥ 0 | `0` disables reference images |
| `referenceKey` | `{ "name": …, "kind": "single" \| "array" }` | Which input key reference images go into |
| `staticInputs` | object | Literal values always sent with the request, e.g. `{ "output_format": "png" }` |
| `parameters` | array | User-facing controls, see below |
| `visibleByDefault` | bool | Omit (or `true`) to show the model in a fresh install's picker. `false` starts it hidden, still switchable under **Settings → Models** |
| `cost` | number or object | Price per output image in USD, see below. Omit and the app shows no estimate for this model |

All fields except `openaiModelID`, `nativeBatchKey`, `referenceKey`, `visibleByDefault`, and `cost` must be present — arrays and objects may be empty, but not omitted.

Out of the box the picker shows Gemini 3.0 Pro, Nano Banana 2.1, Nano Banana 3, GPT Image 2, GPT Image 2.5 Sunburst, and GPT Image
2.5 Flare; the rest ship hidden. Once you change any toggle in **Settings → Models**, your choice sticks and these
defaults no longer apply.

### Cost

A flat price is just a number:

```json
"cost": 0.039
```

When the price depends on the resolution or on a parameter, use an object. `perImage` is the fallback; tiers override
it, and a parameter tier wins over a resolution tier:

```json
"cost": { "perImage": 0.15, "byResolution": { "1K": 0.15, "2K": 0.15, "4K": 0.30 } }

"cost": { "perImage": 0.128, "parameterKey": "quality",
          "byParameterValue": { "auto": 0.128, "high": 0.128, "medium": 0.047, "low": 0.012 } }
```

`byResolution` keys must appear in `resolutions`, and `byParameterValue` keys must be options of the `parameterKey`
picker. Set `"approximate": true` when the real bill depends on something the app can't see, such as output
megapixels; the estimate is then shown with a `~`.

### Parameter controls

Each entry in `parameters` needs `key`, `label`, `control`, and `default`:

```json
{ "key": "quality", "label": "Quality", "control": "picker",
  "options": ["high", "medium", "low"], "default": "medium" }
```

- `picker` — requires non-empty `options`; `default` must be a string listed in `options`
- `slider` — requires `min` and `max` (with `min` < `max`), optional `step`; `default` must be a number in range
- `toggle` — `default` must be `true` or `false`

## Architecture

```
AtmanForge/
├── Models/           # Data models (Project, Canvas, GenerationJob, ModelRegistry)
├── ViewModels/       # App state and business logic
├── Views/            # SwiftUI views
│   ├── Canvas/       # Activity and library views
│   ├── Components/   # Reusable components
│   ├── Inspector/    # Side panel views
│   ├── Settings/     # Settings view
│   └── Sidebar/      # Generation sidebar
├── Resources/        # Models.json — the bundled model list
└── Services/         # API providers and managers
```

## Privacy

AtmanForge is designed with privacy in mind:

- **Local Storage** — All images and project data are stored locally on your Mac
- **Encrypted Keys** — Your API keys are encrypted at rest and tied to your machine, never stored in plain text
- **No Telemetry** — We don't collect any usage data or analytics
- **Direct API Calls** — Requests go directly to AI providers, no middleman servers

### How your API keys are stored

AtmanForge is sandboxed but signed ad-hoc, with no Apple Developer Team ID. Keychain access depends on a stable
signing identity, so the app stores its keys itself instead: encrypted with AES-GCM and written inside its own sandbox
container.

```
~/Library/Containers/com.turbolynx.AtmanForge/Data/Library/Application Support/com.turbolynx.AtmanForge/replicate_api_key
```

An OpenAI key is stored the same way, next to it, as `openai_api_key`.

The encryption key is derived from your Mac's hardware UUID, so the file is useless if copied to another machine, and
the sandbox container keeps other sandboxed apps out of it. This is not Keychain-grade protection, though: a
non-sandboxed process running under your user account can read the file and re-derive the key, since a hardware UUID
isn't a secret. That's the tradeoff for shipping without a signed developer build. If you'd rather not take it, revoke
the key at [replicate.com](https://replicate.com/account/api-tokens) or
[platform.openai.com](https://platform.openai.com/api-keys) when you're done.

## Contributing

Contributions are welcome! Feel free to:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

## Credits

Built with ♥ by [Turbo Lynx Oy](https://github.com/Nixarn)

---

**AtmanForge** — Create with AI, on your terms.
