import Foundation
import AVFoundation

struct CameraSettings {
    enum Resolution: String, CaseIterable {
        case uhd4K30 = "4K 30fps"
        case hd1080p60 = "1080p 60fps"

        var preset: AVCaptureSession.Preset {
            switch self {
            case .uhd4K30:
                return .hd4K3840x2160
            case .hd1080p60:
                return .hd1920x1080
            }
        }

        var frameRate: Double {
            switch self {
            case .uhd4K30:
                return 30.0
            case .hd1080p60:
                return 60.0
            }
        }
    }

    var resolution: Resolution = .uhd4K30
    var enableAppleLog: Bool = true
    var enableHDR: Bool = true
}

enum RecordingState {
    case idle
    case recording
    case processing
    case completed
    case error(Error)
}
