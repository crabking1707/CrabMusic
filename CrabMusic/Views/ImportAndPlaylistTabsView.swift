import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

// MARK: - Transferable Movie File for Zero-RAM Video Picker
struct PickedMovieFile: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let ext = received.file.pathExtension.isEmpty ? "mov" : received.file.pathExtension
            let dest = FileManager.default.temporaryDirectory
                .appendingPathComponent("picked_video_\(UUID().uuidString).\(ext)")
            if FileManager.default.fileExists(atPath: dest.path) {
                try? FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: received.file, to: dest)
            return Self(url: dest)
        }
    }
}

// MARK: - Tab 2: Thêm Bài (Video-to-Audio Extractor, Multi-File Audio Importer, TikTok & Web Link)
struct ImportMusicTabView: View {
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var motionManager: MotionGlassManager

    @State private var selectedVideoItem: PhotosPickerItem? = nil
    @State private var showAudioFileImporter: Bool = false
    @State private var showVideoFileImporter: Bool = false
    @State private var showLinkSheet: Bool = false
    @State private var selectedImportMood: TrackMood = .lofiChill
    @State private var customVideoTitle: String = ""
    @State private var feedbackBanner: String? = nil
    @State private var isErrorFeedback: Bool = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Thêm bài hát")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)

                // Feedback Toast Banner
                if let msg = feedbackBanner {
                    HStack(spacing: 10) {
                        Image(systemName: isErrorFeedback ? "exclamationmark.triangle.fill" : "checkmark.seal.fill")
                            .foregroundStyle(isErrorFeedback ? Color.red : Color(hex: "#4ADE80"))
                        Text(msg)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        Button {
                            feedbackBanner = nil
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                    }
                    .padding(14)
                    .liquidGlass(cornerRadius: 16, tint: isErrorFeedback ? .red : .green, showShadow: false)
                }

                // Live Importing Progress Card
                if libraryStore.isImporting {
                    HStack(spacing: 12) {
                        ProgressView()
                            .tint(themeStore.primaryColor)
                        Text(libraryStore.importStatusMessage)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, isHighlighted: true)
                }

                // Main Studio Card (Upgraded from 01:18 in video)
                VStack(spacing: 18) {
                    // Glowing Headphones + Vinyl Soundwave Art Header
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#1C1038"),
                                        themeStore.primaryColor.opacity(0.32),
                                        Color(hex: "#0F1B3D")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        // Decorative Sine Soundwaves
                        Canvas { context, size in
                            for waveIdx in 0..<3 {
                                var p = Path()
                                let midY = size.height * 0.52
                                p.move(to: CGPoint(x: 0, y: midY))
                                for x in stride(from: 0.0, through: Double(size.width), by: 8.0) {
                                    let env = sin((x / Double(size.width)) * .pi)
                                    let y = Double(midY) + sin(x * 0.032 + Double(waveIdx) * 1.1) * (28.0 - Double(waveIdx) * 7.0) * env
                                    p.addLine(to: CGPoint(x: x, y: y))
                                }
                                let col = (waveIdx == 0) ? themeStore.primaryColor : themeStore.secondaryColor
                                context.stroke(p, with: .color(col.opacity(0.65)), lineWidth: 2.0)
                            }
                        }

                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [themeStore.primaryColor.opacity(0.45), .clear],
                                        center: .center,
                                        startRadius: 10,
                                        endRadius: 72
                                    )
                                )
                                .frame(width: 140, height: 140)

