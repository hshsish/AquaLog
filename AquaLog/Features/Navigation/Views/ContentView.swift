import SwiftUI
import SwiftData
import Charts

// MARK: - Design

// MARK: - Root

struct ContentView: View {
    @Environment(\.modelContext) var context
    @Query(sort: \Aquarium.createdAt) var aquariums: [Aquarium]
    @Query(sort: \WaterMeasurement.date, order: .reverse) var measurements: [WaterMeasurement]
    @Query(sort: \Livestock.addedAt, order: .reverse) var livestock: [Livestock]
    @Query(sort: \AquariumPlant.plantedAt, order: .reverse) var plants: [AquariumPlant]
    @Query(sort: \JournalEntry.date, order: .reverse) var entries: [JournalEntry]
    @Query(sort: \CareTask.dueDate) var tasks: [CareTask]
    @Query(sort: \Expense.date, order: .reverse) var expenses: [Expense]

    @StateObject var viewModel = MainTabViewModel()
    @AppStorage("aqualog.hasCompletedWelcome") var hasCompletedWelcome = false
    
    @State var activeSheet: AddSheet?
    @State var showingSettings = false
    @State private var editingEntry: JournalEntry?
    @State private var editingTask: CareTask?
    @State private var selectedTimelineItem: AquariumTimelineItem?
    @State private var selectedTimelineFilter: TimelineListFilter?

    var selectedAquarium: Aquarium? {
        aquariums.first(where: { $0.id == viewModel.selectedAquariumID }) ?? aquariums.first
    }
    var aquariumID: UUID? { selectedAquarium?.id }

    var body: some View {
        ZStack {
            AquaStyle.background.ignoresSafeArea()
            ambientBackground
            VStack(spacing: 0) {
                topBar
                Group {
                    switch viewModel.selectedTab {
                    case .home: homeScreen
                    case .water: waterScreen
                    case .life: lifeScreen
                    case .insights: insightsScreen
                    case .events: eventsScreen
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                bottomBar
            }
            if !hasCompletedWelcome {
                WelcomeView(
                    onComplete: { withAnimation(.easeInOut(duration: 0.35)) { hasCompletedWelcome = true } },
                    onCreateFirstAquarium: {
                        withAnimation(.easeInOut(duration: 0.35)) { hasCompletedWelcome = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { activeSheet = .aquarium }
                    }
                )
                .transition(.opacity)
                .zIndex(10)
            }
        }
        .preferredColorScheme(.dark)
        .tint(AquaStyle.mint)
        .sheet(item: $activeSheet) { sheet in
            AddRecordSheet(type: sheet, aquarium: selectedAquarium)
                .presentationDetents(sheet == .aquarium ? [.medium, .large] : [.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $editingEntry) { entry in
            EditJournalEntrySheet(entry: entry)
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $editingTask) { task in
            EditCareTaskSheet(task: task)
                .presentationDetents([.large])
        }
        .sheet(item: $selectedTimelineItem) { item in
            TimelineDetailSheet(item: item)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedTimelineFilter) { filter in
            TimelineListSheet(title: filter.title, items: timelineItems(for: filter))
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsScreen(aquariums: aquariums, expenses: expenses, tasks: tasks, exportViewModel: AppDependencies.makeExportViewModel(context: context), settingsViewModel: AppDependencies.makeSettingsViewModel(context: context))
                .presentationDetents([.large])
        }
        .task {
            await LocalNotificationService.reschedule(tasks: tasks)
        }
        .onChange(of: aquariums.count) { _, _ in
            if viewModel.selectedAquariumID == nil { viewModel.selectedAquariumID = aquariums.first?.id }
        }
    }

    var ambientBackground: some View {
        GeometryReader { geo in
            Circle().fill(AquaStyle.blue.opacity(0.12)).frame(width: 260)
                .blur(radius: 70).offset(x: geo.size.width - 170, y: 80)
            Circle().fill(AquaStyle.mint.opacity(0.09)).frame(width: 230)
                .blur(radius: 75).offset(x: -110, y: geo.size.height * 0.55)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    var topBar: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "water.waves")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(AquaStyle.mint)
                Text("AquaLog")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            Spacer()
            if !aquariums.isEmpty {
                Menu {
                    ForEach(aquariums) { tank in
                        Button {
                            viewModel.selectAquarium(tank.id)
                        } label: {
                            if tank.id == viewModel.selectedAquariumID {
                                Label(tank.name, systemImage: "checkmark")
                            } else { Text(tank.name) }
                        }
                    }
                    Divider()
                    Button { activeSheet = .aquarium } label: {
                        Label("Добавить аквариум", systemImage: "plus")
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "fish")
                        Text(selectedAquarium?.name ?? "Аквариум")
                            .lineLimit(1)
                        Image(systemName: "chevron.down").font(.caption2)
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 9)
                    .background(.white.opacity(0.09), in: Capsule())
                }
            }
            Button { showingSettings = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.08), in: Circle())
            }
        }
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 14)
    }

