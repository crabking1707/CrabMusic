import SwiftUI
import UniformTypeIdentifiers
import UIKit

// MARK: - Tab 5: Subaru × Crabking 3D Galaxy ("Thiên Hà 3D")
struct CosmicOrbitAccountTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    enum OrbitPlanet: String, CaseIterable, Identifiable {
        case favorites = "Yêu thích"
        case mood = "Tâm trạng"
        case journey = "Hành trình"
        case taste = "Gu nhạc"
        case achievements = "Thành tích"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .favorites: return "heart.fill"
            case .mood: return "sparkles"
            case .journey: return "clock.fill"
            case .taste: return "music.note"
            case .achievements: return "crown.fill"
            }
        }

        var colors: [Color] {
            switch self {
            case .favorites: return [Color(hex: "#F9A8D4"), Color(hex: "#DB2777"), Color(hex: "#831843")]
            case .mood: return [Color(hex: "#67E8F9"), Color(hex: "#0284C7"), Color(hex: "#1E3A8A")]
            case .journey: return [Color(hex: "#93C5FD"), Color(hex: "#4F46E5"), Color(hex: "#1E1B4B")]
            case .taste: return [Color(hex: "#D8B4FE"), Color(hex: "#7E22CE"), Color(hex: "#3B0764")]
            case .achievements: return [Color(hex: "#FDE047"), Color(hex: "#D97706"), Color(hex: "#78350F")]
            }
        }
    }

    @State private var userOrbitDragAngle: Double = 0.0
    @State private var lastDragValue: CGFloat = 0.0
    @State private var zoomedPlanet: OrbitPlanet? = nil
    @State private var showProfileEditSheet: Bool = false
    @State private var showHistoryJourneySheet: Bool = false

    var body: some View {
        ZStack {
            if let planet = zoomedPlanet {
                planetZoomDetailView(planet)
            } else {
                orbitSolarSystemOverview
            }
        }
        .sheet(isPresented: $showProfileEditSheet) {
            EditUserProfileSheet()
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(isPresented: $showHistoryJourneySheet) {
            ListeningJourneyAndHistorySheet()
                .adaptiveSheetDetents(allowMedium: false)
        }
    }

    private var orbitSolarSystemOverview: some View {
        let orbitStageH: CGFloat = DeviceMetrics.isCompactPhone ? 265 : 315

        return ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 14) {
                CrabkingSignatureBadge(compact: false, primaryColor: themeStore.primaryColor)
                    .padding(.top, 4)

                Text("Vuốt ngang xoay thiên hà 3D · Chạm hành tinh để mở kho dữ liệu")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.66))
                    .multilineTextAlignment(.center)

                TimelineView(.animation(minimumInterval: 1.0 / 32.0)) { timeline in
                    let autoAngle = timeline.date.timeIntervalSinceReferenceDate * 0.24
                    let baseAngle = autoAngle + userOrbitDragAngle

                    GeometryReader { geo in
                        let center = CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.48)
                        let radiusX = min(geo.size.width * 0.38, 156.0)
                        let radiusY: CGFloat = DeviceMetrics.isCompactPhone ? 48.0 : 58.0

                        ZStack {
                            Ellipse()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [themeStore.primaryColor.opacity(0.55), Color.white.opacity(0.25), themeStore.secondaryColor.opacity(0.55)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 1.2
                                )
                                .frame(width: radiusX * 2.05, height: radiusY * 2.05)
                                .position(center)

                            centralAvatarPlanet
                                .position(center)
                                .zIndex(0)

                            ForEach(Array(OrbitPlanet.allCases.enumerated()), id: \.element.id) { idx, planet in
                                let theta = baseAngle + (Double(idx) / Double(OrbitPlanet.allCases.count)) * (.pi * 2.0)
                                let depth = sin(theta)
                                let px = center.x + CGFloat(cos(theta)) * radiusX
                                let py = center.y + CGFloat(depth) * radiusY
                                let scale = 0.74 + CGFloat(depth + 1.0) * 0.21

                                Button {
                                    Haptics.medium()
                                    withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                                        zoomedPlanet = planet
                                    }
                                } label: {
                                    RingedPlanetView(planet: planet, size: DeviceMetrics.isCompactPhone ? 50 : 56)
                                }
                                .buttonStyle(.plain)
                                .scaleEffect(scale)
                                .opacity(0.65 + (depth + 1.0) * 0.175)
                                .position(x: px, y: py)
                                .zIndex(depth)
                            }
                        }
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture()
                                .onChanged { val in
                                    let delta = val.translation.width - lastDragValue
                                    lastDragValue = val.translation.width
                                    userOrbitDragAngle += Double(delta) * 0.015
                                }
                                .onEnded { _ in lastDragValue = 0 }
                        )
                    }
                }
                .frame(height: orbitStageH)

                VStack(spacing: 6) {
                    Button {
                        Haptics.light()
                        showProfileEditSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Text(libraryStore.userDisplayName)
                                .font(.system(size: 23, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 15))
                                .foregroundColor(themeStore.primaryColor)
                        }
                    }
                    .buttonStyle(.plain)

                    Text(libraryStore.userBioTagline)
                        .font(.system(size: 12.5))
                        .foregroundColor(.white.opacity(0.70))

                    HStack(spacing: 10) {
                        statPill(value: String(format: "%.0f phút", max(1, libraryStore.totalListenedMinutes)), label: "Thưởng thức")
                        statPill(value: "\(libraryStore.dailyStreak) ngày", label: "Liên tiếp")
                        statPill(value: "\(libraryStore.allTracks.count) bài", label: "Kho nhạc")
                    }
                    .padding(.top, 4)
                }

                // Official Crabking Author Plaque
                VStack(spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundColor(Color(hex: "#FDE047"))
                        Text("Tác giả & Kiến trúc sư: Crabking")
                            .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                    Text("Subaru v\(AppConstants.appVersion) · Tối ưu phần cứng cho iPhone 7 (iOS 15.8.7) & iPhone 11 (iOS 18.7.2)")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.62))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .liquidGlass(cornerRadius: 20, tint: Color(hex: "#FDE047"), isHighlighted: true, showShadow: false)

                Spacer().frame(height: DeviceMetrics.contentBottomClearance)
            }
            .padding(.horizontal, 16)
        }
    }

    private var centralAvatarPlanet: some View {
        let coreSize: CGFloat = DeviceMetrics.isCompactPhone ? 86 : 98
        return Button {
            Haptics.light()
            showProfileEditSheet = true
        } label: {
            ZStack {
                Ellipse()
                    .strokeBorder(
                        LinearGradient(
                            colors: [themeStore.primaryColor.opacity(0.8), Color.white.opacity(0.6), themeStore.secondaryColor.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 2.0
                    )
                    .frame(width: coreSize * 1.65, height: coreSize * 0.45)
                    .rotationEffect(.degrees(-12))

                Group {
                    if let avatarImg = libraryStore.loadUserAvatarUIImage() {
                        Image(uiImage: avatarImg)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image("bg_anime_lofi")
                            .resizable()
                            .scaledToFill()
                    }
                }
                .frame(width: coreSize, height: coreSize)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(themeStore.accentGradient, lineWidth: 2.4))
            }
        }
        .buttonStyle(.plain)
    }

    private func statPill(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10.5))
                .foregroundColor(.white.opacity(0.60))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)
    }

    private func planetZoomDetailView(_ planet: OrbitPlanet) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                HStack {
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                            zoomedPlanet = nil
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.left")
                            Text("Thiên hà")
                        }
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                    }
                    Spacer()
                    CrabkingSignatureBadge(compact: true, primaryColor: themeStore.primaryColor)
                }

                RingedPlanetView(planet: planet, size: 132, showLabel: false)
                Text(planet.rawValue)
                    .font(.system(size: 25, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)

                switch planet {
                case .favorites:
                    ForEach(libraryStore.favoriteTracks) { track in
                        Button {
                            audioEngine.playTrack(track, in: libraryStore.favoriteTracks)
                        } label: {
                            HStack(spacing: 11) {
                                TrackArtworkView(track: track, size: 44, cornerRadius: 11)
                                VStack(alignment: .leading) {
                                    Text(track.title).font(.system(size: 14.5, weight: .bold)).foregroundColor(.white).lineLimit(1)
                                    Text(track.artist).font(.system(size: 11.5)).foregroundColor(.white.opacity(0.65))
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill").font(.system(size: 22)).foregroundColor(themeStore.primaryColor)
                            }
                            .padding(10)
                            .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)
                        }
                        .buttonStyle(.plain)
                    }

                case .mood:
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(TrackMood.allCases) { mood in
                            let matching = libraryStore.allTracks.filter { $0.mood == mood }
                            Button {
                                guard let first = matching.first else { return }
                                audioEngine.playTrack(first, in: matching)
                            } label: {
                                VStack(spacing: 5) {
                                    Image(systemName: mood.icon).font(.system(size: 20)).foregroundColor(Color(hex: mood.primaryHex))
                                    Text(mood.title).font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                                    Text("\(matching.count) bài").font(.system(size: 11.5)).foregroundColor(.white.opacity(0.6))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .liquidGlass(cornerRadius: 16, tint: Color(hex: mood.primaryHex), showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                case .journey:
                    Text(String(format: "%.1f phút thưởng thức · %d ngày liên tiếp", libraryStore.totalListenedMinutes, libraryStore.dailyStreak))
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                    Button {
                        showHistoryJourneySheet = true
                    } label: {
                        Text("Xem nhật ký 500 lượt nghe")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(themeStore.primaryColor))
                    }

                case .taste:
                    ForEach(libraryStore.artistListeningBreakdown.prefix(8), id: \.artist) { item in
                        HStack {
                            Image(systemName: "music.mic").foregroundColor(themeStore.primaryColor)
                            Text(item.artist).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                            Spacer()
                            Text(TimeFormat.mmss(item.seconds)).font(.system(size: 12.5, design: .monospaced)).foregroundColor(themeStore.primaryColor)
                        }
                        .padding(13)
                        .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)
                    }

                case .achievements:
                    ForEach(libraryStore.achievements) { badge in
                        HStack(spacing: 11) {
                            Image(systemName: badge.isUnlocked ? badge.icon : "lock.fill")
                                .foregroundColor(badge.isUnlocked ? Color(hex: "#FDE047") : .white.opacity(0.4))
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.white.opacity(0.08)))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(badge.title).font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                                Text(badge.subtitle).font(.system(size: 11.5)).foregroundColor(.white.opacity(0.62))
                            }
                            Spacer()
                            Text(badge.progressText).font(.system(size: 11, weight: .bold)).foregroundColor(themeStore.primaryColor)
                        }
                        .padding(12)
                        .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, isHighlighted: badge.isUnlocked, showShadow: false)
                    }
                }

                Spacer().frame(height: DeviceMetrics.contentBottomClearance)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
    }
}

