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
    float2 p = float2((in.uv.x - 0.5) * aspect, in.uv.y - 0.5) - (u.mouse - 0.5) * 0.12;
    float d = length(p);
    float angle = atan2(p.y, p.x);
    float horizon = smoothstep(0.14, 0.19, d);
    float swirl = 0.5 + 0.5 * sin(angle * 3.0 + d * 18.0 - u.time * 1.4);
    float disk = exp(-pow((d - 0.25) * 9.0, 2.0)) * (0.65 + 0.35 * swirl);
    float ring = exp(-pow((d - 0.17) * 48.0, 2.0));
    float3 col = u.primary.rgb * 0.35 * horizon;
    col += mix(u.secondary.rgb, u.accent.rgb, swirl) * disk * (1.1 + u.audioLevel * 0.45);
    col += u.accent.rgb * ring * 1.1;
    col *= horizon;
    return float4(clamp(col, 0.0, 1.0), 1.0);
}