    var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                Button { withAnimation(.spring(response: 0.3)) { viewModel.selectTab(tab) } } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.icon).font(.system(size: 17, weight: .semibold))
                        Text(tab.rawValue).font(.system(size: 9, weight: .medium))
                    }
                    .foregroundStyle(viewModel.selectedTab == tab ? AquaStyle.mint : AquaStyle.muted)
                    .frame(maxWidth: .infinity).padding(.vertical, 11)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 7)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 1) }
    }

    func page<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18, content: content)
                .padding(.horizontal, 18).padding(.top, 8).padding(.bottom, 28)
        }
    }

    var eventsScreen: some View {
        page {
            ScreenSectionTitle("История аквариума", subtitle: "Все события и напоминания в одном месте")
            HStack(spacing: 10) {
                statCard("События", value: "\(scopedEntries.count)", icon: "clock") {
                    selectedTimelineFilter = .events
                }
                statCard("Напоминания", value: "\(scopedTasks.filter { !$0.isDone }.count)", icon: "bell") {
                    selectedTimelineFilter = .reminders
                }
                statCard("Выполнено", value: "\(scopedTasks.filter(\.isDone).count)", icon: "checkmark.circle") {
                    selectedTimelineFilter = .completed
                }
            }
            HStack {
                Text("Хронология").font(.headline)
                Spacer()
                addButton("Добавить событие", icon: "plus") { activeSheet = .journal }
            }
            if timelineItems.isEmpty {
                emptyHint("Здесь будут собираться измерения воды, обслуживание, кормление, изменения в аквариуме и напоминания.")
            } else {
                ForEach(timelineItems) { item in
                    switch item {
                    case .entry(let entry):
                        GlassPanel(padding: 13) {
                            HStack(alignment: .top, spacing: 11) {
                                Image(systemName: iconForCategory(entry.category))
                                    .foregroundStyle(AquaStyle.mint)
                                    .frame(width: 36, height: 36)
                                    .background(AquaStyle.mint.opacity(0.12), in: Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.title).font(.subheadline.bold())
                                    Text(entry.category).font(.caption2.weight(.semibold)).foregroundStyle(AquaStyle.mint)
                                    if !entry.details.isEmpty {
                                        Text(entry.details).font(.caption).foregroundStyle(AquaStyle.muted)
                                    }
                                    Text(entry.date.formatted(date: .long, time: .shortened))
                                        .font(.system(size: 10)).foregroundStyle(AquaStyle.muted)
                                }
                                Spacer(minLength: 0)
                                Menu {
                                    Button { editingEntry = entry } label: { Label("Редактировать", systemImage: "pencil") }
                                    Button(role: .destructive) { context.delete(entry) } label: { Label("Удалить", systemImage: "trash") }
                                } label: {
                                    Image(systemName: "ellipsis").foregroundStyle(AquaStyle.muted).padding(6)
                                }
                            }
                        }
                        .contentShape(RoundedRectangle(cornerRadius: 20))
                        .onTapGesture { selectedTimelineItem = .entry(entry) }
                    case .task(let task):
                        GlassPanel(padding: 13) {
                            HStack(alignment: .top, spacing: 11) {
                                Button {
                                    task.isDone.toggle()
                                    if task.isDone {
                                        LocalNotificationService.cancel(taskID: task.id)
                                        context.insert(JournalEntry(aquariumID: task.aquariumID, category: "Уход", title: "Выполнено: \(task.title)", details: "Задача отмечена выполненной."))
                                    } else {
                                        Task { try? await LocalNotificationService.schedule(task: task) }
                                    }
                                } label: {
                                    Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                                        .font(.title2).foregroundStyle(task.isDone ? AquaStyle.mint : AquaStyle.muted)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(task.title).font(.subheadline.bold())
                                        .strikethrough(task.isDone)
                                    Text(task.category).font(.caption2.weight(.semibold)).foregroundStyle(AquaStyle.mint)
                                    Text("Напоминание · \(task.dueDate.formatted(date: .long, time: .shortened))")
                                        .font(.system(size: 10)).foregroundStyle(AquaStyle.muted)
                                    if !task.repeats.isEmpty {
                                        Text("Повтор: \(task.repeats)").font(.caption2).foregroundStyle(AquaStyle.muted)
                                    }
                                    if task.isDone { Text("Выполнено").font(.caption2.bold()).foregroundStyle(AquaStyle.mint) }
                                }
                                Spacer(minLength: 0)
                                Menu {
                                    Button { editingTask = task } label: { Label("Редактировать", systemImage: "pencil") }
                                    Button(role: .destructive) {
                                        LocalNotificationService.cancel(taskID: task.id)
                                        context.delete(task)
                                    } label: { Label("Удалить", systemImage: "trash") }
                                } label: {
                                    Image(systemName: "ellipsis").foregroundStyle(AquaStyle.muted).padding(6)
                                }
                            }
                        }
                        .contentShape(RoundedRectangle(cornerRadius: 20))
                        .onTapGesture { selectedTimelineItem = .task(task) }
                    }
                }
            }
        }
    }

    var timelineItems: [AquariumTimelineItem] {
        let entryItems = scopedEntries.map { AquariumTimelineItem.entry($0) }
        let taskItems = scopedTasks.map { AquariumTimelineItem.task($0) }
        return (entryItems + taskItems).sorted { $0.date > $1.date }
    }

    private func timelineItems(for filter: TimelineListFilter) -> [AquariumTimelineItem] {
        switch filter {
        case .events:
            return scopedEntries.map { .entry($0) }.sorted { $0.date > $1.date }
        case .reminders:
            return scopedTasks.filter { !$0.isDone }.map { .task($0) }.sorted { $0.date > $1.date }
        case .completed:
            return scopedTasks.filter(\.isDone).map { .task($0) }.sorted { $0.date > $1.date }
        }
    }

    var scopedMeasurements: [WaterMeasurement] { measurements.filter { $0.aquariumID == aquariumID } }
    var scopedLivestock: [Livestock] { livestock.filter { $0.aquariumID == aquariumID } }
    var scopedPlants: [AquariumPlant] { plants.filter { $0.aquariumID == aquariumID } }
    var scopedEntries: [JournalEntry] { entries.filter { $0.aquariumID == aquariumID } }
    var scopedTasks: [CareTask] { tasks.filter { $0.aquariumID == aquariumID } }
    var scopedExpenses: [Expense] { expenses.filter { $0.aquariumID == aquariumID } }
    var fishCount: Int { scopedLivestock.reduce(0) { $0 + $1.count } }
    var plantCount: Int { scopedPlants.reduce(0) { $0 + $1.quantity } }
    var latestTemperature: String {
        guard let value = scopedMeasurements.first?.temperature else { return "—" }
        return String(format: "%.1f°", value)
    }
    var expenseTotal: Double { scopedExpenses.reduce(0) { $0 + $1.amount } }

    func average(_ keyPath: KeyPath<WaterMeasurement, Double?>) -> Double? {
        let values = scopedMeasurements.compactMap { $0[keyPath: keyPath] }
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    func metric(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).font(.caption).foregroundStyle(AquaStyle.mint)
            Text(value).font(.system(size: 18, weight: .semibold, design: .rounded))
            Text(label).font(.system(size: 9)).foregroundStyle(AquaStyle.muted)
        }
    }

    func waterValue(_ title: String, _ value: Double?, unit: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Image(systemName: icon).font(.caption).foregroundStyle(AquaStyle.mint)
            Text(value.map { String(format: "%.2f", $0) } ?? "—")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
            Text(title + (unit.isEmpty ? "" : " · \(unit)"))
                .font(.system(size: 9)).foregroundStyle(AquaStyle.muted).lineLimit(1)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    func quickAction(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(color).frame(width: 42, height: 42)
                    .background(color.opacity(0.13), in: Circle())
                Text(title).font(.system(size: 10, weight: .medium)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }.frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(AquaStyle.surface, in: RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(.plain)
    }

    func addButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon).font(.caption.bold())
                .foregroundStyle(AquaStyle.mint)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(AquaStyle.mint.opacity(0.12), in: Capsule())
        }
    }

    func emptyHint(_ text: String) -> some View {
        GlassPanel {
            Text(text).font(.caption).foregroundStyle(AquaStyle.muted)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 5)
        }
    }

    func journalRow(_ entry: JournalEntry) -> some View {
        GlassPanel(padding: 13) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: iconForCategory(entry.category))
                    .foregroundStyle(AquaStyle.mint).frame(width: 36, height: 36)
                    .background(AquaStyle.mint.opacity(0.12), in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(entry.title).font(.subheadline.bold())
                        Spacer()
                        Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 10)).foregroundStyle(AquaStyle.muted)
                    }
                    Text(entry.category).font(.system(size: 10, weight: .semibold)).foregroundStyle(AquaStyle.mint)
                    if !entry.details.isEmpty { Text(entry.details).font(.caption).foregroundStyle(AquaStyle.muted) }
                }
                Spacer(minLength: 0)
                Button(role: .destructive) { context.delete(entry) } label: {
                    Image(systemName: "trash").font(.caption).foregroundStyle(.white.opacity(0.35))
                }
            }
        }
    }

    func taskRow(_ task: CareTask) -> some View {
        GlassPanel(padding: 12) {
            HStack(spacing: 10) {
                Button {
                    task.isDone.toggle()
                    if task.isDone {
                        LocalNotificationService.cancel(taskID: task.id)
                        context.insert(JournalEntry(aquariumID: task.aquariumID, category: "Уход", title: "Выполнено: \(task.title)", details: "Задача отмечена выполненной."))
                    } else {
                        Task { try? await LocalNotificationService.schedule(task: task) }
                    }
                } label: {
                    Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                        .font(.title3).foregroundStyle(task.isDone ? AquaStyle.mint : AquaStyle.muted)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(task.title).font(.subheadline.weight(.semibold))
                        .strikethrough(task.isDone).foregroundStyle(task.isDone ? AquaStyle.muted : .white)
                    Text("\(task.category) · \(task.dueDate.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption2).foregroundStyle(AquaStyle.muted)
                }
                Spacer()
                if !task.repeats.isEmpty { Text(task.repeats).font(.system(size: 9)).foregroundStyle(AquaStyle.mint) }
            }
        }
    }

    func statisticLine(_ title: String, value: String) -> some View {
        HStack {
            Text(title).font(.caption).foregroundStyle(AquaStyle.muted)
            Spacer()
            Text(value).font(.subheadline.weight(.semibold))
        }
    }

    func statCard(_ title: String, value: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: icon).foregroundStyle(AquaStyle.mint)
                Text(value).font(.title2.bold())
                Text(title).font(.system(size: 10)).foregroundStyle(AquaStyle.muted)
            }
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .padding(13)
            .background(AquaStyle.surface, in: RoundedRectangle(cornerRadius: 17))
            .contentShape(RoundedRectangle(cornerRadius: 17))
        }
        .buttonStyle(.plain)
    }

    func measurementSummary(_ m: WaterMeasurement) -> String {
        let values = [
            m.ph.map { "pH \(String(format: "%.2f", $0))" },
            m.temperature.map { "\(String(format: "%.1f", $0)) °C" },
            m.nitrate.map { "NO₃ \(String(format: "%.1f", $0))" }
        ].compactMap { $0 }
        return values.isEmpty ? "Без числовых параметров" : values.joined(separator: " · ")
    }

    func iconForCategory(_ category: String) -> String {
        switch category {
        case "Подмена воды": "arrow.trianglehead.2.clockwise"
        case "Кормление", "Покормить рыб": "fish"
        case "Тест воды", "Измерить показатели воды": "drop"
        case "Растения": "leaf"
        case "Лечение": "cross.case"
        case "Оборудование", "Чистка фильтра", "Почистить фильтр": "gearshape"
        default: "book"
        }
    }
}


