import SwiftUI
import AVFoundation
import UIKit

// MARK: - Hardware-Accelerated Seamless MP4 Looping Layer (Optimized for iPhone 7 A10 & iPhone 11 A13)
final class LoopingPlayerUIView: UIView {
    private var playerLayer = AVPlayerLayer()
    private var playerLooper: AVPlayerLooper?
    private var queuePlayer: AVQueuePlayer?
    private var currentURL: URL?
    private var fgObserver: NSObjectProtocol?
    private var bgObserver: NSObjectProtocol?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        playerLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(playerLayer)

        // Pause video decoding automatically when screen locks to save battery while background audio continues
        bgObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.queuePlayer?.pause()
        }

        fgObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.queuePlayer?.play()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        if let bg = bgObserver { NotificationCenter.default.removeObserver(bg) }
        if let fg = fgObserver { NotificationCenter.default.removeObserver(fg) }
        queuePlayer?.pause()
    }

    func configure(url: URL) {
        guard currentURL != url else {
            if queuePlayer?.timeControlStatus != .playing && UIApplication.shared.applicationState == .active {
                queuePlayer?.play()
            }
            return
        }
        currentURL = url
        queuePlayer?.pause()
        playerLooper = nil

        let asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        let player = AVQueuePlayer(playerItem: item)
        player.isMuted = true
        player.preventsDisplaySleepDuringVideoPlayback = false
        self.playerLooper = AVPlayerLooper(player: player, templateItem: item)
        self.queuePlayer = player
        playerLayer.player = player
        player.play()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playerLayer.frame = bounds
        CATransaction.commit()
    }
}

struct LoopingVideoBackgroundView: UIViewRepresentable {
    let videoURL: URL

    func makeUIView(context: Context) -> LoopingPlayerUIView {
        let view = LoopingPlayerUIView()
        view.configure(url: videoURL)
        return view
    }

    func updateUIView(_ uiView: LoopingPlayerUIView, context: Context) {
        uiView.configure(url: videoURL)
    }
}

// MARK: - Main Subaru Live Video & Animated Shader Background Engine
struct LiveBackgroundView: View {
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager
    var bassLevel: Float
    var midLevel: Float
    var isPlaying: Bool

    private var customMediaURL: URL? {
        guard let fileName = themeStore.customBackgroundFileName else { return nil }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        return docs?.appendingPathComponent("CustomWallpapers").appendingPathComponent(fileName)
    }

    private func resolveBundledVideoURL(_ name: String?) -> URL? {
        guard let name = name else { return nil }
        if let direct = Bundle.main.url(forResource: name, withExtension: "mp4") {
            return direct
        }
        return Bundle.main.url(forResource: name, withExtension: "mp4", subdirectory: "Videos")
    }

