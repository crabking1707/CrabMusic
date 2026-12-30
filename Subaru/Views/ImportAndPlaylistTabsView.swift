import SwiftUI
import UniformTypeIdentifiers

// MARK: - Tab 3: Nhập Nhạc & Tách Video (100% iPhone 7 iOS 15.8.7 & iPhone 11 iOS 18.7.2 Compatible)
struct ImportMusicTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    @State private var showPhotoLibraryVideoPicker: Bool = false
    @State private var showAudioFileImporter: Bool = false
    @State private var showVideoFileImporter: Bool = false
    @State private var showLinkSheet: Bool = false
    @State private var selectedImportMood: TrackMood = .anime
    @State private var feedbackBanner: String? = nil
    @State private var isErrorFeedback: Bool = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Trung Tâm Nhập Nhạc")
                            .font(.system(size: 23, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("Tách nhạc M4A từ Video · Nhập MP3/WAV/FLAC · Tải TikTok")
                            .font(.system(size: 11.5))
                            .foregroundColor(.white.opacity(0.65))
                    }
                    Spacer()
                    CrabkingSignatureBadge(compact: true, primaryColor: themeStore.primaryColor)
                }

                if let msg = feedbackBanner {
                    HStack(spacing: 10) {
                        Image(systemName: isErrorFeedback ? "exclamationmark.triangle.fill" : "checkmark.seal.fill")
                            .foregroundColor(isErrorFeedback ? Color.red : Color(hex: "#4ADE80"))
                        Text(msg)
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Button { feedbackBanner = nil } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding(13)
                    .liquidGlass(cornerRadius: 16, tint: isErrorFeedback ? .red : .green, showShadow: false)
                }

                if libraryStore.isImporting {
                    HStack(spacing: 12) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: themeStore.primaryColor))
                        Text(libraryStore.importStatusMessage)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(15)
                    .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, isHighlighted: true)
                }

                // Mood Tag Selector
                VStack(alignment: .leading, spacing: 8) {
                    Text("TÂM TRẠNG MẶC ĐỊNH KHI NHẬP BÀI")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .tracking(0.9)
                        .foregroundColor(themeStore.primaryColor)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(TrackMood.allCases) { mood in
                                let active = (selectedImportMood == mood)
                                Button {
                                    Haptics.soft()
                                    selectedImportMood = mood
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: mood.icon)
                                        Text(mood.title)
                                    }
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(active ? Color(hex: "#090D1A") : .white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(active ? Color(hex: mood.primaryHex) : Color.white.opacity(0.09)))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(14)
                .liquidGlass(cornerRadius: 20, tint: themeStore.primaryColor, showShadow: false)

                // 3 Distinct Vertical Glass Action Portals
                importPortalCard(
                    badge: "VIDEO STUDIO · M4A",
                    title: "Tách nhạc từ Video trong Thư viện Ảnh",
                    subtitle: "Trích xuất âm thanh gốc M4A tốc độ cao & tự cắt khung hình làm ảnh bìa",
                    icon: "film.fill",
                    colors: [Color(hex: "#F472B6"), Color(hex: "#9333EA")]
                ) {
                    showPhotoLibraryVideoPicker = true
                }

                importPortalCard(
                    badge: "LOCAL & ICLOUD FILES",
                    title: "Nhập tệp Âm thanh & Lời Karaoke (.LRC)",
                    subtitle: "Chọn nhiều tệp MP3, M4A, WAV, FLAC, AAC hoặc tệp lời .LRC từ Tệp",
                    icon: "waveform.circle.fill",
                    colors: [Color(hex: "#38BDF8"), Color(hex: "#4F46E5")]
                ) {
                    showAudioFileImporter = true
                }

                importPortalCard(
                    badge: "TIKTOK & CLOUD LINK",
                    title: "Tải nhạc Offline từ TikTok & Liên kết Web",
                    subtitle: "Dán link video TikTok hoặc link trực tiếp .mp3 / .m4a để lưu vĩnh viễn",
                    icon: "link.badge.plus",
                    colors: [Color(hex: "#2DD4BF"), Color(hex: "#F43F5E")]
                ) {
                    showLinkSheet = true
                }

                Button {
                    Haptics.light()
                    showVideoFileImporter = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "folder.fill.badge.plus")
                            .foregroundColor(themeStore.primaryColor)
                        Text("Tách nhạc từ tệp Video MP4/MOV trong ứng dụng Tệp (Files)")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(.white.opacity(0.86))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(14)
                    .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, showShadow: false)
                }
                .buttonStyle(.plain)

                Spacer().frame(height: DeviceMetrics.contentBottomClearance)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        // iOS 15.8.7 & iOS 18.7.2 Native PHPicker Video Extractor
        .sheet(isPresented: $showPhotoLibraryVideoPicker) {
            SystemPhotoVideoPicker(filter: .videos, onPickedVideoURL: { videoURL in
                Task {
                    let res = await libraryStore.extractAudioFromVideo(videoURL: videoURL, mood: selectedImportMood)
                    try? FileManager.default.removeItem(at: videoURL)
                    switch res {
                    case .success(let track):
                        isErrorFeedback = false
                        feedbackBanner = "Đã tách nhạc thành công: \(track.title)"
                        audioEngine.playTrack(track, in: libraryStore.allTracks)
                    case .failure(let err):
                        isErrorFeedback = true
                        feedbackBanner = err.localizedDescription
                    }
                }
            })
        }
        .fileImporter(
            isPresented: $showAudioFileImporter,
            allowedContentTypes: [.audio, .mp3, .mpeg4Audio, .wav, .plainText],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                Task {
                    var importedCount = 0
                    var firstTrack: Track? = nil
                    for url in urls {
                        if let t = await libraryStore.importAudioFile(from: url, defaultMood: selectedImportMood) {
                            importedCount += 1
                            if firstTrack == nil { firstTrack = t }
                        }
                    }
                    if let first = firstTrack {
                        isErrorFeedback = false
                        feedbackBanner = "Đã nhập thành công \(importedCount) bài hát vào Subaru!"
                        audioEngine.playTrack(first, in: libraryStore.allTracks)
                    } else if !urls.isEmpty {
                        isErrorFeedback = false
                        feedbackBanner = "Đã gắn lời bài hát (.LRC) thành công!"
                    }
                }
            case .failure(let err):
                isErrorFeedback = true
                feedbackBanner = err.localizedDescription
            }
        }
        .fileImporter(
            isPresented: $showVideoFileImporter,
            allowedContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let firstURL = urls.first {
                Task {
                    let res = await libraryStore.extractAudioFromVideo(videoURL: firstURL, mood: selectedImportMood)
                    switch res {
                    case .success(let track):
                        isErrorFeedback = false
                        feedbackBanner = "Đã tách nhạc từ video: \(track.title)"
                        audioEngine.playTrack(track, in: libraryStore.allTracks)
                    case .failure(let err):
                        isErrorFeedback = true
                        feedbackBanner = err.localizedDescription
                    }
                }
            }
        }
        .sheet(isPresented: $showLinkSheet) {
            OnlineLinkImportSheet(defaultMood: selectedImportMood) { importedTrack in
                isErrorFeedback = false
                feedbackBanner = "Đã tải xong: \(importedTrack.title)"
                audioEngine.playTrack(importedTrack, in: libraryStore.allTracks)
            }
            .adaptiveSheetDetents(allowMedium: true)
        }
    }

    private func importPortalCard(
        badge: String,
        title: String,
        subtitle: String,
        icon: String,
        colors: [Color],
        action: @escaping () -> Void
    ) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 52, height: 52)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(badge)
                        .font(.system(size: 9.5, weight: .black, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(colors[0])
                    Text(title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    Text(subtitle)
                        .font(.system(size: 11.5))
                        .foregroundColor(.white.opacity(0.66))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "arrow.up.right.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.75))
            }
            .padding(15)
            .liquidGlass(
                cornerRadius: 22,
                tint: colors[0],
                intensity: themeStore.glassIntensity,
                shimmerAngle: motionManager.shimmerAngle
            )
        }
        .buttonStyle(.plain)
    }
}

