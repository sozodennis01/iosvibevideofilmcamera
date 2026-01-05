import SwiftUI
import AVFoundation
import Combine

@MainActor
class CameraViewModel: ObservableObject {
    @Published var recordingState: RecordingState = .idle
    @Published var selectedFilmStock: FilmStock = .kodak500T
    @Published var recordingDuration: TimeInterval = 0
    @Published var processingProgress: Double = 0

    private var captureSession: CaptureSessionManager?
    private var videoRecorder: VideoRecorder?
    private var metalRenderer: MetalLUTRenderer?
    private var filmEmulator: FilmEmulationPipeline?
    private var toneMapper: LogToHLGConverter?
    private var exporter: HDRVideoExporter?

    private var settings = CameraSettings()
    private var recordingURL: URL?
    private var durationTimer: Timer?

    init() {
        setupCamera()
        setupProcessing()
    }

    private func setupCamera() {
        captureSession = CaptureSessionManager(settings: settings)
        videoRecorder = VideoRecorder(settings: settings)
        metalRenderer = MetalLUTRenderer()

        do {
            try captureSession?.setupCaptureSession()
            metalRenderer?.setFilmStock(selectedFilmStock)
        } catch {
            print("Failed to setup camera: \(error)")
            recordingState = .error(error)
        }
    }

    private func setupProcessing() {
        filmEmulator = FilmEmulationPipeline()
        toneMapper = LogToHLGConverter()
        exporter = HDRVideoExporter()
    }

    // MARK: - Camera Control

    func startSession() {
        captureSession?.startSession()
    }

    func stopSession() {
        captureSession?.stopSession()
    }

    func startRecording() {
        guard recordingState == .idle else { return }

        do {
            recordingURL = try videoRecorder?.startRecording()
            recordingState = .recording
            startDurationTimer()
            print("🎥 Recording started")
        } catch {
            print("Failed to start recording: \(error)")
            recordingState = .error(error)
        }
    }

    func stopRecording() {
        guard recordingState == .recording else { return }

        stopDurationTimer()

        Task {
            do {
                guard let url = try await videoRecorder?.stopRecording() else {
                    throw RecordingError.notRecording
                }

                recordingURL = url
                print("✅ Recording saved: \(url.lastPathComponent)")

                // Auto-process
                await autoProcessFilmEmulation()
            } catch {
                print("Failed to stop recording: \(error)")
                recordingState = .error(error)
            }
        }
    }

    func changeFilmStock(_ filmStock: FilmStock) {
        selectedFilmStock = filmStock
        metalRenderer?.setFilmStock(filmStock)
    }

    // MARK: - Auto-Processing

    private func autoProcessFilmEmulation() async {
        guard let logURL = recordingURL,
              let filmEmulator = filmEmulator,
              let toneMapper = toneMapper,
              let exporter = exporter else {
            return
        }

        recordingState = .processing
        processingProgress = 0.0

        do {
            print("🎬 Starting film emulation pipeline...")

            // Step 1: Apply film emulation (LUT + halation + grain)
            processingProgress = 0.1
            let emulatedURL = try await filmEmulator.process(logURL, filmStock: selectedFilmStock)
            print("✅ Film emulation complete")

            // Step 2: Tone map Log → HLG
            processingProgress = 0.5
            let hlgURL = try await toneMapper.convert(emulatedURL)
            print("✅ Tone mapping complete")

            // Step 3: Export final video
            processingProgress = 0.8
            let finalURL = try await exporter.export(hlgURL)
            print("✅ Export complete")

            // Step 4: Save to Photos
            processingProgress = 0.9
            try await exporter.saveToPhotos(finalURL)
            print("✅ Saved to Photos")

            // Step 5: Cleanup temp files
            exporter.cleanup(tempFiles: [logURL, emulatedURL])
            processingProgress = 1.0

            recordingState = .completed
            print("🎉 Film developed successfully!")

            // Reset after 2 seconds
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            recordingState = .idle
            recordingDuration = 0

        } catch {
            print("❌ Processing failed: \(error)")
            recordingState = .error(error)
        }
    }

    // MARK: - Duration Timer

    private func startDurationTimer() {
        recordingDuration = 0
        durationTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                self.recordingDuration = self.videoRecorder?.recordingDuration ?? 0
            }
        }
    }

    private func stopDurationTimer() {
        durationTimer?.invalidate()
        durationTimer = nil
    }

    // MARK: - Helpers

    var formattedDuration: String {
        let minutes = Int(recordingDuration) / 60
        let seconds = Int(recordingDuration) % 60
        let centiseconds = Int((recordingDuration.truncatingRemainder(dividingBy: 1)) * 10)
        return String(format: "%02d:%02d.%01d", minutes, seconds, centiseconds)
    }

    var isRecording: Bool {
        if case .recording = recordingState {
            return true
        }
        return false
    }

    var isProcessing: Bool {
        if case .processing = recordingState {
            return true
        }
        return false
    }
}
