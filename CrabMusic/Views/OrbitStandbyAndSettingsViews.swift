import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

// MARK: - Tab 4: Interactive 3D Cosmic Orbit Solar System ("Quỹ đạo · Tài khoản" - Upgraded from 02:19–02:39)
struct CosmicOrbitAccountTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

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
            case .journey: return "clock.arrow.circlepath"
            case .taste: return "music.note"
            case .achievements: return "trophy.fill"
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
                    .transition(.asymmetric(insertion: .scale(scale: 0.7).combined(with: .opacity), removal: .opacity))
            } else {
                orbitSolarSystemOverview
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.48, dampingFraction: 0.82), value: zoomedPlanet)
        .sheet(isPresented: $showProfileEditSheet) {
            EditUserProfileSheet()
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showHistoryJourneySheet) {
            ListeningJourneyAndHistorySheet()
                .presentationDetents([.large])
        }
    }

    // MARK: - 3D Elliptical Orbit Solar System View
    private var orbitSolarSystemOverview: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 16) {
                Text("Kéo ngang để xoay quỹ đạo vũ trụ 3D · Chạm hành tinh để khám phá")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.62))
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)

                // 3D Orbit Stage
                TimelineView(.animation(minimumInterval: 1.0 / 36.0)) { timeline in
                    let autoAngle = timeline.date.timeIntervalSinceReferenceDate * 0.22
                    let baseAngle = autoAngle + userOrbitDragAngle

                    GeometryReader { geo in
                        let center = CGPoint(x: geo.size.width * 0.5, y: geo.size.height * 0.48)
                        let radiusX = min(geo.size.width * 0.39, 165.0)
                        let radiusY: CGFloat = 62.0

                        ZStack {
                            // Elliptical Orbit Rings
                            Ellipse()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.30), themeStore.primaryColor.opacity(0.45), Color.white.opacity(0.12)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 1.2
                                )
                                .frame(width: radiusX * 2.05, height: radiusY * 2.05)
                                .position(center)

                            Ellipse()
                                .strokeBorder(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 0.9, dash: [5, 6]))
                                .frame(width: radiusX * 2.35, height: radiusY * 2.35)
                                .position(center)

                            // Central User Avatar Core Planet (zIndex = 0)
                            centralAvatarPlanet
                                .position(center)
                                .zIndex(0)

                            // 5 Orbiting 3D Ringed Planets with Depth zIndex & Perspective Scaling
                            ForEach(Array(OrbitPlanet.allCases.enumerated()), id: \.element.id) { idx, planet in
                                let theta = baseAngle + (Double(idx) / Double(OrbitPlanet.allCases.count)) * (.pi * 2.0)
                                let depth = sin(theta) // -1 (far behind) ... +1 (front)
                                let px = center.x + CGFloat(cos(theta)) * radiusX
                                let py = center.y + CGFloat(depth) * radiusY
                                let scale = 0.74 + CGFloat(depth + 1.0) * 0.22

                                Button {
                                    Haptics.medium()
                                    zoomedPlanet = planet
                                } label: {
                                    RingedPlanetView(planet: planet, size: 58)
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
                                    userOrbitDragAngle += Double(delta) * 0.014
                                }
                                .onEnded { _ in
                                    lastDragValue = 0
                                }
                        )
                    }
                }
                .frame(height: 330)

                // User Name, Listening Stats & Edit Button
                VStack(spacing: 8) {
                    Button {
                        Haptics.light()
                        showProfileEditSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Text(libraryStore.userDisplayName)
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(themeStore.primaryColor)
                        }
                    }
                    .buttonStyle(.plain)

                    Text(libraryStore.userBioTagline)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.68))

                    HStack(spacing: 14) {
                        statPill(value: String(format: "%.0f phút", max(1, libraryStore.totalListenedMinutes)), label: "Đã nghe")
                        statPill(value: "\(libraryStore.dailyStreak) ngày", label: "Liên tiếp")
                        statPill(value: "\(libraryStore.allTracks.count) bài", label: "Thư viện")
                    }
                    .padding(.top, 4)
                }

                // Proud Crabking Signature Badge
                HStack(spacing: 8) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: "#FDE047"))
                    Text("Ứng dụng được tạo bởi")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                    Text(AppConstants.authorName)
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#FDE047"), themeStore.primaryColor, themeStore.secondaryColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .liquidGlass(cornerRadius: 22, tint: themeStore.primaryColor, isHighlighted: true, showShadow: false)

                Spacer().frame(height: 110)
            }
            .padding(.horizontal, 18)
        }
    }

    private var centralAvatarPlanet: some View {
        Button {
            Haptics.light()
            showProfileEditSheet = true
        } label: {
            ZStack {
                // Dual Saturn Planetary Rings around Avatar
                Ellipse()
                    .strokeBorder(
                        LinearGradient(
                            colors: [themeStore.primaryColor.opacity(0.75), Color.white.opacity(0.55), themeStore.secondaryColor.opacity(0.75)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 2.2
                    )
                    .frame(width: 172, height: 48)
                    .rotationEffect(.degrees(-12))

                Circle()
                    .fill(themeStore.glowColor.opacity(0.32))
                    .frame(width: 120, height: 120)
                    .blur(radius: 14)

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
                .frame(width: 102, height: 102)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white, themeStore.primaryColor, themeStore.secondaryColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2.5
                        )
                )
                .shadow(color: themeStore.glowColor.opacity(0.65), radius: 16)
            }
        }
        .buttonStyle(.plain)
    }

    private func statPill(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.60))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
    }

    // MARK: - Zoomed Planet Detail World (Matching & Upgrading 02:22–02:36)
    private func planetZoomDetailView(_ planet: OrbitPlanet) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 18) {
                HStack {
                    Button {
                        Haptics.light()
                        zoomedPlanet = nil
                    } label: {
                        Label("Quỹ đạo", systemImage: "chevron.left")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)
                    }
                    Spacer()
                }

                // Giant Glowing Ringed Planet
                RingedPlanetView(planet: planet, size: 152, showLabel: false)
                    .padding(.top, 8)

                Text(planet.rawValue)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)

                switch planet {
                case .favorites:
                    Text(libraryStore.favoriteTracks.isEmpty
                         ? "Thả tim bài hát để lưu vào hành tinh Yêu Thích."
                         : "\(libraryStore.favoriteTracks.count) giai điệu bạn yêu thích nhất")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))

                    ForEach(libraryStore.favoriteTracks) { track in
                        miniPlanetTrackButton(track, pool: libraryStore.favoriteTracks)
                    }

                case .mood:
                    Text("Khám phá và phát nhạc theo nhóm cảm xúc")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(TrackMood.allCases) { mood in
                            let matching = libraryStore.allTracks.filter { $0.mood == mood }
                            Button {
                                guard let first = matching.first else { return }
                                Haptics.medium()
                                audioEngine.playTrack(first, in: matching)
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: mood.icon)
                                        .font(.system(size: 22))
                                        .foregroundStyle(Color(hex: mood.primaryHex))
                                    Text(mood.title)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text("\(matching.count) bài hát")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .liquidGlass(cornerRadius: 18, tint: Color(hex: mood.primaryHex), showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                case .journey:
                    Text(String(format: "%.1f phút nghe · %d ngày liên tiếp", libraryStore.totalListenedMinutes, libraryStore.dailyStreak))
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.78))

                    Button {
                        showHistoryJourneySheet = true
                    } label: {
                        Text("Xem thống kê chi tiết")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 11)
                            .background(Capsule().fill(themeStore.primaryColor))
                    }

                case .taste:
                    let artists = libraryStore.artistListeningBreakdown
                    Text("\(artists.count) nghệ sĩ góp mặt trong vũ trụ âm nhạc của bạn")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))

                    VStack(spacing: 10) {
                        ForEach(artists.prefix(8), id: \.artist) { item in
                            HStack {
                                Image(systemName: "music.mic")
                                    .foregroundStyle(themeStore.primaryColor)
                                Text(item.artist)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(TimeFormat.mmss(item.seconds))
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundStyle(themeStore.primaryColor)
                            }
                            .padding(14)
                            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                        }
                    }

                case .achievements:
                    Text("Các cột mốc huy hiệu hành trình âm nhạc")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))

                    VStack(spacing: 10) {
                        ForEach(libraryStore.achievements) { badge in
                            HStack(spacing: 12) {
                                Image(systemName: badge.isUnlocked ? badge.icon : "lock.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(badge.isUnlocked ? Color(hex: "#FDE047") : .white.opacity(0.4))
                                    .frame(width: 42, height: 42)
                                    .background(Circle().fill(Color.white.opacity(0.08)))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(badge.title)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text(badge.subtitle)
                                        .font(.system(size: 12))
                                        .foregroundStyle(.white.opacity(0.62))
                                }
                                Spacer()
                                Text(badge.progressText)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(badge.isUnlocked ? Color(hex: "#4ADE80") : themeStore.primaryColor)
                            }
                            .padding(13)
                            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, isHighlighted: badge.isUnlocked, showShadow: false)
                        }
                    }
                }

                Spacer().frame(height: 110)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
    }

    private func miniPlanetTrackButton(_ track: Track, pool: [Track]) -> some View {
        Button {
            Haptics.light()
            audioEngine.playTrack(track, in: pool)
        } label: {
            HStack(spacing: 12) {
                TrackArtworkView(track: track, size: 46, cornerRadius: 12)
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.65))
                }
                Spacer()
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(themeStore.primaryColor)
            }
            .padding(11)
            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 3D Ringed Planet Component
