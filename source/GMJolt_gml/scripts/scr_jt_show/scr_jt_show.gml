// The showcase of the demo: thousands of glossy blocks in a photo studio. Two scenes: a flower of growing dominoes, and a castle
// under fire. The physics is what the extension does by itself; the look is shd_jt_show, which a game may copy.

#macro SHOW_FLOOR 95

/// Phones and browsers draw the showcase at its normal size
function demo_small() { return os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios; }

/// A block with round edges, as jolt_vertex_format wants it
function show_block(_w, _d, _h, _round)
{
    static _faces = [[0, 1, 2], [1, 2, 0], [2, 0, 1]]; // the axis that looks out, and the two along the face
    var _b = buffer_create(324 * 36, buffer_fixed, 1), _half = [_w / 2, _d / 2, _h / 2];
    for (var _f = 0; _f < 6; _f++)
    {
        var _axes = _faces[_f div 2], _side = _f & 1 ? 1 : -1;
        for (var _y = 0; _y < 3; _y++) for (var _x = 0; _x < 3; _x++) for (var _k = 0; _k < 6; _k++)
        {
            var _p = [0, 0, 0], _n = [0, 0, 0], _length = 0;
            _p[_axes[0]] = _half[_axes[0]] * _side;
            for (var _i = 1; _i < 3; _i++)
            {
                var _g = _i == 1 ? _x + (_k == 1 || _k == 2 || _k == 4) : _y + (_k == 2 || _k == 4 || _k == 5), _s = _half[_axes[_i]];
                _p[_axes[_i]] = _g == 0 ? -_s : (_g == 1 ? -_s + _round : (_g == 2 ? _s - _round : _s));
            }
            for (var _i = 0; _i < 3; _i++)
            {
                _n[_i] = _p[_i] - clamp(_p[_i], -_half[_i] + _round, _half[_i] - _round);
                _length += _n[_i] * _n[_i];
            }
            _length = sqrt(_length);
            for (var _i = 0; _i < 3; _i++)
            {
                _n[_i] /= _length;
                buffer_write(_b, buffer_f32, clamp(_p[_i], -_half[_i] + _round, _half[_i] - _round) + _n[_i] * _round);
            }
            for (var _i = 0; _i < 3; _i++) buffer_write(_b, buffer_f32, _n[_i]);
            buffer_write(_b, buffer_u32, $ffffffff);
            buffer_write(_b, buffer_f32, 0);
            buffer_write(_b, buffer_f32, 0);
        }
    }
    var _batch = new JoltBatch(undefined, _b, 324);
    buffer_delete(_b);
    return _batch;
}

