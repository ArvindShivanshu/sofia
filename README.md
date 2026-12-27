<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/sofia-logo-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="assets/sofia-logo-light.png">
    <img src="assets/sofia-logo-light.png" alt="Sofia" width="280">
  </picture>

  <h3>Your AI Assistant — Talk, Click, Automate.</h3>
  <p>
    <sub>Powered by <b>Simplora</b></sub>
  </p>

  <p>
    <a href="https://github.com/ArvindShivanshu/sofia/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush"><img src="https://github.com/ArvindShivanshu/sofia/actions/workflows/ci.yml/badge.svg?branch=main&amp;event=push" alt="CI on main"></a>
    <a href="LICENSE"><img src="https://img.shields.io/github/license/ArvindShivanshu/sofia" alt="License: MIT"></a>
    <img src="https://img.shields.io/badge/macOS-14%2B-0B3D91?logo=apple" alt="macOS 14+">
    <img src="https://img.shields.io/badge/Windows-preview-2563EB" alt="Windows preview">
    <img src="https://img.shields.io/badge/Linux-preview-334155" alt="Linux preview">
  </p>

  <img src="assets/sofia-app-popover-light.png" alt="Sofia Menu-Bar Popover" width="640">
</div>

---

**Sofia** is a voice-and-screen desktop AI assistant for macOS (with Linux and Windows preview clients) that works with any model — OpenAI, Anthropic, Google Gemini, OpenRouter, or local models via Ollama. Speak or type what you need, and Sofia sees your screen, plans steps, and acts safely inside your apps.

## Highlights

- **Light-First Desktop UI**: Fixed-size rectangular two-column menu-bar popover (`660×440`), draggable companion orb, animated **Simplora** SVG loader, and a centered Sofia mark with the rounded **Simplora** `S` corner badge.
- **Voice-First & Text Control**: Hold `⌃Space` from any app to speak, or open the menu-bar popover and Command Palette (`⌘`) to type instructions. Live mode includes voice/silence gating (`900 ms` pause detection) and English-first prompting to prevent spurious replies on ambient noise.
- **Quick-Action Chips & Active App Context**: One-click prompt starters (*Summarize screen*, *Draft reply*, *Find on page*) and live target app awareness.
- **Three Safety-First Modes**:
  - **Dry-run**: Plans steps and previews where Sofia would act without clicking anything (steps are explicitly labeled `Simulated ·`).
  - **Background**: Brings opened apps to the front and sends Accessibility/background events while your real pointer stays put.
  - **Drive**: Uses your real mouse and keyboard (recommended for Electron/Catalyst apps like WhatsApp); moving your mouse or pressing `Esc` twice stops everything immediately.
- **Streamlined Safety Defaults**: Everyday actions run without popping up a 3-second countdown (`confirmRisky` is off by default); safety confirmations still wait `10 s` before quitting apps, closing windows/tabs, or touching passwords, payments, and credentials.
- **Saved Workflows & Routines**: Pin and run repeatable multi-step routines in one click.
- **History Dashboard**: Track tasks completed today, average step latency, and detailed 6-stage timing (`See`, `Send`, `Think`, `Act`, `App`, `Check`).
- **On-Device Speech & Keychain Security**: Local speech-to-text models (`Parakeet v3`, `Canary 180M Flash`, `Whisper`) and API keys stored in your macOS login Keychain.

---

## Visual Tour

| Command Palette | Saved Workflows |
| :---: | :---: |
| <img src="assets/sofia-app-palette-light.png" alt="Sofia Command Palette" width="400"> | <img src="assets/sofia-app-workflows-light.png" alt="Sofia Saved Workflows" width="400"> |

| Agent Setup | Data Disclosure |
| :---: | :---: |
| <img src="assets/sofia-app-onboarding-light.png" alt="Sofia Agent Setup" width="400"> | <img src="assets/sofia-app-disclosure-light.png" alt="Sofia Data Disclosure and Private Mode" width="400"> |

| Permissions | Voice & Replies |
| :---: | :---: |
| <img src="assets/sofia-app-permissions-light.png" alt="Sofia Permissions Setup" width="400"> | <img src="assets/sofia-app-voice-light.png" alt="Sofia Voice Setup" width="400"> |

---