private struct RingedPlanetView: View {
    let planet: CosmicOrbitAccountTabView.OrbitPlanet
    var size: CGFloat = 58
    var showLabel: Bool = true

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Atmospheric outer glow
                Circle()
                    .fill(planet.colors[0].opacity(0.32))
                    .frame(width: size * 1.32, height: size * 1.32)
                    .blur(radius: size * 0.16)

                // Planet sphere with textured bands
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
                    .overlay(
                        Circle().strokeBorder(Color.white.opacity(0.42), lineWidth: 1)
                    )

                // Saturn Crystalline Ring
                Ellipse()
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.75), planet.colors[0].opacity(0.85), Color.white.opacity(0.25)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: max(1.6, size * 0.04)
                    )
                    .frame(width: size * 1.56, height: size * 0.42)
                    .rotationEffect(.degrees(-14))

                // Badge Icon
                Image(systemName: planet.icon)
                    .font(.system(size: max(10, size * 0.22), weight: .bold))
                    .foregroundStyle(.white)
                    .padding(size * 0.10)
                    .background(Circle().fill(Color.black.opacity(0.55)))
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.5), lineWidth: 0.8))
                    .offset(x: size * 0.36, y: size * 0.34)
            }

            if showLabel {
                Text(planet.rawValue)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black, radius: 4)
            }
        }
    }
}

