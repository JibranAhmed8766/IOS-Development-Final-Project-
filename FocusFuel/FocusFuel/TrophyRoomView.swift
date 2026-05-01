// FocusFuel
// Created by Jibran Ahmed

import SwiftUI

struct TrophyRoomView: View {
    @EnvironmentObject var store: ActivityStore

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Header progress
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Total Activities")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(store.totalActivities)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                        }
                        Spacer()
                        Text("🏅 Trophy Room")
                            .font(.title3)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)

                    // Trophies grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(allTrophies) { trophy in
                            TrophyCard(trophy: trophy, unlocked: store.totalActivities >= trophy.required)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Trophy Room")
        }
    }
}

// MARK: - Trophy Card

struct TrophyCard: View {
    let trophy: Trophy
    let unlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            Text(trophy.emoji)
                .font(.system(size: 48))
                .opacity(unlocked ? 1.0 : 0.2)
                .grayscale(unlocked ? 0 : 1)

            Text(trophy.name)
                .font(.headline)
                .foregroundColor(unlocked ? .primary : .secondary)

            Text(trophy.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            if unlocked {
                Text("✓ Unlocked")
                    .font(.caption2.bold())
                    .foregroundColor(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.green.opacity(0.12))
                    .cornerRadius(8)
            } else {
                Text("\(trophy.required) needed")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.systemGray5))
                    .cornerRadius(8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            unlocked
            ? LinearGradient(colors: [Color.orange.opacity(0.12), Color.yellow.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
            : LinearGradient(colors: [Color(.systemBackground), Color(.systemBackground)], startPoint: .top, endPoint: .bottom)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(unlocked ? Color.orange.opacity(0.3) : Color.clear, lineWidth: 1.5)
        )
        .cornerRadius(18)
        .shadow(color: unlocked ? Color.orange.opacity(0.15) : Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
    }
}
