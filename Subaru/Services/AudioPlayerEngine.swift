import Foundation
import SwiftUI
import AVFoundation
import AVKit
import MediaPlayer
import Accelerate
import UIKit

enum RepeatMode: String, Codable, CaseIterable {
    case off
    case all
    case one

    var icon: String {
        switch self {
        case .off: return "repeat"
        case .all: return "repeat"
        case .one: return "repeat.1"
        }
    }

    var label: String {
        switch self {
        case .off: return "Tắt lặp"
        case .all: return "Lặp tất cả"
        case .one: return "Lặp 1 bài"
        }
    }
}

// 100% iOS 15.8.7 (SF Symbols 3) & iOS 18.7.2 Compatible Icons
enum AmbientSoundChannel: String, CaseIterable, Identifiable {
    case rain = "rain"
    case vinyl = "vinyl"
    case fire = "fire"
    case ocean = "ocean"
    case chimes = "chimes"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rain: return "Mưa đêm bên hiên"
        case .vinyl: return "Đĩa than cổ điển"
        case .fire: return "Lửa trại ấm áp"
        case .ocean: return "Sóng biển rì rào"
        case .chimes: return "Chuông gió mơ mộng"
        }
    }

    var icon: String {
        switch self {
        case .rain: return "cloud.rain.fill"
        case .vinyl: return "opticaldisc"
        case .fire: return "flame.fill"
        case .ocean: return "drop.fill"
        case .chimes: return "wind"
        }
    }
}

struct AirPlayRoutePickerButton: UIViewRepresentable {
    var tintColor: UIColor = .white

    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.tintColor = tintColor
        picker.activeTintColor = UIColor(red: 0.22, green: 0.74, blue: 0.97, alpha: 1.0)
        picker.prioritizesVideoDevices = false
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {
        uiView.tintColor = tintColor
    }
}

@MainActor
final class AudioPlayerEngine: ObservableObject {
    @Published var currentTrack: Track?
    @Published var queue: [Track] = []
    @Published var currentIndex: Int = 0
    @Published var isPlaying: Bool = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 1
    @Published var isShuffleEnabled: Bool = false
    @Published var repeatMode: RepeatMode = .all

    // DSP Controls
    @Published var playbackSpeed: Float = 1.0 {
        didSet { applyTimePitch() }
    }
    @Published var pitchCents: Float = 0.0 {
        didSet { applyTimePitch() }
    }
    @Published var selectedEQPresetID: String = "subaru_signature"
    @Published var eqGains: [Float] = EQPreset.allPresets[1].gains {
        didSet { applyEQBands() }
    }
    @Published var reverbMix: Float = 10.0 {
        didSet { reverbNode.wetDryMix = reverbMix }
    }
    @Published var spatialOrbitRPM: Double = 0.0
    @Published var currentSpatialPan: Float = 0.0
    @Published var loudnessNormalization: Bool = false {
        didSet { updateMasterVolume() }
    }
    @Published var masterVolume: Float = 1.0 {
        didSet { updateMasterVolume() }
    }

    @Published var activeQuickFXName: String? = nil

    @Published var ambientVolumes: [AmbientSoundChannel: Float] = [
        .rain: 0.0,
        .vinyl: 0.0,
        .fire: 0.0,
        .ocean: 0.0,
        .chimes: 0.0
    ]

    @Published var sleepTimerEndDate: Date? = nil
    @Published var sleepTimerRemainingSeconds: Int = 0
    @Published var stopAtEndOfCurrentTrack: Bool = false

    @Published var spectrumBars: [Float] = Array(repeating: 0.08, count: 64)
    @Published var bassLevel: Float = 0.0
    @Published var midLevel: Float = 0.0

    var onTrackPlayedSession: (@MainActor (Track, TimeInterval) -> Void)?

    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let timePitchNode = AVAudioUnitTimePitch()
    private let eqNode = AVAudioUnitEQ(numberOfBands: 10)
    private let reverbNode = AVAudioUnitReverb()
    private let spatialMixerNode = AVAudioMixerNode()

