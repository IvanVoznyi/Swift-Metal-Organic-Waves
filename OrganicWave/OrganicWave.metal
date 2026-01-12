#include <metal_stdlib>
using namespace metal;

float organicShape(
    float2 uv,
    float time,
    float radius,
    float largeFreqWobbles,
    float smallFreqWobbles,
    float freqPulse,
    float scaleWobbles,
    float speedSmallWobbles,
    float pulseSpeed,
    float speed,
    float softness
) {
    // --- SHAPE CONSTANTS ---
    const float NORMALIZE_VALUE  = 1.0; // Base for inversion/ranges
    
    // --- Polar Coordinate Conversion ---
    // angle: Determines the rotation around the center (0 to 2π).
    float angle = atan2(uv.y, uv.x);
    // dist:  The actual distance from the pixel to the center of the frame.
    float dist = length(uv);
    
    // --- Harmonic Distortion (The "Organic" Wobble) ---
    // We combine three different sine waves to break the perfect circle.
    
    // Wave 1: Main rotation. Creates 3 large "lobes" that spin forward.
    float largeWobbles  = sin(angle * largeFreqWobbles + time * speed);
    
    // Wave 2: Counter-rotation detail. Creates smaller ripples
    //         spinning in the opposite direction for complexity.
    float smallWobbles     = cos(angle * smallFreqWobbles - time * (speed * speedSmallWobbles));
    
    // Wave 3: Breathing wobble. A very slow pulse that
    //         makes the shape feel like it is "living" or inhaling.
    float breathWobble = sin(angle * freqPulse + time * pulseSpeed);
    
    // --- Amplitude Scaling ---
    // distortion: Combines the waves and scales them down (0.025).
    //             This ensures the wobble is a subtle ripple, not a jagged spike.
    float totalDistortion = (largeWobbles + smallWobbles + breathWobble) * scaleWobbles;
    
    // --- Signed Distance Calculation ---
    // Subtracts the target radius (plus the wobble) from the current distance.
    // Result (d) is negative inside the shape, 0 at the edge, and positive outside.
    float surfaceDistance = dist - (radius + totalDistortion);
    
    // --- Edge Rendering ---
    // smoothstep: Creates a soft transition from 1.0 (inside) to 0.0 (outside).
    // softness:   Controls the width of the blur; a higher value creates
    //             that watercolor/glow effect seen in your reference.
    return NORMALIZE_VALUE - smoothstep(-softness, 0.0, surfaceDistance);
}

float randomSeedFromColor(half4 color) {
    float dotProduct = dot(float3(color.rgb), float3(12.9898, 78.233, 45.5432));
    return fract(sin(dotProduct) * 43758.5453);
}

[[ stitchable ]]
half4 organicWaves(
    float2 position,
    half4 currentColor,
    float2 resolution,
    float time,
    half4 colorFront,
    half4 colorBack,
    float softness
) {
    float2 uv = position / resolution;
    uv = uv * 2.0 - 1.0;
    uv.x *= resolution.x / resolution.y;
    
    float timeSeed = randomSeedFromColor(colorFront);
    float uniqueTime = time + (timeSeed * 100.0);
    float shiftShapeLayerStart = 45.0;
    
    // --- Layer Front ---
    float frontShape = organicShape(
        uv,                 // Coordinates
        uniqueTime,         // Animation clock
        0.88,               // [radius] Base circle size
        4.0,                // [largeFreqWobbles] 4 big lobes
        7.0,                // [smallFreqWobbles] 7 micro ripples
        2.0,                // [freqPulse] 2-sided breathing pulse
        0.025,              // [scaleWobbles] Depth of the ripples
        0.7,                // [speedSmallWobbles] Ratio of ripple speed (70%)
        0.3,                // [pulseSpeed] Speed of breathing
        0.5,                // [speed] Rotation speed
        softness            // Edge blur
    );
    
    // --- Layer Back ---
    float backShape = organicShape(
        uv,                 // Coordinates
        uniqueTime + shiftShapeLayerStart,  // Animation clock
        0.88,               // [radius] Base circle size
        4.0,                // [largeFreqWobbles] 4 big lobes
        7.0,                // [smallFreqWobbles] 7 micro ripples
        2.0,                // [freqPulse] 2-sided breathing pulse
        0.025,              // [scaleWobbles] Depth of the ripples
        0.7,                // [speedSmallWobbles] Ratio of ripple speed (70%)
        0.3,                // [pulseSpeed] Speed of breathing
        0.5,                // [speed] Rotation speed
        softness            // Edge blur
 );
    
    half4 frontLayer = colorFront * half(frontShape);
    half4 backLayer = colorBack * half(backShape);

    half4 finalColor = frontLayer + backLayer;
    
    return finalColor;
}