                            Image(systemName: "headphones.circle.fill")
                                .font(.system(size: 76))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, themeStore.primaryColor, themeStore.secondaryColor],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: themeStore.glowColor.opacity(0.7), radius: 14)
                        }
                    }
                    .frame(height: 158)

                    // Mood Tag Selector for Newly Imported Songs
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Gắn tâm trạng mặc định khi thêm bài:")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.72))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(TrackMood.allCases) { mood in
                                    let active = (selectedImportMood == mood)
                                    Button {
                                        Haptics.soft()
                                        selectedImportMood = mood
                                    } label: {
                                        Label(mood.title, systemImage: mood.icon)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(active ? Color(hex: "#0F0A1F") : .white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(
                                                Capsule().fill(active ? Color(hex: mood.primaryHex) : Color.white.opacity(0.08))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    // Dual Action Cards: Chọn Video & Tệp Âm Thanh
                    HStack(spacing: 12) {
                        // 1. Pick Video from Photos to Extract Audio
                        PhotosPicker(selection: $selectedVideoItem, matching: .videos) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "video.badge.waveform.fill")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundStyle(.white)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                                .fill(
                                                    LinearGradient(
                                                        colors: [Color(hex: "#F472B6"), Color(hex: "#9333EA")],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                        )
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(.white.opacity(0.5))
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Chọn video")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text("Tách nhạc M4A & ảnh bìa tự động")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.white.opacity(0.68))
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#831843").opacity(0.45), Color(hex: "#4C1D95").opacity(0.45)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.24), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)

                        // 2. Pick Audio Files from Files / iCloud Drive
                        Button {
                            Haptics.light()
                            showAudioFileImporter = true
                        } label: {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "waveform.circle.fill")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundStyle(.white)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                                .fill(
                                                    LinearGradient(
                                                        colors: [Color(hex: "#38BDF8"), Color(hex: "#6366F1")],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                        )
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(.white.opacity(0.5))
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Tệp âm thanh")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text("MP3, M4A, WAV, FLAC, lời LRC...")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.white.opacity(0.68))
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#0C4A6E").opacity(0.48), Color(hex: "#312E81").opacity(0.48)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.24), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // Pick Video from Files app option
                    Button {
                        Haptics.light()
                        showVideoFileImporter = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "folder.fill.badge.plus")
                                .foregroundStyle(themeStore.secondaryColor)
                            Text("Hoặc chọn tệp Video MP4 / MOV từ ứng dụng Tệp (Files)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.82))
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.06)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(18)
                .liquidGlass(
                    cornerRadius: 28,
                    tint: themeStore.primaryColor,
                    intensity: themeStore.glassIntensity,
                    shimmerAngle: motionManager.shimmerAngle
                )

                // TikTok & Online Audio URL Importer Card
                Button {
                    Haptics.light()
                    showLinkSheet = true
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "link.badge.plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#2DD4BF"), Color(hex: "#F43F5E")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Nhạc từ TikTok & Liên kết trực tuyến")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Hỗ trợ link video TikTok hoặc link trực tiếp MP3 / M4A / WAV")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.65))
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(16)
                    .liquidGlass(
                        cornerRadius: 22,
                        tint: themeStore.primaryColor,
                        intensity: themeStore.glassIntensity,
                        shimmerAngle: motionManager.shimmerAngle
                    )
                }
                .buttonStyle(.plain)

                // AirDrop / Files Sharing Tip Card
                HStack(spacing: 12) {
                    Image(systemName: "airplayaudio")
                        .font(.system(size: 20))
                        .foregroundStyle(themeStore.primaryColor)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Mẹo nhanh trên iPhone & iPad")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                        Text("Bạn có thể AirDrop hoặc nhấn \"Mở bằng CrabMusic\" từ bất kỳ tệp nhạc nào trong Zalo, Telegram, Safari hoặc Tệp.")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.62))
                    }
                }
                .padding(15)
                .liquidGlass(cornerRadius: 18, tint: themeStore.primaryColor, showShadow: false)

                Spacer().frame(height: 110)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
        // PhotosPicker Video Handler
        .onChange(of: selectedVideoItem) { newItem in
            guard let newItem else { return }
            Task {
                do {
                    if let movie = try await newItem.loadTransferable(type: PickedMovieFile.self) {
                        let res = await libraryStore.extractAudioFromVideo(
                            videoURL: movie.url,
                            mood: selectedImportMood
                        )
                        try? FileManager.default.removeItem(at: movie.url)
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
                } catch {
                    isErrorFeedback = true
                    feedbackBanner = "Không thể đọc video đã chọn."
                }
                selectedVideoItem = nil
            }
        }
        // Multi-Audio & LRC File Importer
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
                        feedbackBanner = "Đã nhập thành công \(importedCount) bài hát vào thư viện!"
                        audioEngine.playTrack(first, in: libraryStore.allTracks)
                    } else if !urls.isEmpty {
                        isErrorFeedback = false
                        feedbackBanner = "Đã cập nhật lời bài hát (.LRC) thành công!"
                    }
                }
            case .failure(let err):
                isErrorFeedback = true
                feedbackBanner = err.localizedDescription
            }
        }
        // Video File Importer from Files App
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
            .presentationDetents([.medium])
        }
    }
}

