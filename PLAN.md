# Film Camera App - Project Plan

**BLUF:** Film camera app for iPhone 16 Pro - shoot Apple Log with live LUT preview, auto-apply film emulation on save, export as shareable HDR (HEVC HLG). No grading UI, just pick film stock and shoot.

---

## 🎯 Vision

**Problem:** Mobile videographers want the film aesthetic but don't want to grade footage. Existing apps either:
- Give you raw Log footage requiring desktop grading (Blackmagic Camera)
- Oversimplify with filters that don't leverage iPhone's HDR capabilities
- Overwhelm with controls (Filmic Pro)

**Solution:** Automatic film emulation pipeline that preserves HDR quality while requiring zero technical knowledge.

**Target Device:** iPhone 16 Pro (optimized for A18 Pro chip, 48MP Fusion camera, 10-bit Apple Log)

---

## 🏗️ Technical Architecture

### Phase 1: Live Capture & Preview

```
iPhone 16 Pro Camera (Apple Log)
    ↓
AVCaptureSession
├── Format: HEVC + Apple Log (10-bit)
├── Resolution: 4K30 or 1080p60
├── Codec: Hardware-accelerated HEVC encoder
└── File size: ~200-250MB/min
    ↓
Metal Pipeline (Real-Time Preview)
├── Apply LUT via Metal shader
├── Show film look in real-time
├── NO halation/grain (too heavy for live preview)
└── Target: 30fps minimum preview performance
    ↓
Record to Disk
└── Save HEVC Apple Log (NO LUT baked in - clean Log)
```

**Key Design:** User sees film look live via LUT preview, but recording preserves clean Log for processing flexibility.

---

### Phase 2: Auto Post-Processing (Background)

```
Saved HEVC Log File
    ↓
Apply Film Emulation Stack (in Log space)
├── 1. Apply LUT (e.g., Kodak 500T)
├── 2. Halation (highlight bloom)
├── 3. Film grain (16mm texture)
└── All processing stays in Log color space
    ↓
Tone Map: Apple Log → HLG
├── Apple Log curve → Linear
├── (Optional) Film tone curve adjustments
└── Linear → HLG curve (ITU-R BT.2100)
    ↓
Export: HEVC 10-bit HLG
├── Transfer: ITU-R BT.2100 HLG
├── Primaries: Rec. 2020 wide color
├── Bitrate: 60Mbps
└── File size: ~250-300MB/min
    ↓
Save to Photos / Share
```

**Processing time target:** <15 seconds for 10-second clip on A18 Pro

---

## 🛠️ Tech Stack

| Component | Technology | Purpose | iPhone 16 Pro Advantage |
|-----------|-----------|---------|-------------------------|
| **Camera control** | AVFoundation | Access Apple Log, set formats | A18 Pro ISP, 48MP Fusion camera |
| **Live preview** | Metal shaders | Real-time LUT application | 6-core GPU, 17% faster than A17 Pro |
| **Recording** | AVAssetWriter | Save HEVC Log to disk | Hardware HEVC encoder |
| **Post-processing** | Metal compute shaders | LUT + halation + grain | Metal 3, ray tracing cores |
| **Tone mapping** | Metal (custom) | Log → HLG conversion | 10-bit color pipeline |
| **Export** | AVAssetWriter | HEVC 10-bit HLG output | Hardware acceleration |

---

## 📁 File Flow

```
Recording Phase:
├── Input: Camera sensor (Linear, 10-bit)
├── Encode: HEVC Apple Log (~200MB/min)
└── Save: /Documents/temp/recording_001.mov

Processing Phase (auto-triggered on stop):
├── Load: /Documents/temp/recording_001.mov (Log)
├── Process: Film emulation stack (Metal compute)
├── Tone map: Apple Log → HLG
└── Export: /Documents/final/recording_001_500T.mov (HLG)

Cleanup:
├── Delete: /Documents/temp/recording_001.mov (original Log)
└── Keep: /Documents/final/recording_001_500T.mov (shareable HDR)
└── Save to Photos: User's camera roll
```

---

## 👤 User Experience

### Recording Flow
1. **Launch app** → Camera opens with default film stock (Kodak 500T)
2. **Swipe film selector** → Choose from 3 film stocks
   - Kodak 500T (tungsten, warm, creamy highlights)
   - Kodak 250D (daylight, neutral, vibrant)
   - Kodak Tri-X (B&W, high contrast, classic grain)
