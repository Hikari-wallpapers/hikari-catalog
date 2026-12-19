#include <metal_stdlib>
using namespace metal;

struct Uniforms {
    float time;
    float audioLevel;
    float2 resolution;
    float2 mouse;
    float2 padding;
    float4 primary;
    float4 secondary;
    float4 accent;
};

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

vertex VertexOut fullscreenVertex(uint vid [[vertex_id]]) {
    const float2 pos[4] = { {-1, -1}, {1, -1}, {-1, 1}, {1, 1} };
    VertexOut out;
    out.position = float4(pos[vid], 0.0, 1.0);
    out.uv = pos[vid] * 0.5 + 0.5;
    return out;
}

fragment float4 customFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float2 uv = in.uv;
    float aspect = u.resolution.x / max(1.0, u.resolution.y);
    float2 p = float2((uv.x - 0.5) * aspect, uv.y - 0.5);
    float pulse = 0.22 + 0.04 * sin(u.time * 0.9) + u.audioLevel * 0.06;
    float sun = smoothstep(pulse + 0.015, pulse - 0.015, length(p - (u.mouse - 0.5) * 0.12));
    float sky = smoothstep(0.0, 1.0, uv.y);
    float3 col = mix(u.secondary.rgb, u.primary.rgb, sky);
    col = mix(col, u.accent.rgb, sun * 0.92);
    float horizonGlow = exp(-abs(uv.y - 0.45) * 10.0) * 0.35;
    col += u.accent.rgb * horizonGlow;
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
