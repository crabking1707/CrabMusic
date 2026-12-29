import SwiftUI
import CoreMotion
import UIKit

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 168, 85, 247)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: Double(a) / 255.0
        )
    }
}

// MARK: - Haptics Helper
enum Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func soft() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

// MARK: - Theme & Personalization Store
@MainActor
final class ThemeStore: ObservableObject {
    @Published var selectedThemeID: String {
        didSet { UserDefaults.standard.set(selectedThemeID, forKey: "cm_theme_id") }
    }
    @Published var selectedSceneID: String {
        didSet { UserDefaults.standard.set(selectedSceneID, forKey: "cm_scene_id") }
    }
    @Published var customOverlayParticles: ParticleOverlayStyle {
        didSet { UserDefaults.standard.set(customOverlayParticles.rawValue, forKey: "cm_custom_particles") }
    }
    @Published var heartBurstStyle: HeartBurstStyle {
        didSet { UserDefaults.standard.set(heartBurstStyle.rawValue, forKey: "cm_heart_burst") }
    }
    @Published var glassIntensity: GlassIntensityStyle {
        didSet { UserDefaults.standard.set(glassIntensity.rawValue, forKey: "cm_glass_intensity") }
    }
    @Published var brandEmblem: BrandEmblemChoice {
        didSet { UserDefaults.standard.set(brandEmblem.rawValue, forKey: "cm_brand_emblem") }
    }
    @Published var backgroundBlurRadius: Double {
        didSet { UserDefaults.standard.set(backgroundBlurRadius, forKey: "cm_bg_blur") }
    }
    @Published var backgroundDimOpacity: Double {
        didSet { UserDefaults.standard.set(backgroundDimOpacity, forKey: "cm_bg_dim") }
    }
    @Published var beatReactiveBackground: Bool {
        didSet { UserDefaults.standard.set(beatReactiveBackground, forKey: "cm_beat_reactive") }
    }
    @Published var gyroscopeGlassShimmer: Bool {
        didSet { UserDefaults.standard.set(gyroscopeGlassShimmer, forKey: "cm_gyro_shimmer") }
    }
    @Published var customBackgroundFileName: String? {
        didSet { UserDefaults.standard.set(customBackgroundFileName, forKey: "cm_custom_bg_file") }
    }
    @Published var customBackgroundIsVideo: Bool {
        didSet { UserDefaults.standard.set(customBackgroundIsVideo, forKey: "cm_custom_bg_is_video") }
    }
    @Published var standbyCityName: String {
        didSet { UserDefaults.standard.set(standbyCityName, forKey: "cm_standby_city") }
    }

    init() {
        let defaults = UserDefaults.standard
        self.selectedThemeID = defaults.string(forKey: "cm_theme_id") ?? "mist_violet"
        self.selectedSceneID = defaults.string(forKey: "cm_scene_id") ?? "anime_lofi_rain"
        self.customOverlayParticles = ParticleOverlayStyle(rawValue: defaults.string(forKey: "cm_custom_particles") ?? "") ?? .rainOnGlass
        self.heartBurstStyle = HeartBurstStyle(rawValue: defaults.string(forKey: "cm_heart_burst") ?? "") ?? .crystalSparks
        self.glassIntensity = GlassIntensityStyle(rawValue: defaults.string(forKey: "cm_glass_intensity") ?? "") ?? .liquidFrost
        self.brandEmblem = BrandEmblemChoice(rawValue: defaults.string(forKey: "cm_brand_emblem") ?? "") ?? .music
        self.backgroundBlurRadius = defaults.object(forKey: "cm_bg_blur") != nil ? defaults.double(forKey: "cm_bg_blur") : 0.0
        self.backgroundDimOpacity = defaults.object(forKey: "cm_bg_dim") != nil ? defaults.double(forKey: "cm_bg_dim") : 0.34
        self.beatReactiveBackground = defaults.object(forKey: "cm_beat_reactive") != nil ? defaults.bool(forKey: "cm_beat_reactive") : true
        self.gyroscopeGlassShimmer = defaults.object(forKey: "cm_gyro_shimmer") != nil ? defaults.bool(forKey: "cm_gyro_shimmer") : true
        self.customBackgroundFileName = defaults.string(forKey: "cm_custom_bg_file")
        self.customBackgroundIsVideo = defaults.bool(forKey: "cm_custom_bg_is_video")
        self.standbyCityName = defaults.string(forKey: "cm_standby_city") ?? "Hà Nội · Đêm Sao"
    }

