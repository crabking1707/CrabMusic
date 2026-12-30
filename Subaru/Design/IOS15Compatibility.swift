import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

// MARK: - Responsive Layout Metrics for iPhone 7 (iOS 15.8.7, 375x667) & iPhone 11 (iOS 18.7.2, 414x896)
enum DeviceMetrics {
    static var screenHeight: CGFloat {
        UIScreen.main.bounds.height
    }

    static var screenWidth: CGFloat {
        UIScreen.main.bounds.width
    }

    /// True on 4.7-inch displays such as iPhone 7 / 8 / SE (667pt height)
    static var isCompactPhone: Bool {
        min(screenWidth, screenHeight) <= 380 && max(screenWidth, screenHeight) <= 710
    }

    static var stageReactorDiameter: CGFloat {
        isCompactPhone ? 188 : 238
    }

    static var dockBottomSpacing: CGFloat {
        isCompactPhone ? 6 : 10
    }

    static var contentBottomClearance: CGFloat {
        isCompactPhone ? 148 : 168
    }
}

// MARK: - iOS 15.0+ Compatible Sheet Detents & TextEditor Transparency
extension View {
    @ViewBuilder
    func adaptiveSheetDetents(allowMedium: Bool = false) -> some View {
        if #available(iOS 16.0, *) {
            if allowMedium {
                self.presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            } else {
                self.presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        } else {
            self
        }
    }

    @ViewBuilder
    func adaptiveClearTextEditor() -> some View {
        if #available(iOS 16.0, *) {
            self.scrollContentBackground(.hidden)
        } else {
            self.onAppear {
                UITextView.appearance().backgroundColor = .clear
            }
        }
    }
}

// MARK: - iOS 15.0+ Native PHPickerViewController Wrapper (Images & Videos for iPhone 7 & iPhone 11)
struct SystemPhotoVideoPicker: UIViewControllerRepresentable {
    enum MediaFilter {
        case images
        case videos
    }

    let filter: MediaFilter
    let onPickedImage: ((UIImage) -> Void)?
    let onPickedVideoURL: ((URL) -> Void)?

    init(
        filter: MediaFilter,
        onPickedImage: ((UIImage) -> Void)? = nil,
        onPickedVideoURL: ((URL) -> Void)? = nil
    ) {
        self.filter = filter
        self.onPickedImage = onPickedImage
        self.onPickedVideoURL = onPickedVideoURL
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        switch filter {
        case .images:
            config.filter = .images
        case .videos:
            config.filter = .videos
        }
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: SystemPhotoVideoPicker

        init(parent: SystemPhotoVideoPicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider else { return }

            switch parent.filter {
            case .images:
                if provider.canLoadObject(ofClass: UIImage.self) {
                    provider.loadObject(ofClass: UIImage.self) { object, _ in
                        guard let img = object as? UIImage else { return }
                        DispatchQueue.main.async {
                            self.parent.onPickedImage?(img)
                        }
                    }
                }

            case .videos:
                let movieIdentifier = UTType.movie.identifier
                if provider.hasItemConformingToTypeIdentifier(movieIdentifier) {
                    provider.loadFileRepresentation(forTypeIdentifier: movieIdentifier) { tempURL, _ in
                        guard let tempURL = tempURL else { return }
                        let ext = tempURL.pathExtension.isEmpty ? "mp4" : tempURL.pathExtension
                        let safeCopy = FileManager.default.temporaryDirectory
                            .appendingPathComponent("subaru_vid_\(UUID().uuidString).\(ext)")
                        do {
                            if FileManager.default.fileExists(atPath: safeCopy.path) {
                                try FileManager.default.removeItem(at: safeCopy)
                            }
                            try FileManager.default.copyItem(at: tempURL, to: safeCopy)
                            DispatchQueue.main.async {
                                self.parent.onPickedVideoURL?(safeCopy)
                            }
                        } catch {
                            // Ignore copy failure gracefully
                        }
                    }
                }
            }
        }
    }
}

// MARK: - iOS 15.0+ UIActivityViewController Share Sheet Wrapper
struct ActivityShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
