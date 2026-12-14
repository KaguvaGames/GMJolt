// GMJolt helpers written in GML. Part of the extension: copy this script with GMJolt_API and ExtensionCore_api, and the
// shader shd_jolt for JoltBatch.
//
// Nothing here is needed to use the extension, but it covers what almost every game does: moving instances to their
// bodies, reading events and hits, shapes from vertex buffers, and drawing. Every helper that reads records shares one
// buffer that grows by itself (jolt_scratch), so nothing is created or freed while the game runs.

/// @func jolt_is_ready()
/// @desc true when the extension can be used. Always true, except on very old processors, in browsers without WebAssembly
///       SIMD (before 2023), and for a moment at the start of the few browsers that compile it in the background.
/// @returns {Bool}
function jolt_is_ready()
{
    return extension_exists("GMJolt") && jolt_get_version() != "";
}

/// @func jolt_scratch(size)
/// @desc A buffer of at least `size` bytes for the read functions, shared by all of them: use what you read before the
///       next helper runs. Don't delete it, and ask for it again each time: it is replaced when it has to grow.
/// @param {Real} size bytes
/// @returns {Id.Buffer}
function jolt_scratch(_size)
{
    static _buffer = -1;
    if (_buffer == -1 || buffer_get_size(_buffer) < _size)
    {
        if (_buffer != -1) buffer_delete(_buffer);
        _buffer = jolt_buffer_create(max(4096, _size + (_size >> 1)));
    }
    return _buffer;
}

/// @func jolt_buffer_create(size)
/// @desc A fixed buffer the extension can write into, filled with zeros: for jolt_world_write_matrices and the like. The
///       zeros matter: what an extension writes doesn't move GameMaker's "used size", and zero matrices draw nothing.
/// @param {Real} size bytes
/// @returns {Id.Buffer}
function jolt_buffer_create(_size)
{
    _size = (_size + 3) & ~3;
    var _b = buffer_create(_size, buffer_fixed, 4);
    buffer_fill(_b, 0, buffer_u32, 0, _size); // with u8 it would fill one byte of every 4: buffer_fill keeps to the alignment
    return _b;
}

/// @func jolt_buffer_copy(source, source_offset, size, target, target_offset)
/// @desc buffer_copy between two buffers, for sizes and places that are multiples of 4. In browsers GameMaker's own copies
///       everything up to the end of the source, whatever size it is asked for (runtime 2024.14), over what lies behind.
/// @param {Id.Buffer} source
/// @param {Real} source_offset
/// @param {Real} size bytes
/// @param {Id.Buffer} target
/// @param {Real} target_offset
function jolt_buffer_copy(_source, _from, _size, _target, _to)
{
    if (os_browser == browser_not_a_browser) buffer_copy(_source, _from, _size, _target, _to);
    else for (var _i = 0; _i < _size; _i += 4) buffer_poke(_target, _to + _i, buffer_u32, buffer_peek(_source, _from + _i, buffer_u32));
}

// ---------------------------------------------------------------------------------------------------------------------
// Moving instances, and fixed steps
// ---------------------------------------------------------------------------------------------------------------------

/// @func jolt_world_sync(world)
/// @desc Moves the instances to their bodies: for every body and character that moved, sets x, y, z and rx, ry, rz (the
///       angles of matrix_build) of the instance whose id is the JoltBodyParam.User: jolt_body_set(body, JoltBodyParam.User,
///       real(id)). Call it after jolt_world_update or jolt_world_step.
/// @param {Real} world
/// @returns {Real} how many moved
function jolt_world_sync(_world)
{
    var _n = jolt_world_count_moved(_world);
    if (_n == 0) return 0;
    var _b = jolt_scratch(_n * 48);
    _n = jolt_world_read_moved(_world, _b, 0);
    for (var _i = 0; _i < _n; _i++)
    {
        var _o = _i * 48, _id = buffer_peek(_b, _o + 8, buffer_f64);
        // instance ids start at 100000 (smaller numbers would mean a whole object); destroyed instances are skipped by `with`
        if (_id >= 100000) with (_id)
        {
            x = buffer_peek(_b, _o + 16, buffer_f32);
            y = buffer_peek(_b, _o + 20, buffer_f32);
            z = buffer_peek(_b, _o + 24, buffer_f32);
            rx = buffer_peek(_b, _o + 28, buffer_f32);
            ry = buffer_peek(_b, _o + 32, buffer_f32);
            rz = buffer_peek(_b, _o + 36, buffer_f32);
        }
    }
    return _n;
}