/// kind: 0 dominoes, 1 castle. auto: every frame is a 60th of a second, for recording
function ShowScene(_kind, _auto) constructor
{
    kind = _kind;
    auto = _auto;
    random_set_seed(11);
    world = jolt_world_create_def({ gravity_z: -9.81, max_bodies: 8192, max_contacts: 40000 });
    groups = []; // batch, first slot, count, metal, roughness
    shapes = [];
    count = 0;
    time = 0;
    speed = 1;
    ms = 0;
    turn = 0;
    next_ball = 0;
    balls = [];
    eye = [0, 0, 5];
    colors = jolt_buffer_create(8192 * 16);
    matrices = jolt_buffer_create(8192 * 64);
    var _ground = jolt_shape_create_box(400, 400, 2, -1), _body = jolt_body_create(world, _ground, JoltBody.Static, 0, 0, -1, 0, 0, 0);
    jolt_body_set(_body, JoltBodyParam.Friction, 0.7);
    array_push(shapes, _ground);
    first = [];

    static paint = function(_slot, _color)
    {
        buffer_poke(colors, _slot * 16, buffer_f32, color_get_red(_color) / 255);
        buffer_poke(colors, _slot * 16 + 4, buffer_f32, color_get_green(_color) / 255);
        buffer_poke(colors, _slot * 16 + 8, buffer_f32, color_get_blue(_color) / 255);
        buffer_poke(colors, _slot * 16 + 12, buffer_f32, 0);
    };

    if (kind == 0)
    {
        // rings of dominoes, every ring 7 % bigger than the last: 64 arms fall outwards at the same time
        var _r = 3.2, _arms = 64, _h = 0.62, _lean = 0;
        for (var _k = 0; _k < 36; _k++)
        {
            var _shape = jolt_shape_create_box(_h * 0.16, _h * 0.46, _h, -1);
            array_push(shapes, _shape);
            array_push(groups, [show_block(_h * 0.16, _h * 0.46, _h, _h * 0.03), count, _arms, 0, 0.28]);
            for (var _i = 0; _i < _arms; _i++)
            {
                var _a = _i * 360 / _arms + _lean;
                _body = jolt_body_create_def(world, { shape: _shape, x: dcos(_a) * _r, y: dsin(_a) * _r, z: _h / 2, rz: -_a - 14, slot: count, friction: 0.35, bounce: 0.05, asleep: true });
                if (_k == 0) array_push(first, [_body, _a]);
                paint(count, make_color_hsv(((_i / _arms + _k * 0.012) mod 1) * 255, 205 - _k * 1.5, 250));
                count++;
            }
            _r += _h * 0.43;
            _lean += 1.35;
            _h *= 1.07;
        }
    }
    else
    {
        brick = jolt_shape_create_box(0.98, 0.62, 0.5, -1);
        jolt_shape_set(brick, JoltShapeParam.Density, 300);
        array_push(shapes, brick);
        var _towers = [[-9, -9], [9, -9], [9, 9], [-9, 9]];
        for (var _t = 0; _t < 4; _t++) tower(_towers[_t][0], _towers[_t][1], 18, 20, _t * 0.25);
        tower(0, 0, 26, 32, 0.12);
        for (var _w = 0; _w < 4; _w++) for (var _z = 0; _z < 13; _z++) for (var _i = 0; _i < 11 + (_z & 1); _i++)
        {
            if (_z == 12 && _i & 1) continue; // battlements
            var _along = (_i - 5 - (_z & 1) * 0.5) * 1.0, _x = _w == 0 ? _along : (_w == 1 ? 9 : (_w == 2 ? _along : -9)), _y = _w == 0 ? -9 : (_w == 1 ? _along : (_w == 2 ? 9 : _along));
            add_brick(_x, _y, 0.25 + _z * 0.5, _w & 1 ? 90 : 0, merge_color(#ff5a5f, #ffd166, _z / 13));
        }
        array_push(groups, [show_block(0.98, 0.62, 0.5, 0.045), 0, count, 0, 0.26]);
        // cannon balls of steel, switched off until they fly
        var _ball = jolt_shape_create_sphere(0.95), _from = count;
        jolt_shape_set(_ball, JoltShapeParam.Density, 2600);
        array_push(shapes, _ball);
        repeat (24)
        {
            _body = jolt_body_create_def(world, { shape: _ball, z: -60, slot: count, bullet: true, friction: 0.5 });
            jolt_body_set(_body, JoltBodyParam.Enabled, 0);
            array_push(balls, _body);
            paint(count, #e8ecf4);
            count++;
        }
        array_push(groups, [new JoltBatch(_ball), _from, 24, 1, 0.16]);
    }
    blocks = count - array_length(balls);
    jolt_world_optimize(world);

    static add_brick = function(_x, _y, _z, _angle, _color)
    {
        jolt_body_create_def(world, { shape: brick, x: _x, y: _y, z: _z, rz: -_angle, slot: count, friction: 0.65, asleep: true });
        paint(count, _color);
        count++;
    };
    static tower = function(_x, _y, _n, _layers, _hue)
    {
        var _r = _n * 1.06 / (2 * pi);
        for (var _z = 0; _z < _layers; _z++) for (var _i = 0; _i < _n; _i++)
        {
            if (_z == _layers - 1 && _i & 1) continue;
            var _a = (_i + (_z & 1) * 0.5) * 360 / _n;
            add_brick(_x + dcos(_a) * _r, _y + dsin(_a) * _r, 0.25 + _z * 0.5, _a + 90, make_color_hsv(((_hue + 0.52 + _z / _layers * 0.2) mod 1) * 255, 190, 250));
        }
    };

    static fire = function(_x, _y, _z, _to_x, _to_y, _to_z, _speed)
    {
        var _b = balls[next_ball], _l = point_distance_3d(_x, _y, _z, _to_x, _to_y, _to_z);
        next_ball = (next_ball + 1) mod array_length(balls);
        jolt_body_set(_b, JoltBodyParam.Enabled, 1);
        jolt_body_set_position(_b, _x, _y, _z);
        jolt_body_set_velocity(_b, (_to_x - _x) / _l * _speed, (_to_y - _y) / _l * _speed, (_to_z - _z) / _l * _speed + 9.81 * _l / _speed / 2);
    };

    // what happens when (seconds of the world)
    events = kind == 0 ? [[1, function() { for (var _i = 0; _i < array_length(first); _i++) jolt_body_set_velocity(first[_i][0], dcos(first[_i][1]) * 0.9, dsin(first[_i][1]) * 0.9, 0); }]]
        : [[0.9, function() { fire(-34, -30, 6, -9, -9, 4, 38); }], [1.5, function() { fire(34, -34, 7, 9, -9, 3.5, 38); }],
           [2.3, function() { fire(0, -44, 7, 0, 0, 5, 42); }], [2.5, function() { fire(-5, -44, 6, -4, -9, 3, 42); }], [2.7, function() { fire(6, -44, 6, 4, -9, 3, 42); }],
           [4.0, function() { fire(-40, 10, 9, -9, 9, 4, 42); fire(40, 12, 9, 9, 9, 4, 42); }], [4.6, function() { fire(-12, -42, 10, 0, 0, 8, 46); }]];

    static step = function()
    {
        var _dt = auto ? 1 / 60 : min(0.05, delta_time / 1000000);
        if (kind == 0) speed = turn < 1 ? 1 : 1.9;
        // slow motion around the first hits
        if (kind == 1) speed = time < 1.35 ? 1 : (time < 1.95 ? 0.35 : (time < 3.1 ? 1 : (time < 3.6 ? 0.3 : 1)));
        time += _dt * speed;
        turn += _dt;
        while (array_length(events) > 0 && time >= events[0][0])
        {
            var _go = method(self, events[0][1]);
            array_delete(events, 0, 1);
            _go();
        }
        if (!auto && kind == 1 && mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 44)
            fire(eye[0], eye[1], eye[2], random_range(-9, 9), random_range(-9, 9), random_range(2, 8), 44);
        var _t = get_timer();
        jolt_world_update(world, _dt * speed);
        jolt_world_write_matrices(world, matrices, 0, 0, false);
        _t = (get_timer() - _t) / 1000;
        ms = lerp(ms, _t, 0.1);
        if (auto) show_debug_message($"JT SHOW {kind} {string_format(turn, 0, 2)} s: {blocks} blocks, {jolt_world_get(world, JoltWorldParam.MovingBodies)} moving, physics {string_format(_t, 0, 2)} ms, steps {jolt_world_get(world, JoltWorldParam.Steps)}");
    };

    camera = camera_create();
    shadow = new JoltShadow(4096);
    above = new JoltShadow(1024);
    sun = [0.50, 0.42, -0.76];
    mirror = -1;
    floor_mesh = jolt_shape_to_vbuff(jolt_shape_create_box(SHOW_FLOOR * 2, SHOW_FLOOR * 2, 0.02, -1));
    u = {};
    var _names = ["u_matrices", "u_colors", "u_last", "u_sun", "u_light", "u_shadow", "u_texel", "u_eye", "u_above", "u_floor", "u_metal"];
    for (var _i = 0; _i < array_length(_names); _i++) u[$ _names[_i]] = shader_get_uniform(shd_jt_show, _names[_i]);
    map_sun = shader_get_sampler_index(shd_jt_show, "u_map");
    map_above = shader_get_sampler_index(shd_jt_show, "u_map2");
    map_mirror = shader_get_sampler_index(shd_jt_show, "u_mirror");

    /// into a shadow map: the extension's own shader
    static draw_plain = function() { for (var _i = 0; _i < array_length(groups); _i++) groups[_i][0].draw(matrices, groups[_i][1], groups[_i][2]); };

    static set_texture = function(_stage, _surface, _filter)
    {
        texture_set_stage(_stage, surface_get_texture(_surface));
        gpu_set_texfilter_ext(_stage, _filter);
        gpu_set_texrepeat_ext(_stage, false);
    };
    static begin_show = function()
    {
        var _l = point_distance_3d(0, 0, 0, sun[0], sun[1], sun[2]);
        shader_set(shd_jt_show);
        shader_set_uniform_f(u.u_sun, sun[0] / _l, sun[1] / _l, sun[2] / _l);
        shader_set_uniform_f_array(u.u_light, shadow.matrix);
        shader_set_uniform_f_array(u.u_above, above.matrix);
        shader_set_uniform_f(u.u_shadow, 1);
        shader_set_uniform_f(u.u_texel, 1 / shadow.size);
        shader_set_uniform_f_array(u.u_eye, eye);
        set_texture(map_sun, shadow.map, false);
        set_texture(map_above, above.map, false);
    };
    static draw_blocks = function()
    {
        shader_set_uniform_f(u.u_floor, 0, 0, 0, SHOW_FLOOR);
        shader_set_uniform_f(u.u_last, 31);
        for (var _i = 0; _i < array_length(groups); _i++)
        {
            var _g = groups[_i];
            shader_set_uniform_f(u.u_metal, _g[3], _g[4], 0, 0);
            for (var _k = 0; _k < _g[2]; _k += 32)
            {
                var _n = min(32, _g[2] - _k);
                shader_set_uniform_f_buffer(u.u_matrices, matrices, (_g[1] + _k) * 64, _n * 16);
                shader_set_uniform_f_buffer(u.u_colors, colors, (_g[1] + _k) * 16, _n * 4);
                vertex_submit_ext(_g[0].vbuff, pr_trianglelist, -1, 0, _n * _g[0].vertices);
            }
        }
    };

    static place_camera = function()
    {
        var _to, _a, _far, _high;
        if (kind == 0) // from the first domino up to the whole flower
        {
            var _k = clamp((turn - 0.8) / 7, 0, 1);
            _k = _k * _k * (3 - 2 * _k);
            _a = 215 + turn * 9;
            _far = lerp(8.5, 50, _k);
            _high = lerp(3.0, 36, _k);
            _to = [0, 0, lerp(0.6, -1, _k)];
        }
        else
        {
            _a = 246 + turn * 5.5;
            _far = 41 - 5 * dsin(min(90, turn * 12));
            _high = 15 + turn * 0.6;
            _to = [0, 0, 5.4];
        }
        eye = [_to[0] + dcos(_a) * _far, _to[1] + dsin(_a) * _far, _high];
        view = matrix_build_lookat(eye[0], eye[1], eye[2], _to[0], _to[1], _to[2], 0, 0, 1);
        projection = matrix_build_projection_perspective_fov(-42, -DEMO_W / DEMO_H, 0.3, 400);
    };

    static draw_world = function()
    {
        var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface), _r = kind == 0 ? 44 : 30;
        place_camera();
        shadow.start(0, 0, 2, _r, sun[0], sun[1], sun[2]);
        draw_plain();
        shadow.finish();
        above.start(0, 0, 2, _r, 0, 0, -1);
        draw_plain();
        above.finish();
        gpu_set_blendenable(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(cull_noculling);

        // the scene upside down, for the floor
        if (surface_exists(mirror) && surface_get_width(mirror) != _w) surface_free(mirror);
        if (!surface_exists(mirror)) mirror = surface_create(_w, _h);
        surface_set_target(mirror);
        draw_clear(#0f1020);
        camera_set_view_mat(camera, view);
        camera_set_proj_mat(camera, projection);
        camera_apply(camera);
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1));
        begin_show();
        set_texture(map_mirror, above.map, false);
        draw_blocks();
        shader_reset();
        surface_reset_target();

        matrix_set(matrix_world, matrix_build_identity());
        draw_clear(#0f1020);
        camera_apply(camera);
        begin_show();
        set_texture(map_mirror, mirror, true);
        draw_blocks();
        shader_set_uniform_f(u.u_floor, 1, 1 / _w, 1 / _h, SHOW_FLOOR);
        shader_set_uniform_f(u.u_metal, 0, 0.35, 0, 0);
        shader_set_uniform_f(u.u_last, 0);
        shader_set_uniform_f_array(u.u_matrices, matrix_build(0, 0, -0.01, 0, 0, 0, 1, 1, 1));
        shader_set_uniform_f(u.u_colors, 1, 1, 1, 0);
        vertex_submit(floor_mesh, pr_trianglelist, -1);
        shader_reset();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_blendenable(true);
    };
    static draw = function()
    {
        if (auto) return;
        demo_text(24, 56, $"{blocks} blocks, {jolt_world_get(world, JoltWorldParam.MovingBodies)} moving   physics {string_format(ms, 0, 1)} ms   {fps} fps", c_white, 1.4);
        demo_text(24, 86, kind == 0 ? "R: again   N: the castle" : "click: fire   R: again   N: the dominoes", #aab4cc);
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(groups); _i++) groups[_i][0].destroy();
        vertex_delete_buffer(floor_mesh);
        shadow.destroy();
        above.destroy();
        if (surface_exists(mirror)) surface_free(mirror);
        camera_destroy(camera);
        jolt_destroy_all();
        buffer_delete(colors);
        buffer_delete(matrices);
    };
}
