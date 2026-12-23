import SwiftUI

struct ContentView: View {
    @EnvironmentObject var client: LGWebOSClient
    @State private var selectedTab: Int = 0
    @State private var useTrackpad: Bool = false
    @State private var showMoreSheet: Bool = false
    @State private var showKeyboardSheet: Bool = false
    @State private var alertMessage: String?

    var body: some View {
        TabView(selection: $selectedTab) {
            remoteTab
                .tabItem {
                    Label("Remote", systemImage: "av.remote.fill")
                }
                .tag(0)

            AppsInputsView()
                .tabItem {
                    Label("Apps", systemImage: "square.grid.2x2.fill")
                }
                .tag(1)

            SetupView()
                .tabItem {
                    Label("Setup", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .sheet(isPresented: $showMoreSheet) {
            MoreButtonsSheet()
                .environmentObject(client)
        }
        .sheet(isPresented: $showKeyboardSheet) {
            KeyboardSheet()
                .environmentObject(client)
        }
        .alert("Notice", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("OK", role: .cancel) { alertMessage = nil }
        } message: {
            Text(alertMessage ?? "")
        }
        .onAppear {
            if !client.tvIP.isEmpty && client.state == .disconnected {
                client.connect()
            }
        }
    }

    private var remoteTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Status + Power row
                HStack(spacing: 12) {
                    RemoteCircleButton(
                        icon: "power",
                        label: "On",
                        tint: .green,
                        background: Color.green.opacity(0.18),
                        size: 52
                    ) {
                        if let err = client.powerOn() {
                            alertMessage = err
                        }
                    }

                    Button {
                        if client.state == .connected {
                            client.disconnect()
                        } else {
                            client.connect()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(statusColor)
                                .frame(width: 8, height: 8)
                            Text(client.state.label)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(Color(white: 0.14))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    RemoteCircleButton(
                        icon: "power",
                        label: "Off",
                        tint: .red,
                        background: Color.red.opacity(0.18),
                        size: 52
                    ) {
                        client.powerOff()
                    }
                }

                // Core Magic Remote Settings & Source Row
                HStack(spacing: 10) {
                    RemoteCircleButton(icon: "gearshape.fill", label: "Quick", size: 54) {
                        client.press(.qMenu)
                    }
                    RemoteCircleButton(icon: "slider.horizontal.3", label: "Settings", size: 54) {
                        client.press(.advanceSetting)
                    }
                    RemoteCircleButton(icon: "rectangle.connected.to.line.below", label: "Input", size: 54) {
                        client.press(.inputHub)
                    }
                    RemoteCircleButton(icon: "info.circle", label: "Info", size: 54) {
                        client.press(.info)
                    }
                    RemoteCircleButton(icon: "keyboard", label: "Type", size: 54) {
                        showKeyboardSheet = true
                    }
                }

                // D-Pad vs Magic Trackpad toggle
                Picker("Navigation Mode", selection: $useTrackpad) {
                    Text("D-Pad").tag(false)
                    Text("Trackpad").tag(true)
                }
                .pickerStyle(.segmented)

                if useTrackpad {
                    TrackpadView(
                        onMove: { dx, dy in client.movePointer(dx: dx, dy: dy) },
                        onClick: { client.clickPointer() },
                        onScroll: { dy in client.scrollPointer(dy: dy) }
                    )
                } else {
                    DPadView { btn in
                        client.press(btn)
                    }
                }

                // Back / Home / Exit / Menu Row
                HStack(spacing: 10) {
                    RemotePillButton(title: "Back", icon: "arrow.uturn.backward") {
                        client.press(.back)
                    }
                    RemotePillButton(title: "Home", icon: "house.fill") {
                        client.press(.home)
                    }
                    RemotePillButton(title: "Menu", icon: "list.bullet") {
                        client.press(.menu)
                    }
                    RemotePillButton(title: "Exit", icon: "xmark") {
                        client.press(.exit)
                    }
                }

                // Volume Rocker | Center Utilities | Channel Rocker
                HStack(spacing: 16) {
                    rocker(
                        topIcon: "plus",
                        label: client.volume > 0 ? "VOL \(client.volume)" : "VOL",
                        bottomIcon: "minus",
                        onTop: { client.volumeUp() },
                        onBottom: { client.volumeDown() }
                    )

                    VStack(spacing: 10) {
                        RemoteCircleButton(
                            icon: client.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill",
                            label: "Mute",
                            tint: client.isMuted ? .orange : .white,
                            size: 54
                        ) {
                            client.toggleMute()
                        }

                        RemoteCircleButton(
                            icon: "ellipsis.circle.fill",
                            label: "More",
                            size: 54
                        ) {
                            showMoreSheet = true
                        }
                    }

                    rocker(
                        topIcon: "chevron.up",
                        label: "CH",
                        bottomIcon: "chevron.down",
                        onTop: { client.channelUp() },
                        onBottom: { client.channelDown() }
                    )
                }

                // Media Playback Row
                HStack(spacing: 10) {
                    RemoteCircleButton(icon: "backward.fill", size: 46) {
                        client.mediaRewind()
                    }
                    RemoteCircleButton(icon: "play.fill", size: 46) {
                        client.mediaPlay()
                    }
                    RemoteCircleButton(icon: "pause.fill", size: 46) {
                        client.mediaPause()
                    }
                    RemoteCircleButton(icon: "stop.fill", size: 46) {
                        client.mediaStop()
                    }
                    RemoteCircleButton(icon: "forward.fill", size: 46) {
                        client.mediaFastForward()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    private func rocker(
        topIcon: String,
        label: String,
        bottomIcon: String,
        onTop: @escaping () -> Void,
        onBottom: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            Button {
                Haptics.tap(.light)
                onTop()
            } label: {
                Image(systemName: topIcon)
                    .font(.title3.weight(.bold))
                    .frame(width: 82, height: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)
                .frame(height: 22)

            Button {
                Haptics.tap(.light)
                onBottom()
            } label: {
                Image(systemName: bottomIcon)
                    .font(.title3.weight(.bold))
                    .frame(width: 82, height: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .foregroundColor(.white)
        .background(Color(white: 0.15))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var statusColor: Color {
        switch client.state {
        case .connected: return .green
        case .connecting, .awaitingPairing: return .yellow
        case .disconnected: return .gray
        case .error: return .red
        }
    }
}