/// @func jolt_world_each_moved(world, callback)
/// @desc Calls callback(moved) for every body and character that moved. `moved` is one struct used again every time: body,
///       user, x, y, z, rx, ry, rz, speed, slot. For games that keep structs instead of instances.
/// @param {Real} world
/// @param {Function} callback
/// @returns {Real} how many moved
function jolt_world_each_moved(_world, _callback)
{
    static _moved = { body: 0, user: 0, x: 0, y: 0, z: 0, rx: 0, ry: 0, rz: 0, speed: 0, slot: 0 };
    var _n = jolt_world_count_moved(_world);
    if (_n == 0) return 0;
    var _b = jolt_buffer_create(_n * 48); // its own buffer: the callback may use the shared one
    _n = jolt_world_read_moved(_world, _b, 0);
    for (var _i = 0; _i < _n; _i++)
    {
        var _o = _i * 48;
        _moved.body = buffer_peek(_b, _o, buffer_f64);
        _moved.user = buffer_peek(_b, _o + 8, buffer_f64);
        _moved.x = buffer_peek(_b, _o + 16, buffer_f32);
        _moved.y = buffer_peek(_b, _o + 20, buffer_f32);
        _moved.z = buffer_peek(_b, _o + 24, buffer_f32);
        _moved.rx = buffer_peek(_b, _o + 28, buffer_f32);
        _moved.ry = buffer_peek(_b, _o + 32, buffer_f32);
        _moved.rz = buffer_peek(_b, _o + 36, buffer_f32);
        _moved.speed = buffer_peek(_b, _o + 40, buffer_f32);
        _moved.slot = buffer_peek(_b, _o + 44, buffer_s32);
        _callback(_moved);
    }
    buffer_delete(_b);
    return _n;
}

/// @func jolt_world_update_with(world, seconds, before_step)
/// @desc jolt_world_update for games with their own logic per fixed step (forces, input, platforms): calls
///       before_step(seconds_of_the_step) before every step. Plays the same at any frame rate.
/// @param {Real} world
/// @param {Real} seconds real time since the last call: delta_time / 1000000
/// @param {Function} before_step
/// @returns {Real} steps run
function jolt_world_update_with(_world, _seconds, _before_step)
{
    var _dt = 1 / jolt_world_get(_world, JoltWorldParam.StepRate), _n = jolt_world_update_begin(_world, _seconds);
    repeat (_n)
    {
        _before_step(_dt);
        jolt_world_update_step(_world);
    }
    return _n;
}

// ---------------------------------------------------------------------------------------------------------------------
// Events and hits
// ---------------------------------------------------------------------------------------------------------------------

/// @func jolt_world_each_event(world, callback)
/// @desc Calls callback(event) for every event of the last step or update. `event` is one struct used again for every
///       event: kind (JoltEvent), step, a, b, user_a, user_b, x, y, z, nx, ny, nz (from a to b), hit_speed. The callback may
///       create and destroy things.
/// @param {Real} world
/// @param {Function} callback
/// @returns {Real} how many events
function jolt_world_each_event(_world, _callback)
{
    static _event = { kind: 0, step: 0, a: 0, b: 0, user_a: 0, user_b: 0, x: 0, y: 0, z: 0, nx: 0, ny: 0, nz: 0, hit_speed: 0 };
    var _n = jolt_world_count_events(_world);
    if (_n == 0) return 0;
    var _b = jolt_buffer_create(_n * 72);
    _n = jolt_world_read_events(_world, _b, 0);
    for (var _i = 0; _i < _n; _i++)
    {
        var _o = _i * 72;
        _event.kind = buffer_peek(_b, _o, buffer_s32);
        _event.step = buffer_peek(_b, _o + 4, buffer_s32);
        _event.a = buffer_peek(_b, _o + 8, buffer_f64);
        _event.b = buffer_peek(_b, _o + 16, buffer_f64);
        _event.user_a = buffer_peek(_b, _o + 24, buffer_f64);
        _event.user_b = buffer_peek(_b, _o + 32, buffer_f64);
        _event.x = buffer_peek(_b, _o + 40, buffer_f32);
        _event.y = buffer_peek(_b, _o + 44, buffer_f32);
        _event.z = buffer_peek(_b, _o + 48, buffer_f32);
        _event.nx = buffer_peek(_b, _o + 52, buffer_f32);
        _event.ny = buffer_peek(_b, _o + 56, buffer_f32);
        _event.nz = buffer_peek(_b, _o + 60, buffer_f32);
        _event.hit_speed = buffer_peek(_b, _o + 64, buffer_f32);
        _callback(_event);
    }
    buffer_delete(_b);
    return _n;
}

