import SwiftUI
import UIKit

// MARK: - Time Formatting Helper
enum TimeFormat {
    static func mmss(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite && seconds > 0 else { return "0:00" }
        let total = Int(seconds.rounded(.down))
        let mins = total / 60
        let secs = total % 60
        return String(format: "%d:%02d", mins, secs)
    }

    static func vietnameseDateString(_ date: Date = Date()) -> String {
        let cal = Calendar(identifier: .gregorian)
        let weekday = cal.component(.weekday, from: date)
        let day = cal.component(.day, from: date)
        let month = cal.component(.month, from: date)
        let weekdayNames = ["", "Chủ Nhật", "Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy"]
        let wName = (weekday >= 1 && weekday <= 7) ? weekdayNames[weekday] : "Hôm nay"
        return "\(wName), \(day) tháng \(month)"
    }

    static func shortTimestamp(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm dd/MM/yy"
        return f.string(from: date)
    }
}

// MARK: - Track Artwork Renderer
struct TrackArtworkView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    let track: Track?
    var size: CGFloat = 56
    var cornerRadius: CGFloat = 14

    private var customUIImage: UIImage? {
        guard let fileName = track?.artworkFileName else { return nil }
        let url = libraryStore.artworkFolderURL.appendingPathComponent(fileName)
        return UIImage(contentsOfFile: url.path)
    }

    var body: some View {
        ZStack {
            if let uiImg = customUIImage {
                Image(uiImage: uiImg)
                    .resizable()
                    .scaledToFill()
            } else if let bundled = track?.bundledArtworkName {
                Image(bundled)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [
                        Color(hex: track?.accentHex ?? "#A855F7"),
                        Color(hex: track?.secondaryHex ?? "#38BDF8"),
                        Color(hex: "#1E1B4B")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: track?.mood.icon ?? "music.note")
                    .font(.system(size: size * 0.40, weight: .bold))
                    .foregroundStyle(.white.opacity(0.92))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.24), lineWidth: 0.8)
        )
    }
}

// MARK: - Realistic Spinning Vinyl Record + Pivoting Silver Tonearm
struct SpinningVinylTurntableView: View {
    let track: Track?
    let isPlaying: Bool
    var discSize: CGFloat = 132
    var showTonearm: Bool = true
    var accentColor: Color = Color(hex: "#C084FC")

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TimelineView(.animation(minimumInterval: 1.0 / 36.0, paused: !isPlaying)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let angle = isPlaying ? (t * 48.0).truncatingRemainder(dividingBy: 360.0) : 0.0

                ZStack {
                    // Ambient vinyl shadow
                    Circle()
                        .fill(Color.black.opacity(0.55))
                        .frame(width: discSize, height: discSize)
                        .shadow(color: accentColor.opacity(isPlaying ? 0.35 : 0.12), radius: 14, x: 0, y: 6)

                    // Outer dark LP vinyl body
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: "#232034"),
                                    Color(hex: "#0D0B16"),
                                    Color(hex: "#1A172A"),
                                    Color(hex: "#090810")
                                ],
                                center: .center,
                                startRadius: discSize * 0.12,
                                endRadius: discSize * 0.5
                            )
                        )
                        .frame(width: discSize, height: discSize)

                    // Concentric vinyl micro-grooves
                    ForEach(0..<5, id: \.self) { idx in
                        let ratio = 0.56 + CGFloat(idx) * 0.095
                        Circle()
                            .strokeBorder(Color.white.opacity(idx % 2 == 0 ? 0.11 : 0.05), lineWidth: 0.7)
                            .frame(width: discSize * ratio, height: discSize * ratio)
                    }

                    // Anisotropic diagonal vinyl sheen
                    Circle()
                        .fill(
                            AngularGradient(
                                gradient: Gradient(colors: [
                                    .clear,
                                    Color.white.opacity(0.16),
                                    .clear,
                                    accentColor.opacity(0.14),
                                    .clear,
                                    Color.white.opacity(0.16),
                                    .clear
                                ]),
                                center: .center
                            )
                        )
                        .frame(width: discSize * 0.96, height: discSize * 0.96)

                    // Rotating Center Album Label
                    ZStack {
                        TrackArtworkView(
                            track: track,
                            size: discSize * 0.50,
                            cornerRadius: discSize * 0.25
                        )
                        .clipShape(Circle())

                        Circle()
                            .strokeBorder(Color.white.opacity(0.55), lineWidth: 1.5)
                            .frame(width: discSize * 0.50, height: discSize * 0.50)

                        // Center spindle hole
                        Circle()
                            .fill(Color(hex: "#0D0B16"))
                            .frame(width: discSize * 0.075, height: discSize * 0.075)
                            .overlay(
                                Circle().strokeBorder(Color.white.opacity(0.65), lineWidth: 1)
                            )
                    }
                    .rotationEffect(.degrees(angle))

                    // Outer Metallic Rim
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.45), accentColor.opacity(0.35), Color.white.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.4
                        )
                        .frame(width: discSize, height: discSize)
                }
            }
            .padding(.trailing, showTonearm ? discSize * 0.16 : 0)

            // Animated Silver Turntable Tonearm
            if showTonearm {
                TurntableTonearmShapeView(isPlaying: isPlaying, height: discSize * 0.78)
                    .offset(x: 2, y: discSize * 0.04)
            }
        }
    }
}