3. **Live preview** → See film look applied in real-time via LUT
4. **Tap record button** → Start recording (HEVC Apple Log saved)
5. **Tap stop** → Recording ends

### Post-Processing (Automatic)
6. **"Developing film…"** notification appears
7. **10-15 seconds later** → "Film developed! ✓"
8. **Video appears in Photos app** → Ready to share
9. **Share to Instagram/YouTube** → HDR preserved (HLG)
10. **Automatic SDR tone mapping** → Looks good on non-HDR displays

**Zero grading. Zero exports. Zero technical knowledge needed.**

---

## 🎨 MVP Feature Set (v1.0)

### Must-Have (Launch)
- ✅ 3 film stocks (Kodak 500T, 250D, Tri-X)
- ✅ 4K30 or 1080p60 recording (user selectable)
- ✅ Live LUT preview (Metal shader)
- ✅ Auto film emulation on stop recording
- ✅ Export to Photos app (HEVC HLG)
- ✅ Share sheet integration
- ✅ Simple UI: film stock selector + record button
- ✅ Background processing with progress indicator

### Nice-to-Have (v1.1)
- ⏱️ Recording time indicator
- ⏱️ Storage space warning
- ⏱️ Tap-to-focus/exposure
- ⏱️ Grid overlay (rule of thirds)

### Future (v2.0+)
- 🔮 More film stocks (Portra 400, Cinestill 800T, etc.) - paid packs
- 🔮 Keep original Log option (Pro mode toggle)
- 🔮 Adjustable grain/halation intensity sliders
- 🔮 Batch processing of multiple clips
- 🔮 ProRes export option (for pro users)
- 🔮 Custom LUT import

---

## ⚡ iPhone 16 Pro Optimizations

### Hardware Advantages
- **A18 Pro chip:** 6-core CPU (2 performance + 4 efficiency), 6-core GPU
- **Neural Engine:** 16-core, 35 trillion operations/sec (for future ML grain/halation)
- **48MP Fusion camera:** 2nd-gen quad-pixel sensor, 100% Focus Pixels
- **ProRes & Log:** Native Apple Log support, HEVC hardware encoding
- **Display:** Super Retina XDR (HDR10, Dolby Vision) - perfect for preview validation

### Performance Targets
- **Live preview:** 30fps minimum (4K30) or 60fps (1080p60)
- **Recording:** Zero dropped frames, hardware-accelerated HEVC
- **Processing:** <15 seconds for 10-second clip
- **Thermal:** Keep phone under thermal throttling threshold
- **Battery:** Moderate drain acceptable (processing happens post-record)

### Storage Considerations
**Per 1-minute recording:**
- During recording: ~200MB (Log file)
- During processing: +200MB temp buffer
- After processing: ~250MB (final HLG file)
- After cleanup: ~250MB total (original Log deleted)

**Recommended storage:** 256GB+ for serious use

---

## 🧪 Technical Validation Checklist

### Winter Break Prototype Tests

#### Week 1: Core Capture
- [ ] **Format availability test**
  - Confirm HEVC + Apple Log on iPhone 16 Pro
  - Test 4K30 vs 1080p60 format selection
  - Verify 10-bit color depth in metadata
  - Test AVCaptureDevice format discovery

- [ ] **Live preview test**
  - Implement Metal LUT shader
  - Test APPLE_LOG_160T_OSM.cube in Metal
  - Measure preview frame rate (target: 30fps+)
  - Monitor GPU usage (target: <80%)

- [ ] **Recording test**
  - Implement AVAssetWriter for HEVC Log
  - Verify no dropped frames during recording
  - Measure actual file sizes (compare to estimates)
  - Test thermal performance (10min+ recording)

#### Week 2: Post-Processing Pipeline
- [ ] **Film emulation test**
  - Implement LUT application in Metal compute shader
  - Add halation shader (highlight bloom)
  - Add film grain overlay (16mm texture)
  - Measure processing time (target: <15sec/10sec clip)

- [ ] **Tone mapping test**
  - Build Apple Log → Linear → HLG converter
  - Test on HDR display (iPhone, verify HLG metadata)
  - Compare to Blackmagic Camera + manual Resolve grading
  - Check highlight rolloff (no clipping)

