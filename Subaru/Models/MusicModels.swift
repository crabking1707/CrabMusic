import Foundation
import SwiftUI

// MARK: - Subaru × Crabking Official Constants
enum AppConstants {
    static let appName = "Subaru"
    static let authorName = "Crabking"
    static let authorCredit = "Subaru · Chế tác độc quyền bởi Crabking"
    static let authorBadge = "CRABKING EDITION"
    static let appVersion = "2.5.0"
    static let bundleIdentifier = "com.crabking.subaru"
    static let compatibilityNote = "Tương thích hoàn hảo iOS 15.8.7 (iPhone 7) → iOS 18.7.2 (iPhone 11) & mới hơn"
}

// MARK: - Track Mood (100% iOS 15+ SF Symbols)
enum TrackMood: String, Codable, CaseIterable, Identifiable {
    case lofiChill = "lofi_chill"
    case anime = "anime"
    case dreamy = "dreamy"
    case dramatic = "dramatic"
    case deepEmotion = "deep_emotion"
    case energetic = "energetic"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lofiChill: return "Lofi Chill"
        case .anime: return "Anime"
        case .dreamy: return "Mơ mộng"
        case .dramatic: return "Kịch tính"
        case .deepEmotion: return "Sâu lắng"
        case .energetic: return "Sôi động"
        }
    }

    var icon: String {
        switch self {
        case .lofiChill: return "cup.and.saucer.fill"
        case .anime: return "wand.and.stars"
        case .dreamy: return "sparkles"
        case .dramatic: return "bolt.fill"
        case .deepEmotion: return "moon.stars.fill"
        case .energetic: return "flame.fill"
        }
    }

    var primaryHex: String {
        switch self {
        case .lofiChill: return "#38BDF8"
        case .anime: return "#F472B6"
        case .dreamy: return "#5EEAD4"
        case .dramatic: return "#FB7185"
        case .deepEmotion: return "#A78BFA"
        case .energetic: return "#FBBF24"
        }
    }
}

enum TrackSourceType: String, Codable {
    case starterSynth
    case localFile
    case remoteStream
}

// MARK: - Track Model
struct Track: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var artist: String
    var album: String
    var duration: TimeInterval
    var mood: TrackMood
    var sourceType: TrackSourceType
    var localFileName: String?
    var remoteURLString: String?
    var artworkFileName: String?
    var bundledArtworkName: String?
    var accentHex: String
    var secondaryHex: String
    var waveform: [Float]
    var lyricsLRC: String
    var isFavorite: Bool
    var isStarterTrack: Bool
    var synthPresetID: Int?
    var playCount: Int
    var lastPlayedAt: Date?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        artist: String,
        album: String = "Subaru × Crabking",
        duration: TimeInterval,
        mood: TrackMood = .lofiChill,
        sourceType: TrackSourceType,
        localFileName: String? = nil,
        remoteURLString: String? = nil,
        artworkFileName: String? = nil,
        bundledArtworkName: String? = nil,
        accentHex: String = "#38BDF8",
        secondaryHex: String = "#F472B6",
        waveform: [Float] = Track.generateDefaultWaveform(seed: 1),
        lyricsLRC: String = "",
        isFavorite: Bool = false,
        isStarterTrack: Bool = false,
        synthPresetID: Int? = nil,
        playCount: Int = 0,
        lastPlayedAt: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.mood = mood
        self.sourceType = sourceType
        self.localFileName = localFileName
        self.remoteURLString = remoteURLString
        self.artworkFileName = artworkFileName
        self.bundledArtworkName = bundledArtworkName
        self.accentHex = accentHex
        self.secondaryHex = secondaryHex
        self.waveform = waveform
        self.lyricsLRC = lyricsLRC
        self.isFavorite = isFavorite
        self.isStarterTrack = isStarterTrack
        self.synthPresetID = synthPresetID
        self.playCount = playCount
        self.lastPlayedAt = lastPlayedAt
        self.createdAt = createdAt
    }

    static func generateDefaultWaveform(seed: Int, count: Int = 64) -> [Float] {
        var values: [Float] = []
        values.reserveCapacity(count)
        for i in 0..<count {
            let phase1 = sin(Double(i) * 0.29 + Double(seed) * 1.3)
            let phase2 = cos(Double(i) * 0.63 + Double(seed) * 0.7)
            let envelope = sin(Double(i) / Double(max(1, count - 1)) * .pi)
            let raw = 0.22 + 0.45 * abs(phase1) * envelope + 0.28 * abs(phase2)
            values.append(Float(min(1.0, max(0.14, raw))))
        }
        return values
    }
}