private struct TurntableTonearmShapeView: View {
    let isPlaying: Bool
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            // Pivot Base
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.95), Color(hex: "#94A3B8"), Color(hex: "#334155")],
                        center: .center,
                        startRadius: 1,
                        endRadius: 13
                    )
                )
                .frame(width: 24, height: 24)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.75), lineWidth: 1))
                .shadow(color: .black.opacity(0.45), radius: 4, y: 2)

            // Arm Tube + Stylus Cartridge
            VStack(spacing: 0) {
                Spacer().frame(height: 12)
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(hex: "#CBD5E1"), Color(hex: "#64748B")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 4.2, height: height * 0.68)

                // Angled Headshell
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(hex: "#E2E8F0"))
                    .frame(width: 10, height: 16)
                    .rotationEffect(.degrees(22))
                    .offset(x: -3, y: -2)
            }
            .rotationEffect(.degrees(isPlaying ? 21 : 3), anchor: .top)
            .animation(.spring(response: 0.55, dampingFraction: 0.72), value: isPlaying)
        }
    }
}

// MARK: - 360° Radial Audio Spectrum + Vinyl Centerpiece (Now Playing)
struct CircularSpectrumVinylView: View {
    let track: Track?
    let isPlaying: Bool
    let spectrumBars: [Float]
    let bassLevel: Float
    let spatialPan: Float
    let isSpatialActive: Bool
    let primaryColor: Color
    let secondaryColor: Color
    var diameter: CGFloat = 248

    var body: some View {
        ZStack {
            // Bass-Reactive Ambient Halo Rings
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            primaryColor.opacity(0.28 + Double(bassLevel) * 0.28),
                            secondaryColor.opacity(0.10 + Double(bassLevel) * 0.14),
                            .clear
                        ],
                        center: .center,
                        startRadius: diameter * 0.26,
                        endRadius: diameter * 0.78
                    )
                )
                .frame(width: diameter * 1.48, height: diameter * 1.48)
                .scaleEffect(1.0 + CGFloat(bassLevel) * 0.08)

            // 64 Radial Frequency Bars around the Vinyl Perimeter
            Canvas { context, size in
                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                let innerRadius = diameter * 0.45
                let maxBarLength = diameter * 0.20
                let count = max(1, spectrumBars.count)

                for i in 0..<count {
                    // Mirror spectrum symmetrically around circle for balanced visual beauty
                    let mirrorIdx = i < (count / 2) ? i * 2 : (count - 1 - (i - count / 2) * 2)
                    let safeIdx = max(0, min(count - 1, mirrorIdx))
                    let amp = CGFloat(spectrumBars[safeIdx])
                    let barLen = max(5.0, amp * maxBarLength)
                    let theta = (Double(i) / Double(count)) * (.pi * 2.0) - (.pi * 0.5)

                    let cosT = CGFloat(cos(theta))
                    let sinT = CGFloat(sin(theta))
                    let p0 = CGPoint(x: center.x + cosT * innerRadius, y: center.y + sinT * innerRadius)
                    let p1 = CGPoint(x: center.x + cosT * (innerRadius + barLen), y: center.y + sinT * (innerRadius + barLen))

                    var barPath = Path()
                    barPath.move(to: p0)
                    barPath.addLine(to: p1)

                    let colorMix = Double(i) / Double(count)
                    let strokeColor = (i % 2 == 0) ? primaryColor : secondaryColor
                    context.stroke(
                        barPath,
                        with: .linearGradient(
                            Gradient(colors: [
                                strokeColor.opacity(0.65 + Double(amp) * 0.35),
                                Color.white.opacity(0.55 + colorMix * 0.35)
                            ]),
                            startPoint: p0,
                            endPoint: p1
                        ),
                        style: StrokeStyle(lineWidth: 3.4, lineCap: .round)
                    )
                }
            }
            .frame(width: diameter * 1.42, height: diameter * 1.42)

            // 8D Spatial Orbiting Sound Indicator Satellite
            if isSpatialActive {
                let orbitR = diameter * 0.63
                let angleRad = Double(spatialPan) * (.pi * 0.5) - (.pi * 0.5)
                Circle()
                    .strokeBorder(primaryColor.opacity(0.22), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .frame(width: orbitR * 2, height: orbitR * 2)

                HStack(spacing: 3) {
                    Image(systemName: "waveform")
                        .font(.system(size: 9, weight: .bold))
                    Text("8D")
                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Capsule().fill(primaryColor.opacity(0.85)))
                .shadow(color: primaryColor, radius: 8)
                .offset(
                    x: CGFloat(cos(angleRad)) * orbitR,
                    y: CGFloat(sin(angleRad)) * orbitR
                )
            }

            // Center Spinning Vinyl Disc
            SpinningVinylTurntableView(
                track: track,
                isPlaying: isPlaying,
                discSize: diameter * 0.84,
                showTonearm: false,
                accentColor: primaryColor
            )
        }
    }
}

