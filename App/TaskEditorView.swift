//
//  TaskEditorView.swift
//  StreakCalendar (App target)
//
//  Create / edit a task: name, icon, color, and target type.
//

import SwiftUI

struct TaskEditorView: View {
    enum Mode {
        case create
        case edit(HabitTask)
    }

    @EnvironmentObject var store: StreakStore
    @Environment(\.dismiss) private var dismiss

    let mode: Mode

    @State private var name = ""
    @State private var icon = "flame.fill"
    @State private var colorHex = Palette.options[0]
    @State private var targetType: TargetType = .daily
    @State private var weeklyTarget = 5
    @State private var editingID: UUID?

    private let icons = [
        "flame.fill", "figure.run", "book.fill", "dumbbell.fill",
        "drop.fill", "leaf.fill", "brain.head.profile", "cup.and.saucer.fill",
        "bed.double.fill", "pencil", "music.note", "heart.fill",
        "pawprint.fill", "fork.knife", "laptopcomputer", "paintbrush.fill"
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(editingID == nil ? "New Task" : "Edit Task")
                    .font(.title2).bold()
                Spacer()
            }
            .padding()

            Divider()

            Form {
                Section("Name") {
                    TextField("e.g. Meditate", text: $name)
                        .textFieldStyle(.roundedBorder)
                }

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 8) {
                        ForEach(icons, id: \.self) { symbol in
                            Image(systemName: symbol)
                                .font(.system(size: 15))
                                .frame(width: 36, height: 36)
                                .background(
                                    RoundedRectangle(cornerRadius: 9)
                                        .fill(icon == symbol ? Color(hex: colorHex).opacity(0.25)
                                                             : Color.secondary.opacity(0.08))
                                )
                                .foregroundStyle(icon == symbol ? Color(hex: colorHex) : .primary)
                                .contentShape(Rectangle())
                                .onTapGesture { icon = symbol }
                        }
                    }
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(Palette.options, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 30, height: 30)
                                .overlay(Circle().stroke(Color.primary, lineWidth: colorHex == hex ? 2.5 : 0))
                                .contentShape(Circle())
                                .onTapGesture { colorHex = hex }
                        }
                    }
                }

                Section("Target") {
                    Picker("Type", selection: $targetType) {
                        ForEach(TargetType.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    if targetType == .weekly {
                        Stepper("\(weeklyTarget) times per week", value: $weeklyTarget, in: 1...7)
                    } else {
                        Text("Complete every day to keep the streak.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .formStyle(.grouped)

            Divider()

            HStack {
                if editingID != nil {
                    Button("Delete", role: .destructive) {
                        if let id = editingID, let task = store.tasks.first(where: { $0.id == id }) {
                            store.delete(task)
                        }
                        dismiss()
                    }
                }
                Spacer()
                Button("Cancel") { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Save") { save() }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()
        }
        .frame(width: 470, height: 640)
        .onAppear(perform: loadIfEditing)
    }

    private func loadIfEditing() {
        if case let .edit(task) = mode {
            editingID = task.id
            name = task.name
            icon = task.icon
            colorHex = task.colorHex
            targetType = task.targetType
            weeklyTarget = task.weeklyTarget
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        if let id = editingID, var task = store.tasks.first(where: { $0.id == id }) {
            task.name = trimmed
            task.icon = icon
            task.colorHex = colorHex
            task.targetType = targetType
            task.weeklyTarget = weeklyTarget
            store.update(task)
        } else {
            var task = HabitTask(name: trimmed)
            task.icon = icon
            task.colorHex = colorHex
            task.targetType = targetType
            task.weeklyTarget = weeklyTarget
            store.add(task)
        }
        dismiss()
    }
}