/// @func jolt_hits_to_array(buffer, count, [offset])
/// @desc Hit records (jolt_raycast_all, jolt_raycast_many, jolt_shapecast_all, jolt_overlap..., jolt_character_read_contacts)
///       as an array of structs with the fields of JoltHit.
/// @param {Id.Buffer} buffer
/// @param {Real} count records in the buffer
/// @param {Real} [offset]
/// @returns {Array<Struct.JoltHit>}
function jolt_hits_to_array(_buffer, _count, _offset = 0)
{
    _count = clamp(_count, 0, (buffer_get_size(_buffer) - _offset) div 56); // the functions return how many there are, also when fewer fit
    var _list = array_create(_count);
    for (var _i = 0; _i < _count; _i++)
    {
        var _o = _offset + _i * 56, _hit = new JoltHit();
        _hit.body = buffer_peek(_buffer, _o, buffer_f64);
        _hit.user = buffer_peek(_buffer, _o + 8, buffer_f64);
        _hit.fraction = buffer_peek(_buffer, _o + 16, buffer_f32);
        _hit.distance = buffer_peek(_buffer, _o + 20, buffer_f32);
        _hit.x = buffer_peek(_buffer, _o + 24, buffer_f32);
        _hit.y = buffer_peek(_buffer, _o + 28, buffer_f32);
        _hit.z = buffer_peek(_buffer, _o + 32, buffer_f32);
        _hit.nx = buffer_peek(_buffer, _o + 36, buffer_f32);
        _hit.ny = buffer_peek(_buffer, _o + 40, buffer_f32);
        _hit.nz = buffer_peek(_buffer, _o + 44, buffer_f32);
        _hit.part = buffer_peek(_buffer, _o + 48, buffer_s32);
        _hit.triangle = buffer_peek(_buffer, _o + 52, buffer_s32);
        _list[_i] = _hit;
    }
    return _list;
}

// ---------------------------------------------------------------------------------------------------------------------
// Shapes
// ---------------------------------------------------------------------------------------------------------------------

/// @func jolt_points(points)
/// @desc Writes [x0, y0, z0, x1, y1, z1, ...] into the shared buffer (jolt_scratch) as the f32 numbers the extension reads.
/// @param {Array<Real>} points
/// @returns {Id.Buffer}
function jolt_points(_points)
{
    var _n = array_length(_points), _b = jolt_scratch(max(4, _n * 4));
    buffer_seek(_b, buffer_seek_start, 0);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_f32, _points[_i]);
    return _b;
}

/// @func jolt_shape_create_hull_array(points)
/// @desc A convex shape around [x0, y0, z0, x1, y1, z1, ...]
/// @param {Array<Real>} points
/// @returns {Real} shape
function jolt_shape_create_hull_array(_points)
{
    return jolt_shape_create_hull(jolt_points(_points), 0, 12, array_length(_points) div 3);
}

/// @func jolt_shape_create_mesh_vbuff(vertex_buffer, stride, [position_offset], [flip])
/// @desc Collision from a vertex buffer: a triangle list that is not frozen yet. stride: bytes per vertex of its format
///       (position 3D 12, normal 12, colour 4, texture coordinate 8).
/// @param {Id.VertexBuffer} vertex_buffer
/// @param {Real} stride
/// @param {Real} [position_offset] where the position is in a vertex. Default 0
/// @param {Bool} [flip] true when the triangles face the other way: things fall through them
/// @returns {Real} shape
function jolt_shape_create_mesh_vbuff(_vbuff, _stride, _position_offset = 0, _flip = false)
{
    var _n = vertex_get_number(_vbuff), _b = buffer_create_from_vertex_buffer(_vbuff, buffer_fixed, 1), _shape;
    if (!_flip) _shape = jolt_shape_create_mesh(_b, _position_offset, _stride, _n, _b, 0, 0, JoltIndex.None);
    else
    {
        var _index = jolt_buffer_create(max(4, _n * 4));
        for (var _i = 0; _i < _n; _i++) buffer_write(_index, buffer_u32, _i + (_i mod 3 == 1) - (_i mod 3 == 2));
        _shape = jolt_shape_create_mesh(_b, _position_offset, _stride, _n, _index, 0, _n, JoltIndex.U32);
        buffer_delete(_index);
    }
    buffer_delete(_b);
    return _shape;
}

