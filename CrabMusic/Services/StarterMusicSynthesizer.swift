import Foundation
import AVFoundation

// MARK: - On-Device Stereo Multi-Instrument Music Synthesizer & Curated Starter Catalog
enum StarterMusicSynthesizer {
    struct SynthRecipe {
        let id: Int
        let title: String
        let artist: String
        let album: String
        let mood: TrackMood
        let bpm: Double
        let duration: TimeInterval
        let chordProgression: [[Double]] // MIDI notes per bar
        let melodyScale: [Double]        // MIDI notes for lead arpeggio
        let accentHex: String
        let secondaryHex: String
        let bundledArtwork: String?
        let lyricsLRC: String
    }

    static let starterRecipes: [SynthRecipe] = [
        SynthRecipe(
            id: 1,
            title: "Mưa Đêm Khung Cửa Kính",
            artist: "Crabking · Lofi Tokyo",
            album: "Đêm Mưa Lofi",
            mood: .lofiChill,
            bpm: 76,
            duration: 96,
            chordProgression: [
                [57, 60, 64, 67], // Am7
                [53, 57, 60, 64], // Fmaj7
                [48, 55, 60, 64], // Cmaj7
                [55, 59, 62, 65]  // G7
            ],
            melodyScale: [69, 72, 74, 76, 79, 81, 79, 76],
            accentHex: "#A855F7",
            secondaryHex: "#38BDF8",
            bundledArtwork: "bg_anime_lofi",
            lyricsLRC: """
            [00:02.00]Ngoài hiên mưa rơi nhẹ trên phố khuya...
            [00:10.00]Ánh đèn vàng hắt qua khung cửa kính mờ sương
            [00:18.50]Đeo tai nghe lên để giai điệu ôm lấy tâm hồn
            [00:27.00]Từng vòng đĩa than xoay chậm theo nhịp thở
            [00:36.00]Bỏ lại sau lưng những ồn ào vội vã ban ngày
            [00:45.00]Chỉ còn tiếng đàn Lofi ấm áp bên tách cà phê
            [00:55.00]Đêm Tokyo dịu dàng như một giấc mơ...
            [01:06.00]CrabMusic · Không gian âm nhạc của riêng bạn
            [01:18.00]Thả trôi cảm xúc cùng tiếng mưa đêm...
            """
        ),
        SynthRecipe(
            id: 2,
            title: "Cánh Hoa Anh Đào Chiều Hoàng Hôn",
            artist: "Crabking · Sakura Ensemble",
            album: "Hoàng Hôn Anh Đào",
            mood: .anime,
            bpm: 88,
            duration: 92,
            chordProgression: [
                [53, 57, 60, 64], // Fmaj7
                [55, 59, 62, 67], // G6
                [52, 55, 59, 62], // Em7
                [57, 60, 64, 67]  // Am7
            ],
            melodyScale: [72, 74, 76, 79, 81, 84, 81, 76],
            accentHex: "#F472B6",
            secondaryHex: "#FDBA74",
            bundledArtwork: "bg_anime_sakura",
            lyricsLRC: """
            [00:02.00]Gió chiều lướt qua sân thượng ngập nắng hồng
            [00:10.50]Cánh hoa Sakura khẽ chạm lên mái tóc bay
            [00:19.00]Bầu trời tím biếc giữ lại lời hứa thanh xuân
            [00:28.00]Từng nốt dương cầm trong trẻo như ánh mắt người
            [00:38.00]Dù thời gian trôi nhanh như mây cuối chân trời
            [00:48.00]Bản nhạc chiều nay vẫn ngân vang mãi trong tim
            [00:59.00]Hẹn gặp lại nhau dưới mùa hoa nở rộ...
            [01:12.00]Sakura Twilight · Giai điệu từ Crabking
            """
        ),
        SynthRecipe(
            id: 3,
            title: "Biển Sao Phản Chiếu Ngân Hà",
            artist: "Crabking · Astral Dream",
            album: "Quỹ Đạo Vũ Trụ",
            mood: .dreamy,
            bpm: 72,
            duration: 100,
            chordProgression: [
                [50, 53, 57, 60], // Dm7
                [58, 62, 65, 69], // Bbmaj7
                [53, 57, 60, 65], // F
                [57, 60, 64, 69]  // Am
            ],
            melodyScale: [74, 77, 81, 84, 86, 84, 81, 77],
            accentHex: "#38BDF8",
            secondaryHex: "#818CF8",
            bundledArtwork: "bg_anime_starlight",
            lyricsLRC: """
            [00:02.50]Bước chân chạm nhẹ lên mặt nước gương tĩnh lặng
            [00:11.50]Cả dải Ngân Hà bừng sáng dưới gót chân em
            [00:21.00]Một vệt sao băng vẽ ngang bầu trời đêm thẳm
            [00:31.00]Gửi ngàn điều ước bay vào quỹ đạo xa xôi
            [00:42.00]Giữa vũ trụ bao la ta tìm thấy tần số của nhau
            [00:54.00]Âm thanh pha lê tan vào ánh trăng khuyết...
            [01:08.00]Ngước nhìn bầu trời sao bất tận đêm nay
            """
        ),
        SynthRecipe(
            id: 4,
            title: "Bão Sấm Điện Tử Crimson",
            artist: "Crabking · Cyber Horizon",
            album: "Kịch Tính Neon",
            mood: .dramatic,
            bpm: 126,
            duration: 88,
            chordProgression: [
                [45, 52, 57, 60], // Am power
                [41, 48, 53, 57], // F
                [43, 50, 55, 59], // G
                [40, 47, 52, 56]  // E7
            ],
            melodyScale: [69, 72, 76, 77, 79, 81, 76, 72],
            accentHex: "#F43F5E",
            secondaryHex: "#A855F7",
            bundledArtwork: "bg_dramatic_storm",
            lyricsLRC: """
            [00:01.50]Tia chớp đỏ xé toạc màn đêm thành phố tương lai!
            [00:09.00]Nhịp Bass dồn dập đánh thức ngọn lửa trong tim
            [00:17.50]Đứng trên đỉnh cao nhìn xuống biển đèn rực cháy
            [00:26.00]Không lùi bước trước cơn bão định mệnh đang tới
            [00:35.00]Tăng hết âm lượng · Giải phóng nguồn năng lượng!
            [00:45.00]Crimson Storm · Bản giao hưởng điện tử kịch tính
            [00:57.00]Bứt phá qua mọi giới hạn không gian!
            """
        ),
        SynthRecipe(
            id: 5,
            title: "Quán Nhỏ Đĩa Than 2 Giờ Sáng",
            artist: "Crabking · Midnight Vinyl",
            album: "Góc Phố Lofi",
            mood: .lofiChill,
            bpm: 70,
            duration: 94,
            chordProgression: [
                [52, 55, 59, 62], // Em7
                [57, 61, 64, 67], // A7
                [50, 54, 57, 61], // Dmaj7
                [59, 62, 66, 69]  // Bm7
            ],
            melodyScale: [67, 71, 74, 76, 78, 76, 74, 71],
            accentHex: "#FBBF24",
            secondaryHex: "#C084FC",
            bundledArtwork: "bg_lofi_cafe",
            lyricsLRC: """
            [00:02.00]Hai giờ sáng, góc quán quen chỉ còn ánh đèn vàng
            [00:11.00]Chiếc kim bạc đặt nhẹ lên rãnh đĩa than đen bóng
            [00:21.00]Tiếng lạo xạo hoài niệm hòa vào hương trà ấm
            [00:32.00]Đôi khi bình yên chỉ là một bản nhạc không vội
            [00:44.00]Để tâm trí nghỉ ngơi sau những chặng đường dài...
            [00:58.00]Đêm sâu lắng · Giữ trọn từng khoảnh khắc chill
            """
        ),
        SynthRecipe(
            id: 6,
            title: "Thung Lũng Cực Quang Mơ Mộng",
            artist: "Crabking · Aurora Borealis",
            album: "Giấc Mơ Phương Bắc",
            mood: .dreamy,
            bpm: 80,
            duration: 95,
            chordProgression: [
                [48, 55, 59, 64], // Cmaj7
                [57, 60, 64, 67], // Am7
                [53, 57, 60, 64], // Fmaj7
                [55, 59, 62, 67]  // G6
            ],
            melodyScale: [72, 76, 79, 83, 84, 79, 76, 74],
            accentHex: "#2DD4BF",
            secondaryHex: "#C084FC",
            bundledArtwork: "bg_dreamy_aurora",
            lyricsLRC: """
            [00:02.00]Dải lụa ngọc lam uốn lượn giữa trời sao phương Bắc
            [00:12.00]Đom đóm bay lên từ mặt hồ băng trong vắt
            [00:23.00]Tựa như lạc bước vào thế giới cổ tích thần tiên
            [00:35.00]Mỗi thanh âm như giọt sương pha lê lấp lánh
            [00:48.00]Nhắm mắt lại và bay cùng ánh sáng cực quang...
            [01:03.00]Aurora Dream · Chế tác bởi Crabking
            """
        ),
        SynthRecipe(
            id: 7,
            title: "Hành Trình Vượt Tốc Độ Ánh Sáng",
            artist: "Crabking · Neon Overdrive",
            album: "Synthwave 2088",
            mood: .energetic,
            bpm: 132,
            duration: 86,
            chordProgression: [
                [46, 53, 58, 61], // Bbm
                [42, 49, 54, 58], // F#
                [44, 51, 56, 60], // G#
                [41, 48, 53, 57]  // F7
            ],
            melodyScale: [70, 73, 77, 78, 82, 85, 82, 77],
            accentHex: "#FB923C",
            secondaryHex: "#EC4899",
            bundledArtwork: "bg_dramatic_storm",
            lyricsLRC: """
            [00:01.50]Khởi động động cơ ánh sáng xuyên qua đường chân trời!
            [00:10.00]Ánh đèn Neon kéo dài thành vệt sao rực lửa
            [00:20.00]Nhịp tim hòa cùng tiếng Synth dồn dập phía trước
            [00:32.00]Không có điểm dừng trên đại lộ thiên hà!
            [00:45.00]Bùng nổ giai điệu · Chinh phục đỉnh cao mới!
            """
        ),
        SynthRecipe(
            id: 8,
            title: "Lời Thì Thầm Của Trăng Khuyết",
            artist: "Crabking · Nocturne Piano",
            album: "Đêm Sâu Lắng",
            mood: .deepEmotion,
            bpm: 66,
            duration: 98,
            chordProgression: [
                [49, 56, 61, 64], // C#m7
                [45, 52, 57, 61], // Amaj7
                [47, 54, 59, 63], // B
                [44, 51, 56, 60]  // G#m7
            ],
            melodyScale: [73, 76, 78, 80, 85, 80, 76, 75],
            accentHex: "#818CF8",
            secondaryHex: "#E879F9",
            bundledArtwork: "bg_anime_starlight",
            lyricsLRC: """
            [00:03.00]Khi thành phố đã ngủ yên dưới vầng trăng khuyết
            [00:14.00]Những kỷ niệm xưa khẽ thức dậy trong từng phím đàn
            [00:26.00]Có những điều chưa kịp nói thành lời năm ấy
            [00:39.00]Gửi hết vào gió đêm dịu êm và sâu lắng
            [00:53.00]Mong người ở phương xa luôn bình yên trong giấc mộng...
            """
        )
    ]

