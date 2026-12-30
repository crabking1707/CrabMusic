import Foundation
import AVFoundation

enum StarterMusicSynthesizer {
    struct SynthRecipe {
        let id: Int
        let title: String
        let artist: String
        let album: String
        let mood: TrackMood
        let bpm: Double
        let duration: TimeInterval
        let chordProgression: [[Double]]
        let melodyScale: [Double]
        let accentHex: String
        let secondaryHex: String
        let bundledArtwork: String?
        let lyricsLRC: String
    }

    static let starterRecipes: [SynthRecipe] = [
        SynthRecipe(
            id: 1,
            title: "Hoàng Hôn Sân Ga Subaru",
            artist: "Crabking · Subaru Original",
            album: "Subaru Prism Vol.1",
            mood: .anime,
            bpm: 86,
            duration: 92,
            chordProgression: [
                [53, 57, 60, 64],
                [55, 59, 62, 67],
                [52, 55, 59, 62],
                [57, 60, 64, 67]
            ],
            melodyScale: [72, 74, 76, 79, 81, 84, 81, 76],
            accentHex: "#38BDF8",
            secondaryHex: "#F472B6",
            bundledArtwork: "bg_anime_sakura",
            lyricsLRC: """
            [00:02.00]Ánh chiều buông xuống sân ga ngập mây hồng...
            [00:10.50]Đeo tai nghe Subaru lắng nghe nhịp gió bay
            [00:19.00]Từng lăng kính pha lê phản chiếu bầu trời tuổi trẻ
            [00:28.00]Giai điệu độc quyền chế tác bởi Crabking
            [00:38.00]Dù chuyến tàu đi qua bao mùa hoa nở rộ
            [00:48.00]Thanh âm trong trẻo này vẫn giữ trọn cảm xúc
            [00:59.00]Thả hồn theo từng khung hình Anime sống động...
            [01:12.00]Subaru × Crabking · Vũ trụ âm nhạc của riêng bạn
            """
        ),
        SynthRecipe(
            id: 2,
            title: "Mưa Đêm Khung Cửa Lofi",
            artist: "Crabking · Midnight Tokyo",
            album: "Subaru Lofi Sessions",
            mood: .lofiChill,
            bpm: 75,
            duration: 96,
            chordProgression: [
                [57, 60, 64, 67],
                [53, 57, 60, 64],
                [48, 55, 60, 64],
                [55, 59, 62, 65]
            ],
            melodyScale: [69, 72, 74, 76, 79, 81, 79, 76],
            accentHex: "#5EEAD4",
            secondaryHex: "#818CF8",
            bundledArtwork: "bg_anime_rain",
            lyricsLRC: """
            [00:02.00]Ngoài hiên mưa rơi nhẹ trên phố Tokyo...
            [00:10.00]Ánh đèn Neon nhòe qua tấm kính mờ sương
            [00:18.50]Một tách trà nóng cùng bản Lofi êm ái
            [00:27.00]Bỏ lại sau lưng bao bộn bề vội vã ban ngày
            [00:36.00]Từng giọt âm thanh thấm sâu vào khoảng lặng
            [00:46.00]Chế tác tỉ mỉ bởi Crabking trên nền Liquid Glass
            [00:58.00]Đêm bình yên bên khung cửa sổ mưa rơi...
            """
        ),
        SynthRecipe(
            id: 3,
            title: "Chuyến Tàu Thiên Hà Sao Băng",
            artist: "Crabking · Astral Horizon",
            album: "Subaru Starlight",
            mood: .dreamy,
            bpm: 72,
            duration: 98,
            chordProgression: [
                [50, 53, 57, 60],
                [58, 62, 65, 69],
                [53, 57, 60, 65],
                [57, 60, 64, 69]
            ],
            melodyScale: [74, 77, 81, 84, 86, 84, 81, 77],
            accentHex: "#818CF8",
            secondaryHex: "#38BDF8",
            bundledArtwork: "bg_anime_starlight",
            lyricsLRC: """
            [00:02.50]Con tàu lướt nhẹ xuyên qua biển sao ngân hà
            [00:11.50]Ánh trăng khuyết soi nghiêng qua khung cửa kính
            [00:21.00]Một vệt sao băng rực sáng giữa trời đêm thẳm
            [00:31.00]Gửi ngàn ước mơ bay vào quỹ đạo Subaru
            [00:42.00]Âm thanh vòm 8D xoay tròn quanh tâm trí
            [00:55.00]Đắm chìm trong không gian huyền ảo của Crabking...
            """
        ),
        SynthRecipe(
            id: 4,
            title: "Bão Sấm Đèn Lồng Đêm Đỏ",
            artist: "Crabking · Crimson Pulse",
            album: "Subaru Dramatic",
            mood: .dramatic,
            bpm: 126,
            duration: 88,
            chordProgression: [
                [45, 52, 57, 60],
                [41, 48, 53, 57],
                [43, 50, 55, 59],
                [40, 47, 52, 56]
            ],
            melodyScale: [69, 72, 76, 77, 79, 81, 76, 72],
            accentHex: "#FB7185",
            secondaryHex: "#F59E0B",
            bundledArtwork: "bg_dramatic_storm",
            lyricsLRC: """
            [00:01.50]Tia chớp đỏ bừng sáng trên khu phố đèn lồng!
            [00:09.00]Nhịp Bass cực đại đánh thức nguồn năng lượng
            [00:17.50]Tăng dải trầm EQ 10 kênh lên hết cỡ
            [00:26.00]Không lùi bước trước cơn bão đêm rực lửa!
            [00:36.00]Subaru × Crabking · Bản giao hưởng điện tử kịch tính
            [00:48.00]Bứt phá qua mọi giới hạn âm thanh!
            """
        ),
        SynthRecipe(
            id: 5,
            title: "Góc Quán Đĩa Than 2 Giờ Sáng",
            artist: "Crabking · Vinyl Cafe",
            album: "Subaru Chillhop",
            mood: .lofiChill,
            bpm: 70,
            duration: 94,
            chordProgression: [
                [52, 55, 59, 62],
                [57, 61, 64, 67],
                [50, 54, 57, 61],
                [59, 62, 66, 69]
            ],
            melodyScale: [67, 71, 74, 76, 78, 76, 74, 71],
            accentHex: "#FBBF24",
            secondaryHex: "#C084FC",
            bundledArtwork: "bg_lofi_cafe",
            lyricsLRC: """
            [00:02.00]Hai giờ sáng, quán nhỏ chỉ còn ánh đèn vàng ấm
            [00:11.00]Chiếc kim bạc chạm nhẹ lên rãnh đĩa than xoay
            [00:21.00]Tiếng mưa rì rào hòa cùng hương cà phê đắng nhẹ
            [00:32.00]Giữ lại cho riêng mình một góc bình yên...
            [00:45.00]Subaru Vinyl Studio · Chế tác bởi Crabking
            """
        ),
        SynthRecipe(
            id: 6,
            title: "Gió Biển & Ánh Trăng Hồng",
            artist: "Crabking · Ocean Dream",
            album: "Subaru Dreamscape",
            mood: .dreamy,
            bpm: 80,
            duration: 92,
            chordProgression: [
                [48, 55, 59, 64],
                [57, 60, 64, 67],
                [53, 57, 60, 64],
                [55, 59, 62, 67]
            ],
            melodyScale: [72, 76, 79, 83, 84, 79, 76, 74],
            accentHex: "#2DD4BF",
            secondaryHex: "#F472B6",
            bundledArtwork: "bg_anime_ocean",
            lyricsLRC: """
            [00:02.00]Sóng vỗ dạt dào dưới chân cầu gỗ chiều tà
            [00:12.00]Vầng trăng hồng nhô lên từ phía chân trời tím
            [00:23.00]Gió biển mang theo lời ca dịu êm như giấc mộng
            [00:35.00]Nhắm mắt lại và trôi cùng làn sóng pha lê...
            """
        ),
        SynthRecipe(
            id: 7,
            title: "Vận Tốc Ánh Sáng Nightcore",
            artist: "Crabking · Hyper Synth",
            album: "Subaru Overdrive",
            mood: .energetic,
            bpm: 132,
            duration: 86,
            chordProgression: [
                [46, 53, 58, 61],
                [42, 49, 54, 58],
                [44, 51, 56, 60],
                [41, 48, 53, 57]
            ],
            melodyScale: [70, 73, 77, 78, 82, 85, 82, 77],
            accentHex: "#FB923C",
            secondaryHex: "#EC4899",
            bundledArtwork: "bg_lofi_room",
            lyricsLRC: """
            [00:01.50]Tăng tốc xuyên qua đại lộ ánh sáng Neon!
            [00:10.00]Nhịp tim hòa cùng từng đợt sóng nhạc rực cháy
            [00:21.00]Không có điểm dừng trên hành trình Subaru!
            [00:34.00]Crabking Sound Engine · Sôi động từng khoảnh khắc!
            """
        ),
        SynthRecipe(
            id: 8,
            title: "Dạ Khúc Dương Cầm Trăng Khuyết",
            artist: "Crabking · Nocturne",
            album: "Subaru Deep Night",
            mood: .deepEmotion,
            bpm: 66,
            duration: 96,
            chordProgression: [
                [49, 56, 61, 64],
                [45, 52, 57, 61],
                [47, 54, 59, 63],
                [44, 51, 56, 60]
            ],
            melodyScale: [73, 76, 78, 80, 85, 80, 76, 75],
            accentHex: "#C084FC",
            secondaryHex: "#38BDF8",
            bundledArtwork: "bg_dreamy_aurora",
            lyricsLRC: """
            [00:03.00]Khi màn đêm buông xuống dịu dàng bên khung cửa
            [00:14.00]Từng phím dương cầm ngân lên ký ức xa xăm
            [00:26.00]Lắng nghe trái tim mình giữa khoảng trời tĩnh lặng
            [00:40.00]Chúc bạn một đêm ngon giấc cùng Subaru · Crabking...
            """
        )
    ]

