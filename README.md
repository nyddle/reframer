# Reframer

A super simple macOS menu bar app that reformulates and checks any selected text from any app, powered by Claude.

## How It Works

1. Select text in **any** app
2. Press **⌘⇧R** (or click "Reframe Selected Text" in the menu bar)
3. Review the AI-improved text in the popup
4. Click **Accept & Replace** (⌘↩) to swap it in, or **Copy** (⌘C) to clipboard

## Modes

| Mode | What it does |
|------|-------------|
| Fix Grammar & Spelling | Fixes errors, changes nothing else |
| Rewrite / Improve | Rewrites for clarity and style |
| Simplify | Makes it easy to understand |
| Make Formal | Professional tone |
| Make Casual | Friendly tone |
| Shorten | Condenses to key points |
| Expand | Adds detail and explanation |

Switch modes from the menu bar icon.

## Build & Run

Requires **macOS 13+** and **Xcode 15+** (or Swift 5.9+).

```bash
# Clone and build
git clone https://github.com/nyddle/reframer.git
cd reframer
swift build -c release

# Run
.build/release/Reframer
```

Or open `Package.swift` in Xcode and hit Run.

## Setup

1. Launch Reframer — it appears as a 📝 icon in your menu bar
2. Open **Settings** (⌘,) and paste your [Anthropic API key](https://console.anthropic.com/)
3. Grant **Accessibility** permissions when prompted (System Settings → Privacy & Security → Accessibility)
4. Select text anywhere and press **⌘⇧R**

## Permissions

Reframer needs two macOS permissions:

- **Accessibility** — to read and replace selected text in other apps (via simulated ⌘C / ⌘V)
- **Outgoing network** — to call the Claude API

## Tech Stack

- Swift + SwiftUI (no dependencies!)
- Claude API (direct HTTP, no SDK needed)
- Swift Package Manager
- ~300 lines of code

## License

MIT
