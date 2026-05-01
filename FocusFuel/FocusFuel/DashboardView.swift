// FocusFuel
// Created by Jibran Ahmed

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: ActivityStore
    @State private var showGoalPicker = false
    @State private var animateRing = false

    var progress: Double {
        min(Double(store.todayCount) / Double(store.dailyGoal), 1.0)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {

                    // --- Ring Card ---
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .stroke(Color.orange.opacity(0.15), lineWidth: 20)
                                .frame(width: 200, height: 200)

                            Circle()
                                .trim(from: 0, to: animateRing ? progress : 0)
                                .stroke(
                                    LinearGradient(
                                        colors: [.orange, .yellow],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                                )
                                .frame(width: 200, height: 200)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.8), value: animateRing)

                            VStack(spacing: 4) {
                                Text("\(store.todayCount)")
                                    .font(.system(size: 48, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                Text("of \(store.dailyGoal)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }

                        Text(motivationText)
                            .font(.headline)
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)

                    // --- Stats Row ---
                    HStack(spacing: 16) {
                        StatCard(title: "Streak", value: "\(store.currentStreak)🔥", subtitle: "days")
                        StatCard(title: "Total", value: "\(store.totalActivities)", subtitle: "completed")
                    }

                    // --- Bar Chart ---
                    WeekBarChartView()
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)

                    // --- Log Button ---
                    Button(action: {
                        withAnimation { store.logActivity() }
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                            Text("Log Activity")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.orange, .yellow],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 4)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("FocusFuel")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showGoalPicker = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
            .sheet(isPresented: $showGoalPicker) {
                GoalPickerView()
            }
            .onAppear {
                animateRing = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    animateRing = true
                }
            }
            .onChange(of: store.todayCount) { _ in
                animateRing = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    animateRing = true
                }
            }
        }
    }

    var motivationText: String {
        switch progress {
        case 0:          return "Ready to crush your goal? 💥"
        case ..<0.5:     return "Keep going, you've got this!"
        case ..<1.0:     return "Almost there — finish strong! 🚀"
        default:         return "Goal crushed! Amazing work! 🎉"
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Week Bar Chart

struct WeekBarChartView: View {
    @EnvironmentObject var store: ActivityStore

    var maxCount: Int {
        max(store.weekData.map { $0.count }.max() ?? 1, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Week")
                .font(.headline)
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(store.weekData, id: \.day) { item in
                    VStack(spacing: 4) {
                        Text("\(item.count)")
                            .font(.caption2)
                            .foregroundColor(item.count > 0 ? .orange : .clear)

                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                item.count > 0
                                ? LinearGradient(colors: [.orange, .yellow], startPoint: .bottom, endPoint: .top)
                                : LinearGradient(colors: [Color(.systemGray5), Color(.systemGray5)], startPoint: .bottom, endPoint: .top)
                            )
                            .frame(height: CGFloat(item.count) / CGFloat(maxCount) * 100 + 4)
                            .animation(.easeInOut(duration: 0.5), value: item.count)

                        Text(item.day)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 130, alignment: .bottom)
        }
    }
}

// MARK: - Goal Picker

struct GoalPickerView: View {
    @EnvironmentObject var store: ActivityStore
    @Environment(\.dismiss) var dismiss
    @State private var goal: Double = 5

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Text("Daily Goal")
                    .font(.title2.bold())
                    .padding(.top)

                Text("\(Int(goal))")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)

                Slider(value: $goal, in: 1...50, step: 1)
                    .accentColor(.orange)
                    .padding(.horizontal)

                Text("activities per day")
                    .foregroundColor(.secondary)

                Spacer()
            }
            .padding()
            .navigationBarItems(
                leading: Button("Cancel") { dismiss() },
                trailing: Button("Save") {
                    store.setGoal(Int(goal))
                    dismiss()
                }.bold()
            )
            .onAppear { goal = Double(store.dailyGoal) }
        }
    }
}
