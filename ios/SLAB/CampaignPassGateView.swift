import SwiftUI

struct CampaignPassGateView: View {
    let game: CampaignGameManager
    let playerIndex: Int
    let subtitle: String
    @State private var pulse: Bool = false

    private let playerColors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]
    private var teamColor: Color { playerColors[playerIndex % playerColors.count] }

    var body: some View {
        ZStack {
            teamColor.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Text("PASS TO")
                    .font(.system(size: 28, weight: .black))
                    .kerning(6)
                    .foregroundStyle(.white)
                Text(game.players[playerIndex].name.uppercased())
                    .font(.system(size: 88, weight: .black))
                    .kerning(-2)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Palette.ink)
                Text(subtitle)
                    .font(.system(size: 20, weight: .heavy))
                    .kerning(4)
                    .foregroundStyle(.white.opacity(0.85))
                Spacer()
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    game.acknowledgePass()
                } label: {
                    HStack {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 20, weight: .black))
                        Text("TAP WHEN READY")
                        Spacer()
                    }
                }
                .buttonStyle(.neo(fill: .white, foreground: Palette.ink))
                .scaleEffect(pulse ? 1.02 : 1.0)
                .padding(.horizontal, 24)
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
