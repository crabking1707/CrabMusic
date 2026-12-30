import SwiftUI
import UIKit

enum TimeFormat {
    static func mmss(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite && seconds > 0 else { return "0:00" }
        let total = Int(seconds.rounded(.down))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    static func vietnameseDateString(_ date: Date = Date()) -> String {
        let cal = Calendar(identifier: .gregorian)
        let weekday = cal.component(.weekday, from: date)
        let day = cal.component(.day, from: date)
        let month = cal.component(.month, from: date)
        let names = ["", "Chủ Nhật", "Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy"]
        let wName = (weekday >= 1 && weekday <= 7) ? names[weekday] : "Hôm nay"
        return "\(wName), \(day) tháng \(month)"
    }

    static func shortTimestamp(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm dd/MM/yy"
        return f.string(from: date)
    }
}

// MARK: - Track Artwork View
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
                        Color(hex: track?.accentHex ?? "#38BDF8"),
                        Color(hex: track?.secondaryHex ?? "#F472B6"),
                        Color(hex: "#0F172A")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: track?.mood.icon ?? "music.note")
                    .font(.system(size: size * 0.40, weight: .bold))
                    .foregroundColor(.white.opacity(0.92))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.85)
        )
    }
}

// MARK: - NEW DISTINCT SUBARU HOLOGRAPHIC PRISM REACTOR (Distinct from Melo's plain circular vinyl)
struct SubaruHolographicPrismReactor: View {
    let track: Track?
    let isPlaying: Bool
    let spectrumBars: [Float]
    let bassLevel: Float
    let spatialPan: Float
    let isSpatialActive: Bool
    let primaryColor: Color
    let secondaryColor: Color
    let tiltX: Double
    let tiltY: Double
    var diameter: CGFloat = 228

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 32.0, paused: !isPlaying)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let outerRot = isPlaying ? (t * 22.0).truncatingRemainder(dividingBy: 360.0) : 0.0
            let innerRot = isPlaying ? -(t * 34.0).truncatingRemainder(dividingBy: 360.0) : 0.0

            ZStack {
                // 1. Ambient Holographic Aura
                RoundedRectangle(cornerRadius: diameter * 0.28, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                primaryColor.opacity(0.32 + Double(bassLevel) * 0.28),
                                secondaryColor.opacity(0.14 + Double(bassLevel) * 0.16),
                                .clear
                            ],
                            center: .center,
                            startRadius: diameter * 0.18,
                            endRadius: diameter * 0.78
                        )
                    )
                    .frame(width: diameter * 1.42, height: diameter * 1.42)
                    .rotationEffect(.degrees(45))
                    .scaleEffect(1.0 + CGFloat(bassLevel) * 0.09)

                // 2. Counter-Rotating Geometric Cyber-Crystal Rings
                RoundedRectangle(cornerRadius: diameter * 0.34, style: .continuous)
                    .strokeBorder(
                        AngularGradient(
                            gradient: Gradient(colors: [primaryColor.opacity(0.65), .clear, secondaryColor.opacity(0.65), .clear, primaryColor.opacity(0.65)]),
                            center: .center
                        ),
                        lineWidth: 1.5
                    )
                    .frame(width: diameter * 1.04, height: diameter * 1.04)
                    .rotationEffect(.degrees(outerRot))

                RoundedRectangle(cornerRadius: diameter * 0.30, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.45), secondaryColor.opacity(0.35), primaryColor.opacity(0.45)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 1.1, dash: [8, 6])
                    )
                    .frame(width: diameter * 0.94, height: diameter * 0.94)
                    .rotationEffect(.degrees(innerRot))

                // 3. 64-Band Dual-Wing Holographic Laser Spectrum
                Canvas { context, size in
                    let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    let baseR = diameter * 0.46
                    let maxLen = diameter * 0.22
                    let count = max(1, spectrumBars.count)

                    for i in 0..<count {
                        let mirrorIdx = i < (count / 2) ? i * 2 : (count - 1 - (i - count / 2) * 2)
                        let safeIdx = max(0, min(count - 1, mirrorIdx))
                        let amp = CGFloat(spectrumBars[safeIdx])
                        let len = max(4.0, amp * maxLen)
                        let angle = (Double(i) / Double(count)) * (.pi * 2.0) - (.pi * 0.5)

                        let cA = CGFloat(cos(angle))
                        let sA = CGFloat(sin(angle))
                        let p0 = CGPoint(x: center.x + cA * baseR, y: center.y + sA * baseR)
                        let p1 = CGPoint(x: center.x + cA * (baseR + len), y: center.y + sA * (baseR + len))

                        var ray = Path()
                        ray.move(to: p0)
                        ray.addLine(to: p1)

                        let col = (i % 3 == 0) ? Color.white : ((i % 2 == 0) ? primaryColor : secondaryColor)
                        context.stroke(
                            ray,
                            with: .color(col.opacity(0.55 + Double(amp) * 0.45)),
                            style: StrokeStyle(lineWidth: 2.8, lineCap: .round)
                        )
                    }
                }
                .frame(width: diameter * 1.44, height: diameter * 1.44)

                // 4. 8D Spatial Orbiting Satellite Badge
                if isSpatialActive {
                    let orbitR = diameter * 0.61
                    let angleRad = Double(spatialPan) * (.pi * 0.5) - (.pi * 0.5)
                    Text("8D ORBIT")
                        .font(.system(size: 8.5, weight: .black, design: .rounded))
                        .foregroundColor(Color(hex: "#090D1A"))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(primaryColor))
                        .offset(
                            x: CGFloat(cos(angleRad)) * orbitR,
                            y: CGFloat(sin(angleRad)) * orbitR
                        )
                }

                // 5. Center 3D-Tilted Rounded-Squircle Liquid Glass Album Prism
                ZStack(alignment: .bottomTrailing) {
                    TrackArtworkView(
                        track: track,
                        size: diameter * 0.70,
                        cornerRadius: diameter * 0.18
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: diameter * 0.18, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.85), primaryColor.opacity(0.65), secondaryColor.opacity(0.65)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.8
                            )
                    )
                    .shadow(color: primaryColor.opacity(0.45), radius: 16, y: 6)

                    // Mini Crabking Crown Seal on Corner of Prism
                    Image(systemName: "crown.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(hex: "#FDE047"))
                        .padding(6)
                        .background(Circle().fill(Color.black.opacity(0.65)))
                        .overlay(Circle().strokeBorder(Color(hex: "#FDE047").opacity(0.6), lineWidth: 0.8))
                        .offset(x: -8, y: -8)
                }
                .scaleEffect(1.0 + CGFloat(bassLevel) * 0.04)
                .rotation3DEffect(
                    .degrees(tiltX * 10.0),
                    axis: (x: 0, y: 1, z: 0)
                )
                .rotation3DEffect(
                    .degrees(-tiltY * 8.0),
                    axis: (x: 1, y: 0, z: 0)
                )
            }
        }
    }
}

