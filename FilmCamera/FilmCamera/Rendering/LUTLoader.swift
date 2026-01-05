import Foundation
import Metal

class LUTLoader {
    // Parse .cube LUT files
    static func loadLUT(named name: String, device: MTLDevice) throws -> MTLTexture? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "cube") else {
            print("Warning: LUT file \(name).cube not found, using identity LUT")
            return createIdentityLUT(device: device)
        }

        let content = try String(contentsOf: url, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)

        var lutSize = 32 // Default size
        var lutData: [Float] = []

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Skip comments and empty lines
            if trimmed.isEmpty || trimmed.hasPrefix("#") {
                continue
            }

            // Parse LUT size
            if trimmed.hasPrefix("LUT_3D_SIZE") {
                let components = trimmed.components(separatedBy: .whitespaces)
                if let size = components.last, let value = Int(size) {
                    lutSize = value
                }
                continue
            }

            // Parse RGB values
            let components = trimmed.components(separatedBy: .whitespaces)
                .filter { !$0.isEmpty }

            if components.count == 3,
               let r = Float(components[0]),
               let g = Float(components[1]),
               let b = Float(components[2]) {
                lutData.append(r)
                lutData.append(g)
                lutData.append(b)
                lutData.append(1.0) // Alpha channel
            }
        }

        // Create 3D texture
        let descriptor = MTLTextureDescriptor()
        descriptor.textureType = .type3D
        descriptor.pixelFormat = .rgba32Float
        descriptor.width = lutSize
        descriptor.height = lutSize
        descriptor.depth = lutSize
        descriptor.usage = [.shaderRead]

        guard let texture = device.makeTexture(descriptor: descriptor) else {
            throw LUTError.textureCreationFailed
        }

        // Upload LUT data
        let region = MTLRegion(
            origin: MTLOrigin(x: 0, y: 0, z: 0),
            size: MTLSize(width: lutSize, height: lutSize, depth: lutSize)
        )

        lutData.withUnsafeBytes { bytes in
            texture.replace(
                region: region,
                mipmapLevel: 0,
                slice: 0,
                withBytes: bytes.baseAddress!,
                bytesPerRow: lutSize * 4 * MemoryLayout<Float>.size,
                bytesPerImage: lutSize * lutSize * 4 * MemoryLayout<Float>.size
            )
        }

        print("✅ Loaded LUT: \(name).cube (\(lutSize)x\(lutSize)x\(lutSize))")
        return texture
    }

    // Create identity LUT (no color change)
    private static func createIdentityLUT(device: MTLDevice, size: Int = 32) -> MTLTexture? {
        let descriptor = MTLTextureDescriptor()
        descriptor.textureType = .type3D
        descriptor.pixelFormat = .rgba32Float
        descriptor.width = size
        descriptor.height = size
        descriptor.depth = size
        descriptor.usage = [.shaderRead]

        guard let texture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }

        var lutData: [Float] = []
        for b in 0..<size {
            for g in 0..<size {
                for r in 0..<size {
                    lutData.append(Float(r) / Float(size - 1))
                    lutData.append(Float(g) / Float(size - 1))
                    lutData.append(Float(b) / Float(size - 1))
                    lutData.append(1.0)
                }
            }
        }

        let region = MTLRegion(
            origin: MTLOrigin(x: 0, y: 0, z: 0),
            size: MTLSize(width: size, height: size, depth: size)
        )

        lutData.withUnsafeBytes { bytes in
            texture.replace(
                region: region,
                mipmapLevel: 0,
                slice: 0,
                withBytes: bytes.baseAddress!,
                bytesPerRow: size * 4 * MemoryLayout<Float>.size,
                bytesPerImage: size * size * 4 * MemoryLayout<Float>.size
            )
        }

        print("✅ Created identity LUT (\(size)x\(size)x\(size))")
        return texture
    }
}

enum LUTError: LocalizedError {
    case fileNotFound
    case textureCreationFailed
    case invalidFormat

    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "LUT file not found"
        case .textureCreationFailed:
            return "Failed to create Metal texture"
        case .invalidFormat:
            return "Invalid LUT file format"
        }
    }
}
