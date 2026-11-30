# Installing Control on iPhone — sign it with your own Apple account

Control for iPhone is distributed as an **unsigned IPA**. There is no
shared certificate and no certificate pool: you sign your own copy with
your own Apple ID, on your own phone. Your Apple ID and password never
leave your device/computer.

## Option A — SideStore (no computer after setup)

1. Install SideStore: follow https://sidestore.io — setup needs a
   computer once to create a pairing file.
2. Download `Control-unsigned.ipa` in Safari on the iPhone.
3. Open SideStore → My Apps → + → pick the IPA.
4. Sign in with your Apple ID when SideStore asks. Control installs.
5. Free Apple ID signing lasts **7 days** and allows **3 sideloaded
   apps**. Open SideStore weekly and tap Refresh All — do it before
   expiry to keep your data. A paid Apple Developer account ($99/yr)
   raises signing to 1 year.

## Option B — AltStore (computer on the same Wi-Fi)

1. Install AltServer on a Mac/PC and AltStore on the iPhone
   (https://altstore.io), pair once.
2. In AltStore → My Apps → + → pick `Control-unsigned.ipa`.
3. Sign in with your Apple ID. AltStore refreshes the 7-day signature
   automatically while AltServer is running on the same network.

## Option C — Sideloadly (one-shot from a computer)

1. Install Sideloadly on macOS/Windows.
2. Connect the iPhone, sign in with your Apple ID, drop in the IPA.
3. On the phone: Settings → General → VPN & Device Management → trust
   your Apple ID's developer profile.
4. Re-run before the 7-day expiry to keep the app working.

## Honest limits of free self-signing

- The app stops opening after 7 days until re-signed (data is kept if
  you refresh before/after; refresh before expiry is safest).
- Max 3 sideloaded apps per free Apple ID.
- Special entitlements (VPN/DNS filter, push, app groups) need a paid
  developer account to provision; the free-signed build runs without
  them. The DNS filter can still be applied separately with a DNS
  configuration profile.
- Use a secondary Apple ID for signing if you prefer not to use your
  main one.
