import Testing
@testable import SLAB

@MainActor
struct RelicEffectTests {

    private func setupGame(playerCount: Int = 2) -> CampaignGameManager {
        let store = MetaStore()
        let game = CampaignGameManager(config: .campaign(playerCount: playerCount), metaStore: store)
        game.start()
        game.beginMatch()
        return game
    }

    @Test func advanceFromScoreSetsRelicPick() {
        let game = setupGame()
        // Simulate: player 0 has 5 points, player 1 has 0
        game.scores = [5, 0]
        game.phase = .campaignScore
        game.advanceFromScore()
        // Player 1 is the loser (score 0)
        #expect(game.phase == .relicPick(playerIndex: 1))
    }

    @Test func findLosingPlayerTieBreaksToLowestIndex() {
        let game = setupGame(playerCount: 3)
        game.scores = [5, 2, 2]  // Players 1 and 2 tied at lowest
        game.phase = .campaignScore
        game.advanceFromScore()
        // Player 1 (lowest index among tied) gets the relic
        #expect(game.phase == .relicPick(playerIndex: 1))
    }

    @Test func chooseRelicAppendsAndAdvances() {
        let game = setupGame()
        game.phase = .relicPick(playerIndex: 0)
        game.chooseRelic(.ironShield, for: 0)
        #expect(game.players[0].relics == [.ironShield])
        #expect(game.phase == .poolReveal)
    }

    @Test func chooseRelicGuardsInvalidIndex() {
        let game = setupGame()
        game.phase = .relicPick(playerIndex: 0)
        // Should not crash with out-of-bounds index
        game.chooseRelic(.ironShield, for: 99)
        #expect(game.phase == .relicPick(playerIndex: 0))
    }

    @Test func relicOptionsReturnsThree() {
        let game = setupGame()
        let options = game.relicOptions()
        #expect(options.count == 3)
        for r in options { #expect(Relic.allCases.contains(r)) }
    }

    @Test func curseWardPreventsCursePenalty() {
        let game = setupGame()
        game.acknowledgePoolReveal()
        // Set up play state with curse targeting player 0 who has curseWard
        game.players[0].hand = [
            Card(kind: .standard, color: .red, number: 5, symbol: .circle)
        ]
        game.players[0].relics = [.curseWard]
        game.players[1].hand = [
            Card(kind: .standard, color: .blue, number: 3, symbol: .square)
        ]
        game.cursedPlayerIndex = 0
        game.currentPlayer = 0
        game.phase = .play
        game.discard = [Card(kind: .standard, color: .red, number: 1, symbol: .circle)]
        let handCountBefore = game.players[0].hand.count
        game.play(card: game.players[0].hand[0])
        // With curseWard, no extra cards drawn from curse penalty
        // Hand goes from 1 -> 0 (card played, no curse +2), round ends
        // Player 0 should have won (emptied hand) -- cursedPlayerIndex should be nil
        #expect(game.cursedPlayerIndex == nil)
    }

    @Test func lastStandTriggersDrawAtOneCard() {
        let game = setupGame()
        game.acknowledgePoolReveal()
        // Player 0 has 2 cards (will go to 1 after play), has lastStand
        let playable = Card(kind: .standard, color: .red, number: 5, symbol: .circle)
        let other = Card(kind: .standard, color: .blue, number: 3, symbol: .square)
        game.players[0].hand = [playable, other]
        game.players[0].relics = [.lastStand]
        game.players[1].hand = [
            Card(kind: .standard, color: .blue, number: 7, symbol: .square)
        ]
        game.currentPlayer = 0
        game.phase = .play
        game.discard = [Card(kind: .standard, color: .red, number: 1, symbol: .circle)]
        // Ensure deck has cards
        game.deck = [Card(kind: .standard, color: .green, number: 2, symbol: .triangle)]
        game.play(card: playable)
        // After playing, hand was 1 (other card), lastStand draws 1 more -> hand should be 2
        #expect(game.players[0].hand.count == 2)
    }

    @Test func makeCampaignDeckWithUnlocksAddsCards() {
        let baseDeck = GameMechanics.makeCampaignDeck()
        let extendedDeck = GameMechanics.makeCampaignDeck(unlockedCardIDs: ["extraBolt", "extraWild"])
        #expect(extendedDeck.count == baseDeck.count + 2)
    }

    @Test func beginMatchClearsRelics() {
        let game = setupGame()
        game.players[0].relics = [.ironShield, .quickDraw]
        game.beginMatch()
        #expect(game.players[0].relics.isEmpty)
    }

    @Test func campaignWinRecordsToMetaStore() {
        let store = MetaStore()
        // Reset to known state (UserDefaults may have prior data)
        store.campaignWins = 0
        store.unlockedCardIDs = []
        store.unlockedCosmeticIDs = []
        let winsBefore = store.campaignWins
        let game = CampaignGameManager(config: .campaign(playerCount: 2), metaStore: store)
        game.start()
        game.beginMatch()
        game.acknowledgePoolReveal()
        // Set up a winning score scenario
        game.scores = [14, 0]
        game.players[0].hand = []
        game.players[1].hand = [
            Card(kind: .standard, color: .red, number: 5, symbol: .circle)
        ]
        game.endRound(winnerIndex: 0)
        // Score: 14 + 5 = 19 >= 15 -> campaign win -> recordWin called
        #expect(store.campaignWins == winsBefore + 1)
    }
}
