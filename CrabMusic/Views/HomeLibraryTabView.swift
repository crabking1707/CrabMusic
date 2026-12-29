import SwiftUI

struct HomeLibraryTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    let onSwitchToImportTab: () -> Void
    let onOpenFullPlayer: () -> Void
    let onOpenAmbientMixer: () -> Void

    @State private var searchText: String = ""
    @State private var selectedMoodFilter: TrackMood? = nil
    @State private var sortOption: SortOption = .newest
    @State private var activeSmartCollection: SmartCollectionKind? = nil
    @State private var selectedTrackForOptions: Track? = nil
    @State private var selectedTrackForPlaylist: Track? = nil
    @State private var selectedTrackForEdit: Track? = nil

    enum SortOption: String, CaseIterable, Identifiable {
        case newest = "Mới thêm"
        case titleAZ = "Tên A → Z"
        case mostPlayed = "Nghe nhiều"
        var id: String { rawValue }
    }

    enum SmartCollectionKind: String, Identifiable {
        case favorites = "Bài hát yêu thích"
        case recent = "Nghe gần đây"
        case mostPlayed = "Nghe nhiều nhất"
        var id: String { rawValue }
    }

    private var dynamicGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11: return "Chào buổi sáng trong lành"
        case 11..<14: return "Chào buổi trưa thư thái"
        case 14..<18: return "Chào buổi chiều dịu êm"
        case 18..<23: return "Chào buổi tối"
        default: return "Đêm khuya an lành"
        }
    }

    private var filteredStarterTracks: [Track] {
        filterTracks(libraryStore.starterTracks)
    }

    private var filteredUserTracks: [Track] {
        let base = filterTracks(libraryStore.userTracks)
        switch sortOption {
        case .newest:
            return base.sorted { $0.createdAt > $1.createdAt }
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
            let matchesQuery = track.title.lowercased().contains(q)
                || track.artist.lowercased().contains(q)
                || track.album.lowercased().contains(q)
                || track.lyricsLRC.lowercased().contains(q)
            return matchesMood && matchesQuery
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                // 1. Greeting & Author Crest Banner
                HStack {
                    Text(dynamicGreeting)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.84))
                    Spacer()
                    HStack(spacing: 5) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(Color(hex: "#FDE047"))
                        Text("Crabking Studio")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                }

                // 2. Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.60))
                    TextField("Tìm bài hát, ca sĩ, lời nhạc...", text: $searchText)
                        .font(.system(size: 15))
                        .foregroundStyle(.white)
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.white.opacity(0.55))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .liquidGlass(
                    cornerRadius: 20,
                    tint: themeStore.primaryColor,
                    intensity: themeStore.glassIntensity,
                    showShadow: false,
                    shimmerAngle: motionManager.shimmerAngle
                )

                // 3. Mood Quick Filter Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        moodChip(mood: nil, label: "Tất cả", icon: "sparkles")
                        ForEach(TrackMood.allCases) { mood in
                            moodChip(mood: mood, label: mood.title, icon: mood.icon)
                        }
                    }
                }

                // 4. Hero Liquid Glass Banner Card ("Âm nhạc của riêng bạn")
                heroBannerCard

                // 5. Live Vinyl Turntable Now Playing Card ("TRÌNH PHÁT")
                liveTurntableCard

                // 6. Smart Bento 2x2 Quick Filter Grid
                bentoSmartCardsGrid

                // 7. Curated Starter Music Section ("Nhạc chào mừng")
                starterMusicSection

                // 8. User Library Section ("Tất cả bài hát")
                userLibrarySection

                // 9. Author Signature Footer Pill
                authorFooterBadge
                    .padding(.top, 8)

                Spacer().frame(height: 110)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
        .sheet(item: $activeSmartCollection) { kind in
            SmartCollectionSheetView(kind: kind)
                .presentationDetents([.medium, .large])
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
            .presentationDetents([.medium])
        }
        .sheet(item: $selectedTrackForPlaylist) { track in
            AddTrackToPlaylistSheet(track: track)
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $selectedTrackForEdit) { track in
            EditTrackAndLyricsSheet(track: track)
                .presentationDetents([.large])
        }
    }

    // MARK: - Components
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
            .foregroundStyle(isSelected ? Color(hex: "#0F0A1F") : .white.opacity(0.88))
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        Capsule().fill(tint)
                    } else {
                        Capsule().fill(Color.white.opacity(0.09))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8))
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }

    private var heroBannerCard: some View {
        ZStack(alignment: .trailing) {
            // Vivid chromatic Liquid Glass gradient wash
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            themeStore.primaryColor.opacity(0.55),
                            Color(hex: "#6D28D9").opacity(0.45),
                            Color(hex: "#FB7185").opacity(0.42)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Decorative luminous wave & 3D Headphones Emblem
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.14))
                    .frame(width: 148, height: 148)
                    .blur(radius: 18)

                Image(systemName: "headphones")
                    .font(.system(size: 86, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, themeStore.secondaryColor.opacity(0.85), Color(hex: "#FBCFE8")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .rotationEffect(.degrees(-14))
                    .shadow(color: themeStore.glowColor.opacity(0.55), radius: 16, y: 6)
            }
            .padding(.trailing, 18)

            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11, weight: .bold))
                        Text("THƯ VIỆN · LIQUID GLASS")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .tracking(1.1)
                    }
                    .foregroundStyle(.white.opacity(0.88))

                    Text("Âm nhạc\ncủa riêng bạn")
                        .font(.system(size: 27, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .lineSpacing(2)

                    HStack(spacing: 8) {
                        Button {
                            Haptics.medium()
                            onSwitchToImportTab()
                        } label: {
                            Label("Thêm bài hát", systemImage: "plus")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color(hex: "#120A26"))
                                .padding(.horizontal, 15)
                                .padding(.vertical, 9)
                                .background(
                                    Capsule().fill(
                                        LinearGradient(
                                            colors: [.white, Color(hex: "#F5D0FE")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                )
                        }
                        .buttonStyle(.plain)

                        Button {
                            Haptics.medium()
                            let pool = libraryStore.allTracks
                            guard let randomTrack = pool.randomElement() else { return }
                            audioEngine.isShuffleEnabled = true
                            audioEngine.playTrack(randomTrack, in: pool)
                        } label: {
                            Image(systemName: "shuffle")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(Color.black.opacity(0.26)))
                                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Spacer()
            }
            .padding(22)
        }
        .liquidGlass(
            cornerRadius: 28,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            isHighlighted: true,
            shimmerAngle: motionManager.shimmerAngle
        )
    }

    private var liveTurntableCard: some View {
        let displayTrack = audioEngine.currentTrack ?? libraryStore.allTracks.first
        return Button {
            Haptics.light()
            if audioEngine.currentTrack == nil, let first = displayTrack {
                audioEngine.playTrack(first, in: libraryStore.allTracks)
            }
            onOpenFullPlayer()
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11, weight: .bold))
                        Text("TRÌNH PHÁT ĐĨA THAN")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .tracking(1.0)
                    }
                    .foregroundStyle(themeStore.primaryColor)

                    Text(displayTrack?.title ?? "Sẵn sàng thưởng thức")
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(displayTrack?.artist ?? AppConstants.authorName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.72))
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: Color(hex: "#140A28"), barCount: 3, height: 10)
                        Text(audioEngine.isPlaying ? "Đang phát" : "Chạm để phát")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color(hex: "#140A28"))
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 7)
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [themeStore.primaryColor, Color(hex: "#F9A8D4")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    )
                    .padding(.top, 2)
                }

                Spacer(minLength: 4)

                SpinningVinylTurntableView(
                    track: displayTrack,
                    isPlaying: audioEngine.isPlaying,
                    discSize: 118,
                    showTonearm: true,
                    accentColor: themeStore.primaryColor
                )
            }
            .padding(20)
            .liquidGlass(
                cornerRadius: 28,
                tint: themeStore.primaryColor,
                intensity: themeStore.glassIntensity,
                shimmerAngle: motionManager.shimmerAngle
            )
        }
        .buttonStyle(.plain)
    }

    private var bentoSmartCardsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            bentoCard(
                title: "Yêu thích",
                subtitle: "\(libraryStore.favoriteTracks.count) bài",
                icon: "heart.fill",
                colors: [Color(hex: "#F472B6"), Color(hex: "#E11D48")]
            ) {
                activeSmartCollection = .favorites
            }

            bentoCard(
                title: "Nghe gần đây",
                subtitle: "\(libraryStore.recentlyPlayedTracks.count) bài",
                icon: "clock.arrow.circlepath",
                colors: [Color(hex: "#818CF8"), Color(hex: "#38BDF8")]
            ) {
                activeSmartCollection = .recent
            }

            bentoCard(
                title: "Nghe nhiều",
                subtitle: "\(libraryStore.mostPlayedTracks.count) bài",
                icon: "flame.fill",
                colors: [Color(hex: "#FB923C"), Color(hex: "#F43F5E")]
            ) {
                activeSmartCollection = .mostPlayed
            }

            bentoCard(
                title: "Mix Mưa & Đĩa",
                subtitle: "Hòa âm Lofi",
                icon: "cloud.rain.fill",
                colors: [Color(hex: "#2DD4BF"), Color(hex: "#6366F1")]
            ) {
                onOpenAmbientMixer()
            }
        }
    }

    private func bentoCard(title: String, subtitle: String, icon: String, colors: [Color], action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.42))
            }
            .padding(13)
            .liquidGlass(
                cornerRadius: 20,
                tint: themeStore.primaryColor,
                intensity: themeStore.glassIntensity,
                showShadow: false,
                shimmerAngle: motionManager.shimmerAngle
            )
        }
        .buttonStyle(.plain)
    }

    private var starterMusicSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Text("Nhạc chào mừng")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("\(filteredStarterTracks.count) bài")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.58))
                }
                Spacer()
                Button {
                    Haptics.soft()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        libraryStore.isStarterExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(libraryStore.isStarterExpanded ? "Thu gọn" : "Mở rộng")
                        Image(systemName: libraryStore.isStarterExpanded ? "chevron.up" : "chevron.down")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.82))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                }
                .buttonStyle(.plain)
            }

            if libraryStore.isStarterExpanded {
                VStack(spacing: 10) {
                    ForEach(filteredStarterTracks) { track in
                        trackRowCard(track: track, queueContext: filteredStarterTracks, allowDelete: false)
                    }
                }
            }
        }
    }

    private var userLibrarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tất cả bài hát của bạn")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Menu {
                    ForEach(SortOption.allCases) { opt in
                        Button {
                            sortOption = opt
                        } label: {
                            Label(opt.rawValue, systemImage: sortOption == opt ? "checkmark" : "arrow.up.arrow.down")
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                        Text("\(filteredUserTracks.count) bài · \(sortOption.rawValue)")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.75))
                }
            }

            if filteredUserTracks.isEmpty {
                VStack(spacing: 12) {
                    SpinningVinylTurntableView(
                        track: nil,
                        isPlaying: false,
                        discSize: 58,
                        showTonearm: false,
                        accentColor: themeStore.primaryColor
                    )
                    Text("Chưa có bài hát cá nhân nào")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Tách nhạc từ video, chọn tệp MP3/M4A/WAV hoặc dán link TikTok để lưu vĩnh viễn tại đây.")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.62))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .liquidGlass(cornerRadius: 24, tint: themeStore.primaryColor, showShadow: false)
            } else {
                VStack(spacing: 10) {
                    ForEach(filteredUserTracks) { track in
                        trackRowCard(track: track, queueContext: filteredUserTracks, allowDelete: true)
                    }
                }
            }
        }
    }

    private func trackRowCard(track: Track, queueContext: [Track], allowDelete: Bool) -> some View {
        let isCurrent = (audioEngine.currentTrack?.id == track.id)
        return HStack(spacing: 12) {
            Button {
                Haptics.light()
                audioEngine.playTrack(track, in: queueContext)
            } label: {
                HStack(spacing: 12) {
                    TrackArtworkView(track: track, size: 50, cornerRadius: 13)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(track.title)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(isCurrent ? themeStore.primaryColor : .white)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            Text(track.artist)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.66))
                                .lineLimit(1)

                            Text("·")
                                .foregroundStyle(.white.opacity(0.4))

                            Text(track.mood.title)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color(hex: track.mood.primaryHex))
                        }
                    }
                    Spacer()
                }
            }
            .buttonStyle(.plain)

            if isCurrent {
                EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor)
            }

            if track.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(hex: "#F472B6"))
            }

            Button {
                Haptics.light()
                selectedTrackForOptions = track
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .liquidGlass(
            cornerRadius: 18,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            isHighlighted: isCurrent,
            showShadow: false,
            shimmerAngle: motionManager.shimmerAngle
        )
        .contextMenu {
            Button {
                audioEngine.playTrack(track, in: queueContext)
            } label: {
                Label("Phát ngay", systemImage: "play.fill")
            }
            Button {
                audioEngine.addToQueueNext(track)
            } label: {
                Label("Phát tiếp theo", systemImage: "text.line.first.and.arrowtriangle.forward")
            }
            Button {
                libraryStore.toggleFavorite(track)
            } label: {
                Label(track.isFavorite ? "Bỏ yêu thích" : "Yêu thích", systemImage: "heart.fill")
            }
            Button {
                selectedTrackForPlaylist = track
            } label: {
                Label("Thêm vào Playlist", systemImage: "music.note.list")
            }
            Button {
                selectedTrackForEdit = track
            } label: {
                Label("Sửa thông tin & Lời LRC", systemImage: "quote.bubble")
            }
            if allowDelete {
                Button(role: .destructive) {
                    libraryStore.deleteUserTrack(track)
                } label: {
                    Label("Xóa bài hát", systemImage: "trash")
                }
            }
        }
    }

    private var authorFooterBadge: some View {
        HStack {
            Spacer()
            HStack(spacing: 8) {
                EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor, barCount: 3, height: 10)
                Text("Ứng dụng được tạo bởi")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.68))
                Text(AppConstants.authorName)
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [themeStore.primaryColor, Color(hex: "#FDE047")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.secondaryColor, barCount: 3, height: 10)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)
            Spacer()
        }
    }
}

