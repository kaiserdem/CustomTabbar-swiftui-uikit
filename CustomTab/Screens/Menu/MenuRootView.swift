//
//  MenuRootView.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import CustomTabKit
import SwiftUI

struct MenuRootView: View {
    @Environment(AppRouter.self) private var router

    private let screenBackground = Color(red: 0.14, green: 0.07, blue: 0.20)

    var body: some View {
        VStack(spacing: 16) {
            Text("Menu")
                .font(.title2)
                .bold()

            Button("Profile details") {
                router.selectTab(.profile, setStack: [.profile(.root), .profile(.details)], animated: true)
            }

            Button("Bonuses: details") {
                router.selectTab(.bonuses, setStack: [.bonuses(.root), .bonuses(.details(bonusID: "welcome"))], animated: true)
            }
        }
        .padding()
        .tabScreenChrome(background: screenBackground)
    }
}
