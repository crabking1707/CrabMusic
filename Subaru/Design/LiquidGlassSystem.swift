import SwiftUI
import CoreMotion
import UIKit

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
            (a, r, g, b) = (255, 56, 189, 248)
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

// MARK: - Subaru Theme & Video Wallpaper Store
@MainActor
final class ThemeStore: ObservableObject {
    @Published var selectedThemeID: String {
        didSet { UserDefaults.standard.set(selectedThemeID, forKey: "sb_theme_id") }
    }
    @Published var selectedSceneID: String {
        didSet { UserDefaults.standard.set(selectedSceneID, forKey: "sb_scene_id") }
    }
    @Published var customOverlayParticles: ParticleOverlayStyle {
        didSet { UserDefaults.standard.set(customOverlayParticles.rawValue, forKey: "sb_custom_particles") }
    }
    @Published var heartBurstStyle: HeartBurstStyle {
        didSet { UserDefaults.standard.set(heartBurstStyle.rawValue, forKey: "sb_heart_burst") }
    }
    @Published var glassIntensity: GlassIntensityStyle {
        didSet { UserDefaults.standard.set(glassIntensity.rawValue, forKey: "sb_glass_intensity") }
    }
    @Published var brandEmblem: BrandEmblemChoice {
        didSet { UserDefaults.standard.set(brandEmblem.rawValue, forKey: "sb_brand_emblem") }
    }
    @Published var backgroundBlurRadius: Double {
        didSet { UserDefaults.standard.set(backgroundBlurRadius, forKey: "sb_bg_blur") }
    }
    @Published var backgroundDimOpacity: Double {
        didSet { UserDefaults.standard.set(backgroundDimOpacity, forKey: "sb_bg_dim") }
    }
    @Published var beatReactiveBackground: Bool {
        didSet { UserDefaults.standard.set(beatReactiveBackground, forKey: "sb_beat_reactive") }
    }
    @Published var gyroscopeGlassShimmer: Bool {
        didSet { UserDefaults.standard.set(gyroscopeGlassShimmer, forKey: "sb_gyro_shimmer") }
    }
    @Published var customBackgroundFileName: String? {
        didSet { UserDefaults.standard.set(customBackgroundFileName, forKey: "sb_custom_bg_file") }
    }
    @Published var customBackgroundIsVideo: Bool {
        didSet { UserDefaults.standard.set(customBackgroundIsVideo, forKey: "sb_custom_bg_is_video") }
    }
    @Published var standbyCityName: String {
        didSet { UserDefaults.standard.set(standbyCityName, forKey: "sb_standby_city") }
    }

    init() {
        let d = UserDefaults.standard
        self.selectedThemeID = d.string(forKey: "sb_theme_id") ?? "subaru_cyan_rose"
        // Default directly to real live animated Anime Girl MP4 video background!
        self.selectedSceneID = d.string(forKey: "sb_scene_id") ?? "video_anime_sky"
        self.customOverlayParticles = ParticleOverlayStyle(rawValue: d.string(forKey: "sb_custom_particles") ?? "") ?? .minimalSparkles
        self.heartBurstStyle = HeartBurstStyle(rawValue: d.string(forKey: "sb_heart_burst") ?? "") ?? .crystalSparks
        self.glassIntensity = GlassIntensityStyle(rawValue: d.string(forKey: "sb_glass_intensity") ?? "") ?? .crystalClear
        self.brandEmblem = BrandEmblemChoice(rawValue: d.string(forKey: "sb_brand_emblem") ?? "") ?? .crown
        self.backgroundBlurRadius = d.object(forKey: "sb_bg_blur") != nil ? d.double(forKey: "sb_bg_blur") : 0.0
        self.backgroundDimOpacity = d.object(forKey: "sb_bg_dim") != nil ? d.double(forKey: "sb_bg_dim") : 0.28
        self.beatReactiveBackground = d.object(forKey: "sb_beat_reactive") != nil ? d.bool(forKey: "sb_beat_reactive") : true
        self.gyroscopeGlassShimmer = d.object(forKey: "sb_gyro_shimmer") != nil ? d.bool(forKey: "sb_gyro_shimmer") : true
        self.customBackgroundFileName = d.string(forKey: "sb_custom_bg_file")
        self.customBackgroundIsVideo = d.bool(forKey: "sb_custom_bg_is_video")
        self.standbyCityName = d.string(forKey: "sb_standby_city") ?? "Subaru Night · Crabking"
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

    func cycleNextVideoScene() {
        let videos = LiveBackgroundScene.builtInScenes.filter { $0.bundledVideoName != nil }
        guard !videos.isEmpty else { return }
        if let idx = videos.firstIndex(where: { $0.id == selectedSceneID }) {
            selectedSceneID = videos[(idx + 1) % videos.count].id
        } else {
            selectedSceneID = videos[0].id
        }
    }
}

// MARK: - Gyroscope Prism Refraction Controller
@MainActor
final class MotionGlassManager: ObservableObject {
    @Published var tiltX: Double = 0.0
    @Published var tiltY: Double = 0.0
    @Published var shimmerAngle: Double = 130.0