/// @func jolt_shape_create_hull_vbuff(vertex_buffer, stride, [position_offset])
/// @desc The convex shape around the points of a vertex buffer, for moving bodies.
/// @param {Id.VertexBuffer} vertex_buffer
/// @param {Real} stride
/// @param {Real} [position_offset]
/// @returns {Real} shape
function jolt_shape_create_hull_vbuff(_vbuff, _stride, _position_offset = 0)
{
    var _b = buffer_create_from_vertex_buffer(_vbuff, buffer_fixed, 1), _shape = jolt_shape_create_hull(_b, _position_offset, _stride, vertex_get_number(_vbuff));
    buffer_delete(_b);
    return _shape;
}

// ---------------------------------------------------------------------------------------------------------------------
// Drawing
// ---------------------------------------------------------------------------------------------------------------------

/// @func jolt_vertex_format()
/// @desc The vertex format of jolt_shape_write_mesh and jolt_soft_write_mesh: position, normal, colour, texture coordinate.
/// @returns {Id.VertexFormat}
function jolt_vertex_format()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    return _format;
}

/// @func jolt_shape_to_vbuff(shape, [freeze])
/// @desc A picture of a shape (jolt_vertex_format). Draw it with the matrix of the body. undefined when there is nothing to draw.
/// @param {Real} shape
/// @param {Bool} [freeze] for things that stay. Default true
/// @returns {Id.VertexBuffer}
function jolt_shape_to_vbuff(_shape, _freeze = true)
{
    var _n = jolt_shape_count_vertices(_shape);
    if (_n <= 0) return undefined;
    var _b = jolt_scratch(_n * 36);
    jolt_shape_write_mesh(_shape, _b, 0);
    var _v = vertex_create_buffer_from_buffer_ext(_b, jolt_vertex_format(), 0, _n);
    if (_freeze) vertex_freeze(_v);
    return _v;
}

/// @func jolt_soft_to_vbuff(body, [vertex_buffer])
/// @desc The picture of a soft body now, in the world. Pass the last one to have it replaced.
/// @param {Real} body
/// @param {Id.VertexBuffer} [vertex_buffer]
/// @returns {Id.VertexBuffer}
function jolt_soft_to_vbuff(_body, _vbuff = undefined)
{
    var _n = jolt_soft_count_vertices(_body), _b = jolt_scratch(max(1, _n) * 36);
    if (_vbuff != undefined) vertex_delete_buffer(_vbuff);
    if (_n <= 0) return undefined;
    jolt_soft_write_mesh(_body, _b, 0);
    return vertex_create_buffer_from_buffer_ext(_b, jolt_vertex_format(), 0, _n);
}

/// @func jolt_matrix(buffer, slot)
/// @desc One of the matrices of jolt_world_write_matrices as an array for matrix_set(matrix_world, ...).
/// @param {Id.Buffer} buffer
/// @param {Real} slot
/// @returns {Array<Real>}
function jolt_matrix(_buffer, _slot)
{
    var _m = array_create(16), _o = _slot * 64;
    for (var _i = 0; _i < 16; _i++) _m[_i] = buffer_peek(_buffer, _o + _i * 4, buffer_f32);
    return _m;
}

/// @func jolt_body_matrix(body)
/// @desc The matrix of one body for matrix_set(matrix_world, ...). Many bodies: jolt_world_write_matrices and JoltBatch.
/// @param {Real} body
/// @returns {Array<Real>}
function jolt_body_matrix(_body)
{
    var _t = jolt_body_get_transform(_body);
    if (_t == undefined) return matrix_build_identity();
    return matrix_build(_t.x, _t.y, _t.z, _t.rx, _t.ry, _t.rz, 1, 1, 1);
}

