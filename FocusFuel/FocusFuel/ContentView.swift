// FocusFuel
// Created by Jibran Ahmed

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: ActivityStore
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.pie.fill")
                }
                .tag(0)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "list.bullet.rectangle")
                }
                .tag(1)

            TrophyRoomView()
                .tabItem {
                    Label("Trophies", systemImage: "trophy.fill")
                }
                .tag(2)
        }
        .accentColor(.orange)
    }
}
