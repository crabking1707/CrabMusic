import SwiftUI
import PhotosUI

// MARK: - Full-Screen Now Playing View ("ĐANG PHÁT")
struct NowPlayingFullView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    enum CenterDisplayMode: String, CaseIterable, Identifiable {
        case vinyl360 = "Đĩa than 360°"
        case lyrics = "Lời Karaoke"
        case zenScene = "Ngắm nền động"

        var id: String { rawValue }
        var icon: String {
            switch self {
            case .vinyl360: return "opticaldisc.fill"
            case .lyrics: return "quote.bubble.fill"
            case .zenScene: return "sparkles.tv.fill"
            }
        }
    }

    @State private var centerMode: CenterDisplayMode = .vinyl360
    @State private var heartBurstTrigger: Int = 0
    @State private var showSleepTimerSheet: Bool = false
    @State private var showSoundEngineSheet: Bool = false
    @State private var showAmbientMixerSheet: Bool = false
    @State private var showQueueSheet: Bool = false
    @State private var showWallpaperSheet: Bool = false
    @State private var showTrackActionSheet: Bool = false
    @State private var showAddToPlaylistSheet: Bool = false
    @State private var showEditLyricsMetadataSheet: Bool = false

    private var activeTrack: Track? {
        if let current = audioEngine.currentTrack {
            return libraryStore.allTracks.first(where: { $0.id == current.id }) ?? current
        }
        return libraryStore.allTracks.first
    }

    private var isFav: Bool {
        guard let t = activeTrack else { return false }
        return libraryStore.isTrackFavorite(t.id)
    }

    private var activeAmbientCount: Int {
        audioEngine.ambientVolumes.values.filter { $0 > 0.02 }.count
    }

    var body: some View {
        ZStack {
            // Live Animated Wallpaper Backdrop
            LiveBackgroundView(
                bassLevel: audioEngine.bassLevel,
                midLevel: audioEngine.midLevel,
                isPlaying: audioEngine.isPlaying
            )

            VStack(spacing: 0) {
                // 1. Top Header Bar
                topHeaderBar
                    .padding(.horizontal, 20)
                    .padding(.top, 10)

                // 2. Center Mode Switcher Pill
                centerModePicker
                    .padding(.top, 12)

                Spacer(minLength: 8)

                // 3. Centerpiece Area (360° Vinyl Spectrum / Synced Karaoke Lyrics / Pure Zen Scene)
                Group {
                    switch centerMode {
                    case .vinyl360:
                        CircularSpectrumVinylView(
                            track: activeTrack,
                            isPlaying: audioEngine.isPlaying,
                            spectrumBars: audioEngine.spectrumBars,
                            bassLevel: audioEngine.bassLevel,
                            spatialPan: audioEngine.currentSpatialPan,
                            isSpatialActive: audioEngine.spatialOrbitRPM > 0.05,
                            primaryColor: themeStore.primaryColor,
                            secondaryColor: themeStore.secondaryColor,
                            diameter: 244
                        )
                        .transition(.opacity.combined(with: .scale(scale: 0.94)))

                    case .lyrics:
                        SyncedKaraokeLyricsView(
                            track: activeTrack,
                            currentTime: audioEngine.currentTime,
                            duration: audioEngine.duration,
                            accentColor: themeStore.primaryColor,
                            onSeek: { sec in audioEngine.seek(to: sec) },
                            onEditLyrics: { showEditLyricsMetadataSheet = true }
                        )
                        .padding(.horizontal, 18)
                        .transition(.opacity)

                    case .zenScene:
                        VStack(spacing: 10) {
                            Spacer()
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                Text(themeStore.activeScene.title)
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundStyle(.white.opacity(0.88))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .liquidGlass(
                                cornerRadius: 20,
                                tint: themeStore.primaryColor,
                                intensity: .crystalClear,
                                shimmerAngle: motionManager.shimmerAngle
                            )
                        }
                        .padding(.bottom, 12)
                        .transition(.opacity)
                    }
                }
                .animation(.spring(response: 0.42, dampingFraction: 0.84), value: centerMode)

                Spacer(minLength: 10)

                // 4. Bottom Player Controls Container
                VStack(spacing: 18) {
                    // Track Title, Artist, Mood & Heart Burst Button
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 8) {
                                Text(activeTrack?.title ?? "Chưa chọn bài hát")
                                    .font(.system(size: 23, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)

                                if let fx = audioEngine.activeQuickFXName {
                                    Text(fx == "slowed_reverb" ? "SLOWED" : (fx == "nightcore" ? "NIGHTCORE" : "FX"))
                                        .font(.system(size: 9, weight: .heavy, design: .rounded))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2.5)
                                        .background(Capsule().fill(themeStore.primaryColor.opacity(0.75)))
                                }
                            }

                            HStack(spacing: 8) {
                                Text(activeTrack?.artist ?? AppConstants.authorName)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.74))
                                    .lineLimit(1)

                                if let mood = activeTrack?.mood {
                                    Label(mood.title, systemImage: mood.icon)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(Color(hex: mood.primaryHex))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2.5)
                                        .background(Capsule().fill(Color.white.opacity(0.10)))
                                }
                            }
                        }

                        Spacer()

                        ZStack {
                            HeartParticleBurstView(
                                triggerCount: heartBurstTrigger,
                                style: themeStore.heartBurstStyle,
                                primaryColor: themeStore.primaryColor
                            )

                            Button {
                                guard let t = activeTrack else { return }
                                let becomingFav = !isFav
                                libraryStore.toggleFavorite(t)
                                if becomingFav {
                                    heartBurstTrigger += 1
                                    Haptics.medium()
                                } else {
                                    Haptics.light()
                                }
                            } label: {
                                Image(systemName: isFav ? "heart.fill" : "heart")
                                    .font(.system(size: 23, weight: .semibold))
                                    .foregroundStyle(isFav ? Color(hex: "#F472B6") : .white.opacity(0.85))
                                    .scaleEffect(isFav ? 1.12 : 1.0)
                                    .shadow(color: isFav ? Color(hex: "#F472B6").opacity(0.7) : .clear, radius: 10)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Waveform Scrubber
                    InteractiveWaveformScrubber(
                        waveform: activeTrack?.waveform ?? [],
                        currentTime: audioEngine.currentTime,
                        duration: audioEngine.duration,
                        primaryColor: themeStore.primaryColor,
                        secondaryColor: themeStore.secondaryColor,
                        onSeek: { sec in audioEngine.seek(to: sec) }
                    )

                    // Main Transport Row
                    transportControlsRow

                    // 5-Button Liquid Glass Feature Dock
                    bottomFeatureDock
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 18)
            }
        }
        .sheet(isPresented: $showSleepTimerSheet) {
            SleepTimerModalView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showSoundEngineSheet) {
            SoundStudioModalView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showAmbientMixerSheet) {
            AmbientSoundscapeSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showQueueSheet) {
            PlaybackQueueModalView()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showWallpaperSheet) {
            LiveWallpaperStudioSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showTrackActionSheet) {
            if let track = activeTrack {
                TrackOptionsModalView(
                    track: track,
                    onAddToPlaylist: {
                        showTrackActionSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            showAddToPlaylistSheet = true
                        }
                    },
                    onEditTrack: {
                        showTrackActionSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            showEditLyricsMetadataSheet = true
                        }
                    }
                )
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
        }
        .sheet(isPresented: $showAddToPlaylistSheet) {
            if let track = activeTrack {
                AddTrackToPlaylistSheet(track: track)
                    .presentationDetents([.medium, .large])
            }
        }
        .sheet(isPresented: $showEditLyricsMetadataSheet) {
            if let track = activeTrack {
                EditTrackAndLyricsSheet(track: track)
                    .presentationDetents([.large])
            }
        }
    }

    // MARK: - Subviews
    private var topHeaderBar: some View {
        HStack {
            LiquidGlassCircleButton(icon: "chevron.down", size: 40, tint: themeStore.primaryColor) {
                dismiss()
            }

            Spacer()

            VStack(spacing: 3) {
                HStack(spacing: 8) {
                    EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor, barCount: 4, height: 11)
                    Text("ĐANG PHÁT")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(.white.opacity(0.92))
                    EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.secondaryColor, barCount: 4, height: 11)
                }

                let total = max(1, audioEngine.queue.count)
                let idx = min(total, audioEngine.currentIndex + 1)
                HStack(spacing: 6) {
                    Text("\(idx) / \(total)")
                    if audioEngine.sleepTimerRemainingSeconds > 0 {
                        Text("· 🌙 \(audioEngine.sleepTimerRemainingSeconds / 60)p")
                            .foregroundStyle(themeStore.primaryColor)
                    }
                }
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.62))
            }

            Spacer()

            HStack(spacing: 8) {
                AirPlayRoutePickerButton()
                    .frame(width: 34, height: 34)

                LiquidGlassCircleButton(icon: "ellipsis", size: 40, tint: themeStore.primaryColor) {
                    showTrackActionSheet = true
                }
            }
        }
    }

    private var centerModePicker: some View {
        HStack(spacing: 4) {
            ForEach(CenterDisplayMode.allCases) { mode in
                let selected = (centerMode == mode)
                Button {
                    Haptics.soft()
                    centerMode = mode
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 11, weight: .semibold))
                        Text(mode.rawValue)
                            .font(.system(size: 12, weight: selected ? .bold : .medium))
                    }
                    .foregroundStyle(selected ? .white : .white.opacity(0.68))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        Group {
                            if selected {
                                Capsule(style: .continuous)
                                    .fill(themeStore.primaryColor.opacity(0.35))
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.45), lineWidth: 0.9)
                                    )
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .liquidGlass(
            cornerRadius: 24,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            showShadow: false,
            shimmerAngle: motionManager.shimmerAngle
        )
    }

    private var transportControlsRow: some View {
        HStack(spacing: 24) {
            // Shuffle
            Button {
                Haptics.light()
                audioEngine.isShuffleEnabled.toggle()
            } label: {
                Image(systemName: "shuffle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(audioEngine.isShuffleEnabled ? themeStore.primaryColor : .white.opacity(0.75))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            // Previous
            Button {
                Haptics.light()
                audioEngine.playPrevious()
            } label: {
                Image(systemName: "backward.end.fill")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.plain)

            // Double-Halo Liquid Glass Play / Pause
            Button {
                Haptics.medium()
                audioEngine.togglePlayPause()
            } label: {
                ZStack {
                    Circle()
                        .strokeBorder(themeStore.primaryColor.opacity(0.42), lineWidth: 2)
                        .frame(width: 78, height: 78)
                        .scaleEffect(audioEngine.isPlaying ? 1.06 : 1.0)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [themeStore.primaryColor, themeStore.secondaryColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 66, height: 66)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.white.opacity(0.65), lineWidth: 1.4)
                        )
                        .shadow(color: themeStore.glowColor.opacity(0.65), radius: 18, x: 0, y: 6)

                    Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .black))
                        .foregroundStyle(Color(hex: "#0F0A1F"))
                        .offset(x: audioEngine.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(.plain)

            // Next
            Button {
                Haptics.light()
                audioEngine.playNext(userInitiated: true)
            } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.plain)

            // Repeat Mode
            Button {
                Haptics.light()
                let modes = RepeatMode.allCases
                if let i = modes.firstIndex(of: audioEngine.repeatMode) {
                    audioEngine.repeatMode = modes[(i + 1) % modes.count]
                }
            } label: {
                Image(systemName: audioEngine.repeatMode.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(audioEngine.repeatMode == .off ? .white.opacity(0.72) : themeStore.primaryColor)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
        }
    }

    private var bottomFeatureDock: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                dockPillButton(
                    icon: "timer",
                    title: audioEngine.sleepTimerRemainingSeconds > 0
                        ? "\(audioEngine.sleepTimerRemainingSeconds / 60)p"
                        : "Hẹn giờ",
                    isActive: audioEngine.sleepTimerRemainingSeconds > 0 || audioEngine.stopAtEndOfCurrentTrack
                ) {
                    showSleepTimerSheet = true
                }

                dockPillButton(
                    icon: "slider.horizontal.3",
                    title: "Âm thanh",
                    isActive: audioEngine.playbackSpeed != 1.0 || audioEngine.spatialOrbitRPM > 0 || audioEngine.selectedEQPresetID != "flat"
                ) {
                    showSoundEngineSheet = true
                }

                dockPillButton(
                    icon: "cloud.rain.fill",
                    title: activeAmbientCount > 0 ? "Chill (\(activeAmbientCount))" : "Không gian",
                    isActive: activeAmbientCount > 0
                ) {
                    showAmbientMixerSheet = true
                }

                dockPillButton(
                    icon: "sparkles.rectangle.stack.fill",
                    title: "Nền động",
                    isActive: false
                ) {
                    showWallpaperSheet = true
                }

                dockPillButton(
                    icon: "music.note.list",
                    title: "Hàng đợi",
                    isActive: false
                ) {
                    showQueueSheet = true
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private func dockPillButton(icon: String, title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(isActive ? themeStore.primaryColor : .white.opacity(0.9))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .liquidGlass(
                cornerRadius: 20,
                tint: themeStore.primaryColor,
                intensity: themeStore.glassIntensity,
                isHighlighted: isActive,
                showShadow: false,
                shimmerAngle: motionManager.shimmerAngle
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Synced Karaoke Lyrics View (.LRC)
struct SyncedKaraokeLyricsView: View {
    let track: Track?
    let currentTime: TimeInterval
    let duration: TimeInterval
    let accentColor: Color
    let onSeek: (TimeInterval) -> Void
    let onEditLyrics: () -> Void

    private var lines: [LyricLine] {
        LyricLine.parse(lrc: track?.lyricsLRC ?? "", totalDuration: duration)
    }

    private var activeIndex: Int {
        guard !lines.isEmpty else { return 0 }
        var current = 0
        for (idx, line) in lines.enumerated() {
            if currentTime + 0.18 >= line.time {
                current = idx
            } else {
                break
            }
        }
        return current
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if lines.isEmpty {
                VStack(spacing: 14) {
                    Image(systemName: "quote.bubble.fill")
                        .font(.system(size: 38))
                        .foregroundStyle(accentColor.opacity(0.85))
                    Text("Chưa có lời bài hát cho giai điệu này")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Bạn có thể dán lời thường hoặc lời Karaoke định dạng [phút:giây] LRC để chữ tự chạy theo nhạc.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.68))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    Button {
                        Haptics.light()
                        onEditLyrics()
                    } label: {
                        Label("Thêm lời bài hát / LRC", systemImage: "plus.circle.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(accentColor))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, maxHeight: 300)
                .padding(20)
                .liquidGlass(cornerRadius: 28, tint: accentColor)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            Spacer().frame(height: 36)
                            ForEach(Array(lines.enumerated()), id: \.element.id) { idx, line in
                                let isActive = (idx == activeIndex)
                                let distance = abs(idx - activeIndex)
                                Button {
                                    Haptics.soft()
                                    onSeek(line.time)
                                } label: {
                                    Text(line.text)
                                        .font(.system(size: isActive ? 22 : 16, weight: isActive ? .heavy : .semibold, design: .rounded))
                                        .foregroundStyle(
                                            isActive
                                                ? Color.white
                                                : Color.white.opacity(max(0.24, 0.62 - Double(distance) * 0.12))
                                        )
                                        .shadow(color: isActive ? accentColor.opacity(0.85) : .clear, radius: 12)
                                        .scaleEffect(isActive ? 1.03 : 0.98, anchor: .leading)
                                        .blur(radius: isActive ? 0 : min(1.8, CGFloat(distance) * 0.35))
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: activeIndex)
                                }
                                .buttonStyle(.plain)
                                .id(idx)
                            }
                            Spacer().frame(height: 60)
                        }
                        .padding(.horizontal, 20)
                    }
                    .onChange(of: activeIndex) { newIdx in
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                            proxy.scrollTo(newIdx, anchor: .center)
                        }
                    }
                }
                .frame(maxHeight: 310)
                .liquidGlass(cornerRadius: 28, tint: accentColor)

                Button {
                    onEditLyrics()
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(10)
                        .background(Circle().fill(Color.black.opacity(0.35)))
                }
                .padding(12)
            }
        }
    }
}