private struct OnlineLinkImportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    let defaultMood: TrackMood
    let onImported: (Track) -> Void

    @State private var urlText: String = ""
    @State private var customTitle: String = ""
    @State private var errorMessage: String? = nil

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Tải nhạc TikTok & Liên kết")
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

                TextField("Dán link TikTok hoặc link .mp3 / .m4a...", text: $urlText)
                    .keyboardType(.URL)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .foregroundColor(.white)
                    .padding(13)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))

                TextField("Tên bài hát (để trống tự nhận diện)", text: $customTitle)
                    .foregroundColor(.white)
                    .padding(13)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))

                if let err = errorMessage {
                    Text(err)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#FB7185"))
                }

                Button {
                    Task {
                        errorMessage = nil
                        let res = await libraryStore.importFromWebLink(urlText, customTitle: customTitle, mood: defaultMood)
                        switch res {
                        case .success(let track):
                            onImported(track)
                            dismiss()
                        case .failure(let err):
                            errorMessage = err.localizedDescription
                        }
                    }
                } label: {
                    HStack {
                        if libraryStore.isImporting {
                            ProgressView()
                        }
                        Text(libraryStore.isImporting ? "Đang tải về thiết bị..." : "Tải & Lưu Offline")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundColor(Color(hex: "#090D1A"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(RoundedRectangle(cornerRadius: 16).fill(themeStore.accentGradient))
                }
                .disabled(urlText.trimmingCharacters(in: .whitespaces).isEmpty || libraryStore.isImporting)

                Spacer()
            }
            .padding(20)
        }
    }
}

