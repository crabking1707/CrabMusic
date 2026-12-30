import SwiftUI

// MARK: - 5 Distinct Subaru Bottom Prism Dock Tabs (Completely Different from Sample Video!)
enum SubaruDockTab: String, CaseIterable, Identifiable {
    case discover = "Khám phá"
    case studio = "Phòng thu"
    case addMusic = "Nhập nhạc"
    case vault = "Bộ sưu tập"
    case galaxy = "Thiên hà"

    var id: String { rawValue }

    // 100% iOS 15.8.7 (SF Symbols 3) & iOS 18.7.2 Compatible Icons
    var icon: String {
        switch self {
        case .discover: return "sparkles"
        case .studio: return "slider.horizontal.3"
        case .addMusic: return "plus.circle.fill"
        case .vault: return "rectangle.stack.fill"
        case .galaxy: return "moon.stars.fill"
        }
    }
}

struct MainRootView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    @State private var selectedTab: SubaruDockTab = .discover
    @State private var showFullPlayer: Bool = false
    @State private var showStandbyClock: Bool = false
    @State private var showWallpaperStudio: Bool = false
    @State private var showLibraryHub: Bool = false
    @State private var miniHeartTrigger: Int = 0

    @Namespace private var dockNamespace

    var body: some View {
        ZStack {
            // 1. Hardware-Decoded Live Animated Anime Girl MP4 Video / 60fps Shader Wallpaper
            LiveBackgroundView(
                bassLevel: audioEngine.bassLevel,
                midLevel: audioEngine.midLevel,
                isPlaying: audioEngine.isPlaying
            )

            // 2. Main Foreground Stage
            VStack(spacing: 6) {
                // Top Subaru × Crabking Holographic Crown Bar
                topSubaruCrownBar
                    .padding(.horizontal, 16)
                    .padding(.top, 4)

                // Active Screen Content
                ZStack {
                    switch selectedTab {
                    case .discover:
                        HomeLibraryTabView(
                            onSwitchToImportTab: { withAnimation { selectedTab = .addMusic } },
                            onOpenFullPlayer: { showFullPlayer = true },
                            onOpenWallpaperStudio: { showWallpaperStudio = true }
                        )
                    case .studio:
                        SoundStudioTabView(isEmbeddedInTab: true)
                    case .addMusic:
                        ImportMusicTabView()
                    case .vault:
                        PlaylistTabView()
                    case .galaxy:
                        CosmicOrbitAccountTabView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // 3. Bottom Stacked Morphing Audio Island + Floating 5-Icon Holographic Prism Dock
            VStack(spacing: 8) {
                Spacer()

                morphingAudioIslandMiniPlayer
                    .padding(.horizontal, 14)

                floatingBottomPrismDock
                    .padding(.horizontal, 12)
                    .padding(.bottom, DeviceMetrics.dockBottomSpacing)
            }
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $showFullPlayer) {
            NowPlayingFullView()
        }
        .fullScreenCover(isPresented: $showStandbyClock) {
            StandbyClockFullView()
        }
        .sheet(isPresented: $showWallpaperStudio) {
            LiveWallpaperStudioSheet()
                .adaptiveSheetDetents(allowMedium: false)
        }
        .sheet(isPresented: $showLibraryHub) {
            LibraryHubModalView()
                .adaptiveSheetDetents(allowMedium: false)
        }
        .onAppear {
            if audioEngine.currentTrack == nil, let first = libraryStore.allTracks.first {
                audioEngine.queue = libraryStore.allTracks
                audioEngine.currentTrack = first
                audioEngine.duration = first.duration
            }
        }
    }

    // MARK: - Top Subaru × Crabking Holographic Crown Bar
    private var topSubaruCrownBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(themeStore.accentGradient)
                        .frame(width: 32, height: 32)
                        .rotationEffect(.degrees(12))
                    Image(systemName: themeStore.brandEmblem.symbol)
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(Color(hex: "#090D1A"))
                }

                VStack(alignment: .leading, spacing: 0) {
                    Text(AppConstants.appName)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    HStack(spacing: 3) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 8))
                            .foregroundColor(Color(hex: "#FDE047"))
                        Text("BY CRABKING")
                            .font(.system(size: 8.5, weight: .heavy, design: .rounded))
                            .tracking(0.7)
                            .foregroundColor(Color(hex: "#FDE047"))
                    }
                }
            }

            Spacer()

            // 1-Tap Quick Anime Video Switcher Pill
            Button {
                Haptics.medium()
                themeStore.cycleNextVideoScene()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "film.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(hex: "#4ADE80"))
                    Text("Anime")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
            }
            .buttonStyle(.plain)

            // Wallpaper Gallery Button
            LiquidGlassCircleButton(icon: "sparkles.tv.fill", size: 35, tint: themeStore.primaryColor) {
                showWallpaperStudio = true
            }

            // StandBy Nightstand Clock Button
            LiquidGlassCircleButton(icon: "clock.fill", size: 35, tint: themeStore.primaryColor) {
                showStandbyClock = true
            }

            // Command Vault & Backup Settings
            LiquidGlassCircleButton(icon: "gearshape.fill", size: 35, tint: themeStore.primaryColor) {
                showLibraryHub = true
            }
        }
    }

    // MARK: - Morphing Holographic Audio Island Mini-Player (Shows Live Karaoke Lyric Line!)
    private var morphingAudioIslandMiniPlayer: some View {
        let track = audioEngine.currentTrack ?? libraryStore.allTracks.first
        let isFav = track.map { libraryStore.isTrackFavorite($0.id) } ?? false
        let progress = audioEngine.duration > 0 ? min(1.0, max(0.0, audioEngine.currentTime / audioEngine.duration)) : 0.0
        let liveLyric = audioEngine.isPlaying
            ? LyricLine.activeLineText(lrc: track?.lyricsLRC ?? "", currentTime: audioEngine.currentTime, duration: audioEngine.duration)
            : nil

        return ZStack(alignment: .bottom) {
            HStack(spacing: 10) {
                Button {
                    Haptics.light()
                    showFullPlayer = true
                } label: {
                    HStack(spacing: 10) {
                        TrackArtworkView(track: track, size: 42, cornerRadius: 12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(themeStore.primaryColor.opacity(0.65), lineWidth: 1)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 5) {
                                Text(track?.title ?? "Subaru Horizon")
                                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .lineLimit(1)

                                if audioEngine.isPlaying {
                                    EqualizerMiniBars(isPlaying: true, color: themeStore.primaryColor, barCount: 3, height: 10)
                                }
                            }

                            Text(liveLyric ?? (track?.artist ?? AppConstants.authorCredit))
                                .font(.system(size: 11, weight: liveLyric != nil ? .semibold : .regular))
                                .foregroundColor(liveLyric != nil ? themeStore.primaryColor : .white.opacity(0.68))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 2)
                    }
                }
                .buttonStyle(.plain)

                ZStack {
                    HeartParticleBurstView(
                        triggerCount: miniHeartTrigger,
                        style: themeStore.heartBurstStyle,
                        primaryColor: themeStore.primaryColor
                    )
                    Button {
                        guard let t = track else { return }
                        let becomingFav = !isFav
                        libraryStore.toggleFavorite(t)
                        if becomingFav {
                            miniHeartTrigger += 1
                            Haptics.medium()
                        } else {
                            Haptics.light()
                        }
                    } label: {
                        Image(systemName: isFav ? "heart.fill" : "heart")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(isFav ? Color(hex: "#F472B6") : .white.opacity(0.8))
                            .frame(width: 30, height: 32)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    Haptics.medium()
                    if audioEngine.currentTrack == nil, let first = track {
                        audioEngine.playTrack(first, in: libraryStore.allTracks)
                    } else {
                        audioEngine.togglePlayPause()
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(themeStore.accentGradient)
                            .frame(width: 36, height: 36)
                            .rotationEffect(.degrees(45))

                        Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 14, weight: .black))
                            .foregroundColor(Color(hex: "#090D1A"))
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 2)

                Button {
                    Haptics.light()
                    audioEngine.playNext(userInitiated: true)
                } label: {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                        .frame(width: 28, height: 32)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)

            // Bottom Laser Progress Bar
            GeometryReader { geo in
                VStack {
                    Spacer()
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.10)).frame(height: 2.2)
                        Capsule()
                            .fill(themeStore.accentGradient)
                            .frame(width: max(6, geo.size.width * CGFloat(progress)), height: 2.2)
                    }
                }
            }
            .padding(.horizontal, 14)
            .allowsHitTesting(false)
        }
        .frame(height: 56)
        .liquidGlass(
            cornerRadius: 20,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            isHighlighted: audioEngine.isPlaying,
            shimmerAngle: motionManager.shimmerAngle
        )
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { val in
                    if val.translation.width < -38 {
                        Haptics.light()
                        audioEngine.playNext(userInitiated: true)
                    } else if val.translation.width > 38 {
                        Haptics.light()
                        audioEngine.playPrevious()
                    } else if val.translation.height < -30 {
                        showFullPlayer = true
                    }
                }
        )
    }

    // MARK: - Distinct Bottom Floating 5-Tab Holographic Prism Dock
    private var floatingBottomPrismDock: some View {
        HStack(spacing: 2) {
            ForEach(SubaruDockTab.allCases) { tab in
                let isSelected = (selectedTab == tab)
                Button {
                    Haptics.soft()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon)
                            .font(.system(size: isSelected ? 16 : 14.5, weight: .bold))
                            .foregroundColor(isSelected ? Color(hex: "#090D1A") : .white.opacity(0.72))

                        Text(tab.rawValue)
                            .font(.system(size: 9.5, weight: isSelected ? .heavy : .medium, design: .rounded))
                            .foregroundColor(isSelected ? Color(hex: "#090D1A") : .white.opacity(0.68))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(
                        ZStack {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(themeStore.accentGradient)
                                    .matchedGeometryEffect(id: "SUBARU_DOCK_PILL", in: dockNamespace)
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .liquidGlass(
            cornerRadius: 22,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            shimmerAngle: motionManager.shimmerAngle
        )
    }
}