- [ ] **Export test**
  - Implement HEVC 10-bit HLG export
  - Verify HLG metadata (transfer: BT.2100 HLG, primaries: Rec.2020)
  - Upload to YouTube, verify HDR badge
  - Test Instagram/TikTok compatibility (SDR fallback)

#### Week 3: Quality Validation
- [ ] **Visual quality test**
  - Compare to Blackmagic Camera raw footage
  - Test all 3 film stocks (500T, 250D, Tri-X)
  - Verify grain looks natural (not digital)
  - Check halation doesn't oversaturate

- [ ] **Performance test**
  - Measure end-to-end processing time
  - Monitor A18 Pro CPU/GPU usage
  - Check thermal throttling (back-to-back clips)
  - Test battery drain (10 clips in a row)

- [ ] **File compatibility test**
  - Import HLG files into Final Cut Pro
  - Test playback on Mac/iPad/Apple TV
  - Verify HDR display on compatible screens
  - Check file sizes match estimates

#### Week 4: Integration & Polish
- [ ] **Auto-processing flow**
  - Implement background processing on stop
  - Add progress indicator UI
  - Handle interruptions (phone call, low battery)
  - Test Photos app save integration

- [ ] **Error handling**
  - Handle low storage gracefully
  - Manage thermal throttling
  - Recover from processing failures
  - Provide user-friendly error messages

- [ ] **UI polish**
  - Film stock selector (swipe or picker)
  - Record button (clean, obvious)
  - Processing status ("Developing film…")
  - Settings screen (resolution, format)

---

## 📐 Code Architecture (High-Level)

```swift
// MARK: - Main App Structure

class FilmCameraApp {
    // Recording subsystem
    var captureSession: AVCaptureSession
    var videoDevice: AVCaptureDevice  // iPhone 16 Pro rear camera
    var metalRenderer: MetalLUTRenderer  // Live preview
    var assetWriter: AVAssetWriter  // Save Log to disk

    // Processing subsystem
    var filmEmulator: FilmEmulationPipeline  // LUT + halation + grain
    var toneMapper: LogToHLGConverter  // Apple Log → HLG
    var exporter: HDRVideoExporter  // HEVC 10-bit HLG

    // User state
    var selectedFilmStock: FilmStock = .kodak500T
    var recordingURL: URL?
    var isProcessing: Bool = false
}

// MARK: - Film Stock Definitions

enum FilmStock: String, CaseIterable {
    case kodak500T = "Kodak 500T"
    case kodak250D = "Kodak 250D"
    case kodakTriX = "Kodak Tri-X"

    var lutFileName: String {
        // Returns path to .cube file
    }

    var halationIntensity: Float {
        // Returns 0.0-1.0 for highlight bloom
    }

    var grainIntensity: Float {
        // Returns 0.0-1.0 for grain overlay
    }
}

// MARK: - Recording Flow

extension FilmCameraApp {
    func setupCaptureSession() {
        // 1. Discover iPhone 16 Pro rear camera
        // 2. Find Apple Log format (HEVC, 4K30 or 1080p60)
        // 3. Configure AVCaptureSession
        // 4. Setup Metal preview with LUT
    }

    func startRecording() {
        // 1. Create temp file URL
        // 2. Configure AVAssetWriter for HEVC Log
        // 3. Start writing frames
        // 4. Update UI (recording indicator)
    }

    func stopRecording() {
        // 1. Finalize recording
        // 2. Save recording URL
        // 3. Trigger auto-processing
        autoProcessFilmEmulation()
    }
}

// MARK: - Processing Flow

extension FilmCameraApp {
    func autoProcessFilmEmulation() {
        Task {
            isProcessing = true
            showProcessingNotification("Developing film…")

            // 1. Load Log file from temp directory
            let logURL = recordingURL!

            // 2. Apply film emulation (Metal)
            let emulatedURL = try await filmEmulator.process(
                logURL,
                filmStock: selectedFilmStock
            )

            // 3. Tone map Log → HLG
            let hlgURL = try await toneMapper.convert(emulatedURL)

            // 4. Export HEVC HLG
            let finalURL = try await exporter.export(hlgURL)

            // 5. Save to Photos app
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: finalURL)
            }

            // 6. Cleanup temp files
            try FileManager.default.removeItem(at: logURL)
            try FileManager.default.removeItem(at: emulatedURL)

            isProcessing = false
            showCompletionNotification("Film developed! ✓")
        }
    }
}

// MARK: - Metal Rendering

class MetalLUTRenderer {
    var device: MTLDevice
    var commandQueue: MTLCommandQueue
    var pipelineState: MTLRenderPipelineState
    var lutTexture: MTLTexture  // 3D LUT texture

    func applyLUT(to texture: MTLTexture) -> MTLTexture {
        // Apply LUT via Metal shader for live preview
    }
}

class FilmEmulationPipeline {
    var device: MTLDevice
    var commandQueue: MTLCommandQueue

    func process(_ videoURL: URL, filmStock: FilmStock) async throws -> URL {
        // 1. Load LUT for film stock
        // 2. Apply LUT in Log space (Metal compute)
        // 3. Apply halation shader
        // 4. Overlay film grain texture
        // 5. Return processed video URL
    }
}

class LogToHLGConverter {
    func convert(_ logVideoURL: URL) async throws -> URL {
        // 1. Read Apple Log frames
        // 2. Convert Log → Linear (apply inverse curve)
        // 3. (Optional) Apply film tone curve
        // 4. Convert Linear → HLG (apply HLG curve)
        // 5. Write frames to new file with HLG metadata
    }
}

class HDRVideoExporter {
    func export(_ hlgVideoURL: URL) async throws -> URL {
        // 1. Setup AVAssetWriter
        // 2. Configure HEVC 10-bit HLG settings
        //    - Transfer: kCVImageBufferTransferFunction_ITU_R_2100_HLG
        //    - Primaries: kCVImageBufferColorPrimaries_ITU_R_2020
        //    - Bitrate: 60Mbps
        // 3. Write final shareable file
    }
}
```