private struct RingedPlanetView: View {
    let planet: CosmicOrbitAccountTabView.OrbitPlanet
    var size: CGFloat = 56
    var showLabel: Bool = true

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(planet.colors[0].opacity(0.28))
                    .frame(width: size * 1.28, height: size * 1.28)
                    .blur(radius: size * 0.14)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [planet.colors[0], planet.colors[1], planet.colors[2]],
                            center: UnitPoint(x: 0.32, y: 0.28),
                            startRadius: 2,
                            endRadius: size * 0.56
                        )
                    )
                    .frame(width: size, height: size)

                Ellipse()
                    .strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.75), planet.colors[0], .white.opacity(0.25)], startPoint: .leading, endPoint: .trailing),
                        lineWidth: max(1.5, size * 0.04)
                    )
                    .frame(width: size * 1.54, height: size * 0.40)
                    .rotationEffect(.degrees(-14))

                Image(systemName: planet.icon)
                    .font(.system(size: max(9, size * 0.21), weight: .bold))
                    .foregroundColor(.white)
                    .padding(size * 0.09)
                    .background(Circle().fill(Color.black.opacity(0.6)))
                    .offset(x: size * 0.35, y: size * 0.33)
            }

            if showLabel {
                Text(planet.rawValue)
                    .font(.system(size: 11.5, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black, radius: 4)
            }
        }
    }
}

