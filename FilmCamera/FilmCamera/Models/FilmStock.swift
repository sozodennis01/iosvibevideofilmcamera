import Foundation

enum FilmStock: String, CaseIterable, Identifiable {
    case kodak500T = "Kodak 500T"
    case kodak250D = "Kodak 250D"
    case kodakTriX = "Kodak Tri-X"

    var id: String { rawValue }

    var lutFileName: String {
        switch self {
        case .kodak500T:
            return "Kodak_500T"
        case .kodak250D:
            return "Kodak_250D"
        case .kodakTriX:
            return "Kodak_TriX"
        }
    }

    var halationIntensity: Float {
        switch self {
        case .kodak500T:
            return 0.3
        case .kodak250D:
            return 0.25
        case .kodakTriX:
            return 0.15
        }
    }

    var grainIntensity: Float {
        switch self {
        case .kodak500T:
            return 0.2
        case .kodak250D:
            return 0.15
        case .kodakTriX:
            return 0.4
        }
    }

    var description: String {
        switch self {
        case .kodak500T:
            return "Tungsten-balanced, warm, creamy highlights"
        case .kodak250D:
            return "Daylight-balanced, neutral, vibrant"
        case .kodakTriX:
            return "Black & white, high contrast, classic grain"
        }
    }

    var isBlackAndWhite: Bool {
        self == .kodakTriX
    }
}
