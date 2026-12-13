shader_type canvas_item;
render_mode unshaded;

uniform vec2  rect_size = vec2(1368.0, 768.0);
uniform float unit = 768.0;
uniform float game_time = 0.0;
uniform int   seed = 12345;
uniform vec2  scroll = vec2(0.0);

uniform float toon : hint_range(0.0, 1.0) = 0.4;
uniform float nebula_amount : hint_range(0.0, 2.0) = 1.0;
uniform float star_density : hint_range(0.0, 3.0) = 1.0;
uniform float bigstar_chance : hint_range(0.0, 1.0) = 0.45;
uniform float planet_chance : hint_range(0.0, 1.0) = 0.55;

const vec3 OUTLINE = vec3(0.06, 0.03, 0.13);

// ------------------------------------------------------------------ fast mobile hash (replaces heavy uint PCG)
float hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float rnd(vec2 c, float salt) {
    vec3 p3 = fract(vec3(c.xyx) * 0.1031 + (salt + float(seed % 1000)) * 0.0173);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float rnd3(vec3 c, float salt) {
    vec3 p3 = fract(c * 0.1031 + (salt + float(seed % 1000)) * 0.0173);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

float rnd1(float salt) {
    return hash11(salt * 13.37 + float(seed % 1000));
}

// ------------------------------------------------------------------ noise
float vnoise(vec2 p, float salt) {
    vec2 i = floor(p);
    vec2 fr = fract(p);
    vec2 u = fr * fr * (3.0 - 2.0 * fr);
    float a = rnd(i, salt);
    float b = rnd(i + vec2(1.0, 0.0), salt);
    float c = rnd(i + vec2(0.0, 1.0), salt);
    float d = rnd(i + vec2(1.0, 1.0), salt);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p, float salt, int octaves) {
    float s = 0.0, a = 0.5;
    mat2 rot = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6));
    for (int i = 0; i < octaves; i++) {
        s += a * vnoise(p, salt + float(i));
        p = rot * p + 7.3;
        a *= 0.5;
    }
    return s;
}

float vnoise3(vec3 p, float salt) {
    vec3 i = floor(p);
    vec3 fr = fract(p);
    vec3 u = fr * fr * (3.0 - 2.0 * fr);
    float a = rnd3(i, salt);
    float b = rnd3(i + vec3(1.0, 0.0, 0.0), salt);
    float c = rnd3(i + vec3(0.0, 1.0, 0.0), salt);
    float d = rnd3(i + vec3(1.0, 1.0, 0.0), salt);
    float e = rnd3(i + vec3(0.0, 0.0, 1.0), salt);
    float f = rnd3(i + vec3(1.0, 0.0, 1.0), salt);
    float g = rnd3(i + vec3(0.0, 1.0, 1.0), salt);
    float h = rnd3(i + vec3(1.0, 1.0, 1.0), salt);
    return mix(mix(mix(a, b, u.x), mix(c, d, u.x), u.y),
               mix(mix(e, f, u.x), mix(g, h, u.x), u.y), u.z);
}

// Reduced to 2 octaves max for mobile speed
float fbm3s(vec3 p, float salt) {
    float fine = 1.0 - toon;
    float s = 0.65 * vnoise3(p, salt) + 0.35 * fine * vnoise3(p * 2.05 + 5.1, salt + 1.0);
    return s / (0.65 + 0.35 * fine);
}

// ------------------------------------------------------------------ helpers
float band(float x, float e, float w) {
    w *= mix(6.0, 1.0, toon);
    return smoothstep(e - w, e + w, x);
}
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