private struct EditUserProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    @State private var name: String = ""
    @State private var bio: String = ""
    @State private var showAvatarPicker: Bool = false

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(spacing: 15) {
                HStack {
                    Text("Hồ sơ Subaru")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button("Lưu") {
                        if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                            libraryStore.userDisplayName = name
                        }
                        libraryStore.userBioTagline = bio
                        Haptics.success()
                        dismiss()
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(themeStore.primaryColor)
                }

                Button {
                    showAvatarPicker = true
                } label: {
                    VStack(spacing: 6) {
                        if let img = libraryStore.loadUserAvatarUIImage() {
                            Image(uiImage: img).resizable().scaledToFill().frame(width: 82, height: 82).clipShape(Circle())
                        } else {
                            Image("bg_anime_lofi").resizable().scaledToFill().frame(width: 82, height: 82).clipShape(Circle())
                        }
                        Text("Đổi ảnh đại diện từ Thư viện")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(themeStore.primaryColor)
                    }
                }
                .buttonStyle(.plain)

                TextField("Tên hiển thị", text: $name)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 13).fill(Color.white.opacity(0.08)))

                TextField("Chữ ký âm nhạc", text: $bio)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 13).fill(Color.white.opacity(0.08)))

                Spacer()
            }
            .padding(20)
            .onAppear {
                name = libraryStore.userDisplayName
                bio = libraryStore.userBioTagline
            }
            .sheet(isPresented: $showAvatarPicker) {
                SystemPhotoVideoPicker(filter: .images, onPickedImage: { img in
                    libraryStore.saveUserAvatarImage(img)
                })
            }
        }
    }
}

