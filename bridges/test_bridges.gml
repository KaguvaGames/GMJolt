// The self-test of the bridges, for the copy of the demo that tools/with_bridges.py makes

function jt_bridges()
{
    var _g = jt_world(), _w = _g.world;
    // ---- GMVoxel: ground of 3 blocks over 2 x 2 chunks
    var _v = voxel_world_create(16, 16);
    jt_ok(_v > 0, "blocks");
    for (var _cx = 0; _cx < 2; _cx++) for (var _cy = 0; _cy < 2; _cy++) voxel_chunk_create(_v, _cx, _cy, 0);
    for (var _x = 0; _x < 32; _x++) for (var _y = 0; _y < 32; _y++) for (var _z = 0; _z < 3; _z++) voxel_set(_v, _x, _y, _z, 1);
    voxel_set(_v, 5, 5, 3, 2); // water: not solid
    var _blocks = new JoltVoxels(_w, _v, 16, 16);
    _blocks.solid(2, false);
    for (var _cx = 0; _cx < 2; _cx++) for (var _cy = 0; _cy < 2; _cy++) _blocks.chunk(_cx, _cy, 0);
    var _box = jt_dynamic(_g, 16, 16, 5); // over the corner where the four chunks meet
    jt_run(_w, 120);
    jt_near(jolt_body_get(_box, JoltBodyParam.Z), 3.5, 0.03, "a box lies on blocks");
    var _hit = jolt_raycast(_w, 5.5, 5.5, 10, 0, 0, -10, -1, 0, 0);
    jt_ok(_hit != undefined && abs(_hit.z - 3) < 0.01, "a ray goes through water to the ground");
    for (var _x = 14; _x < 18; _x++) for (var _y = 14; _y < 18; _y++) { voxel_set(_v, _x, _y, 2, 0); _blocks.block(_x, _y, 2); }
    jt_run(_w, 120);
    jt_near(jolt_body_get(_box, JoltBodyParam.Z), 2.5, 0.03, "dug away, it falls by one block");
    _blocks.destroy();
    voxel_world_destroy(_v);
    // ---- GMTerrain: a slope with a hole
    var _t = terrain_create(64, 64, 1, 1, 32), _f = jolt_buffer_create(65 * 65 * 4);
    for (var _y = 0; _y < 65; _y++) for (var _x = 0; _x < 65; _x++) buffer_poke(_f, (_y * 65 + _x) * 4, buffer_f32, _x * 0.5);
    jt_ok(_t > 0 && terrain_write_heights(_t, 0, 0, 65, 65, _f, 0) >= 0, "land");
    for (var _i = 0; _i < 16; _i++) buffer_poke(_f, _i, buffer_u8, 1);
    jt_near(terrain_write_holes(_t, 30, 30, 4, 4, _f, 0), 0, 0, "holes");
    jt_ok(terrain_is_hole(_t, 31.5, 31.5), "a hole");
    var _land = jolt_body_create_terrain(_w, _t, 100, 200, 10);
    jt_ok(_land > 0, "a body of it");
    _hit = jolt_raycast(_w, 120.3, 210.6, 100, 0, 0, -100, -1, 0, 0);
    jt_ok(_hit != undefined && _hit.body == _land && abs(_hit.z - 20.15) < 0.02, $"its height: {_hit}");
    _hit = jolt_raycast(_w, 132, 232, 100, 0, 0, -95, -1, 0, 0);
    jt_ok(_hit == undefined, $"its hole: {_hit}");
    for (var _i = 0; _i < 25; _i++) buffer_poke(_f, _i * 4, buffer_f32, 20);
    terrain_write_heights(_t, 10, 10, 5, 5, _f, 0);
    jt_code(jolt_body_update_terrain(_land, _t, 10, 10, 5, 5), 0, "a brush");
    _hit = jolt_raycast(_w, 112, 212, 100, 0, 0, -100, -1, 0, 0);
    jt_ok(_hit != undefined && abs(_hit.z - 30) < 0.08, $"its new height: {_hit}");
    buffer_delete(_f);
    terrain_destroy(_t);
    // ---- GMglTF: a fox as triangles and as a convex shape
    var _m = gltf_load_included("models/fox.glb", GltfAxes.ZUpLeftHanded, GltfLoad.NoImages);
    jt_ok(_m > 0, $"a model: {_m}");
    var _mesh = jolt_shape_from_gltf(_m), _hull = jolt_shape_from_gltf(_m, true);
    jt_ok(_mesh > 0 && jolt_shape_get(_mesh, JoltShapeParam.Triangles) > 100, "its triangles");
    var _a = jolt_shape_get_bounds(_mesh), _b = jolt_shape_get_bounds(_hull);
    jt_ok(_hull > 0 && abs(_a.x1 - _b.x1) < 1 && abs(_a.z2 - _b.z2) < 1 && _a.z2 - _a.z1 > 10, $"the same size: {_a}, {_b}");
    jt_ok(jolt_shape_from_gltf(_m, false, "no such node") == 0, "no such node");
    gltf_destroy(_m);
    _g.done();
    jolt_destroy_all();
}
