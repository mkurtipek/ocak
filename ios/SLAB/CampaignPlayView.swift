import SwiftUI

struct CampaignPlayView: View {
    @Bindable var game: CampaignGameManager
    @State private var shakeId: UUID? = nil
    @State private var shakeTrigger: Int = 0

    private func playerColor(for index: Int) -> Color {
        let colors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]
        return colors[index % colors.count]
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, 20)
                .padding(.top, 8)
            Spacer(minLength: 8)
            discardArea
            Spacer(minLength: 8)
            controls
                .padding(.horizontal, 20)
            handArea
                .padding(.bottom, 16)
        }
    }

    private var currentPlayer: Player { game.players[game.currentPlayer] }

    private var topBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                namePill
                Spacer()
                directionPill
                deckCountPill
            }
            timerBar
            relicStrip
            opponentsRow
        }
    }

    private var relicStrip: some View {
        Group {
            if !currentPlayer.relics.isEmpty {
                HStack(spacing: 6) {
                    ForEach(currentPlayer.relics, id: \.self) { relic in
                        Image(systemName: relic.icon)
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 28, height: 28)
                            .background(Palette.yellow)
                            .overlay(Rectangle().stroke(Palette.ink, lineWidth: 2))
                    }
                    Spacer()
                }
            }
        }
    }

    private var namePill: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(playerColor(for: game.currentPlayer))
                .frame(width: 16, height: 16)
                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 2))
            Text(currentPlayer.name.uppercased())
                .font(.system(size: 18, weight: .black))
                .kerning(1.5)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Palette.ink)
        .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
    }

    private var directionPill: some View {
        Image(systemName: game.direction > 0 ? "arrow.right" : "arrow.left")
            .font(.system(size: 16, weight: .black))
            .foregroundStyle(Palette.ink)
            .padding(10)
            .background(Palette.yellow)
            .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
    }

    private var deckCountPill: some View {
        HStack(spacing: 4) {
            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: 14, weight: .black))
            Text("\(game.deck.count)")
                .font(.system(size: 16, weight: .black))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(Palette.paper)
        .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
    }

    private var timerBar: some View {
        GameTimer(duration: game.config.turnTimerDuration) {
            game.autoPass()
        }
        .frame(height: 10)
        .id(game.currentPlayer)
    }

    private var opponentsRow: some View {
        HStack(spacing: 8) {
            ForEach(game.players) { p in
                if p.id != game.currentPlayer {
                    HStack(spacing: 4) {
                        Rectangle()
                            .fill(playerColor(for: p.id))
                            .frame(width: 10, height: 10)
                        Text(p.name.uppercased())
                            .font(.system(size: 12, weight: .heavy))
                            .kerning(1)
                        Text("\u{00D7}\(p.hand.count)")
                            .font(.system(size: 12, weight: .black))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Palette.paper)
                    .overlay(Rectangle().stroke(Palette.ink, lineWidth: 2))
                }
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var discardArea: some View {
        ZStack {
            ForEach(Array(recentDiscards.enumerated()), id: \.element.id) { idx, card in
                CardView(card: card, size: CGSize(width: 180, height: 250))
                    .offset(y: CGFloat(idx) * 4)
                    .zIndex(Double(idx))
            }
            if let color = game.declaredColor {
                VStack {
                    Spacer()
                    HStack(spacing: 6) {
                        Text("COLOR")
                            .font(.system(size: 12, weight: .black))
                            .kerning(2)
                            .foregroundStyle(.white)
                        Rectangle()
                            .fill(color.swiftColor)
                            .frame(width: 20, height: 20)
                            .overlay(Rectangle().stroke(.white, lineWidth: 2))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Palette.ink)
                    .offset(y: CGFloat(recentDiscards.count - 1) * 4 + 60)
                }
            }
        }
        .frame(height: 280)
    }

    private var recentDiscards: [Card] {
        Array(game.discard.suffix(4))
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                game.drawCard()
            } label: {
                HStack {
                    Image(systemName: "plus.rectangle.fill")
                        .font(.system(size: 18, weight: .black))
                    Text("DRAW")
                }
            }
            .buttonStyle(.neo(fill: Palette.paper))
            .disabled(game.hasDrawnThisTurn)
            .opacity(game.hasDrawnThisTurn ? 0.5 : 1.0)
        }
    }

    @ViewBuilder
    private var handArea: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(currentPlayer.hand) { card in
                    CardView(card: card, size: CGSize(width: 110, height: 150))
                        .opacity(game.canPlay(card) ? 1 : 0.55)
                        .overlay(
                            shakeId == card.id ?
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Palette.red, lineWidth: 5) : nil
                        )
                        .modifier(ShakeEffect(shakes: shakeId == card.id ? shakeTrigger : 0))
                        .onTapGesture {
                            if game.canPlay(card) {
                                UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                                game.play(card: card)
                            } else {
                                UINotificationFeedbackGenerator().notificationOccurred(.error)
                                shakeId = card.id
                                withAnimation(.easeInOut(duration: 0.4)) { shakeTrigger += 1 }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    shakeId = nil
                                }
                            }
                        }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .frame(height: 200)
    }
}

