#include <metal_stdlib>
using namespace metal;
struct Uniforms { float time; float audioLevel; float2 resolution; float2 mouse; float2 padding; float4 primary; float4 secondary; float4 accent; };
struct VertexOut { float4 position [[position]]; float2 uv; };
vertex VertexOut fullscreenVertex(uint vid [[vertex_id]]) {
    const float2 pos[4] = { {-1,-1}, {1,-1}, {-1,1}, {1,1} };
    VertexOut o; o.position = float4(pos[vid], 0.0, 1.0); o.uv = pos[vid] * 0.5 + 0.5; return o;
}
float h21(float2 p) { p = fract(p * float2(127.1, 311.7)); p += dot(p, p + 34.23); return fract(p.x * p.y); }
fragment float4 customFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float2 uv = in.uv;
    float sky = exp(-pow((uv.y - 0.72 - sin(uv.x * 4.5 + u.time * 0.5) * 0.08) * 6.5, 2.0));
    float3 col = mix(u.primary.rgb * 0.7, u.primary.rgb * 1.15, uv.y) + u.secondary.rgb * sky * (0.75 + u.audioLevel * 0.3);
    float ridge = 0.22 + 0.09 * sin(uv.x * 9.0) + 0.05 * cos(uv.x * 23.0) + 0.04 * sin(uv.x * 47.0);
    if (uv.y < ridge) { col = u.primary.rgb * 0.25; }
    else {
        float star = smoothstep(0.996, 1.0, h21(floor(uv * u.resolution * 0.45))) * smoothstep(0.35, 0.95, uv.y);
        col += u.accent.rgb * star * 0.75;
    }
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
