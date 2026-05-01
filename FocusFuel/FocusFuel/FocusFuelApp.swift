// FocusFuel
// Created by Jibran Ahmed

import SwiftUI

@main
struct FocusFuelApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ActivityStore())
        }
    }
}
