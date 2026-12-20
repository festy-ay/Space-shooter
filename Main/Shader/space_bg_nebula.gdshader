shader_type canvas_item;
// Nebula layer of the space background (Godot 4).
// space_bg.gd draws this into a small SubViewport and stretches it behind everything else: the nebula is soft,
// so a quarter-size picture looks the same, and it is the most expensive part of the whole background.
//   toon = 0.0  soft and painterly, toon = 1.0  flat colours with crisp edges

uniform vec2  rect_size = vec2(342.0, 192.0);   // size of this (small) viewport in pixels, set by the script
uniform float unit = 192.0;                      // pixels per shader unit in this viewport, set by the script
uniform int   seed = 12345;
uniform vec2  scroll = vec2(0.0);
uniform float toon : hint_range(0.0, 1.0) = 0.4;
uniform float nebula_amount : hint_range(0.0, 2.0) = 1.0;

// ------------------------------------------------------------------ random numbers
uint pcg(uint v) {
    uint s = v * 747796405u + 2891336653u;
    uint w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
    return (w >> 22u) ^ w;
}
float u01(uint h) { return float(h >> 8u) * (1.0 / 16777216.0); }
float rnd(ivec2 c, uint salt)  { return u01(pcg(uint(c.x) + pcg(uint(c.y) + pcg(salt + uint(seed))))); }
float rnd3(ivec3 c, uint salt) { return u01(pcg(uint(c.x) + pcg(uint(c.y) + pcg(uint(c.z) + pcg(salt + uint(seed)))))); }
float rnd1(uint salt)          { return u01(pcg(pcg(salt) ^ uint(seed))); }

// ------------------------------------------------------------------ noise
// The four corners of a cell share most of their hashing: one hash for the salt, one per row, one per corner.
float vnoise(vec2 p, uint salt) {
    uint hs = pcg(salt + uint(seed));
    ivec2 i = ivec2(floor(p));
    vec2 fr = fract(p);
    vec2 u = fr * fr * (3.0 - 2.0 * fr);
    uint x0 = uint(i.x);
    uint x1 = x0 + 1u;
    uint y0 = pcg(uint(i.y) + hs);
    uint y1 = pcg(uint(i.y) + 1u + hs);
    float a = u01(pcg(x0 + y0));
    float b = u01(pcg(x1 + y0));
    float c = u01(pcg(x0 + y1));
    float d = u01(pcg(x1 + y1));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p, uint salt, int octaves) {
    float s = 0.0, a = 0.5;
    for (int i = 0; i < octaves; i++) {
        s += a * vnoise(p, salt + uint(i));
        p = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6)) * p + 7.3;
        a *= 0.5;
    }
    return s;
}

// ------------------------------------------------------------------ helpers
// Step from 0 to 1 at `e`. Its edge gets softer when `toon` is low.
float band(float x, float e, float w) {
    w *= mix(6.0, 1.0, toon);   // edge softness depends on `toon`
    return smoothstep(e - w, e + w, x);
}
// Same step, but always crisp (used for ring edges)
float crisp(float x, float e, float w) { return smoothstep(e - w, e + w, x); }

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

vec3 star_color(float t) {
    return t < 0.5  ? vec3(1.00, 1.00, 1.00) :
           t < 0.7  ? vec3(1.00, 0.92, 0.45) :
           t < 0.85 ? vec3(0.55, 0.90, 1.00) :
                      vec3(1.00, 0.60, 0.85);
}

// ------------------------------------------------------------------ nebula
// These only depend on the seed, so the vertex stage computes them (4 corners) instead of every pixel.
varying flat vec3 v_base;
varying flat vec3 v_c1;
varying flat vec3 v_c2;
varying flat vec3 v_c3;
varying flat vec3 v_c4;
varying flat vec4 v_neb;      // xy = offset of the nebula coordinates, z = scale, w = amount

void vertex() {
    int pal = int(rnd1(1u) * 4.0);
    float hA, hB;
    if (pal == 0)      { hA = 0.62; hB = 0.50; }     // blue / cyan
    else if (pal == 1) { hA = 0.76; hB = 0.90; }     // purple / pink
    else if (pal == 2) { hA = 0.47; hB = 0.34; }     // teal / green
    else               { hA = 0.03; hB = 0.11; }     // red / orange
    hA += (rnd1(2u) - 0.5) * 0.05;
    hB += (rnd1(7u) - 0.5) * 0.05;

    v_base = hsv2rgb(vec3(hA, 0.85, 0.08));
    v_c1 = hsv2rgb(vec3(hA, 0.80, 0.20));
    v_c2 = hsv2rgb(vec3(mix(hA, hB, 0.5), 0.72, 0.33));
    v_c3 = hsv2rgb(vec3(hB, 0.62, 0.48));
    v_c4 = hsv2rgb(vec3(hB, 0.35, 0.75));
    v_neb = vec4(vec2(rnd1(5u), rnd1(6u)) * 100.0, mix(1.0, 2.2, rnd1(4u)), mix(0.35, 1.3, rnd1(3u)) * nebula_amount);
}

vec3 nebula(vec2 P) {
    float amount = v_neb.w;
    vec2 p = P * v_neb.z + v_neb.xy;

    // The cloud mask comes first. Where it is (almost) zero there is no nebula, so the costly layers are skipped.
    // (Below 0.02 even the first colour band is still at zero, so the result would be the plain background.)
    float mask = smoothstep(0.3, 0.7, fbm(p * 0.4 + 20.0, 430u, 3));
    if (mask * amount <= 0.02) return v_base;

    vec2 q = vec2(fbm(p, 400u, 3), fbm(p + 5.2, 410u, 3));
    float f = fbm(p + 3.0 * q, 420u, 4);
    float d = smoothstep(0.3, 0.85, f) * mask * amount;
    if (d <= 0.02) return v_base;

    // wispy fine texture inside the clouds, stronger when `toon` is low (nothing at all when toon = 1)
    if (toon < 1.0) {
        float wisp = fbm(p * 3.0 + 60.0, 450u, 3);
        d += (1.0 - toon) * 0.25 * (wisp - 0.5) * smoothstep(0.02, 0.2, d);
    }

    float w = 0.012;
    vec3 col = v_base;
    col = mix(col, v_c1, band(d, 0.10, w));
    col = mix(col, v_c2, band(d, 0.35, w));
    col = mix(col, v_c3, band(d, 0.62, w));
    col = mix(col, v_c4, band(d, 0.90, w));
    return col;
}

void fragment() {
    vec2 frag = vec2(UV.x, 1.0 - UV.y) * rect_size;      // origin bottom-left, like the OpenGL version
    vec2 p = (frag - 0.5 * rect_size) / unit;
    COLOR = vec4(nebula(p + scroll * 0.10), 1.0);
}
