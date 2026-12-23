import SwiftUI

struct SetupView: View {
    @EnvironmentObject var client: LGWebOSClient

    var body: some View {
        Form {
            Section("LG webOS TV Connection") {
                TextField("TV IP Address (e.g. 192.168.1.4)", text: $client.tvIP)
                    .keyboardType(.decimalPad)
                    .autocorrectionDisabled()

                TextField("TV MAC Address (for Wake-on-LAN)", text: $client.tvMAC)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()

                Picker("Protocol Port", selection: $client.portMode) {
                    ForEach(LGPortMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
            }

            Section("Status & Pairing") {
                HStack {
                    Text("Connection")
                    Spacer()
                    Text(client.state.label)
                        .foregroundColor(client.state == .connected ? .green : .secondary)
                }

                HStack {
                    Text("Pointer Socket")
                    Spacer()
                    Text(client.pointerStatus)
                        .font(.caption)
                        .foregroundColor(client.pointerReady ? .green : .orange)
                        .multilineTextAlignment(.trailing)
                }

                Button("Connect & Pair") {
                    client.connect()
                }
                .disabled(client.tvIP.trimmingCharacters(in: .whitespaces).isEmpty)

                if client.state == .connected {
                    Button("Reconnect Pointer Socket") {
                        client.openPointerInputSocket()
                    }
                    Button("Send Test Toast to TV") {
                        client.sendToast("iPhone Remote Connected")
                    }
                    Button("Disconnect", role: .destructive) {
                        client.disconnect()
                    }
                }

                if client.savedClientKey != nil {
                    Button("Reset Saved Pairing Key", role: .destructive) {
                        client.resetPairingKey()
                    }
                }
            }

            Section("TV Settings Checklist") {
                Text("1. Ensure your iPhone and LG TV are on the same Wi-Fi network.")
                Text("2. On the TV, enable Settings → General → Devices → External Devices → TV On With Mobile (Wake-on-LAN).")
                Text("3. Enable LG Connect Apps (under Network / Mobile TV On) if present on your webOS version.")
                Text("4. On first connect, press OK/Accept on the pairing prompt shown on your TV.")
                Text("5. If you updated the app, tap Reset Saved Pairing Key once and reconnect so the TV approves pointer permissions.")
            }
            .font(.footnote)
            .foregroundColor(.secondary)
        }
    }
}
