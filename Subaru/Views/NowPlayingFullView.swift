import SwiftUI
import UIKit

// MARK: - Distinct Subaru Cinema Cockpit Now Playing View ("SUBARU · PRISM STAGE")
struct NowPlayingFullView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    enum StageMode: String, CaseIterable, Identifiable {
        case prism3D = "Lăng kính"
        case karaoke = "Karaoke"
        case cinemaVideo = "Video Anime"
        case vinyl = "Đĩa cơ"

        var id: String { rawValue }
        var icon: String {
            switch self {
            case .prism3D: return "sparkles"
            case .karaoke: return "quote.bubble.fill"
            case .cinemaVideo: return "film.fill"
            case .vinyl: return "opticaldisc"
            }
        }
    }

    @State private var stageMode: StageMode = .prism3D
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
        let compact = DeviceMetrics.isCompactPhone

        ZStack {
            // Full-Screen Live Animated Anime Girl Video / Shader Backdrop
            LiveBackgroundView(
                bassLevel: audioEngine.bassLevel,
                midLevel: audioEngine.midLevel,
                isPlaying: audioEngine.isPlaying
            )

            VStack(spacing: compact ? 6 : 10) {
                // 1. Top Holographic HUD Crown
                topStageCrown
                    .padding(.horizontal, 16)
                    .padding(.top, compact ? 6 : 10)

                // 2. 4-Mode Stage Switcher Ribbon
                stageModeRibbon

                Spacer(minLength: 4)

                // 3. Upper Open Visual Stage
                Group {
                    switch stageMode {
                    case .prism3D:
                        SubaruHolographicPrismReactor(
                            track: activeTrack,
                            isPlaying: audioEngine.isPlaying,
                            spectrumBars: audioEngine.spectrumBars,
                            bassLevel: audioEngine.bassLevel,
                            spatialPan: audioEngine.currentSpatialPan,
                            isSpatialActive: audioEngine.spatialOrbitRPM > 0.05,
                            primaryColor: themeStore.primaryColor,
                            secondaryColor: themeStore.secondaryColor,
                            tiltX: motionManager.tiltX,
                            tiltY: motionManager.tiltY,
                            diameter: DeviceMetrics.stageReactorDiameter
                        )

                    case .karaoke:
                        SyncedKaraokeLyricsView(
                            track: activeTrack,
                            currentTime: audioEngine.currentTime,
                            duration: audioEngine.duration,
                            accentColor: themeStore.primaryColor,
                            onSeek: { sec in audioEngine.seek(to: sec) },
                            onEditLyrics: { showEditLyricsMetadataSheet = true }
                        )
                        .padding(.horizontal, 16)

                    case .cinemaVideo:
                        // Pure unobstructed view of the Live Animated Anime Girl Video + live lyric caption!
                        VStack(spacing: 10) {
                            Spacer()
                            if let liveLine = LyricLine.activeLineText(
                                lrc: activeTrack?.lyricsLRC ?? "",
                                currentTime: audioEngine.currentTime,
                                duration: audioEngine.duration
                            ) {
                                Text(liveLine)
                                    .font(.system(size: compact ? 15 : 17, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .shadow(color: .black, radius: 8)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 8)
                                    .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, intensity: .crystalClear, showShadow: false)
                            }

                            Button {
                                Haptics.medium()
                                themeStore.cycleNextVideoScene()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "film.fill")
                                        .font(.system(size: 11))
                                    Text("\(themeStore.activeScene.title) · Chạm đổi Video")
                                        .font(.system(size: 11.5, weight: .bold))
                                }
                                .foregroundColor(.white.opacity(0.92))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .liquidGlass(cornerRadius: 18, tint: themeStore.secondaryColor, intensity: .crystalClear, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 16)

                    case .vinyl:
                        SpinningVinylTurntableView(
                            track: activeTrack,
                            isPlaying: audioEngine.isPlaying,
                            discSize: DeviceMetrics.stageReactorDiameter * 0.90,
                            showTonearm: true,
                            accentColor: themeStore.primaryColor
                        )
                    }
                }

                Spacer(minLength: 4)

                // 4. Floating Lower Frosted Liquid Glass Cockpit Console (Distinct from Melo!)
                floatingCockpitConsole(compact: compact)
                    .padding(.horizontal, 14)
                    .padding(.bottom, compact ? 8 : 14)
            }
        }
        .sheet(isPresented: $showSleepTimerSheet) {
            SleepTimerModalView()
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(isPresented: $showSoundEngineSheet) {
            SoundStudioModalWrapper()
                .adaptiveSheetDetents(allowMedium: false)
        }
        .sheet(isPresented: $showAmbientMixerSheet) {
            AmbientSoundscapeSheet()
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(isPresented: $showQueueSheet) {
            PlaybackQueueModalView()
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(isPresented: $showWallpaperSheet) {
            LiveWallpaperStudioSheet()
                .adaptiveSheetDetents(allowMedium: false)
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
                .adaptiveSheetDetents(allowMedium: true)
            }
        }
        .sheet(isPresented: $showAddToPlaylistSheet) {
            if let track = activeTrack {
                AddTrackToPlaylistSheet(track: track)
                    .adaptiveSheetDetents(allowMedium: true)
            }
        }
        .sheet(isPresented: $showEditLyricsMetadataSheet) {
            if let track = activeTrack {
                EditTrackAndLyricsSheet(track: track)
                    .adaptiveSheetDetents(allowMedium: false)
            }
        }
    }

    private var topStageCrown: some View {
        HStack {
            LiquidGlassCircleButton(icon: "chevron.down", size: 38, tint: themeStore.primaryColor) {
                dismiss()
            }

            Spacer()

            VStack(spacing: 2) {
                CrabkingSignatureBadge(compact: true, primaryColor: themeStore.primaryColor)
                let total = max(1, audioEngine.queue.count)
                let idx = min(total, audioEngine.currentIndex + 1)
                HStack(spacing: 5) {
                    Text("SUBARU STAGE · \(idx)/\(total)")
                    if audioEngine.sleepTimerRemainingSeconds > 0 {
                        Text("· 🌙 \(audioEngine.sleepTimerRemainingSeconds / 60)p")
                            .foregroundColor(themeStore.primaryColor)
                    }
                }
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.68))
            }

            Spacer()

            HStack(spacing: 6) {
                AirPlayRoutePickerButton()
                    .frame(width: 32, height: 32)
                LiquidGlassCircleButton(icon: "ellipsis", size: 38, tint: themeStore.primaryColor) {
                    showTrackActionSheet = true
                }
            }
        }
    }

    private var stageModeRibbon: some View {
        HStack(spacing: 3) {
            ForEach(StageMode.allCases) { mode in
                let selected = (stageMode == mode)
                Button {
                    Haptics.soft()
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                        stageMode = mode
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 10.5, weight: .semibold))
                        Text(mode.rawValue)
                            .font(.system(size: 11.5, weight: selected ? .bold : .medium))
                    }
                    .foregroundColor(selected ? Color(hex: "#090D1A") : .white.opacity(0.75))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6.5)
                    .background(
                        Capsule().fill(selected ? themeStore.primaryColor : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3.5)
        .liquidGlass(cornerRadius: 22, tint: themeStore.primaryColor, intensity: .crystalClear, showShadow: false)
    }

    private func floatingCockpitConsole(compact: Bool) -> some View {
        VStack(spacing: compact ? 11 : 15) {
            // Track Title, Artist, FX Badge & Heart Burst
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(activeTrack?.title ?? "Subaru Horizon")
                            .font(.system(size: compact ? 19 : 21, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)

                        if let fx = audioEngine.activeQuickFXName {
                            Text(fx == "slowed_reverb" ? "SLOWED" : (fx == "nightcore" ? "NIGHTCORE" : "8D FX"))
                                .font(.system(size: 8.5, weight: .black, design: .rounded))
                                .foregroundColor(Color(hex: "#090D1A"))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(themeStore.secondaryColor))
                        }
                    }

                    HStack(spacing: 6) {
                        Text(activeTrack?.artist ?? AppConstants.authorName)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.74))
                            .lineLimit(1)

                        if let mood = activeTrack?.mood {
                            Text("· \(mood.title)")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(Color(hex: mood.primaryHex))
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
                            .font(.system(size: 21, weight: .bold))
                            .foregroundColor(isFav ? Color(hex: "#F472B6") : .white.opacity(0.85))
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Dual-Glow Waveform Scrubber
            InteractiveWaveformScrubber(
                waveform: activeTrack?.waveform ?? [],
                currentTime: audioEngine.currentTime,
                duration: audioEngine.duration,
                primaryColor: themeStore.primaryColor,
                secondaryColor: themeStore.secondaryColor,
                onSeek: { sec in audioEngine.seek(to: sec) }
            )

            // Transport Controls
            HStack(spacing: compact ? 20 : 24) {
                Button {
                    Haptics.light()
                    audioEngine.isShuffleEnabled.toggle()
                } label: {
                    Image(systemName: "shuffle")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(audioEngine.isShuffleEnabled ? themeStore.primaryColor : .white.opacity(0.70))
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)

                Button {
                    Haptics.light()
                    audioEngine.playPrevious()
                } label: {
                    Image(systemName: "backward.end.fill")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)

                // Sculpted Rounded-Diamond Prism Play Button
                Button {
                    Haptics.medium()
                    audioEngine.togglePlayPause()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: compact ? 20 : 23, style: .continuous)
                            .fill(themeStore.accentGradient)
                            .frame(width: compact ? 56 : 64, height: compact ? 56 : 64)
                            .rotationEffect(.degrees(45))
                            .shadow(color: themeStore.glowColor.opacity(0.65), radius: 14, y: 4)

                        Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: compact ? 22 : 25, weight: .black))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .offset(x: audioEngine.isPlaying ? 0 : 2)
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 6)

                Button {
                    Haptics.light()
                    audioEngine.playNext(userInitiated: true)
                } label: {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)

                Button {
                    Haptics.light()
                    let modes = RepeatMode.allCases
                    if let i = modes.firstIndex(of: audioEngine.repeatMode) {
                        audioEngine.repeatMode = modes[(i + 1) % modes.count]
                    }
                } label: {
                    Image(systemName: audioEngine.repeatMode.icon)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(audioEngine.repeatMode == .off ? .white.opacity(0.70) : themeStore.primaryColor)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)
            }

            // 5-Action Studio Strip inside Cockpit
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    cockpitChip(
                        icon: "timer",
                        label: audioEngine.sleepTimerRemainingSeconds > 0 ? "\(audioEngine.sleepTimerRemainingSeconds / 60)p" : "Hẹn giờ",
                        active: audioEngine.sleepTimerRemainingSeconds > 0 || audioEngine.stopAtEndOfCurrentTrack
                    ) { showSleepTimerSheet = true }

                    cockpitChip(
                        icon: "slider.horizontal.3",
                        label: "EQ & 8D",
                        active: audioEngine.playbackSpeed != 1.0 || audioEngine.spatialOrbitRPM > 0
                    ) { showSoundEngineSheet = true }

                    cockpitChip(
                        icon: "cloud.rain.fill",
                        label: activeAmbientCount > 0 ? "Chill (\(activeAmbientCount))" : "Mưa Chill",
                        active: activeAmbientCount > 0
                    ) { showAmbientMixerSheet = true }

                    cockpitChip(
                        icon: "film.fill",
                        label: "Video Nền",
                        active: themeStore.activeScene.bundledVideoName != nil
                    ) { showWallpaperSheet = true }

                    cockpitChip(
                        icon: "music.note.list",
                        label: "Hàng đợi",
                        active: false
                    ) { showQueueSheet = true }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, compact ? 13 : 17)
        .liquidGlass(
            cornerRadius: 30,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            isHighlighted: true,
            shimmerAngle: motionManager.shimmerAngle
        )
    }

    private func cockpitChip(icon: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11.5, weight: .semibold))
                Text(label)
                    .font(.system(size: 11.5, weight: .bold))
            }
            .foregroundColor(active ? Color(hex: "#090D1A") : .white.opacity(0.9))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.10))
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
            if currentTime + 0.18 >= line.time { current = idx }
            else { break }
        }
        return current
    }

    var body: some View {
        let maxH: CGFloat = DeviceMetrics.isCompactPhone ? 210 : 285
        ZStack(alignment: .topTrailing) {
            if lines.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "quote.bubble.fill")
                        .font(.system(size: 32))
                        .foregroundColor(accentColor)
                    Text("Chưa có lời Karaoke cho bài hát này")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Button {
                        Haptics.light()
                        onEditLyrics()
                    } label: {
                        Text("+ Thêm lời bài hát / LRC")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(accentColor))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, maxHeight: maxH)
                .padding(16)
                .liquidGlass(cornerRadius: 24, tint: accentColor, intensity: .crystalClear)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 15) {
                            Spacer().frame(height: 24)
                            ForEach(Array(lines.enumerated()), id: \.element.id) { idx, line in
                                let isActive = (idx == activeIndex)
                                let dist = abs(idx - activeIndex)
                                Button {
                                    Haptics.soft()
                                    onSeek(line.time)
                                } label: {
                                    Text(line.text)
                                        .font(.system(size: isActive ? 19.5 : 15, weight: isActive ? .heavy : .semibold, design: .rounded))
                                        .foregroundColor(isActive ? .white : .white.opacity(max(0.26, 0.65 - Double(dist) * 0.12)))
                                        .shadow(color: isActive ? accentColor : .clear, radius: 10)
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                                .id(idx)
                            }
                            Spacer().frame(height: 44)
                        }
                        .padding(.horizontal, 18)
                    }
                    .onChange(of: activeIndex) { newIdx in
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo(newIdx, anchor: .center)
                        }
                    }
                }
                .frame(maxHeight: maxH)
                .liquidGlass(cornerRadius: 24, tint: accentColor, intensity: .crystalClear)

                Button { onEditLyrics() } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(9)
                        .background(Circle().fill(Color.black.opacity(0.42)))
                }
                .padding(10)
            }
        }
    }
}

