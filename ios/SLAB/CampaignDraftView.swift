import SwiftUI

struct CampaignDraftView: View {
    @Bindable var game: CampaignGameManager
    let playerIndex: Int

    @State private var drag: CGSize = .zero
    @State private var exiting: Bool = false

    private let cardSize = CGSize(width: 260, height: 360)

    private func playerColor(for index: Int) -> Color {
        let colors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]
        return colors[index % colors.count]
    }

    var body: some View {
        VStack(spacing: 20) {
            header
            Spacer()
            cardStack
            Spacer()
            keptIndicator
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .onAppear {
            drag = .zero
            exiting = false
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(game.players[playerIndex].name.uppercased())
                    .font(.system(size: 24, weight: .black))
                    .kerning(1)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(playerColor(for: playerIndex))
                    .foregroundStyle(.white)
                    .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
                Spacer()
                Text("\(min(game.draftIndex + 1, game.draftPool.count)) / \(game.draftPool.count)")
                    .font(.system(size: 22, weight: .black))
            }
            timerBar
        }
    }

    private var timerBar: some View {
        GameTimer(duration: game.config.draftTimerDuration, alwaysUrgent: true) {
            game.finishDraft(playerIndex: playerIndex)
        }
        .frame(height: 16)
        .id(playerIndex)
    }

    @ViewBuilder
    private var cardStack: some View {
        ZStack {
            if game.draftIndex + 1 < game.draftPool.count {
                CardView(card: game.draftPool[game.draftIndex + 1], size: cardSize)
                    .scaleEffect(0.94)
                    .offset(y: 14)
                    .opacity(0.9)
            }
            if game.draftIndex < game.draftPool.count {
                topCard
            }
            if drag.width > 20 {
                labelTag(text: "KEEP", color: Palette.green)
                    .offset(x: -120, y: -140)
                    .rotationEffect(.degrees(-12))
                    .opacity(min(1, Double(drag.width) / 100))
            } else if drag.width < -20 {
                labelTag(text: "SKIP", color: Palette.red)
                    .offset(x: 120, y: -140)
                    .rotationEffect(.degrees(12))
                    .opacity(min(1, Double(-drag.width) / 100))
            }
        }
        .frame(width: cardSize.width, height: cardSize.height + 20)
    }

    private var topCard: some View {
        let rotation = Double(drag.width / 20)
        let lift = min(16, abs(drag.width) / 20)
        return CardView(card: game.draftPool[game.draftIndex], size: cardSize)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .fill(drag.width > 20 ? Palette.green.opacity(0.25) : (drag.width < -20 ? Palette.red.opacity(0.25) : Color.clear))
            )
            .rotationEffect(.degrees(rotation), anchor: .bottom)
            .offset(x: drag.width, y: drag.height * 0.2 - CGFloat(lift))
            .shadow(color: .clear, radius: 0)
            .gesture(
                DragGesture()
                    .onChanged { v in
                        guard !exiting else { return }
                        drag = v.translation
                    }
                    .onEnded { v in
                        guard !exiting else { return }
                        if v.translation.width > 100 {
                            commit(keep: true)
                        } else if v.translation.width < -100 {
                            commit(keep: false)
                        } else {
                            withAnimation(.easeOut(duration: 0.15)) { drag = .zero }
                        }
                    }
            )
    }

    private func commit(keep: Bool) {
        exiting = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation(.easeOut(duration: 0.18)) {
            drag.width = keep ? 600 : -600
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            game.swipeCard(keep: keep, playerIndex: playerIndex)
            drag = .zero
            exiting = false
        }
    }

    private func labelTag(text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 36, weight: .black))
            .kerning(3)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(color)
            .overlay(Rectangle().stroke(Palette.ink, lineWidth: 4))
    }

    private var keptIndicator: some View {
        HStack(spacing: 12) {
            Text("KEPT")
                .font(.system(size: 16, weight: .black))
                .kerning(3)
            ForEach(0..<game.config.handSize, id: \.self) { i in
                Circle()
                    .fill(i < game.draftKept.count ? Palette.ink : Color.clear)
                    .frame(width: 18, height: 18)
                    .overlay(Circle().stroke(Palette.ink, lineWidth: 3))
            }
            Spacer()
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                game.finishDraft(playerIndex: playerIndex)
            } label: {
                Text("DONE")
                    .font(.system(size: 14, weight: .black))
                    .kerning(2)
            }
            .buttonStyle(.neo(fill: Palette.paper))
            .frame(width: 100)
            .opacity(game.draftKept.count >= 1 ? 1 : 0.4)
            .disabled(game.draftKept.isEmpty)
        }
    }
}