/// @func jolt_world_draw(world, [flags], [x], [y], [z], [distance])
/// @desc Draws the physics for debugging, in a Draw event with a 3D camera.
/// @param {Real} world
/// @param {Real} [flags] JoltDebug values added together
/// @param {Real} [x] only what is near this place
/// @param {Real} [y]
/// @param {Real} [z]
/// @param {Real} [distance] 0 = everything
function jolt_world_draw(_world, _flags = JoltDebug.Standard, _x = 0, _y = 0, _z = 0, _distance = 0)
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    var _triangles = jolt_debug_build(_world, _flags, _x, _y, _z, _distance), _lines = jolt_debug_count_lines();
    var _b = jolt_scratch(max(1, _triangles, _lines) * 24);
    for (var _i = 0; _i < 2; _i++)
    {
        var _n = _i == 0 ? _triangles : _lines;
        if (_n <= 0) continue;
        if (_i == 0) jolt_debug_read_triangles(_b, 0);
        else jolt_debug_read_lines(_b, 0);
        var _v = vertex_create_buffer_from_buffer_ext(_b, _format, 0, _n);
        vertex_submit(_v, _i == 0 ? pr_trianglelist : pr_linelist, -1);
        vertex_delete_buffer(_v);
    }
}

#macro JOLT_BATCH 32 // copies in one draw call: the size of the arrays in shd_jolt

/// @func JoltBatch(shape)
/// @desc Draws thousands of bodies with the same picture, 32 in one draw call, straight from the buffer of
///       jolt_world_write_matrices. Give the bodies slots in a row. Uses the shader shd_jolt (jolt_shader_begin).
/// @param {Real} shape a shape, or undefined with a buffer of your own model
/// @param {Id.Buffer} [mesh] triangles as in jolt_vertex_format
/// @param {Real} [vertices]
function JoltBatch(_shape, _mesh = undefined, _vertices = 0) constructor
{
    vertices = _mesh == undefined ? max(0, jolt_shape_count_vertices(_shape)) : _vertices;
    var _bytes = vertices * 36, _all = jolt_buffer_create(max(36, _bytes * JOLT_BATCH));
    // the number of the copy goes into the alpha of the colour
    for (var _i = JOLT_BATCH - 1; _i >= 0; _i--)
    {
        if (_mesh == undefined) jolt_shape_write_mesh(_shape, _all, _i * _bytes);
        else jolt_buffer_copy(_mesh, 0, _bytes, _all, _i * _bytes);
        for (var _k = 0; _k < vertices; _k++) buffer_poke(_all, _i * _bytes + _k * 36 + 27, buffer_u8, _i);
    }
    vbuff = vertex_create_buffer_from_buffer_ext(_all, jolt_vertex_format(), 0, max(1, vertices * JOLT_BATCH));
    vertex_freeze(vbuff);
    buffer_delete(_all);

    /// @desc Between jolt_shader_begin and jolt_shader_end
    /// @param {Id.Buffer} matrices the buffer of jolt_world_write_matrices
    /// @param {Real} first slot
    /// @param {Real} count slots
    /// @param {Id.Buffer} [colors] 4 f32 for each of them: red, green, blue, strength of the pattern. Default: as set with jolt_shader_color
    /// @param {Pointer.Texture} [texture]
    static draw = function(_matrices, _first, _count, _colors = undefined, _texture = -1)
    {
        var _u = __jolt_uniforms();
        shader_set_uniform_f(_u.last, JOLT_BATCH - 1);
        for (var _i = 0; _i < _count; _i += JOLT_BATCH)
        {
            var _n = min(JOLT_BATCH, _count - _i);
            shader_set_uniform_f_buffer(_u.matrices, _matrices, (_first + _i) * 64, _n * 16);
            if (_colors != undefined) shader_set_uniform_f_buffer(_u.colors, _colors, _i * 16, _n * 4);
            vertex_submit_ext(vbuff, pr_trianglelist, _texture, 0, _n * vertices);
        }
        if (_colors != undefined) jolt_shader_color(c_white);
    };

    static destroy = function()
    {
        if (vbuff != undefined) vertex_delete_buffer(vbuff);
        vbuff = undefined;
    };
}