// MARK: - Edit User Profile & Custom Photo Avatar Sheet
private struct EditUserProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    @State private var name: String = ""
    @State private var bio: String = ""
    @State private var avatarPickerItem: PhotosPickerItem? = nil

    var body: some View {
        ZStack {
            Color(hex: "#0F0A1F").ignoresSafeArea()
            VStack(spacing: 16) {
                HStack {
                    Text("Hồ sơ Vũ trụ của bạn")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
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
                    .foregroundStyle(themeStore.primaryColor)
                }

                PhotosPicker(selection: $avatarPickerItem, matching: .images) {
                    VStack(spacing: 8) {
                        if let img = libraryStore.loadUserAvatarUIImage() {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 86, height: 86)
                                .clipShape(Circle())
                        } else {
                            Image("bg_anime_lofi")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 86, height: 86)
                                .clipShape(Circle())
                        }
                        Text("Đổi ảnh đại diện hành tinh trung tâm")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(themeStore.primaryColor)
                    }
                }

                TextField("Tên hiển thị", text: $name)
                    .foregroundStyle(.white)
                    .padding(13)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))

                TextField("Châm ngôn âm nhạc", text: $bio)
                    .foregroundStyle(.white)
                    .padding(13)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))

                Spacer()
            }
            .padding(22)
            .onAppear {
                name = libraryStore.userDisplayName
                bio = libraryStore.userBioTagline
            }
            .onChange(of: avatarPickerItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        libraryStore.saveUserAvatarImage(img)
                    }
                }
            }
        }
    }
}

