// Made by tools/gen_demo_yy.py from shd_jt_toy: change that one
// A toy workshop at night: one warm lamp with real soft shadows, cold light from a window, wood, brass, painted tin, rubber,
// cloth and jelly, all calculated here. The picture leaves as light (not colour), with the distance in alpha, for shd_jt_lens
precision highp float;
#define SEARCHES 2   // how many places are looked at for: how far away the shadow's thing is
#define SHADOWS 4    // the shadow
#define CORNERS 3    // the dark in corners
#define MIRRORS 1    // the soft mirror of the table


uniform vec3 u_sun;         // where the lamp's light goes
uniform vec3 u_eye;
uniform float u_texel;      // size of a pixel of the shadow maps
uniform vec4 u_above[4];    // the world -> place in the map from above and depth
uniform vec4 u_frame;       // size of a pixel of the picture; 1: make a finished picture here, without shd_jt_lens; seconds
uniform vec4 u_pool;        // middle of the lamp's light; its radius
uniform vec2 u_over;        // what everything is made of, or -1; a pattern for cloth
uniform sampler2D u_map;
uniform sampler2D u_map2;
uniform sampler2D u_mirror;

varying vec4 v_color;
varying vec2 v_uv;
varying vec3 v_normal;
varying vec3 v_place;
varying vec3 v_world;
varying vec3 v_light;

