# Film Camera App

A professional film camera app for iPhone 16 Pro that shoots in Apple Log with live LUT preview and automatically applies film emulation on save, exporting as shareable HDR video.

## Features

- **Apple Log Recording**: Capture 10-bit Apple Log video (4K30 or 1080p60)
- **Live LUT Preview**: See your film look in real-time while shooting
- **Automatic Film Emulation**: Auto-apply LUT, halation, and grain on save
- **HDR Export**: HEVC 10-bit HLG output for social media and professional use
- **3 Film Stocks**:
  - Kodak 500T (tungsten, warm, creamy highlights)
  - Kodak 250D (daylight, neutral, vibrant)
  - Kodak Tri-X (B&W, high contrast, classic grain)

## Architecture

```
FilmCamera/
├── Models/                     # Film stock & settings definitions
│   ├── FilmStock.swift
│   └── CameraSettings.swift
├── Camera/                     # AVFoundation capture pipeline
│   ├── CaptureSessionManager.swift
│   ├── VideoRecorder.swift
│   └── CameraViewModel.swift
├── Rendering/                  # Metal LUT preview
│   ├── MetalLUTRenderer.swift
│   ├── LUTLoader.swift
│   └── Shaders.metal
├── Processing/                 # Post-processing pipeline
│   ├── FilmEmulationPipeline.swift
│   ├── LogToHLGConverter.swift
│   └── HDRVideoExporter.swift
├── UI/                         # SwiftUI interface
│   ├── CameraView.swift
│   ├── FilmStockSelector.swift
│   └── ProcessingIndicator.swift
└── Resources/                  # LUTs & textures
    ├── LUTs/
    │   ├── Kodak_500T.cube
    │   ├── Kodak_250D.cube
    │   └── Kodak_TriX.cube
    └── Textures/
        └── film_grain_16mm.png
```

## Technical Pipeline

### Recording Phase
```
iPhone 16 Pro Camera (Apple Log)
    ↓
AVCaptureSession
    ├── Format: HEVC + Apple Log (10-bit)
    ├── Resolution: 4K30 or 1080p60
    └── File: ~200-250MB/min
    ↓
Metal Preview (Live LUT)
    ├── Real-time film look
    └── 30fps+ performance
    ↓
Save to Disk (Clean Log)
```

### Processing Phase (Automatic)
```
Saved HEVC Log File
    ↓
Film Emulation (Metal)
    ├── 1. Apply LUT (in Log space)
    ├── 2. Halation (highlight bloom)
    └── 3. Film grain overlay
    ↓
Tone Mapping
    ├── Apple Log → Linear
    └── Linear → HLG (ITU-R BT.2100)
    ↓
Export HEVC 10-bit HLG
    ├── Transfer: HLG
    ├── Primaries: Rec. 2020
    └── Bitrate: 60Mbps
    ↓
Save to Photos Library
```

## Requirements

- **Device**: iPhone 16 Pro (recommended for Apple Log support)
- **iOS**: 17.0+
- **Xcode**: 16.0+
- **macOS**: Sequoia or later

### Permissions (Info.plist)
- Camera access
- Photo library add
- Microphone (for audio)

## Setup

### 1. Clone Repository
```bash
git clone https://github.com/sozodennis01/iosvibevideofilmcamera.git
cd iosvibevideofilmcamera/FilmCamera
```

### 2. Add Film LUTs
The app includes placeholder identity LUTs. For production use:

1. Obtain real film emulation LUTs (.cube format)
2. Replace files in `FilmCamera/Resources/LUTs/`:
   - `Kodak_500T.cube`
   - `Kodak_250D.cube`
   - `Kodak_TriX.cube`

See `Resources/LUTs/README.md` for sources and specifications.

### 3. Add Film Grain Texture
1. Obtain or create seamless film grain texture
2. Add as `FilmCamera/Resources/Textures/film_grain_16mm.png`
3. Recommended: 2048x2048 grayscale PNG

See `Resources/Textures/README.md` for details.

### 4. Open in Xcode
```bash
open FilmCamera.xcodeproj
```

### 5. Build & Run
1. Select iPhone 16 Pro (or simulator for UI testing)
2. Build and run (⌘R)
3. Grant camera and photo permissions
4. Start recording!

