//
//  ContentView.swift
//  StreakCalendar (App target)
//
//  Sidebar (Dashboard + tasks) with a detail pane.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: StreakStore

    enum SidebarItem: Hashable {
        case dashboard
        case task(UUID)
    }

    @State private var selection: SidebarItem? = .dashboard
    @State private var showingNew = false
    @State private var editing: HabitTask?

    private var activeTasks: [HabitTask] { store.tasks.filter { !$0.isArchived } }

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                Label("Dashboard", systemImage: "square.grid.2x2.fill")
                    .tag(SidebarItem.dashboard)

                Section("Tasks") {
                    ForEach(activeTasks) { task in
                        Label {
                            Text(task.name)
                        } icon: {
                            Image(systemName: task.icon).foregroundStyle(task.color)
                        }
                        .tag(SidebarItem.task(task.id))
                        .contextMenu {
                            Button("Edit…") { editing = task }
                            Button("Delete", role: .destructive) { delete(task) }
                        }
                    }
                }
            }
            .navigationSplitViewColumnWidth(min: 210, ideal: 240, max: 320)
            .safeAreaInset(edge: .bottom) {
                Button {
                    showingNew = true
                } label: {
                    Label("New Task", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(10)
            }
        } detail: {
            detail
        }
        .sheet(isPresented: $showingNew) {
            TaskEditorView(mode: .create)
                .environmentObject(store)
        }
        .sheet(item: $editing) { task in
            TaskEditorView(mode: .edit(task))
                .environmentObject(store)
        }
    }

    @ViewBuilder
    private var detail: some View {
        if let sel = selection, case let .task(id) = sel,
           let task = store.tasks.first(where: { $0.id == id }) {
            TaskCalendarView(taskID: id)
                .id(id)
                .toolbar {
                    ToolbarItem {
                        Button { editing = task } label: {
                            Label("Edit", systemImage: "slider.horizontal.3")
                        }
                    }
                }
        } else {
            DashboardView(
                onOpenTask: { selection = SidebarItem.task($0) },
                onNew: { showingNew = true },
                onEdit: { editing = $0 }
            )
        }
    }

    private func delete(_ task: HabitTask) {
        if let sel = selection, case let .task(id) = sel, id == task.id {
            selection = .dashboard
        }
        store.delete(task)
    }
}