    private let motionManager = CMMotionManager()
    private var fallbackTimer: Timer?
    private var phase: Double = 0.0

    init() {
        startTracking()
    }

    func startTracking() {
        if motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 1.0 / 24.0
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
                guard let self = self, let attitude = motion?.attitude else { return }
                let roll = max(-0.6, min(0.6, attitude.roll)) / 0.6
                let pitch = max(-0.6, min(0.6, attitude.pitch)) / 0.6
                self.tiltX = self.tiltX * 0.82 + roll * 0.18
                self.tiltY = self.tiltY * 0.82 + pitch * 0.18
                self.shimmerAngle = 130.0 + self.tiltX * 58.0 + self.tiltY * 36.0
            }
        } else {
            fallbackTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 20.0, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self = self else { return }
                    self.phase += 0.04
                    self.tiltX = sin(self.phase) * 0.32
                    self.tiltY = cos(self.phase * 0.7) * 0.22
                    self.shimmerAngle = 130.0 + sin(self.phase) * 48.0
                }
            }
        }
    }

    deinit {
        motionManager.stopDeviceMotionUpdates()
        fallbackTimer?.invalidate()
    }
}

// MARK: - Subaru Holographic Prism Liquid Glass Modifier (iOS 15.0+ -> iOS 18.7.2+)
struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat
    var tintColor: Color
    var intensity: GlassIntensityStyle
    var isHighlighted: Bool
    var showShadow: Bool
    var shimmerAngle: Double

    private var baseTintOpacity: Double {
        switch intensity {
        case .crystalClear: return isHighlighted ? 0.16 : 0.07
        case .liquidFrost: return isHighlighted ? 0.24 : 0.12
        case .obsidianDeep: return isHighlighted ? 0.38 : 0.24
        }
    }

    private var darkTintOpacity: Double {
        switch intensity {
        case .crystalClear: return 0.18
        case .liquidFrost: return 0.32
        case .obsidianDeep: return 0.54
        }
    }

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(Color.black.opacity(darkTintOpacity))
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isHighlighted ? 0.17 : 0.09),
                                tintColor.opacity(baseTintOpacity),
                                Color.clear,
                                Color(hex: "#F472B6").opacity(baseTintOpacity * 0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    // Inner bevel specular crest
                    shape
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(isHighlighted ? 0.55 : 0.36), .clear],
                                startPoint: .top,
                                endPoint: .center
                            ),
                            lineWidth: 0.85
                        )
                        .padding(0.8)
                }
            )
            .overlay(
                shape.strokeBorder(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(isHighlighted ? 0.82 : 0.52),
                            tintColor.opacity(isHighlighted ? 0.75 : 0.36),
                            Color.white.opacity(0.14),
                            Color(hex: "#F472B6").opacity(0.32),
                            Color.white.opacity(0.12),
                            tintColor.opacity(isHighlighted ? 0.65 : 0.30),
                            Color.white.opacity(isHighlighted ? 0.82 : 0.52)
                        ]),
                        center: .center,
                        angle: .degrees(shimmerAngle)
                    ),
                    lineWidth: isHighlighted ? 1.45 : 1.0
                )
            )
            .shadow(
                color: showShadow ? Color.black.opacity(0.30) : .clear,
                radius: isHighlighted ? 16 : 11,
                x: 0,
                y: 6
            )
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = 22,
        tint: Color = Color(hex: "#38BDF8"),
        intensity: GlassIntensityStyle = .crystalClear,
        isHighlighted: Bool = false,
        showShadow: Bool = true,
        shimmerAngle: Double = 130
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