// ------------------------------------------------------------------ nebula (reduced from 16 octaves to 6)
vec3 nebula(vec2 P) {
    if (nebula_amount <= 0.01) return vec3(0.03, 0.02, 0.07);

    int pal = int(rnd1(1.0) * 4.0);
    float hA, hB;
    if (pal == 0)      { hA = 0.62; hB = 0.50; }
    else if (pal == 1) { hA = 0.76; hB = 0.90; }
    else if (pal == 2) { hA = 0.47; hB = 0.34; }
    else               { hA = 0.03; hB = 0.11; }
    hA += (rnd1(2.0) - 0.5) * 0.05;
    hB += (rnd1(7.0) - 0.5) * 0.05;

    vec3 base = hsv2rgb(vec3(hA, 0.85, 0.08));
    vec3 c1 = hsv2rgb(vec3(hA, 0.80, 0.20));
    vec3 c2 = hsv2rgb(vec3(mix(hA, hB, 0.5), 0.72, 0.33));
    vec3 c3 = hsv2rgb(vec3(hB, 0.62, 0.48));
    vec3 c4 = hsv2rgb(vec3(hB, 0.35, 0.75));

    float amount = mix(0.35, 1.3, rnd1(3.0)) * nebula_amount;
    vec2 p = P * mix(1.0, 2.2, rnd1(4.0)) + vec2(rnd1(5.0), rnd1(6.0)) * 100.0;

    // 2-octave domain warp + 2-octave main cloud + 2-octave mask
    vec2 q = vec2(fbm(p, 40.0, 2), fbm(p + 5.2, 41.0, 2));
    float f = fbm(p + 2.6 * q, 42.0, 2);
    float mask = smoothstep(0.3, 0.7, fbm(p * 0.4 + 20.0, 43.0, 2));
    float d = smoothstep(0.3, 0.85, f) * mask * amount;

    float w = 0.012;
    vec3 col = base;
    col = mix(col, c1, band(d, 0.10, w));
    col = mix(col, c2, band(d, 0.35, w));
    col = mix(col, c3, band(d, 0.62, w));
    col = mix(col, c4, band(d, 0.90, w));
    return col;
}

// ------------------------------------------------------------------ small stars
void star_layer(vec2 P, float cell, float chance, float size_px, float salt, inout vec3 col) {
    vec2 g = P / cell;
    vec2 id = floor(g);
    vec2 fr = fract(g);
    if (rnd(id, salt) > chance) return;

    vec2 pos = vec2(0.3) + 0.4 * vec2(rnd(id, salt + 1.0), rnd(id, salt + 2.0));
    vec2 dv = (fr - pos) * cell;
    float px = 1.0 / unit;
    float r = size_px * px * (0.55 + 0.45 * rnd(id, salt + 4.0));

    // Early out if pixel is far from star center
    if (abs(dv.x) > r * 2.5 || abs(dv.y) > r * 2.5) return;

    float shape;
    if (rnd(id, salt + 3.0) < mix(0.15, 0.40, toon)) {
        r *= 1.5 * (0.8 + 0.2 * sin(game_time * (1.0 + 3.0 * rnd(id, salt + 5.0)) + 6.2831 * rnd(id, salt + 6.0)));
        // Fast sqrt approximation instead of expensive pow(..., 0.6)
        vec2 ad = sqrt(abs(dv) / r);
        float k = ad.x + ad.y;
        float sw = 0.1 + 0.7 * (1.0 - toon);
        shape = 1.0 - smoothstep(1.0 - sw, 1.1, k);
    } else {
        float d2 = dot(dv, dv);
        float r2 = r * r;
        float hard = 1.0 - smoothstep(r2 * 0.7, r2 * 1.3, d2);
        float glow = exp(-d2 / (r2 * 1.6));
        shape = mix(glow, hard, toon);
    }
    vec3 sc = mix(star_color(rnd(id, salt + 7.0)), vec3(1.0), 0.25 * (1.0 - toon));
    col = mix(col, sc, shape);
}

