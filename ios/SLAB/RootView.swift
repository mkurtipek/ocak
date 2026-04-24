import SwiftUI

struct RootView: View {
    @State private var appStore = AppStore()

    var body: some View {
        ZStack {
            Palette.paper.ignoresSafeArea()
            switch appStore.route {
            case .hub:
                ModeHubView(appStore: appStore)
            case .classic(let config):
                ClassicGameView(appStore: appStore, config: config)
            case .campaign(let config):
                CampaignGameView(appStore: appStore, config: config)
            }
        }
    }
}

struct ClassicGameView: View {
    let appStore: AppStore
    @State private var game: ClassicGameManager

    init(appStore: AppStore, config: GameConfig) {
        self.appStore = appStore
        self._game = State(initialValue: ClassicGameManager(config: config))
    }

    var body: some View {
        ZStack {
            content
                .animation(.easeOut(duration: 0.2), value: phaseKey)
        }
        .overlay(alignment: .top) {
            if let text = game.effectBanner {
                EffectBanner(text: text)
                    .transition(.move(edge: .top))
                    .padding(.top, 60)
            }
        }
        .animation(.easeOut(duration: 0.2), value: game.effectBanner)
    }

    private var phaseKey: String {
        switch game.phase {
        case .title: return "title"
        case .setup: return "setup"
        case .passToDraft(let i): return "passDraft-\(i)"
        case .draft(let i): return "draft-\(i)"
        case .passToPlay(let i): return "passPlay-\(i)"
        case .play: return "play"
        case .passTurn(let i): return "passTurn-\(i)"
        case .wildPick(let i): return "wild-\(i)"
        case .swapPick(let i): return "swap-\(i)"
        case .cursePick(let i): return "curse-\(i)"
        case .relicPick(let i): return "relicPick-\(i)"
        case .result(let t): return "result-\(t)"
        case .poolReveal: return "poolReveal"
        case .campaignScore: return "campaignScore"
        case .campaignResult(let w): return "campaignResult-\(w)"
        }
    }

    @ViewBuilder
    private var content: some View {
        switch game.phase {
        case .title:
            // If we're in .classic route but phase is .title, auto-start
            Color.clear.onAppear { game.start() }
        case .setup:
            SetupView(game: game)
        case .passToDraft(let i):
            PassGateView(game: game, playerIndex: i, subtitle: "YOUR DRAFT")
        case .draft(let i):
            DraftView(game: game, playerIndex: i)
        case .passToPlay(let i):
            PassGateView(game: game, playerIndex: i, subtitle: "YOUR TURN")
        case .play:
            PlayView(game: game)
        case .passTurn(let i):
            PassGateView(game: game, playerIndex: i, subtitle: "YOUR TURN")
        case .wildPick:
            PlayView(game: game)
                .overlay(WildPickOverlay(game: game))
        case .swapPick:
            PlayView(game: game)
                .overlay(SwapPickOverlay(game: game))
        case .result(let team):
            ResultView(game: game, appStore: appStore, winningTeam: team)
        case .poolReveal, .campaignScore, .campaignResult, .cursePick, .relicPick:
            // Campaign phases handled by CampaignGameView (Phase 3)
            EmptyView()
        }
    }
}

struct EffectBanner: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 42, weight: .black))
            .kerning(3)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Palette.ink)
            .overlay(Rectangle().stroke(Palette.paper, lineWidth: 4).padding(6))
    }
}