// MARK: - Sleep Timer Modal ("Hẹn giờ dừng nhạc" - Upgraded from 00:48)
struct SleepTimerModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    @State private var selectedMinutes: Int = 30
    @State private var customMinutesText: String = ""

    private let presets = [5, 10, 15, 30, 45, 60]

    private var predictedStopTimeText: String {
        let mins = Int(customMinutesText) ?? selectedMinutes
        let stopDate = audioEngine.sleepTimerEndDate ?? Date().addingTimeInterval(TimeInterval(max(1, mins) * 60))
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: stopDate)
    }

    var body: some View {
        ZStack {
            Color(hex: "#0F0A1F").ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    HStack {
                        Text("Hẹn giờ dừng nhạc")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white.opacity(0.75))
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.10)))
                        }
                    }

                    // Illustrated Starry Crescent Moon Preview Card
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#1A1238"), Color(hex: "#311D5C"), Color(hex: "#141D3B")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                            )

                        HStack {
                            Image(systemName: "moon.stars.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(Color(hex: "#FEF08A"))
                                .shadow(color: Color(hex: "#FEF08A").opacity(0.6), radius: 10)
                            Spacer()
                        }
                        .padding(.leading, 24)

                        VStack(spacing: 4) {
                            Text(predictedStopTimeText)
                                .font(.system(size: 38, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)

                            if audioEngine.sleepTimerRemainingSeconds > 0 {
                                Text("Đang đếm ngược · Còn \(audioEngine.sleepTimerRemainingSeconds / 60)p \(audioEngine.sleepTimerRemainingSeconds % 60)s")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(themeStore.primaryColor)
                            } else {
                                Text("Tự động giảm dần âm lượng 15 giây cuối")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.72))
                            }
                        }
                        .padding(.vertical, 20)
                    }
                    .frame(height: 118)

                    // 6 Preset Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(presets, id: \.self) { mins in
                            let isChosen = (selectedMinutes == mins && customMinutesText.isEmpty)
                            Button {
                                Haptics.light()
                                customMinutesText = ""
                                selectedMinutes = mins
                            } label: {
                                VStack(spacing: 2) {
                                    Text("\(mins)")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                    Text("phút")
                                        .font(.system(size: 12))
                                        .opacity(0.72)
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .liquidGlass(
                                    cornerRadius: 16,
                                    tint: themeStore.primaryColor,
                                    isHighlighted: isChosen,
                                    showShadow: false
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Stop after current track toggle
                    Toggle(isOn: $audioEngine.stopAtEndOfCurrentTrack) {
                        Label("Dừng ngay khi hết bài đang phát", systemImage: "music.note")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .tint(themeStore.primaryColor)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)

                    // Custom minutes + Start/Cancel button
                    HStack(spacing: 12) {
                        TextField("Số phút khác...", text: $customMinutesText)
                            .keyboardType(.numberPad)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 13)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                            )

                        if audioEngine.sleepTimerRemainingSeconds > 0 {
                            Button {
                                Haptics.light()
                                audioEngine.cancelSleepTimer()
                            } label: {
                                Text("Hủy hẹn")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 13)
                                    .background(Capsule().fill(Color.red.opacity(0.75)))
                            }
                        }

                        Button {
                            Haptics.medium()
                            let mins = Int(customMinutesText) ?? selectedMinutes
                            audioEngine.startSleepTimer(minutes: max(1, mins))
                            dismiss()
                        } label: {
                            Text("Hẹn giờ")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color(hex: "#0F0A1F"))
                                .padding(.horizontal, 24)
                                .padding(.vertical, 13)
                                .background(
                                    Capsule().fill(
                                        LinearGradient(
                                            colors: [themeStore.primaryColor, Color(hex: "#F9A8D4")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                )
                        }
                    }
                }
                .padding(22)
            }
        }
    }
}

