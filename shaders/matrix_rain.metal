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
    p = fract(p * float2(127.1, 311.7));
    p += dot(p, p + 34.23);
    return fract(p.x * p.y);
}

fragment float4 customFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float2 uv = in.uv;
    float cols = floor(uv.x * 58.0);
    float colSeed = hash21(float2(cols, 1.7));
    float speed = 0.25 + colSeed * 0.55;
    float y = fract(uv.y + u.time * speed + colSeed * 10.0);
    float head = smoothstep(0.06, 0.0, abs(y - 0.1));
    float tail = smoothstep(0.85, 0.1, y) * step(0.1, y);
    float flicker = 0.7 + 0.3 * sin(u.time * 9.0 + uv.y * 40.0 + cols);
    float lane = smoothstep(0.18, 0.45, fract(uv.x * 58.0)) * smoothstep(0.82, 0.55, fract(uv.x * 58.0));
    float3 col = u.primary.rgb;
    col += u.secondary.rgb * tail * lane * 0.65 * flicker * (0.8 + u.audioLevel * 0.4);
    col += u.accent.rgb * head * lane * 0.95;
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
