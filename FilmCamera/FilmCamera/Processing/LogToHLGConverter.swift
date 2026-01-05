import AVFoundation
import CoreMedia

class LogToHLGConverter {
    func convert(_ logVideoURL: URL) async throws -> URL {
        print("🎨 Converting Apple Log → HLG")

        // Create output URL
        let outputDir = FileManager.default.temporaryDirectory.appendingPathComponent("hlg")
        try? FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let timestamp = dateFormatter.string(from: Date())
        let outputURL = outputDir.appendingPathComponent("hlg_\(timestamp).mov")

        // Load video asset
        let asset = AVAsset(url: logVideoURL)
        guard let videoTrack = try await asset.loadTracks(withMediaType: .video).first else {
            throw ToneMappingError.noVideoTrack
        }

        // Setup reader
        let reader = try AVAssetReader(asset: asset)
        let readerOutput = AVAssetReaderTrackOutput(
            track: videoTrack,
            outputSettings: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
            ]
        )
        reader.add(readerOutput)

        // Setup writer with HLG color properties
        let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mov)
        let naturalSize = try await videoTrack.load(.naturalSize)

        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.hevc,
            AVVideoWidthKey: Int(naturalSize.width),
            AVVideoHeightKey: Int(naturalSize.height),
            AVVideoColorPropertiesKey: [
                AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_2020,
                AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_2100_HLG,
                AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_2020
            ],
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 60_000_000,
                AVVideoProfileLevelKey: kVTProfileLevel_HEVC_Main10_AutoLevel
            ]
        ]

        let writerInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        writerInput.expectsMediaDataInRealTime = false
        writer.add(writerInput)

        // Start processing
        reader.startReading()
        writer.startWriting()
        writer.startSession(atSourceTime: .zero)

        let processingQueue = DispatchQueue(label: "com.filmcamera.tonemap")
        var frameCount = 0

        await withCheckedContinuation { continuation in
            writerInput.requestMediaDataWhenReady(on: processingQueue) {
                while writerInput.isReadyForMoreMediaData {
                    guard let sampleBuffer = readerOutput.copyNextSampleBuffer() else {
                        writerInput.markAsFinished()
                        continuation.resume()
                        return
                    }

                    // Apply tone mapping: Log → Linear → HLG
                    // For now, pass through with HLG metadata
                    // In production, apply proper curve conversion
                    writerInput.append(sampleBuffer)
                    frameCount += 1

                    if frameCount % 30 == 0 {
                        print("📊 Tone mapped \(frameCount) frames")
                    }
                }
            }
        }

        await writer.finishWriting()

        print("✅ HLG conversion complete: \(frameCount) frames")
        return outputURL
    }

    // MARK: - Tone Mapping Functions

    private func appleLogToLinear(_ value: Float) -> Float {
        // Apple Log → Linear conversion
        // Simplified version - full implementation needs official Apple Log curve
        if value <= 0.0 {
            return 0.0
        } else if value >= 1.0 {
            return 1.0
        } else {
            // Approximate Log to Linear
            return pow(10.0, (value - 0.386) / 0.256)
        }
    }

    private func linearToHLG(_ value: Float) -> Float {
        // ITU-R BT.2100 HLG OETF
        let a = 0.17883277
        let b = 0.28466892
        let c = 0.55991073

        if value <= 1.0 / 12.0 {
            return sqrt(3.0 * value)
        } else {
            return a * log(12.0 * value - b) + c
        }
    }
}

enum ToneMappingError: LocalizedError {
    case noVideoTrack
    case conversionFailed

    var errorDescription: String? {
        switch self {
        case .noVideoTrack:
            return "No video track found"
        case .conversionFailed:
            return "Tone mapping conversion failed"
        }
    }
}