// MARK: - Reusable Dedicated DSP Studio Tab & Modal ("Phòng Thu Subaru × Crabking")
struct SoundStudioTabView: View {
    var isEmbeddedInTab: Bool = true
    var onDismiss: (() -> Void)? = nil

    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    private let speedPresets: [Float] = [0.5, 0.85, 1.0, 1.25, 1.5, 2.0]

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Phòng Thu DSP Subaru")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("10-Band EQ · Vòm 8D · Hòa Âm Mưa Lofi · by Crabking")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.66))
                    }
                    Spacer()
                    if let onDismiss = onDismiss {
                        Button { onDismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 32, height: 32)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }
                    }
                }

                // 1. One-Tap Signature FX Modes
                VStack(alignment: .leading, spacing: 10) {
                    Text("BIẾN ÂM CHUYÊN NGHIỆP 1 CHẠM")
                        .font(.system(size: 10.5, weight: .black, design: .rounded))
                        .tracking(1.0)
                        .foregroundColor(themeStore.primaryColor)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            quickFXChip(id: nil, title: "Nguyên bản", icon: "checkmark.circle")
                            quickFXChip(id: "slowed_reverb", title: "Slowed + Reverb", icon: "cloud.moon.fill")
                            quickFXChip(id: "nightcore", title: "Nightcore Anime", icon: "bolt.fill")
                            quickFXChip(id: "cinema_8d", title: "Vòm 8D Cinema", icon: "headphones")
                            quickFXChip(id: "lofi_vinyl", title: "Đĩa Than Mưa Đêm", icon: "opticaldisc")
                        }
                    }
                }
                .padding(14)
                .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                // 2. 10-Band Graphic Equalizer
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Equalizer 10 Dải Tần")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(EQPreset.allPresets.first(where: { $0.id == audioEngine.selectedEQPresetID })?.name ?? "Tùy chỉnh")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(themeStore.primaryColor)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) {
                            ForEach(EQPreset.allPresets) { preset in
                                let active = (audioEngine.selectedEQPresetID == preset.id)
                                Button {
                                    Haptics.light()
                                    audioEngine.selectEQPreset(preset)
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: preset.icon)
                                            .font(.system(size: 10.5))
                                        Text(preset.name)
                                            .font(.system(size: 11.5, weight: .bold))
                                    }
                                    .foregroundColor(active ? Color(hex: "#090D1A") : .white.opacity(0.88))
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.09)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    HStack(alignment: .center, spacing: 5) {
                        ForEach(0..<10, id: \.self) { bandIdx in
                            VStack(spacing: 5) {
                                Text(String(format: "%+.0f", audioEngine.eqGains[bandIdx]))
                                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.72))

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
                                .frame(height: 110)

                                Text(EQPreset.frequencyLabels[bandIdx])
                                    .font(.system(size: 8.5, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.58))
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(15)
                .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                // 3. Speed, Pitch, 8D Orbit & Reverb
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Tốc độ phát")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(String(format: "%.2f×", audioEngine.playbackSpeed))
                            .font(.system(size: 13.5, weight: .bold, design: .monospaced))
                            .foregroundColor(themeStore.primaryColor)
                    }
                    Slider(value: $audioEngine.playbackSpeed, in: 0.5...2.0, step: 0.01)
                        .accentColor(themeStore.primaryColor)

                    HStack(spacing: 6) {
                        ForEach(speedPresets, id: \.self) { sp in
                            let active = abs(audioEngine.playbackSpeed - sp) < 0.02
                            Button {
                                Haptics.light()
                                audioEngine.playbackSpeed = sp
                            } label: {
                                Text(sp == 1.0 ? "1×" : String(format: "%g×", sp))
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(active ? Color(hex: "#090D1A") : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.09)))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Divider().background(Color.white.opacity(0.15))

                    HStack {
                        Text("Cao độ giọng (Pitch)")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(String(format: "%+.1f bán âm", audioEngine.pitchCents / 100.0))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(themeStore.secondaryColor)
                    }
                    Slider(value: $audioEngine.pitchCents, in: -600...600, step: 25)
                        .accentColor(themeStore.secondaryColor)

                    Divider().background(Color.white.opacity(0.15))

                    HStack {
                        Text("Vòm xoay 8D Không Gian")
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(audioEngine.spatialOrbitRPM < 0.1 ? "Tắt" : String(format: "%.0f vòng/phút", audioEngine.spatialOrbitRPM))
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundColor(themeStore.primaryColor)
                    }
                    Slider(value: $audioEngine.spatialOrbitRPM, in: 0...12, step: 0.5)
                        .accentColor(themeStore.primaryColor)

                    HStack {
                        Text("Độ vang Reverb")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(Int(audioEngine.reverbMix))%")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(themeStore.secondaryColor)
                    }
                    Slider(value: $audioEngine.reverbMix, in: 0...85, step: 1)
                        .accentColor(themeStore.secondaryColor)

                    Toggle("Cân âm lượng thông minh", isOn: $audioEngine.loudnessNormalization)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(15)
                .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                // 4. Built-in 5-Channel Ambient Chill Mixer right inside Studio Tab!
                VStack(alignment: .leading, spacing: 11) {
                    HStack {
                        Text("Hòa Âm Môi Trường Chill (5 Kênh)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button("Tắt mưa/hiệu ứng") {
                            Haptics.light()
                            audioEngine.stopAllAmbientChannels()
                        }
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(themeStore.secondaryColor)
                    }

                    ForEach(AmbientSoundChannel.allCases) { ch in
                        let vol = audioEngine.ambientVolumes[ch] ?? 0.0
                        VStack(spacing: 4) {
                            HStack {
                                Image(systemName: ch.icon)
                                    .foregroundColor(vol > 0.01 ? themeStore.primaryColor : .white.opacity(0.6))
                                    .frame(width: 20)
                                Text(ch.title)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(Int(vol * 100))%")
                                    .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(vol > 0.01 ? themeStore.primaryColor : .white.opacity(0.45))
                            }
                            Slider(
                                value: Binding(
                                    get: { audioEngine.ambientVolumes[ch] ?? 0.0 },
                                    set: { audioEngine.setAmbientVolume($0, for: ch) }
                                ),
                                in: 0...1
                            )
                            .accentColor(themeStore.primaryColor)
                        }
                    }
                }
                .padding(15)
                .liquidGlass(cornerRadius: 20, tint: themeStore.secondaryColor, showShadow: false)

                Button {
                    Haptics.medium()
                    audioEngine.resetSoundFX()
                } label: {
                    Text("Khôi phục cấu hình âm thanh gốc")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, showShadow: false)
                }
                .buttonStyle(.plain)

                if isEmbeddedInTab {
                    Spacer().frame(height: DeviceMetrics.contentBottomClearance)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, isEmbeddedInTab ? 6 : 18)
            .padding(.bottom, 20)
        }
    }

    private func quickFXChip(id: String?, title: String, icon: String) -> some View {
        let active = (audioEngine.activeQuickFXName == id)
        return Button {
            Haptics.medium()
            audioEngine.applyQuickFXMode(id)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11.5))
                Text(title)
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundColor(active ? Color(hex: "#090D1A") : .white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8.5)
            .background(Capsule().fill(active ? themeStore.primaryColor : Color.white.opacity(0.10)))
        }
        .buttonStyle(.plain)
    }
}