// ------------------------------------------------------------------ big stars
void big_stars(vec2 P, inout vec3 col) {
    const float CELL = 0.9;
    vec2 id0 = floor(P / CELL);
    float px = 1.0 / unit;

    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 id = id0 + vec2(float(i), float(j));
            if (rnd(id, 10.0) > bigstar_chance) continue;

            vec2 center = (id + 0.1 + 0.8 * vec2(rnd(id, 11.0), rnd(id, 12.0))) * CELL;
            vec2 dv = P - center;
            float d2 = dot(dv, dv);
            float pulse = 1.0 + 0.05 * sin(game_time * (0.6 + rnd(id, 17.0)) + 6.2831 * rnd(id, 18.0));
            float size = mix(0.022, 0.055, rnd(id, 13.0) * rnd(id, 13.0)) * pulse;
            float max_r = size * 6.5;
            if (d2 > max_r * max_r) continue;

            float d = sqrt(d2);
            float pick = rnd(id, 14.0);
            vec3 tint = pick < 0.40 ? vec3(0.20, 0.65, 1.00) :
                        pick < 0.70 ? vec3(1.00, 0.60, 0.10) :
                        pick < 0.88 ? vec3(1.00, 0.35, 0.65) :
                                      vec3(0.45, 1.00, 0.55);
            vec3 lit = mix(tint, vec3(1.0), 0.6);

            int N = 8 + int(rnd(id, 15.0) * 7.0);
            float turn = fract(atan(dv.y, dv.x) * 0.1591549 + rnd(id, 16.0));
            float sec = turn * float(N);
            float idx = min(floor(sec), float(N - 1));
            float off = fract(sec) - 0.5;
            float len = size * mix(1.7, 4.4, rnd(id + vec2(idx, 31.0), 19.0));
            float ray = 0.0;
            if (d < len) {
                float w = 0.38 * (1.0 - d / len);
                float rw = 0.10 + 0.25 * (1.0 - toon);
                ray = 1.0 - smoothstep(w - rw, w, abs(off));
            }
            col = mix(col, lit, ray * mix(0.55, 0.85, toon));

            float halo_soft = exp(-d / (size * 1.4)) * 0.55;
            float halo_flat = (1.0 - smoothstep(size * 1.55, size * 1.7, d)) * 0.35;
            col = mix(col, tint, mix(halo_soft, halo_flat, toon));

            float edge = px * 1.2 + size * 0.22 * (1.0 - toon);
            col = mix(col, lit, 1.0 - smoothstep(size - edge, size + edge, d));
            col = mix(col, mix(tint, lit, 0.45 * (1.0 - toon)), 1.0 - smoothstep(size * 0.78 - edge, size * 0.78 + edge, d));
            col = mix(col, vec3(1.0), 1.0 - smoothstep(size * 0.45 - edge, size * 0.45 + edge, d));
        }
    }
}