// MARK: - Audiophile Sound Studio Modal ("Âm thanh" - Speed, Pitch, 8D, 10-Band EQ, Reverb)
struct SoundStudioModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    private let speedPresets: [Float] = [0.5, 0.85, 1.0, 1.25, 1.5, 2.0]

    var body: some View {
        ZStack {
            Color(hex: "#0D091D").ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Phòng Thu Âm Thanh")
                                .font(.system(size: 21, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("DSP 10-Band EQ · 8D Không Gian · Slowed & Nightcore")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.62))
                        }
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.10)))
                        }
                    }

                    // 1. One-Tap Signature FX Modes
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Chế độ biến âm tức thì", systemImage: "wand.and.stars")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                quickFXChip(id: nil, title: "Nguyên bản", icon: "checkmark.circle")
                                quickFXChip(id: "slowed_reverb", title: "Slowed + Reverb", icon: "cloud.moon.fill")
                                quickFXChip(id: "nightcore", title: "Nightcore Anime", icon: "bolt.heart.fill")
                                quickFXChip(id: "cinema_8d", title: "Vòm 8D Cinema", icon: "headphones")
                                quickFXChip(id: "lofi_vinyl", title: "Đĩa Than Mưa Lofi", icon: "opticaldisc.fill")
                            }
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                    // 2. Playback Speed & Pitch
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Tốc độ phát", systemImage: "waveform")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(String(format: "%.2f×", audioEngine.playbackSpeed))
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundStyle(themeStore.primaryColor)
                        }

                        Slider(value: $audioEngine.playbackSpeed, in: 0.5...2.0, step: 0.01)
                            .tint(themeStore.primaryColor)

                        HStack(spacing: 6) {
                            ForEach(speedPresets, id: \.self) { sp in
                                let active = abs(audioEngine.playbackSpeed - sp) < 0.02
                                Button {
                                    Haptics.light()
                                    audioEngine.playbackSpeed = sp
                                } label: {
                                    Text(sp == 1.0 ? "1×" : String(format: "%g×", sp))
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(active ? Color(hex: "#0F0A1F") : .white.opacity(0.85))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.08))
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        Divider().overlay(Color.white.opacity(0.12))

                        HStack {
                            Label("Cao độ giọng (Pitch)", systemImage: "tuningfork")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                            Spacer()
                            Text(String(format: "%+.1f bán âm", audioEngine.pitchCents / 100.0))
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(themeStore.secondaryColor)
                        }
                        Slider(value: $audioEngine.pitchCents, in: -600...600, step: 25)
                            .tint(themeStore.secondaryColor)
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                    // 3. 8D Spatial Orbit ("Tự quay đĩa") & Reverb
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Tự quay đĩa 8D Không Gian", systemImage: "gyroscope")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(audioEngine.spatialOrbitRPM < 0.1 ? "Tắt" : String(format: "%.0f vòng/phút", audioEngine.spatialOrbitRPM))
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(themeStore.primaryColor)
                        }

                        Slider(value: $audioEngine.spatialOrbitRPM, in: 0...12, step: 0.5)
                            .tint(themeStore.primaryColor)

                        Text(audioEngine.spatialOrbitRPM < 0.1
                             ? "Kéo thanh trượt để âm thanh xoay vòng 360° quanh tai nghe."
                             : String(format: "Một vòng quay âm thanh trong %.0f giây · Kéo về 0 để tắt.", 60.0 / max(0.5, audioEngine.spatialOrbitRPM)))
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.60))

                        Divider().overlay(Color.white.opacity(0.12))

                        HStack {
                            Label("Độ vang thính phòng (Reverb)", systemImage: "sparkles")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                            Spacer()
                            Text("\(Int(audioEngine.reverbMix))%")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(themeStore.secondaryColor)
                        }
                        Slider(value: $audioEngine.reverbMix, in: 0...85, step: 1)
                            .tint(themeStore.secondaryColor)
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                    // 4. 10-Band Graphic Equalizer
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Equalizer 10 Dải Tần", systemImage: "slider.vertical.3")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(EQPreset.allPresets.first(where: { $0.id == audioEngine.selectedEQPresetID })?.name ?? "Tùy chỉnh")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(themeStore.primaryColor)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(EQPreset.allPresets) { preset in
                                    let active = (audioEngine.selectedEQPresetID == preset.id)
                                    Button {
                                        Haptics.light()
                                        audioEngine.selectEQPreset(preset)
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: preset.icon)
                                                .font(.system(size: 11))
                                            Text(preset.name)
                                                .font(.system(size: 12, weight: .semibold))
                                        }
                                        .foregroundStyle(active ? Color(hex: "#0F0A1F") : .white.opacity(0.85))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(
                                            Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.08))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        // 10 Interactive Vertical Band Sliders
                        HStack(alignment: .center, spacing: 6) {
                            ForEach(0..<10, id: \.self) { bandIdx in
                                VStack(spacing: 6) {
                                    Text(String(format: "%+.0f", audioEngine.eqGains[bandIdx]))
                                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.7))

                                    VerticalBandBar(
                                        gain: Binding(
                                            get: { audioEngine.eqGains[bandIdx] },
                                            set: { newVal in
                                                audioEngine.selectedEQPresetID = "custom"
                                                audioEngine.eqGains[bandIdx] = newVal
                                            }
                                        ),
                                        accentColor: themeStore.primaryColor
                                    )
                                    .frame(height: 116)

                                    Text(EQPreset.frequencyLabels[bandIdx])
                                        .font(.system(size: 9, weight: .semibold))
                                        .foregroundStyle(.white.opacity(0.55))
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                    // 5. Loudness Normalization ("Cân âm lượng")
                    Toggle(isOn: $audioEngine.loudnessNormalization) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Cân âm lượng thông minh")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Giảm chói bài quá lớn, giữ nguyên chất lượng tệp gốc.")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.60))
                        }
                    }
                    .tint(themeStore.primaryColor)
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                    // Bottom Reset & Done Buttons
                    HStack(spacing: 12) {
                        Button {
                            Haptics.medium()
                            audioEngine.resetSoundFX()
                        } label: {
                            Label("Khôi phục tiếng", systemImage: "arrow.counterclockwise")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, showShadow: false)
                        }
                        .buttonStyle(.plain)

                        Button {
                            Haptics.light()
                            dismiss()
                        } label: {
                            Text("Xong")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(Color(hex: "#0F0A1F"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [themeStore.primaryColor, Color(hex: "#F9A8D4")],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
    }

    private func quickFXChip(id: String?, title: String, icon: String) -> some View {
        let active = (audioEngine.activeQuickFXName == id)
        return Button {
            Haptics.medium()
            audioEngine.applyQuickFXMode(id)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundStyle(active ? Color(hex: "#0F0A1F") : .white.opacity(0.9))
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .background(
                Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.09))
            )
        }
        .buttonStyle(.plain)
    }
}

