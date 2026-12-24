shader_type sky;

uniform sampler2D cube_cross : source_color, filter_nearest;
uniform float rotation_speed = 1.0; // degrees per second

vec3 fetch(ivec2 cell, ivec2 texel, int size) {
    // Clamping stops the blank areas bleeding into the edges
    ivec2 t = clamp(texel, ivec2(0), ivec2(size - 1));
    return texelFetch(cube_cross, cell * size + t, 0).rgb;
}

void sky() {
	float angle = radians(rotation_speed) * TIME;
	float s = sin(angle);
	float c_a = cos(angle);
	vec3 d = vec3(
	    c_a * EYEDIR.x - s * EYEDIR.z,
	    EYEDIR.y,
	    s * EYEDIR.x + c_a * EYEDIR.z
	);
    vec3 m = abs(d);
    ivec2 cell;
    vec2 st;

    if (m.y >= m.x && m.y >= m.z) {          // up / down
        cell = ivec2(1, d.y > 0.0 ? 0 : 2);
        st = vec2(d.x, d.y > 0.0 ? -d.z : d.z) / m.y;
    } else if (m.x >= m.z) {                 // right / left
        cell = ivec2(d.x > 0.0 ? 2 : 0, 1);
        st = vec2(d.x > 0.0 ? d.z : -d.z, -d.y) / m.x;
    } else {                                 // front / back
        cell = ivec2(d.z < 0.0 ? 1 : 3, 1);
        st = vec2(d.z < 0.0 ? d.x : -d.x, -d.y) / m.z;
    }

    int size = textureSize(cube_cross, 0).x / 4;
    vec2 p = (st * 0.5 + 0.5) * float(size) - 0.5;
    ivec2 i = ivec2(floor(p));
    vec2 f = fract(p);
    bool upper = f.x + f.y >= 1.0;

    vec3 a = fetch(cell, i + (upper ? ivec2(1, 1) : ivec2(0, 0)), size);
    vec3 b = fetch(cell, i + (upper ? ivec2(0, 1) : ivec2(1, 0)), size);
    vec3 c = fetch(cell, i + (upper ? ivec2(1, 0) : ivec2(0, 1)), size);
    vec2 w = upper ? 1.0 - f : f;

    COLOR = a + w.x * (b - a) + w.y * (c - a);
}