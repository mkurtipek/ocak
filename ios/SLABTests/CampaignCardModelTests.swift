import Testing
@testable import SLAB

struct CampaignCardModelTests {

    // MARK: - CardKind Labels

    @Test func curseLabelIsCURSE() {
        #expect(CardKind.curse.label == "CURSE")
    }

    @Test func echoLabelIsECHO() {
        #expect(CardKind.echo.label == "ECHO")
    }

    @Test func curseIsSpecial() {
        #expect(CardKind.curse.isSpecial == true)
    }

    @Test func echoIsSpecial() {
        #expect(CardKind.echo.isSpecial == true)
    }

    // MARK: - Deck Composition

    @Test func campaignDeckContainsCurseAndEcho() {
        let deck = GameMechanics.makeCampaignDeck()
        let curseCount = deck.filter { $0.kind == .curse }.count
        let echoCount = deck.filter { $0.kind == .echo }.count
        #expect(curseCount == 2, "Campaign deck should have exactly 2 Curse cards")
        #expect(echoCount == 2, "Campaign deck should have exactly 2 Echo cards")
    }

    @Test func classicDeckHasNoCurseOrEcho() {
        let deck = GameMechanics.makeClassicDeck()
        let curseCount = deck.filter { $0.kind == .curse }.count
        let echoCount = deck.filter { $0.kind == .echo }.count
        #expect(curseCount == 0, "Classic deck must not contain Curse cards")
        #expect(echoCount == 0, "Classic deck must not contain Echo cards")
    }

    // MARK: - canPlay Validation

    @Test func curseCardIsPlayAnywhere() {
        let curse = Card(kind: .curse, color: .black, number: nil, symbol: .cross)
        let top = Card(kind: .standard, color: .green, number: 7, symbol: .triangle)
        #expect(GameMechanics.canPlay(curse, top: top, declaredColor: nil) == true)
    }

    @Test func echoCardIsPlayAnywhere() {
        let echo = Card(kind: .echo, color: .black, number: nil, symbol: .circle)
        let top = Card(kind: .standard, color: .red, number: 3, symbol: .square)
        #expect(GameMechanics.canPlay(echo, top: top, declaredColor: nil) == true)
    }

    @Test func cursePlayableEvenWithDeclaredColor() {
        let curse = Card(kind: .curse, color: .black, number: nil, symbol: .cross)
        let top = Card(kind: .wild, color: .black, number: nil, symbol: .star)
        #expect(GameMechanics.canPlay(curse, top: top, declaredColor: .blue) == true)
    }

    // MARK: - Scoring

    @Test func scoreRoundCountsCurseAt15() {
        let players = [
            Player(id: 0, name: "P1", hand: [], team: 0),
            Player(id: 1, name: "P2", hand: [
                Card(kind: .curse, color: .black, number: nil, symbol: .cross)
            ], team: 1)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        #expect(score == 15)
    }

    @Test func scoreRoundCountsEchoAt15() {
        let players = [
            Player(id: 0, name: "P1", hand: [], team: 0),
            Player(id: 1, name: "P2", hand: [
                Card(kind: .echo, color: .black, number: nil, symbol: .circle)
            ], team: 1)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        #expect(score == 15)
    }

    @Test func scoreRoundMixedHandWithCurseAndEcho() {
        let players = [
            Player(id: 0, name: "P1", hand: [], team: 0),
            Player(id: 1, name: "P2", hand: [
                Card(kind: .curse, color: .black, number: nil, symbol: .cross),
                Card(kind: .echo, color: .black, number: nil, symbol: .circle),
                Card(kind: .standard, color: .red, number: 5, symbol: .circle)
            ], team: 1)
        ]
        let score = GameMechanics.scoreRound(winnerIndex: 0, players: players)
        #expect(score == 35, "15 (curse) + 15 (echo) + 5 (standard) = 35")
    }
}
