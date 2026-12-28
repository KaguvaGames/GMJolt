// The showcase of the demo. Same start as shd_jolt: up to 32 copies of a model in one draw call, each with its own matrix from jolt_world_write_matrices
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;        // alpha: number of the copy
attribute vec2 in_TextureCoord;

uniform vec4 u_matrices[128];    // 32 matrices of 4
uniform vec4 u_colors[32];       // red, green, blue, pattern
uniform float u_last;            // 31, or 0 for a single model
uniform vec4 u_light[4];         // the world -> place in the shadow map and depth
uniform float u_shadow;          // -1: drawing the shadow map. 0: no shadows. 1: shadows

varying vec4 v_color;
varying vec2 v_uv;
varying vec3 v_normal;
varying vec3 v_place;            // in the model, or in the world for the grid
varying vec3 v_world;
varying vec4 v_light;            // place in the shadow map, depth (less than 0: no shadows); distance to the camera, less than 0: drawing the map

void main()
{
    int i = int(min(floor(in_Colour.a * 255.0 + 0.5), u_last));
    vec4 a = u_matrices[i * 4], b = u_matrices[i * 4 + 1], c = u_matrices[i * 4 + 2], d = u_matrices[i * 4 + 3];
    vec3 world = in_Position.x * a.xyz + in_Position.y * b.xyz + in_Position.z * c.xyz + d.xyz;
    v_normal = in_Normal.x * a.xyz + in_Normal.y * b.xyz + in_Normal.z * c.xyz;
    v_color = u_colors[i];
    v_color.rgb *= in_Colour.rgb;
    v_place = in_Position;
    v_world = world;
    v_uv = in_TextureCoord;

    vec4 p = vec4(world, 1.0);
    v_light.xyz = (world.x * u_light[0] + world.y * u_light[1] + world.z * u_light[2] + u_light[3]).xyz;
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * p;
    v_light.w = u_shadow < 0.0 ? -1.0 : length((gm_Matrices[MATRIX_WORLD_VIEW] * p).xyz);
    if (u_shadow == 0.0) v_light.z = -1000.0;
}