struct SoundStudioModalWrapper: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            SoundStudioTabView(isEmbeddedInTab: false, onDismiss: { dismiss() })
        }
    }
}

private struct VerticalBandBar: View {
    @Binding var gain: Float
    let accentColor: Color

    var body: some View {
        GeometryReader { geo in
            let h = max(1, geo.size.height)
            let normalized = CGFloat((gain + 12.0) / 24.0)
            let yPos = h * (1.0 - normalized)

            ZStack {
                Capsule().fill(Color.white.opacity(0.14)).frame(width: 5.5)
                Rectangle().fill(Color.white.opacity(0.28)).frame(width: 11, height: 1)

                let mid = h * 0.5
                Capsule()
                    .fill(accentColor)
                    .frame(width: 5.5, height: max(4, abs(mid - yPos)))
                    .position(x: geo.size.width * 0.5, y: (mid + yPos) * 0.5)

                Circle()
                    .fill(Color.white)
                    .frame(width: 13, height: 13)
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

// MARK: - Sleep Timer Modal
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
            Color(hex: "#090D1A").ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    HStack {
                        Text("Hẹn giờ ngủ Subaru")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(.white.opacity(0.75))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color.white.opacity(0.1)))
                        }
                    }

                    VStack(spacing: 4) {
                        Text(predictedStopTimeText)
                            .font(.system(size: 36, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text(audioEngine.sleepTimerRemainingSeconds > 0
                             ? "Còn \(audioEngine.sleepTimerRemainingSeconds / 60)p \(audioEngine.sleepTimerRemainingSeconds % 60)s"
                             : "Êm ái giảm dần âm lượng 15 giây cuối")
                            .font(.system(size: 12))
                            .foregroundColor(themeStore.primaryColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, isHighlighted: true, showShadow: false)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(presets, id: \.self) { mins in
                            let chosen = (selectedMinutes == mins && customMinutesText.isEmpty)
                            Button {
                                Haptics.light()
                                customMinutesText = ""
                                selectedMinutes = mins
                            } label: {
                                VStack(spacing: 2) {
                                    Text("\(mins)").font(.system(size: 19, weight: .bold))
                                    Text("phút").font(.system(size: 11)).opacity(0.7)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, isHighlighted: chosen, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Toggle("Dừng ngay khi hết bài hiện tại", isOn: $audioEngine.stopAtEndOfCurrentTrack)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(13)
                        .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)

                    HStack(spacing: 10) {
                        TextField("Số phút khác...", text: $customMinutesText)
                            .keyboardType(.numberPad)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))

                        if audioEngine.sleepTimerRemainingSeconds > 0 {
                            Button("Hủy") {
                                audioEngine.cancelSleepTimer()
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Capsule().fill(Color.red.opacity(0.75)))
                        }

                        Button {
                            let mins = Int(customMinutesText) ?? selectedMinutes
                            audioEngine.startSleepTimer(minutes: max(1, mins))
                            Haptics.success()
                            dismiss()
                        } label: {
                            Text("Bắt đầu")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color(hex: "#090D1A"))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Capsule().fill(themeStore.accentGradient))
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}

struct AmbientSoundscapeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Hòa Âm Môi Trường Chill")
                            .font(.system(size: 19, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button("Tắt hết") {
                            audioEngine.stopAllAmbientChannels()
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(themeStore.primaryColor)
                    }

                    ForEach(AmbientSoundChannel.allCases) { ch in
                        let vol = audioEngine.ambientVolumes[ch] ?? 0.0
                        VStack(spacing: 6) {
                            HStack {
                                Image(systemName: ch.icon)
                                    .foregroundColor(vol > 0.01 ? themeStore.primaryColor : .white.opacity(0.6))
                                Text(ch.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(Int(vol * 100))%")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(themeStore.primaryColor)
                            }
                            Slider(
                                value: Binding(
                                    get: { audioEngine.ambientVolumes[ch] ?? 0.0 },
                                    set: { audioEngine.setAmbientVolume($0, for: ch) }
                                ),
                                in: 0...1
                            )
                            .accentColor(themeStore.primaryColor)
                        }
                        .padding(13)
                        .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, isHighlighted: vol > 0.02, showShadow: false)
                    }
                }
                .padding(20)
            }
        }
    }
}

