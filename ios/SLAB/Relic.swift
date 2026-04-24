import Foundation

enum Relic: String, CaseIterable, Equatable, Codable {
    case ironShield
    case quickDraw
    case scavenger
    case lastStand
    case curseWard
    case echoBoost

    var name: String {
        switch self {
        case .ironShield: return "IRON SHIELD"
        case .quickDraw: return "QUICK DRAW"
        case .scavenger: return "SCAVENGER"
        case .lastStand: return "LAST STAND"
        case .curseWard: return "CURSE WARD"
        case .echoBoost: return "ECHO BOOST"
        }
    }

    var icon: String {
        switch self {
        case .ironShield: return "shield.fill"
        case .quickDraw: return "hare.fill"
        case .scavenger: return "magnifyingglass"
        case .lastStand: return "heart.fill"
        case .curseWard: return "xmark.shield.fill"
        case .echoBoost: return "waveform"
        }
    }

    var description: String {
        switch self {
        case .ironShield: return "REDUCE BOLT DRAW PENALTY BY 1"
        case .quickDraw: return "DRAW AN EXTRA CARD AT ROUND START"
        case .scavenger: return "DRAW 2, KEEP 1 WHEN DRAWING"
        case .lastStand: return "SAFETY NET: DRAW 1 WHEN DOWN TO LAST CARD"
        case .curseWard: return "IGNORE CURSE EFFECTS PLAYED ON YOU"
        case .echoBoost: return "ECHO GIVES +1 BONUS DRAW"
        }
    }
}