    static func cacheDirectory() -> URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let dir = caches.appendingPathComponent("CrabStarterAudio", isDirectory: true)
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
                isFavorite: recipe.id <= 2,
                isStarterTrack: true,
                synthPresetID: recipe.id
            )
        }
    }

    /// Synthesizes a rich stereo 44.1kHz WAV file on disk if not already cached, returning its URL immediately.
    static func ensureAudioFile(for presetID: Int) -> URL? {
        guard let recipe = starterRecipes.first(where: { $0.id == presetID }) else { return nil }
        let fileURL = cacheDirectory().appendingPathComponent("starter_track_\(recipe.id)_v2.wav")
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

        let chordFreqs: [[Double]] = recipe.chordProgression.map { chord in
            chord.map { midiToHz($0) }
        }
        let melFreqs: [Double] = recipe.melodyScale.map { midiToHz($0) }

        let isDramatic = (recipe.mood == .dramatic || recipe.mood == .energetic)
        let invSR = 1.0 / Double(sampleRate)
        let twoPi = Double.pi * 2.0

        var noiseSeed: UInt32 = UInt32(recipe.id * 9781 + 12345)

        pcm.withUnsafeMutableBufferPointer { buf in
            for n in 0..<totalSamples {
                let t = Double(n) * invSR

                // Smooth fade in & fade out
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

                // 1. Warm Stereo Rhodes / Pad Chords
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

                // 2. Sub-Bass Groove
                let rootFreq = chord[0] * 0.5
                let bassEnv = min(1.0, beatPos / 0.025) * exp(-beatPos * (isDramatic ? 3.8 : 2.1))
                let bassSample = (sin(twoPi * rootFreq * t) + 0.32 * tanh(sin(twoPi * rootFreq * 2.0 * t) * 1.6)) * 0.24 * bassEnv

                // 3. Dreamy Lead Pluck / Bell Arpeggio
                let eighthIdx = Int(t / eighthSec)
                let eighthPos = t.truncatingRemainder(dividingBy: eighthSec)
                let melNoteIdx = (eighthIdx + barIndex * 2) % melFreqs.count
                let melFreq = melFreqs[melNoteIdx]
                let pluckEnv = min(1.0, eighthPos / 0.012) * exp(-eighthPos * (isDramatic ? 6.5 : 4.2))
                let bell = (sin(twoPi * melFreq * t) + 0.28 * sin(twoPi * melFreq * 2.0 * t) * exp(-eighthPos * 9.0)) * 0.155 * pluckEnv
                let panShift = 0.5 + 0.35 * sin(t * 0.9)

                // 4. Lofi / Electronic Drum Groove (Kick, Snare, Hi-Hat)
                noiseSeed = noiseSeed &* 1664525 &+ 1013904223
                let white = (Double(noiseSeed & 0xFFFF) / 32768.0) - 1.0

                var drum = 0.0
                // Kick on beat 0 & 2
                if beatInBar == 0 || beatInBar == 2 {
                    if beatPos < 0.18 {
                        let kPitch = 48.0 + 110.0 * exp(-beatPos * 34.0)
                        let kEnv = exp(-beatPos * 18.0)
                        drum += sin(twoPi * kPitch * beatPos) * (isDramatic ? 0.34 : 0.24) * kEnv
                    }
                }
                // Soft Lofi Snare / Clap on beat 1 & 3
                if beatInBar == 1 || beatInBar == 3 {
                    if beatPos < 0.16 {
                        let sEnv = exp(-beatPos * 24.0)
                        drum += (white * 0.65 + sin(twoPi * 185.0 * beatPos) * 0.35) * (isDramatic ? 0.22 : 0.14) * sEnv
                    }
                }
                // Gentle Hi-Hat tick on 8th notes
                if eighthPos < 0.045 {
                    let hEnv = exp(-eighthPos * 75.0)
                    drum += white * 0.055 * hEnv
                }

                // Subtle warm vinyl dust texture for Lofi tracks
                let vinylDust = (recipe.mood == .lofiChill && (noiseSeed & 0x3FFF) == 7) ? (white * 0.04) : 0.0

                let left = (padL + bassSample + bell * panShift + drum + vinylDust) * masterEnv
                let right = (padR + bassSample + bell * (1.0 - panShift) + drum + vinylDust) * masterEnv

                let clampedL = max(-0.96, min(0.96, tanh(left * 1.12)))
                let clampedR = max(-0.96, min(0.96, tanh(right * 1.12)))

                buf[n * 2] = Int16(clampedL * 32760.0)
                buf[n * 2 + 1] = Int16(clampedR * 32760.0)
            }
        }

        // Write standard RIFF WAV header + interleaved stereo 16-bit PCM
        let dataByteCount = UInt32(pcm.count * 2)
        let riffChunkSize = 36 + dataByteCount
        var header = Data(capacity: 44)
        header.append("RIFF".data(using: .ascii)!)
        header.append(uint32LE(riffChunkSize))
        header.append("WAVE".data(using: .ascii)!)
        header.append("fmt ".data(using: .ascii)!)
        header.append(uint32LE(16))               // PCM fmt chunk size
        header.append(uint16LE(1))                // AudioFormat = 1 (PCM)
        header.append(uint16LE(2))                // NumChannels = 2 (Stereo)
        header.append(uint32LE(UInt32(sampleRate)))
        header.append(uint32LE(UInt32(sampleRate * 4))) // ByteRate
        header.append(uint16LE(4))                // BlockAlign
        header.append(uint16LE(16))               // BitsPerSample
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
