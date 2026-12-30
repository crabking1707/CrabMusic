import Foundation
import SwiftUI
import AVFoundation
import UIKit

@MainActor
final class LibraryStore: ObservableObject {
    @Published var userTracks: [Track] = []
    @Published var starterTracks: [Track] = []
    @Published var playlists: [Playlist] = []
    @Published var history: [ListeningHistoryEntry] = []
    @Published var userDisplayName: String {
        didSet { UserDefaults.standard.set(userDisplayName, forKey: "sb_user_display_name") }
    }
    @Published var userBioTagline: String {
        didSet { UserDefaults.standard.set(userBioTagline, forKey: "sb_user_bio") }
    }
    @Published var userAvatarFileName: String? {
        didSet { UserDefaults.standard.set(userAvatarFileName, forKey: "sb_user_avatar") }
    }
    @Published var dailyStreak: Int = 1
    @Published var isStarterExpanded: Bool = true
    @Published var isImporting: Bool = false
    @Published var importStatusMessage: String = ""

    let rootFolderURL: URL
    let audioFolderURL: URL
    let artworkFolderURL: URL
    let customWallpaperFolderURL: URL
    private let stateFileURL: URL

    private struct PersistedState: Codable {
        var userTracks: [Track]
        var starterTracks: [Track]
        var playlists: [Playlist]
        var history: [ListeningHistoryEntry]
        var dailyStreak: Int
        var lastListenDayKey: String?
    }

    private var lastListenDayKey: String?

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.rootFolderURL = docs.appendingPathComponent("SubaruLibrary", isDirectory: true)
        self.audioFolderURL = rootFolderURL.appendingPathComponent("AudioFiles", isDirectory: true)
        self.artworkFolderURL = rootFolderURL.appendingPathComponent("Artworks", isDirectory: true)
        self.customWallpaperFolderURL = docs.appendingPathComponent("CustomWallpapers", isDirectory: true)
        self.stateFileURL = rootFolderURL.appendingPathComponent("subaru_state_v2.json")

        self.userDisplayName = UserDefaults.standard.string(forKey: "sb_user_display_name") ?? "Crabking"
        self.userBioTagline = UserDefaults.standard.string(forKey: "sb_user_bio") ?? "Subaru Audio Prism · Crafted by Crabking"
        self.userAvatarFileName = UserDefaults.standard.string(forKey: "sb_user_avatar")

