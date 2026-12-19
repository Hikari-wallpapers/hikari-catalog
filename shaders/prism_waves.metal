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
    float t = u.time * 0.55;
    float2 m = (u.mouse - 0.5) * 0.35;
    float r = sin((uv.x + m.x) * 8.0 + t + sin(uv.y * 5.0 - t * 0.7)) * 0.5 + 0.5;
    float g = sin((uv.x + m.x) * 8.0 + t + 2.094 + sin((uv.y + m.y) * 5.0 - t * 0.7)) * 0.5 + 0.5;
    float b = sin((uv.x + m.x) * 8.0 + t + 4.188 + sin(uv.y * 5.0 - t * 0.7)) * 0.5 + 0.5;
    float3 prism = float3(r, g, b);
    float ribbon = exp(-pow((uv.y - 0.5 - sin(uv.x * 4.0 + t) * 0.14) * 5.5, 2.0));
    float3 col = mix(u.primary.rgb, mix(u.secondary.rgb, prism, 0.55), ribbon * (0.75 + u.audioLevel * 0.35));
    col += u.accent.rgb * pow(ribbon, 3.0) * 0.35;
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