// MARK: - Full-Screen StandBy / Nightstand Ambient Clock (Upgraded from 01:38)
struct StandbyClockFullView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    @State private var currentDate: Date = Date()
    @State private var keepScreenAwake: Bool = true
    @State private var nightDimLevel: Double = 0.15
    @State private var showEditCityAlert: Bool = false
    @State private var cityDraft: String = ""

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

                // Extra Nightstand OLED Dimming Layer
                Color.black.opacity(nightDimLevel).ignoresSafeArea()

                if isLandscape {
                    HStack(spacing: 32) {
                        vinylWith60SecondTicks(size: min(geo.size.height * 0.72, 290))
                        clockAndControlsColumn(largeClockSize: 82)
                    }
                    .padding(.horizontal, 36)
                } else {
                    VStack(spacing: 24) {
                        Spacer().frame(height: 36)
                        vinylWith60SecondTicks(size: min(geo.size.width * 0.66, 260))
                        clockAndControlsColumn(largeClockSize: 72)
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                }

                // Top Bar Controls (Moon Dimmer, Wake Lock, Close)
                VStack {
                    HStack {
                        Button {
                            Haptics.soft()
                            nightDimLevel = nightDimLevel < 0.4 ? 0.55 : 0.12
                        } label: {
                            Image(systemName: "moon.fill")
                                .font(.system(size: 20))
                                .foregroundStyle(Color(hex: "#FEF08A"))
                                .frame(width: 46, height: 46)
                                .background(Circle().fill(Color.white.opacity(0.10)))
                        }

                        Button {
                            keepScreenAwake.toggle()
                            UIApplication.shared.isIdleTimerDisabled = keepScreenAwake
                        } label: {
                            Label(keepScreenAwake ? "Thức màn hình" : "Tự tắt màn", systemImage: keepScreenAwake ? "sun.max.fill" : "moon.zzz")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(keepScreenAwake ? themeStore.primaryColor : .white.opacity(0.65))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                        }

                        Spacer()

                        LiquidGlassCircleButton(icon: "xmark", size: 42, tint: themeStore.primaryColor) {
                            UIApplication.shared.isIdleTimerDisabled = false
                            dismiss()
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                    Spacer()
                }
            }
        }
        .onReceive(clockTimer) { now in
            currentDate = now
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .alert("Địa điểm / Trạng thái đêm", isPresented: $showEditCityAlert) {
            TextField("Ví dụ: Hà Nội · Đêm mưa chill", text: $cityDraft)
            Button("Hủy", role: .cancel) {}
            Button("Lưu") {
                if !cityDraft.isEmpty { themeStore.standbyCityName = cityDraft }
            }
        }
    }

    private func vinylWith60SecondTicks(size: CGFloat) -> some View {
        ZStack {
            // 60 Radial Second Ticks around the Giant Vinyl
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
                        with: .color(lit ? themeStore.primaryColor.opacity(0.9) : Color.white.opacity(0.22)),
                        style: StrokeStyle(lineWidth: isMajor ? 2.4 : 1.4, lineCap: .round)
                    )
                }
            }
            .frame(width: size * 1.28, height: size * 1.28)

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
        VStack(spacing: 12) {
            Text(TimeFormat.vietnameseDateString(currentDate))
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))

            Button {
                cityDraft = themeStore.standbyCityName
                showEditCityAlert = true
            } label: {
                Label(themeStore.standbyCityName, systemImage: "moon.stars.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
            }

            Text(timeString)
                .font(.system(size: largeClockSize, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, themeStore.primaryColor.opacity(0.92)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: themeStore.glowColor.opacity(0.45), radius: 16)

            // Floating Mini Glass Controller Card
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(activeTrack?.title ?? "CrabMusic")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(activeTrack?.artist ?? AppConstants.authorName)
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.68))
                            .lineLimit(1)
                    }
                    Spacer()
                    EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor)
                }

                // Thin Progress Bar
                GeometryReader { barGeo in
                    let pct = audioEngine.duration > 0 ? min(1, max(0, audioEngine.currentTime / audioEngine.duration)) : 0
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.15)).frame(height: 4)
                        Capsule().fill(themeStore.primaryColor)
                            .frame(width: barGeo.size.width * CGFloat(pct), height: 4)
                    }
                }
                .frame(height: 4)

                HStack(spacing: 28) {
                    Button { audioEngine.playPrevious() } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Button { audioEngine.togglePlayPause() } label: {
                        Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 20, weight: .black))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .frame(width: 48, height: 48)
                            .background(Circle().fill(themeStore.primaryColor))
                    }
                    Button { audioEngine.playNext(userInitiated: true) } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: 320)
            .liquidGlass(cornerRadius: 24, tint: themeStore.primaryColor, isHighlighted: true)
        }
    }
}

