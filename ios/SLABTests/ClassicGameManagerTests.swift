import Testing
@testable import SLAB

@MainActor
struct ClassicGameManagerTests {

    @Test func defaultConfigIsClassic2v2() {
        let game = ClassicGameManager()
        #expect(game.config.playerCount == 4)
        #expect(game.config.teamAssignments == [0, 1, 0, 1])
        #expect(game.players.count == 4)
    }

    @Test func startSetsSetupPhase() {
        let game = ClassicGameManager()
        game.start()
        #expect(game.phase == .setup)
    }

    @Test func beginDraftCreatesCorrectDeck() {
        let game = ClassicGameManager()
        game.start()
        game.beginDraft()
        #expect(game.deck.count == 62)
        #expect(game.phase == .passToDraft(playerIndex: 0))
    }

    @Test func draftGivesPlayerCorrectHandSize() {
        let game = ClassicGameManager()
        game.start()
        game.beginDraft()
        game.enterDraft(playerIndex: 0)
        for _ in 0..<5 {
            game.swipeCard(keep: true, playerIndex: 0)
        }
        #expect(game.players[0].hand.count == 5)
    }

    @Test func fullDraftCycleLeadsToPlay() {
        let game = ClassicGameManager()
        game.start()
        game.beginDraft()
        for p in 0..<4 {
            game.enterDraft(playerIndex: p)
            for _ in 0..<5 {
                game.swipeCard(keep: true, playerIndex: p)
            }
        }
        #expect(game.phase == .passToPlay(playerIndex: 0))
        for p in game.players {
            #expect(p.hand.count == 5)
        }
    }

    @Test func canPlayWildAlwaysTrue() {
        let game = ClassicGameManager()
        let wild = Card(kind: .wild, color: .black, number: nil, symbol: .star)
        #expect(game.canPlay(wild) == true)
    }

    @Test func canPlayMatchingColorTrue() {
        let game = ClassicGameManager()
        game.discard = [Card(kind: .standard, color: .red, number: 3, symbol: .circle)]
        let card = Card(kind: .standard, color: .red, number: 7, symbol: .square)
        #expect(game.canPlay(card) == true)
    }

    @Test func canPlayMismatchFalse() {
        let game = ClassicGameManager()
        game.discard = [Card(kind: .standard, color: .red, number: 3, symbol: .circle)]
        let card = Card(kind: .standard, color: .blue, number: 7, symbol: .square)
        #expect(game.canPlay(card) == false)
    }

    @Test func classicDeckHas62Cards() {
        let deck = GameMechanics.makeClassicDeck()
        #expect(deck.count == 62)
    }

    @Test func resetRestoresInitialState() {
        let game = ClassicGameManager()
        game.start()
        game.beginDraft()
        game.reset()
        #expect(game.phase == .title)
        #expect(game.players.count == 4)
        #expect(game.deck.isEmpty)
        #expect(game.discard.isEmpty)
    }

    @Test func classic1v1ConfigHasTwoPlayers() {
        let game = ClassicGameManager(config: .classic1v1())
        #expect(game.config.playerCount == 2)
        #expect(game.config.teamAssignments == [0, 1])
        #expect(game.players.count == 2)
    }

    @Test func classic1v1DraftCycleLeadsToPlay() {
        let game = ClassicGameManager(config: .classic1v1())
        game.start()
        game.beginDraft()
        for p in 0..<2 {
            game.enterDraft(playerIndex: p)
            for _ in 0..<5 {
                game.swipeCard(keep: true, playerIndex: p)
            }
        }
        #expect(game.phase == .passToPlay(playerIndex: 0))
    }

    @Test func classic1v1WinConditionSoloTeam() {
        let game = ClassicGameManager(config: .classic1v1())
        game.start()
        #expect(game.config.teamAssignments?[0] != game.config.teamAssignments?[1])
    }
}
