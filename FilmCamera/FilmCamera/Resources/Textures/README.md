# Film Grain Textures

This directory contains film grain texture images used for the grain overlay effect.

## Required Texture

**film_grain_16mm.png**
- Resolution: 2048x2048 pixels (or higher)
- Format: PNG, grayscale
- Seamlessly tileable
- Represents authentic 16mm film grain

## Where to Get Grain Textures

### Commercial Sources
- **FilmConvert** - Authentic scanned film grain
- **RocketStock** - Film grain overlay packs
- **ActionVFX** - Film grain elements
- **Red Giant Universe** - Film grain textures

### Free Sources
- **FootageCrate** - Free film grain overlays
- **Videvo** - Free stock footage (grain loops)
- **FreeStockFootage** - Grain texture images

### DIY Approach
1. Scan actual 16mm/35mm film
2. Extract grain from uniform areas
3. Create tileable texture in Photoshop
4. Export as grayscale PNG
5. Test for seamless tiling

## Grain Texture Specifications

- **Format**: PNG (grayscale)
- **Resolution**: 2048x2048 or 4096x4096
- **Bit Depth**: 8-bit or 16-bit
- **Seamless**: Must tile without visible seams
- **Intensity**: Mid-gray background (128) with grain variation

## Creating Seamless Grain

In Photoshop or similar:
1. Apply film grain or scan real film
2. Use Offset filter (50%, 50%)
3. Clone stamp the seam
4. Verify tiling by duplicating 2x2
5. Adjust levels to center at 50% gray

## Film Stock Variations

Different film stocks have different grain characteristics:

- **Kodak 500T**: Medium grain, warm feel
- **Kodak 250D**: Fine grain, sharp detail
- **Kodak Tri-X**: Heavy grain, classic B&W texture

You can create separate grain textures for each stock or use one universal grain with varying intensity (controlled in code).

## Usage in App

The grain texture is:
1. Loaded as Metal texture
2. Sampled with tiling and animation
3. Applied with stock-specific intensity
4. Blended with film-emulated video

## Testing

1. Add grain texture to Resources/Textures/
2. Build and run app
3. Record test footage
4. Check grain looks natural at 100% zoom
5. Verify grain animates (doesn't static stick)
6. Test on both bright and dark footage
