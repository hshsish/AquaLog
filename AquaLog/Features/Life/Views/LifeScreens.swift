import SwiftUI
import SwiftData
import Charts

extension ContentView {

    var lifeScreen: some View {
        page {
            ScreenTitle(eyebrow: "Экосистема", title: "Жизнь")
            HStack(spacing: 10) {
                quickAction("Добавить обитателя", icon: "fish.fill", color: AquaStyle.mint) { activeSheet = .fish }
                quickAction("Добавить растение", icon: "leaf.fill", color: AquaStyle.blue) { activeSheet = .plant }
            }
            ScreenSectionTitle("Обитатели", subtitle: "\(scopedLivestock.reduce(0) { $0 + $1.count }) всего")
            if scopedLivestock.isEmpty { emptyHint("Добавьте рыб, креветок, улиток или других обитателей.") }
            ForEach(scopedLivestock) { fish in
                GlassPanel(padding: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: "fish.fill").font(.title2).foregroundStyle(AquaStyle.mint)
                            .frame(width: 42, height: 42).background(AquaStyle.mint.opacity(0.12), in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(fish.name).font(.subheadline.bold())
                            Text("\(fish.species) · \(fish.count) шт.").font(.caption).foregroundStyle(AquaStyle.muted)
                            Text("Состояние: \(fish.health)").font(.caption2).foregroundStyle(fish.health == "Здоров" ? AquaStyle.mint : .orange)
                        }
                        Spacer()
                        Button(role: .destructive) { context.delete(fish) } label: { Image(systemName: "trash").foregroundStyle(.white.opacity(0.4)) }
                    }
                }
            }
            ScreenSectionTitle("Растения", subtitle: "\(scopedPlants.count) видов")
            if scopedPlants.isEmpty { emptyHint("Добавьте растения и отмечайте их рост, обрезку и состояние.") }
            ForEach(scopedPlants) { plant in
                GlassPanel(padding: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: "leaf.fill").font(.title2).foregroundStyle(AquaStyle.mint)
                            .frame(width: 42, height: 42).background(AquaStyle.mint.opacity(0.12), in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(plant.name).font(.subheadline.bold())
                            Text("\(plant.quantity) шт. · добавлено \(plant.plantedAt.formatted(date: .abbreviated, time: .omitted))")
                                .font(.caption).foregroundStyle(AquaStyle.muted)
                            if !plant.notes.isEmpty { Text(plant.notes).font(.caption2).foregroundStyle(AquaStyle.muted) }
                        }
                        Spacer()
                        Button(role: .destructive) { context.delete(plant) } label: { Image(systemName: "trash").foregroundStyle(.white.opacity(0.4)) }
                    }
                }
            }
        }
    }

}
