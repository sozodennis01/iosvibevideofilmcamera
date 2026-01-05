import AVFoundation
import CoreMedia

class VideoRecorder {
    private var assetWriter: AVAssetWriter?
    private var assetWriterInput: AVAssetWriterInput?
    private var startTime: CMTime?
    private var isRecording = false

    private let settings: CameraSettings
    private var outputURL: URL?

    init(settings: CameraSettings) {
        self.settings = settings
    }

    // MARK: - Recording Control

    func startRecording() throws -> URL {
        // Create temp directory if needed
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent("recordings")
        try? FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)

        // Generate unique filename
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let timestamp = dateFormatter.string(from: Date())
        let filename = "recording_\(timestamp).mov"
        let fileURL = tempDir.appendingPathComponent(filename)

        // Remove existing file if any
        try? FileManager.default.removeItem(at: fileURL)

        // Create asset writer
        let writer = try AVAssetWriter(outputURL: fileURL, fileType: .mov)

        // Configure video settings for Apple Log HEVC
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.hevc,
            AVVideoWidthKey: settings.resolution == .uhd4K30 ? 3840 : 1920,
            AVVideoHeightKey: settings.resolution == .uhd4K30 ? 2160 : 1080,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 60_000_000, // 60 Mbps
                AVVideoProfileLevelKey: kVTProfileLevel_HEVC_Main10_AutoLevel,
                AVVideoExpectedSourceFrameRateKey: settings.resolution.frameRate,
                AVVideoAllowFrameReorderingKey: true
            ]
        ]

        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        writerInput.expectsMediaDataInRealTime = true

        // Configure color properties for Apple Log
        if settings.enableAppleLog {
            writerInput.sourceFormatHint = createAppleLogFormatDescription()
        }

        guard writer.canAdd(writerInput) else {
            throw RecordingError.cannotAddInput
        }

        writer.add(writerInput)

        self.assetWriter = writer
        self.assetWriterInput = writerInput
        self.outputURL = fileURL
        self.startTime = nil
        self.isRecording = true

        return fileURL
    }

    func append(sampleBuffer: CMSampleBuffer) {
        guard isRecording,
              let writer = assetWriter,
              let input = assetWriterInput else { return }

        let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)

        // Start writing session on first sample
        if writer.status == .unknown {
            writer.startWriting()
            writer.startSession(atSourceTime: timestamp)
            startTime = timestamp
        }

        // Append sample buffer
        if writer.status == .writing, input.isReadyForMoreMediaData {
            input.append(sampleBuffer)
        }
    }

    func stopRecording() async throws -> URL {
        guard isRecording,
              let writer = assetWriter,
              let input = assetWriterInput,
              let outputURL = outputURL else {
            throw RecordingError.notRecording
        }

        isRecording = false

        input.markAsFinished()

        await writer.finishWriting()

        if writer.status == .failed {
            if let error = writer.error {
                throw error
            }
            throw RecordingError.writingFailed
        }

        // Clean up
        self.assetWriter = nil
        self.assetWriterInput = nil
        self.startTime = nil
        self.outputURL = nil

        return outputURL
    }

    var recordingDuration: TimeInterval {
        guard let startTime = startTime else { return 0 }
        let currentTime = CMClockGetTime(CMClockGetHostTimeClock())
        return CMTimeGetSeconds(CMTimeSubtract(currentTime, startTime))
    }

    // MARK: - Helper Methods

    private func createAppleLogFormatDescription() -> CMFormatDescription? {
        var formatDescription: CMFormatDescription?
        let extensions: [CFString: Any] = [
            kCVImageBufferColorPrimariesKey: kCVImageBufferColorPrimaries_ITU_R_2020,
            kCVImageBufferTransferFunctionKey: kCVImageBufferTransferFunction_ITU_R_2100_HLG,
            kCVImageBufferYCbCrMatrixKey: kCVImageBufferYCbCrMatrix_ITU_R_2020
        ]

        CMVideoFormatDescriptionCreate(
            allocator: kCFAllocatorDefault,
            codecType: kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange,
            width: settings.resolution == .uhd4K30 ? 3840 : 1920,
            height: settings.resolution == .uhd4K30 ? 2160 : 1080,
            extensions: extensions as CFDictionary,
            formatDescriptionOut: &formatDescription
        )

        return formatDescription
    }
}

// MARK: - Errors

enum RecordingError: LocalizedError {
    case cannotAddInput
    case notRecording
    case writingFailed

    var errorDescription: String? {
        switch self {
        case .cannotAddInput:
            return "Cannot add video input to asset writer"
        case .notRecording:
            return "Not currently recording"
        case .writingFailed:
            return "Failed to write video file"
        }
    }
}
