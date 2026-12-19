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

float hash21(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

fragment float4 customFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float aspect = u.resolution.x / max(1.0, u.resolution.y);
    float2 p = float2(in.uv.x * aspect, in.uv.y);
    float3 col = mix(u.secondary.rgb * 0.45, u.primary.rgb, in.uv.y * 0.9);
    for (int i = 0; i < 32; i++) {
        float fi = float(i);
        float rx = hash21(float2(fi, 2.7));
        float ry = hash21(float2(fi, 8.3));
        float speed = 0.08 + rx * 0.14;
        float x = fmod(rx * aspect + sin(u.time * 0.5 + fi) * 0.08 + (u.mouse.x - 0.5) * 0.06, aspect);
        float y = fract(ry + u.time * speed);
        float d = length(p - float2(x, y));
        float fade = smoothstep(0.0, 0.15, y) * smoothstep(1.0, 0.25, y);
        float glow = exp(-d * d * (360.0 + ry * 240.0)) * fade;
        col += mix(u.secondary.rgb, u.accent.rgb, rx) * glow * (0.75 + u.audioLevel * 0.35);
    }
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
