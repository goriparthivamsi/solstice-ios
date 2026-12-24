#include <metal_stdlib>
using namespace metal;

/// SwiftUI stitchable colorEffect shader rendering a translucent 3D Liquid Glass sphere
/// with swirling luminous cyan/white caustic light ribbons, chromatic Fresnel rim dispersion,
/// organic breathing wobble, and a subtle clockwise etched progress arc.
[[ stitchable ]] half4 breathingOrb(
    float2 position,
    half4 color,
    float2 size,
    float time,
    float progress,
    float breath,
    half4 primaryColor,
    half4 secondaryColor,
    half4 accentColor
) {
    float2 uv = (position - 0.5 * size) / max(min(size.x, size.y) * 0.5, 1.0);
    float dist = length(uv);

    // Subtle organic radius breathing driven by inhale/exhale cadence.
    float angle = atan2(uv.y, uv.x);
    float wobble = 0.004 * sin(angle * 3.0 + time * 0.95)
                 + 0.003 * cos(angle * 5.0 - time * 0.72);
    float radius = 0.81 + 0.032 * breath + wobble;

    // Soft atmospheric cyan halo blooming outside the glass sphere.
    float halo = exp(-max(dist - radius, 0.0) * 5.8) * (0.46 + 0.14 * breath);

    // Analytic sphere normal for 3D glass refraction and sharp rim lighting.
    float normalizedR = clamp(dist / max(radius, 0.001), 0.0, 1.0);
    float z = sqrt(max(0.0, 1.0 - normalizedR * normalizedR));
    float3 normal = normalize(float3(uv / max(radius, 0.001), z));

    float3 lightDir = normalize(float3(-0.35, -0.58, 0.73));
    float diffuse = max(dot(normal, lightDir), 0.0);
    float fresnel = pow(1.0 - max(normal.z, 0.0), 2.3);
    float rimThin = pow(1.0 - max(normal.z, 0.0), 5.2);

    // Swirling internal caustic light ribbons (luminous cyan & silk-white).
    float2 warp = uv + float2(
        0.18 * sin(uv.y * 3.8 + time * 0.65),
        0.18 * cos(uv.x * 3.4 - time * 0.55)
    );
    float ribbonA = sin(warp.x * 4.6 + warp.y * 3.2 - time * 0.85);
    float ribbonB = cos(warp.x * 3.1 - warp.y * 4.8 + time * 0.62);
    float caustic = pow(clamp(0.5 + 0.5 * (ribbonA * ribbonB), 0.0, 1.0), 2.4);
    float silkCrest = smoothstep(0.52, 0.96, 0.5 + 0.5 * sin(warp.x * 5.5 - warp.y * 4.2 + time * 0.9));

    // Translucent dark ocean-glass interior so white countdown numerals stay crisp.
    float3 baseGlass = mix(float3(secondaryColor.rgb), float3(primaryColor.rgb), 0.34 + 0.32 * diffuse);
    float3 causticColor = mix(float3(primaryColor.rgb), float3(accentColor.rgb), caustic);
    float3 sphereRGB = baseGlass * 0.58
                     + causticColor * (caustic * 0.52 + silkCrest * 0.22)
                     + float3(accentColor.rgb) * (fresnel * 0.78)
                     + float3(0.94, 0.99, 1.0) * (rimThin * 0.95);

    // Top-left glass specular sheen.
    float3 halfVec = normalize(lightDir + float3(0.0, 0.0, 1.0));
    float spec = pow(max(dot(normal, halfVec), 0.0), 54.0) * 0.85;
    // Lower-right soft secondary bounce highlight.
    float3 bounceDir = normalize(float3(0.45, 0.55, 0.70));
    float bounce = pow(max(dot(normal, bounceDir), 0.0), 18.0) * 0.28;
    sphereRGB += float3(0.92, 0.98, 1.0) * spec + float3(accentColor.rgb) * bounce;

    // Smooth sphere anti-aliased silhouette.
    float insideMask = smoothstep(radius + 0.014, radius - 0.012, dist);

    // Subtle etched progress ring hugging the glass perimeter (clockwise from 12 o'clock).
    float clockAngle = atan2(uv.x, -uv.y);
    float normAngle = (clockAngle < 0.0 ? clockAngle + 6.2831853 : clockAngle) / 6.2831853;
    float arcBand = smoothstep(0.018, 0.005, abs(dist - (radius + 0.022)));
    float arcMask = step(normAngle, clamp(progress, 0.0, 1.0)) * arcBand;

    float3 finalRGB = float3(primaryColor.rgb) * halo * (1.0 - insideMask);
    finalRGB += sphereRGB * insideMask;
    finalRGB = mix(finalRGB, float3(0.85, 0.97, 1.0), arcMask * 0.75);

    // Translucent glass alpha: clear center, luminous rim, soft outer halo.
    float glassAlpha = mix(0.62, 0.94, fresnel) + caustic * 0.14;
    float finalAlpha = clamp(insideMask * glassAlpha + halo * (1.0 - insideMask) + arcMask * 0.85, 0.0, 1.0);
    return half4(half3(finalRGB) * half(finalAlpha), half(finalAlpha));
}
