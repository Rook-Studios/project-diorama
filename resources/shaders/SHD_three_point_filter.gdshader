shader_type spatial;
render_mode vertex_lighting, specular_disabled;

// Based on DKO's 3-point GLSL shader
// https://www.shadertoy.com/view/Ws2fWV

uniform sampler2D albedo : source_color, filter_nearest, repeat_enable;
uniform bool flip = true; // true = N64 diagonal

vec4 texel_fetch(sampler2D tex, ivec2 idx) {
    vec2 size = vec2(textureSize(tex, 0));
    return texture(tex, (vec2(idx) + 0.5) / size);
}

vec4 texture_3point(sampler2D tex, vec2 uv) {
    vec2 denorm_uv = uv * vec2(textureSize(tex, 0)) - 0.5;
    ivec2 idx_low = ivec2(floor(denorm_uv));
    vec2 ratio = denorm_uv - vec2(idx_low);

    ivec2 corner0;
    ivec2 corner1;
    ivec2 corner2;
    if (flip) {
        corner0 = (ratio.x + ratio.y > 1.0) ? ivec2(1, 1) : ivec2(0, 0);
        corner1 = ivec2(0, 1);
        corner2 = ivec2(1, 0);
    } else {
        corner0 = (ratio.x - ratio.y > 0.0) ? ivec2(1, 0) : ivec2(0, 1);
        corner1 = ivec2(0, 0);
        corner2 = ivec2(1, 1);
    }

    vec4 t0 = texel_fetch(tex, idx_low + corner0);
    vec4 t1 = texel_fetch(tex, idx_low + corner1);
    vec4 t2 = texel_fetch(tex, idx_low + corner2);

    // Barycentric weights
    vec2 v0 = vec2(corner1 - corner0);
    vec2 v1 = vec2(corner2 - corner0);
    vec2 v2 = ratio - vec2(corner0);
    float den = v0.x * v1.y - v1.x * v0.y;
    float l1 = abs((v2.x * v1.y - v1.x * v2.y) / den);
    float l2 = abs((v0.x * v2.y - v2.x * v0.y) / den);

    return (1.0 - l1 - l2) * t0 + l1 * t1 + l2 * t2;
}

void fragment() {
    vec4 c = texture_3point(albedo, UV);
    ALBEDO = c.rgb * COLOR.rgb;
}