import Foundation

/// Verified LG webOS pointer-input-socket button names.
/// Sent as: "type:button\nname:<rawValue>\n\n"
enum LGButton: String, CaseIterable, Identifiable {
    // Power & System
    case home = "HOME"
    case back = "BACK"
    case exit = "EXIT"
    case menu = "MENU"
    case qMenu = "QMENU"
    case advanceSetting = "ADVANCE_SETTING"
    case info = "INFO"
    case inputHub = "INPUT_HUB"
    case myApps = "MYAPPS"
    case recent = "RECENT"
    case screenRemote = "SCREEN_REMOTE"

    // Navigation (D-Pad / Wheel)
    case up = "UP"
    case down = "DOWN"
    case left = "LEFT"
    case right = "RIGHT"
    case enter = "ENTER"

    // Volume & Audio
    case volumeUp = "VOLUMEUP"
    case volumeDown = "VOLUMEDOWN"
    case mute = "MUTE"
    case ad = "AD"
    case sap = "SAP"

    // Channels & Live TV
    case channelUp = "CHANNELUP"
    case channelDown = "CHANNELDOWN"
    case list = "LIST"
    case guide = "GUIDE"
    case dash = "DASH"
    case cc = "CC"
    case aspectRatio = "ASPECT_RATIO"
    case program = "PROGRAM"

    // Media Playback
    case play = "PLAY"
    case pause = "PAUSE"
    case stop = "STOP"
    case rewind = "REWIND"
    case fastForward = "FASTFORWARD"
    case record = "RECORD"

    // Color Buttons
    case red = "RED"
    case green = "GREEN"
    case yellow = "YELLOW"
    case blue = "BLUE"

    // Numbers & Symbols
    case num0 = "0"
    case num1 = "1"
    case num2 = "2"
    case num3 = "3"
    case num4 = "4"
    case num5 = "5"
    case num6 = "6"
    case num7 = "7"
    case num8 = "8"
    case num9 = "9"
    case asterisk = "ASTERISK"

    // Branded Shortcuts (TV support varies by model/region)
    case netflix = "NETFLIX"
    case amazon = "AMAZON"

    var id: String { rawValue }
}

struct LGLaunchPoint: Identifiable, Hashable {
    let id: String
    let title: String
    let iconURL: String?
}

struct LGExternalInput: Identifiable, Hashable {
    let id: String
    let label: String
    let connected: Bool
}

enum LGPortMode: String, CaseIterable, Identifiable {
    case auto = "Auto (3001 → 3000)"
    case wss3001 = "Secure (wss://3001)"
    case ws3000 = "Legacy (ws://3000)"

    var id: String { rawValue }
}

enum LGConnectionState: Equatable {
    case disconnected
    case connecting
    case awaitingPairing
    case connected
    case error(String)

    var label: String {
        switch self {
        case .disconnected: return "Disconnected"
        case .connecting: return "Connecting..."
        case .awaitingPairing: return "Accept prompt on TV"
        case .connected: return "Connected"
        case .error(let msg): return "Error: \(msg)"
        }
    }
}
