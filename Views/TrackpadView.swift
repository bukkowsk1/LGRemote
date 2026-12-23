import SwiftUI

struct TrackpadView: View {
    let onMove: (Int, Int) -> Void
    let onClick: () -> Void
    let onScroll: (Int) -> Void

    @State private var lastTranslation: CGSize = .zero

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.12, green: 0.125, blue: 0.15), Color(red: 0.075, green: 0.078, blue: 0.095)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [RemoteTheme.strokeLight, RemoteTheme.strokeDark],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: .black.opacity(0.5), radius: 12, x: 0, y: 6)

            VStack(spacing: 10) {
                Image(systemName: "hand.point.up.left.fill")
                    .font(.system(size: 28))
                    .foregroundColor(RemoteTheme.accent.opacity(0.7))
                Text("Drag to move cursor • Tap to click")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.white.opacity(0.5))

                HStack(spacing: 12) {
                    Button {
                        Haptics.tap(.light)
                        onScroll(10)
                    } label: {
                        Label("Scroll Up", systemImage: "arrow.up")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Capsule())
                    }
                    Button {
                        Haptics.tap(.light)
                        onScroll(-10)
                    } label: {
                        Label("Scroll Down", systemImage: "arrow.down")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Capsule())
                    }
                }
                .foregroundColor(.white.opacity(0.88))
                .padding(.top, 4)
            }
        }
        .frame(height: 242)
        .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .gesture(
            DragGesture(minimumDistance: 2)
                .onChanged { value in
                    let dx = Int((value.translation.width - lastTranslation.width) * 1.6)
                    let dy = Int((value.translation.height - lastTranslation.height) * 1.6)
                    lastTranslation = value.translation
                    if dx != 0 || dy != 0 {
                        onMove(dx, dy)
                    }
                }
                .onEnded { _ in
                    lastTranslation = .zero
                }
        )
        .onTapGesture {
            Haptics.tap(.medium)
            onClick()
        }
    }
}
