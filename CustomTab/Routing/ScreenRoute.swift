//
//  ScreenRoute.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import Foundation

/// A screen in a tab's navigation stack, described as data rather than a `View`.
///
/// Every case wraps a per-tab route enum, so a route always knows which tab it
/// belongs to and the compiler checks both the destination and its parameters.
/// Adding a screen means adding a case; `RouteViewFactory` then fails to compile
/// until the new case is mapped to a view.
nonisolated enum ScreenRoute: Hashable, Sendable {
    case main(MainRoute)
    case lobby(LobbyRoute)
    case menu(MenuRoute)
    case bonuses(BonusesRoute)
    case profile(ProfileRoute)

    /// The tab whose navigation stack owns this route.
    var tab: TabIdentifier {
        switch self {
        case .main: .main
        case .lobby: .lobby
        case .menu: .menu
        case .bonuses: .bonuses
        case .profile: .profile
        }
    }

    /// Whether this route is the root screen of its tab.
    var isRoot: Bool {
        self == tab.rootRoute
    }
}

nonisolated enum MainRoute: Hashable, Sendable {
    case root
    case details(itemID: Int)
}

nonisolated enum LobbyRoute: Hashable, Sendable {
    case root
    case details
}

nonisolated enum MenuRoute: Hashable, Sendable {
    case root
}

nonisolated enum BonusesRoute: Hashable, Sendable {
    case root
    case details(bonusID: String)
}

nonisolated enum ProfileRoute: Hashable, Sendable {
    case root
    case details
}

nonisolated extension TabIdentifier {
    /// The screen every stack of this tab starts with.
    var rootRoute: ScreenRoute {
        switch self {
        case .main: .main(.root)
        case .lobby: .lobby(.root)
        case .menu: .menu(.root)
        case .bonuses: .bonuses(.root)
        case .profile: .profile(.root)
        }
    }
}
