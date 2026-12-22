import SwiftUI

struct DPadView: View {
    let onPress: (LGButton) -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.13))
                .frame(width: 224, height: 224)
                .overlay(
                    Circle().stroke(Color.white.opacity(0.08), lineWidth: 1)
                )

            // Up / Down / Left / Right
            VStack {
                dirButton(icon: "chevron.up", button: .up)
                Spacer()
                dirButton(icon: "chevron.down", button: .down)
            }
            .frame(height: 204)

            HStack {
                dirButton(icon: "chevron.left", button: .left)
                Spacer()
                dirButton(icon: "chevron.right", button: .right)
            }
            .frame(width: 204)

            // Center OK / Wheel button
            Button {
                Haptics.tap(.medium)
                onPress(.enter)
            } label: {
                Text("OK")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 84, height: 84)
                    .background(Color(white: 0.24))
                    .clipShape(Circle())
                    .overlay(
                        Circle().stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
        .frame(height: 230)
    }

    private func dirButton(icon: String, button: LGButton) -> some View {
        Button {
            Haptics.tap(.light)
            onPress(button)
        } label: {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 64, height: 56)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
