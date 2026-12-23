import SwiftUI
import UIKit

enum Haptics {
    static func tap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.impactOccurred()
    }
}

enum RemoteTheme {
    static let background = LinearGradient(
        colors: [Color(red: 0.05, green: 0.05, blue: 0.065), Color(red: 0.02, green: 0.02, blue: 0.028)],
        startPoint: .top,
        endPoint: .bottom
    )
    static let surfaceTop = Color(red: 0.14, green: 0.145, blue: 0.17)
    static let surfaceBottom = Color(red: 0.09, green: 0.092, blue: 0.11)
    static let accent = Color(red: 0.85, green: 0.14, blue: 0.28) // LG-inspired crimson accent
    static let strokeLight = Color.white.opacity(0.11)
    static let strokeDark = Color.black.opacity(0.55)
}

struct TactileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .brightness(configuration.isPressed ? 0.08 : 0.0)
            .animation(.spring(response: 0.18, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

struct RemoteCircleButton: View {
    let icon: String
    var label: String? = nil
    var tint: Color = .white
    var background: Color? = nil
    var size: CGFloat = 54
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap(.light)
            action()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: size * 0.34, weight: .semibold))
                if let label {
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
            .foregroundColor(tint)
            .frame(width: size, height: size)
            .background(
                Group {
                    if let background {
                        background
                    } else {
                        LinearGradient(
                            colors: [RemoteTheme.surfaceTop, RemoteTheme.surfaceBottom],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .clipShape(Circle())
            .overlay(
                Circle().stroke(
                    LinearGradient(
                        colors: [RemoteTheme.strokeLight, RemoteTheme.strokeDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            )
            .shadow(color: .black.opacity(0.45), radius: 6, x: 0, y: 4)
            .contentShape(Circle())
        }
        .buttonStyle(TactileButtonStyle())
    }
}

struct RemotePillButton: View {
    let title: String
    var icon: String? = nil
    var tint: Color = .white
    var background: Color? = nil
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap(.light)
            action()
        } label: {
            HStack(spacing: 5) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundColor(tint)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                Group {
                    if let background {
                        background
                    } else {
                        LinearGradient(
                            colors: [RemoteTheme.surfaceTop, RemoteTheme.surfaceBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [RemoteTheme.strokeLight, RemoteTheme.strokeDark],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.4), radius: 5, x: 0, y: 3)
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(TactileButtonStyle())
    }
}
