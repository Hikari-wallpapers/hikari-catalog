#include <metal_stdlib>
using namespace metal;
struct Uniforms { float time; float audioLevel; float2 resolution; float2 mouse; float2 padding; float4 primary; float4 secondary; float4 accent; };
struct VertexOut { float4 position [[position]]; float2 uv; };
vertex VertexOut fullscreenVertex(uint vid [[vertex_id]]) {
    const float2 pos[4] = { {-1,-1}, {1,-1}, {-1,1}, {1,1} };
    VertexOut o; o.position = float4(pos[vid], 0.0, 1.0); o.uv = pos[vid] * 0.5 + 0.5; return o;
}
float h21(float2 p) { p = fract(p * float2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n2(float2 p) { float2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(h21(i), h21(i+float2(1,0)), f.x), mix(h21(i+float2(0,1)), h21(i+float2(1,1)), f.x), f.y); }
fragment float4 customFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float2 uv = in.uv + (u.mouse - 0.5) * 0.08;
    float t = u.time * 0.35;
    float v = n2(uv * 5.0 + float2(t, -t * 0.6)) * 0.6 + n2(uv * 11.0 - t * 0.9) * 0.4;
    float crest = smoothstep(0.45, 0.85, sin(v * 14.0 + u.time * 0.6) * 0.5 + 0.5);
    float3 gold = mix(float3(0.18, 0.10, 0.03), float3(0.95, 0.72, 0.25), crest);
    float3 col = mix(u.primary.rgb * 0.4, gold, 0.78 + u.audioLevel * 0.2);
    col += u.accent.rgb * pow(crest, 4.0) * 0.28;
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