    private var ambientNodes: [AmbientSoundChannel: AVAudioPlayerNode] = [:]
    private var ambientBuffers: [AmbientSoundChannel: AVAudioPCMBuffer] = [:]

    private var activeAudioFile: AVAudioFile?
    private var fileSampleRate: Double = 44100.0
    private var seekFrameOffset: AVAudioFramePosition = 0
    private var scheduleGeneration: Int = 0
    private var isUsingRemotePlayer: Bool = false
    private var remotePlayer: AVPlayer?
    private var remoteEndObserver: NSObjectProtocol?

    private var tickTimer: Timer?
    private var spatialPhase: Double = 0.0
    private var sessionAccumulatedSeconds: TimeInterval = 0
    private var sleepFadeMultiplier: Float = 1.0
    private var libraryFolderURL: URL?

    init() {
        configureAudioSession()
        setupAudioGraph()
        setupRemoteTransportCommands()
        startEngineTimers()
    }

    func setLibraryFolder(_ url: URL) {
        self.libraryFolderURL = url
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetoothA2DP])
            try session.setActive(true)
        } catch {}

        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let info = notification.userInfo,
                  let typeVal = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: typeVal) else { return }
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                if type == .began {
                    self.pause()
                } else if type == .ended,
                          let optVal = info[AVAudioSessionInterruptionOptionKey] as? UInt,
                          AVAudioSession.InterruptionOptions(rawValue: optVal).contains(.shouldResume) {
                    self.resume()
                }
            }
        }
    }

    private func setupAudioGraph() {
        engine.attach(playerNode)
        engine.attach(timePitchNode)
        engine.attach(eqNode)
        engine.attach(reverbNode)
        engine.attach(spatialMixerNode)

        for i in 0..<min(10, eqNode.bands.count) {
            let band = eqNode.bands[i]
            band.filterType = .parametric
            band.frequency = EQPreset.frequencies[i]
            band.bandwidth = 1.0
            band.gain = eqGains[i]
            band.bypass = false
        }

        reverbNode.loadFactoryPreset(.largeHall2)
        reverbNode.wetDryMix = reverbMix

        let stereoFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)
        engine.connect(playerNode, to: timePitchNode, format: stereoFormat)
        engine.connect(timePitchNode, to: eqNode, format: stereoFormat)
        engine.connect(eqNode, to: reverbNode, format: stereoFormat)
        engine.connect(reverbNode, to: spatialMixerNode, format: stereoFormat)
        engine.connect(spatialMixerNode, to: engine.mainMixerNode, format: stereoFormat)

        for channel in AmbientSoundChannel.allCases {
            let node = AVAudioPlayerNode()
            node.volume = 0.0
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: stereoFormat)
            ambientNodes[channel] = node
        }

        spatialMixerNode.installTap(onBus: 0, bufferSize: 1024, format: nil) { [weak self] buffer, _ in
            let computed = AudioSpectrumAnalyzer.computeBars(from: buffer, barCount: 64)
            Task { @MainActor [weak self] in
                guard let self = self, self.isPlaying, !self.isUsingRemotePlayer else { return }
                self.applySmoothedSpectrum(computed)
            }
        }

        startEngineIfNeeded()
    }

    private func startEngineIfNeeded() {
        guard !engine.isRunning else { return }
        do {
            engine.prepare()
            try engine.start()
        } catch {}
    }

    func playTrack(_ track: Track, in trackQueue: [Track]? = nil) {
        flushPlayedSession()

        if let newQueue = trackQueue, !newQueue.isEmpty {
            self.queue = newQueue
            self.currentIndex = newQueue.firstIndex(where: { $0.id == track.id }) ?? 0
        } else if let existingIdx = queue.firstIndex(where: { $0.id == track.id }) {
            self.currentIndex = existingIdx
        } else {
            self.queue = [track]
            self.currentIndex = 0
        }

        self.currentTrack = track
        self.currentTime = 0
        self.duration = max(1, track.duration)
        self.sessionAccumulatedSeconds = 0

        scheduleGeneration &+= 1
        playerNode.stop()
        remotePlayer?.pause()
        remotePlayer = nil
        isUsingRemotePlayer = false

        if let localURL = resolveLocalAudioURL(for: track) {
            playLocalAudioFile(url: localURL)
        } else if let urlStr = track.remoteURLString, let remoteURL = URL(string: urlStr) {
            playRemoteStream(url: remoteURL)
        }
    }

    private func resolveLocalAudioURL(for track: Track) -> URL? {
        switch track.sourceType {
        case .starterSynth:
            if let presetID = track.synthPresetID {
                return StarterMusicSynthesizer.ensureAudioFile(for: presetID)
            }
            return nil
        case .localFile, .remoteStream:
            guard let fileName = track.localFileName, let folder = libraryFolderURL else { return nil }
            let url = folder.appendingPathComponent("AudioFiles").appendingPathComponent(fileName)
            return FileManager.default.fileExists(atPath: url.path) ? url : nil
        }
    }

    private func playLocalAudioFile(url: URL) {
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            startEngineIfNeeded()
            let file = try AVAudioFile(forReading: url)
            self.activeAudioFile = file
            self.fileSampleRate = file.processingFormat.sampleRate
            self.seekFrameOffset = 0
            self.duration = max(1.0, Double(file.length) / max(1.0, file.processingFormat.sampleRate))

            let gen = self.scheduleGeneration
            playerNode.scheduleFile(file, at: nil) { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self = self, self.scheduleGeneration == gen, self.isPlaying else { return }
                    self.handleTrackNaturalCompletion()
                }
            }
            applyTimePitch()
            applyEQBands()
            updateMasterVolume()
            playerNode.play()
            self.isPlaying = true
            updateNowPlayingCenter()
        } catch {
            self.isPlaying = false
        }
    }

    private func playRemoteStream(url: URL) {
        isUsingRemotePlayer = true
        let item = AVPlayerItem(url: url)
        let avPlayer = AVPlayer(playerItem: item)
        self.remotePlayer = avPlayer

        if let observer = remoteEndObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        remoteEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleTrackNaturalCompletion()
            }
        }

        avPlayer.playImmediately(atRate: playbackSpeed)
        self.isPlaying = true
        updateNowPlayingCenter()
    }

    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }

    func pause() {
        guard isPlaying else { return }
        if isUsingRemotePlayer {
            remotePlayer?.pause()
        } else {
            playerNode.pause()
        }
        isPlaying = false
        withAnimation(.easeOut(duration: 0.25)) {
            spectrumBars = Array(repeating: 0.06, count: 64)
            bassLevel = 0
            midLevel = 0
        }
        updateNowPlayingCenter()
    }

    func resume() {
        if currentTrack == nil, let first = queue.first {
            playTrack(first, in: queue)
            return
        }
        guard currentTrack != nil else { return }
        if isUsingRemotePlayer {
            remotePlayer?.playImmediately(atRate: playbackSpeed)
            isPlaying = true
        } else {
            startEngineIfNeeded()
            if activeAudioFile != nil {
                playerNode.play()
                isPlaying = true
            } else if let track = currentTrack {
                playTrack(track, in: queue)
            }
        }
        updateNowPlayingCenter()
    }

    func seek(to seconds: TimeInterval) {
        let clamped = max(0, min(duration - 0.05, seconds))
        currentTime = clamped

        if isUsingRemotePlayer {
            remotePlayer?.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
            updateNowPlayingCenter()
            return
        }

        guard let file = activeAudioFile else { return }
        let targetFrame = AVAudioFramePosition(clamped * fileSampleRate)
        let remaining = file.length - targetFrame
        guard remaining > 100 else {
            handleTrackNaturalCompletion()
            return
        }

        let wasPlaying = isPlaying
        scheduleGeneration &+= 1
        let gen = scheduleGeneration

        playerNode.stop()
        seekFrameOffset = targetFrame
        playerNode.scheduleSegment(
            file,
            startingFrame: targetFrame,
            frameCount: AVAudioFrameCount(remaining),
            at: nil
        ) { [weak self] in
            Task { @MainActor [weak self] in
                guard let self = self, self.scheduleGeneration == gen, self.isPlaying else { return }
                self.handleTrackNaturalCompletion()
            }
        }

        if wasPlaying {
            startEngineIfNeeded()
            playerNode.play()
        }
        updateNowPlayingCenter()
    }

    func playNext(userInitiated: Bool = true) {
        guard !queue.isEmpty else { return }
        if !userInitiated && repeatMode == .one, let current = currentTrack {
            playTrack(current, in: queue)
            return
        }

        let nextIdx: Int
        if isShuffleEnabled && queue.count > 1 {
            var candidate = Int.random(in: 0..<queue.count)
            if candidate == currentIndex {
                candidate = (currentIndex + 1) % queue.count
            }
            nextIdx = candidate
        } else {
            let candidate = currentIndex + 1
            if candidate >= queue.count {
                if repeatMode == .off && !userInitiated {
                    pause()
                    seek(to: 0)
                    return
                }
                nextIdx = 0
            } else {
                nextIdx = candidate
            }
        }
        currentIndex = nextIdx
        playTrack(queue[nextIdx], in: queue)
    }

    func playPrevious() {
        if currentTime > 3.5 {
            seek(to: 0)
            return
        }
        guard !queue.isEmpty else { return }
        let prevIdx = (currentIndex - 1 + queue.count) % queue.count
        currentIndex = prevIdx
        playTrack(queue[prevIdx], in: queue)
    }

    func addToQueueNext(_ track: Track) {
        if queue.isEmpty {
            playTrack(track, in: [track])
            return
        }
        queue.insert(track, at: min(queue.count, currentIndex + 1))
    }

    private func handleTrackNaturalCompletion() {
        if stopAtEndOfCurrentTrack {
            stopAtEndOfCurrentTrack = false
            pause()
            seek(to: 0)
            return
        }
        playNext(userInitiated: false)
    }

    private func flushPlayedSession() {
        if let prev = currentTrack, sessionAccumulatedSeconds >= 3.0 {
            onTrackPlayedSession?(prev, sessionAccumulatedSeconds)
        }
        sessionAccumulatedSeconds = 0
    }

    private func applyTimePitch() {
        timePitchNode.rate = max(0.5, min(2.0, playbackSpeed))
        timePitchNode.pitch = max(-1200, min(1200, pitchCents))
        if isUsingRemotePlayer && isPlaying {
            remotePlayer?.rate = playbackSpeed
        }
        updateNowPlayingCenter()
    }

    private func applyEQBands() {
        for i in 0..<min(eqGains.count, eqNode.bands.count) {
            eqNode.bands[i].gain = max(-12.0, min(12.0, eqGains[i]))
        }
    }

    func selectEQPreset(_ preset: EQPreset) {
        selectedEQPresetID = preset.id
        eqGains = preset.gains
    }

    func applyQuickFXMode(_ mode: String?) {
        activeQuickFXName = mode
        switch mode {
        case "slowed_reverb":
            playbackSpeed = 0.84
            pitchCents = -240
            reverbMix = 42
        case "nightcore":
            playbackSpeed = 1.24
            pitchCents = 310
            reverbMix = 12
        case "cinema_8d":
            playbackSpeed = 1.0
            pitchCents = 0
            reverbMix = 32
            spatialOrbitRPM = 4.0
            if let cinema = EQPreset.allPresets.first(where: { $0.id == "cinema_dramatic" }) {
                selectEQPreset(cinema)
            }
        case "lofi_vinyl":
            playbackSpeed = 0.96
            pitchCents = -60
            reverbMix = 18
            if let lofi = EQPreset.allPresets.first(where: { $0.id == "lofi_warm" }) {
                selectEQPreset(lofi)
            }
            setAmbientVolume(0.28, for: .vinyl)
            setAmbientVolume(0.22, for: .rain)
        default:
            resetSoundFX()
        }
    }

    func resetSoundFX() {
        activeQuickFXName = nil
        playbackSpeed = 1.0
        pitchCents = 0.0
        reverbMix = 8.0
        spatialOrbitRPM = 0.0
        currentSpatialPan = 0.0
        spatialMixerNode.pan = 0.0
        loudnessNormalization = false
        if let flat = EQPreset.allPresets.first {
            selectEQPreset(flat)
        }
    }

    private func updateMasterVolume() {
        let normFactor: Float = loudnessNormalization ? 0.82 : 1.0
        spatialMixerNode.outputVolume = masterVolume * normFactor * sleepFadeMultiplier
    }

    func setAmbientVolume(_ volume: Float, for channel: AmbientSoundChannel) {
        let clamped = max(0.0, min(1.0, volume))
        ambientVolumes[channel] = clamped
        guard let node = ambientNodes[channel] else { return }

        if clamped <= 0.01 {
            node.volume = 0.0
            node.stop()
            return
        }

        startEngineIfNeeded()
        if ambientBuffers[channel] == nil {
            ambientBuffers[channel] = AmbientLoopGenerator.makeLoopBuffer(for: channel)
        }
        if let buffer = ambientBuffers[channel], !node.isPlaying {
            node.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
            node.play()
        }
        node.volume = clamped * 0.55
    }

    func stopAllAmbientChannels() {
        for ch in AmbientSoundChannel.allCases {
            setAmbientVolume(0, for: ch)
        }
    }

    func startSleepTimer(minutes: Int) {
        guard minutes > 0 else {
            cancelSleepTimer()
            return
        }
        stopAtEndOfCurrentTrack = false
        sleepTimerEndDate = Date().addingTimeInterval(TimeInterval(minutes * 60))
        sleepTimerRemainingSeconds = minutes * 60
        sleepFadeMultiplier = 1.0
        updateMasterVolume()
    }

    func cancelSleepTimer() {
        sleepTimerEndDate = nil
        sleepTimerRemainingSeconds = 0
        stopAtEndOfCurrentTrack = false
        sleepFadeMultiplier = 1.0
        updateMasterVolume()
    }

    private func startEngineTimers() {
        let dt = 1.0 / 18.0
        tickTimer = Timer.scheduledTimer(withTimeInterval: dt, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleTick(dt: dt)
            }
        }
    }

    private func handleTick(dt: TimeInterval) {
        if isPlaying {
            sessionAccumulatedSeconds += dt
            if isUsingRemotePlayer, let rp = remotePlayer {
                let sec = CMTimeGetSeconds(rp.currentTime())
                if sec.isFinite && sec >= 0 { currentTime = sec }
                if let itemDur = rp.currentItem?.duration {
                    let total = CMTimeGetSeconds(itemDur)
                    if total.isFinite && total > 1 { duration = total }
                }
                var simulated = [Float](repeating: 0.1, count: 64)
                let now = Date().timeIntervalSinceReferenceDate
                for i in 0..<64 {
                    let wave1 = abs(sin(now * 6.5 + Double(i) * 0.28))
                    let wave2 = abs(cos(now * 4.1 - Double(i) * 0.19))
                    simulated[i] = Float(min(0.96, (0.14 + 0.58 * wave1 + 0.28 * wave2) * exp(-Double(i) * 0.022)))
                }
                applySmoothedSpectrum(simulated)
            } else if let nodeTime = playerNode.lastRenderTime,
                      let playerTime = playerNode.playerTime(forNodeTime: nodeTime) {
                let playedFrames = seekFrameOffset + playerTime.sampleTime
                currentTime = min(duration, Double(max(0, playedFrames)) / max(1.0, fileSampleRate))
            }
        }

        if spatialOrbitRPM > 0.05 && isPlaying {
            let radiansPerSec = (spatialOrbitRPM / 60.0) * (.pi * 2.0)
            spatialPhase += radiansPerSec * dt
            let panValue = Float(sin(spatialPhase))
            currentSpatialPan = panValue
            spatialMixerNode.pan = panValue
        } else if spatialMixerNode.pan != 0 {
            spatialMixerNode.pan = 0
            currentSpatialPan = 0
        }

        if let endDate = sleepTimerEndDate {
            let remain = endDate.timeIntervalSinceNow
            if remain <= 0 {
                cancelSleepTimer()
                pause()
                stopAllAmbientChannels()
            } else {
                sleepTimerRemainingSeconds = Int(ceil(remain))
                if remain < 15.0 {
                    sleepFadeMultiplier = Float(max(0.05, remain / 15.0))
                    updateMasterVolume()
                }
            }
        }
    }

    private func applySmoothedSpectrum(_ incoming: [Float]) {
        guard incoming.count == spectrumBars.count else { return }
        var nextBars = spectrumBars
        var bassSum: Float = 0
        var midSum: Float = 0
        for i in 0..<64 {
            let target = incoming[i]
            let prev = nextBars[i]
            nextBars[i] = target > prev ? (prev * 0.35 + target * 0.65) : (prev * 0.76 + target * 0.24)
            if i < 10 { bassSum += nextBars[i] }
            else if i < 32 { midSum += nextBars[i] }
        }
        spectrumBars = nextBars
        bassLevel = min(1.0, bassSum / 10.0)
        midLevel = min(1.0, midSum / 22.0)
    }

    private func setupRemoteTransportCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }
        center.pauseCommand.isEnabled = true
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        center.togglePlayPauseCommand.isEnabled = true
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.togglePlayPause() }
            return .success
        }
        center.nextTrackCommand.isEnabled = true
        center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.playNext(userInitiated: true) }
            return .success
        }
        center.previousTrackCommand.isEnabled = true
        center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.playPrevious() }
            return .success
        }
        center.changePlaybackPositionCommand.isEnabled = true
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let posEvent = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            Task { @MainActor in self?.seek(to: posEvent.positionTime) }
            return .success
        }
    }

    func updateNowPlayingCenter() {
        guard let track = currentTrack else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: "\(track.artist) · Subaru by Crabking",
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? playbackSpeed : 0.0
        ]
        if let artworkImage = loadTrackUIImage(track: track) {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: artworkImage.size) { _ in artworkImage }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    func loadTrackUIImage(track: Track) -> UIImage? {
        if let customFile = track.artworkFileName, let folder = libraryFolderURL {
            let path = folder.appendingPathComponent("Artworks").appendingPathComponent(customFile).path
            if let img = UIImage(contentsOfFile: path) { return img }
        }
        if let bundled = track.bundledArtworkName, let img = UIImage(named: bundled) {
            return img
        }
        return UIImage(named: "AppIcon")
    }
}