// MARK: - Tab 4: Bộ Sưu Tập Playlist Vault
struct PlaylistTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    @State private var showCreatePlaylistSheet: Bool = false
    @State private var newPlaylistName: String = ""
    @State private var selectedPlaylist: Playlist? = nil
    @State private var showFavoritesDetail: Bool = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Bộ Sưu Tập Subaru")
                            .font(.system(size: 23, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("Sắp xếp giai điệu theo không gian riêng · by Crabking")
                            .font(.system(size: 11.5))
                            .foregroundColor(.white.opacity(0.65))
                    }
                    Spacer()
                    Button {
                        Haptics.light()
                        newPlaylistName = ""
                        showCreatePlaylistSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                            Text("Tạo mới")
                        }
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(Color(hex: "#090D1A"))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8.5)
                        .background(Capsule().fill(themeStore.accentGradient))
                    }
                    .buttonStyle(.plain)
                }

                // Favorites Prism Vault Card
                Button {
                    Haptics.light()
                    showFavoritesDetail = true
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(LinearGradient(colors: [Color(hex: "#F472B6"), Color(hex: "#BE185D")], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 60, height: 60)
                            Image(systemName: "heart.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.white)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text("KHO TRÁI TIM PHA LÊ")
                                .font(.system(size: 9.5, weight: .black, design: .rounded))
                                .tracking(1.0)
                                .foregroundColor(Color(hex: "#FBCFE8"))
                            Text("Giai điệu Yêu thích")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text("\(libraryStore.favoriteTracks.count) bài hát đã thả tim")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.70))
                        }
                        Spacer()
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(16)
                    .liquidGlass(
                        cornerRadius: 24,
                        tint: Color(hex: "#F472B6"),
                        intensity: themeStore.glassIntensity,
                        isHighlighted: true,
                        shimmerAngle: motionManager.shimmerAngle
                    )
                }
                .buttonStyle(.plain)

                // Playlists Grid
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(libraryStore.playlists) { playlist in
                        playlistVaultCard(playlist)
                    }
                }

                Spacer().frame(height: DeviceMetrics.contentBottomClearance)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .sheet(isPresented: $showCreatePlaylistSheet) {
            createPlaylistModal
                .adaptiveSheetDetents(allowMedium: true)
        }
        .sheet(item: $selectedPlaylist) { pl in
            PlaylistDetailSheetView(playlistID: pl.id)
                .adaptiveSheetDetents(allowMedium: false)
        }
        .sheet(isPresented: $showFavoritesDetail) {
            FavoritesPlaylistSheetView()
                .adaptiveSheetDetents(allowMedium: false)
        }
    }

    private func playlistVaultCard(_ playlist: Playlist) -> some View {
        let items = libraryStore.tracks(in: playlist)
        return Button {
            Haptics.light()
            selectedPlaylist = playlist
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                ZStack(alignment: .bottomTrailing) {
                    if let first = items.first {
                        TrackArtworkView(track: first, size: 120, cornerRadius: 16)
                            .frame(maxWidth: .infinity)
                            .frame(height: 112)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    } else {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: playlist.accentHex).opacity(0.75), Color(hex: "#0F172A")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 112)
                            .overlay(
                                Image(systemName: "waveform")
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundColor(.white.opacity(0.85))
                            )
                    }

                    Text("\(items.count) bài")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.black.opacity(0.65)))
                        .padding(8)
                }

                Text(playlist.name)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text(playlist.subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.60))
                    .lineLimit(1)
            }
            .padding(11)
            .liquidGlass(
                cornerRadius: 20,
                tint: Color(hex: playlist.accentHex),
                intensity: themeStore.glassIntensity,
                showShadow: false,
                shimmerAngle: motionManager.shimmerAngle
            )
        }
        .buttonStyle(.plain)
    }

    private var createPlaylistModal: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(alignment: .leading, spacing: 15) {
                Text("Tạo Bộ sưu tập mới")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)

                TextField("Tên bộ sưu tập (ví dụ: Anime Đêm Mưa)", text: $newPlaylistName)
                    .foregroundColor(.white)
                    .padding(13)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.09)))

                HStack(spacing: 10) {
                    Button {
                        showCreatePlaylistSheet = false
                    } label: {
                        Text("Hủy")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                    }

                    Button {
                        let created = libraryStore.createPlaylist(name: newPlaylistName, accentHex: themeStore.activeTheme.primaryHex)
                        Haptics.success()
                        showCreatePlaylistSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            selectedPlaylist = created
                        }
                    } label: {
                        Text("Tạo ngay")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(themeStore.accentGradient))
                    }
                }
                Spacer()
            }
            .padding(22)
        }
    }
}

