# LGRemote

A dependency-free native iOS **SwiftUI** remote for **LG webOS TVs** over local Wi-Fi — no server, no PC left running, no ads.

## Features

- **Full LG Magic Remote button set:** Quick Settings (`QMENU`), All Settings (`ADVANCE_SETTING`), Menu, Home, Back, Exit, Info, Input Hub, Screen Remote (`...`), Live TV Guide/List/Program, CC/AD/SAP, Aspect Ratio, color keys, number pad, and media controls.
- **D-Pad & Trackpad cursor mode:** Toggle between tactile D-pad arrows/OK and a Magic Remote-style touch trackpad with click and scroll.
- **Live Volume & Mute sync**, dynamic **Apps** launcher (`listLaunchPoints`), and **HDMI Input** switcher.
- **TV Keyboard input** (`ime/insertText`, Enter, Backspace) for search fields.
- **Power On (Wake-on-LAN) & Power Off** (`ssap://system/turnOff`).
- **Auto `wss://:3001` → `ws://:3000`** connection with self-signed TLS trust scoped to local private-network hosts, plus live **Pointer Socket** status in Setup.

---

## Easiest Way to Install (No Xcode Required)

### 1. Download `LGRemote.ipa`
1. Open the **Actions** tab at the top of this repo.
2. Click the latest green **Build iOS IPA** run.
3. Scroll to **Artifacts**, download **`LGRemote-ipa`**, and unzip it to get **`LGRemote.ipa`**.

### 2. Install on iPhone with Sideloadly
1. Download **Sideloadly** from [sideloadly.io](https://sideloadly.io/).
   - *macOS Gatekeeper warning?* Click **Done**, open **System Settings → Privacy & Security → Open Anyway** (or run `xattr -cr /Applications/Sideloadly.app` in Terminal).
2. Plug your iPhone into your computer with a USB data cable, unlock it, and tap **Trust**.
   - *Tip for cable-free future refreshes (Mac):* Open **Finder → your iPhone → General →** check **Show this iPhone when on Wi-Fi** → **Apply**.
3. Open **Sideloadly**, make sure your iPhone is selected under **iDevice** (click `↻` if it doesn't show up), drag **`LGRemote.ipa`** onto the IPA box, enter your Apple ID, and click **Start**.

### 3. Enable Developer Mode & Trust on iPhone (First Time Only)
1. **Settings → Privacy & Security → Developer Mode** → turn **ON** → restart your iPhone and confirm **Turn On**.
2. **Settings → General → VPN & Device Management** → tap your Apple ID under *Developer App* → **Trust**.
3. Open **LGRemote** and allow **Local Network** access when prompted.

> **7-day signing note:** Free Apple ID signatures expire every 7 days. Re-signing refreshes the app in place without losing your saved TV IP, MAC, or pairing key. With Wi-Fi sync enabled, Sideloadly refreshes automatically whenever your computer and iPhone are awake on the same Wi-Fi — you don't need to keep your computer open all the time.

---

## Alternative Install Options

- **SideStore (zero computer after initial setup):** Install [SideStore](https://sidestore.io/) once using a computer, then sideload `LGRemote.ipa` inside SideStore so your iPhone refreshes the 7-day signature itself over Wi-Fi.
- **Xcode (if already installed on Mac):** Generate the project with `xcodegen generate` (or create a new SwiftUI iOS App target and drag in `LGRemoteApp.swift`, `Models/`, `Services/`, `Views/`, and the `Info.plist` keys), select your iPhone, sign with your Apple ID, and press **Run**.
- **Paid Apple Developer ($99/year):** Only official way to sign for 365 days without weekly refreshes.

---

## First-Time TV Pairing

1. Keep your iPhone and LG TV on the same Wi-Fi network (no VPN / Guest Wi-Fi).
2. On your LG TV, find its **IP address** and **MAC address** under **Settings → General → Network → Wi-Fi/Wired Connection → Advanced**.
3. Enable **Settings → General → Devices → External Devices → TV On With Mobile** (for Wake-on-LAN) and **LG Connect Apps** if shown on your webOS version.
4. In **LGRemote → Setup**, enter your TV's IP (e.g. `192.168.1.4`) and MAC address (optional, for the **On** button), keep **Protocol Port** on **Auto (3001 → 3000)**, tap **Connect & Pair**, and press **OK / Accept** on the TV prompt once.

---

## Magic Remote Button Map

| Category | App Label | Pointer Socket Key / SSAP URI |
| --- | --- | --- |
| Settings & System | Quick Settings / All Settings / Menu | `QMENU`, `ADVANCE_SETTING`, `MENU` |
| Navigation | Home / Back / Exit / Info / Input Hub | `HOME`, `BACK`, `EXIT`, `INFO`, `INPUT_HUB` |
| Extra Menus | Screen Remote (`...`) / Recent / My Apps | `SCREEN_REMOTE`, `RECENT`, `MYAPPS` |
| D-Pad & Cursor | Arrows + OK / Trackpad | `UP`, `DOWN`, `LEFT`, `RIGHT`, `ENTER`, `move`, `click`, `scroll` |
| Audio | Volume / Mute | `ssap://audio/volumeUp`, `volumeDown`, `setMute`, `getVolume` |
| Live TV | Guide / List / Program / Dash / Aspect | `GUIDE`, `LIST`, `PROGRAM`, `DASH`, `ASPECT_RATIO` |
| Accessibility | Subtitles / CC, Audio Desc, SAP | `CC`, `AD`, `SAP` |
| Media | Play / Pause / Stop / RW / FF / Record | `ssap://media.controls/*`, `RECORD` |
| Color & Digits | R / G / Y / B, `0`–`9`, `*` | `RED`, `GREEN`, `YELLOW`, `BLUE`, `0`–`9`, `ASTERISK` |
| Power | Off / On | `ssap://system/turnOff` / Wake-on-LAN UDP magic packet |

---

## Quick Troubleshooting

- **`Could not connect to the server`:** Double-check the TV's IP (`192.168.x.x`), make sure the TV is turned **ON**, and verify **Settings → Apps → LGRemote → Local Network** is enabled on iPhone.
- **Volume/Play/Pause work, but D-pad/Settings don't:** Check **Pointer Socket** in the **Setup** tab. Tap **Reconnect Pointer Socket**, or tap **Reset Saved Pairing Key** once and re-pair so the TV grants the `CONTROL_MOUSE_AND_KEYBOARD` permission.
- **App shows App Transport Security error:** Verify the IP address starts with `192.168.` / `10.` / `172.16–31.` (no typo).