enum AudioSpectrumAnalyzer {
    static func computeBars(from buffer: AVAudioPCMBuffer, barCount: Int) -> [Float] {
        guard let channelData = buffer.floatChannelData?[0] else {
            return Array(repeating: 0.06, count: barCount)
        }
        let frameLength = Int(buffer.frameLength)
        guard frameLength >= 256 else {
            return Array(repeating: 0.06, count: barCount)
        }

        let n = 512
        let log2n = vDSP_Length(9)
        let actualCount = min(n, frameLength)

        var samples = [Float](repeating: 0, count: n)
        for i in 0..<actualCount {
            let w = 0.5 * (1.0 - cos(2.0 * Float.pi * Float(i) / Float(actualCount - 1)))
            samples[i] = channelData[i] * w
        }

        guard let fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else {
            return Array(repeating: 0.08, count: barCount)
        }
        defer { vDSP_destroy_fftsetup(fftSetup) }

        var realp = [Float](repeating: 0, count: n / 2)
        var imagp = [Float](repeating: 0, count: n / 2)
        var magnitudes = [Float](repeating: 0, count: n / 2)

        realp.withUnsafeMutableBufferPointer { realBuf in
            imagp.withUnsafeMutableBufferPointer { imagBuf in
                var splitComplex = DSPSplitComplex(realp: realBuf.baseAddress!, imagp: imagBuf.baseAddress!)
                samples.withUnsafeBufferPointer { samplePtr in
                    samplePtr.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: n / 2) { complexPtr in
                        vDSP_ctoz(complexPtr, 2, &splitComplex, 1, vDSP_Length(n / 2))
                    }
                }
                vDSP_fft_zrip(fftSetup, &splitComplex, 1, log2n, FFTDirection(FFT_FORWARD))
                vDSP_zvmags(&splitComplex, 1, &magnitudes, 1, vDSP_Length(n / 2))
            }
        }