// MARK: - Synced Lyric Line (.LRC Parser)
struct LyricLine: Identifiable, Equatable {
    let id = UUID()
    let time: TimeInterval
    let text: String

    static func parse(lrc: String, totalDuration: TimeInterval) -> [LyricLine] {
        let trimmed = lrc.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        var timedLines: [LyricLine] = []
        var plainLines: [String] = []

        let rawLines = trimmed.components(separatedBy: .newlines)
        let pattern = #"\[(\d{1,2}):(\d{2})(?:[\.:](\d{1,3}))?\](.*)"#
        let regex = try? NSRegularExpression(pattern: pattern)

        for raw in rawLines {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
            if let match = regex?.firstMatch(in: line, range: nsRange),
               let minRange = Range(match.range(at: 1), in: line),
               let secRange = Range(match.range(at: 2), in: line),
               let textRange = Range(match.range(at: 4), in: line) {
                let minutes = Double(line[minRange]) ?? 0
                let seconds = Double(line[secRange]) ?? 0
                var fraction: Double = 0
                if match.range(at: 3).location != NSNotFound,
                   let fracRange = Range(match.range(at: 3), in: line) {
                    let fracStr = String(line[fracRange])
                    let divisor = pow(10.0, Double(fracStr.count))
                    fraction = (Double(fracStr) ?? 0) / divisor
                }
                let content = String(line[textRange]).trimmingCharacters(in: .whitespaces)
                if !content.isEmpty {
                    timedLines.append(LyricLine(time: minutes * 60 + seconds + fraction, text: content))
                }
            } else if !line.hasPrefix("[") {
                plainLines.append(line)
            }
        }

        if !timedLines.isEmpty {
            return timedLines.sorted { $0.time < $1.time }
        }

        guard !plainLines.isEmpty else { return [] }
        let safeDuration = max(totalDuration, Double(plainLines.count) * 4.0)
        let step = safeDuration / Double(plainLines.count + 1)
        return plainLines.enumerated().map { idx, text in
            LyricLine(time: Double(idx) * step + 1.0, text: text)
        }
    }

    static func activeLineText(lrc: String, currentTime: TimeInterval, duration: TimeInterval) -> String? {
        let parsed = parse(lrc: lrc, totalDuration: duration)
        guard !parsed.isEmpty else { return nil }
        var active = parsed[0].text
        for line in parsed {
            if currentTime + 0.18 >= line.time {
                active = line.text
            } else {
                break
            }
        }
        return active
    }
}

// MARK: - Playlist
struct Playlist: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var subtitle: String
    var iconName: String
    var accentHex: String
    var customCoverFileName: String?
    var trackIDs: [UUID]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        subtitle: String = "Bộ sưu tập Subaru",
        iconName: String = "music.note.list",
        accentHex: String = "#38BDF8",
        customCoverFileName: String? = nil,
        trackIDs: [UUID] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.iconName = iconName
        self.accentHex = accentHex
        self.customCoverFileName = customCoverFileName
        self.trackIDs = trackIDs
        self.createdAt = createdAt
    }
}

// MARK: - Listening History Entry
struct ListeningHistoryEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var trackID: UUID
    var trackTitle: String
    var artist: String
    var mood: TrackMood
    var playedAt: Date
    var listenedSeconds: TimeInterval

    init(
        id: UUID = UUID(),
        trackID: UUID,
        trackTitle: String,
        artist: String,
        mood: TrackMood,
        playedAt: Date = Date(),
        listenedSeconds: TimeInterval
    ) {
        self.id = id
        self.trackID = trackID
        self.trackTitle = trackTitle
        self.artist = artist
        self.mood = mood
        self.playedAt = playedAt
        self.listenedSeconds = listenedSeconds
    }
}