float depth_of(vec4 c) { return dot(c.rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)); }
float hash1(vec3 p) { p = fract(p * 0.1031); p += dot(p, p.zyx + 31.32); return fract((p.x + p.y) * p.z); }
float cloud3(vec3 p)
{
    vec3 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(hash1(i), hash1(i + vec3(1, 0, 0)), f.x), mix(hash1(i + vec3(0, 1, 0)), hash1(i + vec3(1, 1, 0)), f.x), f.y),
               mix(mix(hash1(i + vec3(0, 0, 1)), hash1(i + vec3(1, 0, 1)), f.x), mix(hash1(i + vec3(0, 1, 1)), hash1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

/// 0 to 1: how dark the wood is here. The grain runs along x
float grain(vec3 p, float seed, float fine)
{
    p += vec3(seed * 37.0, seed * 11.3, seed * 23.7);
    float w = cloud3(p * vec3(0.35, 1.1, 1.1)), r = length(p.yz * vec2(1.0, 0.8) - vec2(1.7, 2.3) + w * 0.9) * 3.4;
    float ring = fract(r);
    ring = smoothstep(0.0, 0.8, ring) * (1.0 - smoothstep(0.86, 1.0, ring));
    float fibre = cloud3(p * vec3(2.2, 38.0, 38.0)), pore = smoothstep(0.66, 0.84, cloud3(p * vec3(4.0, 70.0, 70.0)));
    return clamp(0.10 + ring * 0.42 + w * 0.22 + ((fibre - 0.5) * 0.42 + pore * 0.35) * fine, 0.0, 1.0);
}

/// The room, as a mirror (soft: 0 to 1, how rough it is) or the camera sees it
vec3 room(vec3 d, float soft, float far_lights)
{
    float s = 0.02 + soft * 0.35;
    vec3 c = mix(vec3(0.050, 0.026, 0.014), vec3(0.020, 0.016, 0.020), smoothstep(-0.1, 0.7, d.z)) * (0.6 + 0.4 * smoothstep(-0.3, 0.1, d.z));
    // the lamp: a wide warm shade above
    float up = dot(d, -u_sun);
    c += vec3(1.0, 0.70, 0.40) * 9.0 * smoothstep(0.90 - s, 0.955 + s * 0.12, up) / (1.0 + soft * 5.0);
    c += vec3(1.0, 0.58, 0.28) * 0.22 * pow(max(0.0, up), 6.0);
    // behind the camera: a big soft light, for a shine on metal
    if (far_lights < 0.5) c += vec3(0.15, 0.10, 0.065) * (0.6 + 0.4 * d.z) +  vec3(0.75, 0.48, 0.28) * 0.55 * smoothstep(0.75 + s, 0.0, length(vec2(d.x + 0.35, d.z - 0.45))) * step(d.y, 0.0);
    // the walls in front of and behind the table
    float ahead = abs(d.y) + 0.0001;
    vec2 at = vec2(d.x * sign(d.y), d.z) / ahead;
    // a window with the night outside
    vec2 w = at - vec2(0.62, 0.42), half_w = vec2(0.27, 0.27);
    vec2 inside = smoothstep(half_w + s, half_w - s, abs(w));
    vec2 bar = smoothstep(vec2(0.010 - s * 0.5), vec2(0.018 + s), abs(abs(w) - vec2(0.0, 0.0))) * smoothstep(vec2(0.008 - s * 0.5), vec2(0.016 + s), abs(abs(w) - vec2(0.135, 0.135)));
    vec3 night = mix(vec3(0.10, 0.22, 0.50), vec3(0.04, 0.08, 0.26), smoothstep(-0.25, 0.3, w.y));
    night += vec3(0.75, 0.88, 1.0) * 2.6 * smoothstep(0.050 + s * 0.4, 0.040 - s * 0.3, length(w - vec2(0.07, 0.08))) + vec3(0.30, 0.45, 0.8) * 0.5 * exp(-9.0 * length(w - vec2(0.07, 0.08)));
    c = mix(c, night * 1.3, inside.x * inside.y * mix(bar.x * bar.y, 0.8, soft));
    // shelves with toys and books
    float level = (at.y - 0.10) / 0.24, row = floor(level), y = fract(level);
    if (far_lights < 0.5 && row >= -0.5 && row < 2.5 && at.x < 0.28 && at.x > -1.6)
    {
        float cell = floor(at.x * 13.0 + row * 3.7), high = 0.35 + 0.45 * hash1(vec3(cell, row, 5.0)), x = fract(at.x * 13.0 + row * 3.7);
        float thing = smoothstep(0.02, 0.10 + s, x) * smoothstep(1.0, 0.92 - s, x) * smoothstep(high + 0.03 + s, high - s, y) * step(0.25, hash1(vec3(cell, row, 2.0)));
        float tone = hash1(vec3(cell, row, 9.0));
        vec3 paint = tone < 0.25 ? vec3(0.50, 0.10, 0.05) : (tone < 0.5 ? vec3(0.42, 0.27, 0.07) : (tone < 0.75 ? vec3(0.06, 0.22, 0.24) : vec3(0.40, 0.34, 0.24)));
        float lit = 0.30 * exp(-1.1 * abs(at.x + 0.35)) + 0.05;
        c += paint * thing * lit;
        c = mix(c, vec3(0.10, 0.05, 0.022) * (lit * 2.4), smoothstep(0.03 + s, 0.0, y) + smoothstep(0.985 - s, 1.0, y) * 0.8);
    }
    // a string of small lights
    if (far_lights > 0.5) for (int i = 0; i < 15; i++)
    {
        float k = float(i), x = -1.55 + k * 0.205;
        vec2 p = vec2(x, 0.37 - 0.055 * abs(sin(k * 0.5236 + 0.4)));
        float tone = fract(k * 0.618);
        vec3 glow = tone < 0.4 ? vec3(1.0, 0.62, 0.25) : (tone < 0.7 ? vec3(1.0, 0.30, 0.16) : vec3(0.35, 0.75, 1.0));
        float l = length(at - p);
        c += glow * (5.0 * smoothstep(0.011, 0.007, l) + 0.05 * exp(-l * 22.0)) * (0.85 + 0.15 * sin(u_frame.w * 1.7 + k * 2.1));
    }
    return c;
}

/// 1 inside a box of half size h, with a soft edge
float boxed(vec2 p, vec2 h, float e) { vec2 d = smoothstep(h + e, h - e, abs(p)); return d.x * d.y; }

vec3 paint_of(float k)
{
    if (k < 0.16) return vec3(0.46, 0.09, 0.05);
    if (k < 0.32) return vec3(0.40, 0.24, 0.06);
    if (k < 0.46) return vec3(0.05, 0.20, 0.22);
    if (k < 0.60) return vec3(0.38, 0.32, 0.22);
    if (k < 0.74) return vec3(0.07, 0.10, 0.24);
    if (k < 0.87) return vec3(0.10, 0.20, 0.07);
    return vec3(0.24, 0.10, 0.05);
}

/// A shelf full of books and toys. u: along it, 1 is about a book; y: 0 to 1, from board to board
vec3 shelf(float u, float y, float row, float lit)
{
    vec3 c = vec3(0.060, 0.028, 0.013) * lit * (0.5 + 0.9 * y); // its back
    float part = floor(u / 12.0), at = u - part * 12.0, kind = hash1(vec3(part, row, 7.0)), e = 0.05;
    if (at < 3.4) // a toy between the books
    {
        vec2 p = vec2(at - 1.7, y * 4.9) / 1.33; // both in books now, a little larger
        vec3 one = paint_of(hash1(vec3(part, row, 1.0)) * 0.45) * 1.25, two = vec3(0.50, 0.42, 0.28);
        if (kind < 0.28) // a ball with a stripe
        {
            vec2 q = p - vec2(0.0, 1.0);
            float r = length(q);
            c = mix(c, mix(one, two, smoothstep(0.26, 0.20, abs(q.y + q.x * 0.35))) * (0.55 + 0.6 * smoothstep(1.4, 0.0, length(q - vec2(0.3, 0.45)))) * lit, smoothstep(1.0 + e, 1.0 - e, r));
        }
        else if (kind < 0.52) // rings on a stick
        {
            float n = floor(p.y / 0.46), f = fract(p.y / 0.46), w = 1.25 - n * 0.22;
            if (n < 5.0) c = mix(c, paint_of(fract(kind * 9.0 + n * 0.29)) * 1.2 * (0.5 + 0.6 * sin(f * 3.14)) * lit, smoothstep(w + e, w - e, abs(p.x)));
        }
        else if (kind < 0.76) // a house
        {
            c = mix(c, two * 0.9 * lit, boxed(p - vec2(0.0, 0.75), vec2(0.95, 0.75), e));
            c = mix(c, vec3(1.0, 0.62, 0.22) * 0.9, boxed(p - vec2(0.42, 0.85), vec2(0.20, 0.24), e) + boxed(p - vec2(-0.42, 0.85), vec2(0.20, 0.24), e));
            c = mix(c, one * lit, step(1.5, p.y) * smoothstep(e, -e, abs(p.x) - (2.7 - p.y)));
        }
        else // a robot
        {
            c = mix(c, one * lit, boxed(p - vec2(0.0, 1.05), vec2(0.62, 0.62), e) + boxed(p - vec2(0.32, 0.22), vec2(0.2, 0.22), e) + boxed(p - vec2(-0.32, 0.22), vec2(0.2, 0.22), e));
            c = mix(c, two * lit, boxed(p - vec2(0.0, 2.10), vec2(0.46, 0.38), e));
            c = mix(c, vec3(1.0, 0.75, 0.35), smoothstep(0.13, 0.07, length(vec2(abs(p.x) - 0.2, p.y - 2.15))));
        }
    }
    else
    {
        float k = floor(u), a = k + 0.45 * hash1(vec3(k, row, 3.0)), b = k + 1.0 + 0.45 * hash1(vec3(k + 1.0, row, 3.0));
        if (u < a) { b = a; k -= 1.0; a = k + 0.45 * hash1(vec3(k, row, 3.0)); }
        float h = hash1(vec3(k, row, 5.0)), high = 0.58 + 0.32 * h, x = (u - a) / (b - a), tilt = hash1(vec3(k, row, 11.0)), deep = 0.55 + 0.45 * hash1(vec3(k, row, 13.0)), thin = 1.0;
        if (tilt < 0.22) { x -= (tilt < 0.11 ? 0.9 : -0.9) * (y - 0.4); x = (x - 0.5) * 1.7 + 0.5; high *= 0.95; } // this one leans
        float tone = hash1(vec3(k, row, 9.0)), in_book = smoothstep(0.0, 0.07, x) * smoothstep(1.0, 0.93, x) * smoothstep(high + 0.012, high - 0.012, y), v = y / high;
        vec3 book = paint_of(tone) * deep * (0.55 + 0.65 * sin(clamp(x, 0.0, 1.0) * 3.14)); // a round back
        float band = smoothstep(0.022, 0.010, abs(v - 0.14)) + smoothstep(0.022, 0.010, abs(v - 0.86));
        book = mix(book, vec3(0.55, 0.36, 0.12) * deep, band * step(0.3, h));
        if (fract(tone * 7.0) > 0.45) book = mix(book, vec3(0.46, 0.40, 0.28) * deep, boxed(vec2(x - 0.5, v - 0.62), vec2(0.30, 0.10), 0.04));
        c = mix(c, book * lit * (0.75 + 0.35 * v), in_book);
    }
    c *= 0.35 + 0.65 * smoothstep(1.0, 0.72, y); // the shadow of the board above
    return mix(c, vec3(0.16, 0.080, 0.034) * lit, smoothstep(0.945, 0.955, y)); // the board
}

/// The walls as the camera sees them: shelves, a window at night, a clock, small lights, a lamp and pictures at the sides
vec3 walls(vec3 d)
{
    vec3 c = room(d, 0.10, 1.0);
    float ahead = abs(d.y), side = abs(d.x) / 1.75, e = 0.004;
    if (ahead > side) // in front and behind
    {
        vec2 at = vec2(d.x * sign(d.y), d.z) / (ahead + 0.0001);
        float level = (at.y - 0.09) / 0.235, row = floor(level);
        if (row >= -0.5 && row < 2.5 && at.x < 0.30)
        {
            float lit = 0.16 + 0.60 * exp(-1.5 * abs(at.x + 0.15)) + 0.55 * exp(-2.2 * abs(at.x + 1.35));
            vec3 full = shelf(at.x * 21.0 + row * 5.3 + 203.0, fract(level), row, lit);
            full = mix(full, vec3(0.13, 0.062, 0.027) * lit, smoothstep(0.011, 0.007, abs(abs(at.x + 0.66) - 0.945))); // its sides
            c = mix(c, full, smoothstep(0.30, 0.296, at.x)) + 1.0 * max(vec3(0.0), c - vec3(0.35)); // the small lights hang in front of it
        }
        // a clock beside the window
        vec2 q = at - vec2(1.22, 0.42);
        float r = length(q);
        c += vec3(0.10, 0.055, 0.025) * exp(-r * 4.0);
        c = mix(c, vec3(0.30, 0.17, 0.05), smoothstep(0.130 + e, 0.130 - e, r));
        c = mix(c, vec3(0.36, 0.30, 0.20), smoothstep(0.112 + e, 0.112 - e, r));
        c = mix(c, vec3(0.03), boxed(q - vec2(0.0, 0.032), vec2(0.007, 0.036), e) + boxed(q - vec2(-0.026, 0.0), vec2(0.028, 0.006), e));
        return c;
    }
    // at the sides
    vec2 at = vec2(d.y * sign(d.x) * 1.0, d.z) / (side + 0.0001);
    vec2 l = at - vec2(0.18, 0.40);
    float r = length(l * vec2(1.0, 1.15)), lit = 0.22 + 0.95 * exp(-r * 2.6);
    c += vec3(0.42, 0.22, 0.085) * exp(-r * 3.2) * (0.55 + 0.45 * smoothstep(0.02, 0.10, abs(l.y))); // its light on the wall
    float level = (at.y - 0.09) / 0.235;
    if (level > 0.0 && level < 1.0) c = shelf(at.x * 21.0 + 77.0, level, 5.0, lit);
    // pictures on the wall
    for (int i = 0; i < 3; i++)
    {
        float k = float(i);
        vec2 p = at - vec2(k < 0.5 ? -0.62 : (k < 1.5 ? -0.24 : 0.68), k < 0.5 ? 0.50 : (k < 1.5 ? 0.55 : 0.53)), h = k < 0.5 ? vec2(0.12, 0.09) : (k < 1.5 ? vec2(0.08, 0.11) : vec2(0.15, 0.11));
        c = mix(c, vec3(0.34, 0.19, 0.06) * lit, boxed(p, h + 0.022, e));
        vec3 sky = mix(vec3(0.46, 0.34, 0.20), vec3(0.10, 0.26, 0.30), clamp(p.y / h.y * 0.5 + 0.5, 0.0, 1.0)); // a sun over hills
        sky = mix(sky, vec3(0.75, 0.30, 0.08), smoothstep(0.030, 0.026, length(p - vec2(0.02, 0.02))));
        sky = mix(sky, vec3(0.06, 0.14, 0.08), smoothstep(e, -e, p.y + 0.02 - 0.025 * sin(p.x * 30.0 + k * 2.0)));
        c = mix(c, sky * lit * 1.2, boxed(p, h, e));
    }
    // the lamp: a shade that glows, on a brass foot
    c = mix(c, vec3(0.30, 0.17, 0.05), boxed(l - vec2(0.0, -0.10), vec2(0.007, 0.075), e) + boxed(l - vec2(0.0, -0.172), vec2(0.045, 0.008), e));
    float shade = smoothstep(e, -e, abs(l.x) - (0.095 - 0.42 * (l.y + 0.03))) * smoothstep(-0.03 - e, -0.03 + e, l.y) * smoothstep(0.10 + e, 0.10 - e, l.y);
    return mix(c, vec3(2.6, 1.45, 0.60) * (0.65 + 0.6 * smoothstep(0.10, -0.03, l.y)), shade);
}

vec3 squeeze(vec3 c) { return c / (1.0 + max(c.r, max(c.g, c.b))); } // so that bright edges can be made smooth; shd_jt_lens undoes it

vec3 film(vec3 c) // from light to the screen
{
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}

vec3 mirrored(vec2 uv)
{
    vec3 c = texture2D(u_mirror, uv).rgb;
    return u_frame.z > 0.5 ? c * c : c / max(0.03, 1.0 - max(c.r, max(c.g, c.b)));
}

void main()
{
    float what = floor((u_over.x >= 0.0 ? u_over.x : v_uv.x) + 0.5), away = length(u_eye - v_world);
    vec3 to_eye = (u_eye - v_world) / away;
    if (what == 11.0) // the walls
    {
        vec3 c = walls(-to_eye);
        gl_FragColor = u_frame.z > 0.5 ? vec4(film(c), 1.0) : vec4(squeeze(c), 150.0);
        return;
    }
    vec3 n = normalize(v_normal);
    if (dot(n, to_eye) < 0.0 && u_over.x >= 0.0) n = -n; // cloth has two sides
    float fine = clamp(1.35 - away * 0.022, 0.0, 1.0);
    vec3 base = pow(v_color.rgb, vec3(2.2)), p = v_place, extra = vec3(0.0);
    float metal = 0.0, rough = 0.35, clear = 0.045, through = 0.0, bump = 0.0;

    if (what == 0.0) { rough = 0.17; bump = 0.012; }                                                  // painted tin
    else if (what == 1.0)                                                                              // wood
    {
        float g = grain(p, v_color.a, fine);
        base *= mix(vec3(1.12, 1.06, 1.0), vec3(0.42, 0.27, 0.16), g);
        rough = 0.38 + 0.14 * g;
    }
    else if (what == 2.0) { metal = 1.0; base = vec3(0.86, 0.56, 0.20) * (0.82 + 0.25 * cloud3(p * 3.0)); rough = 0.20 + 0.14 * cloud3(p * 5.0 + 7.0); } // brass
    else if (what == 3.0) { metal = 1.0; base = vec3(0.62, 0.63, 0.66); rough = 0.13 + 0.08 * cloud3(p * 6.0); } // steel
    else if (what == 4.0) { base = vec3(0.022, 0.020, 0.020); rough = 0.55; }                          // rubber
    else if (what == 5.0)                                                                              // cloth
    {
        if (u_over.y > 0.5 && u_over.y < 1.5) base = mix(base, vec3(0.80, 0.70, 0.50), step(0.5, fract(v_uv.x * 6.0)));
        if (u_over.y > 1.5) base = mix(base, vec3(0.80, 0.70, 0.50), abs(step(0.5, fract(v_uv.x * 5.0)) - step(0.5, fract(v_uv.y * 5.0))));
        vec2 weave = sin(v_uv * 900.0);
        base *= 1.0 - 0.10 * fine * weave.x * weave.y;
        rough = 0.75;
        through = 0.35;
    }
    else if (what == 6.0) { extra = base * 5.0; base *= 0.2; }                                         // a small lamp
    else if (what == 7.0)                                                                              // painted wood, the grain shows a little
    {
        float g = grain(p, v_color.a, fine);
        base *= 1.05 - 0.22 * g;
        rough = 0.27 + 0.10 * g;
    }
    else if (what == 8.0) { rough = 0.10; through = 1.0; }                                             // jelly
    else if (what == 9.0) { rough = 0.7; base *= 0.92 + 0.08 * cloud3(p * 40.0); }                     // paper
    else if (what == 12.0) { rough = 0.09; through = 0.55; }                                           // a balloon
    else if (what == 10.0)                                                                             // the table: old planks with varnish
    {
        vec2 q = v_world.xy;
        float plank = floor(q.y / 5.2), h = hash1(vec3(plank, 3.0, 1.0)), y = fract(q.y / 5.2);
        float g = grain(vec3(q.x * 0.42 + h * 90.0, (y - 0.5) * 2.6 + h * 3.0, h * 5.0), h, fine);
        base = mix(vec3(0.235, 0.112, 0.048), vec3(0.052, 0.022, 0.010), g) * (0.75 + 0.5 * h);
        float gap = min(y, 1.0 - y) * 5.2;
        base *= smoothstep(0.015, 0.075, gap);
        float wear = cloud3(vec3(q * 0.35, 4.0)), scratch = smoothstep(0.80, 0.86, cloud3(vec3(q.x * 0.9 + q.y * 0.35, q.y * 26.0 - q.x * 2.0, 8.0))) * wear;
        base += vec3(0.035, 0.020, 0.011) * scratch * fine;
        rough = 0.20 + 0.22 * wear + 0.2 * scratch;
        n = normalize(n + vec3((g - 0.4) * 0.018, smoothstep(0.10, 0.0, y * 5.2) * 0.5 - smoothstep(0.10, 0.0, (1.0 - y) * 5.2) * 0.5, 0.0));
    }
    if (bump > 0.0) n = normalize(n + bump * (vec3(cloud3(p * 4.0), cloud3(p * 4.0 + 9.0), cloud3(p * 4.0 + 21.0)) - 0.5));

    // the lamp's shadow, softer the farther away the thing is that throws it
    float diffuse = max(0.0, -dot(n, u_sun)), turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
    float shade = 1.0, thick = 0.0;
    if (all(lessThan(abs(v_light.xy - 0.5), vec2(0.485))))
    {
        float slope = 0.5 * min(3.0, sqrt(max(0.0, 1.0 - diffuse * diffuse)) / max(0.08, diffuse)), sum = 0.0, many = 0.0;
        for (int i = 0; i < SEARCHES; i++)
        {
            float r = sqrt((float(i) + 0.5) / float(SEARCHES)) * 0.014, t = turn + float(i) * 2.3999632;
            float d = depth_of(texture2D(u_map, v_light.xy + vec2(cos(t), sin(t)) * r)), hit = step(d, v_light.z - 0.0006 - slope * r);
            sum += d * hit;
            many += hit;
        }
        if (many > 0.5)
        {
            float gap = max(0.0, v_light.z - sum / many), wide = clamp(gap * 0.16, u_texel * 1.4, 0.014);
            thick = gap * u_pool.w * 5.0;
            shade = 0.0;
            for (int i = 0; i < SHADOWS; i++)
            {
                float r = sqrt((float(i) + 0.5) / float(SHADOWS)) * wide, t = turn + float(i) * 2.3999632;
                shade += step(v_light.z - 0.0005 - slope * (r + u_texel), depth_of(texture2D(u_map, v_light.xy + vec2(cos(t), sin(t)) * r)));
            }
            shade /= float(SHADOWS);
        }
    }

    // how much of the room above is hidden: a spiral of places in the map from above
    vec3 from = v_world + n * 0.12, a = (from.x * u_above[0] + from.y * u_above[1] + from.z * u_above[2] + u_above[3]).xyz;
    float open = 0.0;
    for (int i = 0; i < CORNERS; i++)
    {
        float r = sqrt((float(i) + 0.5) / float(CORNERS)), t = turn + float(i) * 2.3999632;
        open += 1.0 - step(0.0, a.z - 0.0010 - depth_of(texture2D(u_map2, a.xy + vec2(cos(t), sin(t)) * r * 0.030))) * (1.0 - 0.45 * r);
    }
    open /= float(CORNERS);

    float pool = 0.10 + 0.90 * smoothstep(u_pool.w * 1.45, u_pool.w * 0.35, length(v_world.xy - u_pool.xy));
    vec3 lamp = vec3(3.5, 2.42, 1.50) * pool;
    float facing = max(0.0, dot(n, to_eye));
    vec3 f0 = mix(vec3(clear), base, metal), fresnel = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - facing, 5.0);
    vec3 cold = vec3(0.16, 0.27, 0.55) * max(0.0, dot(n, vec3(0.50, 0.76, 0.41)) * 0.75 + 0.25);
    vec3 around = (mix(vec3(0.16, 0.085, 0.045) * pool, vec3(0.085, 0.080, 0.105), n.z * 0.5 + 0.5) + cold * 0.55) * open;
    vec3 color = base * (1.0 - metal) * (around + lamp * diffuse * shade) + extra;
    if (through > 0.0) // light that comes through from behind
    {
        float behind = max(0.0, dot(n, u_sun));
        float edge = 1.0 - facing;
        if (what == 8.0) // deep and dark in the middle, bright where it is thin
        {
            color *= 0.30;
            color += base * lamp * (0.05 + 0.50 * edge * edge + 0.45 * behind * exp(-thick * 0.35) + 0.16 * smoothstep(1.6, 0.0, v_world.z));
        }
        else color += base * lamp * through * (0.10 + 0.55 * behind + 0.35 * edge) * exp(-thick * 0.2) * 0.4;
    }

    // the lamp's bright spot
    vec3 h = normalize(to_eye - u_sun);
    float a2 = max(0.0009, rough * rough * rough * rough), nh = max(0.0, dot(n, h)), d2 = nh * nh * (a2 - 1.0) + 1.0;
    color += fresnel * lamp * min(9.0, a2 / (d2 * d2) * 0.3) * diffuse * shade;

    vec3 back = reflect(-to_eye, n);
    if (what == 10.0) // the table mirrors what stands on it
    {
        vec2 uv = gl_FragCoord.xy * u_frame.xy + n.xy * 0.10;
        vec3 m = vec3(0.0);
        for (int i = 0; i < MIRRORS; i++)
        {
            float r = sqrt((float(i) + 0.5) / float(MIRRORS)), t = turn + float(i) * 2.3999632;
            m += min(vec3(6.0), mirrored(uv + vec2(cos(t), sin(t) * 2.2) * r * 0.016 * rough / 0.3));
        }
        color += m / float(MIRRORS) * fresnel * 1.6;
    }
    else color += room(back, clamp(rough * 1.5, 0.0, 1.0), 0.0) * fresnel * (0.30 + 0.70 * open) * (metal > 0.5 ? 1.25 : 1.0);
    if (u_frame.z > 0.5) gl_FragColor = vec4(film(color), 1.0);
    else gl_FragColor = vec4(squeeze(min(color, vec3(24.0))), away);
}