enum AquariumTimelineItem: Identifiable {
    case entry(JournalEntry)
    case task(CareTask)

    var id: String {
        switch self {
        case .entry(let value): "entry-\(value.id.uuidString)"
        case .task(let value): "task-\(value.id.uuidString)"
        }
    }

    var date: Date {
        switch self {
        case .entry(let value): value.date
        case .task(let value): value.dueDate
        }
    }
}


private enum TimelineListFilter: String, Identifiable {
    case events, reminders, completed
    var id: String { rawValue }
    var title: String {
        switch self {
        case .events: "События"
        case .reminders: "Напоминания"
        case .completed: "Выполнено"
        }
    }
}

private struct TimelineListSheet: View {
    let title: String
    let items: [AquariumTimelineItem]
    @Environment(\.dismiss) private var dismiss
    @State private var editingTask: CareTask?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 10) {
                    if items.isEmpty {
                        ContentUnavailableView("Пока пусто", systemImage: "tray", description: Text("Здесь появятся записи этого раздела."))
                            .padding(.top, 36)
                    } else {
                        ForEach(items) { item in
                            GlassPanel(padding: 14) {
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: listIcon(for: item))
                                        .foregroundStyle(AquaStyle.mint)
                                        .frame(width: 36, height: 36)
                                        .background(AquaStyle.mint.opacity(0.12), in: Circle())
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(listTitle(for: item)).font(.subheadline.bold())
                                        Text(listSubtitle(for: item)).font(.caption2.weight(.semibold)).foregroundStyle(AquaStyle.mint)
                                        Text(item.date.formatted(date: .long, time: .shortened))
                                            .font(.system(size: 10)).foregroundStyle(AquaStyle.muted)
                                        if let details = listDetails(for: item), !details.isEmpty {
                                            Text(details).font(.caption).foregroundStyle(AquaStyle.muted).lineLimit(3)
                                        }
                                    }
                                    Spacer(minLength: 0)
                                    if case .task(let task) = item, !task.isDone {
                                        Button {
                                            editingTask = task
                                        } label: {
                                            Image(systemName: "pencil")
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundStyle(AquaStyle.mint)
                                                .frame(width: 34, height: 34)
                                                .background(AquaStyle.mint.opacity(0.12), in: Circle())
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Редактировать напоминание")
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(18)
            }
            .background(AquaStyle.background.ignoresSafeArea())
            .sheet(item: $editingTask) { task in
                EditCareTaskSheet(task: task)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func listTitle(for item: AquariumTimelineItem) -> String {
        switch item {
        case .entry(let entry): entry.title
        case .task(let task): task.title
        }
    }
    private func listSubtitle(for item: AquariumTimelineItem) -> String {
        switch item {
        case .entry(let entry): entry.category
        case .task(let task): task.category
        }
    }
    private func listIcon(for item: AquariumTimelineItem) -> String {
        switch item {
        case .entry: "calendar"
        case .task(let task): task.isDone ? "checkmark.circle.fill" : "bell"
        }
    }
    private func listDetails(for item: AquariumTimelineItem) -> String? {
        switch item {
        case .entry(let entry): entry.details
        case .task(let task): task.repeats.isEmpty ? nil : "Повтор: \(task.repeats)"
        }
    }
}

private struct TimelineDetailSheet: View {
    let item: AquariumTimelineItem

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    switch item {
                    case .entry(let entry):
                        detailHeader(icon: "calendar", title: entry.title, subtitle: "Событие")
                        detailRow("Категория", value: entry.category, icon: "tag")
                        detailRow("Дата и время", value: entry.date.formatted(date: .long, time: .shortened), icon: "clock")
                        detailSection("Что произошло", text: entry.details.isEmpty ? "Подробности не добавлены" : entry.details)
                    case .task(let task):
                        detailHeader(icon: task.isDone ? "checkmark.circle.fill" : "bell", title: task.title, subtitle: task.isDone ? "Выполненное напоминание" : "Напоминание")
                        HStack(spacing: 8) {
                            Image(systemName: task.isDone ? "checkmark.circle.fill" : "clock")
                                .foregroundStyle(task.isDone ? AquaStyle.mint : AquaStyle.blue)
                            Text(task.isDone ? "Выполнено" : "Ожидает выполнения")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(task.isDone ? AquaStyle.mint : .white)
                            Spacer()
                        }
                        .padding(14)
                        .background((task.isDone ? AquaStyle.mint : AquaStyle.blue).opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                        detailRow("Тип ухода", value: task.category, icon: "tag")
                        detailRow(task.isDone ? "Было запланировано" : "Дата и время", value: task.dueDate.formatted(date: .long, time: .shortened), icon: "calendar")
                        detailRow("Повторение", value: task.repeats.isEmpty ? "Не повторяется" : task.repeats, icon: "repeat")
                        detailSection("О напоминании", text: task.isDone ? "Это напоминание уже отмечено выполненным." : "Это запланированная задача по уходу за аквариумом. Отметьте её выполненной после завершения.")
                    }
                }
                .padding(20)
            }
            .background(AquaStyle.background.ignoresSafeArea())
            .navigationTitle("Детали")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Готово") { dismissSheet() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @Environment(\.dismiss) private var dismiss
    private func dismissSheet() { dismiss() }

    private func detailHeader(icon: String, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AquaStyle.mint)
                .frame(width: 54, height: 54)
                .background(AquaStyle.mint.opacity(0.13), in: RoundedRectangle(cornerRadius: 18))
            Text(subtitle.uppercased())
                .font(.caption2.weight(.bold)).tracking(1.2).foregroundStyle(AquaStyle.mint)
            Text(title).font(.title2.bold()).foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    private func detailRow(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(AquaStyle.mint).frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.caption).foregroundStyle(AquaStyle.muted)
                Text(value).font(.subheadline.weight(.medium)).foregroundStyle(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 15))
    }

    private func detailSection(_ title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline).foregroundStyle(.white)
            Text(text).font(.subheadline).foregroundStyle(AquaStyle.muted).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(15)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct EditJournalEntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var category: String
    @State private var title: String
    @State private var details: String
    @State private var date: Date

    let entry: JournalEntry
    private let categories = ["Подмена воды", "Кормление", "Тест воды", "Растения", "Лечение", "Оборудование", "Обслуживание", "Наблюдение", "Уход", "Обитатели", "Другое"]

    init(entry: JournalEntry) {
        self.entry = entry
        _category = State(initialValue: entry.category)
        _title = State(initialValue: entry.title)
        _details = State(initialValue: entry.details)
        _date = State(initialValue: entry.date)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Категория", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                TextField("Название события", text: $title)
                TextField("Подробности", text: $details, axis: .vertical)
                DatePicker("Дата и время", selection: $date)
            }
            .navigationTitle("Редактировать событие")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        entry.category = category
                        entry.title = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? category : title
                        entry.details = details
                        entry.date = date
                        dismiss()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct EditCareTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var category: String
    @State private var dueDate: Date
    @State private var repeats: String

    let task: CareTask
    private let categories = ["Подмена воды", "Покормить рыб", "Измерить показатели воды", "Почистить фильтр", "Промыть губку фильтра", "Заменить фильтрующие наполнители", "Проверить температуру", "Долить испарившуюся воду", "Очистить стёкла", "Просифонить грунт", "Обрезать растения", "Внести удобрения", "Проверить оборудование", "Другое"]
    private let repeatOptions = ["Не повторять", "Ежедневно", "Еженедельно", "Ежемесячно"]

    init(task: CareTask) {
        self.task = task
        _title = State(initialValue: task.title)
        _category = State(initialValue: task.category)
        _dueDate = State(initialValue: task.dueDate)
        _repeats = State(initialValue: task.repeats.isEmpty ? "Не повторять" : task.repeats)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Тип ухода", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0) }
                }
                TextField("Название", text: $title)
                DatePicker("Дата и время", selection: $dueDate)
                Picker("Повтор", selection: $repeats) {
                    ForEach(repeatOptions, id: \.self) { Text($0) }
                }
                if task.isDone {
                    Text("Это напоминание уже отмечено выполненным. После сохранения оно останется выполненным.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Изменить напоминание")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { saveChanges() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func saveChanges() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        task.title = cleanTitle
        task.category = category
        task.dueDate = dueDate
        task.repeats = repeats == "Не повторять" ? "" : repeats
        LocalNotificationService.cancel(taskID: task.id)
        if !task.isDone {
            Task { try? await LocalNotificationService.schedule(task: task) }
        }
        dismiss()
    }
}
