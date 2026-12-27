# Changelog

Notable changes to **Sofia — Your AI Assistant**.

## Unreleased

### Added
- **Light-First Desktop UI**: Fixed-size rectangular two-column menu-bar popover (`660×500`), draggable companion orb, animated **Simplora** SVG loader, centered Sofia mark with the smooth rounded **Simplora** `S` corner badge, and updated Light/Dark README hero logos.
- **Drive Mode & Visible Cursor**: Defaulted `mode` to `drive`, `driveConsent` to `true`, and `cursorSpeed` to `fast` so Chrome, WhatsApp, and other desktop apps respond reliably with a visible animated AI cursor.
- **Vision Verifier Fallback**: When the offline `local` decider cannot inspect pixels, `live tool check()` now falls back to streaming a concise yes/no prompt through the active vision provider (`gemini-3.5-flash-lite`).
- **History Simulated Pill**: Dry-run tasks now display a clear `Simulated` badge in both the History sidebar and detail header, paired with `Simulated ·` step labels.
- **Command Palette Footer Hints**: Added an `Esc to close` shortcut hint and live active-mode description right beside the run controls.
- **Background App Activation**: `open "App Name"` now brings launched apps to the front in **Background** mode as well as **Drive** mode.
- **Frame-Hold Diagnostics**: `Session.fresh()` now logs `frames_held`, `frame_hold`, `fresh_after`, and `newest_age` when waiting for a screen frame times out.

### Changed
- **No Countdown Timer UI**: Removed countdown rings/steppers from `ConfirmPill`, `PopoverView`, and `SettingsView`; `confirmRisky` defaults to `false`.
- **Cursor-First Interaction**: Updated `LIVE_PROMPT` to prefer cursor clicks (including right-click context menus and clearing existing search text via clear/`×`) over keyboard shortcuts.
- **Default Gemini Model**: Updated default Gemini model from deprecated `gemini-2.5-flash` to `gemini-3.5-flash-lite`.
- **Live Mode Turn Detection**: Raised default Gemini Live `silence_duration_ms` from `300 ms` to `900 ms` to avoid mid-sentence cutoffs and jittery turns.

### Fixed
- **Live Mode Hallucinations & Loops**: Added English-first, silence, echo-suppression, and duplicate-action guards (`10 s` for sends/shortcuts, `3 s` for `open`), plus `modelTurn`/`outputTranscription` caption deduplication.
- **Search Composer Guard**: Prevented `match_ax` `"search"` / `"searchbox"` lookups from clicking into chat message composers (`AXTextArea`/`AXTextField`).
- **Streaming Bubble Retype**: Preserved `bubble.start` across streaming prefix updates in `BuddyModel.say(_:)` so the typewriter animation never wipes and restarts.
- **Capture Wake Recovery**: Restarted silently stalled `SCStream` sessions on display wake/unlock when the last frame is older than `15 s`.
- **Grounder Speed & Visibility**: Reduced AX wait before visual grounding from `1.5 s` to `0.6 s` and logged grounder errors to `brain.log`.
- **Test Parity**: Updated `BrainProofTests` HMAC vectors and `OnboardingAccessibilityTests` Practice screen expectations to match the current brand and defaults.
- **Documentation**: Updated `README.md` with Light Mode hero preview, `/Applications/Sofia.app` install steps, Live mode safeguards, and WhatsApp / Screen Recording troubleshooting.