private struct VerticalBandBar: View {
    @Binding var gain: Float
    let accentColor: Color

    var body: some View {
        GeometryReader { geo in
            let h = max(1, geo.size.height)
            let normalized = CGFloat((gain + 12.0) / 24.0) // 0 ... 1
            let yPos = h * (1.0 - normalized)

            ZStack {
                Capsule()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 6)

                // Zero center tick
                Rectangle()
                    .fill(Color.white.opacity(0.28))
                    .frame(width: 12, height: 1)

                // Active fill from center
                let mid = h * 0.5
                let barHeight = abs(mid - yPos)
                Capsule()
                    .fill(accentColor)
                    .frame(width: 6, height: max(4, barHeight))
                    .position(x: geo.size.width * 0.5, y: (mid + yPos) * 0.5)

                Circle()
                    .fill(Color.white)
                    .frame(width: 14, height: 14)
                    .shadow(color: accentColor, radius: 4)
                    .position(x: geo.size.width * 0.5, y: min(h, max(0, yPos)))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { val in
                        let pct = Float(1.0 - min(1.0, max(0.0, val.location.y / h)))
                        gain = (pct * 24.0) - 12.0
                    }
            )
        }
    }
}

// MARK: - 5-Channel Ambient Soundscape Mixer Sheet
struct AmbientSoundscapeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#0E091E").ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Hòa Âm Không Gian Chill")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Pha tiếng mưa, đĩa than, sóng biển hòa quyện dưới bài hát")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        Spacer()
                        Button("Tắt hết") {
                            Haptics.light()
                            audioEngine.stopAllAmbientChannels()
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(themeStore.primaryColor)
                    }

                    ForEach(AmbientSoundChannel.allCases) { ch in
                        let vol = audioEngine.ambientVolumes[ch] ?? 0.0
                        VStack(spacing: 8) {
                            HStack {
                                Image(systemName: ch.icon)
                                    .foregroundStyle(vol > 0.01 ? themeStore.primaryColor : .white.opacity(0.65))
                                    .frame(width: 24)
                                Text(ch.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(Int(vol * 100))%")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(vol > 0.01 ? themeStore.primaryColor : .white.opacity(0.45))
                            }
                            Slider(
                                value: Binding(
                                    get: { audioEngine.ambientVolumes[ch] ?? 0.0 },
                                    set: { audioEngine.setAmbientVolume($0, for: ch) }
                                ),
                                in: 0...1
                            )
                            .tint(themeStore.primaryColor)
                        }
                        .padding(14)
                        .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, isHighlighted: vol > 0.02, showShadow: false)
                    }
                }
                .padding(20)
            }
        }
    }
}

