// Made by tools/gen_demo_yy.py from shd_jt_lens: change that one
// The camera of the toy workshop. 0: what is not in focus gets soft. 1: only the bright light. 2: spreads it. 3: the finished picture
precision highp float;
#define CIRCLE 32     // how many neighbours are looked at for what is not in focus

uniform float u_mode;
uniform vec4 u_lens;        // distance in focus, strength, largest circle (pixels); seconds
uniform vec4 u_size;        // size of a pixel here; direction of the blur
uniform sampler2D u_glow;
varying vec2 v_uv;

vec4 light_of(vec4 c) { return vec4(c.rgb / max(0.03, 1.0 - max(c.r, max(c.g, c.b))), c.a); } // the scene is stored squeezed
float circle(float far) { return clamp(abs(1.0 / u_lens.x - 1.0 / far) * u_lens.y, 0.0, u_lens.z); }

void main()
{
    if (u_mode < 0.5)
    {
        vec4 c = light_of(texture2D(gm_BaseTexture, v_uv));
        float size = circle(c.a), sum = 0.5, r = 0.7;
        vec3 color = c.rgb * 0.5;
        float turn = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
        for (int i = 0; i < CIRCLE; i++) // circles of the neighbours that reach this pixel
        {
            r = (float(i) + 0.5) / float(CIRCLE) * u_lens.z; // closer together near the middle, for small circles; the outer ones count more
            float t = turn + float(i) * 2.3999632;
            vec4 s = light_of(texture2D(gm_BaseTexture, v_uv + vec2(cos(t), sin(t)) * r * u_size.xy));
            float wide = circle(s.a);
            if (s.a > c.a) wide = min(wide, size * 2.0);
            float w = smoothstep(r - 0.7, r + 0.7, wide);
            color += mix(color / sum, s.rgb, w) * r;
            sum += r;
        }
        gl_FragColor = vec4(color / sum, 1.0);
    }
    else if (u_mode < 1.5)
    {
        vec3 c = vec3(0.0);
        for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) c += min(vec3(14.0), texture2D(gm_BaseTexture, v_uv + (vec2(float(x), float(y)) - 1.5) * 0.25 * u_size.xy).rgb);
        c /= 16.0;
        gl_FragColor = vec4(c * smoothstep(0.7, 2.2, max(c.r, max(c.g, c.b))), 1.0);
    }
    else if (u_mode < 2.5)
    {
        vec3 c = vec3(0.0);
        float all_w = 0.0;
        for (int i = -10; i <= 10; i++)
        {
            float w = exp(-float(i * i) * 0.028);
            c += texture2D(gm_BaseTexture, v_uv + u_size.zw * float(i)).rgb * w;
            all_w += w;
        }
        gl_FragColor = vec4(c / all_w, 1.0);
    }
    else
    {
        vec3 c = texture2D(gm_BaseTexture, v_uv).rgb + texture2D(u_glow, v_uv).rgb * vec3(0.34, 0.27, 0.22);
        vec2 q = v_uv - 0.5;
        c *= 1.0 - 0.75 * dot(q, q);
        c = clamp(c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0);
        c = pow(c, vec3(1.0 / 2.2));
        c = mix(c, c * c * (3.0 - 2.0 * c), 0.22);
        float dust = fract(52.9829189 * fract(dot(gl_FragCoord.xy + fract(u_lens.w * 7.31) * 61.0, vec2(0.06711056, 0.00583715))));
        gl_FragColor = vec4(c + (dust - 0.5) / 160.0, 1.0);
    }
}