    var activeTheme: ColorThemePreset {
        ColorThemePreset.presets.first(where: { $0.id == selectedThemeID }) ?? ColorThemePreset.presets[0]
    }

    var activeScene: LiveBackgroundScene {
        LiveBackgroundScene.builtInScenes.first(where: { $0.id == selectedSceneID }) ?? LiveBackgroundScene.builtInScenes[0]
    }

    var primaryColor: Color { Color(hex: activeTheme.primaryHex) }
    var secondaryColor: Color { Color(hex: activeTheme.secondaryHex) }
    var glowColor: Color { Color(hex: activeTheme.glowHex) }

    var accentGradient: LinearGradient {
        LinearGradient(
            colors: [primaryColor, secondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Gyroscope & Breathing Specular Light Controller
@MainActor
final class MotionGlassManager: ObservableObject {
    @Published var tiltX: Double = 0.0
    @Published var tiltY: Double = 0.0
    @Published var shimmerAngle: Double = 135.0

    private let motionManager = CMMotionManager()
    private var fallbackTimer: Timer?
    private var phase: Double = 0.0

    init() {
        startTracking()
    }

    func startTracking() {
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 1.0 / 30.0
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
                guard let self = self, let attitude = motion?.attitude else { return }
                let clampedRoll = max(-0.6, min(0.6, attitude.roll)) / 0.6
                let clampedPitch = max(-0.6, min(0.6, attitude.pitch)) / 0.6
                self.tiltX = self.tiltX * 0.82 + clampedRoll * 0.18
                self.tiltY = self.tiltY * 0.82 + clampedPitch * 0.18
                self.shimmerAngle = 135.0 + self.tiltX * 55.0 + self.tiltY * 35.0
            }
        } else {
            fallbackTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 24.0, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self = self else { return }
                    self.phase += 0.035
                    self.tiltX = sin(self.phase) * 0.35
                    self.tiltY = cos(self.phase * 0.7) * 0.25
                    self.shimmerAngle = 135.0 + sin(self.phase) * 45.0
                }
            }
        }
    }

    deinit {
        motionManager.stopDeviceMotionUpdates()
        fallbackTimer?.invalidate()
    }
}

// MARK: - True iOS Liquid Glass Modifier
struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat
    var tintColor: Color
    var intensity: GlassIntensityStyle
    var isHighlighted: Bool
    var showShadow: Bool
    var shimmerAngle: Double

    private var baseTintOpacity: Double {
        switch intensity {
        case .crystalClear: return isHighlighted ? 0.14 : 0.06
        case .liquidFrost: return isHighlighted ? 0.22 : 0.11
        case .obsidianDeep: return isHighlighted ? 0.36 : 0.24
        }
    }

    private var darkBackdropOpacity: Double {
        switch intensity {
        case .crystalClear: return 0.16
        case .liquidFrost: return 0.30
        case .obsidianDeep: return 0.52
        }
    }

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(
                ZStack {
                    shape.fill(.ultraThinMaterial)

                    shape.fill(Color.black.opacity(darkBackdropOpacity))

                    // Liquid internal chromatic gradient refraction
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isHighlighted ? 0.16 : 0.09),
                                tintColor.opacity(baseTintOpacity),
                                Color.clear,
                                tintColor.opacity(baseTintOpacity * 0.55)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                    // Top inner lens specular sheen
                    shape
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(isHighlighted ? 0.52 : 0.34),
                                    Color.white.opacity(0.05),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            ),
                            lineWidth: 0.9
                        )
                        .padding(0.8)
                }
            )
            .overlay(
                // Outer refractive Fresnel rim reacting to device tilt angle
                shape.strokeBorder(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(isHighlighted ? 0.78 : 0.50),
                            tintColor.opacity(isHighlighted ? 0.68 : 0.32),
                            Color.white.opacity(0.12),
                            Color.cyan.opacity(0.24),
                            Color.white.opacity(0.10),
                            tintColor.opacity(isHighlighted ? 0.55 : 0.28),
                            Color.white.opacity(isHighlighted ? 0.78 : 0.50)
                        ]),
                        center: .center,
                        angle: .degrees(shimmerAngle)
                    ),
                    lineWidth: isHighlighted ? 1.45 : 1.05
                )
            )
            .shadow(
                color: showShadow ? Color.black.opacity(0.32) : .clear,
                radius: isHighlighted ? 20 : 14,
                x: 0,
                y: 8
            )
            .shadow(
                color: (showShadow && isHighlighted) ? tintColor.opacity(0.26) : .clear,
                radius: 18,
                x: 0,
                y: 4
            )
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 24,
        tint: Color = Color(hex: "#C084FC"),
        intensity: GlassIntensityStyle = .liquidFrost,
        isHighlighted: Bool = false,
        showShadow: Bool = true,
        shimmerAngle: Double = 135
    ) -> some View {
        modifier(
            LiquidGlassModifier(
                cornerRadius: cornerRadius,
                tintColor: tint,
                intensity: intensity,
                isHighlighted: isHighlighted,
                showShadow: showShadow,
                shimmerAngle: shimmerAngle
            )
        )
    }
}

