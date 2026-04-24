import SwiftUI

struct CampaignSetupView: View {
    @Bindable var game: CampaignGameManager
    let appStore: AppStore
    @FocusState private var focused: Int?
    @State private var playerCount: Int

    private let playerColors: [Color] = [Palette.red, Palette.blue, Palette.green, Palette.yellow]

    init(game: CampaignGameManager, appStore: AppStore) {
        self.game = game
        self.appStore = appStore
        self._playerCount = State(initialValue: game.players.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header with back button
            HStack {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    game.reset()
                    appStore.route = .hub
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .black))
                }
                .buttonStyle(.neo(fill: Palette.paper))
                .frame(width: 60)

                Spacer()
            }

            Text("CAMPAIGN")
                .font(.system(size: 40, weight: .black))
                .kerning(-1)

            // Player count stepper
            HStack(spacing: 16) {
                Text("PLAYERS")
                    .font(.system(size: 18, weight: .black))
                    .kerning(2)
                Spacer()
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    adjustPlayerCount(-1)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 18, weight: .black))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.neo(fill: Palette.paper))
                .disabled(playerCount <= 2)
                .opacity(playerCount <= 2 ? 0.4 : 1)

                Text("\(playerCount)")
                    .font(.system(size: 28, weight: .black))
                    .frame(width: 44)
                    .multilineTextAlignment(.center)

                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    adjustPlayerCount(1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .black))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.neo(fill: Palette.paper))
                .disabled(playerCount >= 4)
                .opacity(playerCount >= 4 ? 0.4 : 1)
            }
            .padding(16)
            .neoBlock(fill: Palette.paper)

            // Player name rows
            ForEach(0..<playerCount, id: \.self) { i in
                playerRow(i)
            }

            Spacer()

            // DEAL button
            Button {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                focused = nil
                game.beginMatch()
            } label: {
                HStack {
                    Text("DEAL")
                    Spacer()
                    Image(systemName: "rectangle.stack.fill")
                        .font(.system(size: 22, weight: .black))
                }
            }
            .buttonStyle(.neo(fill: Palette.ink, foreground: .white))
            .padding(.bottom, 40)
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
    }

    private func playerRow(_ i: Int) -> some View {
        HStack(spacing: 12) {
            Text("P\(i + 1)")
                .font(.system(size: 20, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(playerColors[i % playerColors.count])
                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
            TextField("Name", text: $game.players[i].name)
                .font(.system(size: 22, weight: .bold))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($focused, equals: i)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .background(Palette.paper)
                .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
        }
    }

    private func adjustPlayerCount(_ delta: Int) {
        let newCount = max(2, min(4, playerCount + delta))
        guard newCount != playerCount else { return }
        playerCount = newCount
        // Recreate players with new count, preserving existing names
        let existingNames = game.players.map(\.name)
        let newConfig = GameConfig.campaign(playerCount: newCount)
        game.config = newConfig
        game.players = GameMechanics.makePlayers(config: newConfig)
        for i in 0..<min(existingNames.count, newCount) {
            game.players[i].name = existingNames[i]
        }
    }
}
