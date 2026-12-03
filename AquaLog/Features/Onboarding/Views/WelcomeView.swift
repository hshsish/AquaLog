import SwiftUI

struct WelcomeView: View {
    let onComplete: () -> Void
    let onCreateFirstAquarium: () -> Void

    @StateObject private var viewModel = WelcomeViewModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showContent = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                underwaterBackground

                VStack(spacing: 0) {
                    header
                        .padding(.horizontal, 25)
                        .padding(.top, max(geometry.safeAreaInsets.top + 10, 22))

                    Spacer(minLength: 8)

                    VStack(spacing: 0) {
                        EcosystemOrbView(reduceMotion: reduceMotion)
                            .frame(width: min(geometry.size.width - 76, 286), height: min(geometry.size.width - 76, 286))
                            .padding(.bottom, 25)

                        slideContent
                            .frame(maxWidth: 330)
                            .padding(.horizontal, 28)
                            .id(viewModel.currentStep)
                            .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .trailing)), removal: .opacity))

                        pageIndicator
                            .padding(.top, 24)
                    }
                    .frame(maxWidth: .infinity)

                    Spacer(minLength: 18)
                    actions
                        .padding(.horizontal, 25)
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom + 18, 30))
                }
            }
            .ignoresSafeArea()
            .opacity(showContent ? 1 : 0)
            .onAppear {
                withAnimation(.easeOut(duration: 0.7)) { showContent = true }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var underwaterBackground: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "041714"), Color(hex: "072621"), Color(hex: "030E0C")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            GeometryReader { proxy in
                Ellipse()
                    .fill(Color(hex: "2DD4BF").opacity(0.13))
                    .frame(width: proxy.size.width * 0.65, height: proxy.size.height * 0.45)
                    .blur(radius: 70)
                    .offset(x: proxy.size.width * 0.12, y: -proxy.size.height * 0.12)
                Ellipse()
                    .fill(Color(hex: "059669").opacity(0.12))
                    .frame(width: proxy.size.width * 0.8, height: proxy.size.height * 0.35)
                    .blur(radius: 80)
                    .offset(x: -proxy.size.width * 0.25, y: proxy.size.height * 0.57)
                LightRayView()
                    .frame(width: proxy.size.width, height: proxy.size.height * 0.55)
                    .opacity(0.65)
                if !reduceMotion {
                    FloatingBubblesView()
                }
            }
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 9) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(colors: [Color(hex: "2DD4BF"), Color(hex: "059669")], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "drop.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 34, height: 34)
            .shadow(color: Color(hex: "2DD4BF").opacity(0.3), radius: 14, y: 5)

            Text("AquaLog")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .tracking(-0.4)
                .foregroundStyle(.white)

            Spacer()

            Button("Пропустить", action: onComplete)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color(hex: "CCFBF1"))
                .padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(.white.opacity(0.09), in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.14), lineWidth: 1))
        }
    }

    private var slideContent: some View {
        VStack(spacing: 12) {
            Text(viewModel.currentSlide.eyebrow)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.7)
                .foregroundStyle(Color(hex: "5EEAD4"))
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(Color(hex: "2DD4BF").opacity(0.12), in: Capsule())
                .overlay(Capsule().stroke(Color(hex: "5EEAD4").opacity(0.22), lineWidth: 1))

            Text(viewModel.currentSlide.title)
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .tracking(-0.65)
                .lineSpacing(2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)

            Text(viewModel.currentSlide.description)
                .font(.system(size: 13, weight: .regular))
                .lineSpacing(4)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(hex: "D1FAE5").opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 7) {
            ForEach(viewModel.slides.indices, id: \.self) { index in
                Capsule()
                    .fill(index == viewModel.currentStep ? Color(hex: "2DD4BF") : .white.opacity(0.22))
                    .frame(width: index == viewModel.currentStep ? 29 : 7, height: 6)
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: viewModel.currentStep)
                    .accessibilityLabel("Экран \(index + 1) из \(viewModel.slides.count)")
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 11) {
            Button {
                if viewModel.advance() { onComplete() }
            } label: {
                HStack(spacing: 9) {
                    Text(viewModel.isLastStep ? "Открыть AquaLog" : "Продолжить")
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .bold))
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color(hex: "03211D"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(LinearGradient(colors: [Color(hex: "5EEAD4"), Color(hex: "10B981")], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color(hex: "2DD4BF").opacity(0.28), radius: 20, y: 9)
            }
            .buttonStyle(.plain)

            Button(action: onCreateFirstAquarium) {
                Label("Создать первый аквариум сразу", systemImage: "plus")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(hex: "A7F3D0").opacity(0.9))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.10), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }
}

private struct LightRayView: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ray(width: 75, rotation: 12).offset(x: -proxy.size.width * 0.18)
                ray(width: 48, rotation: -13).offset(x: proxy.size.width * 0.17)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .blur(radius: 18)
        }
        .allowsHitTesting(false)
    }

    private func ray(width: CGFloat, rotation: Double) -> some View {
        LinearGradient(colors: [Color(hex: "99F6E4").opacity(0.18), Color(hex: "2DD4BF").opacity(0.04), .clear], startPoint: .top, endPoint: .bottom)
            .frame(width: width, height: 390)
            .rotationEffect(.degrees(rotation))
    }
}

private struct FloatingBubblesView: View {
    @State private var animate = false
    private let bubbles: [(CGFloat, CGFloat, CGFloat, Double)] = [
        (0.12, 0.35, 5, 0), (0.82, 0.24, 4, 1.1), (0.72, 0.68, 7, 0.4),
        (0.22, 0.78, 3, 1.8), (0.91, 0.48, 4, 0.8), (0.42, 0.18, 3, 1.4)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(bubbles.indices, id: \.self) { index in
                let bubble = bubbles[index]
                Circle()
                    .fill(.white.opacity(0.28))
                    .frame(width: bubble.2, height: bubble.2)
                    .overlay(Circle().stroke(.white.opacity(0.32), lineWidth: 0.7))
                    .position(x: proxy.size.width * bubble.0, y: proxy.size.height * bubble.1 + (animate ? -30 : 20))
                    .animation(.easeInOut(duration: 4.5 + bubble.3).repeatForever(autoreverses: true).delay(bubble.3), value: animate)
            }
        }
        .onAppear { animate = true }
        .allowsHitTesting(false)
    }
}

private extension Color {
    init(hex: String) {
        let value = UInt64(hex, radix: 16) ?? 0
        self.init(.sRGB, red: Double((value >> 16) & 0xFF) / 255, green: Double((value >> 8) & 0xFF) / 255, blue: Double(value & 0xFF) / 255, opacity: 1)
    }
}