// MARK: - Circular Liquid Glass Icon Button
struct LiquidGlassCircleButton: View {
    let icon: String
    var size: CGFloat = 40
    var tint: Color = Color(hex: "#C084FC")
    var isActive: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: size * 0.40, weight: .semibold))
                .foregroundStyle(isActive ? tint : .white.opacity(0.92))
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().fill(Color.black.opacity(0.26)))
                        .overlay(
                            Circle().fill(
                                isActive ? tint.opacity(0.22) : Color.white.opacity(0.05)
                            )
                        )
                )
                .overlay(
                    Circle().strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isActive ? 0.72 : 0.42),
                                tint.opacity(isActive ? 0.65 : 0.22),
                                Color.white.opacity(0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.1
                    )
                )
                .shadow(color: isActive ? tint.opacity(0.32) : .black.opacity(0.22), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Live Dancing Equalizer Mini Indicator
struct EqualizerMiniBars: View {
    var isPlaying: Bool
    var color: Color
    var barCount: Int = 4
    var height: CGFloat = 14

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: !isPlaying)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 2.2) {
                ForEach(0..<barCount, id: \.self) { idx in
                    let wave = isPlaying
                        ? (0.28 + 0.72 * abs(sin(t * (3.4 + Double(idx) * 0.85) + Double(idx) * 1.1)))
                        : 0.24
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [color, Color.white.opacity(0.88)],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: 2.6, height: max(3, height * wave))
                }
            }
            .frame(height: height)
        }
    }
}

// MARK: - Heart Tap Particle Burst Overlay
struct HeartBurstParticle: Identifiable {
    let id = UUID()
    let angle: Double
    let distance: CGFloat
    let scale: CGFloat
    let symbol: String
    let color: Color
}

struct HeartParticleBurstView: View {
    let triggerCount: Int
    let style: HeartBurstStyle
    let primaryColor: Color

    @State private var particles: [HeartBurstParticle] = []
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Image(systemName: particle.symbol)
                    .font(.system(size: 13 * particle.scale, weight: .bold))
                    .foregroundStyle(particle.color)
                    .shadow(color: particle.color.opacity(0.8), radius: 6)
                    .offset(
                        x: cos(particle.angle) * particle.distance * progress,
                        y: sin(particle.angle) * particle.distance * progress - (progress * 18)
                    )
                    .scaleEffect(1.15 - progress * 0.75)
                    .opacity(Double(max(0, 1.0 - progress * 1.05)))
            }
        }
        .allowsHitTesting(false)
        .onChange(of: triggerCount) { _ in
            guard style != .off else { return }
            spawnBurst()
        }
    }

    private func spawnBurst() {
        let symbols: [String]
        switch style {
        case .crystalSparks:
            symbols = ["sparkle", "sparkles", "heart.fill", "diamond.fill"]
        case .starlight:
            symbols = ["star.fill", "sparkles", "heart.fill"]
        case .sakura:
            symbols = ["camera.macro", "heart.fill", "sparkle"]
        case .off:
            return
        }

        let palette: [Color] = [
            primaryColor,
            Color(hex: "#F472B6"),
            Color(hex: "#FDE047"),
            Color(hex: "#67E8F9"),
            .white
        ]

        var generated: [HeartBurstParticle] = []
        for i in 0..<14 {
            let baseAngle = (Double(i) / 14.0) * (.pi * 2.0) + Double.random(in: -0.18...0.18)
            generated.append(
                HeartBurstParticle(
                    angle: baseAngle,
                    distance: CGFloat.random(in: 36...88),
                    scale: CGFloat.random(in: 0.75...1.35),
                    symbol: symbols[i % symbols.count],
                    color: palette[i % palette.count]
                )
            )
        }
        particles = generated
        progress = 0.05
        withAnimation(.easeOut(duration: 0.85)) {
            progress = 1.0
        }
    }
}