struct PlaybackQueueModalView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(spacing: 12) {
                HStack {
                    Text("Hàng đợi · \(audioEngine.queue.count) bài")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.75))
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)

                ScrollView {
                    VStack(spacing: 9) {
                        ForEach(Array(audioEngine.queue.enumerated()), id: \.element.id) { idx, track in
                            let isCurrent = (audioEngine.currentTrack?.id == track.id)
                            Button {
                                Haptics.light()
                                audioEngine.currentIndex = idx
                                audioEngine.playTrack(track, in: audioEngine.queue)
                            } label: {
                                HStack(spacing: 11) {
                                    TrackArtworkView(track: track, size: 44, cornerRadius: 11)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(track.title)
                                            .font(.system(size: 14.5, weight: .bold))
                                            .foregroundColor(isCurrent ? themeStore.primaryColor : .white)
                                            .lineLimit(1)
                                        Text(track.artist)
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.white.opacity(0.62))
                                    }
                                    Spacer()
                                    if isCurrent {
                                        EqualizerMiniBars(isPlaying: audioEngine.isPlaying, color: themeStore.primaryColor)
                                    }
                                    Text(TimeFormat.mmss(track.duration))
                                        .font(.system(size: 11.5, design: .monospaced))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                .padding(10)
                                .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, isHighlighted: isCurrent, showShadow: false)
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
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    TrackArtworkView(track: track, size: 50, cornerRadius: 13)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(track.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(track.artist)
                            .font(.system(size: 12.5))
                            .foregroundColor(.white.opacity(0.65))
                    }
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.75))
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }

                if track.isStarterTrack {
                    optionRow(icon: "plus.square.on.square", title: "Lưu vào kho nhạc cá nhân") {
                        libraryStore.saveStarterTrackToUserLibrary(track)
                        Haptics.success()
                        dismiss()
                    }
                }
                optionRow(icon: "text.badge.plus", title: "Thêm vào Bộ sưu tập Playlist") {
                    onAddToPlaylist()
                }
                optionRow(
                    icon: libraryStore.isTrackFavorite(track.id) ? "heart.slash.fill" : "heart.fill",
                    title: libraryStore.isTrackFavorite(track.id) ? "Bỏ khỏi Yêu thích" : "Thả tim Yêu thích"
                ) {
                    libraryStore.toggleFavorite(track)
                    dismiss()
                }
                optionRow(icon: "play.circle.fill", title: "Phát kế tiếp trong hàng đợi") {
                    audioEngine.addToQueueNext(track)
                    Haptics.success()
                    dismiss()
                }
                optionRow(icon: "quote.bubble.fill", title: "Sửa tên, ảnh bìa & lời Karaoke LRC") {
                    onEditTrack()
                }
                if !track.isStarterTrack {
                    optionRow(icon: "trash.fill", title: "Xóa bài hát khỏi thiết bị") {
                        libraryStore.deleteUserTrack(track)
                        dismiss()
                    }
                }
                Spacer()
            }
            .padding(20)
        }
    }

    private func optionRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(themeStore.primaryColor)
                    .frame(width: 26)
                Text(title)
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(13)
            .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)
        }
        .buttonStyle(.plain)
    }
}