struct CampaignWildPickOverlay: View {
    let game: CampaignGameManager
    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("DECLARE COLOR")
                    .font(.system(size: 28, weight: .black))
                    .kerning(3)
                    .foregroundStyle(.white)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    ForEach([CardColor.red, .yellow, .blue, .green], id: \.self) { c in
                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            game.chooseWildColor(c)
                        } label: {
                            Text(c.rawValue.uppercased())
                                .font(.system(size: 18, weight: .black))
                                .kerning(2)
                                .foregroundStyle(c.textColor)
                                .frame(maxWidth: .infinity)
                                .frame(height: 90)
                                .background(c.swiftColor)
                                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 4))
                                .background(Rectangle().fill(Palette.ink).offset(x: 6, y: 6))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 30)
            }
        }
    }
}

struct CampaignCursePickOverlay: View {
    let game: CampaignGameManager

    private func playerColor(for index: Int) -> Color {
        let colors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]
        return colors[index % colors.count]
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("CURSE WHO?")
                    .font(.system(size: 28, weight: .black))
                    .kerning(3)
                    .foregroundStyle(.white)
                VStack(spacing: 12) {
                    ForEach(game.players) { p in
                        if p.id != game.currentPlayer {
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                game.chooseCurseTarget(p.id)
                            } label: {
                                HStack {
                                    Rectangle()
                                        .fill(playerColor(for: p.id))
                                        .frame(width: 22, height: 22)
                                        .overlay(Rectangle().stroke(Palette.ink, lineWidth: 2))
                                    Text(p.name.uppercased())
                                        .font(.system(size: 20, weight: .black))
                                        .kerning(1.5)
                                        .foregroundStyle(Palette.ink)
                                    Spacer()
                                    Text("\u{00D7}\(p.hand.count)")
                                        .font(.system(size: 18, weight: .black))
                                        .foregroundStyle(Palette.ink)
                                }
                                .padding(.horizontal, 18)
                                .padding(.vertical, 16)
                                .background(Palette.paper)
                                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 4))
                                .background(Rectangle().fill(Palette.ink).offset(x: 6, y: 6))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 30)
            }
        }
    }
}

struct CampaignSwapPickOverlay: View {
    let game: CampaignGameManager

    private func playerColor(for index: Int) -> Color {
        let colors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]
        return colors[index % colors.count]
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("SWAP WITH?")
                    .font(.system(size: 28, weight: .black))
                    .kerning(3)
                    .foregroundStyle(.white)
                VStack(spacing: 12) {
                    ForEach(game.players) { p in
                        if p.id != game.currentPlayer {
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                game.chooseSwapTarget(p.id)
                            } label: {
                                HStack {
                                    Rectangle()
                                        .fill(playerColor(for: p.id))
                                        .frame(width: 22, height: 22)
                                        .overlay(Rectangle().stroke(Palette.ink, lineWidth: 2))
                                    Text(p.name.uppercased())
                                        .font(.system(size: 20, weight: .black))
                                        .kerning(1.5)
                                        .foregroundStyle(Palette.ink)
                                    Spacer()
                                    Text("\u{00D7}\(p.hand.count)")
                                        .font(.system(size: 18, weight: .black))
                                        .foregroundStyle(Palette.ink)
                                }
                                .padding(.horizontal, 18)
                                .padding(.vertical, 16)
                                .background(Palette.paper)
                                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 4))
                                .background(Rectangle().fill(Palette.ink).offset(x: 6, y: 6))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 30)
            }
        }
    }
}