// MARK: - Official Crabking Signature Crest Component
struct CrabkingSignatureBadge: View {
    var compact: Bool = false
    var primaryColor: Color = Color(hex: "#38BDF8")

    var body: some View {
        HStack(spacing: compact ? 4 : 7) {
            Image(systemName: "crown.fill")
                .font(.system(size: compact ? 9.5 : 12, weight: .bold))
                .foregroundColor(Color(hex: "#FDE047"))

            if compact {
                Text("BY CRABKING")
                    .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                    .tracking(0.8)
                    .foregroundColor(.white.opacity(0.92))
            } else {
                Text("SUBARU")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(primaryColor)
                Text("×")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
                Text("CRABKING OFFICIAL")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(0.9)
                    .foregroundColor(Color(hex: "#FDE047"))
            }
        }
        .padding(.horizontal, compact ? 8 : 13)
        .padding(.vertical, compact ? 4 : 7)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(Color.black.opacity(0.28)))
        )
        .overlay(
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color(hex: "#FDE047").opacity(0.65), primaryColor.opacity(0.55), Color.white.opacity(0.2)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 0.95
                )
        )
    }
}

struct LiquidGlassCircleButton: View {
    let icon: String
    var size: CGFloat = 38
    var tint: Color = Color(hex: "#38BDF8")
    var isActive: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: size * 0.40, weight: .semibold))
                .foregroundColor(isActive ? tint : .white.opacity(0.92))
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().fill(Color.black.opacity(0.26)))
                        .overlay(Circle().fill(isActive ? tint.opacity(0.22) : Color.white.opacity(0.05)))
                )
                .overlay(
                    Circle().strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(isActive ? 0.72 : 0.42), tint.opacity(0.32), Color.white.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.05
                    )
                )
        }
        .buttonStyle(.plain)
    }
}

struct EqualizerMiniBars: View {
    var isPlaying: Bool
    var color: Color
    var barCount: Int = 4
    var height: CGFloat = 14

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 22.0, paused: !isPlaying)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 2.2) {
                ForEach(0..<barCount, id: \.self) { idx in
                    let wave = isPlaying
                        ? (0.26 + 0.74 * abs(sin(t * (3.4 + Double(idx) * 0.85) + Double(idx) * 1.1)))
                        : 0.24
                    Capsule(style: .continuous)
                        .fill(color)
                        .frame(width: 2.5, height: max(3, height * wave))
                }
            }
            .frame(height: height)
        }
    }
}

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
                    .foregroundColor(particle.color)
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
            symbols = ["sparkles", "heart.fill", "star.fill"]
        case .starlight:
            symbols = ["star.fill", "sparkles", "heart.fill"]
        case .sakura:
            symbols = ["leaf.fill", "heart.fill", "sparkles"]
        case .off:
            return
        }

        let palette: [Color] = [primaryColor, Color(hex: "#F472B6"), Color(hex: "#FDE047"), Color(hex: "#5EEAD4"), .white]
        var generated: [HeartBurstParticle] = []
        for i in 0..<12 {
            let baseAngle = (Double(i) / 12.0) * (.pi * 2.0) + Double.random(in: -0.18...0.18)
            generated.append(
                HeartBurstParticle(
                    angle: baseAngle,
                    distance: CGFloat.random(in: 34...82),
                    scale: CGFloat.random(in: 0.75...1.3),
                    symbol: symbols[i % symbols.count],
                    color: palette[i % palette.count]
                )
            )
        }
        particles = generated
        progress = 0.05
        withAnimation(.easeOut(duration: 0.82)) {
            progress = 1.0
        }
    }
}