// MARK: - Live Wallpaper & Liquid Glass Studio Sheet (13 Live Worlds + Custom Video/Photo)
struct LiveWallpaperStudioSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var libraryStore: LibraryStore

    @State private var selectedCategory: String = "Tất cả"
    @State private var customImageItem: PhotosPickerItem? = nil
    @State private var customVideoItem: PhotosPickerItem? = nil

    private let categories = ["Tất cả", "Anime Girl", "Lofi Chill", "Mơ mộng", "Kịch tính", "Cá nhân"]

    private var filteredScenes: [LiveBackgroundScene] {
        if selectedCategory == "Tất cả" { return LiveBackgroundScene.builtInScenes }
        return LiveBackgroundScene.builtInScenes.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ZStack {
            Color(hex: "#0D091D").ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Kho Nền Động & Liquid Glass")
                                .font(.system(size: 21, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Anime Girl · Lofi Chill · Mơ Mộng · Kịch Tính · Video 60fps")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    // Category Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories, id: \.self) { cat in
                                let active = (selectedCategory == cat)
                                Button {
                                    Haptics.soft()
                                    selectedCategory = cat
                                } label: {
                                    Text(cat)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(active ? Color(hex: "#0F0A1F") : .white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.09)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Custom Video / Photo Import Row
                    HStack(spacing: 10) {
                        PhotosPicker(selection: $customVideoItem, matching: .videos) {
                            Label("Chọn Video nền động", systemImage: "film.fill")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                        }
                        PhotosPicker(selection: $customImageItem, matching: .images) {
                            Label("Chọn Ảnh nền riêng", systemImage: "photo.fill")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.secondaryColor, showShadow: false)
                        }
                    }

                    // Scene Cards Grid
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(filteredScenes) { scene in
                            scenePreviewCard(scene)
                        }
                    }

                    // Fine-Tuning Liquid Glass & Optical Controls
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Tinh chỉnh hiệu ứng quang học & hạt động")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Độ tối lớp phủ nền")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.white.opacity(0.8))
                                Spacer()
                                Text("\(Int(themeStore.backgroundDimOpacity * 100))%")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(themeStore.primaryColor)
                            }
                            Slider(value: $themeStore.backgroundDimOpacity, in: 0.10...0.75)
                                .tint(themeStore.primaryColor)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Độ mờ sương nền (Blur)")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.white.opacity(0.8))
                                Spacer()
                                Text("\(Int(themeStore.backgroundBlurRadius)) px")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(themeStore.primaryColor)
                            }
                            Slider(value: $themeStore.backgroundBlurRadius, in: 0...22)
                                .tint(themeStore.primaryColor)
                        }

                        Toggle("Nền động rung nhẹ theo nhịp Bass", isOn: $themeStore.beatReactiveBackground)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .tint(themeStore.primaryColor)

                        Toggle("Viền Liquid Glass phản quang khi nghiêng máy", isOn: $themeStore.gyroscopeGlassShimmer)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .tint(themeStore.primaryColor)

                        if themeStore.selectedSceneID == "custom_user_media" {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Hiệu ứng hạt phủ lên nền tùy chỉnh:")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.75))
                                Picker("Hạt phủ", selection: $themeStore.customOverlayParticles) {
                                    ForEach(ParticleOverlayStyle.allCases) { pStyle in
                                        Text(pStyle.title).tag(pStyle)
                                    }
                                }
                                .tint(themeStore.primaryColor)
                            }
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)
                }
                .padding(20)
            }
        }
        .onChange(of: customImageItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let saved = libraryStore.saveCustomWallpaperData(data, isVideo: false, fileExtension: "jpg") {
                    themeStore.customBackgroundFileName = saved
                    themeStore.customBackgroundIsVideo = false
                    themeStore.selectedSceneID = "custom_user_media"
                    Haptics.success()
                }
            }
        }
        .onChange(of: customVideoItem) { newItem in
            guard let newItem else { return }
            Task {
                if let movie = try? await newItem.loadTransferable(type: PickedMovieFile.self),
                   let data = try? Data(contentsOf: movie.url) {
                    let ext = movie.url.pathExtension.isEmpty ? "mp4" : movie.url.pathExtension
                    if let saved = libraryStore.saveCustomWallpaperData(data, isVideo: true, fileExtension: ext) {
                        themeStore.customBackgroundFileName = saved
                        themeStore.customBackgroundIsVideo = true
                        themeStore.selectedSceneID = "custom_user_media"
                        Haptics.success()
                    }
                    try? FileManager.default.removeItem(at: movie.url)
                }
            }
        }
    }

    private func scenePreviewCard(_ scene: LiveBackgroundScene) -> some View {
        let isSelected = (themeStore.selectedSceneID == scene.id)
        return Button {
            Haptics.medium()
            themeStore.selectedSceneID = scene.id
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .topTrailing) {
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
                                Image(systemName: scene.isCustomMedia ? "photo.on.rectangle.angled" : "sparkles")
                                    .font(.system(size: 28))
                                    .foregroundStyle(.white.opacity(0.85))
                            )
                        }
                    }
                    .frame(height: 138)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(themeStore.primaryColor)
                            .background(Circle().fill(Color.black.opacity(0.6)))
                            .padding(8)
                    }
                }

                Text(scene.title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(scene.subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.60))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(10)
            .liquidGlass(
                cornerRadius: 20,
                tint: themeStore.primaryColor,
                isHighlighted: isSelected,
                showShadow: false
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Library & Personalization Hub ("Thư viện của bạn" - Upgraded from 01:40–02:15)
struct LibraryHubModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    @State private var showHistoryJourney: Bool = false
    @State private var showMonthlyWrapped: Bool = false
    @State private var showPersonalization: Bool = false
    @State private var showWallpaperStudio: Bool = false
    @State private var showRestoreImporter: Bool = false
    @State private var backupShareURL: URL? = nil
    @State private var statusAlertMessage: String? = nil

    var body: some View {
        ZStack {
            Color(hex: "#0E091E").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Thư viện của bạn")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("\(libraryStore.allTracks.count) bài hát · \(libraryStore.playlists.count) playlist · \(libraryStore.favoriteTracks.count) yêu thích")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.62))
                        }
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    VStack(spacing: 10) {
                        hubRow(icon: "trophy.fill", color: "#FDE047", title: "Lịch sử và thành tích") {
                            showHistoryJourney = true
                        }
                        hubRow(icon: "calendar.badge.clock", color: "#818CF8", title: "Tổng kết tháng (CrabMusic Wrapped)") {
                            showMonthlyWrapped = true
                        }
                        hubRow(icon: "paintpalette.fill", color: "#F472B6", title: "Cá nhân hóa bảng màu & Liquid Glass") {
                            showPersonalization = true
                        }
                        hubRow(icon: "sparkles.tv.fill", color: "#2DD4BF", title: "Kho nền động Anime, Lofi, Mơ mộng") {
                            showWallpaperStudio = true
                        }
                    }

                    Text("SAO LƯU VÀ KHÔI PHỤC")
                        .font(.system(size: 11, weight: .heavy))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(.top, 4)

                    VStack(spacing: 10) {
                        if let exportURL = libraryStore.exportBackupJSON() {
                            ShareLink(item: exportURL) {
                                HStack(spacing: 12) {
                                    Image(systemName: "square.and.arrow.up.fill")
                                        .foregroundStyle(Color(hex: "#4ADE80"))
                                        .frame(width: 32, height: 32)
                                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.08)))
                                    Text("Xuất bản sao lưu ra tệp (.JSON)")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.white.opacity(0.4))
                                }
                                .padding(14)
                                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                            }
                        }

                        hubRow(icon: "arrow.counterclockwise.circle.fill", color: "#38BDF8", title: "Khôi phục dữ liệu từ tệp") {
                            showRestoreImporter = true
                        }
                    }

                    if let msg = statusAlertMessage {
                        Text(msg)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color(hex: "#4ADE80"))
                    }

                    Text("Khôi phục vẫn giữ nguyên các bài hát và playlist hiện có. Chế tác tỉ mỉ bởi \(AppConstants.authorName) · Phiên bản \(AppConstants.appVersion).")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.50))
                }
                .padding(22)
            }
        }
        .sheet(isPresented: $showHistoryJourney) {
            ListeningJourneyAndHistorySheet()
        }
        .sheet(isPresented: $showMonthlyWrapped) {
            MonthlyWrappedSheet()
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showPersonalization) {
            PersonalizationModalSheet()
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showWallpaperStudio) {
            LiveWallpaperStudioSheet()
                .presentationDetents([.large])
        }
        .fileImporter(isPresented: $showRestoreImporter, allowedContentTypes: [.json]) { res in
            if case .success(let url) = res {
                let ok = libraryStore.restoreBackupJSON(from: url)
                statusAlertMessage = ok ? "Đã khôi phục bản sao lưu thành công!" : "Tệp sao lưu không hợp lệ."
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
                    .foregroundStyle(Color(hex: color))
                    .frame(width: 32, height: 32)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.08)))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.4))
            }
            .padding(14)
            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Listening Journey & 500-Entry History Sheet (Matching 01:42)
