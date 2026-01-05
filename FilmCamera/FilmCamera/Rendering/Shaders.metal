#include <metal_stdlib>
using namespace metal;

// MARK: - LUT Application Shader

kernel void applyLUT(
    texture2d<float, access::read> inputTexture [[texture(0)]],
    texture2d<float, access::write> outputTexture [[texture(1)]],
    texture3d<float, access::sample> lutTexture [[texture(2)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= inputTexture.get_width() || gid.y >= inputTexture.get_height()) {
        return;
    }

    // Read input pixel
    float4 inputColor = inputTexture.read(gid);

    // Sample 3D LUT
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float3 lutCoord = inputColor.rgb;
    float3 outputColor = lutTexture.sample(s, lutCoord).rgb;

    // Write output
    outputTexture.write(float4(outputColor, inputColor.a), gid);
}

// MARK: - Film Emulation Shader

struct FilmParameters {
    float halationIntensity;
    float grainIntensity;
    float time;
};

kernel void filmEmulation(
    texture2d<float, access::read> inputTexture [[texture(0)]],
    texture2d<float, access::write> outputTexture [[texture(1)]],
    texture3d<float, access::sample> lutTexture [[texture(2)]],
    texture2d<float, access::sample> grainTexture [[texture(3)]],
    constant FilmParameters& params [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= inputTexture.get_width() || gid.y >= inputTexture.get_height()) {
        return;
    }

    // Read input pixel
    float4 inputColor = inputTexture.read(gid);

    // Step 1: Apply LUT in Log space
    constexpr sampler s(coord::normalized, address::clamp_to_edge, filter::linear);
    float3 lutColor = lutTexture.sample(s, inputColor.rgb).rgb;

    // Step 2: Apply halation (highlight bloom)
    float luminance = dot(lutColor, float3(0.299, 0.587, 0.114));
    float halation = smoothstep(0.7, 1.0, luminance);
    float3 bloomColor = lutColor * halation * params.halationIntensity;
    lutColor = saturate(lutColor + bloomColor);

    // Step 3: Add film grain
    float2 grainCoord = float2(gid) / float2(inputTexture.get_width(), inputTexture.get_height());
    grainCoord = fract(grainCoord * 4.0 + params.time); // Tile and animate
    float grainValue = grainTexture.sample(s, grainCoord).r;
    grainValue = (grainValue - 0.5) * params.grainIntensity;
    lutColor = saturate(lutColor + grainValue);

    // Write output
    outputTexture.write(float4(lutColor, inputColor.a), gid);
}

// MARK: - Halation Shader (Highlight Bloom)

kernel void halation(
    texture2d<float, access::read> inputTexture [[texture(0)]],
    texture2d<float, access::write> outputTexture [[texture(1)]],
    constant float& intensity [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= inputTexture.get_width() || gid.y >= inputTexture.get_height()) {
        return;
    }

    float4 color = inputTexture.read(gid);

    // Calculate luminance
    float lum = dot(color.rgb, float3(0.299, 0.587, 0.114));

    // Bloom only affects highlights
    float bloom = smoothstep(0.7, 1.0, lum);

    // Add bloom to highlights
    float3 bloomColor = color.rgb * bloom * intensity;
    color.rgb = saturate(color.rgb + bloomColor);

    outputTexture.write(color, gid);
}

// MARK: - Grain Shader

kernel void filmGrain(
    texture2d<float, access::read> inputTexture [[texture(0)]],
    texture2d<float, access::write> outputTexture [[texture(1)]],
    texture2d<float, access::sample> grainTexture [[texture(2)]],
    constant float& intensity [[buffer(0)]],
    constant float& time [[buffer(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= inputTexture.get_width() || gid.y >= inputTexture.get_height()) {
        return;
    }

    float4 color = inputTexture.read(gid);

    // Sample grain texture with tiling and animation
    constexpr sampler s(coord::normalized, address::repeat, filter::linear);
    float2 grainCoord = float2(gid) / float2(inputTexture.get_width(), inputTexture.get_height());
    grainCoord = fract(grainCoord * 4.0 + time);

    float grain = grainTexture.sample(s, grainCoord).r;
    grain = (grain - 0.5) * intensity;

    color.rgb = saturate(color.rgb + grain);

    outputTexture.write(color, gid);
}

// MARK: - Tone Mapping Shaders

// Apple Log to Linear conversion
float appleLogToLinear(float value) {
    if (value <= 0.0) {
        return 0.0;
    } else if (value >= 1.0) {
        return 1.0;
    } else {
        // Simplified Apple Log curve
        return pow(10.0, (value - 0.386) / 0.256);
    }
}

// Linear to HLG conversion (ITU-R BT.2100)
float linearToHLG(float value) {
    const float a = 0.17883277;
    const float b = 0.28466892;
    const float c = 0.55991073;

    if (value <= 1.0 / 12.0) {
        return sqrt(3.0 * value);
    } else {
        return a * log(12.0 * value - b) + c;
    }
}

kernel void logToHLG(
    texture2d<float, access::read> inputTexture [[texture(0)]],
    texture2d<float, access::write> outputTexture [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= inputTexture.get_width() || gid.y >= inputTexture.get_height()) {
        return;
    }

    float4 color = inputTexture.read(gid);

    // Convert each channel: Log → Linear → HLG
    float3 linear;
    linear.r = appleLogToLinear(color.r);
    linear.g = appleLogToLinear(color.g);
    linear.b = appleLogToLinear(color.b);

    float3 hlg;
    hlg.r = linearToHLG(linear.r);
    hlg.g = linearToHLG(linear.g);
    hlg.b = linearToHLG(linear.b);

    outputTexture.write(float4(hlg, color.a), gid);
}
