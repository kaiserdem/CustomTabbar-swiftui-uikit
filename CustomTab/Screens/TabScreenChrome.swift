//
//  TabScreenChrome.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import CustomTabKit
import SwiftUI

/// Shared look of every demo screen: a full-bleed background, space kept for the
/// custom tab bar on root screens, and a dark appearance.
struct TabScreenChrome: ViewModifier {
    let background: Color
    let allowScrollUnderTabBar: Bool

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background {
                background
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea(edges: .all)
            }
            .tabBarSafeAreaInset()
            .ignoresSafeArea(allowScrollUnderTabBar ? .container : [], edges: allowScrollUnderTabBar ? [.bottom] : [])
            .environment(\.colorScheme, .dark)
            .toolbarBackground(background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

extension View {
    func tabScreenChrome(background: Color, allowScrollUnderTabBar: Bool = false) -> some View {
        modifier(TabScreenChrome(background: background, allowScrollUnderTabBar: allowScrollUnderTabBar))
    }
}
