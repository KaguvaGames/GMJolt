// The autotest: calls every function of GMJolt from GML and checks what it did. The engine itself is tested much harder by
// tests/core_test.cpp; this is about everything between a game and the engine, on every platform, and about the same
// results everywhere. Parts that need several frames return a function, which is called every frame until it returns true.

function jt_start()
{
    global.jt_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, wait: undefined, parts: [], shared: {} };
    var _p = global.jt_state.parts;
    array_push(_p, ["general", jt_general], ["worlds", jt_worlds], ["shapes", jt_shapes], ["meshes and height fields", jt_meshes], ["bodies", jt_bodies]);
    array_push(_p, ["angles", jt_angles], ["forces", jt_forces], ["events", jt_events], ["callback", jt_callback], ["questions", jt_queries], ["constraints", jt_constraints]);
    array_push(_p, ["characters", jt_characters], ["vehicles", jt_vehicles], ["ragdolls", jt_ragdolls], ["soft bodies", jt_soft], ["states", jt_states]);
    array_push(_p, ["pictures", jt_pictures], ["drawing", jt_drawing], ["helpers", jt_helpers], ["the same everywhere", jt_same], ["shutdown", jt_shutdown]);
}

/// Call every frame until global.jt_state.done
function jt_step()
{
    var _t = global.jt_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (_t.frames < 1800) return;
            jt_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) jt_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    _t.frames = 0;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "end";
        _t.done = true;
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}

function jt_log(_line) { array_push(global.jt_state.lines, _line); show_debug_message("JT: " + _line); }