    static func cacheDirectory() -> URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let dir = caches.appendingPathComponent("SubaruStarterAudio", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static func buildDefaultStarterTracks() -> [Track] {
        starterRecipes.map { recipe in
            Track(
                title: recipe.title,
                artist: recipe.artist,
                album: recipe.album,
                duration: recipe.duration,
                mood: recipe.mood,
                sourceType: .starterSynth,
                bundledArtworkName: recipe.bundledArtwork,
                accentHex: recipe.accentHex,
                secondaryHex: recipe.secondaryHex,
                waveform: Track.generateDefaultWaveform(seed: recipe.id * 7),
                lyricsLRC: recipe.lyricsLRC,
                isFavorite: recipe.id <= 3,
                isStarterTrack: true,
                synthPresetID: recipe.id
            )
        }
    }

    static func ensureAudioFile(for presetID: Int) -> URL? {
        guard let recipe = starterRecipes.first(where: { $0.id == presetID }) else { return nil }
        let fileURL = cacheDirectory().appendingPathComponent("subaru_starter_\(recipe.id).wav")
        if FileManager.default.fileExists(atPath: fileURL.path) {
            return fileURL
        }
        do {
            try synthesizeStereoWAV(recipe: recipe, destination: fileURL)
            return fileURL
        } catch {
            return nil
        }
    }

    private static func midiToHz(_ midi: Double) -> Double {
        440.0 * pow(2.0, (midi - 69.0) / 12.0)
    }

    private static func synthesizeStereoWAV(recipe: SynthRecipe, destination: URL) throws {
        let sampleRate = 44100
        let totalSamples = Int(recipe.duration) * sampleRate
        var pcm = [Int16](repeating: 0, count: totalSamples * 2)

        let beatSec = 60.0 / recipe.bpm
        let barSec = beatSec * 4.0
        let eighthSec = beatSec * 0.5

        let chordFreqs: [[Double]] = recipe.chordProgression.map { $0.map { midiToHz($0) } }
        let melFreqs: [Double] = recipe.melodyScale.map { midiToHz($0) }

        let isDramatic = (recipe.mood == .dramatic || recipe.mood == .energetic)
        let invSR = 1.0 / Double(sampleRate)
        let twoPi = Double.pi * 2.0
        var noiseSeed: UInt32 = UInt32(recipe.id * 9781 + 12345)

        pcm.withUnsafeMutableBufferPointer { buf in
            for n in 0..<totalSamples {
                let t = Double(n) * invSR
                var masterEnv = 1.0
                if t < 1.8 {
                    masterEnv = t / 1.8
                } else if t > recipe.duration - 3.2 {
                    masterEnv = max(0.0, (recipe.duration - t) / 3.2)
                }

                let barIndex = Int(t / barSec) % chordFreqs.count
                let chord = chordFreqs[barIndex]
                let barPos = t.truncatingRemainder(dividingBy: barSec)
                let beatPos = t.truncatingRemainder(dividingBy: beatSec)
                let beatInBar = Int(barPos / beatSec)

                let padEnv = min(1.0, barPos / 0.12) * exp(-barPos * 0.35)
                var padL = 0.0
                var padR = 0.0
                for (cIdx, freq) in chord.enumerated() {
                    let s1 = sin(twoPi * freq * t)
                    let s2 = sin(twoPi * (freq * 1.003) * t + Double(cIdx) * 0.6)
                    let overtone = 0.18 * sin(twoPi * freq * 2.0 * t) * exp(-barPos * 1.4)
                    padL += (s1 + overtone) * 0.115 * padEnv
                    padR += (s2 + overtone) * 0.115 * padEnv
                }

                let rootFreq = chord[0] * 0.5
                let bassEnv = min(1.0, beatPos / 0.025) * exp(-beatPos * (isDramatic ? 3.8 : 2.1))
                let bassSample = (sin(twoPi * rootFreq * t) + 0.32 * tanh(sin(twoPi * rootFreq * 2.0 * t) * 1.6)) * 0.24 * bassEnv

                let eighthIdx = Int(t / eighthSec)
                let eighthPos = t.truncatingRemainder(dividingBy: eighthSec)
                let melNoteIdx = (eighthIdx + barIndex * 2) % melFreqs.count
                let melFreq = melFreqs[melNoteIdx]
                let pluckEnv = min(1.0, eighthPos / 0.012) * exp(-eighthPos * (isDramatic ? 6.5 : 4.2))
                let bell = (sin(twoPi * melFreq * t) + 0.28 * sin(twoPi * melFreq * 2.0 * t) * exp(-eighthPos * 9.0)) * 0.155 * pluckEnv
                let panShift = 0.5 + 0.35 * sin(t * 0.9)

                noiseSeed = noiseSeed &* 1664525 &+ 1013904223
                let white = (Double(noiseSeed & 0xFFFF) / 32768.0) - 1.0

                var drum = 0.0
                if (beatInBar == 0 || beatInBar == 2) && beatPos < 0.18 {
                    let kPitch = 48.0 + 110.0 * exp(-beatPos * 34.0)
                    drum += sin(twoPi * kPitch * beatPos) * (isDramatic ? 0.34 : 0.24) * exp(-beatPos * 18.0)
                }
                if (beatInBar == 1 || beatInBar == 3) && beatPos < 0.16 {
                    drum += (white * 0.65 + sin(twoPi * 185.0 * beatPos) * 0.35) * (isDramatic ? 0.22 : 0.14) * exp(-beatPos * 24.0)
                }
                if eighthPos < 0.045 {
                    drum += white * 0.055 * exp(-eighthPos * 75.0)
                }

                let left = (padL + bassSample + bell * panShift + drum) * masterEnv
                let right = (padR + bassSample + bell * (1.0 - panShift) + drum) * masterEnv

                buf[n * 2] = Int16(max(-0.96, min(0.96, tanh(left * 1.12))) * 32760.0)
                buf[n * 2 + 1] = Int16(max(-0.96, min(0.96, tanh(right * 1.12))) * 32760.0)
            }
        }

        let dataByteCount = UInt32(pcm.count * 2)
        var header = Data(capacity: 44)
        header.append("RIFF".data(using: .ascii)!)
        header.append(uint32LE(36 + dataByteCount))
        header.append("WAVE".data(using: .ascii)!)
        header.append("fmt ".data(using: .ascii)!)
        header.append(uint32LE(16))
        header.append(uint16LE(1))
        header.append(uint16LE(2))
        header.append(uint32LE(UInt32(sampleRate)))
        header.append(uint32LE(UInt32(sampleRate * 4)))
        header.append(uint16LE(4))
        header.append(uint16LE(16))
        header.append("data".data(using: .ascii)!)
        header.append(uint32LE(dataByteCount))

        var fullData = header
        pcm.withUnsafeBufferPointer { ptr in
            fullData.append(UnsafeBufferPointer(start: UnsafeRawPointer(ptr.baseAddress!)
                .assumingMemoryBound(to: UInt8.self), count: Int(dataByteCount)))
        }
        try fullData.write(to: destination, options: .atomic)
    }

    private static func uint32LE(_ v: UInt32) -> Data {
        var le = v.littleEndian
        return Data(bytes: &le, count: 4)
    }

    private static func uint16LE(_ v: UInt16) -> Data {
        var le = v.littleEndian
        return Data(bytes: &le, count: 2)
    }
}