// ------------------------------------------------------------------ planets
vec3 planet_surface(vec3 q, int type, vec2 id, out float emis, out float gloss) {
    emis = 0.0; gloss = 0.0;
    float off = 20.0 * rnd(id, 25.0);
    float v1 = rnd(id, 25.1), v2 = rnd(id, 25.2), v3 = rnd(id, 25.3);
    vec3 col;

    if (type == 0) {
        vec3 base = hsv2rgb(vec3(0.03 + 0.12 * v1, 0.55 + 0.25 * v2, 0.90));
        col = base;
        col = mix(col, base * vec3(0.78, 0.62, 0.62), band(fbm3s(q * 2.5 + off, 30.0), 0.55, 0.015));
        col = mix(col, base * 0.55, band(fbm3s(q * 7.0 + off, 31.0), 0.68, 0.015));
    } else if (type == 1) {
        float h = fbm3s(q * 2.4 + off, 33.0);
        float sea = 0.42 + 0.14 * v1;
        float lh = v3 < 0.6 ? 0.30 : (v3 < 0.8 ? 0.78 : 0.08);
        vec3 deep = hsv2rgb(vec3(0.58 + 0.06 * v2, 0.85, 0.85));
        vec3 shallow = hsv2rgb(vec3(0.52 + 0.05 * v2, 0.65, 0.98));
        vec3 sand = vec3(0.98, 0.85, 0.50);
        vec3 land1 = hsv2rgb(vec3(lh, 0.65, 0.85));
        vec3 land2 = hsv2rgb(vec3(lh, 0.70, 0.60));
        col = deep;
        col = mix(col, shallow, band(h, sea - 0.07, 0.012));
        col = mix(col, sand, band(h, sea, 0.012));
        col = mix(col, land1, band(h, sea + 0.04, 0.012));
		col = mix(col, land2, band(h, sea + 0.17, 0.012));
gloss = 1.0 - band(h, sea, 0.012);
float pol = band(abs(q.y) + (fbm3s(q * 5.0, 34.0) - 0.5) * 0.25, 0.82, 0.015);
col = mix(col, vec3(0.95, 0.98, 1.0), pol);
float cloud = band(fbm3s(q * 3.0 + vec3(game_time * 0.015, 0.0, 0.0), 35.0), 0.64, 0.015);
col = mix(col, vec3(1.0), cloud);
gloss *= (1.0 - pol) * (1.0 - cloud);
} else if (type == 2) {
float hueG = v3 > 0.65 ? 0.55 + 0.1 * v1 : 0.04 + 0.1 * v1;
float warp = fbm3s(q * vec3(1.5, 3.0, 1.5) + 3.0, 36.0);
float lat = q.y + (warp - 0.5) * 0.3;
float s = sin(lat * (7.0 + 8.0 * v2) + 5.0 * warp);
vec3 a = hsv2rgb(vec3(hueG, 0.45 + 0.2 * v2, 1.0));
vec3 b = hsv2rgb(vec3(hueG + 0.04, 0.75, 0.90));
vec3 c = hsv2rgb(vec3(hueG + 0.08, 0.35, 1.0));
col = mix(a, b, band(s, 0.0, 0.06));
col = mix(col, c, band(s, 0.82, 0.05));
vec3 spot_dir = normalize(vec3(0.6, -0.3 + 0.5 * v1, 0.75));
col = mix(col, hsv2rgb(vec3(hueG + 0.02, 0.8, 0.75)), band(dot(q, spot_dir), 0.94, 0.01));
col = mix(col, a, band(dot(q, spot_dir), 0.975, 0.008));
gloss = 0.4;
} else if (type == 3) {
float h = fbm3s(q * 3.0 + off, 38.0);
vec3 rock = vec3(0.32, 0.16, 0.10);
vec3 rock_l = vec3(0.50, 0.27, 0.16);
col = mix(rock, rock_l, band(h, 0.55, 0.02));
float cr = fbm3s(q * 4.0 + off, 39.0);
float crack = 1.0 - band(abs(cr - 0.5), 0.045, 0.012);
float core = 1.0 - band(abs(cr - 0.5), 0.018, 0.008);
float pool = band(h, 0.74, 0.015);
col = mix(col, vec3(1.0, 0.45, 0.05), max(crack, pool));
col = mix(col, vec3(1.0, 0.88, 0.30), core);
emis = max(crack, pool);
} else {
float h = fbm3s(q * 3.0 + off, 39.5);
col = mix(vec3(0.45, 0.75, 1.0), vec3(0.80, 0.95, 1.0), band(h, 0.5, 0.015));
col = mix(col, vec3(0.25, 0.50, 0.90), band(fbm3s(q * 6.0 + off, 39.7), 0.68, 0.015));
float cr = fbm3s(q * 5.0 + off * 0.5, 39.9);
col = mix(col, vec3(1.0), 1.0 - band(abs(cr - 0.5), 0.02, 0.008));
gloss = 0.8;
}
return col;
}
vec3 atmosphere(int type, vec2 id) {
if (type == 1) return vec3(0.45, 0.75, 1.00);
if (type == 2) return hsv2rgb(vec3(0.05 + 0.15 * rnd(id, 25.1), 0.4, 1.0));
return vec3(0.65, 0.85, 1.00);
}
void planets(vec2 P, inout vec3 col) {
const float CELL = 1.9;
vec2 id = floor(P / CELL);
if (rnd(id, 20.0) > planet_chance) return;
int type = int(rnd(id, 20.4) * 5.0);
float r = mix(0.07, 0.25, pow(rnd(id, 20.1), 1.3)) * (type == 2 ? 1.3 : 1.0);
bool has_ring = rnd(id, 20.5) < (type == 2 ? 0.55 : 0.18);
bool has_atmo = (type == 1 || type == 2 || type == 4);
float margin = r * (has_ring ? 2.05 : 1.45) / CELL;
vec2 center = (id + margin + (1.0 - 2.0 * margin) * vec2(rnd(id, 20.2), rnd(id, 20.3))) * CELL;
vec2 x = (P - center) / r;
float max_d = has_ring ? 2.05 : 1.45;
if (dot(x, x) > max_d * max_d) return;
float dist = length(x);
float aa = 1.5 / (unit * r);
float ow = toon * 3.0 / (unit * r);
float la = 6.2831853 * rnd(id, 20.6);
vec3 L = normalize(vec3(cos(la) * 0.85, sin(la) * 0.85, 0.5));
vec2 L2 = normalize(L.xy);
vec2 dir = x / max(dist, 1e-4);
float ring_a = 0.0;
vec3 ring_c = vec3(0.0);
float ring_side = 0.0;
if (has_ring) {
float ra = 6.2831853 * rnd(id, 26.0);
float ca = cos(ra), sa = sin(ra);
vec2 qr = vec2(ca * x.x - sa * x.y, sa * x.x + ca * x.y);
float open_amt = mix(0.16, 0.42, rnd(id, 26.1));
float rr = length(vec2(qr.x, qr.y / open_amt));
float u = (rr - 1.35) / 0.65;
float inner = crisp(u, 0.0, 0.02) * (1.0 - crisp(u, 1.0, 0.02));
float uc = clamp(u, 0.0, 0.999);
float seg = floor(uc * 5.0);
float sr = rnd(id + vec2(seg, 5.0), 27.0);
vec3 tint = hsv2rgb(vec3(0.04 + 0.12 * rnd(id, 26.3) + (type == 4 ? 0.5 : 0.0), 0.45, 0.95));
vec3 seg_c = sr < 0.55 ? tint * vec3(0.78, 0.70, 0.90) : tint;
float fu = fract(uc * 5.0);
float line = 1.0 - crisp(min(fu, 1.0 - fu), 0.10, 0.03);
float edge = 1.0 - crisp(min(u, 1.0 - u), 0.06, 0.02);
ring_c = mix(seg_c, OUTLINE, max(line, edge) * toon);
ring_c *= mix(0.45, 1.0, smoothstep(-0.5, 0.5, dot(dir, L2)));
ring_a = inner * (sr < 0.15 ? 0.0 : 1.0) * mix(0.8, 1.0, toon);
ring_side = qr.y;
}
if (has_ring && ring_side <= 0.0) col = mix(col, ring_c, ring_a);
if (has_atmo && dist >= 1.0) {
float gw = 7.0 / (unit * r);
float flat_band = 1.0 - smoothstep(1.0 + ow + gw - aa, 1.0 + ow + gw + aa, dist);
float soft_glow = exp(-(dist - 1.0) * 12.0) * (1.0 - smoothstep(1.1, 1.45, dist));
float glow = mix(soft_glow * 0.9, flat_band * 0.45, toon);
float side = smoothstep(-0.5, 0.4, dot(dir, L2));
col = mix(col, atmosphere(type, id), glow * side);
}
float outer = 1.0 - smoothstep(1.0 + ow - aa, 1.0 + ow + aa, dist);
col = mix(col, OUTLINE, outer);
float cover = 1.0 - smoothstep(1.0 - aa, 1.0 + aa, dist);
if (cover > 0.0) {
float z = sqrt(max(1.0 - dot(x, x), 0.0));
vec3 n = vec3(x, z);
float a = game_time * (rnd(id, 20.7) - 0.5) * 0.12 + 6.2831853 * rnd(id, 20.8);
float ca = cos(a), sa = sin(a);
vec3 q = vec3(ca * n.x + sa * n.z, n.y, -sa * n.x + ca * n.z);
float tilt = (rnd(id, 20.9) - 0.5) * 0.9;
float ct = cos(tilt), st = sin(tilt);
q.xy = vec2(ct * q.x - st * q.y, st * q.x + ct * q.y);
float emis, gloss;
vec3 surf = planet_surface(q, type, id, emis, gloss);
float lum = dot(surf, vec3(0.299, 0.587, 0.114));
surf = mix(vec3(lum), surf, mix(0.8, 1.0, toon));
float ndl = dot(n, L);
float tw = mix(0.40, 0.02, toon);
vec3 shadow = surf * mix(vec3(0.10, 0.11, 0.20), vec3(0.42, 0.38, 0.72), toon);
vec3 c = mix(shadow, surf, smoothstep(0.12 - tw, 0.12 + tw, ndl));
c = mix(c, min(surf * 1.12 + 0.06, vec3(1.0)), smoothstep(0.60 - tw, 0.60 + tw, ndl));
if (has_atmo) {
float rim = band(1.0 - z, 0.70, 0.03) * band(ndl, 0.0, 0.1);
c = mix(c, mix(atmosphere(type, id), vec3(1.0), 0.3), rim * mix(0.4, 0.6, toon));
}
float spec = band(dot(n, normalize(L + vec3(0.0, 0.0, 1.0))), 0.97, 0.006) * gloss;
c = mix(c, vec3(1.0), spec * mix(0.4, 0.85, toon));
c = mix(c, surf, emis);
col = mix(col, c, cover);
}
if (has_ring && ring_side > 0.0) col = mix(col, ring_c, ring_a);
}
// ------------------------------------------------------------------ main
void fragment() {
vec2 frag = vec2(UV.x, 1.0 - UV.y) * rect_size;
vec2 p = (frag - 0.5 * rect_size) / unit;
vec3 col = nebula(p + scroll * 0.10);
star_layer(p + scroll * 0.05, 0.050, 0.20 * star_density, 5.0, 50.0, col);
star_layer(p + scroll * 0.12 + 3.1, 0.075, 0.25 * star_density, 7.0, 52.0, col);
star_layer(p + scroll * 0.25 + 7.7, 0.110, 0.30 * star_density, 10.0, 54.0, col);
big_stars(p + scroll * 0.35, col);
planets(p + scroll * 0.6, col);
col += (rnd(frag, 99.0) - 0.5) / 255.0;
COLOR = vec4(col, 1.0);
}