/// @ignore
function __jolt_uniforms()
{
    static _u = {
        matrices: shader_get_uniform(shd_jolt, "u_matrices"), colors: shader_get_uniform(shd_jolt, "u_colors"), last: shader_get_uniform(shd_jolt, "u_last"),
        sun: shader_get_uniform(shd_jolt, "u_sun"), light: shader_get_uniform(shd_jolt, "u_light"), shadow: shader_get_uniform(shd_jolt, "u_shadow"), texel: shader_get_uniform(shd_jolt, "u_texel"),
        ambient: shader_get_uniform(shd_jolt, "u_ambient"), fog: shader_get_uniform(shd_jolt, "u_fog"), map: shader_get_sampler_index(shd_jolt, "u_map")
    };
    return _u;
}

/// @func jolt_shader_begin(sun_x, sun_y, sun_z, [ambient], [fog_color], [fog_end], [shadow])
/// @desc Starts drawing with shd_jolt: one sun, some light from everywhere, fog, and shadows when you have a JoltShadow.
/// @param {Real} sun_x where the sunlight goes
/// @param {Real} sun_y
/// @param {Real} sun_z
/// @param {Real} [ambient] 0 to 1. Default 0.45
/// @param {Constant.Color} [fog_color]
/// @param {Real} [fog_end] 0 = no fog
/// @param {Struct.JoltShadow} [shadow]
function jolt_shader_begin(_x, _y, _z, _ambient = 0.45, _fog_color = c_white, _fog_end = 0, _shadow = undefined)
{
    var _u = __jolt_uniforms(), _length = max(0.000001, point_distance_3d(0, 0, 0, _x, _y, _z));
    shader_set(shd_jolt);
    shader_set_uniform_f(_u.sun, _x / _length, _y / _length, _z / _length);
    shader_set_uniform_f(_u.ambient, _ambient);
    shader_set_uniform_f(_u.fog, color_get_red(_fog_color) / 255, color_get_green(_fog_color) / 255, color_get_blue(_fog_color) / 255, _fog_end <= 0 ? 0 : 1 / _fog_end);
    var _on = _shadow != undefined && surface_exists(_shadow.map);
    shader_set_uniform_f(_u.shadow, _on ? 1 : 0);
    shader_set_uniform_f(_u.texel, _on ? 1 / _shadow.size : 0);
    if (_on)
    {
        shader_set_uniform_f_array(_u.light, _shadow.matrix);
        texture_set_stage(_u.map, surface_get_texture(_shadow.map));
        gpu_set_texfilter_ext(_u.map, false);
        gpu_set_texrepeat_ext(_u.map, false);
    }
    jolt_shader_color(c_white);
}

/// @func jolt_shader_end()
function jolt_shader_end()
{
    shader_reset();
}

/// @func jolt_shader_color(color, [pattern])
/// @desc Colour of what is drawn next. pattern: how strong the two-coloured pattern is that shows how things turn (0 to 1);
///       less than 0: a grid of 1 unit for the ground.
/// @param {Constant.Color} color
/// @param {Real} [pattern] Default 0
function jolt_shader_color(_color, _pattern = 0)
{
    static _list = array_create(JOLT_BATCH * 4);
    var _r = color_get_red(_color) / 255, _g = color_get_green(_color) / 255, _b = color_get_blue(_color) / 255;
    for (var _i = 0; _i < JOLT_BATCH * 4; _i += 4)
    {
        _list[_i] = _r;
        _list[_i + 1] = _g;
        _list[_i + 2] = _b;
        _list[_i + 3] = _pattern;
    }
    shader_set_uniform_f_array(__jolt_uniforms().colors, _list);
}

/// @func jolt_shader_draw(vertex_buffer, matrix, [texture])
/// @desc Draws one vertex buffer (jolt_vertex_format) with shd_jolt.
/// @param {Id.VertexBuffer} vertex_buffer
/// @param {Array<Real>} matrix jolt_body_matrix, or matrix_build_identity() for soft bodies
/// @param {Pointer.Texture} [texture]
function jolt_shader_draw(_vbuff, _matrix, _texture = -1)
{
    if (_vbuff == undefined) return;
    var _u = __jolt_uniforms();
    shader_set_uniform_f(_u.last, 0);
    shader_set_uniform_f_array(_u.matrices, _matrix);
    vertex_submit(_vbuff, pr_trianglelist, _texture);
}

