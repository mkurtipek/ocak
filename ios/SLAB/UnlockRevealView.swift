import SwiftUI

struct UnlockRevealView: View {
    let unlockedCardID: String?
    let unlockedCosmeticID: String?
    @State private var revealed: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            Text("UNLOCKED")
                .font(.system(size: 28, weight: .black))
                .kerning(6)
                .foregroundStyle(Palette.ink)

            if let cardID = unlockedCardID {
                HStack(spacing: 12) {
                    Image(systemName: "plus.rectangle.fill")
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(.white)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("NEW CARD")
                            .font(.system(size: 14, weight: .black))
                            .kerning(2)
                            .foregroundStyle(.white)
                        Text(cardID.uppercased().replacingOccurrences(of: "extra", with: "+ "))
                            .font(.system(size: 18, weight: .heavy))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                }
                .padding(16)
                .neoBlock(fill: Palette.green)
            }

            if let cosmeticID = unlockedCosmeticID {
                HStack(spacing: 12) {
                    Image(systemName: "paintbrush.fill")
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(.white)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CARD BACK")
                            .font(.system(size: 14, weight: .black))
                            .kerning(2)
                            .foregroundStyle(.white)
                        Text(cosmeticID.replacingOccurrences(of: "cardback_", with: "").uppercased())
                            .font(.system(size: 18, weight: .heavy))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                }
                .padding(16)
                .neoBlock(fill: Palette.blue)
            }
        }
        .padding(.horizontal, 24)
        .scaleEffect(revealed ? 1.0 : 0.8)
        .opacity(revealed ? 1 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) { revealed = true }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