// MARK: - Full-Screen StandBy Nightstand Clock (Supports iPhone 7 & iPhone 11 Portrait + Landscape)
struct StandbyClockFullView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    @State private var currentDate: Date = Date()
    @State private var keepScreenAwake: Bool = true
    @State private var nightDimLevel: Double = 0.14

    private let clockTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    private var activeTrack: Track? {
        audioEngine.currentTrack ?? libraryStore.allTracks.first
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: currentDate)
    }

    private var secondsComponent: Int {
        Calendar.current.component(.second, from: currentDate)
    }

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height

            ZStack {
                LiveBackgroundView(
                    bassLevel: audioEngine.bassLevel,
                    midLevel: audioEngine.midLevel,
                    isPlaying: audioEngine.isPlaying
                )

                Color.black.opacity(nightDimLevel).ignoresSafeArea()

                if isLandscape {
                    HStack(spacing: 28) {
                        vinylWith60SecondTicks(size: min(geo.size.height * 0.68, 255))
                        clockAndControlsColumn(largeClockSize: DeviceMetrics.isCompactPhone ? 62 : 76)
                    }
                    .padding(.horizontal, 28)
                } else {
                    VStack(spacing: DeviceMetrics.isCompactPhone ? 14 : 22) {
                        Spacer().frame(height: 40)
                        vinylWith60SecondTicks(size: min(geo.size.width * 0.60, DeviceMetrics.isCompactPhone ? 200 : 245))
                        clockAndControlsColumn(largeClockSize: DeviceMetrics.isCompactPhone ? 58 : 70)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }

                // Top Utility Bar
                VStack {
                    HStack(spacing: 10) {
                        Button {
                            Haptics.soft()
                            nightDimLevel = nightDimLevel < 0.35 ? 0.55 : 0.12
                        } label: {
                            Image(systemName: "moon.fill")
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "#FEF08A"))
                                .frame(width: 40, height: 40)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }

                        Button {
                            keepScreenAwake.toggle()
                            UIApplication.shared.isIdleTimerDisabled = keepScreenAwake
                        } label: {
                            Text(keepScreenAwake ? "Luôn sáng màn" : "Tự tắt màn")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(keepScreenAwake ? themeStore.primaryColor : .white.opacity(0.65))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7.5)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                        }

                        Button {
                            Haptics.medium()
                            themeStore.cycleNextVideoScene()
                        } label: {
                            Image(systemName: "film.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }

                        Spacer()

                        LiquidGlassCircleButton(icon: "xmark", size: 38, tint: themeStore.primaryColor) {
                            UIApplication.shared.isIdleTimerDisabled = false
                            dismiss()
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
                    Spacer()
                }
            }
        }
        .onReceive(clockTimer) { now in currentDate = now }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func vinylWith60SecondTicks(size: CGFloat) -> some View {
        ZStack {
            Canvas { context, canvasSize in
                let c = CGPoint(x: canvasSize.width * 0.5, y: canvasSize.height * 0.5)
                let r0 = size * 0.54
                let r1 = size * 0.59
                for s in 0..<60 {
                    let angle = (Double(s) / 60.0) * (.pi * 2.0) - (.pi * 0.5)
                    let lit = s <= secondsComponent
                    let isMajor = (s % 5 == 0)
                    let p0 = CGPoint(x: c.x + CGFloat(cos(angle)) * r0, y: c.y + CGFloat(sin(angle)) * r0)
                    let p1 = CGPoint(x: c.x + CGFloat(cos(angle)) * (isMajor ? r1 + 4 : r1), y: c.y + CGFloat(sin(angle)) * (isMajor ? r1 + 4 : r1))
                    var tick = Path()
                    tick.move(to: p0)
                    tick.addLine(to: p1)
                    context.stroke(
                        tick,
                        with: .color(lit ? themeStore.primaryColor : Color.white.opacity(0.22)),
                        style: StrokeStyle(lineWidth: isMajor ? 2.2 : 1.3, lineCap: .round)
                    )
                }
            }
            .frame(width: size * 1.26, height: size * 1.26)

            SpinningVinylTurntableView(
                track: activeTrack,
                isPlaying: audioEngine.isPlaying,
                discSize: size,
                showTonearm: false,
                accentColor: themeStore.primaryColor
            )
        }
    }

    private func clockAndControlsColumn(largeClockSize: CGFloat) -> some View {
        VStack(spacing: 10) {
            CrabkingSignatureBadge(compact: true, primaryColor: themeStore.primaryColor)

            Text(TimeFormat.vietnameseDateString(currentDate))
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.9))

            Text(timeString)
                .font(.system(size: largeClockSize, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: themeStore.glowColor.opacity(0.55), radius: 14)

            VStack(spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(activeTrack?.title ?? "Subaru")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(activeTrack?.artist ?? "Crabking")
                            .font(.system(size: 11.5))
                            .foregroundColor(.white.opacity(0.68))
                            .lineLimit(1)
                    }
                    Spacer()
                    EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor)
                }

                HStack(spacing: 26) {
                    Button { audioEngine.playPrevious() } label: {
                        Image(systemName: "backward.end.fill").font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                    }
                    Button { audioEngine.togglePlayPause() } label: {
                        Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18, weight: .black))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(themeStore.primaryColor))
                    }
                    Button { audioEngine.playNext(userInitiated: true) } label: {
                        Image(systemName: "forward.end.fill").font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: 300)
            .liquidGlass(cornerRadius: 22, tint: themeStore.primaryColor, isHighlighted: true)
        }
    }
}

