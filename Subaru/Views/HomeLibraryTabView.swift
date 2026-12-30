import SwiftUI

// MARK: - Distinct Subaru Asymmetric Bento & 3D Cover-Flow Discovery View (Completely Different from Sample Video!)
struct HomeLibraryTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    let onSwitchToImportTab: () -> Void
    let onOpenFullPlayer: () -> Void
    let onOpenWallpaperStudio: () -> Void

    @State private var searchText: String = ""
    @State private var selectedMoodFilter: TrackMood? = nil
    @State private var sortOption: SortOption = .newest
    @State private var activeSmartCollection: SmartCollectionKind? = nil
    @State private var selectedTrackForOptions: Track? = nil
    @State private var selectedTrackForPlaylist: Track? = nil
    @State private var selectedTrackForEdit: Track? = nil

    enum SortOption: String, CaseIterable, Identifiable {
        case newest = "Mới nhất"
        case titleAZ = "Tên A → Z"
        case mostPlayed = "Nghe nhiều"
        var id: String { rawValue }
    }

    enum SmartCollectionKind: String, Identifiable {
        case favorites = "Yêu thích"
        case recent = "Nghe gần đây"
        case mostPlayed = "Top nghe nhiều"
        var id: String { rawValue }
    }

    private var filteredAllTracks: [Track] {
        let base = filterTracks(libraryStore.allTracks)
        switch sortOption {
        case .newest:
            return base
        case .titleAZ:
            return base.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .mostPlayed:
            return base.sorted { $0.playCount > $1.playCount }
        }
    }

    private func filterTracks(_ list: [Track]) -> [Track] {
        list.filter { track in
            let matchesMood = (selectedMoodFilter == nil) || (track.mood == selectedMoodFilter)
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if q.isEmpty { return matchesMood }
            return matchesMood && (
                track.title.lowercased().contains(q)
                || track.artist.lowercased().contains(q)
                || track.album.lowercased().contains(q)
                || track.lyricsLRC.lowercased().contains(q)
            )
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                // 1. Asymmetric Holographic Bento Stage (Signature Subaru Layout!)
                asymmetricSubaruBentoDeck

                // 2. Floating Glass Search & Quick Import Capsule
                HStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(themeStore.primaryColor)
                        TextField("Tìm trong Subaru (tên bài, ca sĩ, lời...)", text: $searchText)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.white.opacity(0.55))
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .liquidGlass(
                        cornerRadius: 18,
                        tint: themeStore.primaryColor,
                        intensity: themeStore.glassIntensity,
                        showShadow: false,
                        shimmerAngle: motionManager.shimmerAngle
                    )

                    Button {
                        Haptics.medium()
                        onSwitchToImportTab()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .black))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .frame(width: 42, height: 42)
                            .background(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .fill(themeStore.accentGradient)
                            )
                    }
                    .buttonStyle(.plain)
                }

                // 3. 3D Cover-Flow Carousel ("Tuyển Tập Độc Quyền Crabking")
                coverFlow3DShowcase

                // 4. Smart Quick Filter Ribbon (Favorites / Recent / Top / Shuffle)
                smartQuickPillsRow

                // 5. Mood Aura Filter Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        moodChip(mood: nil, label: "Tất cả", icon: "sparkles")
                        ForEach(TrackMood.allCases) { mood in
                            moodChip(mood: mood, label: mood.title, icon: mood.icon)
                        }
                    }
                }

                // 6. Neon Matrix Track List
                neonMatrixTrackSection

                // 7. Full Crabking Author Monument Card
                crabkingMonumentCard

                Spacer().frame(height: DeviceMetrics.contentBottomClearance)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .sheet(item: $activeSmartCollection) { kind in
            SmartCollectionSheetView(kind: kind)
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(item: $selectedTrackForOptions) { track in
            TrackOptionsModalView(
                track: track,
                onAddToPlaylist: {
                    let target = track
                    selectedTrackForOptions = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        selectedTrackForPlaylist = target
                    }
                },
                onEditTrack: {
                    let target = track
                    selectedTrackForOptions = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        selectedTrackForEdit = target
                    }
                }
            )
            .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(item: $selectedTrackForPlaylist) { track in
            AddTrackToPlaylistSheet(track: track)
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(item: $selectedTrackForEdit) { track in
            EditTrackAndLyricsSheet(track: track)
                .adaptiveSheetDetents(allowMedium: false)
        }
    }

    // MARK: - 1. Signature Asymmetric Split Bento Deck
    private var asymmetricSubaruBentoDeck: some View {
        let current = audioEngine.currentTrack ?? libraryStore.allTracks.first

        return HStack(spacing: 12) {
            // Left Tall Holographic Prism Deck Card
            Button {
                Haptics.light()
                if audioEngine.currentTrack == nil, let first = current {
                    audioEngine.playTrack(first, in: libraryStore.allTracks)
                }
                onOpenFullPlayer()
            } label: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("PRISM DECK")
                            .font(.system(size: 9.5, weight: .black, design: .rounded))
                            .tracking(1.1)
                            .foregroundColor(themeStore.primaryColor)
                        Spacer()
                        EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.secondaryColor, barCount: 4, height: 12)
                    }

                    ZStack {
                        Circle()
                            .strokeBorder(themeStore.primaryColor.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                            .frame(width: 96, height: 96)

                        TrackArtworkView(track: current, size: 78, cornerRadius: 22)
                            .rotation3DEffect(.degrees(motionManager.tiltX * 10), axis: (x: 0, y: 1, z: 0))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(current?.title ?? "Subaru Horizon")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)

                        Text(current?.artist ?? "Crabking")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.70))
                            .lineLimit(1)
                    }

                    HStack(spacing: 6) {
                        Image(systemName: audioEngine.isPlaying ? "waveform" : "play.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text(audioEngine.isPlaying ? "Mở sân khấu" : "Khởi chạy")
                            .font(.system(size: 11.5, weight: .bold))
                    }
                    .foregroundColor(Color(hex: "#090D1A"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(themeStore.accentGradient))
                }
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .liquidGlass(
                    cornerRadius: 26,
                    tint: themeStore.primaryColor,
                    intensity: themeStore.glassIntensity,
                    isHighlighted: true,
                    shimmerAngle: motionManager.shimmerAngle
                )
            }
            .buttonStyle(.plain)

            // Right Stacked Dual Pods (Live Anime Video Pod + 1-Tap Sound FX Matrix)
            VStack(spacing: 12) {
                // Top Right: Live Anime Girl Video Switcher Pod
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color(hex: "#4ADE80"))
                                .frame(width: 6, height: 6)
                            Text(themeStore.activeScene.bundledVideoName != nil ? "LIVE VIDEO" : "LIVE SCENE")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .foregroundColor(Color(hex: "#4ADE80"))
                        }
                        Spacer()
                        Button {
                            Haptics.light()
                            onOpenWallpaperStudio()
                        } label: {
                            Image(systemName: "sparkles.tv.fill")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    }

                    Text(themeStore.activeScene.title)
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(2)

                    Button {
                        Haptics.medium()
                        themeStore.cycleNextVideoScene()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "film.fill")
                                .font(.system(size: 10))
                            Text("Đổi Video Anime")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.white.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(13)
                .liquidGlass(
                    cornerRadius: 22,
                    tint: themeStore.secondaryColor,
                    intensity: themeStore.glassIntensity,
                    showShadow: false,
                    shimmerAngle: motionManager.shimmerAngle
                )

                // Bottom Right: 1-Tap Instant FX Matrix Pod
                VStack(alignment: .leading, spacing: 7) {
                    Text("BIẾN ÂM 1 CHẠM")
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(themeStore.secondaryColor)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                        miniFXTile(id: "slowed_reverb", label: "Slowed")
                        miniFXTile(id: "nightcore", label: "Nightcore")
                        miniFXTile(id: "cinema_8d", label: "Vòm 8D")
                        miniFXTile(id: "lofi_vinyl", label: "Mưa Lofi")
                    }
                }
                .padding(12)
                .liquidGlass(
                    cornerRadius: 22,
                    tint: themeStore.primaryColor,
                    intensity: themeStore.glassIntensity,
                    showShadow: false,
                    shimmerAngle: motionManager.shimmerAngle
                )
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func miniFXTile(id: String, label: String) -> some View {
        let isOn = (audioEngine.activeQuickFXName == id)
        return Button {
            Haptics.medium()
            if isOn {
                audioEngine.applyQuickFXMode(nil)
            } else {
                audioEngine.applyQuickFXMode(id)
            }
        } label: {
            Text(label)
                .font(.system(size: 10.5, weight: .bold))
                .foregroundColor(isOn ? Color(hex: "#090D1A") : .white.opacity(0.88))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6.5)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isOn ? themeStore.primaryColor : Color.white.opacity(0.10))
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 3. 3D Perspective Cover-Flow Showcase
    private var coverFlow3DShowcase: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#FDE047"))
                    Text("Tuyển Tập Độc Quyền Crabking")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                Button {
                    Haptics.medium()
                    let pool = libraryStore.allTracks
                    if let rnd = pool.randomElement() {
                        audioEngine.isShuffleEnabled = true
                        audioEngine.playTrack(rnd, in: pool)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "shuffle")
                        Text("Ngẫu nhiên")
                    }
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(themeStore.primaryColor)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(libraryStore.starterTracks) { track in
                        GeometryReader { cardGeo in
                            let midX = cardGeo.frame(in: .global).midX
                            let screenMid = DeviceMetrics.screenWidth * 0.5
                            let tilt = Double((midX - screenMid) / DeviceMetrics.screenWidth) * -18.0
                            let isCurrent = (audioEngine.currentTrack?.id == track.id)

                            Button {
                                Haptics.light()
                                audioEngine.playTrack(track, in: libraryStore.starterTracks)
                            } label: {
                                ZStack(alignment: .bottomLeading) {
                                    TrackArtworkView(track: track, size: 146, cornerRadius: 22)

                                    LinearGradient(
                                        colors: [.clear, Color.black.opacity(0.84)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(track.mood.title.uppercased())
                                            .font(.system(size: 8.5, weight: .black, design: .rounded))
                                            .foregroundColor(Color(hex: track.mood.primaryHex))
                                        Text(track.title)
                                            .font(.system(size: 13, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    .padding(11)
                                }
                                .frame(width: 146, height: 146)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                                        .strokeBorder(isCurrent ? themeStore.primaryColor : Color.white.opacity(0.25), lineWidth: isCurrent ? 2 : 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .rotation3DEffect(.degrees(tilt), axis: (x: 0, y: 1, z: 0))
                        }
                        .frame(width: 146, height: 150)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - 4. Smart Quick Pills Row
    private var smartQuickPillsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                smartPill(title: "Yêu thích (\(libraryStore.favoriteTracks.count))", icon: "heart.fill", hex: "#F472B6") {
                    activeSmartCollection = .favorites
                }
                smartPill(title: "Gần đây (\(libraryStore.recentlyPlayedTracks.count))", icon: "clock.fill", hex: "#38BDF8") {
                    activeSmartCollection = .recent
                }
                smartPill(title: "Nghe nhiều (\(libraryStore.mostPlayedTracks.count))", icon: "flame.fill", hex: "#FBBF24") {
                    activeSmartCollection = .mostPlayed
                }
            }
        }
    }

    private func smartPill(title: String, icon: String, hex: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: hex))
                Text(title)
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .liquidGlass(cornerRadius: 16, tint: Color(hex: hex), showShadow: false)
        }
        .buttonStyle(.plain)
    }

    private func moodChip(mood: TrackMood?, label: String, icon: String) -> some View {
        let isSelected = (selectedMoodFilter == mood)
        let tint = mood.map { Color(hex: $0.primaryHex) } ?? themeStore.primaryColor
        return Button {
            Haptics.soft()
            selectedMoodFilter = mood
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(label)
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundColor(isSelected ? Color(hex: "#090D1A") : .white.opacity(0.88))
            .padding(.horizontal, 12)
            .padding(.vertical, 7.5)
            .background(
                Capsule().fill(isSelected ? tint : Color.white.opacity(0.10))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 6. Neon Matrix Track List
    private var neonMatrixTrackSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Text("Kho Nhạc Subaru (\(filteredAllTracks.count))")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                Menu {
                    ForEach(SortOption.allCases) { opt in
                        Button(opt.rawValue) { sortOption = opt }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text(sortOption.rawValue)
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(themeStore.primaryColor)
                }
            }

            VStack(spacing: 9) {
                ForEach(filteredAllTracks) { track in
                    neonTrackRow(track: track, queueContext: filteredAllTracks)
                }
            }
        }
    }

    private func neonTrackRow(track: Track, queueContext: [Track]) -> some View {
        let isCurrent = (audioEngine.currentTrack?.id == track.id)
        return HStack(spacing: 11) {
            // Distinct Left Neon Laser Mood Strip
            Capsule(style: .continuous)
                .fill(Color(hex: track.mood.primaryHex))
                .frame(width: 3.5, height: 38)

            Button {
                Haptics.light()
                audioEngine.playTrack(track, in: queueContext)
            } label: {
                HStack(spacing: 11) {
                    TrackArtworkView(track: track, size: 46, cornerRadius: 12)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(track.title)
                            .font(.system(size: 14.5, weight: .bold, design: .rounded))
                            .foregroundColor(isCurrent ? themeStore.primaryColor : .white)
                            .lineLimit(1)

                        HStack(spacing: 5) {
                            Text(track.artist)
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundColor(.white.opacity(0.68))
                                .lineLimit(1)
                            Text("·")
                                .foregroundColor(.white.opacity(0.4))
                            Text(TimeFormat.mmss(track.duration))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white.opacity(0.58))
                        }
                    }
                    Spacer(minLength: 4)
                }
            }
            .buttonStyle(.plain)

            if isCurrent {
                EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor, barCount: 3, height: 13)
            }

            Button {
                Haptics.light()
                libraryStore.toggleFavorite(track)
            } label: {
                Image(systemName: track.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(track.isFavorite ? Color(hex: "#F472B6") : .white.opacity(0.55))
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)

            Button {
                Haptics.light()
                selectedTrackForOptions = track
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white.opacity(0.75))
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .liquidGlass(
            cornerRadius: 18,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            isHighlighted: isCurrent,
            showShadow: false,
            shimmerAngle: motionManager.shimmerAngle
        )
    }

    // MARK: - 7. Full Crabking Signature Monument Card
    private var crabkingMonumentCard: some View {
        VStack(spacing: 8) {
            CrabkingSignatureBadge(compact: false, primaryColor: themeStore.primaryColor)
            Text(AppConstants.compatibilityNote)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundColor(.white.opacity(0.60))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 12)
        .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)
    }
}

