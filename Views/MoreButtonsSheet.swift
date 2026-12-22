import SwiftUI

struct MoreButtonsSheet: View {
    @EnvironmentObject var client: LGWebOSClient
    @Environment(\.dismiss) private var dismiss

    private let numberRows: [[(String, LGButton)]] = [
        [("1", .num1), ("2", .num2), ("3", .num3)],
        [("4", .num4), ("5", .num5), ("6", .num6)],
        [("7", .num7), ("8", .num8), ("9", .num9)],
        [("*", .asterisk), ("0", .num0), ("-", .dash)]
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    sectionTitle("Settings & System")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        RemotePillButton(title: "Quick Settings", icon: "gearshape") {
                            client.press(.qMenu)
                        }
                        RemotePillButton(title: "All Settings", icon: "slider.horizontal.3") {
                            client.press(.advanceSetting)
                        }
                        RemotePillButton(title: "Menu", icon: "list.bullet") {
                            client.press(.menu)
                        }
                        RemotePillButton(title: "Info", icon: "info.circle") {
                            client.press(.info)
                        }
                        RemotePillButton(title: "Screen Remote", icon: "ellipsis.circle") {
                            client.press(.screenRemote)
                        }
                        RemotePillButton(title: "Recent Apps", icon: "clock.arrow.circlepath") {
                            client.press(.recent)
                        }
                        RemotePillButton(title: "My Apps", icon: "square.grid.2x2") {
                            client.press(.myApps)
                        }
                        RemotePillButton(title: "Input Hub", icon: "rectangle.connected.to.line.below") {
                            client.press(.inputHub)
                        }
                    }

                    sectionTitle("Live TV, Subtitles & Audio")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        RemotePillButton(title: "TV Guide", icon: "calendar") {
                            client.press(.guide)
                        }
                        RemotePillButton(title: "Channel List", icon: "list.number") {
                            client.press(.list)
                        }
                        RemotePillButton(title: "Program", icon: "tv") {
                            client.press(.program)
                        }
                        RemotePillButton(title: "Aspect Ratio", icon: "aspectratio") {
                            client.press(.aspectRatio)
                        }
                        RemotePillButton(title: "Subtitles / CC", icon: "captions.bubble") {
                            client.press(.cc)
                        }
                        RemotePillButton(title: "Audio Desc (AD)", icon: "waveform") {
                            client.press(.ad)
                        }
                        RemotePillButton(title: "SAP Audio", icon: "speaker.wave.2") {
                            client.press(.sap)
                        }
                        RemotePillButton(title: "Record", icon: "record.circle", tint: .red) {
                            client.press(.record)
                        }
                    }

                    sectionTitle("Color Keys")
                    HStack(spacing: 10) {
                        colorButton(.red, .red, "R")
                        colorButton(.green, .green, "G")
                        colorButton(.yellow, .yellow, "Y")
                        colorButton(.blue, .blue, "B")
                    }

                    sectionTitle("Number Pad")
                    VStack(spacing: 10) {
                        ForEach(0..<numberRows.count, id: \.self) { rowIdx in
                            HStack(spacing: 10) {
                                ForEach(numberRows[rowIdx], id: \.0) { label, btn in
                                    RemotePillButton(title: label) {
                                        client.press(btn)
                                    }
                                }
                            }
                        }
                    }

                    sectionTitle("Direct Streaming Buttons")
                    HStack(spacing: 10) {
                        RemotePillButton(title: "Netflix", icon: "play.tv") {
                            client.press(.netflix)
                        }
                        RemotePillButton(title: "Prime Video", icon: "play.rectangle") {
                            client.press(.amazon)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("All Magic Remote Keys")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.secondary)
    }

    private func colorButton(_ color: Color, _ button: LGButton, _ label: String) -> some View {
        Button {
            Haptics.tap(.light)
            client.press(button)
        } label: {
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundColor(.black.opacity(0.75))
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(color)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