struct AddTrackToPlaylistSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore
    let track: Track
    @State private var newPlaylistName: String = ""

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Thêm vào Bộ sưu tập")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button("Xong") { dismiss() }
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(themeStore.primaryColor)
                }

                HStack(spacing: 8) {
                    TextField("Tên bộ sưu tập mới...", text: $newPlaylistName)
                        .foregroundColor(.white)
                        .padding(11)
                        .background(RoundedRectangle(cornerRadius: 13).fill(Color.white.opacity(0.08)))
                    Button {
                        guard !newPlaylistName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        let pl = libraryStore.createPlaylist(name: newPlaylistName, accentHex: themeStore.activeTheme.primaryHex)
                        libraryStore.toggleTrack(track.id, in: pl.id)
                        newPlaylistName = ""
                        Haptics.success()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .frame(width: 42, height: 42)
                            .background(RoundedRectangle(cornerRadius: 13).fill(themeStore.primaryColor))
                    }
                }

                ScrollView {
                    VStack(spacing: 9) {
                        ForEach(libraryStore.playlists) { pl in
                            let contains = pl.trackIDs.contains(track.id)
                            Button {
                                Haptics.light()
                                libraryStore.toggleTrack(track.id, in: pl.id)
                            } label: {
                                HStack {
                                    Image(systemName: pl.iconName)
                                        .foregroundColor(Color(hex: pl.accentHex))
                                    VStack(alignment: .leading) {
                                        Text(pl.name)
                                            .font(.system(size: 14.5, weight: .bold))
                                            .foregroundColor(.white)
                                        Text("\(pl.trackIDs.count) bài")
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    Spacer()
                                    Image(systemName: contains ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 19))
                                        .foregroundColor(contains ? themeStore.primaryColor : .white.opacity(0.35))
                                }
                                .padding(13)
                                .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, isHighlighted: contains, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(20)
        }
    }
}

// MARK: - iOS 15.0+ Compatible Edit Track & Karaoke Lyrics Sheet (NavigationView + PHPicker)
struct EditTrackAndLyricsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    let track: Track
    @State private var title: String = ""
    @State private var artist: String = ""
    @State private var mood: TrackMood = .lofiChill
    @State private var lyricsText: String = ""
    @State private var showPhotoPicker: Bool = false
    @State private var pickedUIImage: UIImage? = nil

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#090D1A").ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        HStack(spacing: 14) {
                            if let picked = pickedUIImage {
                                Image(uiImage: picked)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 74, height: 74)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            } else {
                                TrackArtworkView(track: track, size: 74, cornerRadius: 16)
                            }

                            Button {
                                showPhotoPicker = true
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                    Text("Đổi ảnh bìa từ Thư viện")
                                }
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Tên bài hát")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            TextField("Tên bài hát", text: $title)
                                .foregroundColor(.white)
                                .padding(11)
                                .background(RoundedRectangle(cornerRadius: 13).fill(Color.white.opacity(0.08)))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ca sĩ / Tác giả")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            TextField("Ca sĩ", text: $artist)
                                .foregroundColor(.white)
                                .padding(11)
                                .background(RoundedRectangle(cornerRadius: 13).fill(Color.white.opacity(0.08)))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Nhóm tâm trạng")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(TrackMood.allCases) { m in
                                        let sel = (mood == m)
                                        Button { mood = m } label: {
                                            HStack(spacing: 4) {
                                                Image(systemName: m.icon)
                                                Text(m.title)
                                            }
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(sel ? Color(hex: "#090D1A") : .white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7.5)
                                            .background(Capsule().fill(sel ? Color(hex: m.primaryHex) : Color.white.opacity(0.09)))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Lời Karaoke (định dạng [00:12.00] LRC hoặc lời thường)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            TextEditor(text: $lyricsText)
                                .adaptiveClearTextEditor()
                                .foregroundColor(.white)
                                .font(.system(size: 13.5, design: .monospaced))
                                .frame(minHeight: 180)
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.08)))
                        }
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Chỉnh sửa bài hát")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                        .foregroundColor(.white.opacity(0.8))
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
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(themeStore.primaryColor)
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .sheet(isPresented: $showPhotoPicker) {
            SystemPhotoVideoPicker(filter: .images, onPickedImage: { img in
                pickedUIImage = img
            })
        }
        .onAppear {
            title = track.title
            artist = track.artist
            mood = track.mood
            lyricsText = track.lyricsLRC
        }
    }
}
