import SwiftUI

struct EcosystemOrbView: View {
    let reduceMotion: Bool
    @State private var floats = false
    @State private var ripple = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: "2DD4BF").opacity(0.24), lineWidth: 1)
                .padding(3)
                .scaleEffect(ripple ? 1.13 : 0.92)
                .opacity(ripple ? 0.2 : 0.8)
            Circle()
                .stroke(Color(hex: "6EE7B7").opacity(0.17), lineWidth: 1)
                .padding(17)
                .scaleEffect(ripple ? 1.06 : 0.94)
                .opacity(ripple ? 0.35 : 0.8)

            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: "2DD4BF").opacity(0.24), Color(hex: "064E3B").opacity(0.82), Color(hex: "031B18").opacity(0.98)], startPoint: .topLeading, endPoint: .bottomTrailing))
                Circle().fill(.ultraThinMaterial).opacity(0.18)
                OrbAquascape()
                    .clipShape(Circle().inset(by: 2))
                Circle().stroke(.white.opacity(0.24), lineWidth: 1)
                Circle().stroke(Color(hex: "5EEAD4").opacity(0.24), lineWidth: 1).padding(5)
                LinearGradient(colors: [.white.opacity(0.22), .clear, .black.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .clipShape(Circle())
            }
            .padding(31)
            .shadow(color: Color(hex: "2DD4BF").opacity(0.27), radius: 32, y: 8)
            .offset(y: floats ? -7 : 7)

            telemetryPill(icon: "circle.fill", title: "pH 6.8", subtitle: "Стабильно", tint: Color(hex: "6EE7B7"))
                .offset(x: -89, y: -70)
            telemetryPill(icon: "thermometer.medium", title: "24.8 °C", subtitle: "Температура", tint: Color(hex: "99F6E4"))
                .offset(x: 87, y: 83)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) { floats = true }
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) { ripple = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Подводная экосистема с рыбками и водными растениями")
    }

    private func telemetryPill(icon: String, title: String, subtitle: String, tint: Color) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(tint)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text(subtitle).font(.system(size: 8, weight: .medium)).foregroundStyle(.white.opacity(0.62))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(.white.opacity(0.17), lineWidth: 1))
        .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
    }
}

private struct OrbAquascape: View {
    @State private var fishOffset: CGFloat = -8
    @State private var plantSway = false

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                LinearGradient(colors: [Color(hex: "0F766E").opacity(0.12), Color(hex: "042F2E").opacity(0.95)], startPoint: .top, endPoint: .bottom)
                Circle().fill(Color(hex: "5EEAD4").opacity(0.13)).frame(width: size.width * 0.72).blur(radius: 25).offset(x: -size.width * 0.2, y: -size.height * 0.25)

                WaveShape(phase: plantSway ? 0.7 : 0)
                    .fill(Color(hex: "2DD4BF").opacity(0.16))
                    .frame(height: size.height * 0.68)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .offset(y: size.height * 0.32)

                AquaticPlantShape()
                    .fill(LinearGradient(colors: [Color(hex: "34D399"), Color(hex: "065F46")], startPoint: .top, endPoint: .bottom))
                    .frame(width: size.width * 0.24, height: size.height * 0.53)
                    .rotationEffect(.degrees(plantSway ? 4 : -3), anchor: .bottom)
                    .offset(x: -size.width * 0.24, y: size.height * 0.24)
                AquaticPlantShape()
                    .fill(LinearGradient(colors: [Color(hex: "6EE7B7"), Color(hex: "047857")], startPoint: .top, endPoint: .bottom))
                    .frame(width: size.width * 0.22, height: size.height * 0.58)
                    .rotationEffect(.degrees(plantSway ? -4 : 3), anchor: .bottom)
                    .offset(x: size.width * 0.25, y: size.height * 0.22)

                FishShape()
                    .fill(Color(hex: "0F766E"))
                    .overlay(FishShape().stroke(Color(hex: "5EEAD4").opacity(0.45), lineWidth: 1))
                    .frame(width: size.width * 0.28, height: size.height * 0.12)
                    .overlay(alignment: .trailing) { Circle().fill(.white).frame(width: 3, height: 3).offset(x: -size.width * 0.035, y: -size.height * 0.015) }
                    .offset(x: fishOffset, y: -size.height * 0.08)

                FishShape()
                    .fill(Color(hex: "059669").opacity(0.88))
                    .frame(width: size.width * 0.21, height: size.height * 0.09)
                    .scaleEffect(x: -1, y: 1)
                    .offset(x: size.width * 0.14, y: size.height * 0.08)

                ForEach(0..<7, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(0.45))
                        .frame(width: CGFloat(index % 3 + 2), height: CGFloat(index % 3 + 2))
                        .offset(x: CGFloat((index * 31) % 100) - 50, y: CGFloat((index * 23) % 110) - 35)
                }
            }
            .frame(width: size.width, height: size.height)
            .onAppear {
                withAnimation(.easeInOut(duration: 5.5).repeatForever(autoreverses: true)) { fishOffset = 12 }
                withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) { plantSway = true }
            }
        }
    }
}

private struct FishShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX * 0.78, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX * 0.88, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX * 0.78, y: rect.midY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private struct AquaticPlantShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addCurve(to: CGPoint(x: rect.minX + rect.width * 0.28, y: rect.minY + rect.height * 0.08), control1: CGPoint(x: rect.minX, y: rect.height * 0.62), control2: CGPoint(x: rect.width * 0.18, y: rect.height * 0.28))
            path.addCurve(to: CGPoint(x: rect.maxX - rect.width * 0.16, y: rect.height * 0.32), control1: CGPoint(x: rect.width * 0.35, y: rect.height * 0.18), control2: CGPoint(x: rect.width * 0.82, y: rect.height * 0.1))
            path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control1: CGPoint(x: rect.maxX, y: rect.height * 0.68), control2: CGPoint(x: rect.width * 0.72, y: rect.height * 0.82))
            path.closeSubpath()
        }
    }
}

private struct WaveShape: Shape {
    var phase: CGFloat
    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: rect.height * 0.2))
            path.addCurve(to: CGPoint(x: rect.width, y: rect.height * 0.2), control1: CGPoint(x: rect.width * 0.3, y: rect.height * (0.05 + phase * 0.05)), control2: CGPoint(x: rect.width * 0.7, y: rect.height * (0.35 - phase * 0.05)))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: 0, y: rect.height))
            path.closeSubpath()
        }
    }
}

private extension Color {
    init(hex: String) {
        let value = UInt64(hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255, opacity: 1)
    }
}
