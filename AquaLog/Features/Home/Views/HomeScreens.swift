import SwiftUI
import SwiftData
import Charts

extension ContentView {

    var homeScreen: some View {
        page {
            ScreenTitle(eyebrow: "Ваш подводный мир", title: "Обзор")
            if aquariums.isEmpty {
                emptyAquariumCard
            } else {
                if let tank = selectedAquarium {
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(tank.name).font(.system(size: 22, weight: .semibold))
                                    Text("\(Int(tank.volume)) л · \(tank.kind)")
                                        .font(.system(size: 12)).foregroundStyle(AquaStyle.muted)
                                }
                                Spacer()
                                Image(systemName: "water.waves")
                                    .font(.system(size: 26)).foregroundStyle(AquaStyle.mint)
                                    .frame(width: 54, height: 54)
                                    .background(AquaStyle.mint.opacity(0.12), in: Circle())
                            }
                            Divider().overlay(.white.opacity(0.08))
                            HStack(spacing: 0) {
                                metric(value: "\(fishCount)", label: "обитателей", icon: "fish.fill")
                                Spacer()
                                metric(value: "\(plantCount)", label: "растений", icon: "leaf.fill")
                                Spacer()
                                metric(value: latestTemperature, label: "температура", icon: "thermometer")
                            }
                        }
                    }
                    HStack(spacing: 10) {
                        quickAction("Тест воды", icon: "drop.fill", color: AquaStyle.blue) { activeSheet = .water }
                        quickAction("Событие", icon: "plus", color: AquaStyle.mint) { activeSheet = .journal }
                        quickAction("Напоминание", icon: "bell.badge", color: .orange) { activeSheet = .task }
                    }
                    ScreenSectionTitle("Требует внимания", subtitle: "Ближайший уход")
                    let pending = scopedTasks.filter { !$0.isDone }
                    if pending.isEmpty {
                        GlassPanel {
                            Label("Нет запланированных задач", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(AquaStyle.mint)
                            Text("Добавьте напоминание о подмене воды или обслуживании.")
                                .font(.caption).foregroundStyle(AquaStyle.muted).padding(.top, 4)
                        }
                    } else {
                        ForEach(pending.prefix(3)) { task in taskRow(task) }
                    }
                    ScreenSectionTitle("Последние события", subtitle: "История аквариума")
                    if scopedEntries.isEmpty {
                        emptyHint("Здесь появятся тесты воды, подмены и другие события.")
                    } else {
                        ForEach(scopedEntries.prefix(3)) { entry in journalRow(entry) }
                    }
                    recommendationCard
                }
            }
            ScreenSectionTitle("Мои аквариумы", subtitle: "\(aquariums.count) всего")
            ForEach(aquariums) { tank in
                Button { viewModel.selectAquarium(tank.id) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "fish.fill").foregroundStyle(AquaStyle.mint)
                            .frame(width: 42, height: 42).background(AquaStyle.mint.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(tank.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                            Text("\(Int(tank.volume)) л · \(tank.kind)").font(.caption).foregroundStyle(AquaStyle.muted)
                        }
                        Spacer()
                        if tank.id == viewModel.selectedAquariumID { Image(systemName: "checkmark.circle.fill").foregroundStyle(AquaStyle.mint) }
                    }
                    .padding(12).background(AquaStyle.surface, in: RoundedRectangle(cornerRadius: 17))
                }.buttonStyle(.plain)
            }
            Button { activeSheet = .aquarium } label: {
                Label("Добавить аквариум", systemImage: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AquaStyle.mint)
                    .frame(maxWidth: .infinity).padding(14)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(AquaStyle.mint.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5])))
            }
        }
    }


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

    // MARK: Helpers

}
