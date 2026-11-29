//
//  MainDetailsView.swift
//  CustomTab
//
//  Created by Yaroslav Holinskiy on 16/04/2026.
//

import CustomTabKit
import SwiftUI

struct MainDetailsView: View {
    @Environment(AppRouter.self) private var router

    let itemID: Int

    private let screenBackground = Color(red: 0.09, green: 0.12, blue: 0.28)

    var body: some View {
        VStack(spacing: 16) {
            Text("Details")
                .font(.title2)
                .bold()

            Text("Item #\(itemID)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button("Lobby: details in another tab") {
                router.selectTab(.lobby, setStack: [.lobby(.root), .lobby(.details)], animated: true)
            }

            Button("Back") {
                router.pop(animated: true)
            }
        }
        .padding()
        .tabScreenChrome(background: screenBackground)
    }
}
