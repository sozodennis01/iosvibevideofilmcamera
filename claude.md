# Film Camera App - Claude Implementation Guide

## Overview
This document provides the implementation roadmap for the Film Camera app based on PLAN.md. This is an iPhone 16 Pro film camera app that shoots in Apple Log with live LUT preview and auto-applies film emulation on save.

## Implementation Status: Week 1 - Core Capture

### Architecture Summary
```
FilmCameraApp (iOS)
├── Models/
│   ├── FilmStock.swift (Film stock definitions)
│   └── CameraSettings.swift (Recording settings)
├── Camera/
│   ├── CaptureSessionManager.swift (AVFoundation camera control)
│   ├── VideoRecorder.swift (AVAssetWriter for HEVC Log)
│   └── CameraViewModel.swift (SwiftUI view model)
├── Rendering/
│   ├── MetalLUTRenderer.swift (Live preview LUT)
│   ├── LUTProcessor.metal (Metal shader for LUT)
│   └── LUTLoader.swift (Load .cube files)
├── Processing/
│   ├── FilmEmulationPipeline.swift (LUT + halation + grain)
│   ├── FilmEffects.metal (Halation & grain shaders)
│   ├── LogToHLGConverter.swift (Tone mapping)
│   └── HDRVideoExporter.swift (HEVC HLG export)
├── UI/
│   ├── CameraView.swift (Main camera interface)
│   ├── FilmStockSelector.swift (Film stock picker)
│   └── ProcessingIndicator.swift (Progress UI)
├── Resources/
│   ├── LUTs/
│   │   ├── Kodak_500T.cube
│   │   ├── Kodak_250D.cube
│   │   └── Kodak_TriX.cube
│   └── Textures/
│       └── film_grain_16mm.png
└── Info.plist (Camera & Photos permissions)
```

## Core Components Implementation

### 1. Film Stock Model
```swift
enum FilmStock: String, CaseIterable, Identifiable {
    case kodak500T = "Kodak 500T"
    case kodak250D = "Kodak 250D"
    case kodakTriX = "Kodak Tri-X"

    var id: String { rawValue }
    var lutFileName: String
    var halationIntensity: Float
    var grainIntensity: Float
    var description: String
}
```

### 2. Capture Session Manager
- Discover iPhone 16 Pro rear camera
- Configure for Apple Log (HEVC 10-bit)
- Support 4K30 and 1080p60 formats
- Handle camera permissions
- Provide sample buffer output for Metal preview

### 3. Metal LUT Renderer
- Real-time LUT application via Metal shader
- 3D LUT texture loading from .cube files
- Target 30fps+ preview performance
- GPU-accelerated color grading

### 4. Video Recorder
- AVAssetWriter configuration for HEVC Apple Log
- Save clean Log files (no LUT baked in)
- File management (temp directory)
- Recording state management

### 5. Film Emulation Pipeline
- Apply LUT in Log color space
- Halation effect (highlight bloom)
- Film grain overlay
- All processing in Metal compute shaders
- Target <15 seconds for 10-second clip

### 6. Log to HLG Converter
- Apple Log → Linear conversion
- Linear → HLG (ITU-R BT.2100) conversion
- Preserve highlight rolloff
- Maintain 10-bit color depth

### 7. HDR Video Exporter
- HEVC 10-bit HLG output
- Correct color metadata:
  - Transfer: kCVImageBufferTransferFunction_ITU_R_2100_HLG
  - Primaries: kCVImageBufferColorPrimaries_ITU_R_2020
- 60Mbps bitrate target
- Photos library integration

## Week 1 Implementation Checklist

### Project Setup
- [x] Create iOS SwiftUI project
- [x] Configure project for iOS 17.0+
- [x] Add AVFoundation, Metal, MetalKit, Photos frameworks
- [x] Configure camera and photo library permissions in Info.plist

### Core Models
- [x] FilmStock enum with 3 film stocks
- [x] CameraSettings struct (resolution, format)
- [x] Recording state management

### Camera Capture
- [x] CaptureSessionManager with Apple Log support
- [x] Format discovery for HEVC + Apple Log
- [x] Sample buffer output delegate
- [x] Camera permission handling

### Metal Rendering
- [x] MetalLUTRenderer class
- [x] Metal shader for 3D LUT application
- [x] LUT file loader (.cube format)
- [x] Preview pipeline integration

### Video Recording
- [x] VideoRecorder with AVAssetWriter
- [x] HEVC codec configuration
- [x] File management (temp/final directories)
- [x] Recording lifecycle (start/stop/save)

### UI Foundation
- [x] CameraView with preview
- [x] Record button with state
- [x] FilmStockSelector UI
- [x] Basic processing indicator

## Key Technical Decisions

### 1. Recording Format
- **Choice:** HEVC with Apple Log, 10-bit, 4K30 default
- **Rationale:** Hardware-accelerated, preserves dynamic range
- **Alternative:** ProRes (rejected: larger file sizes)

### 2. Live Preview
- **Choice:** Metal shader with 3D LUT only
- **Rationale:** Fast enough for 30fps, shows film look
- **Note:** No halation/grain in preview (too expensive)

### 3. Post-Processing
- **Choice:** Metal compute shaders for all effects
- **Rationale:** GPU acceleration, A18 Pro optimization
- **Target:** <15 seconds for 10-second clip

