import SwiftUI

struct ModeHubView: View {
    let appStore: AppStore
    @State private var wobble: Bool = false
    @State private var classicExpanded: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // BRANDING BLOCK — exact copy from TitleView per D-02
            VStack(alignment: .leading, spacing: -16) {
                Text("SLAB")
                    .font(.system(size: 180, weight: .black))
                    .kerning(-4)
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Palette.yellow)
                    .overlay(Rectangle().stroke(Palette.ink, lineWidth: 6))
                    .background(Rectangle().fill(Palette.ink).offset(x: 10, y: 10))
                    .rotationEffect(.degrees(wobble ? -2 : -3))
                HStack(spacing: 8) {
                    colorChip(Palette.red)
                    colorChip(Palette.blue)
                    colorChip(Palette.green)
                    colorChip(Palette.cardBlack)
                }
                .padding(.leading, 36)
                .offset(y: 8)
            }

            Spacer()

            // SUBTITLE BLOCK — updated per D-04 (removed "4 PLAYERS . 2v2")
            VStack(alignment: .leading, spacing: 8) {
                Text("PASS-AND-PLAY")
                    .font(.system(size: 22, weight: .heavy))
                    .kerning(4)
                Text("DECKBUILDER")
                    .font(.system(size: 22, weight: .heavy))
                    .kerning(4)
                Rectangle().fill(Palette.ink).frame(height: 4).frame(maxWidth: 120)
                Text("ONE DEVICE")
                    .font(.system(size: 14, weight: .bold))
                    .kerning(2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 32)

            Spacer()

            // MODE BUTTONS AREA per D-03
            VStack(spacing: 12) {
                // CLASSIC BUTTON per D-05 — inline expansion
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.easeOut(duration: 0.2)) {
                        classicExpanded.toggle()
                    }
                } label: {
                    HStack {
                        Text("CLASSIC")
                        Spacer()
                        Image(systemName: classicExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 14, weight: .black))
                    }
                }
                .buttonStyle(.neo(fill: Palette.yellow))

                // CLASSIC SUB-OPTIONS per D-05, D-06
                if classicExpanded {
                    VStack(spacing: 8) {
                        Button {
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            appStore.route = .classic(.classic2v2())
                        } label: {
                            HStack {
                                Text("2v2")
                                Spacer()
                                Image(systemName: "person.2.fill")
                                    .font(.system(size: 14, weight: .black))
                            }
                        }
                        .buttonStyle(.neo(fill: Palette.red, foreground: .white))

                        Button {
                            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            appStore.route = .classic(.classic1v1())
                        } label: {
                            HStack {
                                Text("1v1")
                                Spacer()
                                Image(systemName: "person.fill")
                                    .font(.system(size: 14, weight: .black))
                            }
                        }
                        .buttonStyle(.neo(fill: Palette.blue, foreground: .white))
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                // CAMPAIGN BUTTON per D-07, D-08
                Button {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    appStore.route = .campaign(.campaign(playerCount: 2))
                } label: {
                    HStack {
                        Text("CAMPAIGN")
                        Spacer()
                        Image(systemName: "flag.fill")
                            .font(.system(size: 14, weight: .black))
                    }
                }
                .buttonStyle(.neo(fill: Palette.green, foreground: .white))
            }
            .padding(.horizontal, 24)

            // CARD BACK SELECTOR per D-26
            if !appStore.metaStore.unlockedCosmeticIDs.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("CARD BACK")
                        .font(.system(size: 12, weight: .black))
                        .kerning(2)
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            cardBackOption(cosmeticID: nil, label: "DEFAULT")
                            ForEach(appStore.metaStore.unlockedCosmeticIDs, id: \.self) { cosmeticID in
                                cardBackOption(
                                    cosmeticID: cosmeticID,
                                    label: cosmeticID.replacingOccurrences(of: "cardback_", with: "").uppercased()
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }

            // Campaign wins counter
            if appStore.metaStore.campaignWins > 0 {
                HStack {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(Palette.yellow)
                    Text("\(appStore.metaStore.campaignWins) WINS")
                        .font(.system(size: 14, weight: .black))
                        .kerning(2)
                        .foregroundStyle(Palette.ink)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }

            Spacer().frame(height: 48)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                wobble = true
            }
        }
    }

    private func cardBackOption(cosmeticID: String?, label: String) -> some View {
        let isSelected = appStore.metaStore.selectedCardBack == cosmeticID
        return Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            appStore.metaStore.selectedCardBack = cosmeticID
            appStore.metaStore.save()
        } label: {
            VStack(spacing: 6) {
                CardBackView(cosmeticID: cosmeticID, size: CGSize(width: 50, height: 70))
                Text(label)
                    .font(.system(size: 10, weight: .heavy))
                    .kerning(1)
                    .foregroundStyle(Palette.ink)
            }
            .padding(8)
            .overlay(
                Rectangle()
                    .stroke(isSelected ? Palette.green : Color.clear, lineWidth: 3)
            )
        }
        .buttonStyle(.plain)
    }

    private func colorChip(_ color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: 36, height: 36)
            .overlay(Rectangle().stroke(Palette.ink, lineWidth: 4))
    }
}