// MARK: - Smart Filtered Collection Sheet (Favorites / Recent / Most Played)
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
            Color(hex: "#0D091D").ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Text("\(kind.rawValue) · \(tracks.count) bài")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    if !tracks.isEmpty {
                        Button {
                            Haptics.medium()
                            audioEngine.playTrack(tracks[0], in: tracks)
                        } label: {
                            Label("Phát hết", systemImage: "play.fill")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color(hex: "#0F0A1F"))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(themeStore.primaryColor))
                        }
                    }
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white.opacity(0.75))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)

                if tracks.isEmpty {
                    Spacer()
                    Text("Chưa có bài hát nào trong mục này.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.6))
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(tracks) { track in
                                Button {
                                    Haptics.light()
                                    audioEngine.playTrack(track, in: tracks)
                                } label: {
                                    HStack(spacing: 12) {
                                        TrackArtworkView(track: track, size: 48, cornerRadius: 12)
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(track.title)
                                                .font(.system(size: 15, weight: .bold))
                                                .foregroundStyle(.white)
                                                .lineLimit(1)
                                            Text(track.artist)
                                                .font(.system(size: 12))
                                                .foregroundStyle(.white.opacity(0.65))
                                        }
                                        Spacer()
                                        if kind == .mostPlayed && track.playCount > 0 {
                                            Text("\(track.playCount) lượt")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundStyle(themeStore.primaryColor)
                                        }
                                        Text(TimeFormat.mmss(track.duration))
                                            .font(.system(size: 12, design: .monospaced))
                                            .foregroundStyle(.white.opacity(0.6))
                                    }
                                    .padding(11)
                                    .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            }
        }
    }
}