// MARK: - Live Video Anime & Wallpaper Studio (17 Worlds + Custom MP4/Photo Picker)
struct LiveWallpaperStudioSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var libraryStore: LibraryStore

    @State private var selectedCategory: String = "Tất cả"
    @State private var showCustomVideoPicker: Bool = false
    @State private var showCustomImagePicker: Bool = false

    private let categories = ["Tất cả", "Video Anime", "Anime Girl", "Lofi & Mơ mộng", "Kịch tính", "Cá nhân"]

    private var filteredScenes: [LiveBackgroundScene] {
        if selectedCategory == "Tất cả" { return LiveBackgroundScene.builtInScenes }
        return LiveBackgroundScene.builtInScenes.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Kho Video Động Anime & Nền")
                                .font(.system(size: 20, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            Text("5 Video MP4 chuyển động thực · 12 cảnh 4K & Shader · by Crabking")
                                .font(.system(size: 11.5))
                                .foregroundColor(.white.opacity(0.65))
                        }
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(.white.opacity(0.8))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories, id: \.self) { cat in
                                let active = (selectedCategory == cat)
                                Button {
                                    Haptics.soft()
                                    selectedCategory = cat
                                } label: {
                                    Text(cat)
                                        .font(.system(size: 12.5, weight: .bold))
                                        .foregroundColor(active ? Color(hex: "#090D1A") : .white)
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 7.5)
                                        .background(Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.09)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Custom Video / Photo Import Buttons (iOS 15.8.7 & iOS 18.7.2 Native!)
                    HStack(spacing: 10) {
                        Button {
                            showCustomVideoPicker = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "film.fill")
                                Text("Nhập Video MP4 riêng")
                            }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                        }
                        .buttonStyle(.plain)

                        Button {
                            showCustomImagePicker = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "photo.fill")
                                Text("Nhập Ảnh nền riêng")
                            }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .liquidGlass(cornerRadius: 14, tint: themeStore.secondaryColor, showShadow: false)
                        }
                        .buttonStyle(.plain)
                    }

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 11), GridItem(.flexible(), spacing: 11)], spacing: 11) {
                        ForEach(filteredScenes) { scene in
                            scenePreviewCard(scene)
                        }
                    }

                    // Optical & Glass Tuning
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tinh chỉnh kính Liquid Glass & độ trong Video")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(.white)

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Độ tối nền (giảm xuống để ngắm rõ Video Anime)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.78))
                                Spacer()
                                Text("\(Int(themeStore.backgroundDimOpacity * 100))%")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(themeStore.primaryColor)
                            }
                            Slider(value: $themeStore.backgroundDimOpacity, in: 0.05...0.75)
                                .accentColor(themeStore.primaryColor)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Độ mờ sương nền (Blur)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.78))
                                Spacer()
                                Text("\(Int(themeStore.backgroundBlurRadius)) px")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(themeStore.primaryColor)
                            }
                            Slider(value: $themeStore.backgroundBlurRadius, in: 0...20)
                                .accentColor(themeStore.primaryColor)
                        }

                        Toggle("Nhịp đập phóng nhẹ theo Bass bài hát", isOn: $themeStore.beatReactiveBackground)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(15)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)
                }
                .padding(18)
            }
        }
        .sheet(isPresented: $showCustomVideoPicker) {
            SystemPhotoVideoPicker(filter: .videos, onPickedVideoURL: { videoURL in
                if let saved = libraryStore.saveCustomWallpaperVideoFile(from: videoURL) {
                    themeStore.customBackgroundFileName = saved
                    themeStore.customBackgroundIsVideo = true
                    themeStore.selectedSceneID = "custom_user_media"
                    Haptics.success()
                }
                try? FileManager.default.removeItem(at: videoURL)
            })
        }
        .sheet(isPresented: $showCustomImagePicker) {
            SystemPhotoVideoPicker(filter: .images, onPickedImage: { img in
                if let saved = libraryStore.saveCustomWallpaperImage(img) {
                    themeStore.customBackgroundFileName = saved
                    themeStore.customBackgroundIsVideo = false
                    themeStore.selectedSceneID = "custom_user_media"
                    Haptics.success()
                }
            })
        }
    }

    private func scenePreviewCard(_ scene: LiveBackgroundScene) -> some View {
        let isSelected = (themeStore.selectedSceneID == scene.id)
        return Button {
            Haptics.medium()
            themeStore.selectedSceneID = scene.id
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                ZStack(alignment: .topLeading) {
                    Group {
                        if let asset = scene.assetImageName {
                            Image(asset)
                                .resizable()
                                .scaledToFill()
                        } else {
                            LinearGradient(
                                colors: scene.gradientHexes.map { Color(hex: $0) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .overlay(
                                Image(systemName: scene.isCustomMedia ? "film.fill" : "sparkles")
                                    .font(.system(size: 26))
                                    .foregroundColor(.white.opacity(0.85))
                            )
                        }
                    }
                    .frame(height: 132)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    HStack {
                        if scene.bundledVideoName != nil {
                            HStack(spacing: 3) {
                                Image(systemName: "play.fill").font(.system(size: 8))
                                Text("LIVE MP4").font(.system(size: 8.5, weight: .black, design: .rounded))
                            }
                            .foregroundColor(Color(hex: "#090D1A"))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3.5)
                            .background(Capsule().fill(Color(hex: "#4ADE80")))
                        }
                        Spacer()
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 19))
                                .foregroundColor(themeStore.primaryColor)
                                .background(Circle().fill(Color.black.opacity(0.65)))
                        }
                    }
                    .padding(7)
                }

                Text(scene.title)
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text(scene.subtitle)
                    .font(.system(size: 10.5))
                    .foregroundColor(.white.opacity(0.62))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(9)
            .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, isHighlighted: isSelected, showShadow: false)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Subaru × Crabking Command Vault ("Trung tâm cài đặt & Sao lưu")