---

## 🗓️ Winter Break Timeline

### Week 1: Proof of Concept (Dec 23-29)
**Goal:** Get Apple Log recording working with live LUT preview

**Tasks:**
- [ ] Project setup (SwiftUI + AVFoundation + Metal)
- [ ] Discover and configure iPhone 16 Pro camera for Apple Log
- [ ] Implement basic AVCaptureSession for HEVC recording
- [ ] Build Metal LUT shader for live preview
- [ ] Test with one film stock (Kodak 500T)
- [ ] Measure frame rate, GPU usage, thermal performance

**Deliverable:** App records 4K30 Apple Log, shows live LUT preview

---

### Week 2: Post-Processing Pipeline (Dec 30 - Jan 5)
**Goal:** Build complete film emulation and tone mapping pipeline

**Tasks:**
- [ ] Implement halation shader (highlight bloom)
- [ ] Add film grain overlay texture
- [ ] Build Apple Log → Linear converter
- [ ] Build Linear → HLG converter
- [ ] Implement HEVC HLG export with correct metadata
- [ ] Test on HDR display, verify quality

**Deliverable:** Auto-processing works, outputs shareable HLG files

---

### Week 3: Integration & Testing (Jan 6-12)
**Goal:** Connect recording + processing, validate quality

**Tasks:**
- [ ] Implement auto-process on stop recording
- [ ] Add all 3 film stocks (500T, 250D, Tri-X)
- [ ] Build film stock selector UI
- [ ] Add progress indicator during processing
- [ ] Test end-to-end pipeline (record → process → share)
- [ ] Upload test clips to YouTube, Instagram, verify HDR/SDR
- [ ] Get feedback from film photographers

**Deliverable:** Working end-to-end prototype, validated quality

---

### Week 4: Polish & Beta Prep (Jan 13-19)
**Goal:** UI polish, error handling, TestFlight preparation

**Tasks:**
- [ ] Design clean UI (film selector, record button)
- [ ] Add settings screen (resolution, format options)
- [ ] Implement error handling (low storage, thermal, etc.)
- [ ] Add Photos app save integration
- [ ] Add share sheet
- [ ] Write README with demo videos
- [ ] Prepare TestFlight build for beta testers

**Deliverable:** Polished prototype ready for beta testing

---

## 🎯 Success Metrics

