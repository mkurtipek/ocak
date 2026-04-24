import SwiftUI

struct CampaignGameView: View {
    let appStore: AppStore
    @State private var game: CampaignGameManager

    init(appStore: AppStore, config: GameConfig) {
        self.appStore = appStore
        self._game = State(initialValue: CampaignGameManager(config: config, metaStore: appStore.metaStore))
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
        case .poolReveal: return "poolReveal"
        case .passToDraft(let i): return "passDraft-\(i)"
        case .draft(let i): return "draft-\(i)"
        case .passToPlay(let i): return "passPlay-\(i)"
        case .play: return "play"
        case .passTurn(let i): return "passTurn-\(i)"
        case .wildPick(let i): return "wild-\(i)"
        case .swapPick(let i): return "swap-\(i)"
        case .cursePick(let i): return "curse-\(i)"
        case .relicPick(let i): return "relicPick-\(i)"
        case .campaignScore: return "campaignScore"
        case .campaignResult(let i): return "campaignResult-\(i)"
        case .result: return "result"
        }
    }

    @ViewBuilder
    private var content: some View {
        switch game.phase {
        case .title:
            Color.clear.onAppear { game.start() }
        case .setup:
            CampaignSetupView(game: game, appStore: appStore)
        case .poolReveal:
            PoolRevealView(game: game)
        case .passToDraft(let i):
            CampaignPassGateView(game: game, playerIndex: i, subtitle: "YOUR DRAFT")
        case .draft(let i):
            CampaignDraftView(game: game, playerIndex: i)
        case .passToPlay(let i):
            CampaignPassGateView(game: game, playerIndex: i, subtitle: "YOUR TURN")
        case .play:
            CampaignPlayView(game: game)
        case .passTurn(let i):
            CampaignPassGateView(game: game, playerIndex: i, subtitle: "YOUR TURN")
        case .wildPick:
            CampaignPlayView(game: game)
                .overlay(CampaignWildPickOverlay(game: game))
        case .swapPick:
            CampaignPlayView(game: game)
                .overlay(CampaignSwapPickOverlay(game: game))
        case .campaignScore:
            CampaignScoreView(game: game)
        case .campaignResult(let winnerIndex):
            CampaignResultView(game: game, appStore: appStore, winnerIndex: winnerIndex)
        case .cursePick:
            CampaignPlayView(game: game)
                .overlay(CampaignCursePickOverlay(game: game))
        case .relicPick(let playerIndex):
            RelicPickView(game: game, playerIndex: playerIndex)
        case .result:
            EmptyView()  // Classic-only phase, never reached in Campaign
        }
    }
}
