# Film LUTs

This directory contains 3D LUT (Look-Up Table) files for film emulation.

## Current LUTs

The placeholder LUTs provided are **identity LUTs** (no color change). For production use, replace them with actual film emulation LUTs.

### Film Stocks

1. **Kodak 500T** - Tungsten-balanced, warm tones, creamy highlights
2. **Kodak 250D** - Daylight-balanced, neutral, vibrant colors
3. **Kodak Tri-X** - Black & white, high contrast, classic grain

## LUT File Format

The app expects `.cube` files with the following format:

```
TITLE "Film Name"
LUT_3D_SIZE 32

# RGB triplets (32x32x32 = 32,768 lines)
0.000000 0.000000 0.000000
0.032258 0.000000 0.000000
...
1.000000 1.000000 1.000000
```

## Where to Get Film LUTs

### Commercial Sources (Recommended)
- **FilmConvert** - Professional film emulation LUTs
- **Juan Melara** - Film LUT packs
- **RocketStock** - Film emulation bundles
- **IWLTBAP** - Film conversion LUTs

### Free Sources
- **FreePresets.com** - Some free film LUTs
- **Lutify.me** - Free sample packs
- **Color grading communities** - Reddit, forums

### DIY Approach
1. Scan real film negatives
2. Create LUTs in DaVinci Resolve
3. Export as `.cube` files
4. Test and refine

## Testing Your LUTs

1. Replace the placeholder `.cube` files
2. Build and run the app
3. Record test footage in different lighting
4. Check preview matches final output
5. Verify HDR/SDR compatibility

## LUT Specifications

- **Size**: 32x32x32 (recommended for performance)
- **Format**: Adobe .cube
- **Color Space**: Rec. 2020 (for HDR)
- **Input**: Apple Log
- **Output**: Linear (before HLG conversion)

## Notes

- LUTs are applied in Log color space
- Larger LUT sizes (64x64x64) provide better accuracy but slower performance
- Test on iPhone 16 Pro for Apple Log compatibility
- Ensure LUTs preserve highlight rolloff for HDR
