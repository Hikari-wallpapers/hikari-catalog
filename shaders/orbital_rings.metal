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
    float aspect = u.resolution.x / max(1.0, u.resolution.y);
    float2 p = float2((in.uv.x - 0.5) * aspect, in.uv.y - 0.5);
    float2 center = float2((u.mouse.x - 0.5) * aspect * 0.25, (u.mouse.y - 0.5) * 0.25);
    float d = length(p - center);
    float3 col = u.primary.rgb * (1.0 - d * 0.4);
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        float radius = 0.12 + fi * 0.095 + sin(u.time * 0.6 + fi * 0.9) * 0.018 + u.audioLevel * 0.025;
        float ring = exp(-pow((d - radius) * 58.0, 2.0));
        float angle = atan2(p.y - center.y, p.x - center.x);
        float arc = 0.55 + 0.45 * sin(angle * (2.0 + fmod(fi, 3.0)) + u.time * (0.5 + fi * 0.15) * (i % 2 == 0 ? 1.0 : -1.0));
        col += mix(u.secondary.rgb, u.accent.rgb, fi / 5.0) * ring * arc * 0.72;
    }
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
