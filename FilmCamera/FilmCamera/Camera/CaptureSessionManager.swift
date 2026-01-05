import AVFoundation
import UIKit

protocol CaptureSessionDelegate: AnyObject {
    func captureSession(_ session: CaptureSessionManager, didOutput sampleBuffer: CMSampleBuffer)
}

class CaptureSessionManager: NSObject {
    private let session = AVCaptureSession()
    private var videoDevice: AVCaptureDevice?
    private var videoInput: AVCaptureDeviceInput?
    private var videoOutput: AVCaptureVideoDataOutput?
    private let outputQueue = DispatchQueue(label: "com.filmcamera.videooutput")

    weak var delegate: CaptureSessionDelegate?
    var settings: CameraSettings

    private(set) var isSessionRunning = false

    init(settings: CameraSettings = CameraSettings()) {
        self.settings = settings
        super.init()
    }

    // MARK: - Setup

    func setupCaptureSession() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }

        // Find the rear camera with Apple Log support
        guard let device = findBestCameraDevice() else {
            throw CameraError.deviceNotFound
        }
        self.videoDevice = device

        // Configure for Apple Log if available
        if settings.enableAppleLog {
            try configureAppleLog(for: device)
        }

        // Add video input
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else {
            throw CameraError.cannotAddInput
        }
        session.addInput(input)
        self.videoInput = input

        // Configure video output
        let output = AVCaptureVideoDataOutput()
        output.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
        ]
        output.setSampleBufferDelegate(self, queue: outputQueue)
        output.alwaysDiscardsLateVideoFrames = true

        guard session.canAddOutput(output) else {
            throw CameraError.cannotAddOutput
        }
        session.addOutput(output)
        self.videoOutput = output

        // Set session preset
        if session.canSetSessionPreset(settings.resolution.preset) {
            session.sessionPreset = settings.resolution.preset
        }
    }

    private func findBestCameraDevice() -> AVCaptureDevice? {
        // Try to find iPhone 16 Pro rear triple camera
        if let device = AVCaptureDevice.default(.builtInTripleCamera, for: .video, position: .back) {
            return device
        }

        // Fallback to wide angle camera
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
            return device
        }

        return AVCaptureDevice.default(for: .video)
    }

    private func configureAppleLog(for device: AVCaptureDevice) throws {
        // Find format that supports Apple Log
        let logFormat = device.formats.first { format in
            let logSupported = format.supportedColorSpaces.contains(.appleLog)
            let codecSupported = format.formatDescription.mediaSubType == kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange

            // Check frame rate support
            let frameRateSupported = format.videoSupportedFrameRateRanges.contains { range in
                range.minFrameRate <= settings.resolution.frameRate &&
                range.maxFrameRate >= settings.resolution.frameRate
            }

            return logSupported && codecSupported && frameRateSupported
        }

        guard let format = logFormat else {
            print("Warning: Apple Log format not found, using standard format")
            return
        }

        try device.lockForConfiguration()
        defer { device.unlockForConfiguration() }

        device.activeFormat = format
        device.activeColorSpace = .appleLog

        // Set frame rate
        let frameDuration = CMTime(value: 1, timescale: CMTimeScale(settings.resolution.frameRate))
        device.activeVideoMinFrameDuration = frameDuration
        device.activeVideoMaxFrameDuration = frameDuration

        print("✅ Apple Log configured: \(format)")
    }

    // MARK: - Session Control

    func startSession() {
        guard !isSessionRunning else { return }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
            DispatchQueue.main.async {
                self?.isSessionRunning = true
            }
        }
    }

    func stopSession() {
        guard isSessionRunning else { return }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.stopRunning()
            DispatchQueue.main.async {
                self?.isSessionRunning = false
            }
        }
    }

    // MARK: - Camera Controls

    func focus(at point: CGPoint) {
        guard let device = videoDevice else { return }

        do {
            try device.lockForConfiguration()
            defer { device.unlockForConfiguration() }

            if device.isFocusPointOfInterestSupported {
                device.focusPointOfInterest = point
                device.focusMode = .autoFocus
            }

            if device.isExposurePointOfInterestSupported {
                device.exposurePointOfInterest = point
                device.exposureMode = .autoExpose
            }
        } catch {
            print("Failed to configure focus/exposure: \(error)")
        }
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        return layer
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CaptureSessionManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                      didOutput sampleBuffer: CMSampleBuffer,
                      from connection: AVCaptureConnection) {
        delegate?.captureSession(self, didOutput: sampleBuffer)
    }
}

// MARK: - Errors

enum CameraError: LocalizedError {
    case deviceNotFound
    case cannotAddInput
    case cannotAddOutput
    case appleLogNotSupported

    var errorDescription: String? {
        switch self {
        case .deviceNotFound:
            return "Camera device not found"
        case .cannotAddInput:
            return "Cannot add camera input"
        case .cannotAddOutput:
            return "Cannot add video output"
        case .appleLogNotSupported:
            return "Apple Log format not supported on this device"
        }
    }
}