### 4. Color Pipeline
- **Choice:** Keep Log → Apply effects → Tone map to HLG
- **Rationale:** Preserves dynamic range, HDR compatible
- **Note:** HLG chosen over PQ for better SDR fallback

### 5. File Management
- **Choice:** Auto-delete original Log, keep final HLG
- **Rationale:** Save storage, user gets shareable file
- **Future:** Add "keep Log" option in Pro mode

## Performance Targets

### Live Preview
- **Target:** 30fps minimum (4K30), 60fps (1080p60)
- **GPU Usage:** <80%
- **Thermal:** No throttling during normal recording

### Post-Processing
- **Speed:** <15 seconds per 10-second clip
- **Quality:** Match Blackmagic Camera + manual Resolve grade
- **Reliability:** Zero crashes in 100 cycles

### File Sizes
- **Recording:** ~200MB/minute (HEVC Log)
- **Final:** ~250MB/minute (HEVC HLG)
- **Processing temp:** +200MB peak

## Testing Checklist

### Camera Capture
- [ ] Apple Log format detection on iPhone 16 Pro
- [ ] 4K30 recording without dropped frames
- [ ] 1080p60 recording without dropped frames
- [ ] Thermal performance during 10min+ recording

### Metal Preview
- [ ] LUT applied correctly in real-time
- [ ] 30fps+ preview performance
- [ ] GPU usage monitoring
- [ ] Switch between film stocks smoothly

### Post-Processing
- [ ] Film emulation completes in <15 seconds
- [ ] Visual quality matches expectations
- [ ] HLG metadata correct
- [ ] HDR display verification

### Export & Share
- [ ] Photos library save works
- [ ] YouTube HDR badge appears
- [ ] Instagram/TikTok SDR fallback looks good
- [ ] Files play on Mac/iPad/Apple TV

## Resource Requirements

### LUT Files (.cube format)
- Kodak 500T: Tungsten-balanced, warm tones
- Kodak 250D: Daylight-balanced, neutral
- Kodak Tri-X: B&W, high contrast

### Grain Textures
- 16mm film grain (2K resolution)
- Seamlessly tileable
- Appropriate for each film stock

### Permissions (Info.plist)
```xml
<key>NSCameraUsageDescription</key>
<string>Film Camera needs camera access to record video with film emulation</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>Save your film-style videos to Photos</string>

<key>NSMicrophoneUsageDescription</key>
<string>Record audio with your video</string>
```

## Known Challenges & Solutions

### Challenge 1: Apple Log Format Detection
- **Issue:** Format availability varies by device
- **Solution:** Graceful fallback to standard formats, warn user

### Challenge 2: Preview Performance
- **Issue:** 3D LUT lookup can be expensive
- **Solution:** Optimize shader, use smaller preview resolution

### Challenge 3: Processing Speed
- **Issue:** Halation + grain might be slow
- **Solution:** Metal compute shaders, batch processing, async

### Challenge 4: Thermal Management
- **Issue:** Continuous recording generates heat
- **Solution:** Monitor thermal state, disable processing if throttling

### Challenge 5: Storage Management
- **Issue:** Large file sizes accumulate quickly
- **Solution:** Auto-cleanup temp files, warn at 90% storage

## Next Steps (Week 2+)

### Week 2: Post-Processing Pipeline
1. Implement halation Metal shader
2. Add film grain overlay
3. Build Log → Linear → HLG converter
4. Test tone mapping on HDR display
5. Optimize processing performance

### Week 3: Integration & Testing
1. Auto-processing on stop recording
2. Add all 3 film stocks
3. End-to-end testing
4. Upload to YouTube/Instagram
5. Quality validation

### Week 4: Polish & Beta
1. UI/UX refinement
2. Settings screen
3. Error handling
4. Photos integration
5. TestFlight preparation

## Success Criteria

### MVP Complete When:
- ✅ Records 4K30 Apple Log
- ✅ Shows live LUT preview at 30fps+
- ✅ Auto-processes film emulation in <15 seconds
- ✅ Exports HEVC 10-bit HLG
- ✅ Saves to Photos library
- ✅ Works with all 3 film stocks
- ✅ Zero crashes in testing

### Ready to Ship When:
- Clean, intuitive UI
- Proper error handling
- Acceptable performance on iPhone 16 Pro
- Validated output quality
- TestFlight tested by 5+ users

## Implementation Notes

### Code Style
- Swift 5.9+
- SwiftUI for all UI
- Async/await for processing
- Metal for all rendering
- Combine for state management

### Project Structure
- MVVM architecture
- Separation of concerns
- Testable components
- Clear module boundaries

### Performance Philosophy
- GPU-first for all effects
- Async processing off main thread
- Lazy loading of assets
- Memory-efficient video processing

## Resources & References

### Apple Documentation
- AVFoundation Programming Guide
- Metal Shading Language Specification
- AVCaptureDevice Format Discovery
- HLG and HDR Video

### Color Science
- Apple Log transfer function
- ITU-R BT.2100 (HLG specification)
- 3D LUT cube file format
- Film emulation techniques

### Tools
- Xcode 16+
- Instruments (GPU profiling)
- RenderDoc (shader debugging)
- IINA (HDR video playback)

---

**Status:** Week 1 Implementation (Core Capture)
**Last Updated:** 2026-01-05
**Next Milestone:** Apple Log recording + Metal LUT preview working