// MARK: - Playback Queue Sheet ("Hàng đợi")
struct PlaybackQueueModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#0D091D").ignoresSafeArea()

            VStack(spacing: 12) {
                HStack {
                    Text("Hàng đợi · \(audioEngine.queue.count) bài")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white.opacity(0.75))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.white.opacity(0.10)))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(Array(audioEngine.queue.enumerated()), id: \.element.id) { idx, track in
                            let isCurrent = (audioEngine.currentTrack?.id == track.id)
                            Button {
                                Haptics.light()
                                audioEngine.currentIndex = idx
                                audioEngine.playTrack(track, in: audioEngine.queue)
                            } label: {
                                HStack(spacing: 12) {
                                    TrackArtworkView(track: track, size: 46, cornerRadius: 12)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(track.title)
                                            .font(.system(size: 15, weight: isCurrent ? .bold : .semibold))
                                            .foregroundStyle(isCurrent ? themeStore.primaryColor : .white)
                                            .lineLimit(1)
                                        Text(track.artist)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.62))
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    if isCurrent {
                                        EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor)
                                    }
                                    Text(TimeFormat.mmss(track.duration))
                                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.60))
                                }
                                .padding(10)
                                .liquidGlass(
                                    cornerRadius: 16,
                                    tint: themeStore.primaryColor,
                                    isHighlighted: isCurrent,
                                    showShadow: false
                                )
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