// MARK: - 10-Band Graphic Equalizer Preset
struct EQPreset: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var icon: String
    var gains: [Float]

    static let frequencies: [Float] = [32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    static let frequencyLabels: [String] = ["32", "64", "125", "250", "500", "1K", "2K", "4K", "8K", "16K"]

    static let allPresets: [EQPreset] = [
        EQPreset(id: "flat", name: "Nguyên bản", icon: "slider.horizontal.3", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
        EQPreset(id: "subaru_signature", name: "Crabking Signature", icon: "crown.fill", gains: [5.5, 4.5, 2.0, 0.5, 1.5, 3.0, 4.0, 4.5, 5.0, 4.5]),
        EQPreset(id: "bass_extreme", name: "Siêu Trầm Bass", icon: "speaker.wave.3.fill", gains: [8.5, 7.5, 5.5, 2.5, 0, -0.5, 0.5, 1.5, 2.0, 2.0]),
        EQPreset(id: "lofi_warm", name: "Lofi Chill Ấm", icon: "cup.and.saucer.fill", gains: [4.0, 4.5, 3.5, 2.0, 0.5, -1.0, -2.0, -3.0, -4.0, -5.0]),
        EQPreset(id: "crystal_vocal", name: "Giọng Hát Pha Lê", icon: "mic.fill", gains: [-2.0, -1.5, -0.5, 1.5, 4.0, 5.5, 4.5, 3.0, 2.0, 1.5]),
        EQPreset(id: "anime_vivid", name: "Anime Sống Động", icon: "sparkles", gains: [4.5, 3.5, 1.5, 0.5, 2.0, 3.5, 4.5, 5.0, 4.5, 4.0]),
        EQPreset(id: "cinema_dramatic", name: "Kịch Tính Cinema", icon: "bolt.fill", gains: [7.5, 6.5, 3.5, 0.0, -1.5, 0.5, 2.5, 4.5, 5.5, 5.0]),
        EQPreset(id: "dreamy_air", name: "Mơ Mộng Không Gian", icon: "cloud.moon.fill", gains: [3.0, 2.5, 1.0, 0.0, 1.0, 2.0, 3.5, 5.0, 6.0, 6.5]),
        EQPreset(id: "night_soft", name: "Đêm Khuya Êm Dịu", icon: "moon.zzz.fill", gains: [3.5, 3.0, 1.5, 0.5, -0.5, -1.5, -1.5, -1.0, 0.0, 0.5])
    ]
}

// MARK: - Live Particle Shader Overlays
enum ParticleOverlayStyle: String, Codable, CaseIterable, Identifiable {
    case none
    case rainOnGlass
    case sakuraPetals
    case starlightMeteors
    case crimsonLightning
    case auroraFireflies
    case cosmicNebula
    case crystalOcean
    case synthwaveGrid
    case minimalSparkles

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: return "Không phủ hạt (Video thuần)"
        case .rainOnGlass: return "Mưa rơi trên kính & Bokeh"
        case .sakuraPetals: return "Hoa anh đào bay trong gió"
        case .starlightMeteors: return "Sao băng & Bụi ngân hà"
        case .crimsonLightning: return "Tia chớp & Tàn lửa kịch tính"
        case .auroraFireflies: return "Cực quang & Đom đóm mơ mộng"
        case .cosmicNebula: return "Tinh vân vũ trụ sâu"
        case .crystalOcean: return "Sóng đại dương pha lê"
        case .synthwaveGrid: return "Lưới điện tử Synthwave"
        case .minimalSparkles: return "Bụi pha lê lấp lánh"
        }
    }
}