// MARK: - Interactive Audio Waveform Scrubber
struct InteractiveWaveformScrubber: View {
    let waveform: [Float]
    let currentTime: TimeInterval
    let duration: TimeInterval
    let primaryColor: Color
    let secondaryColor: Color
    let onSeek: (TimeInterval) -> Void

    @State private var isDragging: Bool = false
    @State private var dragProgress: Double = 0.0
    @State private var lastTickStep: Int = -1

    private var effectiveProgress: Double {
        if isDragging { return dragProgress }
        guard duration > 0 else { return 0 }
        return min(1.0, max(0.0, currentTime / duration))
    }

    var body: some View {
        VStack(spacing: 10) {
            GeometryReader { geo in
                let width = max(1, geo.size.width)
                let height = geo.size.height
                let bars = waveform.isEmpty ? Track.generateDefaultWaveform(seed: 1) : waveform
                let count = bars.count
                let spacing: CGFloat = 2.4
                let barWidth = max(2.0, (width - CGFloat(count - 1) * spacing) / CGFloat(count))
                let playheadX = width * CGFloat(effectiveProgress)

                ZStack(alignment: .leading) {
                    // Waveform Bars
                    HStack(alignment: .center, spacing: spacing) {
                        ForEach(0..<count, id: \.self) { idx in
                            let barProgress = Double(idx) / Double(max(1, count - 1))
                            let isPlayed = barProgress <= effectiveProgress
                            let amp = CGFloat(max(0.14, min(1.0, bars[idx])))

                            Capsule(style: .continuous)
                                .fill(
                                    isPlayed
                                        ? LinearGradient(
                                            colors: [primaryColor, secondaryColor],
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                        : LinearGradient(
                                            colors: [Color.white.opacity(0.22), Color.white.opacity(0.14)],
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                )
                                .frame(width: barWidth, height: max(6, height * 0.86 * amp))
                        }
                    }
                    .frame(width: width, height: height)

                    // Glowing Vertical Laser Playhead Needle
                    Capsule(style: .continuous)
                        .fill(Color.white)
                        .frame(width: isDragging ? 4.0 : 2.8, height: isDragging ? height * 1.05 : height * 0.94)
                        .shadow(color: primaryColor, radius: 8)
                        .shadow(color: .white, radius: 4)
                        .offset(x: min(width - 3, max(0, playheadX - 1.5)))

                    // Floating Timestamp Tooltip while Scrubbing
                    if isDragging {
                        Text(TimeFormat.mmss(dragProgress * duration))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(primaryColor.opacity(0.92)))
                            .offset(x: min(width - 52, max(0, playheadX - 24)), y: -height * 0.72)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            isDragging = true
                            let prog = min(1.0, max(0.0, Double(value.location.x / width)))
                            dragProgress = prog
                            let step = Int(prog * 34)
                            if step != lastTickStep {
                                lastTickStep = step
                                Haptics.soft()
                            }
                        }
                        .onEnded { value in
                            let prog = min(1.0, max(0.0, Double(value.location.x / width)))
                            isDragging = false
                            Haptics.light()
                            onSeek(prog * duration)
                        }
                )
            }
            .frame(height: 46)

            // Elapsed & Total Time Row
            HStack {
                Text(TimeFormat.mmss(effectiveProgress * duration))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.78))
                Spacer()
                Text(TimeFormat.mmss(duration))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.78))
            }
        }
    }
}
