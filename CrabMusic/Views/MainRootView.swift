import SwiftUI

// MARK: - Main Navigation Tabs
enum AppMainTab: String, CaseIterable, Identifiable {
    case library = "Thư viện"
    case addMusic = "Thêm bài"
    case playlist = "Playlist"
    case orbit = "Vũ trụ"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .library: return "books.vertical.fill"
        case .addMusic: return "plus.circle.fill"
        case .playlist: return "music.note.list"
        case .orbit: return "sparkles"
        }
    }
}

// MARK: - Root Shell with Live Animated Background, Liquid Glass Top Pill Nav & Floating Mini-Player
struct MainRootView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    @State private var selectedTab: AppMainTab = .library
    @State private var showFullPlayer: Bool = false
    @State private var showStandbyClock: Bool = false
    @State private var showWallpaperStudio: Bool = false
    @State private var showLibraryHub: Bool = false
    @State private var showAmbientMixer: Bool = false
    @State private var miniHeartTrigger: Int = 0

    @Namespace private var navAnimation

    var body: some View {
        ZStack {
            // 1. Always-On 60fps Live Animated Background (Anime Girl / Lofi / Dreamy / Dramatic / Video)
            LiveBackgroundView(
                bassLevel: audioEngine.bassLevel,
                midLevel: audioEngine.midLevel,
                isPlaying: audioEngine.isPlaying
            )

            // 2. Main Foreground Content
            VStack(spacing: 8) {
                // Top Brand & Quick Studio Buttons Row
                topBrandAndUtilitiesHeader
                    .padding(.horizontal, 18)
                    .padding(.top, 4)

                // Floating Liquid Glass Segmented Pill Bar (Matching & Upgrading Melo Navbar)
                floatingLiquidGlassTabPill
                    .padding(.horizontal, 16)

                // Active Tab Screen
                ZStack {
                    switch selectedTab {
                    case .library:
                        HomeLibraryTabView(
                            onSwitchToImportTab: { withAnimation { selectedTab = .addMusic } },
                            onOpenFullPlayer: { showFullPlayer = true },
                            onOpenAmbientMixer: { showAmbientMixer = true }
                        )
                    case .addMusic:
                        ImportMusicTabView()
                    case .playlist:
                        PlaylistTabView()
                    case .orbit:
                        CosmicOrbitAccountTabView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // 3. Floating Liquid Glass Mini-Player Pill at Bottom
            VStack {
                Spacer()
                floatingMiniPlayerPill
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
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
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showLibraryHub) {
            LibraryHubModalView()
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showAmbientMixer) {
            AmbientSoundscapeSheet()
                .presentationDetents([.medium, .large])
        }
        .onAppear {
            // Prepare initial queue silently so tapping Play works immediately
            if audioEngine.currentTrack == nil, let first = libraryStore.allTracks.first {
                audioEngine.queue = libraryStore.allTracks
                audioEngine.currentTrack = first
                audioEngine.duration = first.duration
            }
        }
    }

    // MARK: - Top Brand Header + Quick Studio Buttons
    private var topBrandAndUtilitiesHeader: some View {
        HStack(spacing: 10) {
            // Brand Logo + Dancing Bars
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(themeStore.accentGradient)
                        .frame(width: 30, height: 30)
                    Image(systemName: themeStore.brandEmblem.symbol)
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(Color(hex: "#0F0A1F"))
                }

                Text(AppConstants.appName)
                    .font(.system(size: 21, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)

                if audioEngine.isPlaying {
                    EqualizerMiniBars(isPlaying: true, color: themeStore.primaryColor, barCount: 3, height: 12)
                }
            }

            Spacer()

            // Quick Live Wallpaper Picker Button
            LiquidGlassCircleButton(
                icon: "sparkles.rectangle.stack.fill",
                size: 38,
                tint: themeStore.primaryColor
            ) {
                showWallpaperStudio = true
            }

            // StandBy Nightstand Clock Button (Matching 01:38 top-right clock button)
            LiquidGlassCircleButton(
                icon: "clock.badge.checkmark",
                size: 38,
                tint: themeStore.primaryColor
            ) {
                showStandbyClock = true
            }

            // Library & Personalization Hub Button
            LiquidGlassCircleButton(
                icon: "slider.horizontal.3",
                size: 38,
                tint: themeStore.primaryColor
            ) {
                showLibraryHub = true
            }
        }
    }

    // MARK: - Floating Liquid Glass Top Navigation Pill
    private var floatingLiquidGlassTabPill: some View {
        HStack(spacing: 4) {
            ForEach(AppMainTab.allCases) { tab in
                let isSelected = (selectedTab == tab)
                Button {
                    Haptics.soft()
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.80)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 12, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.system(size: 12.5, weight: isSelected ? .bold : .medium, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.68))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        ZStack {
                            if isSelected {
                                Capsule(style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                themeStore.primaryColor.opacity(0.42),
                                                themeStore.secondaryColor.opacity(0.28)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .overlay(
                                        Capsule(style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.50), lineWidth: 1)
                                    )
                                    .matchedGeometryEffect(id: "ACTIVE_TAB_PILL", in: navAnimation)
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .liquidGlass(
            cornerRadius: 26,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            shimmerAngle: motionManager.shimmerAngle
        )
    }

    // MARK: - Floating Liquid Glass Mini-Player Pill (Swipe Left/Right to Skip, Tap to Open Full Player)
    private var floatingMiniPlayerPill: some View {
        let track = audioEngine.currentTrack ?? libraryStore.allTracks.first
        let isFav = track.map { libraryStore.isTrackFavorite($0.id) } ?? false
        let progress = audioEngine.duration > 0 ? min(1.0, max(0.0, audioEngine.currentTime / audioEngine.duration)) : 0.0

        return ZStack(alignment: .bottom) {
            HStack(spacing: 12) {
                // Tappable Left Info Area -> Opens Full Now Playing
                Button {
                    Haptics.light()
                    showFullPlayer = true
                } label: {
                    HStack(spacing: 11) {
                        SpinningVinylTurntableView(
                            track: track,
                            isPlaying: audioEngine.isPlaying,
                            discSize: 44,
                            showTonearm: false,
                            accentColor: themeStore.primaryColor
                        )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(track?.title ?? "Chạm để thưởng thức")
                                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)

                            Text(track?.artist ?? AppConstants.authorCredit)
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(.white.opacity(0.68))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 4)
                    }
                }
                .buttonStyle(.plain)

                // Heart Button with Mini Particle Burst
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
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(isFav ? Color(hex: "#F472B6") : .white.opacity(0.82))
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.plain)
                }

                // Glowing Play / Pause Circle
                Button {
                    Haptics.medium()
                    if audioEngine.currentTrack == nil, let first = track {
                        audioEngine.playTrack(first, in: libraryStore.allTracks)
                    } else {
                        audioEngine.togglePlayPause()
                    }
                } label: {
                    Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 16, weight: .black))
                        .foregroundStyle(Color(hex: "#0F0A1F"))
                        .frame(width: 40, height: 40)
                        .background(
                            Circle().fill(
                                LinearGradient(
                                    colors: [themeStore.primaryColor, Color(hex: "#F9A8D4")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        )
                        .shadow(color: themeStore.glowColor.opacity(0.55), radius: 8)
                }
                .buttonStyle(.plain)

                // Next Button
                Button {
                    Haptics.light()
                    audioEngine.playNext(userInitiated: true)
                } label: {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(width: 32, height: 36)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)

            // Glowing Bottom Edge Progress Line (Matching Melo bottom mini-player)
            GeometryReader { geo in
                VStack {
                    Spacer()
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.10))
                            .frame(height: 2.5)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [themeStore.primaryColor, themeStore.secondaryColor],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(6, geo.size.width * CGFloat(progress)), height: 2.5)
                    }
                }
            }
            .padding(.horizontal, 18)
            .allowsHitTesting(false)
        }
        .frame(height: 62)
        .liquidGlass(
            cornerRadius: 31,
            tint: themeStore.primaryColor,
            intensity: themeStore.glassIntensity,
            isHighlighted: audioEngine.isPlaying,
            shimmerAngle: motionManager.shimmerAngle
        )
        .gesture(
            DragGesture(minimumDistance: 32)
                .onEnded { val in
                    if val.translation.width < -40 {
                        Haptics.light()
                        audioEngine.playNext(userInitiated: true)
                    } else if val.translation.width > 40 {
                        Haptics.light()
                        audioEngine.playPrevious()
                    } else if val.translation.height < -35 {
                        showFullPlayer = true
                    }
                }
        )
    }
}