private struct PlaylistDetailSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    let playlistID: UUID
    @State private var showSongPicker: Bool = false

    private var playlist: Playlist? {
        libraryStore.playlists.first(where: { $0.id == playlistID })
    }

    private var playlistTracks: [Track] {
        guard let pl = playlist else { return [] }
        return libraryStore.tracks(in: pl)
    }

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            if let pl = playlist {
                VStack(spacing: 14) {
                    HStack {
                        Button { dismiss() } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Đóng")
                            }
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7.5)
                            .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                        }
                        Spacer()
                        Button("Xóa bộ sưu tập") {
                            libraryStore.deletePlaylist(id: pl.id)
                            dismiss()
                        }
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(Color(hex: "#FB7185"))
                    }

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(pl.name)
                                .font(.system(size: 21, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            Text("\(playlistTracks.count) bài hát · Subaru by Crabking")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.65))
                        }
                        Spacer()
                        Button {
                            guard let first = playlistTracks.first else { return }
                            Haptics.medium()
                            audioEngine.playTrack(first, in: playlistTracks)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "play.fill")
                                Text("Phát")
                            }
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(Color(hex: "#090D1A"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(themeStore.primaryColor))
                        }
                        .disabled(playlistTracks.isEmpty)
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 20, tint: Color(hex: pl.accentHex), isHighlighted: true, showShadow: false)

                    HStack {
                        Text("Danh sách bài hát")
                            .font(.system(size: 15.5, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Button { showSongPicker = true } label: {
                            Text("+ Chọn bài")
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(themeStore.primaryColor)
                        }
                    }

                    if playlistTracks.isEmpty {
                        Spacer()
                        Text("Nhấn + Chọn bài để thêm nhạc vào bộ sưu tập này.")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.6))
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 9) {
                                ForEach(playlistTracks) { track in
                                    HStack(spacing: 11) {
                                        Button {
                                            audioEngine.playTrack(track, in: playlistTracks)
                                        } label: {
                                            HStack(spacing: 11) {
                                                TrackArtworkView(track: track, size: 44, cornerRadius: 11)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(track.title)
                                                        .font(.system(size: 14.5, weight: .bold))
                                                        .foregroundColor(.white)
                                                        .lineLimit(1)
                                                    Text(track.artist)
                                                        .font(.system(size: 11.5))
                                                        .foregroundColor(.white.opacity(0.62))
                                                }
                                                Spacer()
                                            }
                                        }
                                        .buttonStyle(.plain)

                                        Button {
                                            libraryStore.toggleTrack(track.id, in: pl.id)
                                        } label: {
                                            Image(systemName: "minus.circle")
                                                .foregroundColor(.white.opacity(0.55))
                                        }
                                    }
                                    .padding(10)
                                    .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, showShadow: false)
                                }
                            }
                        }
                    }
                }
                .padding(18)
                .sheet(isPresented: $showSongPicker) {
                    MultiTrackPickerSheet(playlist: pl)
                }
            }
        }
    }
}

