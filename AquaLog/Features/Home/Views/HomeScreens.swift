import SwiftUI
import SwiftData
import Charts
import UIKit

extension ContentView {

    var homeScreen: some View {
        page {
            homeGreeting

            if aquariums.isEmpty {
                emptyAquariumCard
            } else if let tank = selectedAquarium {
                aquariumHero(tank)
                waterStabilityCard
                homeWaterParameters
                homeAttentionSection
                homeQuickActions
                homeCareSection
                homeRecentEvents
                if aquariums.count > 1 { homeAquariumSwitcher }
                recommendationCard
            }
        }
    }

    // MARK: - Header

    private var homeGreeting: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(currentGreeting.uppercased())
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(2.1)
                .foregroundStyle(AquaStyle.mint)
            HStack(alignment: .firstTextBaseline) {
                Text("Ваш подводный мир")
                    .font(.system(size: 27, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text(Date.now.formatted(.dateTime.day().month(.wide)))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(AquaStyle.muted)
            }
        }
        .padding(.top, 3)
    }

    private var currentGreeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12: return "Доброе утро"
        case 12..<18: return "Добрый день"
        case 18..<23: return "Добрый вечер"
        default: return "Доброй ночи"
        }
    }

    // MARK: - Aquarium hero

    private func aquariumHero(_ tank: Aquarium) -> some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let data = tank.photoData, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        LinearGradient(
                            colors: [Color(red: 0.04, green: 0.28, blue: 0.30), Color(red: 0.02, green: 0.11, blue: 0.18), Color(red: 0.02, green: 0.07, blue: 0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        Circle().fill(AquaStyle.mint.opacity(0.18)).frame(width: 190).blur(radius: 38).offset(x: 115, y: -35)
                        Image(systemName: "water.waves")
                            .font(.system(size: 92, weight: .ultraLight))
                            .foregroundStyle(.white.opacity(0.16))
                            .offset(x: 90, y: -25)
                    }
                }
            }
            .frame(height: 218)
            .frame(maxWidth: .infinity)
            .clipped()

            LinearGradient(
                colors: [.clear, .black.opacity(0.30), .black.opacity(0.82)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    Image(systemName: "water.waves")
                    Text(tank.kind)
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.88))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.white.opacity(0.15), in: Capsule())

                Text(tank.name)
                    .font(.system(size: 25, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                HStack(spacing: 14) {
                    Label("\(Int(tank.volume)) л", systemImage: "drop")
                    Label("\(fishCount) обит.", systemImage: "fish")
                    Label("\(plantCount) раст.", systemImage: "leaf")
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.82))
            }
            .padding(17)
        }
        .frame(height: 218)
        .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 25, style: .continuous)
                .stroke(.white.opacity(0.16), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.18), radius: 16, y: 8)
    }

    // MARK: - Water stability

    private var waterStabilityCard: some View {
        GlassPanel(padding: 17) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("СТАБИЛЬНОСТЬ ВОДЫ")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.5)
                            .foregroundStyle(AquaStyle.muted)
                        Text("По последним измерениям")
                            .font(.system(size: 11))
                            .foregroundStyle(AquaStyle.muted)
                    }
                    Spacer()
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(AquaStyle.mint)
                        .frame(width: 38, height: 38)
                        .background(AquaStyle.mint.opacity(0.12), in: Circle())
                }

                if let score = waterStabilityScore {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle().stroke(.white.opacity(0.08), lineWidth: 8)
                            Circle()
                                .trim(from: 0, to: CGFloat(score) / 100)
                                .stroke(stabilityColor(score), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            VStack(spacing: 0) {
                                Text("\(score)")
                                    .font(.system(size: 26, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                Text("/ 100")
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundStyle(AquaStyle.muted)
                            }
                        }
                        .frame(width: 82, height: 82)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(stabilityTitle(score))
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(stabilityColor(score))
                            Text(waterStabilitySummary)
                                .font(.system(size: 11))
                                .foregroundStyle(AquaStyle.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    Text("Ориентировочная оценка по внесённым NH₃/NH₄, NO₂ и NO₃. Не заменяет проверку параметров с учётом видов обитателей.")
                        .font(.system(size: 9))
                        .foregroundStyle(AquaStyle.muted.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    HStack(spacing: 13) {
                        Image(systemName: "testtube.2")
                            .font(.system(size: 24))
                            .foregroundStyle(AquaStyle.mint)
                            .frame(width: 54, height: 54)
                            .background(AquaStyle.mint.opacity(0.10), in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Пока недостаточно данных")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("Добавьте тесты аммиака, нитритов или нитратов, чтобы увидеть ориентировочную оценку.")
                                .font(.system(size: 11))
                                .foregroundStyle(AquaStyle.muted)
                        }
                    }
                    Button { activeSheet = .water } label: {
                        Label("Добавить измерение", systemImage: "plus")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AquaStyle.mint)
                    }
                }
            }
        }
    }

    private var waterStabilityScore: Int? {
        guard let latest = scopedMeasurements.first else { return nil }
        let values = [latest.ammonia, latest.nitrite, latest.nitrate].compactMap { $0 }
        guard !values.isEmpty else { return nil }
        var score = 100
        if let ammonia = latest.ammonia, ammonia > 0 { score -= 35 }
        if let nitrite = latest.nitrite, nitrite > 0 { score -= 35 }
        if let nitrate = latest.nitrate, nitrate > 40 { score -= 15 }
        return max(0, score)
    }

    private var waterStabilitySummary: String {
        guard let latest = scopedMeasurements.first else { return "Нет измерений" }
        var notes: [String] = []
        if let ammonia = latest.ammonia, ammonia > 0 { notes.append("есть аммиак/аммоний") }
        if let nitrite = latest.nitrite, nitrite > 0 { notes.append("обнаружены нитриты") }
        if let nitrate = latest.nitrate, nitrate > 40 { notes.append("повышены нитраты") }
        return notes.isEmpty ? "По записанным показателям нет отмеченных отклонений." : notes.joined(separator: " · ").capitalized + "."
    }

    private func stabilityTitle(_ score: Int) -> String {
        switch score {
        case 85...: return "Хорошая динамика"
        case 60..<85: return "Есть сигналы"
        default: return "Нужно внимание"
        }
    }

    private func stabilityColor(_ score: Int) -> Color {
        switch score {
        case 85...: return AquaStyle.mint
        case 60..<85: return .orange
        default: return .red.opacity(0.85)
        }
    }

    // MARK: - Water parameters

    private var homeWaterParameters: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .firstTextBaseline) {
                ScreenSectionTitle("Показатели воды", subtitle: "Последний тест")
                Spacer()
                Button { viewModel.selectTab(.water) } label: {
                    Text("Все")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AquaStyle.mint)
                }
            }

            let latest = scopedMeasurements.first
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9)], spacing: 9) {
                homeParameter("Температура", value: latest?.temperature, unit: "°C", icon: "thermometer", decimals: 1)
                homeParameter("pH", value: latest?.ph, unit: "", icon: "drop", decimals: 2)
                homeParameter("GH", value: latest?.gh, unit: "°dH", icon: "testtube.2", decimals: 1)
                homeParameter("KH", value: latest?.kh, unit: "°dH", icon: "water.waves", decimals: 1)
                homeParameter("NO₂", value: latest?.nitrite, unit: "мг/л", icon: "flask", decimals: 2)
                homeParameter("NO₃", value: latest?.nitrate, unit: "мг/л", icon: "leaf", decimals: 1)
            }
            if let date = latest?.date {
                Text("Обновлено: \(date.formatted(date: .abbreviated, time: .shortened))")
                    .font(.system(size: 9))
                    .foregroundStyle(AquaStyle.muted.opacity(0.75))
            } else {
                Text("Добавьте первое измерение, чтобы заполнить показатели.")
                    .font(.system(size: 10))
                    .foregroundStyle(AquaStyle.muted)
            }
        }
    }

    private func homeParameter(_ title: String, value: Double?, unit: String, icon: String, decimals: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AquaStyle.mint)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value.map { String(format: "%.*f", decimals, $0) } ?? "—")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
                if value != nil && !unit.isEmpty {
                    Text(unit).font(.system(size: 8)).foregroundStyle(AquaStyle.muted)
                }
            }
            Text(title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(AquaStyle.muted)
        }
        .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
        .padding(11)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.07), lineWidth: 1))
    }

    // MARK: - Attention

    private var homeAttentionSection: some View {
        let alerts = homeAttentionMessages
        return VStack(alignment: .leading, spacing: 10) {
            ScreenSectionTitle("Требует внимания", subtitle: "Сигналы по данным аквариума")
            if alerts.isEmpty {
                GlassPanel(padding: 14) {
                    HStack(spacing: 11) {
                        Image(systemName: scopedMeasurements.isEmpty ? "info.circle" : "checkmark.shield.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(AquaStyle.mint)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(scopedMeasurements.isEmpty ? "Начните с теста воды" : "Срочных сигналов нет")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                            Text(scopedMeasurements.isEmpty ? "После измерений здесь появятся важные наблюдения" : "Продолжайте регулярно записывать параметры и следить за уходом.")
                                .font(.system(size: 10))
                                .foregroundStyle(AquaStyle.muted)
                        }
                    }
                }
            } else {
                ForEach(Array(alerts.enumerated()), id: \.offset) { _, alert in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(.orange)
                            .padding(.top, 1)
                        Text(alert)
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.88))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(.orange.opacity(0.18), lineWidth: 1))
                }
            }
        }
    }

    private var homeAttentionMessages: [String] {
        var messages: [String] = []
        if let latest = scopedMeasurements.first {
            if let value = latest.ammonia, value > 0 { messages.append("В последнем тесте обнаружен аммиак/аммоний (\(String(format: "%.2f", value)) мг/л). Проверьте результат повторным тестом.") }
            if let value = latest.nitrite, value > 0 { messages.append("В последнем тесте обнаружены нитриты (\(String(format: "%.2f", value)) мг/л).") }
            if let value = latest.nitrate, value > 40 { messages.append("Нитраты выше 40 мг/л (\(String(format: "%.1f", value)) мг/л). Оцените показатель с учётом обитателей и типа аквариума.") }
        }
        let overdue = scopedTasks.filter { !$0.isDone && $0.dueDate < .now }
        if !overdue.isEmpty {
            messages.append("Просрочено задач ухода: \(overdue.count). Проверьте список напоминаний.")
        }
        return messages
    }

    // MARK: - Quick actions

    private var homeQuickActions: some View {
        HStack(spacing: 9) {
            quickAction("Тест воды", icon: "drop.fill", color: AquaStyle.blue) { activeSheet = .water }
            quickAction("Событие", icon: "plus", color: AquaStyle.mint) { activeSheet = .journal }
            quickAction("Напоминание", icon: "bell.badge", color: .orange) { activeSheet = .task }
        }
    }

    // MARK: - Care and events

    private var homeCareSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                ScreenSectionTitle("Ближайший уход", subtitle: "Запланированные задачи")
                Spacer()
                Button { viewModel.selectTab(.events) } label: {
                    Text("Все")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AquaStyle.mint)
                }
            }
            let pending = scopedTasks.filter { !$0.isDone }.sorted { $0.dueDate < $1.dueDate }
            if pending.isEmpty {
                GlassPanel(padding: 14) {
                    Label("Нет запланированных задач", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AquaStyle.mint)
                    Text("Добавьте напоминание о подмене воды или обслуживании.")
                        .font(.system(size: 10))
                        .foregroundStyle(AquaStyle.muted)
                        .padding(.top, 3)
                }
            } else {
                ForEach(pending.prefix(3)) { task in taskRow(task) }
            }
        }
    }

    private var homeRecentEvents: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                ScreenSectionTitle("Последние события", subtitle: "История аквариума")
                Spacer()
                Button { viewModel.selectTab(.events) } label: {
                    Text("Все")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AquaStyle.mint)
                }
            }
            if scopedEntries.isEmpty {
                emptyHint("Здесь появятся тесты воды, подмены и другие события.")
            } else {
                ForEach(scopedEntries.prefix(3)) { entry in journalRow(entry) }
            }
        }
    }

    private var homeAquariumSwitcher: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScreenSectionTitle("Мои аквариумы", subtitle: "Быстрое переключение")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    ForEach(aquariums) { tank in
                        Button { withAnimation(.spring(response: 0.32)) { viewModel.selectAquarium(tank.id) } } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "fish.fill")
                                    .foregroundStyle(tank.id == selectedAquarium?.id ? AquaStyle.background : AquaStyle.mint)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tank.name).font(.system(size: 11, weight: .semibold))
                                    Text("\(Int(tank.volume)) л · \(tank.kind)").font(.system(size: 9))
                                }
                            }
                            .foregroundStyle(tank.id == selectedAquarium?.id ? AquaStyle.background : .white)
                            .padding(.horizontal, 12).padding(.vertical, 10)
                            .background(tank.id == selectedAquarium?.id ? AquaStyle.mint : .white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Empty state and insights

    var emptyAquariumCard: some View {
        GlassPanel {
            VStack(spacing: 14) {
                Image(systemName: "water.waves").font(.system(size: 42)).foregroundStyle(AquaStyle.mint)
                Text("Начните с первого аквариума").font(.title3.bold()).foregroundStyle(.white)
                Text("Создайте профиль аквариума, чтобы записывать параметры воды, обитателей и уход.")
                    .font(.subheadline).multilineTextAlignment(.center).foregroundStyle(AquaStyle.muted)
                Button { activeSheet = .aquarium } label: {
                    Label("Создать аквариум", systemImage: "plus")
                        .font(.subheadline.bold()).foregroundStyle(AquaStyle.background)
                        .padding(.horizontal, 18).padding(.vertical, 12)
                        .background(AquaStyle.mint, in: Capsule())
                }
            }.frame(maxWidth: .infinity).padding(.vertical, 18)
        }
    }

    var recommendationCard: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 8) {
                Label("AquaLog Insights", systemImage: "sparkles")
                    .font(.subheadline.bold()).foregroundStyle(AquaStyle.mint)
                if scopedMeasurements.count < 2 {
                    Text("Добавьте несколько измерений в разные дни — тогда приложение сможет показать динамику параметров.")
                        .font(.caption).foregroundStyle(AquaStyle.muted)
                } else if let last = scopedMeasurements.first, let previous = scopedMeasurements.dropFirst().first {
                    if let pH = last.ph, let oldPH = previous.ph {
                        let delta = pH - oldPH
                        Text(delta == 0 ? "pH не изменился относительно предыдущего теста." :
                             "pH \(delta > 0 ? "вырос" : "снизился") на \(String(format: "%.2f", abs(delta))) относительно предыдущего теста.")
                            .font(.caption).foregroundStyle(AquaStyle.muted)
                    } else {
                        Text("Продолжайте регулярно записывать параметры, чтобы видеть изменения.")
                            .font(.caption).foregroundStyle(AquaStyle.muted)
                    }
                } else {
                    Text("Рекомендации появятся по мере накопления данных.")
                        .font(.caption).foregroundStyle(AquaStyle.muted)
                }
                Text("Это наблюдение по вашим записям, а не диагностика состояния аквариума.")
                    .font(.system(size: 10)).foregroundStyle(AquaStyle.muted.opacity(0.8))
            }
        }
    }
}
