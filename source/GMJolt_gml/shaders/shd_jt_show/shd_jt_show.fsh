// The showcase of the demo: glossy blocks in a photo studio. Linear light, one sun with soft shadows, a second shadow map from
// straight above for the soft dark places between things, reflections of the studio, and a floor that mirrors the scene
precision highp float;

uniform vec3 u_sun;         // where the light goes
uniform vec3 u_eye;
uniform float u_texel;      // size of a pixel of the shadow maps
uniform vec4 u_above[4];    // the world -> place in the map from above and depth
uniform vec4 u_floor;       // 1: this is the floor; size of a pixel of the picture x, y; radius where the floor fades out
uniform vec4 u_metal;       // 1: metal; roughness
uniform sampler2D u_map;
uniform sampler2D u_map2;
uniform sampler2D u_mirror;

varying vec4 v_color;
varying vec2 v_uv;
varying vec3 v_normal;
varying vec3 v_place;
varying vec3 v_world;
varying vec4 v_light;

float depth_of(vec4 c) { return dot(c.rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)); }

vec3 studio(vec3 d) // what a mirror sees: a dark blue room, a big soft lamp above, a warm and a cold strip at the sides
{
    vec3 c = mix(vec3(0.020, 0.024, 0.060), vec3(0.10, 0.13, 0.26), smoothstep(-0.2, 0.9, d.z));
    c += vec3(1.0, 0.97, 0.92) * 2.6 * smoothstep(0.62, 0.86, dot(d, normalize(vec3(-0.45, -0.35, 0.82))));
    c += vec3(1.0, 0.42, 0.20) * 0.9 * smoothstep(0.55, 0.95, dot(d, vec3(0.93, -0.33, 0.16)));
    c += vec3(0.20, 0.50, 1.0) * 0.9 * smoothstep(0.55, 0.95, dot(d, vec3(-0.60, 0.78, 0.17)));
    return c;
}

vec3 film(vec3 c) // from light to the screen
{
    c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
    return pow(c, vec3(1.0 / 2.2));
}

void main()
{
    vec3 n = normalize(v_normal), to_eye = normalize(u_eye - v_world);
    float diffuse = max(0.0, -dot(n, u_sun)), shade = 0.0, open = 0.0;

    // the sun's shadow: 16 pixels of the map, soft between them
    vec2 at = v_light.xy / u_texel - 0.5, part = fract(at), start = (floor(at) - 0.5) * u_texel;
    float depth = v_light.z - (0.0007 + 0.0022 * (1.0 - diffuse));
    for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++)
    {
        float w = (x == 0 ? 1.0 - part.x : x == 3 ? part.x : 1.0) * (y == 0 ? 1.0 - part.y : y == 3 ? part.y : 1.0);
        shade += w * step(depth, depth_of(texture2D(u_map, start + vec2(float(x), float(y)) * u_texel)));
    }
    shade /= 9.0;
    if (any(greaterThan(abs(v_light.xy - 0.5), vec2(0.495)))) shade = 1.0;

    // how much of the room above is hidden: a spiral of places in the map from above, turned for every pixel
    vec3 from = v_world + n * 0.12;
    vec3 a = (from.x * u_above[0] + from.y * u_above[1] + from.z * u_above[2] + u_above[3]).xyz;
    float turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
    for (int i = 0; i < 12; i++)
    {
        float r = sqrt((float(i) + 0.5) / 12.0), t = turn + float(i) * 2.3999632;
        float over = a.z - 0.0008 - depth_of(texture2D(u_map2, a.xy + vec2(cos(t), sin(t)) * r * 0.028));
        open += 1.0 - step(0.0, over) * (1.0 - 0.5 * r);
    }
    open /= 12.0;

    vec3 base = pow(v_color.rgb, vec3(2.2));
    base = max(vec3(0.0), mix(vec3(dot(base, vec3(0.3, 0.6, 0.1))), base, 1.18));
    float metal = u_metal.x, rough = u_metal.y;
    float far = length(v_world.xy) / u_floor.w;
    if (u_floor.x > 0.5) base = vec3(0.010, 0.012, 0.030);

    float facing = max(0.0, dot(n, to_eye));
    vec3 f0 = mix(vec3(0.045), base, metal), fresnel = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - facing, 5.0);
    vec3 sky = mix(vec3(0.10, 0.11, 0.17), vec3(0.34, 0.39, 0.55), n.z * 0.5 + 0.5) * open;
    vec3 color = base * (1.0 - metal) * (sky + vec3(2.5, 2.25, 1.95) * diffuse * shade);

    // the sun's bright spot
    vec3 h = normalize(to_eye - u_sun);
    float a2 = rough * rough * rough * rough, nh = max(0.0, dot(n, h)), d = nh * nh * (a2 - 1.0) + 1.0;
    color += fresnel * min(12.0, a2 / (d * d) * 0.8) * diffuse * shade;

    if (u_floor.x > 0.5) // the mirror picture, softer with distance
    {
        vec2 uv = gl_FragCoord.xy * u_floor.yz;
        vec3 m = vec3(0.0);
        for (int i = 0; i < 8; i++)
        {
            float r = sqrt((float(i) + 0.5) / 8.0), t = turn + float(i) * 2.3999632;
            vec3 c = texture2D(u_mirror, uv + vec2(cos(t), sin(t) * 1.8) * r * 0.0045).rgb;
            m += c * c / (1.02 - c * 0.9);
        }
        color += m / 8.0 * (0.22 + 0.6 * pow(1.0 - facing, 3.0));
        color = mix(color, vec3(0.0060, 0.0072, 0.0200), smoothstep(0.30, 0.85, far));
    }
    else color += studio(reflect(-to_eye, n)) * fresnel * (0.25 + 0.75 * open) * (metal > 0.5 ? 1.0 : 0.8);
    gl_FragColor = vec4(film(color), 1.0);
}
