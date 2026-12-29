import SwiftUI

@main
struct CrabMusicApp: App {
    @StateObject private var libraryStore = LibraryStore()
    @StateObject private var audioEngine = AudioPlayerEngine()
    @StateObject private var themeStore = ThemeStore()
    @StateObject private var motionManager = MotionGlassManager()

    var body: some Scene {
        WindowGroup {
            let storeRef = libraryStore
            MainRootView()
                .environmentObject(libraryStore)
                .environmentObject(audioEngine)
                .environmentObject(themeStore)
                .environmentObject(motionManager)
                .onAppear {
                    audioEngine.setLibraryFolder(storeRef.rootFolderURL)
                    audioEngine.onTrackPlayedSession = { [weak storeRef] track, listenedSec in
                        storeRef?.recordListeningSession(track: track, seconds: listenedSec)
                    }
                }
                .onOpenURL { incomingURL in
                    Task { @MainActor in
                        if let imported = await storeRef.importAudioFile(from: incomingURL) {
                            audioEngine.playTrack(imported, in: storeRef.allTracks)
                        }
                    }
                }
        }
    }
}
