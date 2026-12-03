import SwiftUI
import SwiftData

// MARK: - Settings and export

struct SettingsScreen: View {
    let aquariums: [Aquarium]
    let expenses: [Expense]
    let tasks: [CareTask]
    @Environment(\.dismiss) private var dismiss
    @StateObject private var exportViewModel: ExportViewModel
    @State private var showingExport = false
    @State private var showingDeleteAlert = false
    @State private var selectedAquarium: Aquarium?
    @ObservedObject var settingsViewModel: SettingsViewModel

    init(aquariums: [Aquarium], expenses: [Expense], tasks: [CareTask],
         exportViewModel: ExportViewModel, settingsViewModel: SettingsViewModel) {
        self.aquariums = aquariums
        self.expenses = expenses
        self.tasks = tasks
        self.settingsViewModel = settingsViewModel
        _exportViewModel = StateObject(wrappedValue: exportViewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Данные") {
                    HStack { Text("Аквариумов"); Spacer(); Text("\(aquariums.count)").foregroundStyle(.secondary) }
                    HStack { Text("Расходов"); Spacer(); Text("\(expenses.count)").foregroundStyle(.secondary) }
                    HStack { Text("Задач"); Spacer(); Text("\(tasks.count)").foregroundStyle(.secondary) }
                    Button {
                        exportViewModel.prepareExport()
                        showingExport = exportViewModel.errorMessage == nil
                    } label: {
                        Label("Экспортировать данные (JSON)", systemImage: "square.and.arrow.up")
                    }
                    if let error = exportViewModel.errorMessage {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                    if let error = settingsViewModel.errorMessage {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                }
                Section("Управление аквариумами") {
                    ForEach(aquariums) { aquarium in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(aquarium.name)
                                Text("\(Int(aquarium.volume)) л · \(aquarium.kind)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                selectedAquarium = aquarium
                                showingDeleteAlert = true
                            } label: { Image(systemName: "trash") }
                        }
                    }
                }
                Section("О приложении") {
                    LabeledContent("AquaLog", value: "Версия 1.0")
                    Text("Данные хранятся локально на устройстве. Приложение не отправляет записи на сервер.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Настройки")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Готово") { dismiss() } } }
            .alert("Удалить аквариум?", isPresented: $showingDeleteAlert) {
                Button("Отмена", role: .cancel) { selectedAquarium = nil }
                Button("Удалить всё", role: .destructive) {
                    if let aquarium = selectedAquarium { settingsViewModel.deleteAquarium(id: aquarium.id) }
                    selectedAquarium = nil
                }
            } message: {
                Text("Будут удалены аквариум и все связанные с ним измерения, записи, обитатели, растения, задачи и расходы.")
            }
            .sheet(isPresented: $showingExport) {
                NavigationStack {
                    ScrollView {
                        Text(exportViewModel.exportJSON)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .padding()
                    }
                    .navigationTitle("Экспорт JSON")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            ShareLink(item: exportViewModel.exportJSON)
                        }
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }




}