struct ListeningJourneyAndHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    @State private var showMonthlyModal: Bool = false

    var body: some View {
        ZStack {
            Color(hex: "#0D091D").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text("Hành trình nghe nhạc")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.white.opacity(0.75))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    // Streak Hero Card
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(libraryStore.dailyStreak) ngày liên tiếp")
                            .font(.system(size: 32, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(libraryStore.achievements) { item in
                                    HStack(spacing: 4) {
                                        Image(systemName: item.isUnlocked ? item.icon : "lock.fill")
                                            .font(.system(size: 11))
                                            .foregroundStyle(item.isUnlocked ? Color(hex: "#FDE047") : Color(hex: "#FB923C"))
                                        Text(item.title)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(.white.opacity(item.isUnlocked ? 0.95 : 0.65))
                                    }
                                }
                            }
                        }

                        Button {
                            showMonthlyModal = true
                        } label: {
                            Text("Tổng kết tháng")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.10)))
                        }
                    }
                    .padding(18)
                    .liquidGlass(cornerRadius: 22, tint: themeStore.primaryColor, isHighlighted: true, showShadow: false)

                    // Time by Artist
                    Text("Thời gian theo nghệ sĩ")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)

                    VStack(spacing: 0) {
                        ForEach(libraryStore.artistListeningBreakdown.prefix(6), id: \.artist) { item in
                            HStack {
                                Text(item.artist)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text(TimeFormat.mmss(item.seconds))
                                    .font(.system(size: 13, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.65))
                            }
                            .padding(.vertical, 11)
                            Divider().overlay(Color.white.opacity(0.08))
                        }
                    }

                    // 500 Most Recent Plays
                    Text("Lịch sử · 500 lượt gần nhất")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)

                    if libraryStore.history.isEmpty {
                        Text("Hãy thưởng thức một bài hát để bắt đầu ghi lại nhật ký hành trình.")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.6))
                    } else {
                        VStack(spacing: 9) {
                            ForEach(libraryStore.history) { entry in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(entry.trackTitle)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(entry.artist)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.6))
                                    }
                                    Spacer()
                                    Text(TimeFormat.shortTimestamp(entry.playedAt))
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.55))
                                }
                                .padding(13)
                                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
        .sheet(isPresented: $showMonthlyModal) {
            MonthlyWrappedSheet()
                .presentationDetents([.medium])
        }
    }
}

