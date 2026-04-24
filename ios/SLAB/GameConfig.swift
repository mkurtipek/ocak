import Foundation

nonisolated enum DeckType: Equatable, Sendable {
    case classic
    case campaign
}

nonisolated struct GameConfig: Equatable, Sendable {
    let playerCount: Int
    let teamAssignments: [Int]?
    let draftPoolSize: Int
    let handSize: Int
    let turnTimerDuration: TimeInterval
    let draftTimerDuration: TimeInterval
    let deckType: DeckType
}

extension GameConfig {
    static func classic2v2() -> GameConfig {
        GameConfig(
            playerCount: 4,
            teamAssignments: [0, 1, 0, 1],
            draftPoolSize: 10,
            handSize: 5,
            turnTimerDuration: 15,
            draftTimerDuration: 30,
            deckType: .classic
        )
    }

    static func classic1v1() -> GameConfig {
        GameConfig(
            playerCount: 2,
            teamAssignments: [0, 1],
            draftPoolSize: 10,
            handSize: 5,
            turnTimerDuration: 15,
            draftTimerDuration: 30,
            deckType: .classic
        )
    }

    static func campaign(playerCount: Int) -> GameConfig {
        GameConfig(
            playerCount: playerCount,
            teamAssignments: nil,
            draftPoolSize: 10,
            handSize: 5,
            turnTimerDuration: 15,
            draftTimerDuration: 30,
            deckType: .campaign
        )
    }
}