## Usage

1. **Launch App** → Camera opens with Kodak 500T selected
2. **Select Film Stock** → Swipe through 3 film stocks
3. **See Live Preview** → Film look applied in real-time
4. **Tap Record** → Start recording (red button)
5. **Tap Stop** → Recording ends
6. **Auto-Processing** → "Developing film..." notification
7. **Complete** → Video saved to Photos (10-15 seconds)
8. **Share** → HDR preserved on YouTube, looks great on Instagram

## Performance Targets

- **Live Preview**: 30fps+ (4K30) or 60fps (1080p60)
- **Processing**: <15 seconds per 10-second clip
- **Quality**: Match Blackmagic Camera + manual Resolve grade
- **File Size**: ~250MB/minute (final HLG)

## Development Status

### ✅ Week 1: Core Capture (Complete)
- [x] Camera capture with Apple Log support
- [x] Metal LUT renderer for live preview
- [x] Video recording (HEVC Log)
- [x] Film stock model & UI

### 🚧 Week 2: Post-Processing Pipeline (In Progress)
- [x] Film emulation pipeline structure
- [x] Log to HLG tone mapping
- [x] HDR video exporter
- [ ] Full Metal shader implementation
- [ ] Halation and grain effects
- [ ] Performance optimization

### ⏳ Week 3: Integration & Testing
- [ ] End-to-end testing
- [ ] Upload to YouTube/Instagram
- [ ] Quality validation
- [ ] Performance profiling

### ⏳ Week 4: Polish & Beta
- [ ] UI/UX refinement
- [ ] Error handling
- [ ] TestFlight preparation

## Known Limitations

1. **LUTs are placeholders** - Replace with real film LUTs for production
2. **Grain texture missing** - Add film grain PNG for grain effect
3. **Metal shaders simplified** - Full implementation needs optimization
4. **Apple Log detection** - Gracefully falls back on non-Pro devices
5. **Processing speed** - Not yet optimized to <15 second target

## Testing

### On Device (iPhone 16 Pro)
1. Test Apple Log format detection
2. Record 4K30 and 1080p60
3. Verify live LUT preview performance
4. Check processing completes without errors
5. Upload HLG file to YouTube → verify HDR badge

### In Simulator
1. UI/UX testing only
2. Camera features won't work
3. Use for layout and interaction testing

## Troubleshooting

### "Apple Log format not found"
- Device may not support Apple Log
- Try on iPhone 16 Pro or newer
- Check iOS version is 17.0+

### "LUT file not found"
- Ensure .cube files are in Resources/LUTs/
- Check file names match exactly
- Rebuild project

### "Failed to create Metal texture"
- Metal not supported on simulator
- Test on physical device
- Check Metal capability

### Processing takes too long
- Expected on first run (shader compilation)
- Optimize Metal compute shaders
- Reduce video resolution for testing

## Contributing

This is a prototype/MVP implementation. Areas for improvement:

1. **Performance**: Optimize Metal shaders for <15 second processing
2. **Quality**: Add real film LUTs and grain textures
3. **Features**: Add settings screen, 24fps mode, keep Log option
4. **Testing**: Comprehensive testing on iPhone 16 Pro
5. **Polish**: Better error handling, progress feedback

## Resources

### Apple Documentation
- [AVFoundation Programming Guide](https://developer.apple.com/av-foundation/)
- [Metal Shading Language](https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf)
- [HDR Video in iOS](https://developer.apple.com/videos/play/wwdc2022/10120/)

### Color Science
- [ITU-R BT.2100 (HLG Specification)](https://www.itu.int/rec/R-REC-BT.2100)
- [Apple Log Technical Details](https://developer.apple.com/documentation/avfoundation/avcapturecolorspace/applelog)

## License

MIT License - See LICENSE file for details

## Author

Built during Winter Break 2026 as a prototype film camera app for iPhone 16 Pro.

Based on comprehensive plan in `PLAN.md` and implementation guide in `claude.md`.

---

**Status**: Week 1 Complete - Core Capture Working ✅
**Next**: Week 2 - Post-Processing Pipeline Optimization
