import AVFoundation
import Photos

class HDRVideoExporter {
    func export(_ hlgVideoURL: URL) async throws -> URL {
        print("💾 Exporting final HDR video")

        // For now, the HLG video is already in the final format
        // In production, we might want to add additional optimization here

        return hlgVideoURL
    }

    func saveToPhotos(_ videoURL: URL) async throws {
        print("📸 Saving to Photos library")

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoURL)
        }

        print("✅ Saved to Photos library")
    }

    func cleanup(tempFiles: [URL]) {
        for url in tempFiles {
            try? FileManager.default.removeItem(at: url)
            print("🗑️ Cleaned up: \(url.lastPathComponent)")
        }
    }
}
