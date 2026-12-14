// GMJolt: one sun, light from everywhere, fog, shadows. Uniforms with names of their own: on Windows one that both shaders
// declare reaches only the vertex shader
precision highp float;

uniform vec3 u_sun;         // where the light goes
uniform float u_ambient;
uniform vec4 u_fog;         // red, green, blue, 1 / distance
uniform float u_texel;      // size of a pixel of the shadow map
uniform sampler2D u_map;

varying vec4 v_color;
varying vec2 v_uv;
varying vec3 v_normal;
varying vec3 v_place;
varying vec4 v_light;

float lit(vec2 at, float depth)
{
    return dot(texture2D(u_map, at).rgb, vec3(1.0, 1.0 / 255.0, 1.0 / 65025.0)) < depth ? 0.0 : 1.0;
}

void main()
{
    if (v_light.w < 0.0) // the shadow map: the depth in three bytes
    {
        vec3 depth = fract(clamp(v_light.z, 0.0, 0.9999) * vec3(1.0, 255.0, 65025.0));
        gl_FragColor = vec4(depth - depth.yzz * vec3(1.0 / 255.0, 1.0 / 255.0, 0.0), 1.0);
        return;
    }
    vec3 normal = normalize(v_normal);
    float sun = max(0.0, -dot(normal, u_sun));
    if (v_light.z > -100.0 && sun > 0.0 && all(lessThan(abs(v_light.xy - 0.5), vec2(0.495))))
    {
        float depth = v_light.z - (0.0006 + 0.002 * (1.0 - sun)), sum = 0.0; // 9 pixels, with soft edges between them
        vec2 at = v_light.xy / u_texel - 0.5, part = fract(at), start = (floor(at) - 0.5) * u_texel;
        for (int y = 0; y < 4; y++)
        {
            float wy = y == 0 ? 1.0 - part.y : y == 3 ? part.y : 1.0;
            for (int x = 0; x < 4; x++)
            {
                float wx = x == 0 ? 1.0 - part.x : x == 3 ? part.x : 1.0;
                sum += wx * wy * lit(start + vec2(float(x), float(y)) * u_texel, depth);
            }
        }
        sun *= sum / 9.0;
    }
    vec4 color = texture2D(gm_BaseTexture, v_uv);
    color.rgb *= v_color.rgb;
    if (v_color.a > 0.0) // two colours, so that one sees things turn
    {
        vec3 half_space = step(vec3(0.0), v_place);
        color.rgb *= 1.0 - v_color.a * abs(half_space.x + half_space.y + half_space.z - 2.0 * floor((half_space.x + half_space.y + half_space.z) * 0.5));
    }
    else if (v_color.a < 0.0) // a grid of 1 unit on the ground, stronger every 10
    {
        vec2 small = abs(fract(v_place.xy + 0.5) - 0.5), big = abs(fract(v_place.xy * 0.1 + 0.5) - 0.5) * 10.0;
        float wide = 0.012 + v_light.w * 0.0012, beside = clamp(1.0 - v_light.w * 0.012, 0.0, 1.0);
        float strength = max((1.0 - smoothstep(wide * 0.5, wide * 1.5, min(small.x, small.y))) * beside * 0.5, 1.0 - smoothstep(wide, wide * 2.5, min(big.x, big.y)));
        color.rgb *= 1.0 + v_color.a * strength * step(0.5, abs(normal.z));
    }
    color.rgb *= u_ambient * (0.85 + 0.15 * normal.z) + (1.0 - u_ambient) * sun;
    gl_FragColor = vec4(mix(color.rgb, u_fog.rgb, clamp(v_light.w * u_fog.w * 1.5 - 0.5, 0.0, 1.0)), color.a);
}