struct LibraryHubModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    @State private var showHistoryJourney: Bool = false
    @State private var showMonthlyWrapped: Bool = false
    @State private var showPersonalization: Bool = false
    @State private var showWallpaperStudio: Bool = false
    @State private var showRestoreImporter: Bool = false
    @State private var showBackupShareSheet: Bool = false
    @State private var backupFileURL: URL? = nil
    @State private var statusMessage: String? = nil

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Trung Tâm Subaru")
                                .font(.system(size: 21, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            Text("Phát triển toàn diện bởi Crabking · v\(AppConstants.appVersion)")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#FDE047"))
                        }
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(.white.opacity(0.8))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    VStack(spacing: 9) {
                        hubRow(icon: "film.fill", color: "#4ADE80", title: "Kho Video Động Anime Girl & Nền 60fps") {
                            showWallpaperStudio = true
                        }
                        hubRow(icon: "paintpalette.fill", color: "#38BDF8", title: "Cá nhân hóa Bảng màu & Liquid Glass") {
                            showPersonalization = true
                        }
                        hubRow(icon: "crown.fill", color: "#FDE047", title: "Hành trình, Huy hiệu & 500 lượt nghe") {
                            showHistoryJourney = true
                        }
                        hubRow(icon: "calendar", color: "#F472B6", title: "Tổng kết tháng (Subaru Wrapped)") {
                            showMonthlyWrapped = true
                        }
                    }

                    Text("SAO LƯU & ĐỒNG BỘ DỮ LIỆU")
                        .font(.system(size: 10.5, weight: .black))
                        .tracking(1.0)
                        .foregroundColor(.white.opacity(0.55))

                    VStack(spacing: 9) {
                        hubRow(icon: "square.and.arrow.up.fill", color: "#4ADE80", title: "Xuất bản sao lưu thư viện (.JSON)") {
                            if let url = libraryStore.exportBackupJSON() {
                                backupFileURL = url
                                showBackupShareSheet = true
                            }
                        }
                        hubRow(icon: "arrow.counterclockwise.circle.fill", color: "#38BDF8", title: "Khôi phục dữ liệu từ tệp sao lưu") {
                            showRestoreImporter = true
                        }
                    }

                    if let msg = statusMessage {
                        Text(msg)
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundColor(Color(hex: "#4ADE80"))
                    }

                    // Dedicated Crabking Credits & Device Optimization Plaque
                    VStack(alignment: .leading, spacing: 6) {
                        CrabkingSignatureBadge(compact: false, primaryColor: themeStore.primaryColor)
                        Text("Ứng dụng âm nhạc Subaru được thiết kế riêng với kiến trúc Liquid Glass Prism, hỗ trợ giải mã Video nền Anime phần cứng mượt mà trên cả iPhone 7 (iOS 15.8.7) và iPhone 11 (iOS 18.7.2).")
                            .font(.system(size: 11.5))
                            .foregroundColor(.white.opacity(0.68))
                    }
                    .padding(14)
                    .liquidGlass(cornerRadius: 18, tint: Color(hex: "#FDE047"), showShadow: false)
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showHistoryJourney) {
            ListeningJourneyAndHistorySheet()
        }
        .sheet(isPresented: $showMonthlyWrapped) {
            MonthlyWrappedSheet()
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(isPresented: $showPersonalization) {
            PersonalizationModalSheet()
                .adaptiveSheetDetents(allowMedium: false)
        }
        .sheet(isPresented: $showWallpaperStudio) {
            LiveWallpaperStudioSheet()
                .adaptiveSheetDetents(allowMedium: false)
        }
        .sheet(isPresented: $showBackupShareSheet) {
            if let url = backupFileURL {
                ActivityShareSheet(activityItems: [url])
            }
        }
        .fileImporter(isPresented: $showRestoreImporter, allowedContentTypes: [.json]) { res in
            if case .success(let url) = res {
                let ok = libraryStore.restoreBackupJSON(from: url)
                statusMessage = ok ? "Đã khôi phục dữ liệu Subaru thành công!" : "Tệp sao lưu không hợp lệ."
            }
        }
    }

    private func hubRow(icon: String, color: String, title: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(Color(hex: color))
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.08)))
                Text(title)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(13)
            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
        }
        .buttonStyle(.plain)
    }
}

