import SwiftUI
import Observation

enum AppRoute: Equatable {
    case hub
    case classic(GameConfig)
    case campaign(GameConfig)
}

@Observable
@MainActor
final class AppStore {
    var route: AppRoute = .hub
    let metaStore = MetaStore()
}
