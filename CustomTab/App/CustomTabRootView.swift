//
//  CustomTabRootView.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import CustomTabKit
import SwiftUI

struct CustomTabRootView: View {
    @State private var router = AppRouter(initialTab: .main)

    var body: some View {
        CustomTabView(router: router, items: Self.tabBarItems) { route in
            RouteViewFactory.makeView(for: route)
        }
        .ignoresSafeArea(.all)
        .preferredColorScheme(.dark)
    }

    private static let tabBarItems: [TabBarItem<TabIdentifier>] = [
        TabBarItem(tab: .main, title: "Main", systemImage: "house", iconSize: 31),
        TabBarItem(tab: .lobby, title: "Lobby", systemImage: "play"),
        TabBarItem(tab: .menu, title: "Menu", systemImage: "list.bullet", isCenter: true),
        TabBarItem(tab: .bonuses, title: "Bonuses", systemImage: "gift"),
        TabBarItem(tab: .profile, title: "Profile", systemImage: "person"),
    ]
}