> **Official links**
>
> Visit [simplora.in](https://simplora.in), the only Sofia website we own. Get installers from the [Releases page](https://github.com/simplora-ai/sofia/releases).
>
> - Not ours: sofia.site, sofia.sh and look-alike repos. Do not download from them or trust them.

## Install

> **Security** — The only official downloads are on the [Releases page](https://github.com/simplora-ai/sofia/releases) and at [simplora.in](https://simplora.in/sofia/). Other repos or sites that use the Sofia name are not maintained by us. Release files are built in CI and come with `SHA256SUMS` and an SBOM. [Check your download](#check-a-download) before installing and [report a look-alike repository or site](https://github.com/simplora-ai/sofia/issues).

Download [Sofia for macOS](https://github.com/simplora-ai/sofia/releases/latest/download/Sofia-macOS.dmg), the [Windows preview](https://github.com/simplora-ai/sofia/releases/latest/download/Sofia-windows-x64.msi) or the [Linux preview](https://github.com/simplora-ai/sofia/releases/latest/download/Sofia-linux-x86_64.AppImage).

On macOS, you can also download and review the installer before running it. The installer checks the release checksum.

```bash
curl -fsSL https://simplora.in/sofia/install.sh -o install-sofia.sh
less install-sofia.sh
sh install-sofia.sh
```

### Check a download

Download `SHA256SUMS` from the same release on the releases page and save it alongside the installer. The [release workflow](.github/workflows/release.yml) also publishes the dependency list in `sofia-sbom.spdx.json`. The installers are not code signed yet with developer certificates. The macOS app is ad-hoc signed.

Run the command for your platform from the download directory. On macOS or Linux, check that the installer filename appears with `OK`.

```bash
# macOS
shasum -a 256 -c --ignore-missing SHA256SUMS
# Linux
sha256sum -c --ignore-missing SHA256SUMS
```

On Windows, compare the two hashes in PowerShell.

```powershell
(Get-FileHash Sofia-windows-x64.msi -Algorithm SHA256).Hash
Select-String -Path SHA256SUMS -Pattern Sofia-windows-x64.msi -SimpleMatch
```

If the checksum is missing or differs, stop the installation. You can also verify the macOS build provenance with the GitHub CLI.

```bash
gh attestation verify Sofia-macOS.dmg --repo simplora-ai/sofia
```

## Quick Start & Live Testing (macOS)

### Prerequisites
- macOS 14+ (Apple Silicon)
- Xcode Command Line Tools (`xcode-select --install`)
- Python 3.11+ (or [`uv`](https://docs.astral.sh/uv/))

### Build & Launch Locally

```bash
git clone https://github.com/ArvindShivanshu/sofia.git
cd sofia
make app-debug
rm -rf /Applications/Sofia.app && ditto app/build/Sofia.app /Applications/Sofia.app
open /Applications/Sofia.app
```

> **Tip:** To try Sofia immediately without an API key, select the built-in **Demo** model during onboarding or run:
> ```bash
> make demo    # scripted dry-run in terminal
> make doctor  # check permissions & readiness
> ```

### Granting macOS Permissions
When `Sofia.app` launches for the first time, grant these permissions to **Sofia** (not Terminal/IDE) in **System Settings → Privacy & Security**:
1. **Screen & System Audio Recording** (reopen Sofia when prompted)
2. **Accessibility**
3. **Microphone**

### Troubleshooting
- **`waiting for a fresh frame`**: Toggle **Sofia** off and back on in **System Settings → Privacy & Security → Screen & System Audio Recording**, then quit and reopen `/Applications/Sofia.app`. Check `~/Library/Logs/Sofia/brain.log` for the `fresh() timed out:` diagnostic line.
- **Clicks fail inside WhatsApp / web-backed apps**: **Background** mode uses Accessibility/synthetic events, which some Catalyst or Electron apps ignore. Enable **Settings → Safety → Allow Drive mode** and switch to **Drive** so clicks and typing use your real mouse and keyboard.

---

## Architecture

| Component | Path | Purpose |
| :--- | :--- | :--- |
| **macOS App** | [`app/Sources/SofiaApp`](app/Sources/SofiaApp) | SwiftUI menu-bar popover, Command Palette, Workflows, History, Settings, Onboarding |
| **macOS Client & Overlay** | [`app/Sources/SofiaClient`](app/Sources/SofiaClient) | ScreenCaptureKit, Accessibility, audio capture, floating companion & `SimploraLoader` |
| **Core Protocol & Safety** | [`app/Sources/SofiaCore`](app/Sources/SofiaCore) | Wire protocol, safety gates, shortcuts, model catalog |
| **Python Brain** | [`src/sofia`](src/sofia) | Planner/decider orchestration, provider adapters, local STT, memory (`~/.sofia`) |
| **Linux & Windows Clients** | [`clients/`](clients) | Rust preview clients (`sofia-linux`, `sofia-windows`, `sofia-gate`) |

---

## Development & Tests

```bash
# Build & test macOS Swift package
cd app && swift build && swift test

# Render all UI screenshots (Light & Dark)
app/.build/debug/SofiaApp --render-onboarding .scratch/ui-shots

# Run Python tests & schema checks
make ci-schema
make ci-python
```

---

<details>
<summary><b>All 37 UI Screenshots (Light & Dark Modes)</b></summary>

<p align="center">
  <img src="assets/screenshots/sofia-icon-512.png" alt="Sofia App Icon" width="120">
</p>

| Screen | Light | Dark |
| :--- | :---: | :---: |
| **Menu-Bar Popover** | <img src="assets/screenshots/app-popover-light.png" width="320"> | <img src="assets/screenshots/app-popover-dark.png" width="320"> |
| **Command Palette** | <img src="assets/screenshots/app-palette-light.png" width="320"> | <img src="assets/screenshots/app-palette-dark.png" width="320"> |
| **Saved Workflows** | <img src="assets/screenshots/app-workflows-light.png" width="320"> | <img src="assets/screenshots/app-workflows-dark.png" width="320"> |
| **Onboarding: Agent** | <img src="assets/screenshots/1-agent-light.png" width="320"> | <img src="assets/screenshots/1-agent-dark.png" width="320"> |
| **Onboarding: ChatGPT** | <img src="assets/screenshots/1-agent-chatgpt-light.png" width="320"> | <img src="assets/screenshots/1-agent-chatgpt-dark.png" width="320"> |
| **Onboarding: Checking** | <img src="assets/screenshots/1-agent-checking-light.png" width="320"> | <img src="assets/screenshots/1-agent-checking-dark.png" width="320"> |
| **Onboarding: Manual Key** | <img src="assets/screenshots/1-agent-manual-light.png" width="320"> | <img src="assets/screenshots/1-agent-manual-dark.png" width="320"> |
| **Data Disclosure** | <img src="assets/screenshots/1-share-light.png" width="320"> | <img src="assets/screenshots/1-share-dark.png" width="320"> |
| **Private Mode** | <img src="assets/screenshots/1-share-private-light.png" width="320"> | <img src="assets/screenshots/1-share-private-dark.png" width="320"> |
| **Permissions** | <img src="assets/screenshots/2-permissions-light.png" width="320"> | <img src="assets/screenshots/2-permissions-dark.png" width="320"> |
| **Permissions (All)** | <img src="assets/screenshots/2-permissions-all-light.png" width="320"> | <img src="assets/screenshots/2-permissions-all-dark.png" width="320"> |
| **Permissions (None)** | <img src="assets/screenshots/2-permissions-none-light.png" width="320"> | <img src="assets/screenshots/2-permissions-none-dark.png" width="320"> |
| **Voice Setup** | <img src="assets/screenshots/3-voice-light.png" width="320"> | <img src="assets/screenshots/3-voice-dark.png" width="320"> |
| **Voice Downloading** | <img src="assets/screenshots/3-voice-downloading-light.png" width="320"> | <img src="assets/screenshots/3-voice-downloading-dark.png" width="320"> |
| **Voice Ready** | <img src="assets/screenshots/3-voice-ready-light.png" width="320"> | <img src="assets/screenshots/3-voice-ready-dark.png" width="320"> |
| **Practice Sandbox** | <img src="assets/screenshots/4-practice-light.png" width="320"> | <img src="assets/screenshots/4-practice-dark.png" width="320"> |
| **Practice Typing** | <img src="assets/screenshots/4-practice-typing-light.png" width="320"> | <img src="assets/screenshots/4-practice-typing-dark.png" width="320"> |
| **Practice Done** | <img src="assets/screenshots/4-practice-done-light.png" width="320"> | <img src="assets/screenshots/4-practice-done-dark.png" width="320"> |

</details>

---

## License

[MIT](LICENSE) · [Changelog](CHANGELOG.md)
