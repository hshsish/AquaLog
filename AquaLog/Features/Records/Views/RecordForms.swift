import SwiftUI
import SwiftData
import UserNotifications

// MARK: - Add forms

struct AddRecordSheet: View {
    let type: AddSheet
    let aquarium: Aquarium?
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Group {
                if type == .aquarium { AquariumForm() }
                else if let aquarium {
                    switch type {
                    case .water: WaterForm(aquariumID: aquarium.id)
                    case .fish: LivestockForm(aquariumID: aquarium.id)
                    case .plant: PlantForm(aquariumID: aquarium.id)
                    case .journal: JournalForm(aquariumID: aquarium.id)
                    case .task: TaskForm(aquariumID: aquarium.id)
                    case .expense: ExpenseForm(aquariumID: aquarium.id)
                    case .aquarium: AquariumForm()
                    }
                } else {
                    ContentUnavailableView("Сначала создайте аквариум", systemImage: "fish")
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct FormScaffold<Content: View>: View {
    let title: String
    let saveTitle: String
    @ViewBuilder let content: Content
    let onSave: () -> Void
    var body: some View {
        Form {
            content
            Section {
                Button(saveTitle, action: onSave)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.headline)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AquaStyle.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AquariumForm: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var volume = "60"
    @State private var kind = "Пресноводный"
    @State private var notes = ""
    private let kinds = ["Пресноводный", "Морской", "Нано-аквариум", "Креветочник", "Палюдариум", "Рифовый"]
    var body: some View {
        FormScaffold(title: "Новый аквариум", saveTitle: "Создать аквариум") {
            TextField("Название", text: $name)
            HStack(spacing: 12) {
                TextField("Объём", text: $volume)
                    .keyboardType(.decimalPad)
                Text("литров")
                    .foregroundStyle(.secondary)
            }
            Picker("Тип", selection: $kind) { ForEach(kinds, id: \.self) { Text($0) } }
            TextField("Заметка (необязательно)", text: $notes, axis: .vertical)
        } onSave: {
            let value = Double(volume.replacingOccurrences(of: ",", with: ".")) ?? 0
            guard !name.trimmingCharacters(in: .whitespaces).isEmpty, value > 0 else { return }
            context.insert(Aquarium(name: name, volume: value, kind: kind, notes: notes))
            dismiss()
        }
    }
}

private struct WaterForm: View {
    let aquariumID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var temperature = ""
    @State private var ph = ""
    @State private var gh = ""
    @State private var kh = ""
    @State private var ammonia = ""
    @State private var nitrite = ""
    @State private var nitrate = ""
    @State private var phosphate = ""
    @State private var tds = ""
    @State private var oxygen = ""
    @State private var note = ""
    private func number(_ text: String) -> Double? { Double(text.replacingOccurrences(of: ",", with: ".")) }
    var body: some View {
        FormScaffold(title: "Тест воды", saveTitle: "Сохранить измерение") {
            DatePicker("Дата и время", selection: $date)
            Section("Основные параметры") {
                numericField("Температура", value: $temperature, unit: "°C")
                numericField("pH", value: $ph)
                numericField("GH", value: $gh, unit: "°dGH")
                numericField("KH", value: $kh, unit: "°dKH")
            }
            Section("Азотный цикл и другое") {
                numericField("Аммиак / аммоний", value: $ammonia, unit: "мг/л")
                numericField("Нитриты NO₂", value: $nitrite, unit: "мг/л")
                numericField("Нитраты NO₃", value: $nitrate, unit: "мг/л")
                numericField("Фосфаты PO₄", value: $phosphate, unit: "мг/л")
                numericField("TDS / EC", value: $tds, unit: "ppm")
                numericField("Кислород", value: $oxygen, unit: "мг/л")
            }
            Section("Заметка") { TextField("Например, после подмены воды", text: $note, axis: .vertical) }
        } onSave: {
            context.insert(WaterMeasurement(aquariumID: aquariumID, date: date,
                temperature: number(temperature), ph: number(ph), gh: number(gh), kh: number(kh),
                ammonia: number(ammonia), nitrite: number(nitrite), nitrate: number(nitrate),
                phosphate: number(phosphate), tds: number(tds), oxygen: number(oxygen), note: note))
            context.insert(JournalEntry(aquariumID: aquariumID, category: "Тест воды", title: "Измерение параметров воды", details: note))
            dismiss()
        }
    }

    private func numericField(_ title: String, value: Binding<String>, unit: String = "") -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("—", text: value).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 85)
            if !unit.isEmpty { Text(unit).foregroundStyle(.secondary).font(.caption) }
        }
    }
}

private struct LivestockForm: View {
    let aquariumID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var species = ""
    @State private var count = "1"
    @State private var health = "Здоров"
    @State private var notes = ""
    var body: some View {
        FormScaffold(title: "Новый обитатель", saveTitle: "Добавить") {
            TextField("Название / кличка", text: $name)
            TextField("Вид", text: $species)
            TextField("Количество", text: $count).keyboardType(.numberPad)
            Picker("Состояние", selection: $health) {
                Text("Здоров").tag("Здоров")
                Text("Наблюдать").tag("Наблюдать")
                Text("Болеет").tag("Болеет")
                Text("На карантине").tag("На карантине")
            }
            TextField("Заметки, поведение, аппетит", text: $notes, axis: .vertical)
        } onSave: {
            guard !name.isEmpty else { return }
            context.insert(Livestock(aquariumID: aquariumID, name: name, species: species,
                                     count: max(1, Int(count) ?? 1), health: health, notes: notes))
            context.insert(JournalEntry(aquariumID: aquariumID, category: "Обитатели", title: "Добавлен обитатель: \(name)", details: species))
            dismiss()
        }
    }
}

private struct PlantForm: View {
    let aquariumID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var quantity = "1"
    @State private var notes = ""
    var body: some View {
        FormScaffold(title: "Новое растение", saveTitle: "Добавить растение") {
            TextField("Название", text: $name)
            TextField("Количество", text: $quantity).keyboardType(.numberPad)
            TextField("Состояние и уход", text: $notes, axis: .vertical)
        } onSave: {
            guard !name.isEmpty else { return }
            context.insert(AquariumPlant(aquariumID: aquariumID, name: name, quantity: max(1, Int(quantity) ?? 1), notes: notes))
            context.insert(JournalEntry(aquariumID: aquariumID, category: "Растения", title: "Добавлено растение: \(name)", details: notes))
            dismiss()
        }
    }
}

private struct JournalForm: View {
    let aquariumID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var category = "Подмена воды"
    @State private var title = ""
    @State private var details = ""
    private let categories = ["Подмена воды", "Кормление", "Тест воды", "Растения", "Лечение", "Оборудование", "Обслуживание", "Наблюдение", "Другое"]
    var body: some View {
        FormScaffold(title: "Новая запись", saveTitle: "Сохранить запись") {
            Picker("Категория", selection: $category) { ForEach(categories, id: \.self) { Text($0) } }
            TextField("Заголовок", text: $title)
            TextField("Подробности", text: $details, axis: .vertical)
        } onSave: {
            let finalTitle = title.isEmpty ? category : title
            context.insert(JournalEntry(aquariumID: aquariumID, category: category, title: finalTitle, details: details))
            dismiss()
        }
    }
}

private struct TaskForm: View {
    let aquariumID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = "Подмена воды"
    @State private var category = "Подмена воды"
    @State private var dueDate = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
    @State private var repeats = "Не повторять"
    @State private var isSaving = false
    @State private var alertMessage: String?
    @State private var showAlert = false

    private let categories = [
        "Подмена воды",
        "Покормить рыб",
        "Измерить показатели воды",
        "Почистить фильтр",
        "Промыть губку фильтра",
        "Заменить фильтрующие наполнители",
        "Проверить температуру",
        "Долить испарившуюся воду",
        "Очистить стёкла",
        "Просифонить грунт",
        "Обрезать растения",
        "Внести удобрения",
        "Проверить оборудование",
        "Другое"
    ]
    private let repeatOptions = ["Не повторять", "Ежедневно", "Еженедельно", "Ежемесячно"]

    var body: some View {
        FormScaffold(title: "Задача ухода", saveTitle: isSaving ? "Создаём…" : "Создать напоминание") {
            Section("Что нужно сделать?") {
                Picker("Тип ухода", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                TextField("Название напоминания", text: $title)
                    .onChange(of: category) { oldValue, newValue in
                        if title.isEmpty || title == oldValue {
                            title = newValue == "Другое" ? "" : newValue
                        }
                    }
            }
            DatePicker("Дата и время", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
            Picker("Повтор", selection: $repeats) {
                ForEach(repeatOptions, id: \.self) { Text($0) }
            }
            Section("Уведомление") {
                Label("AquaLog напомнит в выбранное время, даже если приложение закрыто", systemImage: "bell.badge")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label("Можно настроить разовое или повторяющееся напоминание", systemImage: "repeat")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } onSave: {
            guard !isSaving else { return }
            Task { await createTask() }
        }
        .disabled(isSaving)
        .alert("Напоминания", isPresented: $showAlert) {
            Button("Понятно") {
                if alertMessage?.hasPrefix("Задача создана") == true {
                    dismiss()
                }
            }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    @MainActor
    private func createTask() async {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else {
            alertMessage = "Укажите название задачи."
            showAlert = true
            return
        }

        let isRepeating = repeats != "Не повторять"
        guard isRepeating || dueDate > .now else {
            alertMessage = "Для разового напоминания выберите время в будущем."
            showAlert = true
            return
        }

        isSaving = true
        defer { isSaving = false }

        let permissionGranted = await LocalNotificationService.requestAuthorization()
        let task = CareTask(
            aquariumID: aquariumID,
            title: cleanTitle,
            category: category,
            dueDate: dueDate,
            repeats: isRepeating ? repeats : ""
        )

        context.insert(task)
        context.insert(JournalEntry(
            aquariumID: aquariumID,
            category: "Уход",
            title: "Создано напоминание: \(cleanTitle)",
            details: category
        ))

        do {
            try context.save()
        } catch {
            context.delete(task)
            alertMessage = "Не удалось сохранить задачу: \(error.localizedDescription)"
            showAlert = true
            return
        }

        guard permissionGranted else {
            alertMessage = "Задача создана, но уведомления запрещены. Разрешите уведомления для AquaLog в настройках iPhone."
            showAlert = true
            return
        }

        do {
            try await LocalNotificationService.schedule(task: task)
            alertMessage = "Задача создана. Уведомление настроено."
        } catch {
            alertMessage = "Задача создана, но уведомление не удалось запланировать: \(error.localizedDescription). Проверьте настройки уведомлений iPhone."
        }
        showAlert = true
    }
}

private struct ExpenseForm: View {
    let aquariumID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var category = "Оборудование"
    @State private var amount = ""
    @State private var note = ""
    private let categories = ["Оборудование", "Корм", "Рыбы и другие обитатели", "Растения", "Тесты и препараты", "Удобрения", "Электричество", "Другое"]
    var body: some View {
        FormScaffold(title: "Новый расход", saveTitle: "Сохранить расход") {
            TextField("На что потрачено", text: $title)
            Picker("Категория", selection: $category) { ForEach(categories, id: \.self) { Text($0) } }
            TextField("Сумма", text: $amount).keyboardType(.decimalPad)
            TextField("Заметка", text: $note, axis: .vertical)
        } onSave: {
            let value = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
            guard !title.isEmpty, value > 0 else { return }
            context.insert(Expense(aquariumID: aquariumID, title: title, category: category, amount: value, note: note))
            dismiss()
        }
    }
}