        createDirectoriesIfNeeded()
        loadState()
    }

    private func createDirectoriesIfNeeded() {
        let fm = FileManager.default
        for url in [rootFolderURL, audioFolderURL, artworkFolderURL, customWallpaperFolderURL] {
            if !fm.fileExists(atPath: url.path) {
                try? fm.createDirectory(at: url, withIntermediateDirectories: true)
            }
        }
    }

    private func loadState() {
        if let data = try? Data(contentsOf: stateFileURL),
           let decoded = try? JSONDecoder().decode(PersistedState.self, from: data) {
            self.userTracks = decoded.userTracks
            self.starterTracks = decoded.starterTracks.isEmpty
                ? StarterMusicSynthesizer.buildDefaultStarterTracks()
                : decoded.starterTracks
            self.playlists = decoded.playlists
            self.history = decoded.history
            self.dailyStreak = max(1, decoded.dailyStreak)
            self.lastListenDayKey = decoded.lastListenDayKey
        } else {
            self.starterTracks = StarterMusicSynthesizer.buildDefaultStarterTracks()
            self.playlists = [
                Playlist(
                    name: "Subaru Anime & Sakura",
                    subtitle: "Tuyển tập Anime & Mơ mộng bởi Crabking",
                    iconName: "sparkles",
                    accentHex: "#F472B6",
                    trackIDs: self.starterTracks.filter { $0.mood == .anime || $0.mood == .dreamy }.map(\.id)
                ),
                Playlist(
                    name: "Đêm Mưa Lofi Tokyo",
                    subtitle: "Giai điệu thư giãn & học tập sâu lắng",
                    iconName: "cloud.rain.fill",
                    accentHex: "#38BDF8",
                    trackIDs: self.starterTracks.filter { $0.mood == .lofiChill || $0.mood == .deepEmotion }.map(\.id)
                ),
                Playlist(
                    name: "Kịch Tính & Nightcore",
                    subtitle: "Năng lượng điện tử bùng nổ",
                    iconName: "bolt.fill",
                    accentHex: "#FB7185",
                    trackIDs: self.starterTracks.filter { $0.mood == .dramatic || $0.mood == .energetic }.map(\.id)
                )
            ]
            saveState()
        }
    }

    func saveState() {
        let payload = PersistedState(
            userTracks: userTracks,
            starterTracks: starterTracks,
            playlists: playlists,
            history: history,
            dailyStreak: dailyStreak,
            lastListenDayKey: lastListenDayKey
        )
        if let encoded = try? JSONEncoder().encode(payload) {
            try? encoded.write(to: stateFileURL, options: .atomic)
        }
    }

    var allTracks: [Track] { userTracks + starterTracks }
    var favoriteTracks: [Track] { allTracks.filter { $0.isFavorite } }
    var recentlyPlayedTracks: [Track] {
        allTracks.filter { $0.lastPlayedAt != nil }
            .sorted { ($0.lastPlayedAt ?? .distantPast) > ($1.lastPlayedAt ?? .distantPast) }
    }
    var mostPlayedTracks: [Track] {
        allTracks.filter { $0.playCount > 0 }.sorted { $0.playCount > $1.playCount }
    }
    var totalListenedMinutes: Double {
        history.reduce(0.0) { $0 + $1.listenedSeconds } / 60.0
    }

    func toggleFavorite(_ track: Track) {
        if let idx = userTracks.firstIndex(where: { $0.id == track.id }) {
            userTracks[idx].isFavorite.toggle()
        } else if let idx = starterTracks.firstIndex(where: { $0.id == track.id }) {
            starterTracks[idx].isFavorite.toggle()
        }
        saveState()
    }

    func isTrackFavorite(_ id: UUID) -> Bool {
        allTracks.first(where: { $0.id == id })?.isFavorite ?? false
    }

    func updateTrackMetadata(
        trackID: UUID,
        title: String,
        artist: String,
        mood: TrackMood,
        lyricsLRC: String,
        newArtworkImage: UIImage? = nil
    ) {
        var savedArtworkName: String? = nil
        if let img = newArtworkImage, let data = img.jpegData(compressionQuality: 0.88) {
            let fname = "art_\(UUID().uuidString).jpg"
            try? data.write(to: artworkFolderURL.appendingPathComponent(fname), options: .atomic)
            savedArtworkName = fname
        }

        if let idx = userTracks.firstIndex(where: { $0.id == trackID }) {
            userTracks[idx].title = title
            userTracks[idx].artist = artist
            userTracks[idx].mood = mood
            userTracks[idx].lyricsLRC = lyricsLRC
            if let art = savedArtworkName { userTracks[idx].artworkFileName = art }
        } else if let idx = starterTracks.firstIndex(where: { $0.id == trackID }) {
            starterTracks[idx].title = title
            starterTracks[idx].artist = artist
            starterTracks[idx].mood = mood
            starterTracks[idx].lyricsLRC = lyricsLRC
            if let art = savedArtworkName { starterTracks[idx].artworkFileName = art }
        }
        saveState()
    }

    func saveStarterTrackToUserLibrary(_ track: Track) {
        guard !userTracks.contains(where: { $0.title == track.title && $0.artist == track.artist }) else { return }
        var copy = track
        copy.id = UUID()
        copy.isStarterTrack = false
        copy.createdAt = Date()
        userTracks.insert(copy, at: 0)
        saveState()
    }

    func deleteUserTrack(_ track: Track) {
        if let fileName = track.localFileName {
            try? FileManager.default.removeItem(at: audioFolderURL.appendingPathComponent(fileName))
        }
        if let artName = track.artworkFileName {
            try? FileManager.default.removeItem(at: artworkFolderURL.appendingPathComponent(artName))
        }
        userTracks.removeAll { $0.id == track.id }
        for idx in playlists.indices {
            playlists[idx].trackIDs.removeAll { $0 == track.id }
        }
        saveState()
    }

    @discardableResult
    func createPlaylist(name: String, subtitle: String = "Bộ sưu tập Subaru", accentHex: String = "#38BDF8") -> Playlist {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let pl = Playlist(name: trimmed.isEmpty ? "Bộ sưu tập mới" : trimmed, subtitle: subtitle, accentHex: accentHex)
        playlists.insert(pl, at: 0)
        saveState()
        return pl
    }

    func renamePlaylist(id: UUID, newName: String) {
        guard let idx = playlists.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        playlists[idx].name = trimmed
        saveState()
    }

    func deletePlaylist(id: UUID) {
        playlists.removeAll { $0.id == id }
        saveState()
    }

    func setTracks(for playlistID: UUID, trackIDs: [UUID]) {
        guard let idx = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        playlists[idx].trackIDs = trackIDs
        saveState()
    }

    func toggleTrack(_ trackID: UUID, in playlistID: UUID) {
        guard let idx = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        if let existing = playlists[idx].trackIDs.firstIndex(of: trackID) {
            playlists[idx].trackIDs.remove(at: existing)
        } else {
            playlists[idx].trackIDs.append(trackID)
        }
        saveState()
    }

    func tracks(in playlist: Playlist) -> [Track] {
        let lookup = Dictionary(uniqueKeysWithValues: allTracks.map { ($0.id, $0) })
        return playlist.trackIDs.compactMap { lookup[$0] }
    }

    func recordListeningSession(track: Track, seconds: TimeInterval) {
        let now = Date()
        if let idx = userTracks.firstIndex(where: { $0.id == track.id }) {
            userTracks[idx].playCount += 1
            userTracks[idx].lastPlayedAt = now
        } else if let idx = starterTracks.firstIndex(where: { $0.id == track.id }) {
            starterTracks[idx].playCount += 1
            starterTracks[idx].lastPlayedAt = now
        }

        let entry = ListeningHistoryEntry(
            trackID: track.id,
            trackTitle: track.title,
            artist: track.artist,
            mood: track.mood,
            playedAt: now,
            listenedSeconds: seconds
        )
        history.insert(entry, at: 0)
        if history.count > 500 { history = Array(history.prefix(500)) }
        updateDailyStreak(for: now)
        saveState()
    }

    private func updateDailyStreak(for date: Date) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayKey = formatter.string(from: date)
        if lastListenDayKey == todayKey { return }

        if let prevKey = lastListenDayKey,
           let prevDate = formatter.date(from: prevKey),
           let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: date),
           formatter.string(from: prevDate) == formatter.string(from: yesterday) {
            dailyStreak += 1
        } else if lastListenDayKey == nil {
            dailyStreak = max(1, dailyStreak)
        } else {
            dailyStreak = 1
        }
        lastListenDayKey = todayKey
    }

    var artistListeningBreakdown: [(artist: String, seconds: TimeInterval)] {
        var totals: [String: TimeInterval] = [:]
        for item in history { totals[item.artist, default: 0] += item.listenedSeconds }
        if totals.isEmpty {
            for t in allTracks.prefix(5) { totals[t.artist, default: 0] += 0 }
        }
        return totals.map { (artist: $0.key, seconds: $0.value) }.sorted { $0.seconds > $1.seconds }
    }

    func monthlySummary(yearMonth: String) -> (minutes: Double, playCount: Int, topTrack: String, topArtist: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yyyy"
        let filtered = history.filter { formatter.string(from: $0.playedAt) == yearMonth }
        let totalMins = filtered.reduce(0.0) { $0 + $1.listenedSeconds } / 60.0

        var trackCounts: [String: Int] = [:]
        var artistSecs: [String: TimeInterval] = [:]
        for entry in filtered {
            trackCounts[entry.trackTitle, default: 0] += 1
            artistSecs[entry.artist, default: 0] += entry.listenedSeconds
        }
        let topTrack = trackCounts.max(by: { $0.value < $1.value })?.key ?? (allTracks.first?.title ?? "Subaru Horizon")
        let topArtist = artistSecs.max(by: { $0.value < $1.value })?.key ?? AppConstants.authorName
        return (totalMins, filtered.count, topTrack, topArtist)
    }

    var availableMonthKeys: [String] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/yyyy"
        var set = Set<String>([formatter.string(from: Date())])
        for h in history { set.insert(formatter.string(from: h.playedAt)) }
        return Array(set).sorted(by: >)
    }

    var achievements: [AchievementItem] {
        let favCount = favoriteTracks.count
        let mins = totalListenedMinutes
        let userCount = userTracks.count
        let plCount = playlists.count
        return [
            AchievementItem(id: "first_listen", title: "Khởi hành Subaru", subtitle: "Thưởng thức giai điệu đầu tiên", icon: "headphones", isUnlocked: !history.isEmpty || mins > 0, progressText: !history.isEmpty ? "Hoàn thành" : "0 / 1"),
            AchievementItem(id: "streak_3", title: "Chuỗi 3 ngày liên tiếp", subtitle: "Nghe nhạc 3 ngày không ngắt quãng", icon: "flame.fill", isUnlocked: dailyStreak >= 3, progressText: "\(min(dailyStreak, 3)) / 3 ngày"),
            AchievementItem(id: "one_hour", title: "Một giờ du hành", subtitle: "Đạt 60 phút chìm đắm âm thanh", icon: "clock.fill", isUnlocked: mins >= 60.0, progressText: String(format: "%.1f / 60p", min(mins, 60.0))),
            AchievementItem(id: "ten_favorites", title: "Trái tim pha lê", subtitle: "Yêu thích 10 giai điệu tâm đắc", icon: "heart.fill", isUnlocked: favCount >= 10, progressText: "\(min(favCount, 10)) / 10 bài"),
            AchievementItem(id: "collector", title: "Nhà sưu tầm Crabking", subtitle: "Nhập 5 bài nhạc hoặc tách từ video", icon: "plus.circle.fill", isUnlocked: userCount >= 5, progressText: "\(min(userCount, 5)) / 5 bài"),
            AchievementItem(id: "curator", title: "Kiến trúc sư Playlist", subtitle: "Sở hữu từ 3 bộ sưu tập trở lên", icon: "music.note.list", isUnlocked: plCount >= 3, progressText: "\(min(plCount, 3)) / 3")
        ]
    }

    // MARK: - iOS 15.0+ -> iOS 18.7.2+ Audio & LRC File Importer
    func importAudioFile(from sourceURL: URL, defaultMood: TrackMood = .lofiChill) async -> Track? {
        isImporting = true
        importStatusMessage = "Đang nhập tệp âm thanh vào Subaru..."
        defer {
            isImporting = false
            importStatusMessage = ""
        }

        let accessing = sourceURL.startAccessingSecurityScopedResource()
        defer { if accessing { sourceURL.stopAccessingSecurityScopedResource() } }

        let ext = sourceURL.pathExtension.isEmpty ? "m4a" : sourceURL.pathExtension.lowercased()
        if ext == "lrc" || ext == "txt" {
            if let lrcContent = try? String(contentsOf: sourceURL, encoding: .utf8) {
                let baseName = sourceURL.deletingPathExtension().lastPathComponent.lowercased()
                if let idx = userTracks.firstIndex(where: { $0.title.lowercased().contains(baseName) }) {
                    userTracks[idx].lyricsLRC = lrcContent
                    saveState()
                } else if !userTracks.isEmpty {
                    userTracks[0].lyricsLRC = lrcContent
                    saveState()
                }
            }
            return nil
        }

        let newFileName = "track_\(UUID().uuidString).\(ext)"
        let destinationURL = audioFolderURL.appendingPathComponent(newFileName)

        do {
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destinationURL)

            let meta = extractAudioMetadataIOS15Safe(from: destinationURL)
            let waveform = extractWaveformSamples(from: destinationURL)
            let fallbackTitle = sourceURL.deletingPathExtension().lastPathComponent
                .replacingOccurrences(of: "_", with: " ")

            var savedArt: String? = nil
            if let artData = meta.artworkData {
                let artName = "art_\(UUID().uuidString).jpg"
                try? artData.write(to: artworkFolderURL.appendingPathComponent(artName), options: .atomic)
                savedArt = artName
            }

            let newTrack = Track(
                title: meta.title?.isEmpty == false ? meta.title! : fallbackTitle,
                artist: meta.artist?.isEmpty == false ? meta.artist! : "Subaru · Crabking",
                album: meta.album?.isEmpty == false ? meta.album! : "Subaru Local",
                duration: max(1.0, meta.duration),
                mood: defaultMood,
                sourceType: .localFile,
                localFileName: newFileName,
                artworkFileName: savedArt,
                accentHex: defaultMood.primaryHex,
                secondaryHex: "#F472B6",
                waveform: waveform,
                lyricsLRC: meta.lyrics ?? ""
            )

            userTracks.insert(newTrack, at: 0)
            saveState()
            Haptics.success()
            return newTrack
        } catch {
            return nil
        }
    }

    // MARK: - Video-to-Audio M4A Extractor (Works on iPhone 7 iOS 15.8.7 & iPhone 11 iOS 18.7.2)
    func extractAudioFromVideo(videoURL: URL, customTitle: String? = nil, mood: TrackMood = .anime) async -> Result<Track, Error> {
        isImporting = true
        importStatusMessage = "Đang tách nhạc M4A chất lượng cao từ video..."
        defer {
            isImporting = false
            importStatusMessage = ""
        }

        let accessing = videoURL.startAccessingSecurityScopedResource()
        defer { if accessing { videoURL.stopAccessingSecurityScopedResource() } }

        let tempInputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("vid_in_\(UUID().uuidString).\(videoURL.pathExtension.isEmpty ? "mp4" : videoURL.pathExtension)")
        try? FileManager.default.copyItem(at: videoURL, to: tempInputURL)
        defer { try? FileManager.default.removeItem(at: tempInputURL) }

        let asset = AVURLAsset(url: tempInputURL)
        let outFileName = "extracted_\(UUID().uuidString).m4a"
        let outURL = audioFolderURL.appendingPathComponent(outFileName)

        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            return .failure(NSError(domain: "Subaru", code: -1, userInfo: [NSLocalizedDescriptionKey: "Không thể khởi tạo bộ tách âm thanh M4A."]))
        }

        exportSession.outputURL = outURL
        exportSession.outputFileType = .m4a

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            exportSession.exportAsynchronously {
                continuation.resume()
            }
        }

        guard exportSession.status == .completed, FileManager.default.fileExists(atPath: outURL.path) else {
            let err = exportSession.error ?? NSError(domain: "Subaru", code: -2, userInfo: [NSLocalizedDescriptionKey: "Video không chứa kênh âm thanh hợp lệ."])
            return .failure(err)
        }

        var savedArtName: String? = nil
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 640, height: 640)
        if let cgImg = try? generator.copyCGImage(at: CMTime(seconds: 1.0, preferredTimescale: 600), actualTime: nil) {
            if let jpg = UIImage(cgImage: cgImg).jpegData(compressionQuality: 0.85) {
                let artName = "vid_art_\(UUID().uuidString).jpg"
                try? jpg.write(to: artworkFolderURL.appendingPathComponent(artName), options: .atomic)
                savedArtName = artName
            }
        }

        let meta = extractAudioMetadataIOS15Safe(from: outURL)
        let waveform = extractWaveformSamples(from: outURL)
        let cleanTitle = (customTitle?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 }
            ?? videoURL.deletingPathExtension().lastPathComponent

        let track = Track(
            title: cleanTitle,
            artist: "Subaru Video Studio · Crabking",
            album: "Extracted M4A",
            duration: max(1.0, meta.duration),
            mood: mood,
            sourceType: .localFile,
            localFileName: outFileName,
            artworkFileName: savedArtName,
            accentHex: mood.primaryHex,
            secondaryHex: "#38BDF8",
            waveform: waveform
        )

        userTracks.insert(track, at: 0)
        saveState()
        Haptics.success()
        return .success(track)
    }

    // MARK: - TikTok & Online Audio Link Importer
    func importFromWebLink(_ rawLink: String, customTitle: String? = nil, mood: TrackMood = .lofiChill) async -> Result<Track, Error> {
        let trimmed = rawLink.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let inputURL = URL(string: trimmed), inputURL.scheme?.hasPrefix("http") == true else {
            return .failure(NSError(domain: "Subaru", code: 400, userInfo: [NSLocalizedDescriptionKey: "Đường dẫn không hợp lệ (cần http/https)."]))
        }

        isImporting = true
        importStatusMessage = "Đang tải âm thanh từ liên kết về Subaru..."
        defer {
            isImporting = false
            importStatusMessage = ""
        }

        do {
            var targetAudioURL = inputURL
            var resolvedTitle = customTitle?.trimmingCharacters(in: .whitespacesAndNewlines)
            var resolvedArtist = "Subaru Online · Crabking"
            var coverImageURL: URL? = nil

            if trimmed.lowercased().contains("tiktok.com") || trimmed.lowercased().contains("douyin.com") {
                if let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                   let apiURL = URL(string: "https://www.tikwm.com/api/?url=\(encoded)") {
                    var req = URLRequest(url: apiURL)
                    req.timeoutInterval = 18
                    let (apiData, _) = try await URLSession.shared.data(for: req)
                    if let root = try? JSONSerialization.jsonObject(with: apiData) as? [String: Any],
                       let dataDict = root["data"] as? [String: Any] {
                        if let musicStr = (dataDict["music"] as? String) ?? (dataDict["play"] as? String),
                           let mURL = URL(string: musicStr) {
                            targetAudioURL = mURL
                        }
                        if resolvedTitle == nil || resolvedTitle?.isEmpty == true {
                            resolvedTitle = (dataDict["title"] as? String)
                        }
                        if let authorDict = dataDict["author"] as? [String: Any],
                           let nick = authorDict["nickname"] as? String {
                            resolvedArtist = "TikTok · \(nick)"
                        }
                        if let coverStr = dataDict["cover"] as? String {
                            coverImageURL = URL(string: coverStr)
                        }
                    }
                }
            }

            let (audioData, response) = try await URLSession.shared.data(from: targetAudioURL)
            guard audioData.count > 1024 else {
                throw NSError(domain: "Subaru", code: 422, userInfo: [NSLocalizedDescriptionKey: "Không nhận được dữ liệu âm thanh từ link này."])
            }

            let mime = (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Type")?.lowercased() ?? ""
            let ext: String
            if mime.contains("mpeg") || targetAudioURL.pathExtension.lowercased() == "mp3" { ext = "mp3" }
            else if mime.contains("wav") || targetAudioURL.pathExtension.lowercased() == "wav" { ext = "wav" }
            else { ext = "m4a" }

            let fileName = "web_\(UUID().uuidString).\(ext)"
            let destURL = audioFolderURL.appendingPathComponent(fileName)
            try audioData.write(to: destURL, options: .atomic)

            var savedArtName: String? = nil
            if let cURL = coverImageURL, let (imgData, _) = try? await URLSession.shared.data(from: cURL),
               UIImage(data: imgData) != nil {
                let artName = "web_art_\(UUID().uuidString).jpg"
                try? imgData.write(to: artworkFolderURL.appendingPathComponent(artName), options: .atomic)
                savedArtName = artName
            }

            let meta = extractAudioMetadataIOS15Safe(from: destURL)
            let waveform = extractWaveformSamples(from: destURL)
            let finalTitle = (resolvedTitle?.isEmpty == false ? resolvedTitle : meta.title) ?? targetAudioURL.deletingPathExtension().lastPathComponent

            let track = Track(
                title: finalTitle.isEmpty ? "Bản nhạc Subaru" : String(finalTitle.prefix(80)),
                artist: meta.artist ?? resolvedArtist,
                album: "Subaru Cloud",
                duration: max(1.0, meta.duration),
                mood: mood,
                sourceType: .localFile,
                localFileName: fileName,
                remoteURLString: trimmed,
                artworkFileName: savedArtName,
                accentHex: mood.primaryHex,
                secondaryHex: "#F472B6",
                waveform: waveform
            )

            userTracks.insert(track, at: 0)
            saveState()
            Haptics.success()
            return .success(track)
        } catch {
            return .failure(error)
        }
    }

    // MARK: - Save Custom Wallpaper File / Image
    func saveCustomWallpaperVideoFile(from sourceURL: URL) -> String? {
        let ext = sourceURL.pathExtension.isEmpty ? "mp4" : sourceURL.pathExtension
        let fname = "wallpaper_\(UUID().uuidString).\(ext)"
        let dest = customWallpaperFolderURL.appendingPathComponent(fname)
        do {
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: sourceURL, to: dest)
            return fname
        } catch {
            return nil
        }
    }

    func saveCustomWallpaperImage(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.88) else { return nil }
        let fname = "wallpaper_\(UUID().uuidString).jpg"
        let dest = customWallpaperFolderURL.appendingPathComponent(fname)
        do {
            try data.write(to: dest, options: .atomic)
            return fname
        } catch {
            return nil
        }
    }

    func saveUserAvatarImage(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.88) else { return }
        let fname = "avatar_\(UUID().uuidString).jpg"
        let dest = artworkFolderURL.appendingPathComponent(fname)
        if (try? data.write(to: dest, options: .atomic)) != nil {
            userAvatarFileName = fname
        }
    }

    func loadUserAvatarUIImage() -> UIImage? {
        guard let fname = userAvatarFileName else { return nil }
        return UIImage(contentsOfFile: artworkFolderURL.appendingPathComponent(fname).path)
    }

    func exportBackupJSON() -> URL? {
        let payload = LibraryBackupPayload(
            exportedAt: Date(),
            appName: AppConstants.appName,
            author: AppConstants.authorName,
            appVersion: AppConstants.appVersion,
            userName: userDisplayName,
            tracks: userTracks,
            playlists: playlists,
            history: history,
            activeDailyStreak: dailyStreak
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        guard let data = try? encoder.encode(payload) else { return nil }
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("Subaru_Crabking_Backup_\(Int(Date().timeIntervalSince1970)).json")
        try? data.write(to: tempURL, options: .atomic)
        return tempURL
    }

    func restoreBackupJSON(from url: URL) -> Bool {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url),
              let payload = try? JSONDecoder().decode(LibraryBackupPayload.self, from: data) else {
            return false
        }
        userDisplayName = payload.userName
        for pl in payload.playlists where !playlists.contains(where: { $0.id == pl.id }) {
            playlists.append(pl)
        }
        for h in payload.history where !history.contains(where: { $0.id == h.id }) {
            history.append(h)
        }
        history.sort { $0.playedAt > $1.playedAt }
        if history.count > 500 { history = Array(history.prefix(500)) }
        dailyStreak = max(dailyStreak, payload.activeDailyStreak)
        saveState()
        Haptics.success()
        return true
    }

    // MARK: - 100% iOS 15.8.7 & iOS 18.7.2 Compatible Metadata Reader
    private func extractAudioMetadataIOS15Safe(from url: URL) -> (title: String?, artist: String?, album: String?, lyrics: String?, artworkData: Data?, duration: TimeInterval) {
        let asset = AVURLAsset(url: url)
        let rawDur = CMTimeGetSeconds(asset.duration)
        let durSeconds = (rawDur.isFinite && rawDur > 0) ? rawDur : 0

        var title: String?
        var artist: String?
        var album: String?
        var artworkData: Data?
        let lyrics = asset.lyrics

        for item in asset.commonMetadata {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle:
                title = item.stringValue
            case .commonKeyArtist, .commonKeyCreator:
                artist = item.stringValue
            case .commonKeyAlbumName:
                album = item.stringValue
            case .commonKeyArtwork:
                artworkData = item.dataValue
            default:
                break
            }
        }
        return (title, artist, album, lyrics, artworkData, durSeconds)
    }

    private func extractWaveformSamples(from url: URL, barCount: Int = 64) -> [Float] {
        guard let file = try? AVAudioFile(forReading: url), file.length > 0 else {
            return Track.generateDefaultWaveform(seed: Int.random(in: 1...99), count: barCount)
        }
        let totalFrames = Int(file.length)
        let chunkFrames = max(256, min(4096, totalFrames / max(1, barCount)))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(chunkFrames)) else {
            return Track.generateDefaultWaveform(seed: 7, count: barCount)
        }

        var peaks = [Float](repeating: 0.15, count: barCount)
        for i in 0..<barCount {
            let startFrame = AVAudioFramePosition((Double(i) / Double(barCount)) * Double(max(1, totalFrames - chunkFrames)))
            file.framePosition = max(0, startFrame)
            do {
                try file.read(into: buffer, frameCount: AVAudioFrameCount(chunkFrames))
                if let ch = buffer.floatChannelData?[0] {
                    let count = Int(buffer.frameLength)
                    var sumSq: Float = 0
                    for s in 0..<count { sumSq += ch[s] * ch[s] }
                    peaks[i] = sqrt(sumSq / Float(max(1, count)))
                }
            } catch {
                peaks[i] = 0.18
            }
        }
        let maxPeak = max(0.001, peaks.max() ?? 1.0)
        return peaks.map { min(1.0, max(0.14, ($0 / maxPeak) * 0.92 + 0.08)) }
    }
}
