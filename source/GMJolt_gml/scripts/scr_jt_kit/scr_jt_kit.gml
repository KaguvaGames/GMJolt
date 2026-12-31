// The toy workshop of the demo: models made in code (ToyMesh), and a world with a table, a lamp, soft shadows and a camera with a
// lens (ToyScene). The pages in scr_jt_toys build their toys with it. The physics is what the extension does by itself

// what things are made of: x of the texture coordinate, see shd_jt_toy
enum Toy { Paint, Wood, Brass, Steel, Rubber, Cloth, Glow, PaintedWood, Jelly, Paper, Table, Walls, Balloon }

#macro TOY_SLOTS 16384
#macro TOY_RED #c23a22
#macro TOY_CREAM #f0ddb4
#macro TOY_TEAL #1d7f7c
#macro TOY_YELLOW #e5a020
#macro TOY_NAVY #27416f
#macro TOY_GREEN #5a8a3a
#macro TOY_PINE #d9a566
#macro TOY_OAK #b67c42
#macro TOY_DARK #5b3820

/// A model from simple parts. Set what the next part is made of with use(), and where it goes with place()
function ToyMesh() constructor
{
    data = buffer_create(36 * 1024, buffer_grow, 1);
    count = 0;
    color = c_white;
    what = Toy.Paint;
    code = 0;
    m = matrix_build_identity();

    /// tint: takes the colour of the copy. axis: where the grain of the wood runs, 0 x, 1 y, 2 z
    static use = function(_what, _color = c_white, _tint = false, _axis = 0)
    {
        what = _what;
        color = _color;
        code = (_tint ? 1 : 0) + _axis * 2;
        return self;
    };
    static place = function(_x = 0, _y = 0, _z = 0, _rx = 0, _ry = 0, _rz = 0)
    {
        m = matrix_build(_x, _y, _z, _rx, _ry, _rz, 1, 1, 1);
        return self;
    };
    static point = function(_x, _y, _z, _nx, _ny, _nz)
    {
        buffer_write(data, buffer_f32, _x * m[0] + _y * m[4] + _z * m[8] + m[12]);
        buffer_write(data, buffer_f32, _x * m[1] + _y * m[5] + _z * m[9] + m[13]);
        buffer_write(data, buffer_f32, _x * m[2] + _y * m[6] + _z * m[10] + m[14]);
        buffer_write(data, buffer_f32, _nx * m[0] + _ny * m[4] + _nz * m[8]);
        buffer_write(data, buffer_f32, _nx * m[1] + _ny * m[5] + _nz * m[9]);
        buffer_write(data, buffer_f32, _nx * m[2] + _ny * m[6] + _nz * m[10]);
        buffer_write(data, buffer_u32, color | $ff000000);
        buffer_write(data, buffer_f32, what);
        buffer_write(data, buffer_f32, code);
        count++;
    };
    /// a, b, c, d: [x, y, z, normal x, y, z] around the edge
    static quad = function(_a, _b, _c, _d)
    {
        point(_a[0], _a[1], _a[2], _a[3], _a[4], _a[5]);
        point(_b[0], _b[1], _b[2], _b[3], _b[4], _b[5]);
        point(_c[0], _c[1], _c[2], _c[3], _c[4], _c[5]);
        point(_a[0], _a[1], _a[2], _a[3], _a[4], _a[5]);
        point(_c[0], _c[1], _c[2], _c[3], _c[4], _c[5]);
        point(_d[0], _d[1], _d[2], _d[3], _d[4], _d[5]);
    };
    static box = function(_w, _d, _h, _round = 0.04)
    {
        static _faces = [[0, 1, 2], [1, 2, 0], [2, 0, 1]];
        var _half = [_w / 2, _d / 2, _h / 2];
        _round = min(_round, _half[0] * 0.95, _half[1] * 0.95, _half[2] * 0.95);
        for (var _f = 0; _f < 6; _f++)
        {
            var _axes = _faces[_f div 2], _side = _f & 1 ? 1 : -1, _grid = [];
            for (var _i = 0; _i < 16; _i++)
            {
                var _p = [0, 0, 0], _n = [0, 0, 0], _length = 0, _out = [0, 0, 0, 0, 0, 0];
                _p[_axes[0]] = _half[_axes[0]] * _side;
                for (var _k = 1; _k < 3; _k++)
                {
                    var _g = _k == 1 ? _i mod 4 : _i div 4, _s = _half[_axes[_k]];
                    _p[_axes[_k]] = _g == 0 ? -_s : (_g == 1 ? -_s + _round : (_g == 2 ? _s - _round : _s));
                }
                for (var _k = 0; _k < 3; _k++)
                {
                    _n[_k] = _p[_k] - clamp(_p[_k], -_half[_k] + _round, _half[_k] - _round);
                    _length += _n[_k] * _n[_k];
                }
                _length = sqrt(_length);
                for (var _k = 0; _k < 3; _k++)
                {
                    _out[_k + 3] = _n[_k] / _length;
                    _out[_k] = clamp(_p[_k], -_half[_k] + _round, _half[_k] - _round) + _out[_k + 3] * _round;
                }
                _grid[_i] = _out;
            }
            for (var _y = 0; _y < 3; _y++) for (var _x = 0; _x < 3; _x++) quad(_grid[_y * 4 + _x], _grid[_y * 4 + _x + 1], _grid[_y * 4 + _x + 5], _grid[_y * 4 + _x + 4]);
        }
        return self;
    };
    /// Turned on a lathe around z: [radius, z, radius, z, ...] from below to above. sx, sy make it oval
    static lathe = function(_line, _sides = 24, _sx = 1, _sy = 1)
    {
        var _n = array_length(_line) div 2 - 1, _nr = [], _nz = [];
        for (var _i = 0; _i < _n; _i++)
        {
            var _dr = _line[_i * 2 + 2] - _line[_i * 2], _dz = _line[_i * 2 + 3] - _line[_i * 2 + 1], _l = max(0.00001, point_distance(0, 0, _dr, _dz));
            _nr[_i] = _dz / _l;
            _nz[_i] = -_dr / _l;
        }
        for (var _i = 0; _i < _n; _i++)
        {
            var _r = [_nr[_i], _nr[_i]], _z = [_nz[_i], _nz[_i]];
            for (var _e = 0; _e < 2; _e++) // round where the line bends a little, an edge where it bends much
            {
                var _k = _i + (_e == 0 ? -1 : 1);
                if (_k < 0 || _k >= _n || _nr[_i] * _nr[_k] + _nz[_i] * _nz[_k] < 0.62) continue;
                var _a = _nr[_i] + _nr[_k], _b = _nz[_i] + _nz[_k], _l = point_distance(0, 0, _a, _b);
                _r[_e] = _a / _l;
                _z[_e] = _b / _l;
            }
            var _last = undefined;
            for (var _s = 0; _s <= _sides; _s++)
            {
                var _c = dcos(_s * 360 / _sides), _d = dsin(_s * 360 / _sides), _now = [];
                for (var _e = 0; _e < 2; _e++)
                {
                    var _x = _c / _sx * _r[_e], _y = _d / _sy * _r[_e], _l = max(0.00001, point_distance_3d(0, 0, 0, _x, _y, _z[_e])), _rr = _line[(_i + _e) * 2];
                    _now[_e] = [_c * _rr * _sx, _d * _rr * _sy, _line[(_i + _e) * 2 + 1], _x / _l, _y / _l, _z[_e] / _l];
                }
                if (_last != undefined) quad(_last[0], _now[0], _now[1], _last[1]);
                _last = _now;
            }
        }
        return self;
    };
    static ball = function(_r, _sides = 20, _sx = 1, _sy = 1, _sz = 1)
    {
        var _line = [], _n = _sides div 2;
        for (var _i = 0; _i <= _n; _i++) array_push(_line, dsin(_i * 180 / _n) * _r, -dcos(_i * 180 / _n) * _r * _sz);
        return lathe(_line, _sides, _sx, _sy);
    };
    static cylinder = function(_r, _h, _sides = 24, _round = 0.03) { return lathe([0, -_h / 2, _r - _round, -_h / 2, _r - _round * 0.3, -_h / 2 + _round * 0.3, _r, -_h / 2 + _round, _r, _h / 2 - _round, _r - _round * 0.3, _h / 2 - _round * 0.3, _r - _round, _h / 2, 0, _h / 2], _sides); };
    /// A toothed (or any) outline [x, y, ...] with a round hole, thick along z
    static ring = function(_out, _inner, _thick, _round = 0.03)
    {
        var _n = array_length(_out) div 2, _h = _thick / 2;
        for (var _i = 0; _i < _n; _i++)
        {
            var _j = (_i + 1) mod _n, _ax = _out[_i * 2], _ay = _out[_i * 2 + 1], _bx = _out[_j * 2], _by = _out[_j * 2 + 1];
            var _l = max(0.00001, point_distance(_ax, _ay, _bx, _by)), _nx = (_by - _ay) / _l, _ny = -(_bx - _ax) / _l;
            var _ra = point_distance(0, 0, _ax, _ay), _rb = point_distance(0, 0, _bx, _by), _sa = 1 - _round / _ra, _sb = 1 - _round / _rb;
            quad([_ax, _ay, -_h + _round, _nx, _ny, 0], [_bx, _by, -_h + _round, _nx, _ny, 0], [_bx, _by, _h - _round, _nx, _ny, 0], [_ax, _ay, _h - _round, _nx, _ny, 0]);
            for (var _s = -1; _s <= 1; _s += 2)
            {
                quad([_ax, _ay, _s * (_h - _round), _nx * 0.7, _ny * 0.7, _s * 0.7], [_bx, _by, _s * (_h - _round), _nx * 0.7, _ny * 0.7, _s * 0.7], [_bx * _sb, _by * _sb, _s * _h, 0, 0, _s], [_ax * _sa, _ay * _sa, _s * _h, 0, 0, _s]);
                quad([_ax * _sa, _ay * _sa, _s * _h, 0, 0, _s], [_bx * _sb, _by * _sb, _s * _h, 0, 0, _s], [_bx / _rb * _inner, _by / _rb * _inner, _s * _h, 0, 0, _s], [_ax / _ra * _inner, _ay / _ra * _inner, _s * _h, 0, 0, _s]);
            }
            if (_inner > 0) quad([_ax / _ra * _inner, _ay / _ra * _inner, -_h, -_ax / _ra, -_ay / _ra, 0], [_bx / _rb * _inner, _by / _rb * _inner, -_h, -_bx / _rb, -_by / _rb, 0], [_bx / _rb * _inner, _by / _rb * _inner, _h, -_bx / _rb, -_by / _rb, 0], [_ax / _ra * _inner, _ay / _ra * _inner, _h, -_ax / _ra, -_ay / _ra, 0]);
        }
        return self;
    };
    /// A gear around z with spokes and a hub
    static gear = function(_teeth, _radius, _thick, _spokes = 5)
    {
        var _out = [], _part = 360 / _teeth, _high = _radius * 2 / _teeth;
        for (var _i = 0; _i < _teeth; _i++)
        {
            static _at = [-0.36, -0.25, -0.13, 0.13, 0.25, 0.36], _up = [-1.15, 0, 0.95, 0.95, 0, -1.15];
            for (var _k = 0; _k < 6; _k++) array_push(_out, dcos((_i + _at[_k]) * _part) * (_radius + _up[_k] * _high), dsin((_i + _at[_k]) * _part) * (_radius + _up[_k] * _high));
        }
        ring(_out, _radius * 0.74, _thick);
        var _keep = m;
        for (var _i = 0; _i < _spokes; _i++)
        {
            m = matrix_multiply(matrix_build(_radius * 0.42, 0, 0, 0, 0, 0, 1, 1, 1), matrix_multiply(matrix_build(0, 0, 0, 0, 0, _i * 360 / _spokes, 1, 1, 1), _keep));
            box(_radius * 0.70, _radius * 0.13, _thick * 0.62, 0.03);
        }
        m = _keep;
        return cylinder(_radius * 0.20, _thick * 1.5, 20, 0.04);
    };
    /// Along points [x, y, z, ...]: a rope, a wire, a rail
    static tube = function(_p, _r, _sides = 8)
    {
        var _n = array_length(_p) div 3, _last = undefined;
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = max(0, _i - 1) * 3, _b = min(_n - 1, _i + 1) * 3, _dx = _p[_b] - _p[_a], _dy = _p[_b + 1] - _p[_a + 1], _dz = _p[_b + 2] - _p[_a + 2];
            var _flat = abs(_dz) < 0.9 * point_distance_3d(0, 0, 0, _dx, _dy, _dz), _ux = _flat ? -_dy : 0, _uy = _flat ? _dx : -_dz, _uz = _flat ? 0 : _dy;
            var _l = max(0.00001, point_distance_3d(0, 0, 0, _ux, _uy, _uz));
            _ux /= _l; _uy /= _l; _uz /= _l;
            var _wx = _dy * _uz - _dz * _uy, _wy = _dz * _ux - _dx * _uz, _wz = _dx * _uy - _dy * _ux, _now = [];
            _l = max(0.00001, point_distance_3d(0, 0, 0, _wx, _wy, _wz));
            _wx /= _l; _wy /= _l; _wz /= _l;
            for (var _s = 0; _s <= _sides; _s++)
            {
                var _c = dcos(_s * 360 / _sides), _d = dsin(_s * 360 / _sides), _nx = _ux * _c + _wx * _d, _ny = _uy * _c + _wy * _d, _nz = _uz * _c + _wz * _d;
                _now[_s] = [_p[_i * 3] + _nx * _r, _p[_i * 3 + 1] + _ny * _r, _p[_i * 3 + 2] + _nz * _r, _nx, _ny, _nz];
            }
            if (_last != undefined) for (var _s = 0; _s < _sides; _s++) quad(_last[_s], _last[_s + 1], _now[_s + 1], _now[_s]);
            _last = _now;
        }
        return self;
    };

    static vbuff = function()
    {
        var _v = vertex_create_buffer_from_buffer_ext(data, jolt_vertex_format(), 0, count);
        vertex_freeze(_v);
        buffer_delete(data);
        return _v;
    };
    static batch = function()
    {
        var _b = new JoltBatch(undefined, data, count);
        buffer_delete(data);
        return _b;
    };
}