// MARK: - Classic Mechanical Vinyl + Pivoting Tonearm Option
struct SpinningVinylTurntableView: View {
    let track: Track?
    let isPlaying: Bool
    var discSize: CGFloat = 128
    var showTonearm: Bool = true
    var accentColor: Color = Color(hex: "#38BDF8")

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TimelineView(.animation(minimumInterval: 1.0 / 32.0, paused: !isPlaying)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let angle = isPlaying ? (t * 48.0).truncatingRemainder(dividingBy: 360.0) : 0.0

                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "#232034"), Color(hex: "#0D0B16"), Color(hex: "#1A172A"), Color(hex: "#090810")],
                                center: .center,
                                startRadius: discSize * 0.12,
                                endRadius: discSize * 0.5
                            )
                        )
                        .frame(width: discSize, height: discSize)

                    ForEach(0..<4, id: \.self) { idx in
                        let ratio = 0.58 + CGFloat(idx) * 0.11
                        Circle()
                            .strokeBorder(Color.white.opacity(idx % 2 == 0 ? 0.12 : 0.05), lineWidth: 0.7)
                            .frame(width: discSize * ratio, height: discSize * ratio)
                    }

                    ZStack {
                        TrackArtworkView(track: track, size: discSize * 0.50, cornerRadius: discSize * 0.25)
                            .clipShape(Circle())
                        Circle()
                            .strokeBorder(Color.white.opacity(0.55), lineWidth: 1.4)
                            .frame(width: discSize * 0.50, height: discSize * 0.50)
                        Circle()
                            .fill(Color(hex: "#0D0B16"))
                            .frame(width: discSize * 0.08, height: discSize * 0.08)
                    }
                    .rotationEffect(.degrees(angle))

                    Circle()
                        .strokeBorder(accentColor.opacity(0.45), lineWidth: 1.3)
                        .frame(width: discSize, height: discSize)
                }
            }
            .padding(.trailing, showTonearm ? discSize * 0.15 : 0)

            if showTonearm {
                VStack(spacing: 0) {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 20, height: 20)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: "#CBD5E1"))
                        .frame(width: 3.5, height: discSize * 0.52)
                    RoundedRectangle(cornerRadius: 2.5)
                        .fill(Color.white)
                        .frame(width: 9, height: 14)
                        .rotationEffect(.degrees(22))
                        .offset(x: -2, y: -2)
                }
                .rotationEffect(.degrees(isPlaying ? 21 : 3), anchor: .top)
                .animation(.spring(response: 0.55, dampingFraction: 0.75), value: isPlaying)
                .offset(x: 2, y: discSize * 0.04)
            }
        }
    }
}