/// @func JoltShadow([size])
/// @desc A shadow map for shd_jolt: in the Draw event, begin(...), draw everything that throws shadows as usual, finish();
///       then pass it to jolt_shader_begin.
/// @param {Real} [size] pixels. Default 2048
function JoltShadow(_size = 2048) constructor
{
    size = _size;
    map = -1;
    blank = -1;
    matrix = matrix_build_identity();

    /// @desc x, y, z: middle of what gets shadows. radius: how far around it. sun_x, sun_y, sun_z: where the sunlight goes
    static start = function(_x, _y, _z, _radius, _sun_x, _sun_y, _sun_z)
    {
        if (!surface_exists(map)) map = surface_create(size, size);
        if (!surface_exists(blank)) blank = surface_create(1, 1);
        var _length = max(0.000001, point_distance_3d(0, 0, 0, _sun_x, _sun_y, _sun_z));
        _sun_x /= _length;
        _sun_y /= _length;
        _sun_z /= _length;
        // whole pixels of the map, so that shadows don't shimmer while the middle moves
        var _pixel = _radius * 2 / size, _side = abs(_sun_z) > 0.99, _ux = _side ? 1 : 0, _uz = _side ? 0 : 1;
        var _view = matrix_build_lookat(0, 0, 0, _sun_x, _sun_y, _sun_z, _ux, 0, _uz), _p = matrix_transform_vertex(_view, _x, _y, _z);
        _p[0] = floor(_p[0] / _pixel) * _pixel;
        _p[1] = floor(_p[1] / _pixel) * _pixel;
        _view[12] -= _p[0];
        _view[13] -= _p[1];
        _view[14] -= _p[2] - _radius * 2;
        // places in the map (0 to 1) and depth (0 to 1) by hand. Direct3D's surfaces begin at the top, OpenGL's at the bottom; a browser
        // on Windows says os_windows too, and has OpenGL
        var _s = 0.5 / _radius, _d = 0.25 / _radius;
        var _top = os_browser == browser_not_a_browser && (os_type == os_windows || os_type == os_gdk || os_type == os_xboxone || os_type == os_xboxseriesxs) ? -1 : 1;
        for (var _i = 0; _i < 4; _i++)
        {
            matrix[_i * 4] = _view[_i * 4] * _s + (_i == 3 ? 0.5 : 0);
            matrix[_i * 4 + 1] = _view[_i * 4 + 1] * _s * _top + (_i == 3 ? 0.5 : 0);
            matrix[_i * 4 + 2] = _view[_i * 4 + 2] * _d;
            matrix[_i * 4 + 3] = _i == 3 ? 1 : 0;
        }
        before = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world), gpu_get_blendenable(), gpu_get_cullmode(), gpu_get_ztestenable(), gpu_get_zwriteenable()];
        surface_set_target(map);
        draw_clear_alpha(c_white, 1);
        matrix_set(matrix_world, matrix_build_identity());
        matrix_set(matrix_view, _view);
        matrix_set(matrix_projection, matrix_build_projection_ortho(_radius * 2, _radius * 2, 0.001 * _radius, _radius * 4));
        gpu_set_blendenable(false);
        gpu_set_cullmode(cull_noculling);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        jolt_shader_begin(_sun_x, _sun_y, _sun_z);
        var _u = __jolt_uniforms();
        shader_set_uniform_f_array(_u.light, matrix);
        shader_set_uniform_f(_u.shadow, -1);
        // the map is still the shader's texture from the last frame. Browsers draw nothing into a surface that is also being read
        texture_set_stage(_u.map, surface_get_texture(blank));
    };

    static finish = function()
    {
        shader_reset();
        surface_reset_target();
        matrix_set(matrix_view, before[0]);
        matrix_set(matrix_projection, before[1]);
        matrix_set(matrix_world, before[2]);
        gpu_set_blendenable(before[3]);
        gpu_set_cullmode(before[4]);
        gpu_set_ztestenable(before[5]);
        gpu_set_zwriteenable(before[6]);
    };

    static destroy = function()
    {
        if (surface_exists(map)) surface_free(map);
        if (surface_exists(blank)) surface_free(blank);
    };
}

// HTML5: bytes the extension writes don't move the used size of the shared buffer for returned structs, and GameMaker
// refuses to read past it there. Filling it once at the start makes the used size the whole size
if (os_browser != browser_not_a_browser && extension_exists("GMJolt"))
{
    var _jt_ret = __ext_core_get_ret_buffer();
    buffer_fill(_jt_ret, 0, buffer_u8, 0, buffer_get_size(_jt_ret));
}