struct ListeningJourneyAndHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    @State private var showMonthlyModal: Bool = false

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Hành trình nghe nhạc Subaru")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(.white.opacity(0.75))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(libraryStore.dailyStreak) ngày liên tiếp")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)

                        Button { showMonthlyModal = true } label: {
                            Text("Xem Tổng kết tháng (Wrapped)")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundColor(Color(hex: "#090D1A"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: 13).fill(themeStore.primaryColor))
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, isHighlighted: true, showShadow: false)

                    Text("Thời gian theo nghệ sĩ")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)

                    ForEach(libraryStore.artistListeningBreakdown.prefix(6), id: \.artist) { item in
                        HStack {
                            Text(item.artist).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                            Spacer()
                            Text(TimeFormat.mmss(item.seconds)).font(.system(size: 12.5, design: .monospaced)).foregroundColor(.white.opacity(0.65))
                        }
                        .padding(.vertical, 6)
                    }

                    Text("Nhật ký · 500 lượt gần nhất")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)

                    ForEach(libraryStore.history) { entry in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.trackTitle).font(.system(size: 14, weight: .bold)).foregroundColor(.white).lineLimit(1)
                                Text(entry.artist).font(.system(size: 11.5)).foregroundColor(.white.opacity(0.6))
                            }
                            Spacer()
                            Text(TimeFormat.shortTimestamp(entry.playedAt)).font(.system(size: 11, design: .monospaced)).foregroundColor(.white.opacity(0.55))
                        }
                        .padding(12)
                        .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                    }
                }
                .padding(18)
            }
        }
        .sheet(isPresented: $showMonthlyModal) {
            MonthlyWrappedSheet()
                .adaptiveSheetDetents(allowMedium: true)
        }
    }
}

