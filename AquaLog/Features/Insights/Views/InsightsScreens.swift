import SwiftUI
import SwiftData
import Charts

extension ContentView {

    var insightsScreen: some View {
        page {
            ScreenTitle(eyebrow: "Данные и закономерности", title: "Аналитика")
            if selectedAquarium == nil {
                emptyHint("Добавьте аквариум, чтобы собирать статистику.")
            } else {
                HStack(spacing: 10) {
                    statCard("Измерения", value: "\(scopedMeasurements.count)", icon: "drop.fill", action: {})
                    statCard("События", value: "\(scopedEntries.count)", icon: "book.fill", action: {})
                    statCard("Задачи", value: "\(scopedTasks.filter { $0.isDone }.count)/\(scopedTasks.count)", icon: "checkmark.circle", action: {})
                }
                ScreenSectionTitle("Параметры воды", subtitle: "По сохранённым данным")
                GlassPanel {
                    VStack(spacing: 13) {
                        statisticLine("Средний pH", value: average(\.ph).map { String(format: "%.2f", $0) } ?? "—")
                        statisticLine("Средняя температура", value: average(\.temperature).map { String(format: "%.1f °C", $0) } ?? "—")
                        statisticLine("Средние нитраты", value: average(\.nitrate).map { String(format: "%.1f мг/л", $0) } ?? "—")
                        statisticLine("Средний TDS", value: average(\.tds).map { String(format: "%.0f ppm", $0) } ?? "—")
                    }
                }
                ScreenSectionTitle("Уход", subtitle: "Выполнение задач")
                let completed = scopedTasks.filter { $0.isDone }.count
                let progress = scopedTasks.isEmpty ? 0.0 : Double(completed) / Double(scopedTasks.count)
                GlassPanel {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Выполнено").font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(Int(progress * 100))%").font(.title3.bold()).foregroundStyle(AquaStyle.mint)
                        }
                        ProgressView(value: progress).tint(AquaStyle.mint)
                        Text("\(completed) из \(scopedTasks.count) задач отмечено выполненными")
                            .font(.caption).foregroundStyle(AquaStyle.muted)
                    }
                }
                ScreenSectionTitle("Финансы", subtitle: "Расходы на аквариум")
                GlassPanel {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Всего расходов").font(.caption).foregroundStyle(AquaStyle.muted)
                            Text(expenseTotal.formatted(.currency(code: "RUB")))
                                .font(.title2.bold())
                        }
                        Spacer()
                        Button { activeSheet = .expense } label: {
                            Label("Добавить", systemImage: "plus").font(.caption.bold())
                                .padding(10).background(AquaStyle.mint.opacity(0.14), in: Capsule())
                        }
                    }
                }
                ScreenSectionTitle("Выводы", subtitle: "На основе ваших записей")
                recommendationCard
            }
        }
    }

}
