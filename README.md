# LGRemote — Native iOS SwiftUI App for LG webOS TVs

A dependency-free native iOS app (SwiftUI + `URLSessionWebSocketTask` + `Network.framework`) that replaces your LG Magic Remote over local Wi-Fi.

## What's Included

- **Auto `wss://:3001` → `ws://:3000` WebSocket connection** with scoped self-signed TLS trust for the TV's local IP address (required on modern webOS firmware).
- **One-time TV pairing & `client-key` persistence** in `UserDefaults`.
- **Pointer input socket** (`ssap://com.webos.service.networkinput/getPointerInputSocket`) for Magic Remote buttons, cursor trackpad dragging, clicks, and scrolling.
- **Discrete Power On (Wake-on-LAN) & Power Off (`ssap://system/turnOff`)** — LG webOS has no discrete SSAP Power On command, so Power On sends a UDP magic packet to your TV's MAC address.
- **Dynamic App Launcher & Input Switcher** via `listLaunchPoints` and `getExternalInputList`.
- **TV Keyboard input** (`com.webos.service.ime/insertText`, `sendEnterKey`, `deleteCharacters`).

## Verified Magic Remote Button Map

| Category | App Label | Pointer Socket Key / SSAP URI |
| --- | --- | --- |
| Settings & System | Quick Settings | `QMENU` |
| Settings & System | All Settings | `ADVANCE_SETTING` |
| Settings & System | Menu | `MENU` |
| Settings & System | Home | `HOME` |
| Settings & System | Back | `BACK` |
| Settings & System | Exit | `EXIT` |
| Settings & System | Info | `INFO` |
| Settings & System | Input Hub | `INPUT_HUB` |
| Settings & System | Screen Remote (`...`) | `SCREEN_REMOTE` |
| Settings & System | Recent Apps / My Apps | `RECENT`, `MYAPPS` |
| Navigation | D-Pad + OK / Trackpad | `UP`, `DOWN`, `LEFT`, `RIGHT`, `ENTER`, `move`, `click`, `scroll` |
| Audio | Volume / Mute | `ssap://audio/volumeUp`, `volumeDown`, `setMute`, `getVolume` |
| Live TV | Guide / List / Program | `GUIDE`, `LIST`, `PROGRAM` |
| Live TV | Dash (`-`) / Aspect Ratio | `DASH`, `ASPECT_RATIO` |
| Accessibility | Subtitles / CC, AD, SAP | `CC`, `AD`, `SAP` |
| Playback | Play / Pause / Stop / RW / FF / Rec | `ssap://media.controls/*`, `RECORD` |
| Color & Digits | R / G / Y / B, `0`–`9`, `*` | `RED`, `GREEN`, `YELLOW`, `BLUE`, `0`–`9`, `ASTERISK` |
| Power | Off / On | `ssap://system/turnOff` / Wake-on-LAN UDP magic packet |

*Note: On some webOS versions, `MENU` opens Quick Settings or Settings directly while `QMENU` / `ADVANCE_SETTING` map to Quick Settings / All Settings depending on firmware generation.*

## How to Build & Run on iPhone (Xcode on Mac)

1. Open **Xcode** on your Mac → **File → New → Project… → iOS → App**.
2. Set Product Name to `LGRemote`, Interface to **SwiftUI**, Language to **Swift**.
3. Delete the template `ContentView.swift` and `LGRemoteApp.swift`, then drag all files/folders from this `LGRemote/` folder into your project (check *Copy items if needed*).
4. In your target's **Info** tab, add the two keys from `Info.plist`:
   - `NSLocalNetworkUsageDescription` (String)
   - `NSAppTransportSecurity` → `NSAllowsLocalNetworking` = `YES` (Boolean)
5. Select your iPhone as the run destination, enable your free Apple ID under **Signing & Capabilities**, and hit **Run**.
6. On your LG TV, make sure **TV On With Mobile (Wake-on-LAN)** is enabled (and **LG Connect Apps** if shown on your firmware), then enter your TV's IP (and MAC address for Power On) in the **Setup** tab and accept the pairing prompt on the TV.