/// A smooth way through [time, value, value, ...] rows
function toy_path(_rows, _time)
{
    var _n = array_length(_rows), _i = 0, _out = [];
    if (_n == 1) { array_copy(_out, 0, _rows[0], 1, array_length(_rows[0]) - 1); return _out; }
    while (_i < _n - 2 && _time >= _rows[_i + 1][0]) _i++;
    var _a = _rows[max(0, _i - 1)], _b = _rows[_i], _c = _rows[_i + 1], _d = _rows[min(_n - 1, _i + 2)];
    var _length = _c[0] - _b[0], _k = clamp((_time - _b[0]) / _length, 0, 1), _k2 = _k * _k, _k3 = _k2 * _k;
    for (var _j = 1; _j < array_length(_b); _j++)
    {
        var _in = _i == 0 ? 0 : (_c[_j] - _a[_j]) / (_c[0] - _a[0]) * _length, _go = _i == _n - 2 ? 0 : (_d[_j] - _b[_j]) / (_d[0] - _b[0]) * _length;
        _out[_j - 1] = _b[_j] * (2 * _k3 - 3 * _k2 + 1) + _in * (_k3 - 2 * _k2 + _k) + _c[_j] * (3 * _k2 - 2 * _k3) + _go * (_k3 - _k2);
    }
    return _out;
}

