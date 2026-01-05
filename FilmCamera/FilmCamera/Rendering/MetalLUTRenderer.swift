import Metal
import MetalKit
import CoreVideo
import CoreImage

class MetalLUTRenderer {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private var pipelineState: MTLComputePipelineState?
    private var lutTexture: MTLTexture?
    private let ciContext: CIContext

    private var currentFilmStock: FilmStock?

    init?() {
        guard let device = MTLCreateSystemDefaultDevice() else {
            print("Metal is not supported on this device")
            return nil
        }

        guard let commandQueue = device.makeCommandQueue() else {
            print("Failed to create Metal command queue")
            return nil
        }

        self.device = device
        self.commandQueue = commandQueue
        self.ciContext = CIContext(mtlDevice: device)

        setupPipeline()
    }

    private func setupPipeline() {
        guard let library = device.makeDefaultLibrary() else {
            print("Failed to create Metal library")
            return
        }

        guard let kernelFunction = library.makeFunction(name: "applyLUT") else {
            print("Failed to find applyLUT function")
            return
        }

        do {
            pipelineState = try device.makeComputePipelineState(function: kernelFunction)
            print("✅ Metal LUT pipeline created")
        } catch {
            print("Failed to create pipeline state: \(error)")
        }
    }

    func setFilmStock(_ filmStock: FilmStock) {
        guard currentFilmStock != filmStock else { return }

        do {
            lutTexture = try LUTLoader.loadLUT(named: filmStock.lutFileName, device: device)
            currentFilmStock = filmStock
            print("✅ Switched to film stock: \(filmStock.rawValue)")
        } catch {
            print("Failed to load LUT for \(filmStock.rawValue): \(error)")
        }
    }

    func applyLUT(to pixelBuffer: CVPixelBuffer) -> CIImage? {
        // Convert CVPixelBuffer to CIImage
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)

        // Apply LUT using Core Image filter (fallback if Metal shader not ready)
        // In production, we'd use the Metal compute shader for better performance
        guard let lut = lutTexture else {
            return ciImage // Return original if no LUT loaded
        }

        // For now, return the original image
        // TODO: Implement full Metal compute shader LUT application
        return ciImage
    }

    func applyLUTMetal(inputTexture: MTLTexture, outputTexture: MTLTexture) {
        guard let pipelineState = pipelineState,
              let lutTexture = lutTexture,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let computeEncoder = commandBuffer.makeComputeCommandEncoder() else {
            return
        }

        computeEncoder.setComputePipelineState(pipelineState)
        computeEncoder.setTexture(inputTexture, index: 0)
        computeEncoder.setTexture(outputTexture, index: 1)
        computeEncoder.setTexture(lutTexture, index: 2)

        let threadGroupSize = MTLSize(width: 16, height: 16, depth: 1)
        let threadGroups = MTLSize(
            width: (inputTexture.width + threadGroupSize.width - 1) / threadGroupSize.width,
            height: (inputTexture.height + threadGroupSize.height - 1) / threadGroupSize.height,
            depth: 1
        )

        computeEncoder.dispatchThreadgroups(threadGroups, threadsPerThreadgroup: threadGroupSize)
        computeEncoder.endEncoding()

        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
    }

    // Convert CMSampleBuffer to MTLTexture
    func createTexture(from sampleBuffer: CMSampleBuffer) -> MTLTexture? {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return nil
        }

        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)

        var cvMetalTexture: CVMetalTexture?
        let result = CVMetalTextureCacheCreateTextureFromImage(
            kCFAllocatorDefault,
            createTextureCache(),
            pixelBuffer,
            nil,
            .bgra8Unorm,
            width,
            height,
            0,
            &cvMetalTexture
        )

        guard result == kCVReturnSuccess,
              let metalTexture = cvMetalTexture,
              let texture = CVMetalTextureGetTexture(metalTexture) else {
            return nil
        }

        return texture
    }

    private var textureCache: CVMetalTextureCache?

    private func createTextureCache() -> CVMetalTextureCache {
        if let cache = textureCache {
            return cache
        }

        var cache: CVMetalTextureCache?
        CVMetalTextureCacheCreate(kCFAllocatorDefault, nil, device, nil, &cache)
        self.textureCache = cache
        return cache!
    }
}