private struct MonthlyWrappedSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    @State private var selectedMonth: String = ""

    var body: some View {
        let months = libraryStore.availableMonthKeys
        let currentKey = selectedMonth.isEmpty ? (months.first ?? "12/2026") : selectedMonth
        let stats = libraryStore.monthlySummary(yearMonth: currentKey)

        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Subaru Wrapped · Tháng \(currentKey)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    CrabkingSignatureBadge(compact: true, primaryColor: themeStore.primaryColor)
                }

                Text(String(format: "%.1f phút", stats.minutes))
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundColor(themeStore.primaryColor)

                Text("\(stats.playCount) lượt phát · Nghệ sĩ hàng đầu: \(stats.topArtist)")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.7))

                VStack(alignment: .leading, spacing: 3) {
                    Text("GIAI ĐIỆU TÂM ĐẮC NHẤT")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(themeStore.secondaryColor)
                    Text(stats.topTrack)
                        .font(.system(size: 16.5, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(13)
                .frame(maxWidth: .infinity, alignment: .leading)
                .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)

                Button { dismiss() } label: {
                    Text("Đóng")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)
                }
            }
            .padding(22)
        }
    }
}

struct PersonalizationModalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Cá nhân hóa Subaru")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(.white.opacity(0.8))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    // Brand Preview Card
                    HStack(spacing: 14) {
                        Image(systemName: themeStore.brandEmblem.symbol)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .frame(width: 50, height: 50)
                            .background(RoundedRectangle(cornerRadius: 15).fill(themeStore.accentGradient))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Subaru")
                                .font(.system(size: 20, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            Text("\(themeStore.activeTheme.name) · Crafted by Crabking")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(hex: "#FDE047"))
                        }
                        Spacer()
                        EqualizerMiniBars(isPlaying: true, color: themeStore.primaryColor, barCount: 5, height: 20)
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, isHighlighted: true)

                    Text("Bảng màu lăng kính")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 9) {
                        ForEach(ColorThemePreset.presets) { preset in
                            let sel = (themeStore.selectedThemeID == preset.id)
                            Button {
                                Haptics.light()
                                themeStore.selectedThemeID = preset.id
                            } label: {
                                VStack(spacing: 6) {
                                    RoundedRectangle(cornerRadius: 9)
                                        .fill(LinearGradient(colors: [Color(hex: preset.primaryHex), Color(hex: preset.secondaryHex)], startPoint: .leading, endPoint: .trailing))
                                        .frame(height: 26)
                                    Text(preset.name)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                }
                                .padding(9)
                                .liquidGlass(cornerRadius: 14, tint: Color(hex: preset.primaryHex), isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("Chế độ trong suốt Liquid Glass")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)

                    VStack(spacing: 8) {
                        ForEach(GlassIntensityStyle.allCases) { gStyle in
                            let sel = (themeStore.glassIntensity == gStyle)
                            Button {
                                Haptics.light()
                                themeStore.glassIntensity = gStyle
                            } label: {
                                HStack {
                                    Text(gStyle.title)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Image(systemName: sel ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(sel ? themeStore.primaryColor : .white.opacity(0.35))
                                }
                                .padding(12)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("Hiệu ứng biểu tượng Subaru × Crabking")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)

                    HStack(spacing: 7) {
                        ForEach(BrandEmblemChoice.allCases) { item in
                            let sel = (themeStore.brandEmblem == item)
                            Button {
                                Haptics.light()
                                themeStore.brandEmblem = item
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: item.symbol).font(.system(size: 16, weight: .bold))
                                    Text(item.title).font(.system(size: 10, weight: .semibold)).lineLimit(1)
                                }
                                .foregroundColor(sel ? themeStore.primaryColor : .white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .liquidGlass(cornerRadius: 13, tint: themeStore.primaryColor, isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("Hiệu ứng pháo sáng khi thả tim")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)

                    HStack(spacing: 7) {
                        ForEach(HeartBurstStyle.allCases) { hStyle in
                            let sel = (themeStore.heartBurstStyle == hStyle)
                            Button {
                                Haptics.light()
                                themeStore.heartBurstStyle = hStyle
                            } label: {
                                Text(hStyle.title)
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(sel ? themeStore.primaryColor : .white.opacity(0.8))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .liquidGlass(cornerRadius: 13, tint: themeStore.primaryColor, isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        Haptics.success()
                        dismiss()
                    } label: {
                        Text("Hoàn tất tùy chỉnh")
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 16).fill(themeStore.accentGradient))
                    }
                }
                .padding(20)
            }
        }
    }
}
