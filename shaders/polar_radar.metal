#include <metal_stdlib>
using namespace metal;
struct Uniforms { float time; float audioLevel; float2 resolution; float2 mouse; float2 padding; float4 primary; float4 secondary; float4 accent; };
struct VertexOut { float4 position [[position]]; float2 uv; };
vertex VertexOut fullscreenVertex(uint vid [[vertex_id]]) {
    const float2 pos[4] = { {-1,-1}, {1,-1}, {-1,1}, {1,1} };
    VertexOut o; o.position = float4(pos[vid], 0.0, 1.0); o.uv = pos[vid] * 0.5 + 0.5; return o;
}
fragment float4 customFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float aspect = u.resolution.x / max(1.0, u.resolution.y);
    float2 p = float2((in.uv.x - 0.5) * aspect, in.uv.y - 0.5);
    float d = length(p);
    float angle = atan2(p.y, p.x);
    float sweep = fract((angle + 3.14159) / 6.28318 - u.time * 0.22);
    float beam = pow(1.0 - sweep, 5.0) * smoothstep(0.65, 0.0, d);
    float rings = smoothstep(0.015, 0.0, abs(fract(d * 6.0) - 0.5)) * 0.25 * smoothstep(0.7, 0.0, d);
    float3 col = u.primary.rgb + u.secondary.rgb * (beam * 0.8 + rings) + u.accent.rgb * exp(-pow(d * 40.0, 2.0)) * (0.6 + u.audioLevel * 0.4);
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