// MARK: - TikTok & Direct Audio URL Import Sheet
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
            Color(hex: "#0F0A1F").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Tải nhạc từ TikTok / Link")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white.opacity(0.75))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }

                TextField("Dán link TikTok hoặc link .mp3 / .m4a...", text: $urlText)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .foregroundStyle(.white)
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.08)))

                TextField("Tên bài hát tùy chọn (để trống tự nhận diện)", text: $customTitle)
                    .foregroundStyle(.white)
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.08)))

                if let err = errorMessage {
                    Text(err)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(hex: "#FB7185"))
                }

                Button {
                    Task {
                        errorMessage = nil
                        let res = await libraryStore.importFromWebLink(
                            urlText,
                            customTitle: customTitle,
                            mood: defaultMood
                        )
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
                            ProgressView().tint(Color(hex: "#0F0A1F"))
                        }
                        Text(libraryStore.isImporting ? "Đang trích xuất âm thanh..." : "Tải & Lưu Offline")
                            .font(.system(size: 15, weight: .bold))
                    }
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
                .disabled(urlText.trimmingCharacters(in: .whitespaces).isEmpty || libraryStore.isImporting)

                Spacer()
            }
            .padding(22)
        }
    }
}

// MARK: - Tab 3: Playlist Manager View (Upgraded from 01:20–01:36)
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
            VStack(alignment: .leading, spacing: 18) {
                // Header + Create New Button
                HStack {
                    Text("Playlist")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        Haptics.light()
                        newPlaylistName = ""
                        showCreatePlaylistSheet = true
                    } label: {
                        Label("Tạo mới", systemImage: "plus")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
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
                    .buttonStyle(.plain)
                }

                // Auto Favorites Banner Card (Matching 01:21 in video)
                Button {
                    Haptics.light()
                    showFavoritesDetail = true
                } label: {
                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#F472B6"), Color(hex: "#BE185D")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 68, height: 68)
                            Image(systemName: "heart.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(.white)
                                .shadow(color: .white.opacity(0.5), radius: 8)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("TỰ ĐỘNG")
                                .font(.system(size: 10, weight: .heavy, design: .rounded))
                                .tracking(1.2)
                                .foregroundStyle(Color(hex: "#FBCFE8"))
                            Text("Bài hát yêu thích")
                                .font(.system(size: 19, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("\(libraryStore.favoriteTracks.count) bài hát")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.72))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white.opacity(0.7))
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.white.opacity(0.12)))
                    }
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "#831843").opacity(0.55), Color(hex: "#4C1D95").opacity(0.45)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .liquidGlass(
                        cornerRadius: 24,
                        tint: Color(hex: "#F472B6"),
                        intensity: themeStore.glassIntensity,
                        isHighlighted: true,
                        shimmerAngle: motionManager.shimmerAngle
                    )
                }
                .buttonStyle(.plain)

                // User Playlists Grid
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    ForEach(libraryStore.playlists) { playlist in
                        playlistGridCard(playlist)
                    }
                }

                Spacer().frame(height: 110)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
        .sheet(isPresented: $showCreatePlaylistSheet) {
            createPlaylistModal
                .presentationDetents([.height(250)])
        }
        .sheet(item: $selectedPlaylist) { pl in
            PlaylistDetailSheetView(playlistID: pl.id)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showFavoritesDetail) {
            FavoritesPlaylistSheetView()
                .presentationDetents([.large])
        }
    }

    private func playlistGridCard(_ playlist: Playlist) -> some View {
        let count = libraryStore.tracks(in: playlist).count
        return Button {
            Haptics.light()
            selectedPlaylist = playlist
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: playlist.accentHex).opacity(0.75),
                                    Color(hex: "#1E1B4B"),
                                    themeStore.secondaryColor.opacity(0.45)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 124)

                    // Colorful Equalizer Bars Artwork (Matching 01:30 in video)
                    HStack(alignment: .center, spacing: 7) {
                        ForEach(0..<5, id: \.self) { i in
                            let heights: [CGFloat] = [34, 58, 76, 52, 40]
                            let cols: [Color] = [
                                Color(hex: "#60A5FA"),
                                Color(hex: "#A855F7"),
                                Color(hex: "#EC4899"),
                                Color(hex: "#FB923C"),
                                Color(hex: "#FACC15")
                            ]
                            Capsule(style: .continuous)
                                .fill(cols[i])
                                .frame(width: 11, height: heights[i])
                                .shadow(color: cols[i].opacity(0.65), radius: 6)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(playlist.name)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text("\(count) bài hát")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.62))
                }
            }
            .padding(12)
            .liquidGlass(
                cornerRadius: 22,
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
            Color(hex: "#100B22").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Tạo playlist mới")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button { showCreatePlaylistSheet = false } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white.opacity(0.75))
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }

                TextField("Tên playlist (ví dụ: Nhạc Lofi Đêm Mưa)", text: $newPlaylistName)
                    .foregroundStyle(.white)
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.09)))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(themeStore.primaryColor.opacity(0.5), lineWidth: 1))

                HStack(spacing: 12) {
                    Button {
                        showCreatePlaylistSheet = false
                    } label: {
                        Text("Hủy")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                    }

                    Button {
                        let created = libraryStore.createPlaylist(
                            name: newPlaylistName,
                            accentHex: themeStore.activeTheme.primaryHex
                        )
                        Haptics.success()
                        showCreatePlaylistSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            selectedPlaylist = created
                        }
                    } label: {
                        Text("Tạo mới")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color(hex: "#0F0A1F"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(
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

// MARK: - Playlist Detail Sheet (Matching & Upgrading 01:31–01:35)
private struct PlaylistDetailSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var libraryStore: LibraryStore
    @EnvironmentObject var audioEngine: AudioPlayerEngine
    @EnvironmentObject var themeStore: ThemeStore

    let playlistID: UUID
    @State private var showSongPicker: Bool = false
    @State private var showRenameAlert: Bool = false
    @State private var renameText: String = ""

    private var playlist: Playlist? {
        libraryStore.playlists.first(where: { $0.id == playlistID })
    }

    private var playlistTracks: [Track] {
        guard let pl = playlist else { return [] }
        return libraryStore.tracks(in: pl)
    }

    var body: some View {
        ZStack {
            Color(hex: "#0D091D").ignoresSafeArea()

            if let pl = playlist {
                VStack(spacing: 16) {
                    // Top Bar
                    HStack {
                        Button { dismiss() } label: {
                            Label("Playlist", systemImage: "chevron.left")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                        }

                        Spacer()

                        Button("Đổi tên") {
                            renameText = pl.name
                            showRenameAlert = true
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)

                        Button("Xóa") {
                            libraryStore.deletePlaylist(id: pl.id)
                            dismiss()
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color(hex: "#FB7185"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .liquidGlass(cornerRadius: 14, tint: .red, showShadow: false)
                    }

                    // Hero Playlist Card
                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: pl.accentHex), Color(hex: "#311D5C")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 78, height: 78)
                            Image(systemName: "waveform")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundStyle(.white)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text("PLAYLIST")
                                .font(.system(size: 10, weight: .heavy))
                                .tracking(1.2)
                                .foregroundStyle(themeStore.primaryColor)
                            Text(pl.name)
                                .font(.system(size: 22, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            let totalSec = playlistTracks.reduce(0.0) { $0 + $1.duration }
                            Text("\(playlistTracks.count) bài · \(TimeFormat.mmss(totalSec))")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.68))
                        }
                        Spacer()

                        Button {
                            guard let first = playlistTracks.first else { return }
                            Haptics.medium()
                            audioEngine.playTrack(first, in: playlistTracks)
                        } label: {
                            Label("Phát", systemImage: "play.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color(hex: "#0F0A1F"))
                                .padding(.horizontal, 18)
                                .padding(.vertical, 11)
                                .background(Capsule().fill(themeStore.primaryColor))
                        }
                        .disabled(playlistTracks.isEmpty)
                    }
                    .padding(18)
                    .liquidGlass(cornerRadius: 24, tint: Color(hex: pl.accentHex), isHighlighted: true, showShadow: false)

                    // Songs Header + Chọn bài
                    HStack {
                        Text("Bài hát")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Button {
                            showSongPicker = true
                        } label: {
                            Label("Chọn bài", systemImage: "plus")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .liquidGlass(cornerRadius: 14, tint: themeStore.primaryColor, showShadow: false)
                        }
                    }

                    if playlistTracks.isEmpty {
                        Spacer()
                        VStack(spacing: 10) {
                            Image(systemName: "music.quarternote.3")
                                .font(.system(size: 36))
                                .foregroundStyle(themeStore.primaryColor.opacity(0.8))
                            Text("Chưa có bài hát")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Nhấn + Chọn bài để thêm từ thư viện CrabMusic.")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 10) {
                                ForEach(playlistTracks) { track in
                                    HStack(spacing: 12) {
                                        Button {
                                            Haptics.light()
                                            audioEngine.playTrack(track, in: playlistTracks)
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
                                                        .foregroundStyle(.white.opacity(0.62))
                                                }
                                                Spacer()
                                            }
                                        }
                                        .buttonStyle(.plain)

                                        Button {
                                            libraryStore.toggleTrack(track.id, in: pl.id)
                                        } label: {
                                            Image(systemName: "minus.circle")
                                                .foregroundStyle(.white.opacity(0.55))
                                        }
                                    }
                                    .padding(10)
                                    .liquidGlass(cornerRadius: 16, tint: themeStore.primaryColor, showShadow: false)
                                }
                            }
                        }
                    }
                }
                .padding(20)
                .sheet(isPresented: $showSongPicker) {
                    MultiTrackPickerSheet(playlist: pl)
                        .presentationDetents([.large])
                }
                .alert("Đổi tên Playlist", isPresented: $showRenameAlert) {
                    TextField("Tên mới", text: $renameText)
                    Button("Hủy", role: .cancel) {}
                    Button("Lưu") {
                        libraryStore.renamePlaylist(id: pl.id, newName: renameText)
                    }
                }
            }
        }
    }
}

