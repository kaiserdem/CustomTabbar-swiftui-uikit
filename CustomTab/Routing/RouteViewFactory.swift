//
//  RouteViewFactory.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import SwiftUI

/// Maps a `ScreenRoute` to its SwiftUI view.
///
/// The `switch` is exhaustive with no `default` branch, so an unmapped route is a
/// compile-time error instead of an "Unknown screen" placeholder at runtime.
enum RouteViewFactory {
    @ViewBuilder
    static func makeView(for route: ScreenRoute) -> some View {
        switch route {
        case .main(.root):
            MainRootView()
        case .main(.details(let itemID)):
            MainDetailsView(itemID: itemID)

        case .lobby(.root):
            LobbyRootView()
        case .lobby(.details):
            LobbyDetailsView()

        case .menu(.root):
            MenuRootView()

        case .bonuses(.root):
            BonusesRootView()
        case .bonuses(.details(let bonusID)):
            BonusesDetailsView(bonusID: bonusID)

        case .profile(.root):
            ProfileRootView()
        case .profile(.details):
            ProfileDetailsView()
        }
    }
}