    var body: some View {
        let scene = themeStore.activeScene
        let effectiveParticles = scene.isCustomMedia ? themeStore.customOverlayParticles : scene.particleStyle
        let reactiveBass = themeStore.beatReactiveBackground ? CGFloat(bassLevel) : 0.0

        GeometryReader { geo in
            ZStack {
                // 1. Base Atmospheric Gradient
                LinearGradient(
                    colors: scene.gradientHexes.map { Color(hex: $0) },
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // 2. Real Bundled Live Anime Girl MP4 Video / Custom User Video / 4K Artwork
                if scene.isCustomMedia, let mediaURL = customMediaURL, FileManager.default.fileExists(atPath: mediaURL.path) {
                    if themeStore.customBackgroundIsVideo {
                        LoopingVideoBackgroundView(videoURL: mediaURL)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .blur(radius: CGFloat(themeStore.backgroundBlurRadius))
                    } else if let uiImage = UIImage(contentsOfFile: mediaURL.path) {
                        AnimatedArtworkBackdrop(
                            image: Image(uiImage: uiImage),
                            size: geo.size,
                            tiltX: motionManager.tiltX,
                            tiltY: motionManager.tiltY,
                            bassBoost: reactiveBass,
                            blurRadius: themeStore.backgroundBlurRadius
                        )
                    }
                } else if let bundledVideoURL = resolveBundledVideoURL(scene.bundledVideoName) {
                    LoopingVideoBackgroundView(videoURL: bundledVideoURL)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .scaleEffect(1.0 + reactiveBass * 0.025)
                        .blur(radius: CGFloat(themeStore.backgroundBlurRadius))
                } else if let assetName = scene.assetImageName {
                    AnimatedArtworkBackdrop(
                        image: Image(assetName),
                        size: geo.size,
                        tiltX: motionManager.tiltX,
                        tiltY: motionManager.tiltY,
                        bassBoost: reactiveBass,
                        blurRadius: themeStore.backgroundBlurRadius
                    )
                }

                // 3. Real-Time Canvas Particle & Atmospheric Shader Layer
                if effectiveParticles != .none {
                    LiveParticleCanvasLayer(
                        style: effectiveParticles,
                        accentColor: themeStore.primaryColor,
                        secondaryColor: themeStore.secondaryColor,
                        bassLevel: reactiveBass,
                        midLevel: CGFloat(midLevel)
                    )
                }

                // 4. Bass-Reactive Edge Aura
                if themeStore.beatReactiveBackground && isPlaying && reactiveBass > 0.15 {
                    RadialGradient(
                        colors: [
                            themeStore.glowColor.opacity(Double(reactiveBass) * 0.20),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 30,
                        endRadius: max(geo.size.width, geo.size.height) * 0.72
                    )
                    .allowsHitTesting(false)
                }

                // 5. Contrast Vignette for Liquid Glass Readability
                LinearGradient(
                    colors: [
                        Color.black.opacity(themeStore.backgroundDimOpacity * 0.85),
                        Color.black.opacity(themeStore.backgroundDimOpacity * 0.35),
                        Color.black.opacity(themeStore.backgroundDimOpacity * 0.65),
                        Color.black.opacity(min(0.86, themeStore.backgroundDimOpacity + 0.26))
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .ignoresSafeArea()
    }
}

private struct AnimatedArtworkBackdrop: View {
    let image: Image
    let size: CGSize
    let tiltX: Double
    let tiltY: Double
    let bassBoost: CGFloat
    let blurRadius: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 28.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let breathScale = 1.07 + 0.025 * sin(t * 0.24) + Double(bassBoost) * 0.022
            let driftX = sin(t * 0.19) * 7.0 + tiltX * 12.0
            let driftY = cos(t * 0.15) * 5.0 + tiltY * 9.0

            image
                .resizable()
                .scaledToFill()
                .frame(width: size.width * 1.12, height: size.height * 1.12)
                .scaleEffect(breathScale)
                .offset(x: driftX, y: driftY)
                .blur(radius: CGFloat(blurRadius))
                .frame(width: size.width, height: size.height)
                .clipped()
        }
    }
}

struct LiveParticleCanvasLayer: View {
    let style: ParticleOverlayStyle
    let accentColor: Color
    let secondaryColor: Color
    let bassLevel: CGFloat
    let midLevel: CGFloat

    private let particleScaleCount = DeviceMetrics.isCompactPhone ? 0.72 : 1.0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 36.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                switch style {
                case .none:
                    break
                case .rainOnGlass:
                    drawRainOnGlass(context: &context, size: size, t: t)
                case .sakuraPetals:
                    drawSakuraPetals(context: &context, size: size, t: t)
                case .starlightMeteors:
                    drawStarlightAndMeteors(context: &context, size: size, t: t, deepNebula: false)
                case .crimsonLightning:
                    drawCrimsonStorm(context: &context, size: size, t: t)
                case .auroraFireflies:
                    drawAuroraAndFireflies(context: &context, size: size, t: t)
                case .cosmicNebula:
                    drawStarlightAndMeteors(context: &context, size: size, t: t, deepNebula: true)
                case .crystalOcean:
                    drawCrystalOcean(context: &context, size: size, t: t)
                case .synthwaveGrid:
                    drawSynthwaveGrid(context: &context, size: size, t: t)
                case .minimalSparkles:
                    drawMinimalSparkles(context: &context, size: size, t: t)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func pseudoRandom(_ seed: Int) -> Double {
        let x = sin(Double(seed) * 12.9898 + 78.233) * 43758.5453
        return x - floor(x)
    }

    private func drawRainOnGlass(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        let speedScale = 1.0 + Double(bassLevel) * 0.45
        let dropCount = Int(54.0 * particleScaleCount)
        for i in 0..<dropCount {
            let seedX = pseudoRandom(i * 13 + 5)
            let speed = (240.0 + pseudoRandom(i * 13 + 6) * 300.0) * speedScale
            let length = 22.0 + pseudoRandom(i * 13 + 7) * 36.0
            let yPos = (t * speed + pseudoRandom(i * 13 + 8) * Double(size.height + 120))
                .truncatingRemainder(dividingBy: Double(size.height + 120)) - 60.0
            let slant: Double = -13.0
            let xPos = (seedX * Double(size.width + 140) + (yPos / Double(max(1, size.height))) * -70.0)
                .truncatingRemainder(dividingBy: Double(size.width + 80))

            var path = Path()
            path.move(to: CGPoint(x: xPos, y: yPos))
            path.addLine(to: CGPoint(x: xPos + slant, y: yPos + length))

            let alpha = 0.14 + pseudoRandom(i * 13 + 9) * 0.28
            context.stroke(
                path,
                with: .linearGradient(
                    Gradient(colors: [.clear, Color.white.opacity(alpha)]),
                    startPoint: CGPoint(x: xPos, y: yPos),
                    endPoint: CGPoint(x: xPos + slant, y: yPos + length)
                ),
                lineWidth: 1.15
            )
        }
    }

    private func drawSakuraPetals(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        let colors: [Color] = [Color(hex: "#FBCFE8"), Color(hex: "#F9A8D4"), Color(hex: "#F472B6"), Color(hex: "#FFF1F2")]
        let count = Int(38.0 * particleScaleCount)
        for i in 0..<count {
            let fallSpeed = 32.0 + pseudoRandom(i * 11 + 1) * 44.0
            let rawY = (t * fallSpeed + pseudoRandom(i * 11 + 2) * Double(size.height + 100))
                .truncatingRemainder(dividingBy: Double(size.height + 100)) - 50.0
            let sway = sin(t * (1.1 + pseudoRandom(i * 11 + 3)) + Double(i)) * 34.0
            let driftX = (pseudoRandom(i * 11 + 4) * Double(size.width) + t * 16.0 + sway)
                .truncatingRemainder(dividingBy: Double(size.width + 60)) - 30.0
            let pSize = 6.5 + pseudoRandom(i * 11 + 5) * 9.0
            let tumble = 0.35 + 0.65 * abs(cos(t * (1.8 + pseudoRandom(i * 11 + 6)) + Double(i)))
            let rot = Angle.radians(t * (0.9 + pseudoRandom(i * 11 + 7)) + Double(i))
            let alpha = 0.45 + pseudoRandom(i * 11 + 8) * 0.40

            context.drawLayer { layer in
                layer.translateBy(x: driftX, y: rawY)
                layer.rotate(by: rot)
                let rect = CGRect(x: -pSize * 0.5, y: -pSize * tumble * 0.5, width: pSize, height: pSize * tumble)
                layer.fill(Path(ellipseIn: rect), with: .color(colors[i % colors.count].opacity(alpha)))
            }
        }
    }

    private func drawStarlightAndMeteors(context: inout GraphicsContext, size: CGSize, t: TimeInterval, deepNebula: Bool) {
        let starCount = Int((deepNebula ? 80.0 : 58.0) * particleScaleCount)
        for i in 0..<starCount {
            let sx = pseudoRandom(i * 17 + 1) * Double(size.width)
            let sy = pseudoRandom(i * 17 + 2) * Double(size.height * 0.85)
            let twinkle = 0.25 + 0.75 * abs(sin(t * (1.2 + pseudoRandom(i * 17 + 3) * 2.0) + Double(i)))
            let r = 1.0 + pseudoRandom(i * 17 + 4) * 2.0
            context.fill(
                Path(ellipseIn: CGRect(x: sx - r, y: sy - r, width: r * 2, height: r * 2)),
                with: .color(Color.white.opacity(twinkle * 0.85))
            )
        }

        for m in 0..<2 {
            let cycle = (t * 0.26 + Double(m) * 0.52).truncatingRemainder(dividingBy: 1.0)
            if cycle < 0.24 {
                let prog = cycle / 0.24
                let startX = Double(size.width) * (0.78 - Double(m) * 0.25)
                let startY = Double(size.height) * (0.10 + Double(m) * 0.14)
                let headX = startX - prog * 260.0
                let headY = startY + prog * 175.0
                let tailX = headX + 70.0
                let tailY = headY - 48.0

                var meteor = Path()
                meteor.move(to: CGPoint(x: tailX, y: tailY))
                meteor.addLine(to: CGPoint(x: headX, y: headY))
                let fade = sin(prog * .pi)
                context.stroke(
                    meteor,
                    with: .linearGradient(
                        Gradient(colors: [.clear, secondaryColor.opacity(0.65 * fade), Color.white.opacity(0.95 * fade)]),
                        startPoint: CGPoint(x: tailX, y: tailY),
                        endPoint: CGPoint(x: headX, y: headY)
                    ),
                    lineWidth: 2.0
                )
            }
        }
    }

    private func drawCrimsonStorm(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        let emberColors: [Color] = [Color(hex: "#FB7185"), Color(hex: "#F43F5E"), Color(hex: "#FBBF24")]
        let count = Int(42.0 * particleScaleCount)
        for i in 0..<count {
            let speed = 42.0 + pseudoRandom(i * 19 + 1) * 70.0 * (1.0 + Double(bassLevel) * 0.6)
            let rawY = Double(size.height + 40) - (t * speed + pseudoRandom(i * 19 + 2) * Double(size.height + 80))
                .truncatingRemainder(dividingBy: Double(size.height + 80))
            let rawX = pseudoRandom(i * 19 + 3) * Double(size.width) + sin(t * 2.0 + Double(i)) * 22.0
            let r = 1.4 + pseudoRandom(i * 19 + 4) * 2.6
            let alpha = 0.35 + 0.55 * abs(sin(t * 3.0 + Double(i)))
            context.fill(
                Path(ellipseIn: CGRect(x: rawX - r, y: rawY - r, width: r * 2, height: r * 2)),
                with: .color(emberColors[i % emberColors.count].opacity(alpha))
            )
        }

        let periodicFlash = sin(t * 1.9) > 0.94
        if bassLevel > 0.54 || periodicFlash {
            let intensity = max(Double(bassLevel), periodicFlash ? 0.65 : 0.0)
            var bolt = Path()
            var bx = Double(size.width) * (periodicFlash ? 0.64 : 0.34)
            var by: Double = 0
            bolt.move(to: CGPoint(x: bx, y: by))
            let stepSeed = Int(t * 8.0)
            for seg in 1...8 {
                bx += (pseudoRandom(stepSeed + seg * 7) - 0.5) * 62.0
                by += Double(size.height) * 0.068
                bolt.addLine(to: CGPoint(x: bx, y: by))
            }
            context.stroke(bolt, with: .color(Color(hex: "#F43F5E").opacity(intensity * 0.55)), lineWidth: 6.5)
            context.stroke(bolt, with: .color(Color.white.opacity(intensity * 0.85)), lineWidth: 1.8)
        }
    }

    private func drawAuroraAndFireflies(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        let ribbonColors: [Color] = [Color(hex: "#2DD4BF"), Color(hex: "#C084FC"), Color(hex: "#F472B6")]
        for b in 0..<3 {
            var ribbon = Path()
            let baseY = Double(size.height) * (0.20 + Double(b) * 0.08)
            ribbon.move(to: CGPoint(x: 0, y: baseY))
            for x in stride(from: 0.0, through: Double(size.width), by: 26.0) {
                let wave = sin(x * 0.011 + t * (0.55 + Double(b) * 0.15) + Double(b)) * 32.0
                ribbon.addLine(to: CGPoint(x: x, y: baseY + wave))
            }
            context.stroke(
                ribbon,
                with: .color(ribbonColors[b].opacity(0.15 + Double(midLevel) * 0.12)),
                style: StrokeStyle(lineWidth: 46, lineCap: .round)
            )
        }

        let count = Int(30.0 * particleScaleCount)
        for i in 0..<count {
            let fx = pseudoRandom(i * 23 + 1) * Double(size.width) + sin(t * 0.7 + Double(i)) * 26.0
            let fy = Double(size.height) * (0.35 + pseudoRandom(i * 23 + 2) * 0.58) + cos(t * 0.6 + Double(i)) * 20.0
            let glow = 0.2 + 0.8 * abs(sin(t * (1.3 + pseudoRandom(i * 23 + 3)) + Double(i)))
            let r = 1.8 + glow * 2.4
            let col = (i % 2 == 0) ? Color(hex: "#FDE047") : Color(hex: "#5EEAD4")
            context.fill(Path(ellipseIn: CGRect(x: fx - r * 2, y: fy - r * 2, width: r * 4, height: r * 4)), with: .color(col.opacity(glow * 0.22)))
            context.fill(Path(ellipseIn: CGRect(x: fx - r * 0.5, y: fy - r * 0.5, width: r, height: r)), with: .color(Color.white.opacity(glow * 0.9)))
        }
    }

    private func drawCrystalOcean(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        for layerIdx in 0..<4 {
            var wave = Path()
            let baseY = Double(size.height) * (0.56 + Double(layerIdx) * 0.10)
            wave.move(to: CGPoint(x: 0, y: size.height))
            wave.addLine(to: CGPoint(x: 0, y: baseY))
            for x in stride(from: 0.0, through: Double(size.width) + 20, by: 20.0) {
                let y = baseY + sin(x * 0.014 + t * (0.9 + Double(layerIdx) * 0.25)) * (15.0 + Double(bassLevel) * 14.0)
                wave.addLine(to: CGPoint(x: x, y: y))
            }
            wave.addLine(to: CGPoint(x: size.width, y: size.height))
            wave.closeSubpath()
            let col = (layerIdx % 2 == 0) ? secondaryColor : accentColor
            context.fill(wave, with: .color(col.opacity(0.12 + Double(layerIdx) * 0.03)))
        }
        drawMinimalSparkles(context: &context, size: size, t: t)
    }

    private func drawSynthwaveGrid(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        let horizonY = Double(size.height) * 0.60
        let sunR = min(Double(size.width) * 0.26, 118.0) * (1.0 + Double(bassLevel) * 0.08)
        let sunCenter = CGPoint(x: Double(size.width) * 0.5, y: horizonY - sunR * 0.35)
        let sunRect = CGRect(x: sunCenter.x - sunR, y: sunCenter.y - sunR, width: sunR * 2, height: sunR * 2)
        context.fill(
            Path(ellipseIn: sunRect),
            with: .linearGradient(
                Gradient(colors: [Color(hex: "#FDE047").opacity(0.75), Color(hex: "#F43F5E").opacity(0.75), Color(hex: "#9333EA").opacity(0.65)]),
                startPoint: CGPoint(x: sunCenter.x, y: sunRect.minY),
                endPoint: CGPoint(x: sunCenter.x, y: sunRect.maxY)
            )
        )

        let vanishX = Double(size.width) * 0.5
        for i in -7...7 {
            var line = Path()
            line.move(to: CGPoint(x: vanishX, y: horizonY))
            line.addLine(to: CGPoint(x: vanishX + Double(i) * 90.0, y: Double(size.height)))
            context.stroke(line, with: .color(accentColor.opacity(0.26)), lineWidth: 1.0)
        }

        let scroll = (t * 0.55).truncatingRemainder(dividingBy: 1.0)
        for row in 0..<9 {
            let p = pow((Double(row) + scroll) / 9.0, 1.85)
            let y = horizonY + p * (Double(size.height) - horizonY)
            var hLine = Path()
            hLine.move(to: CGPoint(x: 0, y: y))
            hLine.addLine(to: CGPoint(x: size.width, y: y))
            context.stroke(hLine, with: .color(secondaryColor.opacity(0.15 + p * 0.35)), lineWidth: 1.1)
        }
    }

    private func drawMinimalSparkles(context: inout GraphicsContext, size: CGSize, t: TimeInterval) {
        let count = Int(22.0 * particleScaleCount)
        for i in 0..<count {
            let speed = 16.0 + pseudoRandom(i * 31 + 1) * 24.0
            let y = Double(size.height) - (t * speed + pseudoRandom(i * 31 + 2) * Double(size.height))
                .truncatingRemainder(dividingBy: Double(size.height))
            let x = pseudoRandom(i * 31 + 3) * Double(size.width) + sin(t * 0.8 + Double(i)) * 16.0
            let r = 1.2 + pseudoRandom(i * 31 + 4) * 2.0
            let alpha = 0.22 + 0.48 * abs(sin(t * 1.4 + Double(i)))
            context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(Color.white.opacity(alpha)))
        }
    }
}