        var bars = [Float](repeating: 0.06, count: barCount)
        let maxBin = (n / 2) - 1
        for b in 0..<barCount {
            let t0 = pow(Double(b) / Double(barCount), 1.75)
            let t1 = pow(Double(b + 1) / Double(barCount), 1.75)
            let startBin = max(1, min(maxBin, Int(t0 * Double(maxBin))))
            let endBin = max(startBin, min(maxBin, Int(t1 * Double(maxBin))))
            var sum: Float = 0
            for k in startBin...endBin { sum += sqrt(magnitudes[k]) }
            let avg = sum / Float(endBin - startBin + 1)
            bars[b] = min(1.0, max(0.06, log10(1.0 + avg * 2.4) * 0.78))
        }
        return bars
    }
}

enum AmbientLoopGenerator {
    static func makeLoopBuffer(for channel: AmbientSoundChannel) -> AVAudioPCMBuffer? {
        let sampleRate: Double = 44100
        let seconds: Double = 5.0
        let frameCount = AVAudioFrameCount(sampleRate * seconds)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let left = buffer.floatChannelData?[0],
              let right = buffer.floatChannelData?[1] else { return nil }

        var seed: UInt32 = 54321 + UInt32(channel.hashValue & 0xFFFF)
        var lpL: Float = 0
        var lpR: Float = 0
        let total = Int(frameCount)

        for i in 0..<total {
            let t = Double(i) / sampleRate
            seed = seed &* 1664525 &+ 1013904223
            let nL = (Float(seed & 0xFFFF) / 32768.0) - 1.0
            seed = seed &* 1664525 &+ 1013904223
            let nR = (Float(seed & 0xFFFF) / 32768.0) - 1.0

            switch channel {
            case .rain:
                lpL = lpL * 0.82 + nL * 0.18
                lpR = lpR * 0.82 + nR * 0.18
                let drop = ((seed & 0x7FF) == 3) ? (nL * 0.35) : 0
                left[i] = lpL * 0.55 + drop
                right[i] = lpR * 0.55 + drop * 0.7

            case .vinyl:
                lpL = lpL * 0.94 + nL * 0.06
                let crackle: Float = ((seed & 0x3FF) == 11) ? (nL * 0.45) : 0.0
                let pop: Float = ((seed & 0x1FFF) == 99) ? 0.62 : 0.0
                left[i] = (lpL * 0.25 + crackle + pop) * 0.5
                right[i] = (lpL * 0.24 + crackle * 0.85 + pop * 0.9) * 0.5

            case .fire:
                lpL = lpL * 0.93 + nL * 0.07
                lpR = lpR * 0.93 + nR * 0.07
                let spark: Float = ((seed & 0x7FF) < 3) ? (nL * 0.55) : 0.0
                left[i] = (lpL * 0.65 + spark) * 0.65
                right[i] = (lpR * 0.65 + spark * 0.8) * 0.65

            case .ocean:
                let swell = Float(0.32 + 0.68 * (0.5 + 0.5 * sin(t * (.pi * 2.0 / 5.0))))
                lpL = lpL * 0.90 + nL * 0.10
                lpR = lpR * 0.90 + nR * 0.10
                left[i] = lpL * swell * 0.68
                right[i] = lpR * swell * 0.68

            case .chimes:
                let notes: [Double] = [1046.5, 1174.66, 1318.51, 1567.98, 1760.0]
                let stepSec = 1.0
                let noteIdx = Int(t / stepSec) % notes.count
                let localT = t.truncatingRemainder(dividingBy: stepSec)
                let env = Float(exp(-localT * 3.2) * min(1.0, localT / 0.01))
                let freq = notes[noteIdx]
                let tone = Float(sin(2.0 * .pi * freq * t) + 0.35 * sin(2.0 * .pi * freq * 2.002 * t)) * env * 0.24
                lpL = lpL * 0.95 + nL * 0.05
                left[i] = tone + lpL * 0.10
                right[i] = tone * 0.9 + lpL * 0.10
            }
        }
        return buffer
    }
}
