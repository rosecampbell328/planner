import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: PlannerModel
    @AppStorage("showsCompleted") private var showsCompleted = false
    @State private var isConfirmingClear = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleBar
            if let message = model.errorMessage {
                ErrorBanner(message: message)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if model.sections.isEmpty {
                        emptyState
                    }
                    ForEach(model.sections) { section in
                        TaskSectionView(section: section)
                    }
                    if !model.completedTasks.isEmpty {
                        completedSection
                    }
                }
                .padding([.horizontal, .bottom], 20)
            }
        }
        .frame(minWidth: 340, minHeight: 400)
        .background(Theme.background)
        .foregroundStyle(Theme.text)
        .font(Theme.body)
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $model.isAddingTask) {
            AddTaskSheet()
                .environmentObject(model)
        }
        .onOpenURL { url in
            if url.scheme == "planned", url.host() == "add" {
                model.isAddingTask = true
            }
        }
    }

    private var titleBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Planner")
                    .font(Theme.title)
                Text(model.now, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(Theme.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Button {
                model.isAddingTask = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)
            .help("New task (⌘N)")
            .accessibilityLabel("New task")
        }
        .padding(20)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 34))
                .foregroundStyle(Theme.accent)
            Text("Nothing planned. Time for tea!")
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    private var completedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button {
                    withAnimation(.snappy) { showsCompleted.toggle() }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .rotationEffect(.degrees(showsCompleted ? 90 : 0))
                        Text("Completed")
                            .font(Theme.header)
                        Text("\(model.completedTasks.count)")
                            .font(Theme.caption)
                    }
                    .contentShape(Rectangle())
                }
                Spacer()
                if showsCompleted {
                    Button("Clear completed") { isConfirmingClear = true }
                        .font(Theme.caption)
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(Theme.muted)
            .padding(.horizontal, 4)

            if showsCompleted {
                TaskCard(tasks: model.completedTasks) { TaskRow(task: $0) }
            }
        }
        .confirmationDialog("Delete all completed tasks?", isPresented: $isConfirmingClear) {
            Button("Clear Completed", role: .destructive) { model.clearCompleted() }
        } message: {
            Text("This can't be undone.")
        }
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(Theme.caption)
            .foregroundStyle(Theme.overdue)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
    }
}