// MARK: - Interactive Dual-Glow Waveform Scrubber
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
        VStack(spacing: 7) {
            GeometryReader { geo in
                let width = max(1, geo.size.width)
                let height = geo.size.height
                let bars = waveform.isEmpty ? Track.generateDefaultWaveform(seed: 1) : waveform
                let count = bars.count
                let spacing: CGFloat = 2.2
                let barWidth = max(1.8, (width - CGFloat(count - 1) * spacing) / CGFloat(count))
                let playheadX = width * CGFloat(effectiveProgress)

                ZStack(alignment: .leading) {
                    HStack(alignment: .center, spacing: spacing) {
                        ForEach(0..<count, id: \.self) { idx in
                            let barProgress = Double(idx) / Double(max(1, count - 1))
                            let isPlayed = barProgress <= effectiveProgress
                            let amp = CGFloat(max(0.14, min(1.0, bars[idx])))

                            Capsule(style: .continuous)
                                .fill(
                                    isPlayed
                                        ? LinearGradient(colors: [primaryColor, secondaryColor], startPoint: .bottom, endPoint: .top)
                                        : LinearGradient(colors: [Color.white.opacity(0.24), Color.white.opacity(0.14)], startPoint: .bottom, endPoint: .top)
                                )
                                .frame(width: barWidth, height: max(5, height * 0.86 * amp))
                        }
                    }
                    .frame(width: width, height: height)

                    // Laser Needle
                    Capsule(style: .continuous)
                        .fill(Color.white)
                        .frame(width: isDragging ? 3.8 : 2.6, height: height * 0.96)
                        .shadow(color: primaryColor, radius: 7)
                        .offset(x: min(width - 3, max(0, playheadX - 1.3)))

                    if isDragging {
                        Text(TimeFormat.mmss(dragProgress * duration))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(Capsule().fill(primaryColor))
                            .offset(x: min(width - 50, max(0, playheadX - 22)), y: -height * 0.74)
                    }
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            isDragging = true
                            let prog = min(1.0, max(0.0, Double(value.location.x / width)))
                            dragProgress = prog
                            let step = Int(prog * 32)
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
            .frame(height: DeviceMetrics.isCompactPhone ? 36 : 44)

            HStack {
                Text(TimeFormat.mmss(effectiveProgress * duration))
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.78))
                Spacer()
                Text(TimeFormat.mmss(duration))
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.78))
            }
        }
    }
}
