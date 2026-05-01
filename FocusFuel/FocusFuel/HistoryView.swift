// FocusFuel
// Created by Jibran Ahmed

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: ActivityStore
    @State private var editingEntry: ActivityEntry? = nil
    @State private var editCount: String = ""

    var sortedEntries: [ActivityEntry] {
        store.entries.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationView {
            Group {
                if store.entries.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary.opacity(0.4))
                        Text("No entries yet")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        Text("Log an activity from the Dashboard to get started.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    List {
                        ForEach(sortedEntries) { entry in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.date, style: .date)
                                        .font(.headline)
                                    Text(entry.date, style: .time)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                HStack(spacing: 4) {
                                    Text("\(entry.count)")
                                        .font(.system(size: 22, weight: .bold, design: .rounded))
                                        .foregroundColor(.orange)
                                    Text("activities")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Button {
                                    editingEntry = entry
                                    editCount = "\(entry.count)"
                                } label: {
                                    Image(systemName: "pencil.circle.fill")
                                        .foregroundColor(.orange)
                                        .font(.title3)
                                }
                                .buttonStyle(BorderlessButtonStyle())
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { i in
                                store.deleteEntry(sortedEntries[i])
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("History Log")
            .toolbar {
                EditButton()
            }
            .sheet(item: $editingEntry) { entry in
                EditEntryView(entry: entry, countText: $editCount) {
                    if let count = Int(editCount) {
                        store.updateEntry(entry, count: count)
                    }
                    editingEntry = nil
                }
            }
        }
    }
}

// MARK: - Edit Entry Sheet

struct EditEntryView: View {
    let entry: ActivityEntry
    @Binding var countText: String
    let onSave: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Text("Edit Entry")
                    .font(.title2.bold())
                    .padding(.top)

                Text(entry.date, style: .date)
                    .foregroundColor(.secondary)

                TextField("Count", text: $countText)
                    .keyboardType(.numberPad)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color(.systemGroupedBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)

                Text("activities")
                    .foregroundColor(.secondary)

                Spacer()
            }
            .padding()
            .navigationBarItems(
                leading: Button("Cancel") { dismiss() },
                trailing: Button("Save") {
                    onSave()
                    dismiss()
                }.bold()
            )
        }
    }
}