// MARK: - Track Options Sheet (Upgraded from 00:41)
struct TrackOptionsModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    let track: Track
    let onAddToPlaylist: () -> Void
    let onEditTrack: () -> Void

    var body: some View {
        ZStack {
            Color(hex: "#100B22").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    TrackArtworkView(track: track, size: 52, cornerRadius: 14)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(track.title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(track.artist)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.65))
                    }
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white.opacity(0.75))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }

                if track.isStarterTrack {
                    optionRow(icon: "plus.square.on.square", title: "Lưu vào thư viện cá nhân") {
                        libraryStore.saveStarterTrackToUserLibrary(track)
                        Haptics.success()
                        dismiss()
                    }
                }

                optionRow(icon: "text.badge.plus", title: "Thêm vào Playlist") {
                    onAddToPlaylist()
                }

                optionRow(
                    icon: libraryStore.isTrackFavorite(track.id) ? "heart.slash.fill" : "heart.fill",
                    title: libraryStore.isTrackFavorite(track.id) ? "Bỏ khỏi Yêu thích" : "Thêm vào Yêu thích"
                ) {
                    libraryStore.toggleFavorite(track)
                    dismiss()
                }

                optionRow(icon: "text.line.first.and.arrowtriangle.forward", title: "Phát tiếp theo trong hàng đợi") {
                    audioEngine.addToQueueNext(track)
                    Haptics.success()
                    dismiss()
                }

                optionRow(icon: "quote.bubble.fill", title: "Chỉnh sửa thông tin, ảnh bìa & lời LRC") {
                    onEditTrack()
                }

                Text("Khi yêu thích hoặc chỉnh sửa, bài hát được đồng bộ ngay trong thư viện CrabMusic.")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.50))
                    .padding(.top, 4)

                Spacer()
            }
            .padding(22)
        }
    }

    private func optionRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(themeStore.primaryColor)
                    .frame(width: 28)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
            }
            .padding(14)
            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Add Track To Playlist Sheet