### Technical Performance
- **Live preview:** 30fps+ (4K30) or 60fps (1080p60)
- **Processing speed:** <15 seconds for 10-second clip
- **Quality:** Indistinguishable from Blackmagic Camera + manual Resolve grade
- **Stability:** Zero crashes in 100 record/process cycles

### User Experience
- **Time to first clip:** <30 seconds (open app → record → share)
- **Workflow:** Zero grading knowledge required
- **Shareability:** HDR preserved on YouTube, looks good on Instagram SDR

### Market Validation
- **Beta feedback:** 8/10+ satisfaction from film photographers
- **Use case:** Actually used for real projects (not just novelty)
- **Differentiation:** Clearly better than alternatives for target user

---

## 🚀 Competitive Positioning

| App | Pros | Cons | Our Advantage |
|-----|------|------|---------------|
| **Blackmagic Camera** | Professional Log, free | Requires manual grading | We auto-finish the job |
| **Filmic Pro** | Lots of controls | Overwhelming UI, no HDR | Simpler UX, HDR output |
| **Native Camera** | Built-in, easy | No film aesthetic, limited control | Better quality + film look |
| **Halide** | Great photo app | Photo-focused, not video | Video-first, auto-processing |

**Our unique value:** Film aesthetic + HDR quality + zero technical knowledge required.

---

## 💡 Key Design Principles

1. **Automatic over manual:** Do the hard work for the user
2. **Quality over features:** 3 perfect film stocks > 20 mediocre ones
3. **HDR-native:** Preserve iPhone 16 Pro's 10-bit quality
4. **Shareable by default:** Export format works everywhere
5. **Fast iteration:** Ship MVP fast, validate market, iterate based on feedback

---

## 🔧 Development Environment

### Requirements
- **Hardware:** iPhone 16 Pro (for testing Apple Log)
- **Software:** Xcode 16+, macOS Sequoia
- **Skills:** Swift, SwiftUI, AVFoundation, Metal, color science
- **Assets:** Film LUTs (.cube files), grain textures

### Resources
- Apple Developer Documentation (AVFoundation, Metal)
- Film LUTs (Kodak 500T, 250D, Tri-X)
- Apple Log technical specs
- HLG (ITU-R BT.2100) specification
- Metal shading language reference

---

## 📝 Open Questions to Resolve

### Technical
- [ ] Can Metal process halation + grain fast enough for <15sec target?
- [ ] Does Apple Log → HLG tone mapping preserve highlight rolloff?
- [ ] What's the best approach for film grain (texture overlay vs procedural)?
- [ ] Should we use AVFoundation's built-in tone mapping or custom Metal?

### Product
- [ ] What should the app be called? (FilmCamera, LogFilm, InstantFilm?)
- [ ] Should we offer 24fps recording (more cinematic)?
- [ ] What's the pricing model? (Free with IAP? Paid upfront? Subscription?)
- [ ] Should we keep Log files by default or auto-delete?

### Market
- [ ] Who's the primary user? (Instagram creators? YouTube filmmakers? Photo hobbyists?)
- [ ] What's the killer use case? (Travel vlogs? Wedding videos? Skateboarding?)
- [ ] How do we market this? (TestFlight → Twitter/Reddit? Paid ads? Influencer seeding?)

---

## 🎬 Bottom Line

**What we're building:**
- 📹 iPhone 16 Pro film camera app
- 🎨 Shoot Apple Log, live LUT preview
- ✨ Auto film emulation (LUT + halation + grain)
- 🌈 Export HEVC 10-bit HLG (HDR, shareable)
- 🎯 Zero grading UI, just pick film stock and shoot

**Why it matters:**
- Blackmagic Camera gives you Log, but requires desktop grading
- Native Camera app doesn't leverage 10-bit HDR for creative looks
- Film aesthetic is popular, but manual grading is a barrier

**Why we can win:**
- You have the skills (embedded, software eng, AVFoundation)
- iPhone 16 Pro has the hardware (A18 Pro, Apple Log, HDR display)
- Market validation exists (Halide, Blackmagic Camera prove demand)
- Timing is right (winter break → prototype → polish → summer launch)

**This is buildable in 4 weeks. Let's ship it.**

---

## 🏁 Next Action

**Start with:** Apple Log capture + Metal LUT preview (Week 1 goal)

**First milestone:** Record 4K30 Apple Log, see live film look

**Ready to build?** Yes. Let's go.
