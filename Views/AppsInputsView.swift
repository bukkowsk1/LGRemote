import SwiftUI

struct AppsInputsView: View {
    @EnvironmentObject var client: LGWebOSClient

    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("Inputs")
                        .font(.headline)
                    Spacer()
                    Button("Refresh") {
                        client.refreshInputs()
                        client.refreshApps()
                    }
                    .font(.caption.weight(.semibold))
                }

                if client.inputs.isEmpty {
                    Text("Connect to your TV to load HDMI & external inputs.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(client.inputs) { input in
                            Button {
                                Haptics.tap(.medium)
                                client.switchInput(id: input.id)
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: input.connected ? "cable.connector.horizontal" : "cable.connector")
                                        .font(.title3)
                                        .foregroundColor(input.connected ? .green : .secondary)
                                    Text(input.label)
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(white: 0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text("Apps")
                    .font(.headline)

                if client.apps.isEmpty {
                    Text("Installed TV apps (including Stremio, IPTV, YouTube, etc.) will appear here once paired.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(client.apps) { app in
                            Button {
                                Haptics.tap(.medium)
                                client.launchApp(id: app.id)
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: "app.fill")
                                        .font(.title3)
                                        .foregroundColor(.accentColor)
                                    Text(app.title)
                                        .font(.caption.weight(.semibold))
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                }
                                .frame(maxWidth: .infinity, minHeight: 74)
                                .padding(.horizontal, 8)
                                .background(Color(white: 0.14))
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
    }
}
