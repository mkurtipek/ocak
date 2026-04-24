import SwiftUI

nonisolated enum CardColor: String, CaseIterable, Equatable, Sendable {
    case red, yellow, blue, green, black

    var swiftColor: Color {
        switch self {
        case .red: return Palette.red
        case .yellow: return Palette.yellow
        case .blue: return Palette.blue
        case .green: return Palette.green
        case .black: return Palette.cardBlack
        }
    }

    var textColor: Color {
        switch self {
        case .yellow: return Palette.ink
        default: return .white
        }
    }
}

nonisolated enum CardSymbol: String, CaseIterable, Equatable, Sendable {
    case circle, square, triangle, cross, star, bolt

    var sfSymbol: String {
        switch self {
        case .circle: return "circle.fill"
        case .square: return "square.fill"
        case .triangle: return "triangle.fill"
        case .cross: return "plus"
        case .star: return "star.fill"
        case .bolt: return "bolt.fill"
        }
    }
}

nonisolated enum CardKind: Equatable, Sendable {
    case standard
    case skip
    case reverse
    case swap
    case bolt
    case wild
    case curse
    case echo

    var label: String {
        switch self {
        case .standard: return ""
        case .skip: return "SKIP"
        case .reverse: return "REV"
        case .swap: return "SWAP"
        case .bolt: return "+2"
        case .wild: return "WILD"
        case .curse: return "CURSE"
        case .echo: return "ECHO"
        }
    }

    var isSpecial: Bool { self != .standard }
}

nonisolated struct Card: Identifiable, Equatable, Sendable {
    let id: UUID
    let kind: CardKind
    let color: CardColor
    let number: Int?
    let symbol: CardSymbol

    init(id: UUID = UUID(), kind: CardKind, color: CardColor, number: Int?, symbol: CardSymbol) {
        self.id = id
        self.kind = kind
        self.color = color
        self.number = number
        self.symbol = symbol
    }
}

struct Player: Identifiable, Equatable {
    let id: Int
    var name: String
    var hand: [Card]
    var relics: [Relic] = []
    let team: Int
}