private struct MultiTrackPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var themeStore: ThemeStore

    let playlist: Playlist
    @State private var query: String = ""
    @State private var selectedIDs: Set<UUID> = []

    private var filtered: [Track] {
        let all = libraryStore.allTracks
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return all }
        return all.filter { $0.title.lowercased().contains(q) || $0.artist.lowercased().contains(q) }
    }

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(spacing: 12) {
                HStack {
                    Text("Chọn bài hát")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(selectedIDs.count == libraryStore.allTracks.count ? "Bỏ hết" : "Chọn tất cả") {
                        if selectedIDs.count == libraryStore.allTracks.count { selectedIDs.removeAll() }
                        else { selectedIDs = Set(libraryStore.allTracks.map(\.id)) }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(themeStore.primaryColor)
                }

                TextField("Tìm bài hát...", text: $query)
                    .foregroundColor(.white)
                    .padding(11)
                    .background(RoundedRectangle(cornerRadius: 13).fill(Color.white.opacity(0.08)))

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(filtered) { track in
                            let chosen = selectedIDs.contains(track.id)
                            Button {
                                if chosen { selectedIDs.remove(track.id) }
                                else { selectedIDs.insert(track.id) }
                            } label: {
                                HStack(spacing: 11) {
                                    TrackArtworkView(track: track, size: 42, cornerRadius: 10)
                                    VStack(alignment: .leading) {
                                        Text(track.title)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                        Text(track.artist)
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    Spacer()
                                    Image(systemName: chosen ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 19))
                                        .foregroundColor(chosen ? themeStore.primaryColor : .white.opacity(0.3))
                                }
                                .padding(9)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, isHighlighted: chosen, showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Button {
                    let ordered = libraryStore.allTracks.map(\.id).filter { selectedIDs.contains($0) }
                    libraryStore.setTracks(for: playlist.id, trackIDs: ordered)
                    Haptics.success()
                    dismiss()
                } label: {
                    Text("Lưu lựa chọn (\(selectedIDs.count))")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color(hex: "#090D1A"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(RoundedRectangle(cornerRadius: 16).fill(themeStore.accentGradient))
                }
            }
            .padding(18)
            .onAppear { selectedIDs = Set(playlist.trackIDs) }
        }
    }
}

private struct FavoritesPlaylistSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        ZStack {
            Color(hex: "#090D1A").ignoresSafeArea()
            VStack(spacing: 14) {
                HStack {
                    Text("Giai điệu Yêu thích · \(libraryStore.favoriteTracks.count)")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button("Đóng") { dismiss() }
                        .foregroundColor(themeStore.primaryColor)
                }
                ScrollView {
                    VStack(spacing: 9) {
                        ForEach(libraryStore.favoriteTracks) { track in
                            Button {
                                audioEngine.playTrack(track, in: libraryStore.favoriteTracks)
                            } label: {
                                HStack(spacing: 11) {
                                    TrackArtworkView(track: track, size: 44, cornerRadius: 11)
                                    VStack(alignment: .leading) {
                                        Text(track.title)
                                            .font(.system(size: 14.5, weight: .bold))
                                            .foregroundColor(.white)
                                        Text(track.artist)
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.white.opacity(0.65))
                                    }
                                    Spacer()
                                    Image(systemName: "heart.fill")
                                        .foregroundColor(Color(hex: "#F472B6"))
                                }
                                .padding(10)
                                .liquidGlass(cornerRadius: 15, tint: Color(hex: "#F472B6"), showShadow: false)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(18)
        }
    }
}