private struct SmartCollectionSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    let kind: HomeLibraryTabView.SmartCollectionKind

    private var tracks: [Track] {
        switch kind {
        case .favorites: return libraryStore.favoriteTracks
        case .recent: return libraryStore.recentlyPlayedTracks
        case .mostPlayed: return libraryStore.mostPlayedTracks
        }
    }

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(spacing: 14) {
                HStack {
                    Text("\(kind.rawValue) · \(tracks.count) bài")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if !tracks.isEmpty {
                        Button {
                            Haptics.medium()
                            audioEngine.playTrack(tracks[0], in: tracks)
                        } label: {
                            Text("Phát tất cả")
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(Color(hex: "#090D1A"))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(themeStore.primaryColor))
                        }
                    }
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.75))
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)

                if tracks.isEmpty {
                    Spacer()
                    Text("Chưa có bài hát nào trong danh sách này.")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 9) {
                            ForEach(tracks) { track in
                                Button {
                                    Haptics.light()
                                    audioEngine.playTrack(track, in: tracks)
                                } label: {
                                    HStack(spacing: 12) {
                                        TrackArtworkView(track: track, size: 46, cornerRadius: 12)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(track.title)
                                                .font(.system(size: 14.5, weight: .bold))
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                            Text(track.artist)
                                                .font(.system(size: 12))
                                                .foregroundColor(.white.opacity(0.65))
                                        }
                                        Spacer()
                                        Text(TimeFormat.mmss(track.duration))
                                            .font(.system(size: 12, design: .monospaced))
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    .padding(10)
                                    .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 20)
                    }
                }
            }
        }
    }
}