struct AddTrackToPlaylistSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    let track: Track

    @State private var newPlaylistName: String = ""

    var body: some View {
        ZStack {
            Color(hex: "#0F0A1F").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Thêm vào Playlist")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button("Xong") { dismiss() }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(themeStore.primaryColor)
                }

                HStack(spacing: 10) {
                    TextField("Tạo playlist mới nhanh...", text: $newPlaylistName)
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))
                    Button {
                        guard !newPlaylistName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        let pl = libraryStore.createPlaylist(name: newPlaylistName, accentHex: themeStore.activeTheme.primaryHex)
                        libraryStore.toggleTrack(track.id, in: pl.id)
                        newPlaylistName = ""
                        Haptics.success()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .frame(width: 44, height: 44)
                            .background(RoundedRectangle(cornerRadius: 14).fill(themeStore.primaryColor))
                    }
                }

                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(libraryStore.playlists) { pl in
                            let contains = pl.trackIDs.contains(track.id)
                            Button {
                                Haptics.light()
                                libraryStore.toggleTrack(track.id, in: pl.id)
                            } label: {
                                HStack {
                                    Image(systemName: pl.iconName)
                                        .foregroundStyle(Color(hex: pl.accentHex))
                                    VStack(alignment: .leading) {
                                        Text(pl.name)
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundStyle(.white)
                                        Text("\(pl.trackIDs.count) bài hát")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.6))
                                    }
                                    Spacer()
                                    Image(systemName: contains ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20))
                                        .foregroundStyle(contains ? themeStore.primaryColor : .white.opacity(0.35))
                                }
                                .padding(14)
                                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, isHighlighted: contains, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(22)
        }
    }
}