function jt_ok(_good, _what)
{
    if (_good) { global.jt_state.passed++; return true; }
    global.jt_state.failed++;
    if (global.jt_state.failed - global.jt_state.bad <= 12) jt_log($"  FAILED {global.jt_state.part}: {_what}   [{jolt_last_error()}]");
    return false;
}
function jt_near(_value, _expected, _error, _what) { return jt_ok(is_numeric(_value) && abs(_value - _expected) <= _error, $"{_what}: {_value}, expected {_expected}"); }
/// Expects a JoltError as the return value, and the same from jolt_last_error_code, with a text
function jt_code(_code, _expected, _what) { return jt_ok(_code == _expected && jolt_last_error_code() == _expected && (jolt_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }
/// Expects the number 0 and this error
function jt_none(_value, _expected, _what) { return jt_ok(_value == 0 && jolt_last_error_code() == _expected && jolt_last_error() != "", $"{_what}: {_value}, {jolt_last_error_code()}, expected {_expected}"); }
/// A vector or transform
function jt_at(_v, _x, _y, _z, _error, _what) { return jt_ok(_v != undefined && abs(_v.x - _x) <= _error && abs(_v.y - _y) <= _error && abs(_v.z - _z) <= _error, $"{_what}: {_v}, expected {_x}, {_y}, {_z}"); }

/// A world with a floor whose top is z = 0
function jt_world()
{
    var _w = jolt_world_create(0, 0, -9.81), _s = jolt_shape_create_box(200, 200, 2, -1);
    var _floor = jolt_body_create(_w, _s, JoltBody.Static, 0, 0, -1, 0, 0, 0), _box = jolt_shape_create_box(1, 1, 1, -1);
    jolt_shape_destroy(_s);
    return { world: _w, ground: _floor, box: _box, done: function() { jolt_world_destroy(world); jolt_shape_destroy(box); } };
}
function jt_run(_world, _steps) { repeat (_steps) jolt_world_step(_world, 1 / 60); }
function jt_dynamic(_g, _x, _y, _z) { return jolt_body_create(_g.world, _g.box, JoltBody.Dynamic, _x, _y, _z, 0, 0, 0); }

// ---------------------------------------------------------------------------------------------------------------------
function jt_general()
{
    jt_log(jolt_get_version());
    jt_ok(string_pos("GMJolt 1.", jolt_get_version()) == 1 && string_pos("5.7.0", jolt_get_version()) > 0, "version");
    jt_ok(jolt_is_ready(), "ready");
    jolt_destroy_all();
    jt_near(jolt_get_units(), 1, 0, "units");
    jt_code(jolt_set_units(-1), JoltError.InvalidArgument, "units below 0");
    jt_code(jolt_set_units(50), JoltError.Ok, "units");
    var _s = jolt_shape_create_box(50, 50, 50, -1);
    jt_near(jolt_shape_get(_s, JoltShapeParam.Mass), 1000, 1, "a box of 50 units is a cubic metre of water");
    jt_code(jolt_set_units(1), JoltError.Busy, "units while there is a shape");
    jt_ok(jolt_is_valid(_s) && jolt_handle_kind(_s) == JoltKind.Shape, "a shape is valid");
    jolt_destroy_all();
    jt_ok(!jolt_is_valid(_s) && jolt_handle_kind(_s) == JoltKind.None, "not any more");
    jt_code(jolt_set_units(1), JoltError.Ok, "units back");
    jt_code(jolt_shape_destroy(_s), JoltError.InvalidHandle, "destroyed twice");
    jt_ok(jolt_set_threads(2) == 0 && jolt_get_threads() <= 2, "2 threads");
    jt_code(jolt_set_threads(0), JoltError.InvalidArgument, "0 threads");
    jolt_set_threads(-1);
    jt_ok(jolt_get_threads() >= 1, "threads");
    jt_log($"{jolt_get_threads()} threads");
}

function jt_worlds()
{
    var _w = jolt_world_create(1, 2, -3);
    jt_ok(_w > 0 && jolt_handle_kind(_w) == JoltKind.World, "a world");
    jt_near(jolt_world_get(_w, JoltWorldParam.GravityY), 2, 0.0001, "gravity y");
    jt_near(jolt_world_get(_w, JoltWorldParam.MaxBodies), 4096, 0, "bodies");
    jt_code(jolt_world_set(_w, JoltWorldParam.GravityZ, -9.81), 0, "gravity z");
    jt_code(jolt_world_set(_w, JoltWorldParam.Steps, 1), JoltError.NotSupported, "read only");
    jt_code(jolt_world_set(_w, 999, 1), JoltError.InvalidArgument, "no such parameter");
    jt_code(jolt_world_destroy(_w), 0, "destroy");
    jt_none(jolt_world_get(_w, 0), JoltError.InvalidHandle, "get of a destroyed one");

    _w = jolt_world_create_def({ gravity_z: -20, max_bodies: 100, step_rate: 120, max_contacts: 500 });
    jt_near(jolt_world_get(_w, JoltWorldParam.GravityZ), -20, 0.0001, "def: gravity");
    jt_near(jolt_world_get(_w, JoltWorldParam.StepRate), 120, 0, "def: step rate");
    jt_near(jolt_world_get(_w, JoltWorldParam.MaxBodies), 100, 0, "def: bodies");
    jt_near(jolt_world_update(_w, 1 / 60), 2, 0, "two steps of 1/120");
    jt_near(jolt_world_update_begin(_w, 1 / 60), 2, 0, "begin");
    jt_code(jolt_world_update_step(_w), 0, "step");
    jt_code(jolt_world_update_step(_w), 0, "step");
    jt_code(jolt_world_update_step(_w), JoltError.Busy, "one step too many");
    jt_near(jolt_world_get(_w, JoltWorldParam.Steps), 4, 0, "steps");
    jt_near(jolt_world_get(_w, JoltWorldParam.Time), 4 / 120, 0.00001, "time");
    jolt_world_destroy(_w);
    _w = jolt_world_create_def({});
    jt_near(jolt_world_get(_w, JoltWorldParam.GravityZ), -9.81, 0.0001, "an empty def");
    var _s = jolt_shape_create_sphere(1), _b = jolt_body_create(_w, _s, JoltBody.Dynamic, 5, 6, 7, 0, 0, 0);
    jt_code(jolt_world_optimize(_w), 0, "optimize");
    var _r = jolt_world_get_bounds(_w);
    jt_ok(_r != undefined && abs(_r.x1 - 4) < 0.1 && abs(_r.y2 - 7) < 0.1 && abs(_r.z2 - 8) < 0.1, $"bounds {_r}");
    jt_near(jolt_world_explode(_w, 5, 6, 6, 4, 10, 0, -1), 1, 0, "one body pushed");
    jt_near(jolt_body_get(_b, JoltBodyParam.VelocityZ), 7.5, 0.5, "upwards");
    jt_ok(string_length(jolt_world_hash(_w)) == 16, $"hash {jolt_world_hash(_w)}");
    jolt_world_destroy(_w);
    jolt_shape_destroy(_s);
}

function jt_shapes()
{
    var _all = [jolt_shape_create_box(1, 2, 3, -1), jolt_shape_create_sphere(0.5), jolt_shape_create_capsule(0.3, 1.8, 2), jolt_shape_create_tapered_capsule(0.4, 0.2, 2, 0),
        jolt_shape_create_cylinder(0.5, 2, 1), jolt_shape_create_tapered_cylinder(0.5, 0, 1, 2), jolt_shape_create_hull_array([0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1])];
    var _types = [JoltShape.Box, JoltShape.Sphere, JoltShape.Capsule, JoltShape.TaperedCapsule, JoltShape.Cylinder, JoltShape.TaperedCylinder, JoltShape.Hull];
    var _sizes = [[1, 2, 3], [1, 1, 1], [0.6, 0.6, 1.8], [2, 0.8, 0.8], [1, 2, 1], [1, 1, 1], [1, 1, 1]], _volumes = [6, 4 / 3 * pi / 8, undefined, undefined, pi / 2, pi / 12, 1 / 6];
    for (var _i = 0; _i < 7; _i++)
    {
        var _s = _all[_i], _b = jolt_shape_get_bounds(_s), _z = _sizes[_i];
        jt_ok(_s > 0 && jolt_shape_get(_s, JoltShapeParam.Type) == _types[_i], $"type of shape {_i}");
        jt_ok(_b != undefined && abs(_b.x2 - _b.x1 - _z[0]) < 0.03 && abs(_b.y2 - _b.y1 - _z[1]) < 0.03 && abs(_b.z2 - _b.z1 - _z[2]) < 0.03, $"size of shape {_i}: {_b}");
        if (_volumes[_i] != undefined) jt_near(jolt_shape_get(_s, JoltShapeParam.Volume), _volumes[_i], _volumes[_i] * 0.03, $"volume of shape {_i}");
        // its picture: triangles that look outwards, and enclose the same volume
        var _n = jolt_shape_count_vertices(_s), _m = jolt_buffer_create(max(1, _n) * 36), _volume = 0, _out = true;
        jt_ok(_n > 0 && _n mod 3 == 0 && jolt_shape_write_mesh(_s, _m, 0) == _n, $"{_n} vertices of shape {_i}");
        for (var _k = 0; _k < _n; _k += 3)
        {
            var _o = _k * 36, _p = array_create(9);
            for (var _j = 0; _j < 9; _j++) _p[_j] = buffer_peek(_m, _o + (_j div 3) * 36 + (_j mod 3) * 4, buffer_f32);
            var _cx = (_p[4] - _p[1]) * (_p[8] - _p[2]) - (_p[5] - _p[2]) * (_p[7] - _p[1]), _cy = (_p[5] - _p[2]) * (_p[6] - _p[0]) - (_p[3] - _p[0]) * (_p[8] - _p[2]), _cz = (_p[3] - _p[0]) * (_p[7] - _p[1]) - (_p[4] - _p[1]) * (_p[6] - _p[0]);
            _volume += (_p[0] * _cx + _p[1] * _cy + _p[2] * _cz) / 6;
            if (_cx * buffer_peek(_m, _o + 12, buffer_f32) + _cy * buffer_peek(_m, _o + 16, buffer_f32) + _cz * buffer_peek(_m, _o + 20, buffer_f32) < 0) _out = false;
        }
        jt_ok(_out, $"normals of shape {_i}");
        jt_near(_volume, jolt_shape_get(_s, JoltShapeParam.Volume), _volume * 0.2, $"volume of the picture of shape {_i}");
        jt_near(buffer_peek(_m, 24, buffer_u32), 4294967295, 0, "white");
        buffer_delete(_m);
        // saved and loaded
        var _size = jolt_shape_count_bytes(_s), _f = jolt_buffer_create(_size + 5);
        jt_near(jolt_shape_write(_s, _f, 5), _size, 0, "bytes written");
        var _again = jolt_shape_read(_f, 5, _size), _c = jolt_shape_get_bounds(_again);
        jt_ok(_again > 0 && _c.x2 == _b.x2 && _c.z1 == _b.z1, $"shape {_i} loaded");
        buffer_poke(_f, 5 + _size - 3, buffer_u8, buffer_peek(_f, 5 + _size - 3, buffer_u8) ^ 255);
        jt_none(jolt_shape_read(_f, 5, _size), JoltError.InvalidData, "damaged bytes");
        buffer_delete(_f);
        jolt_shape_destroy(_again);
    }
    jt_code(jolt_shape_set(_all[0], JoltShapeParam.Density, 100), 0, "density");
    jt_near(jolt_shape_get(_all[0], JoltShapeParam.Mass), 600, 0.1, "mass");
    jt_near(jolt_shape_get(_all[0], JoltShapeParam.InnerRadius), 0.5, 0.001, "inner radius");
    var _plane = jolt_shape_create_plane(0, 0, 1, 2, 50);
    jt_ok(_plane > 0 && jolt_shape_get(_plane, JoltShapeParam.Type) == JoltShape.Plane, "plane");
    // made of others
    var _moved = jolt_shape_create_moved(_all[0], 1, 0, 0, 0, 0, 90), _b = jolt_shape_get_bounds(_moved);
    jt_ok(abs(_b.x1 - 0) < 0.001 && abs(_b.x2 - 2) < 0.001 && abs(_b.y2 - 0.5) < 0.001, $"moved and turned: {_b}");
    _b = jolt_shape_get_bounds(jolt_shape_create_scaled(_all[0], 2, 1, 0.5));
    jt_ok(abs(_b.x2 - 1) < 0.001 && abs(_b.z2 - 0.75) < 0.001, $"scaled: {_b}");
    jt_none(jolt_shape_create_scaled(_all[1], 2, 1, 1), JoltError.InvalidArgument, "a ball can't be flat");
    var _compound = jolt_shape_create_compound();
    jt_near(jolt_shape_compound_add(_compound, _all[0], 0, 0, 0, 0, 0, 0, 5), 0, 0, "part 0");
    jt_near(jolt_shape_compound_add(_compound, _all[1], 0, 0, 2, 0, 0, 0, 6), 1, 0, "part 1");
    jt_near(jolt_shape_get(_compound, JoltShapeParam.Parts), 2, 0, "parts");
    jt_near(jolt_shape_get_bounds(_compound).z2, 2.5, 0.001, "bounds of a compound");
    var _low = jolt_shape_create_centered(_all[0], 0, 0, -1), _g = jt_world();
    var _d = jolt_body_create(_g.world, _low, JoltBody.Dynamic, 0, 0, 5, 0, 0, 0);
    jt_at(jolt_body_get_center(_d), 0, 0, 4, 0.001, "a lower centre of mass");
    jt_none(jolt_body_create(_g.world, _plane, JoltBody.Dynamic, 0, 0, 0, 0, 0, 0), JoltError.InvalidArgument, "a plane that moves");
    jt_none(jolt_shape_create_box(1, 0, 1, -1), JoltError.InvalidArgument, "a flat box");
    _g.done();
    jolt_destroy_all();
}

function jt_meshes()
{
    // two triangles, with indices and without
    var _v = jolt_points([0, 0, 1, 4, 0, 1, 0, 4, 1, 4, 4, 1]), _i = buffer_create(12, buffer_fixed, 2);
    var _list = [0, 1, 2, 1, 3, 2];
    for (var _k = 0; _k < 6; _k++) buffer_write(_i, buffer_u16, _list[_k]);
    var _mesh = jolt_shape_create_mesh(_v, 0, 12, 4, _i, 0, 6, JoltIndex.U16), _g = jt_world();
    jt_ok(_mesh > 0 && jolt_shape_get(_mesh, JoltShapeParam.Triangles) == 2, "mesh");
    buffer_poke(_i, 4, buffer_u16, 9);
    jt_none(jolt_shape_create_mesh(_v, 0, 12, 4, _i, 0, 6, JoltIndex.U16), JoltError.InvalidData, "an index too large");
    buffer_delete(_i);
    jolt_body_create(_g.world, _mesh, JoltBody.Static, 0, 0, 0, 0, 0, 0);
    var _b = jt_dynamic(_g, 1.5, 1.5, 3);
    jt_run(_g.world, 120);
    jt_near(jolt_body_get(_b, JoltBodyParam.Z), 1.5, 0.05, "a box on a mesh");
    var _h = jolt_raycast(_g.world, 3.5, 3.5, 5, 0, 0, -10, -1, 0, 0);
    jt_ok(_h != undefined && _h.triangle == 1 && abs(_h.z - 1) < 0.001 && abs(_h.nz - 1) < 0.001, $"ray on triangle 1: {_h}");

    // from a vertex buffer, both ways round
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_colour();
    var _format = vertex_format_end(), _buffer = vertex_create_buffer(), _corners = [[0, 0], [2, 0], [0, 2]];
    vertex_begin(_buffer, _format);
    for (var _k = 0; _k < 3; _k++) { vertex_position_3d(_buffer, _corners[_k][0], _corners[_k][1], 7); vertex_colour(_buffer, c_white, 1); }
    vertex_end(_buffer);
    for (var _flip = 0; _flip < 2; _flip++)
    {
        var _shape = jolt_shape_create_mesh_vbuff(_buffer, 16, 0, _flip == 1), _body = jolt_body_create(_g.world, _shape, JoltBody.Static, 20, 0, 0, 0, 0, 0);
        jt_ok(_shape > 0, "mesh from a vertex buffer");
        jt_ok((jolt_raycast(_g.world, 20.5, 0.5, 9, 0, 0, -4, -1, 0, 0) != undefined) == (_flip == 0), $"seen from above, flip {_flip}");
        jt_ok((jolt_raycast(_g.world, 20.5, 0.5, 4, 0, 0, 4, -1, 0, 0) != undefined) == (_flip == 1), $"seen from below, flip {_flip}");
        jolt_body_destroy(_body);
    }
    vertex_delete_buffer(_buffer);
    vertex_format_delete(_format);
    jt_ok(jolt_shape_get(jolt_shape_create_hull(jolt_points([0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1]), 0, 0, 5), JoltShapeParam.Type) == JoltShape.Hull, "hull of points");

    // blocks: 4 x 3 x 2, one of them is water
    var _blocks = buffer_create(24, buffer_fixed, 1), _solid = buffer_create(4, buffer_fixed, 1);
    for (var _k = 0; _k < 24; _k++) buffer_write(_blocks, buffer_u8, _k == 23 ? 3 : 1);
    buffer_write(_solid, buffer_u32, $00010100); // 1 and 2 are solid, 0 and 3 are not
    var _land = jolt_shape_create_blocks(_blocks, 0, JoltHeights.U8, 4, 3, 2, 0, 0.5, _solid, 4);
    jt_ok(_land > 0 && jolt_shape_get_bounds(_land).x2 == 2 && jolt_shape_get_bounds(_land).z2 == 1, "blocks");
    jolt_body_create(_g.world, _land, JoltBody.Static, -20, 0, 0, 0, 0, 0);
    _h = jolt_raycast(_g.world, -18.25, 1.25, 5, 0, 0, -10, -1, 0, 0);
    var _h2 = jolt_raycast(_g.world, -19.75, 1.25, 5, 0, 0, -10, -1, 0, 0);
    jt_ok(_h != undefined && abs(_h.z - 0.5) < 0.001 && _h2 != undefined && abs(_h2.z - 1) < 0.001, "water lets a ray through");
    buffer_delete(_blocks);
    buffer_delete(_solid);

    // heights: 9 x 5 corners, 2 units apart, one hole
    var _n = 45, _types = [JoltHeights.F32, JoltHeights.U16, JoltHeights.U8, JoltHeights.S16], _kinds = [buffer_f32, buffer_u16, buffer_u8, buffer_s16];
    for (var _t = 0; _t < 4; _t++)
    {
        var _heights = buffer_create(_n * 4, buffer_grow, 1);
        for (var _y = 0; _y < 5; _y++) for (var _x = 0; _x < 9; _x++) buffer_write(_heights, _kinds[_t], _x == 8 && _y == 4 ? 99 : _x * 3 + _y * 5);
        var _field = jolt_shape_create_heightfield(_heights, 0, _types[_t], 9, 5, 2, 0.1, 99);
        jt_ok(_field > 0 && jolt_shape_get(_field, JoltShapeParam.Type) == JoltShape.HeightField, $"height field {_t}");
        jt_near(jolt_shape_heightfield_get(_field, 5, 3), 2.5 * 0.3 + 1.5 * 0.5, 0.005, "height between corners");
        jt_ok(is_nan(jolt_shape_heightfield_get(_field, 15.9, 7.9)), "over the hole");
        var _r = jolt_shape_get_bounds(_field);
        jt_ok(abs(_r.x1) < 0.001 && abs(_r.x2 - 16) < 0.001 && abs(_r.y1) < 0.001 && abs(_r.y2 - 8) < 0.001, $"bounds of a height field: {_r}");
        if (_t == 0)
        {
            jolt_body_create(_g.world, _field, JoltBody.Static, 40, 0, 0, 0, 0, 0);
            _h = jolt_raycast(_g.world, 45, 3, 9, 0, 0, -9, -1, 0, 0);
            jt_ok(_h != undefined && abs(_h.z - 1.5) < 0.005 && _h.nz > 0.9 && _h.nx < 0 && _h.ny < 0, $"ray on the hills: {_h}");
            jt_code(jolt_shape_heightfield_set(_field, 2, 1, 2, 2, jolt_points([0.5, 0.5, 0.5, 0.5]), 0), 0, "a flat place");
            jt_near(jolt_shape_heightfield_get(_field, 5, 3), 0.5, 0.02, "flat now");
            jt_code(jolt_shape_heightfield_set(_field, 8, 4, 2, 2, jolt_points([0, 0, 0, 0]), 0), JoltError.InvalidArgument, "outside");
        }
        buffer_delete(_heights);
    }
    _g.done();
    jolt_destroy_all();
}

function jt_bodies()
{
    var _g = jt_world(), _w = _g.world, _b = jt_dynamic(_g, 0, 0, 5);
    jt_ok(jolt_handle_kind(_b) == JoltKind.Body && jolt_body_get(_b, JoltBodyParam.Type) == JoltBody.Dynamic, "a body");
    jt_near(jolt_body_get(_b, JoltBodyParam.World), _w, 0, "its world");
    jt_near(jolt_body_get(_b, JoltBodyParam.Shape), _g.box, 0, "its shape");
    jt_run(_w, 200);
    jt_near(jolt_body_get(_b, JoltBodyParam.Z), 0.5, 0.03, "it lies on the floor");
    jt_near(jolt_body_get(_b, JoltBodyParam.Awake), 0, 0, "asleep");
    jt_code(jolt_world_wake(_w, -1, -1, 0, 1, 1, 1), 0, "wake");
    jt_near(jolt_body_get(_b, JoltBodyParam.Awake), 1, 0, "awake");
    var _r = jolt_body_get_bounds(_b);
    jt_ok(_r != undefined && abs(_r.x2 - 0.5) < 0.1 && abs(_r.z1) < 0.1, $"bounds {_r}");
    jt_code(jolt_body_set_position(_b, 1, 2, 3), 0, "position");
    jt_code(jolt_body_set_rotation(_b, 0, 0, 90), 0, "rotation");
    jt_at(jolt_body_get_transform(_b), 1, 2, 3, 0.0001, "transform");
    jt_at(jolt_body_to_world(_b, 1, 0, 0), 1, 1, 3, 0.0001, "to the world");
    jt_at(jolt_body_to_local(_b, 1, 1, 3), 1, 0, 0, 0.0001, "to the body");
    jt_code(jolt_body_set_quaternion(_b, 0, 0, 0, 1), 0, "quaternion");
    jt_near(jolt_body_get_transform(_b).rz, 0, 0.0001, "turned back");
    jt_code(jolt_body_set_quaternion(_b, 0, 0, 0, 0), JoltError.InvalidArgument, "quaternion of nothing");

    // everything a definition can say
    var _d = jolt_body_create_def(_w, { shape: _g.box, type: JoltBody.Dynamic, x: 10, y: 20, z: 30, qz: 0.70710678, qw: 0.70710678, velocity_x: 1, velocity_y: 2, velocity_z: 3, turn_x: 4, turn_y: 5, turn_z: 6, user: 123456,
        slot: 7, layer: 4, mask: 5, group: 2, sensor: true, events: 3, friction: 0.1, bounce: 0.2, mass: 50, gravity_scale: 0.3, linear_damping: 0.4, angular_damping: 0.6, bullet: true, allow_sleep: false, internal_edges: true });
    var _want = [[JoltBodyParam.X, 10], [JoltBodyParam.Y, 20], [JoltBodyParam.Z, 30], [JoltBodyParam.VelocityX, 1], [JoltBodyParam.VelocityY, 2], [JoltBodyParam.VelocityZ, 3], [JoltBodyParam.TurnX, 4], [JoltBodyParam.TurnY, 5],
        [JoltBodyParam.TurnZ, 6], [JoltBodyParam.User, 123456], [JoltBodyParam.Slot, 7], [JoltBodyParam.Layer, 4], [JoltBodyParam.Mask, 5], [JoltBodyParam.Group, 2], [JoltBodyParam.Sensor, 1], [JoltBodyParam.Events, 3],
        [JoltBodyParam.Friction, 0.1], [JoltBodyParam.Bounce, 0.2], [JoltBodyParam.Mass, 50], [JoltBodyParam.GravityScale, 0.3], [JoltBodyParam.LinearDamping, 0.4], [JoltBodyParam.AngularDamping, 0.6], [JoltBodyParam.Bullet, 1],
        [JoltBodyParam.AllowSleep, 0], [JoltBodyParam.InternalEdges, 1]];
    for (var _i = 0; _i < array_length(_want); _i++) jt_near(jolt_body_get(_d, _want[_i][0]), _want[_i][1], 0.0001, $"JoltBodyParam {_want[_i][0]} of a definition");
    jt_near(jolt_body_get_transform(_d).rz, -90, 0.01, "quaternion of a definition");
    jt_near(jolt_body_get(jolt_body_create_def(_w, { shape: _g.box, rx: 30, asleep: true }), JoltBodyParam.Awake), 0, 0, "made asleep");
    jt_none(jolt_body_create_def(_w, { x: 1 }), JoltError.InvalidHandle, "a definition without a shape");
    // set and get
    for (var _p = JoltBodyParam.Friction; _p <= JoltBodyParam.Gyroscopic; _p++)
    {
        jt_code(jolt_body_set(_d, _p, 1), 0, $"set {_p}");
        jt_near(jolt_body_get(_d, _p), 1, 0.0001, $"get {_p}");
        if (_p >= JoltBodyParam.LockX && _p <= JoltBodyParam.LockTurnZ) jolt_body_set(_d, _p, 0); // one at least must stay free
    }
    jt_code(jolt_body_set(_d, JoltBodyParam.Speed, 1), JoltError.NotSupported, "read only");
    jt_code(jolt_body_destroy(_d), 0, "destroy");

    // many in one call
    var _places = jolt_buffer_create(50 * 24), _handles = jolt_buffer_create(50 * 8);
    for (var _i = 0; _i < 50; _i++) { buffer_poke(_places, _i * 24, buffer_f32, _i * 2 - 50); buffer_poke(_places, _i * 24 + 4, buffer_f32, 40); buffer_poke(_places, _i * 24 + 8, buffer_f32, 2); buffer_poke(_places, _i * 24 + 20, buffer_f32, _i); }
    jt_near(jolt_body_create_many(_w, _g.box, JoltBody.Dynamic, _places, 0, 50, 100, _handles, 0), 50, 0, "50 bodies");
    var _h = buffer_peek(_handles, 20 * 8, buffer_f64), _t = jolt_body_get_transform(_h);
    jt_at(_t, -10, 40, 2, 0.0001, "number 20");
    jt_near(_t.rz, 20, 0.001, "turned");
    jt_near(jolt_body_get(_h, JoltBodyParam.Slot), 120, 0, "slot 120");
    buffer_delete(_places);
    buffer_delete(_handles);

    // a lift carries a box
    var _plate = jolt_shape_create_box(4, 4, 0.5, -1), _lift = jolt_body_create(_w, _plate, JoltBody.Kinematic, 20, 20, 0.25, 0, 0, 0), _load = jt_dynamic(_g, 20, 20, 1.05);
    for (var _i = 1; _i <= 60; _i++) { jolt_body_move_to(_lift, 20, 20, 0.25 + _i / 30, 0, 0, _i, 1 / 60); jolt_world_step(_w, 1 / 60); }
    jt_near(jolt_body_get(_lift, JoltBodyParam.Z), 2.25, 0.001, "the lift");
    jt_near(jolt_body_get(_load, JoltBodyParam.Z), 3, 0.06, "what lies on it");
    // pairs that pass through each other
    var _ghost = jt_dynamic(_g, 30, 0, 1);
    jt_code(jolt_body_set_collision(_ghost, _g.ground, false), 0, "no collision");
    jt_run(_w, 60);
    jt_ok(jolt_body_get(_ghost, JoltBodyParam.Z) < -1, "through the floor");
    jt_code(jolt_body_set_collision(_ghost, _g.ground, true), 0, "collision again");
    _g.done();
    jolt_destroy_all();
}

/// The three angles mean exactly what they mean in matrix_build, and the matrices are GameMaker's
function jt_angles()
{
    var _g = jt_world(), _b = jt_dynamic(_g, 0, 0, 50), _buffer = jolt_buffer_create(64), _worst = 0, _worst_back = 0, _worst_point = 0;
    jolt_body_set(_b, JoltBodyParam.Slot, 0);
    for (var _i = 0; _i < 60; _i++)
    {
        var _rx = (_i * 37) mod 360 - 180, _ry = (_i * 53) mod 178 - 89, _rz = (_i * 91) mod 360 - 180;
        if (_i >= 50) _ry = _i & 1 ? 90 : -90; // where two of the angles do the same
        jolt_body_set_position(_b, 3, -4, 50 + _i);
        jolt_body_set_rotation(_b, _rx, _ry, _rz);
        jolt_world_write_matrices(_g.world, _buffer, 0, 0, true);
        var _want = matrix_build(3, -4, 50 + _i, _rx, _ry, _rz, 1, 1, 1), _t = jolt_body_get_transform(_b), _back = matrix_build(_t.x, _t.y, _t.z, _t.rx, _t.ry, _t.rz, 1, 1, 1);
        for (var _k = 0; _k < 16; _k++)
        {
            _worst = max(_worst, abs(_want[_k] - buffer_peek(_buffer, _k * 4, buffer_f32)));
            _worst_back = max(_worst_back, abs(_want[_k] - _back[_k]));
        }
        var _p = matrix_transform_vertex(_want, 1, 2, 3), _q = jolt_body_to_world(_b, 1, 2, 3);
        _worst_point = max(_worst_point, abs(_p[0] - _q.x), abs(_p[1] - _q.y), abs(_p[2] - _q.z));
    }
    jt_ok(_worst < 0.0001, $"matrices as matrix_build makes them, worst difference {_worst}");
    jt_ok(_worst_back < 0.002, $"and the angles that come back, worst difference {_worst_back}");
    jt_ok(_worst_point < 0.0001, $"points, worst difference {_worst_point}");
    // it turns the way the angles grow
    jolt_body_set(_b, JoltBodyParam.AngularDamping, 0);
    var _names = ["rx", "ry", "rz"];
    for (var _i = 0; _i < 3; _i++)
    {
        jolt_body_set_rotation(_b, 0, 0, 0);
        jolt_body_set_turn(_b, _i == 0 ? 60 : 0, _i == 1 ? 60 : 0, _i == 2 ? 60 : 0);
        jt_run(_g.world, 30);
        var _t = jolt_body_get_transform(_b), _angles = [_t.rx, _t.ry, _t.rz];
        jt_near(_angles[_i], 30, 0.5, $"{_names[_i]} after half a second at 60 degrees per second");
    }
    buffer_delete(_buffer);
    _g.done();
    jolt_destroy_all();
}

function jt_forces()
{
    var _g = jt_world(), _w = _g.world, _b = jt_dynamic(_g, 0, 0, 50);
    jolt_body_set(_b, JoltBodyParam.GravityScale, 0);
    jolt_body_set(_b, JoltBodyParam.LinearDamping, 0);
    jolt_body_set(_b, JoltBodyParam.AngularDamping, 0);
    jt_code(jolt_body_set_velocity(_b, 1, 2, 3), 0, "set velocity");
    jt_code(jolt_body_add_velocity(_b, 1, 0, 0), 0, "add velocity");
    jt_at(jolt_body_get_velocity(_b), 2, 2, 3, 0.0001, "velocity");
    jt_code(jolt_body_impulse(_b, -2000, -2000, -3000), 0, "impulse: 1000 kg");
    jt_at(jolt_body_get_velocity(_b), 0, 0, 0, 0.0001, "it stands");
    repeat (60) { jolt_body_force(_b, 1000, 0, 0); jolt_world_step(_w, 1 / 60); }
    jt_at(jolt_body_get_velocity(_b), 1, 0, 0, 0.001, "1000 N for a second");
    jt_code(jolt_body_set_turn(_b, 0, 0, 90), 0, "turn");
    jt_at(jolt_body_get_turn(_b), 0, 0, 90, 0.001, "turning speed");
    var _c = jolt_body_get_center(_b);
    jt_at(jolt_body_get_point_velocity(_b, _c.x + 1, _c.y, _c.z), 1, -pi / 2, 0, 0.001, "speed of a point");
    jolt_body_set_turn(_b, 0, 0, 0);
    jolt_body_set_velocity(_b, 0, 0, 0);
    jolt_body_set_rotation(_b, 0, 0, 0);
    jt_code(jolt_body_turn_impulse(_b, 0, 0, 1000 / 6), 0, "turn impulse"); // the inertia of the cube is 1000 / 6
    jt_near(jolt_body_get_turn(_b).z, radtodeg(1), 1.5, "one radian per second");
    jolt_body_set_turn(_b, 0, 0, 0);
    jolt_body_impulse_at(_b, 0, 0, 1000, _c.x + 0.5, _c.y, _c.z);
    jt_ok(jolt_body_get_turn(_b).y > 10 && abs(jolt_body_get_velocity(_b).z - 1) < 0.001, "impulse at a place");
    jolt_body_set_turn(_b, 0, 0, 0);
    jt_code(jolt_body_force_at(_b, 0, 0, 1000, _c.x + 0.5, _c.y, _c.z), 0, "force at a place");
    jt_code(jolt_body_torque(_b, 0, 0, 100), 0, "torque");
    jolt_world_step(_w, 1 / 60);
    jt_ok(jolt_body_get_turn(_b).y > 0.1 && jolt_body_get_turn(_b).z > 0.1, $"both turn it: {jolt_body_get_turn(_b)}");
    var _boat = jt_dynamic(_g, 20, 0, 3);
    jolt_body_set(_boat, JoltBodyParam.Mass, 500);
    jt_ok(!jolt_body_float(_boat, 20, 0, -5, 0, 0, 1, 2, 0.5, 0.05, 0, 0, 0, 1 / 60), "above the water");
    repeat (500) { jolt_body_float(_boat, 20, 0, 4, 0, 0, 1, 2, 0.5, 0.1, 0, 0, 0, 1 / 60); jolt_world_step(_w, 1 / 60); }
    jt_near(jolt_body_get(_boat, JoltBodyParam.Z), 4, 0.1, "it floats, half out");
    _g.done();
    jolt_destroy_all();
}

function jt_events()
{
    var _g = jt_world(), _w = _g.world, _b = jt_dynamic(_g, 0, 0, 2), _s = global.jt_state.shared;
    jolt_body_set(_b, JoltBodyParam.Events, JoltEvents.Touch);
    jolt_body_set(_b, JoltBodyParam.User, 77);
    jolt_body_set(_g.ground, JoltBodyParam.User, 66);
    _s.begun = 0;
    _s.ended = 0;
    _s.last = undefined;
    var _count = function(_e)
    {
        var _s = global.jt_state.shared;
        if (_e.kind == JoltEvent.Begin) { _s.begun++; _s.last = { a: _e.a, b: _e.b, user_a: _e.user_a, user_b: _e.user_b, z: _e.z, nz: _e.nz, hit_speed: _e.hit_speed }; }
        if (_e.kind == JoltEvent.End) _s.ended++;
    };
    repeat (90) { jolt_world_step(_w, 1 / 60); jolt_world_each_event(_w, _count); }
    jt_ok(_s.begun == 1 && _s.ended == 0, $"one begin: {_s.begun}, {_s.ended}");
    if (_s.last != undefined)
    {
        jt_ok(_s.last.a == _g.ground && _s.last.b == _b && _s.last.user_a == 66 && _s.last.user_b == 77, $"who: {_s.last}");
        jt_ok(abs(_s.last.z) < 0.1 && abs(_s.last.nz - 1) < 0.01 && abs(_s.last.hit_speed - 5.4) < 0.3, $"where and how fast: {_s.last}");
    }
    jt_ok(jolt_body_is_touching(_b, _g.ground), "touching");
    var _f = jolt_buffer_create(64);
    jt_ok(jolt_body_read_touching(_b, _f, 0) == 1 && buffer_peek(_f, 0, buffer_f64) == _g.ground, "what it touches");
    buffer_delete(_f);
    jolt_body_set_position(_b, 0, 0, 5);
    jolt_world_step(_w, 1 / 60);
    jt_near(jolt_world_count_events(_w), 1, 0, "one event");
    var _e = jolt_buffer_create(72);
    jt_ok(jolt_world_read_events(_w, _e, 0) == 1 && buffer_peek(_e, 0, buffer_s32) == JoltEvent.End && buffer_peek(_e, 16, buffer_f64) == _b, "End");
    buffer_delete(_e);
    jt_ok(!jolt_body_is_touching(_b, _g.ground), "not touching");
    _g.done();
}

/// The callback comes in the frame after
function jt_callback()
{
    var _s = global.jt_state.shared;
    _s.g = jt_world();
    _s.calls = [];
    _s.b = jt_dynamic(_s.g, 0, 0, 0.6);
    jolt_body_set(_s.b, JoltBodyParam.Events, JoltEvents.Touch);
    jolt_body_set(_s.b, JoltBodyParam.User, 5);
    jt_code(jolt_world_on_contact(_s.g.world, function(_event, _a, _b, _user_a, _user_b, _x, _y, _z, _nx, _ny, _nz, _speed)
    {
        array_push(global.jt_state.shared.calls, [_event, _a, _b, _user_a, _user_b, _x, _y, _z, _nx, _ny, _nz, _speed]);
    }), 0, "callback");
    jt_run(_s.g.world, 30);
    _s.phase = 0;
    return function()
    {
        var _s = global.jt_state.shared;
        if (array_length(_s.calls) <= _s.phase) return false;
        var _c = _s.calls[_s.phase];
        if (_s.phase == 0)
        {
            jt_ok(_c[0] == JoltEvent.Begin && _c[1] == _s.g.ground && _c[2] == _s.b && _c[4] == 5 && abs(_c[10] - 1) < 0.01 && _c[11] > 0.5, $"Begin: {_c}");
            jolt_body_destroy(_s.b);
            jolt_world_step(_s.g.world, 1 / 60);
            _s.phase = 1;
            return false;
        }
        jt_ok(_c[0] == JoltEvent.End && _c[2] == _s.b, $"End: {_c}");
        jt_code(jolt_world_on_contact(_s.g.world, undefined), 0, "no callback");
        var _b = jt_dynamic(_s.g, 0, 0, 0.6);
        jolt_body_set(_b, JoltBodyParam.Events, JoltEvents.Touch);
        jt_run(_s.g.world, 30);
        jt_near(array_length(_s.calls), 2, 0, "calls");
        _s.g.done();
        jolt_destroy_all();
        return true;
    };
}

function jt_queries()
{
    var _g = jt_world(), _w = _g.world, _ball = jolt_shape_create_sphere(1), _a = jolt_body_create(_w, _g.box, JoltBody.Static, 5, 0, 1, 0, 0, 0), _b = jolt_body_create(_w, _ball, JoltBody.Dynamic, 9, 0, 1, 0, 0, 0);
    jolt_body_set(_b, JoltBodyParam.User, 42);
    jolt_body_set(_b, JoltBodyParam.Layer, 2);
    var _h = jolt_raycast(_w, 0, 0, 1, 20, 0, 0, -1, 0, 0);
    jt_ok(_h != undefined && _h.body == _a && abs(_h.x - 4.5) < 0.001 && abs(_h.nx + 1) < 0.001 && abs(_h.distance - 4.5) < 0.001 && abs(_h.fraction - 0.225) < 0.001 && _h.triangle == -1, $"ray: {_h}");
    _h = jolt_raycast(_w, 0, 0, 1, 20, 0, 0, 2, 0, 0);
    jt_ok(_h != undefined && _h.body == _b && _h.user == 42, $"layer 2: {_h}");
    jt_ok(jolt_raycast(_w, 0, 0, 1, 0, 9, 0, -1, 0, 0) == undefined, "nothing there");
    var _f = jolt_buffer_create(56 * 8);
    jt_near(jolt_raycast_all(_w, 0, 0, 1, 20, 0, 0, -1, 0, 0, _f, 0), 2, 0, "two on the way");
    var _l = jolt_hits_to_array(_f, 2);
    jt_ok(_l[0].body == _a && _l[1].body == _b && _l[1].user == 42 && _l[0].distance < _l[1].distance, "in order");
    jt_near(jolt_raycast_all(_w, 0, 0, 1, 20, 0, 0, -1, 0, 0, _f, 56 * 7), 2, 0, "room for one");
    jt_near(array_length(jolt_hits_to_array(_f, 2, 56 * 7)), 1, 0, "one read");
    var _rays = jolt_buffer_create(24 * 3), _r = [0, 0, 1, 20, 0, 0, 0, 0, 30, 1, 0, 0, 0, 0, 5, 0, 0, -10];
    for (var _i = 0; _i < 18; _i++) buffer_poke(_rays, _i * 4, buffer_f32, _r[_i]);
    jt_near(jolt_raycast_many(_w, _rays, 0, 3, -1, 0, 0, _f, 0), 2, 0, "2 of 3 rays hit");
    _l = jolt_hits_to_array(_f, 3);
    jt_ok(_l[0].body == _a && _l[1].body == 0 && _l[2].body == _g.ground && abs(_l[2].z) < 0.001, "many rays");
    buffer_delete(_rays);
    _h = jolt_shapecast(_w, _ball, 0, 0, 1.5, 0, 0, 0, 20, 0, 0, -1, 0, 0);
    jt_ok(_h != undefined && _h.body == _a && abs(_h.distance - 3.5) < 0.03, $"shape cast: {_h}");
    jt_near(jolt_shapecast_all(_w, _ball, 0, 0, 1.5, 0, 0, 0, 20, 0, 0, -1, 0, 0, _f, 0), 2, 0, "all of a shape cast");
    jt_near(jolt_overlap(_w, _g.box, 5.6, 0, 1, 0, 0, 45, -1, _g.ground, 0, _f, 0), 1, 0, "overlap");
    jt_ok(buffer_peek(_f, 0, buffer_f64) == _a && buffer_peek(_f, 20, buffer_f32) < -0.1, "how deep");
    jt_near(jolt_overlap_sphere(_w, 5, 0, 1, 10, -1, 0, 0, _f, 0), 3, 0, "sphere");
    jt_near(jolt_overlap_sphere(_w, 5, 0, 1, 10, -1, 0, JoltSolid.NoStatic, _f, 0), 1, 0, "sphere, moving ones");
    jt_near(jolt_overlap_box(_w, 4, -1, 0.6, 6, 1, 1.4, -1, 0, 0, _f, 0), 1, 0, "box");
    jt_ok(jolt_overlap_point(_w, 9.5, 0, 1, -1, 0, 0, _f, 0) == 1 && buffer_peek(_f, 0, buffer_f64) == _b, "point");
    jt_ok(jolt_raycast(_g.box, 0, 0, 0, 1, 0, 0, -1, 0, 0) == undefined && jolt_last_error_code() == JoltError.WrongKind, "a shape is no world");
    buffer_delete(_f);
    _g.done();
    jolt_destroy_all();
}

function jt_constraints()
{
    var _g = jt_world(), _w = _g.world, _thin = jolt_shape_create_box(2, 0.2, 2, -1);
    var _door = jolt_body_create(_w, _thin, JoltBody.Dynamic, 1, 0, 2, 0, 0, 0), _hinge = jolt_constraint_create_hinge(_door, 0, 0, 0, 2, 0, 0, 1, -90, 45);
    jt_ok(_hinge > 0 && jolt_handle_kind(_hinge) == JoltKind.Constraint && jolt_constraint_get(_hinge, JoltConstraintParam.Type) == JoltConstraint.Hinge, "hinge");
    jt_code(jolt_constraint_set(_hinge, JoltConstraintParam.Motor, JoltMotor.Position), 0, "motor");
    jt_code(jolt_constraint_set(_hinge, JoltConstraintParam.MotorTarget, -60), 0, "target");
    jt_run(_w, 200);
    jt_near(jolt_constraint_get(_hinge, JoltConstraintParam.Value), -60, 2, "angle of the hinge");
    jt_near(jolt_body_get_transform(_door).rz, -60, 2, "angle of the door");
    jt_at(jolt_constraint_get_position(_hinge, 0), 0, 0, 2, 0.02, "where it hangs");
    var _b = jt_dynamic(_g, 10, 0, 10), _rope = jolt_constraint_create_distance(_b, 0, 10, 0, 10, 10, 0, 15, 0, 5);
    jt_run(_w, 120);
    jt_near(jolt_body_get(_b, JoltBodyParam.Z), 10, 0.1, "it hangs on a rope");
    jt_near(jolt_constraint_get(_rope, JoltConstraintParam.Force), 9810, 400, "force of the rope");
    jt_code(jolt_constraint_destroy(_rope), 0, "cut");
    _b = jt_dynamic(_g, 20, 0, 10);
    jolt_constraint_create_slider(_b, 0, 20, 0, 10, 0, 0, 1, -2, 1);
    var _c = jt_dynamic(_g, 30, 0, 10), _point = jolt_constraint_create_point(_c, 0, 30, 0, 10), _c2 = jt_dynamic(_g, 31.2, 0, 10), _fixed = jolt_constraint_create_fixed(_c, _c2);
    var _k = jt_dynamic(_g, 40, 0, 10), _cone = jolt_constraint_create_cone(_k, 0, 40, 0, 11, 0, 0, 1, 20);
    jt_run(_w, 120);
    jt_near(jolt_body_get(_b, JoltBodyParam.Z), 8, 0.1, "the slider's end");
    jt_ok(_point > 0 && _fixed > 0 && _cone > 0, "point, fixed, cone");
    jt_at(jolt_body_to_local(_c, jolt_body_get(_c2, JoltBodyParam.X), jolt_body_get(_c2, JoltBodyParam.Y), jolt_body_get(_c2, JoltBodyParam.Z)), 1.2, 0, 0, 0.05, "glued");
    // swing-twist turns to the same angles as matrix_build
    var _a = jt_dynamic(_g, 50, 0, 10), _st = jolt_constraint_create_swing_twist(_a, 0, 50, 0, 10, 1, 0, 0, 60, 60, -60, 60);
    jolt_body_set(_a, JoltBodyParam.GravityScale, 0);
    for (var _i = JoltAxis.TurnX; _i <= JoltAxis.TurnZ; _i++) jt_code(jolt_constraint_set_axis(_st, _i, JoltConstraintParam.Motor, JoltMotor.Position), 0, "motor of an axis");
    jt_code(jolt_constraint_set_target(_st, 25, 10, 5), 0, "target of a ball joint");
    jt_run(_w, 200);
    var _t = jolt_body_get_transform(_a);
    jt_ok(abs(_t.rx - 25) < 1 && abs(_t.ry - 10) < 1 && abs(_t.rz - 5) < 1, $"it turned to 25, 10, 5: {_t}");
    jt_near(jolt_constraint_get_axis(_st, JoltAxis.TurnX, JoltConstraintParam.Value), 25, 2, "twist");
    _a = jt_dynamic(_g, 60, 0, 10);
    jolt_body_set(_a, JoltBodyParam.GravityScale, 0);
    var _six = jolt_constraint_create_six_dof(_a, 0, 60, 0, 10, 0, 0, 0);
    jolt_constraint_set_axis(_six, JoltAxis.MoveX, JoltConstraintParam.Min, -1);
    jolt_constraint_set_axis(_six, JoltAxis.MoveX, JoltConstraintParam.Max, 2);
    jolt_body_impulse(_a, 5000, 0, 0);
    jt_run(_w, 120);
    jt_near(jolt_body_get(_a, JoltBodyParam.X), 62, 0.1, "one axis with a limit");
    var _p1 = jt_dynamic(_g, 0, 40, 5), _p2 = jt_dynamic(_g, 4, 40, 5), _pulley = jolt_constraint_create_pulley(_p1, _p2, 0, 40, 5.5, 0, 40, 10, 4, 40, 5.5, 4, 40, 10, 1);
    jolt_body_set(_p1, JoltBodyParam.Mass, 2000);
    jt_run(_w, 50);
    jt_ok(_pulley > 0 && jolt_body_get(_p1, JoltBodyParam.Z) < 4.7 && jolt_body_get(_p2, JoltBodyParam.Z) > 5.3, "pulley");
    var _g1 = jolt_body_create(_w, _thin, JoltBody.Dynamic, 0, 60, 5, 0, 0, 0), _g2 = jolt_body_create(_w, _thin, JoltBody.Dynamic, 10, 60, 5, 0, 0, 0), _bar = jt_dynamic(_g, 0, 80, 5);
    var _h1 = jolt_constraint_create_hinge(_g1, 0, 0, 60, 5, 0, 1, 0, -180, 180), _h2 = jolt_constraint_create_hinge(_g2, 0, 10, 60, 5, 0, 1, 0, -180, 180), _sl = jolt_constraint_create_slider(_bar, 0, 0, 80, 5, 1, 0, 0, -50, 50);
    jt_ok(jolt_constraint_create_gear(_h1, _h2, 2) > 0 && jolt_constraint_create_rack(_h1, _sl, 90) > 0, "gear and rack");
    jolt_body_set_turn(_g1, 0, 100, 0);
    jt_run(_w, 20);
    jt_near(abs(jolt_body_get_turn(_g1).y / jolt_body_get_turn(_g2).y), 2, 0.1, "two gears");
    var _cart = jt_dynamic(_g, 0, 90, 5), _path = jolt_constraint_create_path(0, _cart, jolt_points([0, 90, 5, 0, 0, 1, 10, 90, 5, 0, 0, 1, 10, 99, 5, 0, 0, 1]), 0, 3, true, JoltPathTurn.Keep);
    jolt_constraint_set(_path, JoltConstraintParam.Motor, JoltMotor.Speed);
    jolt_constraint_set(_path, JoltConstraintParam.MotorSpeed, 3);
    jt_run(_w, 90);
    jt_ok(_path > 0 && jolt_constraint_get(_path, JoltConstraintParam.Value) > 0.2 && abs(jolt_body_get(_cart, JoltBodyParam.Z) - 5) < 0.1, $"on rails: {jolt_constraint_get(_path, JoltConstraintParam.Value)}");
    var _s = global.jt_state.shared;
    _s.broken = 0;
    jolt_constraint_set(_point, JoltConstraintParam.BreakForce, 100);
    jolt_world_step(_w, 1 / 60);
    jolt_world_each_event(_w, function(_e) { if (_e.kind == JoltEvent.Break) global.jt_state.shared.broken = _e.a; });
    jt_ok(_s.broken == _point && !jolt_is_valid(_point), "it broke");
    jt_none(jolt_constraint_create_point(0, 0, 0, 0, 0), JoltError.InvalidArgument, "a constraint of nothing");
    _g.done();
    jolt_destroy_all();
}

function jt_characters()
{
    var _g = jt_world(), _w = _g.world;
    var _c = jolt_character_create(_w, { x: 1, y: 2, z: 0.3, height: 1.7, radius: 0.35, user: 9, slot: 3, max_slope: 45, step_height: 0.45, mass: 80, strength: 200, jump_speed: 6, acceleration: 50, air_acceleration: 20, gravity_scale: 1, jumps: 2 });
    jt_ok(_c > 0 && jolt_handle_kind(_c) == JoltKind.Character, "a character");
    var _want = [[JoltCharacterParam.Height, 1.7], [JoltCharacterParam.Radius, 0.35], [JoltCharacterParam.User, 9], [JoltCharacterParam.Slot, 3], [JoltCharacterParam.MaxSlope, 45], [JoltCharacterParam.StepHeight, 0.45], [JoltCharacterParam.Mass, 80], [JoltCharacterParam.Strength, 200], [JoltCharacterParam.JumpSpeed, 6], [JoltCharacterParam.Acceleration, 50], [JoltCharacterParam.AirAcceleration, 20], [JoltCharacterParam.Jumps, 2]];
    for (var _i = 0; _i < array_length(_want); _i++) jt_near(jolt_character_get(_c, _want[_i][0]), _want[_i][1], 0.0001, $"JoltCharacterParam {_want[_i][0]}");
    jt_run(_w, 40);
    jt_at(jolt_character_get_position(_c), 1, 2, 0, 0.03, "it stands");
    jt_near(jolt_character_get(_c, JoltCharacterParam.Ground), JoltGround.Standing, 0, "on the ground");
    jt_code(jolt_character_move(_c, 3, 0, 0), 0, "move");
    jt_run(_w, 60);
    jt_near(jolt_character_get(_c, JoltCharacterParam.Speed), 3, 0.02, "walking speed");
    var _f = jolt_buffer_create(56 * 8);
    jt_ok(jolt_character_read_contacts(_c, _f, 0) >= 1 && buffer_peek(_f, 0, buffer_f64) == _g.ground, "contacts");
    buffer_delete(_f);
    jt_ok(jolt_character_jump(_c), "jump");
    jt_run(_w, 10);
    jt_ok(jolt_character_get(_c, JoltCharacterParam.Z) > 0.5, "in the air");
    var _v = jolt_character_get(_c, JoltCharacterParam.VelocityZ);
    jt_code(jolt_character_cut_jump(_c, 0.5), 0, "a short jump");
    jt_near(jolt_character_get(_c, JoltCharacterParam.VelocityZ), _v / 2, 0.01, "half the speed");
    jt_code(jolt_character_push(_c, 0, 5, 0), 0, "push");
    jt_near(jolt_character_get(_c, JoltCharacterParam.VelocityY), 5, 0.01, "pushed");
    jt_code(jolt_character_teleport(_c, -5, -5, 0), 0, "teleport");
    jolt_character_move(_c, 0, 0, 0);
    jt_run(_w, 60);
    jt_at(jolt_character_get_position(_c), -5, -5, 0, 0.1, "there");
    jt_code(jolt_character_set(_c, JoltCharacterParam.Height, 1), 0, "crouch");
    jt_near(jolt_character_get(_c, JoltCharacterParam.Height), 1, 0.0001, "crouched");
    jt_code(jolt_character_set(_c, JoltCharacterParam.Speed, 1), JoltError.NotSupported, "read only");
    jt_code(jolt_character_destroy(_c), 0, "destroy");
    jt_ok(!jolt_is_valid(_c), "gone");
    _g.done();
    jolt_destroy_all();
}

function jt_vehicles()
{
    var _g = jt_world(), _w = _g.world;
    var _s = jolt_shape_create_centered(jolt_shape_create_box(4, 1.8, 0.8, -1), 0, 0, -0.4), _body = jolt_body_create_def(_w, { shape: _s, z: 1.5, mass: 1500 }), _car = jolt_vehicle_create(_body, JoltVehicle.Wheels);
    jt_ok(_car > 0 && jolt_handle_kind(_car) == JoltKind.Vehicle, "a car");
    for (var _i = 0; _i < 4; _i++) jt_near(jolt_vehicle_add_wheel(_car, _i < 2 ? 1.4 : -1.4, _i & 1 ? 0.8 : -0.8, -0.1, 0.35, 0.25), _i, 0, "wheel");
    jt_near(jolt_vehicle_get(_car, JoltVehicleParam.Wheels), 4, 0, "wheels");
    jt_code(jolt_vehicle_set(_car, JoltVehicleParam.Torque, 600), 0, "torque");
    jt_near(jolt_vehicle_get(_car, JoltVehicleParam.Torque), 600, 0.001, "torque");
    jt_code(jolt_vehicle_wheel_set(_car, -1, JoltWheelParam.Grip, 1.2), 0, "grip of all");
    jt_near(jolt_vehicle_wheel_get(_car, 2, JoltWheelParam.Grip), 1.2, 0.001, "grip");
    jt_run(_w, 60);
    jt_near(jolt_vehicle_get(_car, JoltVehicleParam.WheelsOnGround), 4, 0, "it stands");
    jt_code(jolt_vehicle_drive(_car, 1, 0, 0, 0), 0, "drive");
    jt_run(_w, 150);
    jt_ok(jolt_vehicle_get(_car, JoltVehicleParam.Speed) > 5 && jolt_body_get(_body, JoltBodyParam.X) > 5, $"it goes: {jolt_vehicle_get(_car, JoltVehicleParam.Speed)}");
    repeat (60) { jolt_vehicle_drive(_car, 0.4, 0.6, 0, 0); jolt_world_step(_w, 1 / 60); }
    jt_ok(jolt_body_get(_body, JoltBodyParam.Y) > 0.3, "to the right is +y");
    var _f = jolt_buffer_create(64 * 4);
    jt_near(jolt_vehicle_write_wheels(_car, _f, 0), 4, 0, "four matrices");
    jt_near(buffer_peek(_f, 56, buffer_f32), 0.35, 0.1, "a wheel stands on the ground");
    buffer_delete(_f);
    jt_code(jolt_vehicle_destroy(_car), 0, "destroy");
    jt_ok(jolt_is_valid(_body), "the body stays");
    _g.done();
    jolt_destroy_all();
}

function jt_ragdolls()
{
    var _g = jt_world(), _w = _g.world, _def = jolt_ragdoll_def_create_human(1.8, 75);
    jt_ok(_def > 0 && jolt_handle_kind(_def) == JoltKind.RagdollDef && jolt_ragdoll_def_count(_def) == JoltHuman.Count, "a person");
    jt_near(jolt_shape_get(jolt_ragdoll_def_get_shape(_def, JoltHuman.Head), JoltShapeParam.Type), JoltShape.Capsule, 0, "shape of the head");
    var _r = jolt_ragdoll_create(_w, _def, 5, 0, 0.5, 0, 0, 90, 1, -1, 10);
    jt_ok(_r > 0 && jolt_ragdoll_count(_r) == 16, "a ragdoll");
    var _head = jolt_ragdoll_get_body(_r, JoltHuman.Head), _neck = jolt_ragdoll_get_constraint(_r, JoltHuman.Head);
    jt_ok(jolt_handle_kind(_head) == JoltKind.Body && jolt_handle_kind(_neck) == JoltKind.Constraint && jolt_body_get(_head, JoltBodyParam.Slot) == 13, "its head and neck");
    jt_near(jolt_body_get(_head, JoltBodyParam.Z), 2.16, 0.01, "height of the head");
    var _pose = jolt_buffer_create(1024), _now = jolt_buffer_create(1024);
    jt_near(jolt_ragdoll_read_pose(_r, _pose, 0), 16, 0, "pose");
    jt_run(_w, 120);
    jt_ok(jolt_body_get(_head, JoltBodyParam.Z) < 1.2, "it fell");
    jt_code(jolt_ragdoll_set_pose(_r, _pose, 0, 0), 0, "set pose");
    jolt_ragdoll_read_pose(_r, _now, 0);
    var _worst = 0;
    for (var _i = 0; _i < 256; _i++) _worst = max(_worst, abs(buffer_peek(_pose, _i * 4, buffer_f32) - buffer_peek(_now, _i * 4, buffer_f32)));
    jt_ok(_worst < 0.001, $"the same pose: {_worst}");
    jt_code(jolt_ragdoll_follow_pose(_r, _pose, 0, 1), 0, "follow");
    jt_code(jolt_ragdoll_set(_r, JoltBodyParam.GravityScale, 0), 0, "set");
    jt_near(jolt_body_get(_head, JoltBodyParam.GravityScale), 0, 0, "no gravity");
    jt_code(jolt_ragdoll_impulse(_r, 75, 0, 0), 0, "impulse");
    jt_near(jolt_body_get(_head, JoltBodyParam.VelocityX), 1, 0.01, "all of it moves");
    jt_run(_w, 30);
    jt_code(jolt_ragdoll_destroy(_r), 0, "destroy");
    buffer_delete(_pose);
    buffer_delete(_now);
    jt_code(jolt_ragdoll_def_destroy(_def), 0, "destroy the description");
    _def = jolt_ragdoll_def_create();
    jt_ok(jolt_ragdoll_def_add(_def, -1, _g.box, 0, 0, 0, 0, 0, 0) == 0 && jolt_ragdoll_def_add(_def, 0, _g.box, 0, 0, 1.1, 0, 0, 0) == 1, "own parts");
    jt_code(jolt_ragdoll_def_set(_def, 1, JoltRagdollParam.Mass, 5), 0, "mass of a part");
    _r = jolt_ragdoll_create(_w, _def, 0, 0, 3, 0, 0, 0, 1, -1, -1);
    jt_near(jolt_body_get(jolt_ragdoll_get_body(_r, 1), JoltBodyParam.Mass), 5, 0.001, "5 kg");
    _g.done();
    jolt_destroy_all();
}

function jt_soft()
{
    var _g = jt_world(), _w = _g.world, _cloth = jolt_soft_def_create_cloth(12, 8, 0.2);
    jt_ok(_cloth > 0 && jolt_soft_def_get(_cloth, JoltSoftParam.Vertices) == 96, "cloth");
    jt_code(jolt_soft_def_pin(_cloth, 0, 0), 0, "pin");
    jt_code(jolt_soft_def_pin(_cloth, 11, 0), 0, "pin");
    jt_code(jolt_soft_def_set(_cloth, JoltSoftParam.Bend, 0.001), 0, "softness");
    var _b = jolt_soft_create(_w, _cloth, 1, 0, 0, 4, 0, 0, 0);
    jt_ok(_b > 0 && jolt_body_get(_b, JoltBodyParam.Type) == JoltBody.Soft, "a soft body");
    jt_run(_w, 150);
    jt_at(jolt_soft_get_vertex(_b, 0), -1.1, -0.7, 4, 0.001, "pinned");
    var _low = jolt_soft_get_vertex(_b, 90);
    jt_ok(_low.z < 3.5, $"it hangs: {_low}");
    repeat (40) { jolt_soft_wind(_b, 0, 12, 0, 1 / 60); jolt_world_step(_w, 1 / 60); }
    jt_ok(jolt_soft_get_vertex(_b, 90).y > _low.y + 0.1, $"the wind lifts it: {jolt_soft_get_vertex(_b, 90)}");
    jt_code(jolt_soft_move_vertex(_b, 0, -1, -0.7, 4.2), 0, "move a pin");
    jolt_world_step(_w, 1 / 60);
    jt_at(jolt_soft_get_vertex(_b, 0), -1, -0.7, 4.2, 0.001, "moved");
    var _n = jolt_soft_count_vertices(_b), _f = jolt_buffer_create(_n * 36);
    jt_ok(_n == 11 * 7 * 6 && jolt_soft_write_mesh(_b, _f, 0) == _n, "its picture");
    buffer_delete(_f);
    var _ball = jolt_soft_def_create_ball(0.5, 2), _o = jolt_soft_create(_w, _ball, 1, 5, 0, 2, 0, 0, 0), _cube = jolt_soft_def_create_cube(1, 4), _q = jolt_soft_create(_w, _cube, 10, 10, 0, 2, 0, 0, 0);
    jolt_body_set(_o, JoltBodyParam.Pressure, 200);
    jt_run(_w, 120);
    var _r = jolt_body_get_bounds(_o);
    jt_ok(_r.z2 - _r.z1 > 0.5 && _r.z1 > -0.1, $"a balloon: {_r}");
    _r = jolt_body_get_bounds(_q);
    jt_ok(_r.z2 - _r.z1 > 0.5 && _r.z1 > -0.1, $"jelly: {_r}");
    var _mesh = jolt_soft_def_create_mesh(jolt_points([0, 0, 0, 1, 0, 0, 0, 1, 0]), 0, 0, 3, jolt_points([0, 0, 0]), 0, 0, JoltIndex.None);
    jt_near(jolt_soft_def_get(_mesh, JoltSoftParam.Triangles), 1, 0, "from triangles");
    jt_code(jolt_soft_def_destroy(_mesh), 0, "destroy");
    _g.done();
    jolt_destroy_all();
}

/// A bit of everything, always built by the same calls
function jt_zoo()
{
    var _g = jt_world(), _w = _g.world;
    _g.boxes = [];
    for (var _i = 0; _i < 40; _i++) array_push(_g.boxes, jolt_body_create(_w, _g.box, JoltBody.Dynamic, (_i mod 4) * 1.1, ((_i div 4) mod 3) * 1.1, 1 + (_i div 12) * 1.2 + _i / 64, 0, 0, _i * 3));
    _g.walker = jolt_character_create(_w, { x: -4 });
    var _s = jolt_shape_create_centered(jolt_shape_create_box(4, 1.8, 0.8, -1), 0, 0, -0.375);
    _g.body = jolt_body_create_def(_w, { shape: _s, x: -6, y: 6, z: 1.5, mass: 1500 });
    _g.car = jolt_vehicle_create(_g.body, JoltVehicle.Wheels);
    for (var _i = 0; _i < 4; _i++) jolt_vehicle_add_wheel(_g.car, _i < 2 ? 1.375 : -1.375, _i & 1 ? 0.75 : -0.75, 0, 0.375, 0.25);
    var _def = jolt_ragdoll_def_create_human(1.75, 75);
    _g.doll = jolt_ragdoll_create(_w, _def, 1, 1, 5, 0, 0, 0, 1, -1, -1);
    jolt_ragdoll_def_destroy(_def);
    var _cloth = jolt_soft_def_create_cloth(8, 8, 0.25);
    jolt_soft_def_pin(_cloth, 0, 0);
    _g.flag = jolt_soft_create(_w, _cloth, 1, 2, -3, 5, 0, 0, 0);
    _g.tick = 0;
    _g.steps = method(_g, function(_n) // only numbers that are exact in binary: the same on every machine
    {
        repeat (_n)
        {
            tick++;
            jolt_vehicle_drive(car, 1, (tick div 32) & 1 ? 0.5 : -0.5, 0, 0);
            jolt_character_move(walker, 2.5, (tick div 16) & 1 ? 1 : -1, 0);
            if (tick mod 40 == 0) jolt_character_jump(walker);
            if (tick mod 16 == 0) jolt_body_impulse(boxes[tick div 16 mod 40], 2000, 500, 4000);
            jolt_world_step(world, 1 / 64);
        }
    });
    return _g;
}

function jt_states()
{
    var _a = jt_zoo(), _hashes = [], _same = 0;
    _a.steps(50);
    var _state = jolt_world_save(_a.world);
    jt_ok(_state > 0 && jolt_handle_kind(_state) == JoltKind.State, "a state");
    for (var _i = 0; _i < 30; _i++) { _a.steps(1); _hashes[_i] = jolt_world_hash(_a.world); }
    jolt_body_destroy(_a.boxes[5]);
    jolt_character_destroy(_a.walker);
    var _new = jt_dynamic(_a, 0, 0, 9);
    jt_run(_a.world, 10);
    jt_code(jolt_world_restore(_a.world, _state), 0, "restore");
    jt_ok(jolt_is_valid(_a.boxes[5]) && jolt_is_valid(_a.walker) && !jolt_is_valid(_new), "what was there is there again");
    _a.tick = 50;
    for (var _i = 0; _i < 30; _i++) { _a.steps(1); _same += jolt_world_hash(_a.world) == _hashes[_i]; }
    jt_near(_same, 30, 0, "the same 30 steps, to the last bit");
    // to another machine
    var _b = jt_zoo(), _size = jolt_state_count_bytes(_state), _f = jolt_buffer_create(_size);
    jt_near(jolt_state_write(_state, _f, 0), _size, 0, "bytes");
    var _got = jolt_state_read(_b.world, _f, 0, _size);
    jt_code(jolt_world_restore(_b.world, _got), 0, "restore the bytes");
    _b.tick = 50;
    _b.steps(30);
    jt_ok(jolt_world_hash(_b.world) == _hashes[29], "the other world is the same after 30 steps");
    buffer_delete(_f);
    jt_code(jolt_state_destroy(_state), 0, "forget");
    _a.done();
    _b.done();
    jolt_destroy_all();
}

function jt_pictures()
{
    var _g = jt_world(), _w = _g.world, _b = jt_dynamic(_g, 1, 2, 30), _f = jolt_buffer_create(64 * 4), _m = jolt_buffer_create(48 * 4);
    jolt_body_set(_b, JoltBodyParam.Slot, 2);
    jolt_body_set(_b, JoltBodyParam.User, 31);
    jolt_body_set(_b, JoltBodyParam.ScaleX, 2);
    jt_near(jolt_world_write_matrices(_w, _f, 0, 0, true), 1, 0, "one matrix");
    var _x = jolt_matrix(_f, 2);
    jt_ok(_x[0] == 2 && _x[5] == 1 && _x[12] == 1 && _x[13] == 2 && _x[14] == 30 && _x[15] == 1, $"slot 2: {_x}");
    jt_near(buffer_peek(_f, 0, buffer_f32), 0, 0, "slot 0 is empty");
    jt_run(_w, 4); // the ground was told as new until now
    jolt_world_update(_w, 1.5 / 60);
    jt_near(jolt_world_get(_w, JoltWorldParam.Alpha), 0.5, 0.01, "half way to the next step");
    jt_ok(jolt_world_count_moved(_w) == 1 && jolt_world_read_moved(_w, _m, 0) == 1, $"one moved: {jolt_world_count_moved(_w)}");
    jt_ok(buffer_peek(_m, 0, buffer_f64) == _b && buffer_peek(_m, 8, buffer_f64) == 31 && buffer_peek(_m, 44, buffer_s32) == 2, "who");
    jt_near(buffer_peek(_m, 24, buffer_f32), jolt_body_get(_b, JoltBodyParam.Z), 0.0001, "where");
    jt_near(jolt_world_write_matrices(_w, _f, 0, 0, false), 1, 0, "its matrix again");
    jt_near(jolt_body_matrix(_b)[14], buffer_peek(_f, 2 * 64 + 56, buffer_f32), 0.0001, "jolt_body_matrix");
    jolt_body_destroy(_b);
    jolt_world_write_matrices(_w, _f, 0, 0, false);
    jt_near(buffer_peek(_f, 2 * 64 + 60, buffer_f32), 0, 0, "blank after it was destroyed");
    buffer_delete(_f);
    buffer_delete(_m);
    _g.done();
    jolt_destroy_all();
}

/// Draws a box with the shader, with its shadow on the ground, and looks at pixels
function jt_drawing()
{
    var _g = jt_world(), _w = _g.world, _b = jolt_body_create(_w, _g.box, JoltBody.Dynamic, 0, 0, 1.5, 0, 0, 0), _f = jolt_buffer_create(64 * 40);
    jolt_body_set(_b, JoltBodyParam.Slot, 37); // the second draw call of a batch
    jolt_world_write_matrices(_w, _f, 0, 0, true);
    var _batch = new JoltBatch(_g.box), _shape = jolt_shape_create_box(40, 40, 0.2, 0), _floor = jolt_shape_to_vbuff(_shape), _shadow = new JoltShadow(512), _colors = jolt_buffer_create(40 * 16);
    for (var _i = 0; _i < 40; _i++) { buffer_poke(_colors, _i * 16, buffer_f32, 1); buffer_poke(_colors, _i * 16 + 4, buffer_f32, _i == 37 ? 0 : 1); }
    var _s = surface_create(128, 128), _camera = camera_create(), _at = [];
    for (var _pass = 0; _pass < 3; _pass++) // two frames with the same shadow map, then the debug drawing
    {
        if (_pass < 2)
        {
            _shadow.start(0, 0, 0, 8, 1, 0, -1);
            _batch.draw(_f, 0, 40, _colors);
            _shadow.finish();
        }
        surface_set_target(_s);
        draw_clear(c_blue);
        // from above: x goes right, y goes down
        camera_set_view_mat(_camera, matrix_build_lookat(0, 0, 20, 0, 0, 0, 0, -1, 0));
        camera_set_proj_mat(_camera, matrix_build_projection_ortho(16, -16, 1, 50));
        camera_apply(_camera);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        var _cull = gpu_get_cullmode();
        gpu_set_cullmode(cull_noculling);
        if (_pass < 2)
        {
            jolt_shader_begin(1, 0, -1, 0.5, c_white, 0, _shadow);
            jolt_shader_color(c_white);
            jolt_shader_draw(_floor, matrix_build(0, 0, -0.1, 0, 0, 0, 1, 1, 1));
            _batch.draw(_f, 0, 40, _colors);
            jolt_shader_end();
        }
        else jolt_world_draw(_w, JoltDebug.Standard);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(_cull);
        surface_reset_target();
        // the middle (the box), its shadow on the side the light goes to, and the ground on the other side
        var _places = [0, 1.5, -1.5];
        if (_pass > 0) for (var _i = 0; _i < 3; _i++) array_push(_at, [surface_getpixel(_s, 64 + _places[_i] * 8, 64), surface_getpixel(_s, 64 - _places[_i] * 8, 64)]);
    }
    var _box = _at[0][0], _right = _at[1][0], _left = _at[2][0];
    jt_ok(color_get_red(_box) > 150 && color_get_green(_box) < 30 && color_get_blue(_box) < 30, $"a red box: {_box}");
    // which way the picture goes round does not matter here, only that one side is dark
    jt_ok(abs(color_get_green(_right) - color_get_green(_left)) > 50 && max(color_get_green(_right), color_get_green(_left)) > 180, $"a shadow on one side: {color_get_green(_left)}, {color_get_green(_right)}");
    jt_ok(color_get_green(_right) < color_get_green(_left), "on the side the sunlight goes to");
    jt_ok(_at[3][0] != c_blue && _at[3][0] != _at[4][0], $"debug drawing: {_at[3][0]}, {_at[4][0]}");
    // what the debug drawing is made of
    var _n = jolt_debug_build(_w, JoltDebug.Standard | JoltDebug.Wires, 0, 0, 0, 0), _lines = jolt_debug_count_lines(), _d = jolt_buffer_create(max(_n, _lines, 1) * 24);
    jt_ok(_n >= 72 && jolt_debug_read_triangles(_d, 0) == _n, $"{_n} vertices of triangles");
    jt_ok(_lines > 0 && jolt_debug_read_lines(_d, 0) == _lines, $"{_lines} vertices of lines");
    buffer_delete(_d);
    camera_destroy(_camera);
    surface_free(_s);
    _batch.destroy();
    _shadow.destroy();
    vertex_delete_buffer(_floor);
    buffer_delete(_f);
    buffer_delete(_colors);
    _g.done();
    jolt_destroy_all();
}

function jt_helpers()
{
    var _g = jt_world(), _w = _g.world, _s = global.jt_state.shared;
    jt_run(_w, 4); // the ground was told as new until now
    // instances follow their bodies
    var _i = instance_create_depth(0, 0, 0, obj_jt_dummy), _b = jt_dynamic(_g, 4, 5, 6);
    _s.b = _b;
    jolt_body_set(_b, JoltBodyParam.User, real(_i));
    jolt_body_set_rotation(_b, 0, 0, 30);
    jolt_world_step(_w, 1 / 60);
    jt_near(jolt_world_sync(_w), 1, 0, "one instance moved");
    jt_ok(abs(_i.x - 4) < 0.001 && abs(_i.y - 5) < 0.001 && _i.z < 6 && _i.z > 5.9 && abs(_i.rz - 30) < 0.01, $"it is there: {_i.x}, {_i.y}, {_i.z}");
    _s.moved = 0;
    jolt_world_each_moved(_w, function(_m) { if (_m.body == global.jt_state.shared.b && _m.speed > 0) global.jt_state.shared.moved++; });
    jt_near(_s.moved, 1, 0, "each_moved");
    instance_destroy(_i);
    jolt_world_update(_w, 1 / 60);
    jolt_world_sync(_w); // an instance that is gone does no harm
    // logic in every fixed step
    _s.steps = 0;
    jt_near(jolt_world_update_with(_w, 3 / 60, function(_dt) { global.jt_state.shared.steps += _dt; }), 3, 0, "three steps");
    jt_near(_s.steps, 3 / 60, 0.00001, "before each of them");
    // a part of a buffer, and nothing behind it
    var _from = jolt_buffer_create(64), _to = jolt_buffer_create(64);
    buffer_fill(_from, 0, buffer_u32, 0x07070707, 64);
    jolt_buffer_copy(_from, 16, 8, _to, 12);
    jt_ok(buffer_peek(_to, 11, buffer_u8) == 0 && buffer_peek(_to, 12, buffer_u8) == 7 && buffer_peek(_to, 19, buffer_u8) == 7 && buffer_peek(_to, 20, buffer_u8) == 0, "jolt_buffer_copy");
    buffer_delete(_from);
    buffer_delete(_to);
    var _v = jolt_shape_to_vbuff(_g.box, false), _hull = jolt_shape_create_hull_vbuff(_v, 36);
    jt_near(jolt_shape_get(_hull, JoltShapeParam.Volume), 1, 0.03, "hull of a vertex buffer");
    vertex_delete_buffer(_v);
    var _soft = jolt_soft_create(_w, jolt_soft_def_create_ball(1, 1), 1, 0, 0, 5, 0, 0, 0);
    _v = jolt_soft_to_vbuff(_soft);
    _v = jolt_soft_to_vbuff(_soft, _v);
    jt_near(vertex_get_number(_v), jolt_soft_count_vertices(_soft), 0, "vertex buffer of a soft body");
    vertex_delete_buffer(_v);
    _g.done();
    jolt_destroy_all();
}

/// The same world on every machine: processors, compilers and numbers of threads make no difference
function jt_same()
{
    var _hashes = [], _threads = [1, -1];
    for (var _i = 0; _i < 2; _i++)
    {
        jolt_set_threads(_threads[_i]);
        var _g = jt_zoo();
        _g.steps(300);
        _hashes[_i] = jolt_world_hash(_g.world);
        _g.done();
        jolt_destroy_all();
    }
    jt_log($"HASH {_hashes[0]}");
    jt_ok(_hashes[0] == _hashes[1], $"1 thread and many: {_hashes}");
    if (JT_HASH != "") jt_ok(_hashes[0] == JT_HASH, $"the hash of the other platforms: {_hashes[0]}, {JT_HASH}");
}
#macro JT_HASH "15ebbd723ef3e657"

function jt_shutdown()
{
    var _w = jolt_world_create(0, 0, -9.81), _s = jolt_shape_create_sphere(1);
    jolt_body_create(_w, _s, JoltBody.Dynamic, 0, 0, 0, 0, 0, 0);
    jolt_destroy_all();
    jt_ok(!jolt_is_valid(_w) && !jolt_is_valid(_s), "all gone");
    _w = jolt_world_create(0, 0, -9.81);
    jt_ok(_w > 0, "and it still works");
    jolt_world_destroy(_w);
}
