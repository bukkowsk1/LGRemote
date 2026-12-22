import Foundation
import Network

/// Sends a Wake-on-LAN UDP magic packet to power on an LG webOS TV from standby.
/// Requires "Turn on via Wi-Fi / Mobile TV On" enabled in TV Settings.
enum WakeOnLAN {
    enum WOLError: LocalizedError {
        case invalidMAC

        var errorDescription: String? {
            "Enter a valid MAC address (e.g. AA:BB:CC:11:22:33)."
        }
    }

    static func send(macAddress: String, tvIP: String? = nil) throws {
        let cleaned = macAddress
            .replacingOccurrences(of: ":", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")
            .uppercased()

        guard cleaned.count == 12 else { throw WOLError.invalidMAC }

        var macBytes: [UInt8] = []
        var idx = cleaned.startIndex
        for _ in 0..<6 {
            let next = cleaned.index(idx, offsetBy: 2)
            guard let byte = UInt8(cleaned[idx..<next], radix: 16) else {
                throw WOLError.invalidMAC
            }
            macBytes.append(byte)
            idx = next
        }

        // Magic packet: 6 x 0xFF followed by 16 repetitions of the 6-byte MAC
        var packet = [UInt8](repeating: 0xFF, count: 6)
        for _ in 0..<16 {
            packet.append(contentsOf: macBytes)
        }
        let data = Data(packet)

        var targets = ["255.255.255.255"]
        if let ip = tvIP {
            let parts = ip.split(separator: ".")
            if parts.count == 4 {
                targets.append("\(parts[0]).\(parts[1]).\(parts[2]).255")
            }
        }

        let ports: [UInt16] = [9, 7]
        for target in targets {
            for portNum in ports {
                guard let port = NWEndpoint.Port(rawValue: portNum) else { continue }
                let connection = NWConnection(
                    host: NWEndpoint.Host(target),
                    port: port,
                    using: .udp
                )
                connection.start(queue: .global(qos: .userInitiated))
                connection.send(content: data, completion: .contentProcessed { _ in
                    connection.cancel()
                })
            }
        }
    }
}