// MARK: - Edit Track Metadata, Cover Art & Karaoke Lyrics (.LRC)
struct EditTrackAndLyricsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    let track: Track
    @State private var title: String = ""
    @State private var artist: String = ""
    @State private var mood: TrackMood = .lofiChill
    @State private var lyricsText: String = ""
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var pickedUIImage: UIImage? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "#0D091D").ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 16) {
                            if let picked = pickedUIImage {
                                Image(uiImage: picked)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 78, height: 78)
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                            } else {
                                TrackArtworkView(track: track, size: 78, cornerRadius: 18)
                            }

                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label("Đổi ảnh bìa bài hát", systemImage: "photo.on.rectangle.angled")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tên bài hát")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                            TextField("Tên bài hát", text: $title)
                                .foregroundStyle(.white)
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ca sĩ / Tác giả")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                            TextField("Ca sĩ", text: $artist)
                                .foregroundStyle(.white)
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tâm trạng (dùng cho hành tinh Tâm Trạng)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(TrackMood.allCases) { m in
                                        let sel = (mood == m)
                                        Button {
                                            mood = m
                                        } label: {
                                            Label(m.title, systemImage: m.icon)
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundStyle(sel ? Color(hex: "#0F0A1F") : .white)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Capsule().fill(sel ? Color(hex: m.primaryHex) : Color.white.opacity(0.09)))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Lời bài hát Karaoke (hỗ trợ [00:12.00] LRC hoặc lời thường)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                            TextEditor(text: $lyricsText)
                                .scrollContentBackground(.hidden)
                                .foregroundStyle(.white)
                                .font(.system(size: 14, design: .monospaced))
                                .frame(minHeight: 190)
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.08)))
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Chỉnh sửa bài hát")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                        .foregroundStyle(.white.opacity(0.8))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        libraryStore.updateTrackMetadata(
                            trackID: track.id,
                            title: title.isEmpty ? track.title : title,
                            artist: artist.isEmpty ? track.artist : artist,
                            mood: mood,
                            lyricsLRC: lyricsText,
                            newArtworkImage: pickedUIImage
                        )
                        Haptics.success()
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(themeStore.primaryColor)
                }
            }
            .onAppear {
                title = track.title
                artist = track.artist
                mood = track.mood
                lyricsText = track.lyricsLRC
            }
            .onChange(of: selectedPhotoItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        pickedUIImage = img
                    }
                }
            }
        }
    }
}
