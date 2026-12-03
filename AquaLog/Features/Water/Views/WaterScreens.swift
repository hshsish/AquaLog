import SwiftUI
import SwiftData
import Charts

extension ContentView {

    var waterScreen: some View {
        page {
            ScreenTitle(eyebrow: "Параметры среды", title: "Вода")
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("История измерений").font(.headline)
                    Text("Отслеживайте изменения во времени").font(.caption).foregroundStyle(AquaStyle.muted)
                }
                Spacer()
                addButton("Тест", icon: "plus") { activeSheet = .water }
            }
            if let latest = scopedMeasurements.first {
                GlassPanel {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Последний тест").font(.headline)
                            Spacer()
                            Text(latest.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption).foregroundStyle(AquaStyle.muted)
                        }
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            waterValue("Температура", latest.temperature, unit: "°C", icon: "thermometer")
                            waterValue("pH", latest.ph, unit: "", icon: "drop")
                            waterValue("GH", latest.gh, unit: "°dGH", icon: "water.waves")
                            waterValue("KH", latest.kh, unit: "°dKH", icon: "water.waves")
                            waterValue("Аммиак", latest.ammonia, unit: "мг/л", icon: "exclamationmark.triangle")
                            waterValue("Нитриты", latest.nitrite, unit: "мг/л", icon: "testtube.2")
                            waterValue("Нитраты", latest.nitrate, unit: "мг/л", icon: "leaf")
                            waterValue("Фосфаты", latest.phosphate, unit: "мг/л", icon: "atom")
                            waterValue("TDS", latest.tds, unit: "ppm", icon: "drop")
                        }
                    }
                }
            } else {
                emptyHint("Добавьте первое измерение, чтобы начать историю параметров.")
            }
            ScreenSectionTitle("Динамика", subtitle: "Последние 30 дней")
            parameterChart
            ScreenSectionTitle("Все измерения", subtitle: "\(scopedMeasurements.count) записей")
            if scopedMeasurements.isEmpty {
                emptyHint("Измерения будут отображаться здесь в обратном хронологическом порядке.")
            } else {
                ForEach(scopedMeasurements) { measurement in
                    GlassPanel(padding: 13) {
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(measurement.date.formatted(date: .long, time: .shortened)).font(.subheadline.weight(.semibold))
                                Text(measurementSummary(measurement)).font(.caption).foregroundStyle(AquaStyle.muted)
                            }
                            Spacer()
                            Button(role: .destructive) { context.delete(measurement) } label: {
                                Image(systemName: "trash").foregroundStyle(.white.opacity(0.45))
                            }
                        }
                    }
                }
            }
        }
    }


    var parameterChart: some View {
        let points = scopedMeasurements.reversed().compactMap { item -> WaterPoint? in
            guard let value = item.ph else { return nil }
            return WaterPoint(date: item.date, value: value)
        }
        return GlassPanel {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("pH").font(.headline)
                    Spacer()
                    Text("Единицы pH").font(.caption).foregroundStyle(AquaStyle.muted)
                }
                if points.count > 1 {
                    Chart(points) { point in
                        AreaMark(x: .value("Дата", point.date), yStart: .value("Мин", 0), yEnd: .value("pH", point.value))
                            .foregroundStyle(LinearGradient(colors: [AquaStyle.mint.opacity(0.25), .clear], startPoint: .top, endPoint: .bottom))
                        LineMark(x: .value("Дата", point.date), y: .value("pH", point.value))
                            .foregroundStyle(AquaStyle.mint).lineStyle(StrokeStyle(lineWidth: 2.5))
                        PointMark(x: .value("Дата", point.date), y: .value("pH", point.value))
                            .foregroundStyle(.white)
                    }
                    .chartYScale(domain: 0...14)
                    .frame(height: 170)
                } else {
                    Text("Для графика добавьте минимум два измерения pH.")
                        .font(.caption).foregroundStyle(AquaStyle.muted).frame(height: 120)
                }
            }
        }
    }

}
