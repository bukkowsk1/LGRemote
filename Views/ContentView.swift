import SwiftUI

struct ContentView: View {
    @EnvironmentObject var client: LGWebOSClient
    @State private var selectedTab: Int = 0
    @State private var useTrackpad: Bool = false
    @State private var showMoreSheet: Bool = false
    @State private var showKeyboardSheet: Bool = false
    @State private var isPlaying: Bool = true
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
        .tint(RemoteTheme.accent)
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
        ZStack {
            RemoteTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Status + Power row
                    HStack(spacing: 12) {
                        RemoteCircleButton(
                            icon: "power",
                            label: "On",
                            tint: Color(red: 0.25, green: 0.9, blue: 0.5),
                            background: Color.green.opacity(0.16),
                            size: 54
                        ) {
                            if let err = client.powerOn() {
                                alertMessage = err
                            }
                        }

                        Button {
                            Haptics.tap(.light)
                            if client.state == .connected {
                                client.disconnect()
                            } else {
                                client.connect()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(statusColor)
                                    .frame(width: 8, height: 8)
                                    .shadow(color: statusColor.opacity(0.8), radius: 5)
                                Text(client.state.label)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(
                                    colors: [RemoteTheme.surfaceTop, RemoteTheme.surfaceBottom],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(RemoteTheme.strokeLight, lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 3)
                        }
                        .buttonStyle(TactileButtonStyle())

                        RemoteCircleButton(
                            icon: "power",
                            label: "Off",
                            tint: Color(red: 1.0, green: 0.32, blue: 0.38),
                            background: RemoteTheme.accent.opacity(0.18),
                            size: 54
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

                        VStack(spacing: 12) {
                            RemoteCircleButton(
                                icon: client.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill",
                                label: "Mute",
                                tint: client.isMuted ? .orange : .white,
                                background: client.isMuted ? Color.orange.opacity(0.2) : nil,
                                size: 56
                            ) {
                                client.toggleMute()
                            }

                            RemoteCircleButton(
                                icon: "ellipsis.circle.fill",
                                label: "More",
                                tint: .white,
                                size: 56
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
                    HStack(spacing: 14) {
                        RemoteCircleButton(icon: "backward.fill", size: 48) {
                            client.mediaRewind()
                        }
                        RemoteCircleButton(
                            icon: "playpause.fill",
                            tint: .white,
                            background: RemoteTheme.accent,
                            size: 56
                        ) {
                            if isPlaying {
                                client.mediaPause()
                            } else {
                                client.mediaPlay()
                            }
                            isPlaying.toggle()
                        }
                        RemoteCircleButton(icon: "stop.fill", size: 48) {
                            client.mediaStop()
                            isPlaying = false
                        }
                        RemoteCircleButton(icon: "forward.fill", size: 48) {
                            client.mediaFastForward()
                        }
                    }
                    .padding(.top, 2)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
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
                    .frame(width: 88, height: 52)
                    .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())

            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundColor(.white.opacity(0.55))
                .frame(height: 22)

            Button {
                Haptics.tap(.light)
                onBottom()
            } label: {
                Image(systemName: bottomIcon)
                    .font(.title3.weight(.bold))
                    .frame(width: 88, height: 52)
                    .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())
        }
        .foregroundColor(.white)
        .background(
            LinearGradient(
                colors: [RemoteTheme.surfaceTop, RemoteTheme.surfaceBottom],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [RemoteTheme.strokeLight, RemoteTheme.strokeDark],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 6)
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