// MARK: - 18 Live Video & Animated Background Worlds
struct LiveBackgroundScene: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var subtitle: String
    var category: String
    var bundledVideoName: String?
    var assetImageName: String?
    var particleStyle: ParticleOverlayStyle
    var gradientHexes: [String]
    var isCustomMedia: Bool

    var isLiveVideo: Bool {
        bundledVideoName != nil || isCustomMedia
    }

    static let builtInScenes: [LiveBackgroundScene] = [
        // --- REAL BUNDLED LIVE MP4 ANIME GIRL & LOFI VIDEOS ---
        LiveBackgroundScene(
            id: "video_anime_sky",
            title: "VIDEO · Anime Girl Ngắm Bầu Trời",
            subtitle: "Video chuyển động thực: Cô gái đứng bên sân ga ngắm mây hoàng hôn bay",
            category: "Video Anime",
            bundledVideoName: "vid_anime_sky",
            assetImageName: "bg_anime_sakura",
            particleStyle: .minimalSparkles,
            gradientHexes: ["#111A3A", "#3B2667", "#F472B6"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "video_anime_train",
            title: "VIDEO · Nữ Sinh Trên Tàu Chiều Tà",
            subtitle: "Video chuyển động thực: Nhóm nữ sinh Anime lắc lư theo nhịp tàu âm nhạc",
            category: "Video Anime",
            bundledVideoName: "vid_anime_train",
            assetImageName: "bg_anime_lofi",
            particleStyle: .none,
            gradientHexes: ["#1E1328", "#5B2A4A", "#FB923C"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "video_anime_window",
            title: "VIDEO · Anime Girl Cửa Sổ Trăng Sao",
            subtitle: "Video Lofi cổ điển: Tóc gió bay nhẹ bên khung cửa đêm đầy sao băng",
            category: "Video Anime",
            bundledVideoName: "vid_anime_window",
            assetImageName: "bg_anime_starlight",
            particleStyle: .starlightMeteors,
            gradientHexes: ["#0B0F2E", "#261C58", "#6D28D9"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "video_lofi_rain",
            title: "VIDEO · Đêm Mưa Rừng Phép Thuật",
            subtitle: "Video chuyển động thực: Mưa rơi trắng xóa cực chill thư giãn ban đêm",
            category: "Video Anime",
            bundledVideoName: "vid_lofi_rain",
            assetImageName: "bg_lofi_cafe",
            particleStyle: .rainOnGlass,
            gradientHexes: ["#0B192C", "#1E3E62", "#0F172A"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "video_starry_night",
            title: "VIDEO · Đêm Ngàn Sao Huyền Ảo",
            subtitle: "Video chuyển động thực: Dải ngân hà lấp lánh trên thảo nguyên đêm",
            category: "Video Anime",
            bundledVideoName: "vid_starry_night",
            assetImageName: "bg_dreamy_aurora",
            particleStyle: .auroraFireflies,
            gradientHexes: ["#040B1E", "#13295E", "#2DD4BF"],
            isCustomMedia: false
        ),

        // --- 4K ANIME GIRL + 60FPS LIVE PARTICLE WORLDS ---
        LiveBackgroundScene(
            id: "anime_lofi_study",
            title: "Anime Girl · Tai Nghe Phát Sáng",
            subtitle: "Cô gái đeo tai nghe Cyan bên khung cửa nắng Lofi",
            category: "Anime Girl",
            bundledVideoName: nil,
            assetImageName: "bg_anime_lofi",
            particleStyle: .minimalSparkles,
            gradientHexes: ["#0D182E", "#1D3557", "#38BDF8"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "anime_tokyo_umbrella",
            title: "Anime Girl · Mưa Đêm Neon Tokyo",
            subtitle: "Chiếc ô trong suốt dưới cơn mưa phố đêm lung linh",
            category: "Anime Girl",
            bundledVideoName: nil,
            assetImageName: "bg_anime_rain",
            particleStyle: .rainOnGlass,
            gradientHexes: ["#0D1326", "#1F2242", "#2C1838"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "anime_sakura_sunset",
            title: "Anime Girl · Hoàng Hôn Anh Đào",
            subtitle: "Sân thượng chiều tím hồng ngập cánh hoa sakura bay",
            category: "Anime Girl",
            bundledVideoName: nil,
            assetImageName: "bg_anime_sakura",
            particleStyle: .sakuraPetals,
            gradientHexes: ["#2A1237", "#6B2D5C", "#F08A5D"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "anime_starry_sea",
            title: "Anime Girl · Trạm Không Gian Sao",
            subtitle: "Ngắm nhìn Trái Đất phát sáng & sao băng từ quỹ đạo",
            category: "Anime Girl",
            bundledVideoName: nil,
            assetImageName: "bg_anime_starlight",
            particleStyle: .starlightMeteors,
            gradientHexes: ["#070B24", "#17235C", "#3B1F5E"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "anime_ocean_breeze",
            title: "Anime Girl · Gió Biển Chiều Tà",
            subtitle: "Đeo tai nghe lắng nghe sóng vỗ nơi cầu gỗ bình yên",
            category: "Anime Girl",
            bundledVideoName: nil,
            assetImageName: "bg_anime_ocean",
            particleStyle: .auroraFireflies,
            gradientHexes: ["#0F1E36", "#274060", "#4A5878"],
            isCustomMedia: false
        ),

        // --- LOFI CHILL, DREAMY & DRAMATIC ---
        LiveBackgroundScene(
            id: "lofi_vinyl_cafe",
            title: "Lofi Chill · Quán Cà Phê Đêm Mưa",
            subtitle: "Quán Lo-Fi Nhật Bản ánh đèn vàng ấm trên phố ướt mưa",
            category: "Lofi & Mơ mộng",
            bundledVideoName: nil,
            assetImageName: "bg_lofi_cafe",
            particleStyle: .rainOnGlass,
            gradientHexes: ["#1A1423", "#3D2645", "#241934"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "lofi_cat_turntable",
            title: "Lofi Chill · Phòng Thu & Mèo Đen",
            subtitle: "Bàn xoay đĩa than, chú mèo nhỏ và giai điệu ấm áp",
            category: "Lofi & Mơ mộng",
            bundledVideoName: nil,
            assetImageName: "bg_lofi_room",
            particleStyle: .minimalSparkles,
            gradientHexes: ["#22131F", "#3F1E2E", "#1B1528"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "dreamy_aurora_valley",
            title: "Mơ Mộng · Trăng Hồng Bờ Biển Đêm",
            subtitle: "Ánh trăng hồng huyền ảo, mây tím & đom đóm bay",
            category: "Lofi & Mơ mộng",
            bundledVideoName: nil,
            assetImageName: "bg_dreamy_aurora",
            particleStyle: .auroraFireflies,
            gradientHexes: ["#1E0B30", "#5C1B58", "#221C4E"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "dramatic_crimson_storm",
            title: "Kịch Tính · Phố Đèn Lồng Bão Đêm",
            subtitle: "Tia chớp đỏ-tím đánh theo nhịp Bass & tàn lửa bay",
            category: "Kịch tính",
            bundledVideoName: nil,
            assetImageName: "bg_dramatic_storm",
            particleStyle: .crimsonLightning,
            gradientHexes: ["#12040E", "#3B0A26", "#1A0B2E"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "dramatic_synthwave_grid",
            title: "Kịch Tính · Lưới Điện Tử Cyberpunk",
            subtitle: "Mặt trời Neon & đường chân trời 3D chuyển động",
            category: "Kịch tính",
            bundledVideoName: nil,
            assetImageName: nil,
            particleStyle: .synthwaveGrid,
            gradientHexes: ["#0D0221", "#261447", "#650D4A"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "crystal_liquid_ocean",
            title: "Mơ Mộng · Đại Dương Pha Lê",
            subtitle: "Sóng ánh sáng sinh học phản quang Liquid Glass",
            category: "Lofi & Mơ mộng",
            bundledVideoName: nil,
            assetImageName: nil,
            particleStyle: .crystalOcean,
            gradientHexes: ["#041424", "#0C3B5E", "#1F2041"],
            isCustomMedia: false
        ),
        LiveBackgroundScene(
            id: "custom_user_media",
            title: "Video / Ảnh Động Của Riêng Bạn",
            subtitle: "Nhập bất kỳ Video MP4/MOV Anime Girl hoặc ảnh nào từ máy",
            category: "Cá nhân",
            bundledVideoName: nil,
            assetImageName: nil,
            particleStyle: .minimalSparkles,
            gradientHexes: ["#140E26", "#2A1B4E", "#111A30"],
            isCustomMedia: true
        )
    ]
}

// MARK: - Subaru Liquid Glass Prism Palettes
struct ColorThemePreset: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var primaryHex: String
    var secondaryHex: String
    var glowHex: String

    static let presets: [ColorThemePreset] = [
        ColorThemePreset(id: "subaru_cyan_rose", name: "Subaru Băng Hồng", primaryHex: "#38BDF8", secondaryHex: "#F472B6", glowHex: "#06B6D4"),
        ColorThemePreset(id: "aurora_mint", name: "Cực Quang Ngọc", primaryHex: "#5EEAD4", secondaryHex: "#818CF8", glowHex: "#2DD4BF"),
        ColorThemePreset(id: "sakura_dream", name: "Anh Đào Đêm", primaryHex: "#F9A8D4", secondaryHex: "#C084FC", glowHex: "#EC4899"),
        ColorThemePreset(id: "crimson_eclipse", name: "Huyết Nguyệt", primaryHex: "#FB7185", secondaryHex: "#F59E0B", glowHex: "#F43F5E"),
        ColorThemePreset(id: "royal_amethyst", name: "Thạch Anh Tím", primaryHex: "#C084FC", secondaryHex: "#38BDF8", glowHex: "#A855F7"),
        ColorThemePreset(id: "crabking_gold", name: "Hoàng Kim Crabking", primaryHex: "#FDE047", secondaryHex: "#FB923C", glowHex: "#F59E0B")
    ]
}

enum HeartBurstStyle: String, Codable, CaseIterable, Identifiable {
    case crystalSparks = "crystal"
    case starlight = "starlight"
    case sakura = "sakura"
    case off = "off"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .crystalSparks: return "Pha lê"
        case .starlight: return "Ánh sao"
        case .sakura: return "Hoa đào"
        case .off: return "Tắt"
        }
    }

    var icon: String {
        switch self {
        case .crystalSparks: return "sparkles"
        case .starlight: return "star.fill"
        case .sakura: return "leaf.fill"
        case .off: return "xmark"
        }
    }
}

enum GlassIntensityStyle: String, Codable, CaseIterable, Identifiable {
    case crystalClear = "crystal_clear"
    case liquidFrost = "liquid_frost"
    case obsidianDeep = "obsidian_deep"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .crystalClear: return "Kính Trong Xem Video"
        case .liquidFrost: return "Lăng Kính Sương"
        case .obsidianDeep: return " Hắc Diện Thạch"
        }
    }
}

enum BrandEmblemChoice: String, Codable, CaseIterable, Identifiable {
    case crown = "crown"
    case subaruStar = "star"
    case music = "music"
    case moon = "moon"
    case heart = "heart"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .crown: return "Crabking"
        case .subaruStar: return "Subaru"
        case .music: return "Sóng nhạc"
        case .moon: return "Trăng sao"
        case .heart: return "Trái tim"
        }
    }

    var symbol: String {
        switch self {
        case .crown: return "crown.fill"
        case .subaruStar: return "sparkles"
        case .music: return "waveform"
        case .moon: return "moon.stars.fill"
        case .heart: return "heart.fill"
        }
    }
}

struct AchievementItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let isUnlocked: Bool
    let progressText: String
}

struct LibraryBackupPayload: Codable {
    var exportedAt: Date
    var appName: String
    var author: String
    var appVersion: String
    var userName: String
    var tracks: [Track]
    var playlists: [Playlist]
    var history: [ListeningHistoryEntry]
    var activeDailyStreak: Int
}
