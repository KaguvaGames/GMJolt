// The toy workshop of the demo. Same start as shd_jolt: up to 32 copies of a model in one draw call. The texture coordinate of a
// model says what a triangle is made of (x) and how it takes colour and grain (y: 1 the copy's colour, + 2 x the axis of the wood)
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;        // alpha: number of the copy
attribute vec2 in_TextureCoord;

uniform vec4 u_matrices[128];    // 32 matrices of 4
uniform vec4 u_colors[32];       // red, green, blue, a number that makes every piece of wood another one
uniform float u_last;            // 31, or 0 for a single model
uniform vec4 u_light[4];         // the world -> place in the shadow map and depth
uniform float u_soft;            // 0, or 1 for soft bodies: the texture coordinate is a real one

varying vec4 v_color;
varying vec2 v_uv;
varying vec3 v_normal;
varying vec3 v_place;
varying vec3 v_world;
varying vec3 v_light;

void main()
{
    int i = int(min(floor(in_Colour.a * 255.0 + 0.5), u_last));
    vec4 a = u_matrices[i * 4], b = u_matrices[i * 4 + 1], c = u_matrices[i * 4 + 2], d = u_matrices[i * 4 + 3];
    vec3 world = in_Position.x * a.xyz + in_Position.y * b.xyz + in_Position.z * c.xyz + d.xyz;
    v_normal = in_Normal.x * a.xyz + in_Normal.y * b.xyz + in_Normal.z * c.xyz;
    float tint = u_soft > 0.5 ? 1.0 : mod(floor(in_TextureCoord.y + 0.5), 2.0), axis = floor(in_TextureCoord.y * 0.5 + 0.01);
    v_color = vec4(mix(in_Colour.rgb, in_Colour.rgb * u_colors[i].rgb, tint), u_colors[i].a);
    v_place = u_soft > 0.5 || axis < 0.5 ? in_Position : (axis < 1.5 ? in_Position.yzx : in_Position.zxy);
    v_world = world;
    v_uv = in_TextureCoord;
    v_light = (world.x * u_light[0] + world.y * u_light[1] + world.z * u_light[2] + u_light[3]).xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(world, 1.0);
}