// ---------------------------------------------------------------------------------------------------------------------
/// A page of the workshop. auto: every frame is a 60th of a second, for recording and the self-test
function ToyScene(_auto) constructor
{
    auto = _auto;
    small = demo_small();
    var _look = global.jt_look; // the full look, the quick one to play with, or the simple one for a slow graphics card
    look_toy = _look == 2 ? shd_jt_toy : (_look == 1 ? shd_jt_toy_live : shd_jt_toy_simple);
    look_lens = _look == 2 ? shd_jt_lens : shd_jt_lens_live;
    finer = _look == 2 ? 2 : 1; // the picture is calculated so much larger and made smaller, for smooth edges
    random_set_seed(5);
    world = jolt_world_create_def({ gravity_z: -9.81, max_bodies: 14000, max_contacts: 60000 });
    matrices = jolt_buffer_create(TOY_SLOTS * 64);
    colors = jolt_buffer_create(TOY_SLOTS * 16);
    slots = 0;
    groups = [];      // models with copies: batch, first slot, how many, how many are used
    props = [];       // models that stand still: picture, matrix
    softs = [];       // soft bodies: body, colour, what, pattern, picture
    time = 0;         // seconds of the world
    clock = 0;        // seconds of the player
    speed = 1;
    ms = 0;
    events = [];
    watch = [[0, -20, -22, 11, 0, 0, 3, 42]]; // the camera: time, eye, target, field of view, [distance in focus]
    pool = [0, 0, 26];                        // the lamp's light: middle, radius
    blur = 1;
    eye = [0, -20, 10];
    to = [0, 0, 0];
    orbit = 0;
    lift = 0;
    drag = -1;
    help = "";
    sun = [0.42, 0.50, -0.80];
    var _shape = jolt_shape_create_box(400, 400, 2, -1);
    table = jolt_body_create(world, _shape, JoltBody.Static, 0, 0, -1, 0, 0, 0);
    jolt_body_set(table, JoltBodyParam.Friction, 0.7);

    static paint = function(_slot, _color, _seed = random(1))
    {
        buffer_poke(colors, _slot * 16, buffer_f32, color_get_red(_color) / 255);
        buffer_poke(colors, _slot * 16 + 4, buffer_f32, color_get_green(_color) / 255);
        buffer_poke(colors, _slot * 16 + 8, buffer_f32, color_get_blue(_color) / 255);
        buffer_poke(colors, _slot * 16 + 12, buffer_f32, _seed);
    };
    /// Places for copies of a model. Returns the group
    static group = function(_mesh, _count)
    {
        var _g = { batch: _mesh.batch(), first: slots, count: _count, used: 0 };
        for (var _i = 0; _i < _count; _i++) paint(slots + _i, c_white);
        slots += _count;
        array_push(groups, _g);
        return _g;
    };
    /// The next slot of a group, for something that isn't a body
    static take = function(_g, _color = c_white)
    {
        var _slot = _g.first + _g.used++;
        paint(_slot, _color);
        return _slot;
    };
    /// A body with the next copy of a model. more: other fields of JoltBodyDef
    static put = function(_g, _shape, _x, _y, _z, _color = c_white, _more = {})
    {
        _more.shape = _shape;
        _more.x = _x;
        _more.y = _y;
        _more.z = _z;
        _more.slot = take(_g, _color);
        return jolt_body_create_def(world, _more);
    };
    /// A picture that stands still
    static prop = function(_mesh, _x = 0, _y = 0, _z = 0, _rz = 0, _color = c_white)
    {
        array_push(props, [_mesh.vbuff(), matrix_build(_x, _y, _z, 0, 0, _rz, 1, 1, 1), [color_get_red(_color) / 255, color_get_green(_color) / 255, color_get_blue(_color) / 255, random(1)]]);
    };
    /// Something solid that stands still
    static wall = function(_shape, _x, _y, _z, _rx = 0, _ry = 0, _rz = 0, _friction = 0.6)
    {
        var _b = jolt_body_create(world, _shape, JoltBody.Static, _x, _y, _z, _rx, _ry, _rz);
        jolt_body_set(_b, JoltBodyParam.Friction, _friction);
        return _b;
    };
    static solid_box = function(_w, _d, _h, _x, _y, _z, _rx = 0, _ry = 0, _rz = 0, _friction = 0.6) { return wall(jolt_shape_create_box(_w, _d, _h, -1), _x, _y, _z, _rx, _ry, _rz, _friction); };
    static soft = function(_body, _color, _what, _pattern = 0) { array_push(softs, { body: _body, color: [color_get_red(_color) / 255, color_get_green(_color) / 255, color_get_blue(_color) / 255, 0.3], what: _what, pattern: _pattern, vbuff: undefined }); };
    static at = function(_time, _what) { array_push(events, [_time, _what]); };

    // things of the workshop around the toys
    static dress_paint = function(_x, _y, _color, _r = 1.5) // a tin of paint
    {
        var _m = new ToyMesh();
        _m.use(Toy.Steel).lathe([0, 0, _r, 0, _r + 0.06, 0.05, _r + 0.06, 0.16, _r, 0.22], 36);
        _m.use(Toy.Paint, TOY_CREAM).lathe([_r, 0.22, _r, _r * 0.62], 36);
        _m.use(Toy.Paint, _color).lathe([_r + 0.005, _r * 0.62, _r + 0.005, _r * 1.55], 36);
        _m.use(Toy.Paint, TOY_CREAM).lathe([_r, _r * 1.55, _r, _r * 1.9], 36);
        _m.use(Toy.Steel).lathe([_r, _r * 1.9, _r + 0.08, _r * 1.92, _r + 0.08, _r * 2, _r - 0.06, _r * 2.02, _r - 0.12, _r * 1.93], 36);
        _m.use(Toy.Paint, _color).lathe([_r - 0.12, _r * 1.90, 0, _r * 1.90], 36);
        prop(_m, _x, _y, 0, random(360));
    };
    static dress_pencils = function(_x, _y)
    {
        var _m = new ToyMesh(), _c = [TOY_RED, TOY_YELLOW, TOY_TEAL, TOY_NAVY, TOY_GREEN];
        _m.use(Toy.Brass).lathe([0, 0.02, 1.35, 0.02, 1.42, 0.1, 1.42, 2.9, 1.5, 2.95, 1.5, 3.05, 1.3, 3.05, 1.3, 0.3, 0, 0.3], 32);
        for (var _i = 0; _i < 5; _i++)
        {
            var _a = _i * 72 + 20;
            _m.place(dcos(_a) * 0.75, dsin(_a) * 0.75, 3.1, 0, 0, 0);
            _m.m = matrix_multiply(matrix_build(0, 0, 0, dsin(_a) * -9, dcos(_a) * 9, 0, 1, 1, 1), _m.m);
            _m.use(Toy.Paint, _c[_i]).lathe([0.24, -2.6, 0.24, 2.2], 6);
            _m.use(Toy.Wood, #e8c08a, false, 2).lathe([0.24, 2.2, 0.08, 2.85], 6);
            _m.use(Toy.Paint, _c[_i]).lathe([0.08, 2.85, 0, 3.1], 6);
        }
        prop(_m, _x, _y);
    };
    static dress_spool = function(_x, _y, _color, _r = 1.1) // a spool of thread
    {
        var _m = new ToyMesh(), _line = [];
        _m.use(Toy.Wood, TOY_PINE, false, 2).lathe([0, 0, _r, 0, _r + 0.05, 0.06, _r + 0.05, 0.28, _r * 0.8, 0.42], 30);
        for (var _i = 0; _i <= 22; _i++) array_push(_line, _r * 0.80 + (_i & 1 ? 0.045 : 0), 0.42 + _i * _r * 0.075);
        _m.use(Toy.Cloth, _color).lathe(_line, 30);
        var _z = 0.42 + 22 * _r * 0.075;
        _m.use(Toy.Wood, TOY_PINE, false, 2).lathe([_r * 0.8, _z, _r + 0.05, _z + 0.14, _r + 0.05, _z + 0.36, _r, _z + 0.42, 0.3, _z + 0.42, 0.28, _z + 0.2, 0, _z + 0.2], 30);
        prop(_m, _x, _y);
    };
    static dress_books = function(_x, _y, _angle, _list) // from below: width, depth, height, colour
    {
        var _z = 0;
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _b = _list[_i], _m = new ToyMesh();
            _m.use(Toy.Paper, #ead9b6).place(0, 0.06, 0).box(_b[0] - 0.3, _b[1] - 0.2, _b[2] - 0.24, 0.02);
            _m.use(Toy.Cloth, _b[3]).place(0, 0, -_b[2] / 2 + 0.06).box(_b[0], _b[1], 0.12, 0.04).place(0, 0, _b[2] / 2 - 0.06).box(_b[0], _b[1], 0.12, 0.04).place(0, -_b[1] / 2 + 0.06, 0).box(_b[0], 0.14, _b[2], 0.05);
            for (var _s = -1; _s <= 1; _s += 2) _m.use(Toy.Brass).place(_s * _b[0] * 0.34, -_b[1] / 2 - 0.012, 0).box(_b[0] * 0.03, 0.02, _b[2] * 0.9, 0.008);
            _m.use(Toy.Paper, TOY_CREAM).place(0, -_b[1] / 2 - 0.012, 0).box(_b[0] * 0.34, 0.02, _b[2] * 0.5, 0.008);
            _m.use(Toy.Brass).place(0, 0, _b[2] / 2 + 0.002).box(_b[0] * 0.6, _b[1] * 0.06, 0.012, 0.004);
            prop(_m, _x, _y, _z + _b[2] / 2, _angle + _b[4]);
            solid_box(_b[0], _b[1], _b[2], _x, _y, _z + _b[2] / 2, 0, 0, _angle + _b[4]);
            _z += _b[2];
        }
        return _z;
    };

    // the picture
    camera = camera_create();
    shadow = new JoltShadow(_look == 0 ? 1024 : (small ? 2048 : 4096));
    above = new JoltShadow(1024);
    lens = [-1, -1, -1, -1, -1]; // the scene, its mirror picture, in focus, glow, glow
    light = _look > 0 && !small && surface_format_is_supported(surface_rgba16float);
    var _m = new ToyMesh();
    _m.use(Toy.Table).quad([-260, -260, 0, 0, 0, 1], [260, -260, 0, 0, 0, 1], [260, 260, 0, 0, 0, 1], [-260, 260, 0, 0, 0, 1]);
    table_picture = _m.vbuff();
    _m = new ToyMesh();
    _m.use(Toy.Walls).box(300, 300, 300, 1);
    walls_picture = _m.vbuff();
    u = {};
    var _names = ["u_matrices", "u_colors", "u_last", "u_light", "u_soft", "u_sun", "u_eye", "u_texel", "u_above", "u_frame", "u_pool", "u_over"];
    for (var _i = 0; _i < array_length(_names); _i++) u[$ _names[_i]] = shader_get_uniform(look_toy, _names[_i]);
    map_sun = shader_get_sampler_index(look_toy, "u_map");
    map_above = shader_get_sampler_index(look_toy, "u_map2");
    map_mirror = shader_get_sampler_index(look_toy, "u_mirror");
    lens_mode = shader_get_uniform(look_lens, "u_mode");
    lens_lens = shader_get_uniform(look_lens, "u_lens");
    lens_size = shader_get_uniform(look_lens, "u_size");
    lens_glow = shader_get_sampler_index(look_lens, "u_glow");

    // what a page may replace
    static before_step = function(_dt) { };   // in every fixed step
    static after = function(_dt) { };         // in every frame, when the matrices are there
    static control = function(_dt) { };       // the player
    static slow = function() { return 1; };   // how fast time runs

    static ready = function() // after everything is built
    {
        jolt_world_optimize(world);
        jolt_world_write_matrices(world, matrices, 0, 0, true);
        after(0);
    };
    static step = function()
    {
        var _dt = auto ? 1 / 60 : min(0.05, delta_time / 1000000);
        clock += _dt;
        speed = slow();
        while (array_length(events) > 0 && time >= events[0][0])
        {
            var _go = method(self, events[0][1]);
            array_delete(events, 0, 1);
            _go();
        }
        if (!auto) { turn_camera(_dt); control(_dt); }
        var _t = get_timer();
        jolt_world_update_with(world, _dt * speed, step_once);
        jolt_world_write_matrices(world, matrices, 0, 0, false);
        ms = lerp(ms, (get_timer() - _t) / 1000, 0.1);
        after(_dt * speed);
        for (var _i = 0; _i < array_length(softs); _i++) softs[_i].vbuff = jolt_soft_to_vbuff(softs[_i].body, softs[_i].vbuff);
        place_camera();
    };
    static step_once = function(_dt)
    {
        time += _dt;
        before_step(_dt);
    };
    /// The right button, or a finger, turns the camera
    static turn_camera = function(_dt)
    {
        var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0);
        if (mouse_check_button_pressed(mb_right) || (os_type == os_android || os_type == os_ios) && mouse_check_button_pressed(mb_left) && _y > 44) { drag = 1; drag_x = _x; drag_y = _y; }
        if (!mouse_check_button(mb_right) && !mouse_check_button(mb_left)) drag = -1;
        if (drag == 1)
        {
            orbit += (_x - drag_x) * 0.25;
            lift = clamp(lift + (_y - drag_y) * 0.15, -25, 45);
            drag_x = _x;
            drag_y = _y;
        }
    };
    static view_of = function() { return toy_path(watch, time_of_camera()); };
    static time_of_camera = function() { return clock; };
    static place_camera = function()
    {
        var _c = view_of();
        eye = [_c[0], _c[1], _c[2]];
        to = [_c[3], _c[4], _c[5]];
        if (orbit != 0 || lift != 0) // what the player turned
        {
            var _dx = eye[0] - to[0], _dy = eye[1] - to[1], _flat = point_distance(0, 0, _dx, _dy), _far = point_distance(0, 0, _flat, eye[2] - to[2]);
            var _a = darctan2(_dy, _dx) + orbit, _b = clamp(darctan2(eye[2] - to[2], _flat) + lift, 2, 85);
            eye = [to[0] + dcos(_a) * dcos(_b) * _far, to[1] + dsin(_a) * dcos(_b) * _far, to[2] + dsin(_b) * _far];
        }
        fov = _c[6];
        focus = array_length(_c) > 7 && _c[7] > 0 ? _c[7] : point_distance_3d(eye[0], eye[1], eye[2], to[0], to[1], to[2]);
        view = matrix_build_lookat(eye[0], eye[1], eye[2], to[0], to[1], to[2], 0, 0, 1);
        projection = matrix_build_projection_perspective_fov(-fov, -DEMO_W / DEMO_H, 0.5, 700);
    };
    /// Where the pointer meets the table or a thing: { x, y, z, body } or undefined
    static pointed = function(_device = 0)
    {
        var _u = device_mouse_x_to_gui(_device) / DEMO_W * 2 - 1, _v = 1 - device_mouse_y_to_gui(_device) / DEMO_H * 2, _t = dtan(fov / 2);
        var _fx = to[0] - eye[0], _fy = to[1] - eye[1], _fz = to[2] - eye[2], _l = point_distance_3d(0, 0, 0, _fx, _fy, _fz);
        _fx /= _l; _fy /= _l; _fz /= _l;
        var _flat = point_distance(0, 0, _fx, _fy), _rx = -_fy / _flat, _ry = _fx / _flat, _ux = -_fz * _fx / _flat, _uy = -_fz * _fy / _flat, _uz = _flat; // +x is at the right when it looks along -y
        _u *= _t * DEMO_W / DEMO_H;
        _v *= _t;
        look = [_fx + _rx * _u + _ux * _v, _fy + _ry * _u + _uy * _v, _fz + _uz * _v];
        return jolt_raycast(world, eye[0], eye[1], eye[2], look[0] * 300, look[1] * 300, look[2] * 300, -1, 0, 0);
    };

    static draw_plain = function() // into a shadow map: the extension's own shader
    {
        for (var _i = 0; _i < array_length(groups); _i++) if (groups[_i].count > 0) groups[_i].batch.draw(matrices, groups[_i].first, groups[_i].count);
        for (var _i = 0; _i < array_length(props); _i++) jolt_shader_draw(props[_i][0], props[_i][1]);
        for (var _i = 0; _i < array_length(softs); _i++) jolt_shader_draw(softs[_i].vbuff, matrix_build_identity());
    };
    static set_texture = function(_stage, _surface, _filter)
    {
        texture_set_stage(_stage, surface_get_texture(_surface));
        gpu_set_texfilter_ext(_stage, _filter);
        gpu_set_texrepeat_ext(_stage, false);
    };
    static begin_toys = function(_w, _h)
    {
        var _l = point_distance_3d(0, 0, 0, sun[0], sun[1], sun[2]);
        shader_set(look_toy);
        shader_set_uniform_f(u.u_sun, sun[0] / _l, sun[1] / _l, sun[2] / _l);
        shader_set_uniform_f_array(u.u_light, shadow.matrix);
        shader_set_uniform_f_array(u.u_above, above.matrix);
        shader_set_uniform_f(u.u_texel, 1 / shadow.size);
        shader_set_uniform_f_array(u.u_eye, eye);
        shader_set_uniform_f(u.u_frame, 1 / _w, 1 / _h, light ? 0 : 1, clock);
        shader_set_uniform_f(u.u_pool, pool[0], pool[1], 0, pool[2]);
        shader_set_uniform_f(u.u_over, -1, 0);
        shader_set_uniform_f(u.u_soft, 0);
        set_texture(map_sun, shadow.map, false);
        set_texture(map_above, above.map, false);
    };
    static draw_toys = function()
    {
        shader_set_uniform_f(u.u_last, 31);
        for (var _i = 0; _i < array_length(groups); _i++)
        {
            var _g = groups[_i];
            for (var _k = (_g.count - 1) div 32 * 32; _k >= 0; _k -= 32) // the last ones are often on top: what they hide costs nothing
            {
                var _n = min(32, _g.count - _k);
                shader_set_uniform_f_buffer(u.u_matrices, matrices, (_g.first + _k) * 64, _n * 16);
                shader_set_uniform_f_buffer(u.u_colors, colors, (_g.first + _k) * 16, _n * 4);
                vertex_submit_ext(_g.batch.vbuff, pr_trianglelist, -1, 0, _n * _g.batch.vertices);
            }
        }
        shader_set_uniform_f(u.u_last, 0);
        for (var _i = 0; _i < array_length(props); _i++)
        {
            shader_set_uniform_f_array(u.u_colors, props[_i][2]);
            shader_set_uniform_f_array(u.u_matrices, props[_i][1]);
            vertex_submit(props[_i][0], pr_trianglelist, -1);
        }
        for (var _i = 0; _i < array_length(softs); _i++)
        {
            var _s = softs[_i];
            shader_set_uniform_f_array(u.u_colors, _s.color);
            shader_set_uniform_f_array(u.u_matrices, matrix_build_identity());
            shader_set_uniform_f(u.u_over, _s.what, _s.pattern);
            shader_set_uniform_f(u.u_soft, 1);
            vertex_submit(_s.vbuff, pr_trianglelist, -1);
        }
        shader_set_uniform_f(u.u_over, -1, 0);
        shader_set_uniform_f(u.u_soft, 0);
        // the room around
        shader_set_uniform_f_array(u.u_matrices, matrix_build(eye[0], eye[1], eye[2], 0, 0, 0, 1, 1, 1));
        shader_set_uniform_f(u.u_colors, 1, 1, 1, 0);
        vertex_submit(walls_picture, pr_trianglelist, -1);
    };
    static need = function(_i, _w, _h)
    {
        if (surface_exists(lens[_i]) && (surface_get_width(lens[_i]) != _w || surface_get_height(lens[_i]) != _h)) surface_free(lens[_i]);
        if (!surface_exists(lens[_i])) lens[_i] = light ? surface_create(_w, _h, surface_rgba16float) : surface_create(_w, _h);
        return lens[_i];
    };
    static draw_world = function()
    {
        var _out_w = surface_get_width(application_surface), _out_h = surface_get_height(application_surface), _w = light ? _out_w * finer : _out_w, _h = light ? _out_h * finer : _out_h;
        shadow.start(pool[0], pool[1], 3, pool[2], sun[0], sun[1], sun[2]);
        draw_plain();
        shadow.finish();
        above.start(pool[0], pool[1], 3, pool[2], 0, 0, -1);
        draw_plain();
        above.finish();
        gpu_set_blendenable(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(cull_noculling);
        camera_set_view_mat(camera, view);
        camera_set_proj_mat(camera, projection);

        // the scene upside down, for the table
        surface_set_target(need(1, _w div 2, _h div 2));
        draw_clear(c_black);
        camera_apply(camera);
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1));
        begin_toys(_w div 2, _h div 2);
        set_texture(map_mirror, above.map, false);
        draw_toys();
        shader_reset();
        surface_reset_target();

        if (light) surface_set_target(need(0, _w, _h));
        draw_clear(c_black);
        camera_apply(camera);
        matrix_set(matrix_world, matrix_build_identity());
        begin_toys(_w, _h);
        set_texture(map_mirror, lens[1], true);
        draw_toys();
        shader_set_uniform_f_array(u.u_matrices, matrix_build_identity());
        vertex_submit(table_picture, pr_trianglelist, -1); // last: most of it is hidden, which costs nothing then
        shader_reset();
        if (light) surface_reset_target();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        if (light) develop(_out_w, _out_h);
        gpu_set_blendenable(true);
    };
    /// From light to a picture: depth of field, glow, film
    static develop = function(_w, _h)
    {
        var _k = _h / 1080, _sw = _w div 4, _sh = _h div 4;
        gpu_set_texfilter(true);
        gpu_set_texrepeat(false);
        shader_set(look_lens);
        shader_set_uniform_f(lens_lens, focus, 480 * blur * _k, 14 * _k, clock);
        lens_pass(2, 0, 0, _w, _h, 0, 0);
        lens_pass(3, 2, 1, _sw, _sh, 0, 0);
        repeat (2)
        {
            lens_pass(4, 3, 2, _sw, _sh, 1.6 / _sw, 0);
            lens_pass(3, 4, 2, _sw, _sh, 0, 1.6 / _sh);
        }
        set_texture(lens_glow, lens[3], true);
        shader_set_uniform_f(lens_mode, 3);
        gpu_set_texfilter(true);
        draw_surface_stretched(lens[2], 0, 0, DEMO_W, DEMO_H); // the room is that large, however fine the picture is
        shader_reset();
    };
    static lens_pass = function(_target, _from, _mode, _w, _h, _dx, _dy)
    {
        surface_set_target(need(_target, _w, _h));
        shader_set_uniform_f(lens_mode, _mode);
        shader_set_uniform_f(lens_size, 1 / _w, 1 / _h, _dx, _dy);
        draw_surface_stretched(lens[_from], 0, 0, _w, _h);
        surface_reset_target();
    };

    static draw = function()
    {
        if (auto) return;
        demo_text(24, 56, $"{jolt_world_get(world, JoltWorldParam.Bodies)} bodies, {jolt_world_get(world, JoltWorldParam.MovingBodies)} moving   physics {string_format(ms, 0, 1)} ms   {fps} fps", c_white, 1.4);
        demo_text(24, 86, help, #e8d5b0);
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(groups); _i++) groups[_i].batch.destroy();
        for (var _i = 0; _i < array_length(props); _i++) vertex_delete_buffer(props[_i][0]);
        for (var _i = 0; _i < array_length(softs); _i++) if (softs[_i].vbuff != undefined) vertex_delete_buffer(softs[_i].vbuff);
        for (var _i = 0; _i < 5; _i++) if (surface_exists(lens[_i])) surface_free(lens[_i]);
        vertex_delete_buffer(table_picture);
        vertex_delete_buffer(walls_picture);
        shadow.destroy();
        above.destroy();
        camera_destroy(camera);
        jolt_destroy_all();
        buffer_delete(colors);
        buffer_delete(matrices);
    };
}