// MARK: - Monthly Wrapped Modal ("Tổng kết tháng" - Matching 01:48)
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
            Color(hex: "#0F0A1F").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                Text("Tổng kết tháng")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)

                Menu {
                    ForEach(months, id: \.self) { m in
                        Button(m) { selectedMonth = m }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(currentKey)
                            .font(.system(size: 14, weight: .bold))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .liquidGlass(cornerRadius: 12, tint: themeStore.primaryColor, showShadow: false)
                }

                Text(String(format: "%.1f phút", stats.minutes))
                    .font(.system(size: 38, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, themeStore.primaryColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Số lượt thưởng thức: \(stats.playCount) lượt · Nghệ sĩ nổi bật: \(stats.topArtist)")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.68))

                VStack(alignment: .leading, spacing: 3) {
                    Text("BÀI HÁT NGHE NHIỀU NHẤT")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(themeStore.primaryColor)
                    Text(stats.topTrack)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)

                Button {
                    dismiss()
                } label: {
                    Text("Đóng")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                }
            }
            .padding(24)
        }
    }
}

// MARK: - Personalization Modal ("Cá nhân hóa" - Upgraded from 01:55)
struct PersonalizationModalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#0D091D").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text("Cá nhân hóa")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    // Live Brand Preview Card
                    HStack(spacing: 14) {
                        Image(systemName: themeStore.brandEmblem.symbol)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .frame(width: 52, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(themeStore.accentGradient)
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text(AppConstants.appName)
                                .font(.system(size: 20, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                            Text("\(themeStore.activeTheme.name) · by \(AppConstants.authorName)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.75))
                        }
                        Spacer()
                        EqualizerMiniBars(isPlaying: true, color: .white, barCount: 5, height: 22)
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [themeStore.primaryColor.opacity(0.35), themeStore.secondaryColor.opacity(0.28)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .liquidGlass(cornerRadius: 22, tint: themeStore.primaryColor, isHighlighted: true)

                    // 1. Color Palettes
                    Text("Bảng màu chủ đạo")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(ColorThemePreset.presets) { preset in
                            let sel = (themeStore.selectedThemeID == preset.id)
                            Button {
                                Haptics.light()
                                themeStore.selectedThemeID = preset.id
                            } label: {
                                VStack(spacing: 7) {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(hex: preset.primaryHex), Color(hex: preset.secondaryHex)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(height: 28)
                                    Text(preset.name)
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                                .padding(10)
                                .liquidGlass(cornerRadius: 16, tint: Color(hex: preset.primaryHex), isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // 2. Liquid Glass Optical Refraction Intensity
                    Text("Chất liệu kính Liquid Glass")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)

                    HStack(spacing: 8) {
                        ForEach(GlassIntensityStyle.allCases) { gStyle in
                            let sel = (themeStore.glassIntensity == gStyle)
                            Button {
                                Haptics.light()
                                themeStore.glassIntensity = gStyle
                            } label: {
                                Text(gStyle.title)
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(sel ? Color(hex: "#0F0A1F") : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(sel ? themeStore.primaryColor : Color.white.opacity(0.08))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // 3. Brand Emblem Choice
                    Text("Biểu tượng thương hiệu")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)

                    HStack(spacing: 8) {
                        ForEach(BrandEmblemChoice.allCases) { item in
                            let sel = (themeStore.brandEmblem == item)
                            Button {
                                Haptics.light()
                                themeStore.brandEmblem = item
                            } label: {
                                VStack(spacing: 5) {
                                    Image(systemName: item.symbol)
                                        .font(.system(size: 17, weight: .bold))
                                    Text(item.title)
                                        .font(.system(size: 11, weight: .semibold))
                                }
                                .foregroundStyle(sel ? themeStore.primaryColor : .white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // 4. Heart Particle Burst Effect
                    Text("Hiệu ứng hạt khi thả tim")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)

                    HStack(spacing: 8) {
                        ForEach(HeartBurstStyle.allCases) { hStyle in
                            let sel = (themeStore.heartBurstStyle == hStyle)
                            Button {
                                Haptics.light()
                                themeStore.heartBurstStyle = hStyle
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: hStyle.icon)
                                        .font(.system(size: 11))
                                    Text(hStyle.title)
                                        .font(.system(size: 12, weight: .bold))
                                }
                                .foregroundStyle(sel ? themeStore.primaryColor : .white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, isHighlighted: sel, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        Haptics.success()
                        dismiss()
                    } label: {
                        Text("Lưu tùy chỉnh")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(themeStore.accentGradient)
                            )
                    }
                    .padding(.top, 4)
                }
                .padding(22)
            }
        }
    }
}
