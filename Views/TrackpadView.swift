import SwiftUI

struct TrackpadView: View {
    let onMove: (Int, Int) -> Void
    let onClick: () -> Void
    let onScroll: (Int) -> Void

    @State private var lastTranslation: CGSize = .zero

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(white: 0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )

            VStack(spacing: 8) {
                Image(systemName: "hand.point.up.left.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white.opacity(0.28))
                Text("Drag to move cursor • Tap to click")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.45))

                HStack(spacing: 12) {
                    Button {
                        Haptics.tap(.light)
                        onScroll(10)
                    } label: {
                        Label("Scroll Up", systemImage: "arrow.up")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(white: 0.2))
                            .clipShape(Capsule())
                    }
                    Button {
                        Haptics.tap(.light)
                        onScroll(-10)
                    } label: {
                        Label("Scroll Down", systemImage: "arrow.down")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(white: 0.2))
                            .clipShape(Capsule())
                    }
                }
                .foregroundColor(.white.opacity(0.85))
                .padding(.top, 8)
            }
        }
        .frame(height: 230)
        .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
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
