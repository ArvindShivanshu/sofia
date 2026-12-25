# Changelog

Notable changes to **Sofia — Your AI Assistant**.

## Unreleased

### Added
- **Light-First Desktop UI**: Fixed-size rectangular two-column menu-bar popover (`660×440`), draggable companion orb, animated **Simplora** SVG loader, and a centered Sofia mark with the smooth rounded **Simplora** `S` corner badge.
- **History Simulated Pill**: Dry-run tasks now display a clear `Simulated` badge in both the History sidebar and detail header, paired with `Simulated ·` step labels.
- **Command Palette Footer Hints**: Added an `Esc to close` shortcut hint and live active-mode description right beside the run controls.
- **Background App Activation**: `open "App Name"` now brings launched apps to the front in **Background** mode as well as **Drive** mode.
- **Frame-Hold Diagnostics**: `Session.fresh()` now logs `frames_held`, `frame_hold`, `fresh_after`, and `newest_age` when waiting for a screen frame times out.

### Changed
- **Safety Defaults**: `confirmRisky` now defaults to `false` so everyday actions run without a 3-second popup; confirmations that *do* appear default to a `10 s` countdown instead of `3 s`.
- **Live Mode Turn Detection**: Raised default Gemini Live `silence_duration_ms` from `300 ms` to `900 ms` to avoid mid-sentence cutoffs and jittery turns.

### Fixed
- **Live Mode Hallucinations**: Added English-first, ambient-silence, and tool-confirmation rules to `LIVE_PROMPT` and gated continuous silence/noise in `LiveAgent._audio()`.
- **Test Parity**: Updated `BrainProofTests` HMAC vectors and `OnboardingAccessibilityTests` Practice screen expectations to match the current brand and defaults.
- **Documentation**: Updated `README.md` with `/Applications/Sofia.app` install steps, Live mode safeguards, and WhatsApp / Screen Recording troubleshooting.
