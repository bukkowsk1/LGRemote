import SwiftUI

struct DPadView: View {
    let onPress: (LGButton) -> Void

    var body: some View {
        ZStack {
            // Outer recessed glow ring
            Circle()
                .fill(Color.black.opacity(0.45))
                .frame(width: 238, height: 238)
                .overlay(
                    Circle().stroke(Color.white.opacity(0.05), lineWidth: 1)
                )

            // Main tactile directional ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.16, green: 0.165, blue: 0.195), Color(red: 0.085, green: 0.088, blue: 0.105)],
                        center: .topLeading,
                        startRadius: 20,
                        endRadius: 180
                    )
                )
                .frame(width: 224, height: 224)
                .overlay(
                    Circle().stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.14), Color.black.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
                )
                .shadow(color: .black.opacity(0.55), radius: 14, x: 0, y: 8)

            // Subtle directional crosshair ticks
            VStack {
                dirButton(icon: "chevron.up", button: .up)
                Spacer()
                dirButton(icon: "chevron.down", button: .down)
            }
            .frame(height: 206)

            HStack {
                dirButton(icon: "chevron.left", button: .left)
                Spacer()
                dirButton(icon: "chevron.right", button: .right)
            }
            .frame(width: 206)

            // Center OK / Wheel button with subtle crimson rim
            Button {
                Haptics.tap(.medium)
                onPress(.enter)
            } label: {
                Text("OK")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 86, height: 86)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.25, green: 0.255, blue: 0.295), Color(red: 0.13, green: 0.135, blue: 0.16)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .overlay(
                        Circle().stroke(
                            LinearGradient(
                                colors: [RemoteTheme.accent.opacity(0.65), Color.white.opacity(0.14)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                    )
                    .shadow(color: .black.opacity(0.6), radius: 8, x: 0, y: 4)
                    .contentShape(Circle())
            }
            .buttonStyle(TactileButtonStyle())
        }
        .frame(height: 242)
    }

    private func dirButton(icon: String, button: LGButton) -> some View {
        Button {
            Haptics.tap(.light)
            onPress(button)
        } label: {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white.opacity(0.92))
                .frame(width: 68, height: 58)
                .contentShape(Rectangle())
        }
        .buttonStyle(TactileButtonStyle())
    }
}