// MARK: - Multi-Select Song Picker ("Chọn bài hát" - Matching 01:33)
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
            Color(hex: "#0F0A1F").ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Text("Chọn bài hát")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white.opacity(0.75))
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                }

                TextField("Tìm bài hát, ca sĩ...", text: $query)
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.08)))

                HStack {
                    Text("Đã chọn \(selectedIDs.count) / \(libraryStore.allTracks.count)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.65))
                    Spacer()
                    Button(selectedIDs.count == libraryStore.allTracks.count ? "Bỏ chọn hết" : "Chọn tất cả") {
                        if selectedIDs.count == libraryStore.allTracks.count {
                            selectedIDs.removeAll()
                        } else {
                            selectedIDs = Set(libraryStore.allTracks.map(\.id))
                        }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(themeStore.primaryColor)
                }

                ScrollView {
                    VStack(spacing: 9) {
                        ForEach(filtered) { track in
                            let isChosen = selectedIDs.contains(track.id)
                            Button {
                                Haptics.soft()
                                if isChosen { selectedIDs.remove(track.id) }
                                else { selectedIDs.insert(track.id) }
                            } label: {
                                HStack(spacing: 12) {
                                    TrackArtworkView(track: track, size: 44, cornerRadius: 11)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(track.title)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(track.artist)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.6))
                                    }
                                    Spacer()
                                    Text(TimeFormat.mmss(track.duration))
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.55))
                                    Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20))
                                        .foregroundStyle(isChosen ? themeStore.primaryColor : .white.opacity(0.3))
                                }
                                .padding(10)
                                .liquidGlass(cornerRadius: 15, tint: themeStore.primaryColor, isHighlighted: isChosen, showShadow: false)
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
                    Text("Xong")
                        .font(.system(size: 16, weight: .bold))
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
            }
            .padding(20)
            .onAppear {
                selectedIDs = Set(playlist.trackIDs)
            }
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
            Color(hex: "#0D091D").ignoresSafeArea()
            VStack(spacing: 16) {
                HStack {
                    Text("Bài hát yêu thích · \(libraryStore.favoriteTracks.count)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button("Đóng") { dismiss() }
                        .foregroundStyle(themeStore.primaryColor)
                }
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(libraryStore.favoriteTracks) { track in
                            Button {
                                audioEngine.playTrack(track, in: libraryStore.favoriteTracks)
                            } label: {
                                HStack(spacing: 12) {
                                    TrackArtworkView(track: track, size: 46, cornerRadius: 12)
                                    VStack(alignment: .leading) {
                                        Text(track.title)
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundStyle(.white)
                                        Text(track.artist)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.65))
                                    }
                                    Spacer()
                                    Image(systemName: "heart.fill")
                                        .foregroundStyle(Color(hex: "#F472B6"))
                                }
                                .padding(10)
                                .liquidGlass(cornerRadius: 16, tint: Color(hex: "#F472B6"), showShadow: false)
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
