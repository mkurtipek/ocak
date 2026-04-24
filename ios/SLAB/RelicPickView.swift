import SwiftUI

struct RelicPickView: View {
    let game: CampaignGameManager
    let playerIndex: Int
    @State private var gateOpen: Bool = false
    @State private var options: [Relic] = []
    @State private var selectedRelic: Relic? = nil
    @State private var confirmed: Bool = false

    var body: some View {
        if !gateOpen {
            // Pass-and-play gate per D-02
            ZStack {
                Palette.paper.ignoresSafeArea()
                VStack(spacing: 24) {
                    Spacer()
                    Text("PASS TO")
                        .font(.system(size: 16, weight: .heavy))
                        .kerning(4)
                        .foregroundStyle(.secondary)
                    Text(game.players[playerIndex].name.uppercased())
                        .font(.system(size: 52, weight: .black))
                        .kerning(-2)
                        .foregroundStyle(Palette.ink)
                    Text("YOUR RELIC")
                        .font(.system(size: 22, weight: .heavy))
                        .kerning(3)
                        .foregroundStyle(Palette.ink)
                    Spacer()
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        gateOpen = true
                    } label: {
                        HStack {
                            Text("TAP WHEN READY")
                            Spacer()
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 18, weight: .black))
                        }
                    }
                    .buttonStyle(.neo(fill: Palette.yellow))
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
                }
            }
        } else {
        ZStack {
            Palette.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                // Title
                Text("PICK A RELIC")
                    .font(.system(size: 28, weight: .black))
                    .kerning(6)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 24)

                // Player name badge
                Text(game.players[playerIndex].name.uppercased())
                    .font(.system(size: 16, weight: .heavy))
                    .kerning(2)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Palette.ink)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)

                // 3 relic cards
                if !confirmed {
                    VStack(spacing: 12) {
                        ForEach(options, id: \.self) { relic in
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                selectedRelic = relic
                                confirmed = true
                                // Brief confirmation, then auto-advance
                                Task { @MainActor in
                                    try? await Task.sleep(for: .milliseconds(800))
                                    game.chooseRelic(relic, for: playerIndex)
                                }
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: relic.icon)
                                        .font(.system(size: 28, weight: .black))
                                        .foregroundStyle(Palette.ink)
                                        .frame(width: 44, height: 44)
                                        .background(Palette.yellow)
                                        .overlay(Rectangle().stroke(Palette.ink, lineWidth: 3))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(relic.name)
                                            .font(.system(size: 18, weight: .black))
                                            .kerning(1.5)
                                            .foregroundStyle(Palette.ink)
                                        Text(relic.description)
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding(16)
                                .neoBlock(fill: Palette.paper)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 24)
                } else if let relic = selectedRelic {
                    // Confirmation display
                    VStack(spacing: 12) {
                        Image(systemName: relic.icon)
                            .font(.system(size: 56, weight: .black))
                            .foregroundStyle(Palette.ink)
                        Text(relic.name)
                            .font(.system(size: 24, weight: .black))
                            .kerning(2)
                            .foregroundStyle(Palette.ink)
                        Text(relic.description)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(32)
                    .neoBlock(fill: Palette.yellow)
                    .padding(.horizontal, 24)
                    .transition(.scale.combined(with: .opacity))
                }

                Spacer()
            }
        }
        .onAppear {
            options = game.relicOptions()
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        .animation(.easeOut(duration: 0.2), value: confirmed)
        } // else gateOpen
    }
}
