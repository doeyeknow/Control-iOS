# Control for iPhone

Companion app for Control Launcher. iOS has no launcher API, so this
carries Control's identity, relay chat, and browser — not the Android
home screen, ring, or energy management.

- Identity: Ed25519 keypair generated on-device, stored in the Keychain.
  Same relay protocol v1 as Android (relay.eyeknow.app).
- Distribution: unsigned IPA; each user signs with their own Apple
  account (see SIGNING.md). No shared/pooled certificates.
- Build: GitHub Actions on macOS (`.github/workflows/build-unsigned-ipa.yml`)
  produces `Control-unsigned.ipa`. This Linux workspace cannot compile
  or sign iOS builds; the CI macOS runner does.

Status: v0.1 scaffold — identity, relay registration/channel list,
open-channel text, browser, and unsigned script modules. Scripts run
interpreted (JavaScriptCore) inside the signed app with a narrow,
capability-gated `control` API (log, module prefs, homepage, toast);
modules carry a manifest (id, name, version, capabilities, script) and
persist on-device. iOS cannot execute unsigned native code, so modules
are scripts, never native binaries — this emulates Control's module
runtime, not iOS's.
Walkie audio, private-channel crypto, contact exchange, and calls are
next.
