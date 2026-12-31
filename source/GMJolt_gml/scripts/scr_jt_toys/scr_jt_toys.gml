// The pages of the toy workshop: one for each thing the extension can do. Look and camera: scr_jt_kit

/// The matrix of a slot by hand, for things that aren't bodies: place, and where its x, y and z axes go
function toy_poke(_buffer, _slot, _m) { for (var _i = 0; _i < 16; _i++) buffer_poke(_buffer, _slot * 64 + _i * 4, buffer_f32, _m[_i]); }

/// A place where the lathe's axis lies along x, or along y
function toy_along_x(_x, _y, _z) { return [0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, _x, _y, _z, 1]; }
function toy_along_y(_x, _y, _z) { return [0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, _x, _y, _z, 1]; }

/// A toy block with a sign on every side
function toy_block(_size = 1)
{
    static _all_sides = [3, 24, 4, 5, 6, 24];
    var _m = new ToyMesh(), _h = _size / 2 + 0.003, _p = _size * 0.36;
    _m.use(Toy.PaintedWood, c_white, true).box(_size, _size, _size, _size * 0.06);
    for (var _f = 0; _f < 6; _f++)
    {
        var _s = _f & 1 ? 1 : -1, _axis = _f div 2;
        _m.m = matrix_build_identity();
        if (_axis == 1) _m.m = toy_along_x(0, 0, 0);
        if (_axis == 2) _m.m = toy_along_y(0, 0, 0);
        _m.use(Toy.PaintedWood, TOY_CREAM).quad([-_p, -_p, _s * _h, 0, 0, _s], [_p, -_p, _s * _h, 0, 0, _s], [_p, _p, _s * _h, 0, 0, _s], [-_p, _p, _s * _h, 0, 0, _s]);
        var _sides = _all_sides[_f], _r = _size * 0.24, _z = _s * (_h + 0.003);
        _m.use(Toy.PaintedWood, c_white, true);
        for (var _i = 0; _i < _sides; _i++)
        {
            var _a = (_i + 0.5) * 360 / _sides - 90, _b = (_i + 1.5) * 360 / _sides - 90, _in = _f == 5 ? 0.5 : 0;
            _m.quad([dcos(_a) * _r * _in, dsin(_a) * _r * _in, _z, 0, 0, _s], [dcos(_a) * _r, dsin(_a) * _r, _z, 0, 0, _s], [dcos(_b) * _r, dsin(_b) * _r, _z, 0, 0, _s], [dcos(_b) * _r * _in, dsin(_b) * _r * _in, _z, 0, 0, _s]);
        }
    }
    return _m;
}

// ---------------------------------------------------------------------------------------------------------------------
// A tin racing car on a wooden track, over a ramp and through a wall of blocks
// ---------------------------------------------------------------------------------------------------------------------
function ToyRace(_auto) : ToyScene(_auto) constructor
{
    pool = [-1, 1, 30];
    help = "arrows or left / right half of the screen: drive   space: hand brake   R: again";

    // the way of the car: a straight at the back, a bend, the straight at the front
    way = [];
    for (var _x = 14; _x > -13; _x -= 1.5) array_push(way, _x, 11.5);
    for (var _a = 90; _a <= 270; _a += 9) array_push(way, -13 + dcos(_a) * 8, 3.5 + dsin(_a) * 8);
    for (var _x = -11.5; _x < 40; _x += 1.5) array_push(way, _x, -4.5);
    var _n = array_length(way) div 2, _road = new ToyMesh(), _kerb = new ToyMesh(), _kerb_shape = jolt_shape_create_box(1.42, 0.34, 0.24, -1), _wide = 2.9;
    _kerb.use(Toy.PaintedWood, c_white, true).box(1.42, 0.34, 0.24, 0.05);
    var _kerbs = group(_kerb, _n * 2), _last = undefined;
    for (var _i = 0; _i < _n; _i++)
    {
        var _k = clamp(_i, 1, _n - 2), _dx = way[_k * 2 + 2] - way[_k * 2 - 2], _dy = way[_k * 2 + 3] - way[_k * 2 - 1], _l = point_distance(0, 0, _dx, _dy), _x = way[_i * 2], _y = way[_i * 2 + 1];
        if (_x > 25 && _y < 0) break;
        _dx /= _l;
        _dy /= _l;
        var _now = [[_x - _dy * _wide, _y + _dx * _wide, 0.03, 0, 0, 1], [_x + _dy * _wide, _y - _dx * _wide, 0.03, 0, 0, 1]];
        if (_last != undefined) _road.use(Toy.PaintedWood, _i & 1 ? #6f8f96 : #67868e).quad(_last[0], _last[1], _now[1], _now[0]);
        _last = _now;
        if (_i mod 2 == 0) _road.use(Toy.PaintedWood, TOY_CREAM).quad([_x - _dy * 0.09 - _dx * 0.6, _y + _dx * 0.09 - _dy * 0.6, 0.04, 0, 0, 1], [_x + _dy * 0.09 - _dx * 0.6, _y - _dx * 0.09 - _dy * 0.6, 0.04, 0, 0, 1], [_x + _dy * 0.09 + _dx * 0.6, _y - _dx * 0.09 + _dy * 0.6, 0.04, 0, 0, 1], [_x - _dy * 0.09 + _dx * 0.6, _y + _dx * 0.09 + _dy * 0.6, 0.04, 0, 0, 1]);
        for (var _s = -1; _s <= 1; _s += 2) put(_kerbs, _kerb_shape, _x - _dy * _s * (_wide + 0.2), _y + _dx * _s * (_wide + 0.2), 0.12, _i & 1 ? TOY_RED : TOY_CREAM, { type: JoltBody.Static, rz: -darctan2(_dy, _dx), friction: 0.2 });
    }
    prop(_road);

    // the ramp
    var _ramp = new ToyMesh(), _r0 = -3.5, _r1 = 2, _rh = 1.35, _rw = 2.2, _nl = point_distance(0, 0, _r1 - _r0, _rh), _nx = -_rh / _nl, _nz = (_r1 - _r0) / _nl;
    wall(jolt_shape_create_hull_array([_r0, -_rw, 0, _r0, _rw, 0, _r1, -_rw, 0, _r1, _rw, 0, _r1, -_rw, _rh, _r1, _rw, _rh]), 0, -4.5, 0);
    for (var _i = 0; _i < 6; _i++)
    {
        var _a = lerp(_r0, _r1, _i / 6), _b = lerp(_r0, _r1, (_i + 1) / 6), _za = _rh * _i / 6 + 0.045, _zb = _rh * (_i + 1) / 6 + 0.045;
        _ramp.use(Toy.PaintedWood, _i & 1 ? TOY_RED : TOY_YELLOW).quad([_a, -_rw, _za, _nx, 0, _nz], [_b, -_rw, _zb, _nx, 0, _nz], [_b, _rw, _zb, _nx, 0, _nz], [_a, _rw, _za, _nx, 0, _nz]);
        for (var _s = -1; _s <= 1; _s += 2) _ramp.use(Toy.Wood, TOY_PINE).quad([_a, _s * _rw, 0, 0, _s, 0], [_b, _s * _rw, 0, 0, _s, 0], [_b, _s * _rw, _zb, 0, _s, 0], [_a, _s * _rw, _za, 0, _s, 0]);
    }
    _ramp.use(Toy.Wood, TOY_PINE).quad([_r1, -_rw, 0, 1, 0, 0], [_r1, _rw, 0, 1, 0, 0], [_r1, _rw, _rh + 0.045, 1, 0, 0], [_r1, -_rw, _rh + 0.045, 1, 0, 0]);
    prop(_ramp, 0, -4.5, 0);

    // the wall
    var _blocks = group(toy_block(1), 140), _block = jolt_shape_create_box(0.98, 0.98, 0.98, 0.03), _paint = [TOY_RED, TOY_TEAL, TOY_YELLOW, TOY_NAVY, TOY_GREEN];
    jolt_shape_set(_block, JoltShapeParam.Density, 17);
    for (var _z = 0; _z < 7; _z++) for (var _y = 0; _y < 5 - (_z & 1); _y++) for (var _x = 0; _x < 2; _x++)
        put(_blocks, _block, 12.5 + _x, -6.5 + _y + (_z & 1) * 0.5, 0.49 + _z * 0.98, _paint[(_y * 2 + _z * 3 + _x) mod 5], { rx: irandom(3) * 90, rz: irandom(3) * 90, asleep: true, friction: 0.32 });

    // the car
    var _m = new ToyMesh();
    _m.m = toy_along_x(0, 0, 0.12);
    _m.use(Toy.Paint, TOY_RED).lathe([0, -2.35, 0.15, -2.32, 0.38, -1.95, 0.58, -1.25, 0.68, -0.4, 0.70, 0.3, 0.66, 1.0, 0.57, 1.6, 0.50, 1.95], 36, 1, 0.86);
    _m.use(Toy.Brass).lathe([0.50, 1.95, 0.54, 1.98, 0.54, 2.08, 0.48, 2.12, 0.42, 2.06], 36, 1, 0.86).use(Toy.Rubber).lathe([0.43, 2.05, 0, 2.02], 36, 1, 0.86);
    for (var _i = -3; _i <= 3; _i++) _m.place(2.05, _i * 0.12, 0.12).use(Toy.Steel).box(0.05, 0.035, 0.74 - abs(_i) * 0.08, 0.015);
    _m.place().use(Toy.Paint, TOY_CREAM).tube([-2.25, 0, 0.25, -1.9, 0, 0.44, -1.25, 0, 0.615, -0.7, 0, 0.69], 0.07).tube([0.65, 0, 0.71, 1.0, 0, 0.685, 1.5, 0, 0.63, 1.93, 0, 0.555], 0.07);
    _m.place(0, 0, 0.66).use(Toy.Rubber).lathe([0.50, -0.12, 0.50, 0.03, 0.44, 0.075, 0.38, 0.03, 0.36, -0.1, 0, -0.1], 28, 1.3, 0.86);
    _m.place(-0.08, 0, 0.98).use(Toy.Wood, #e3b27c, false, 2).ball(0.28, 22, 1, 0.94, 1.05); // the driver
    _m.place(-0.10, 0, 1.03).use(Toy.Paint, TOY_CREAM).lathe([0.315, -0.02, 0.325, 0.04, 0.29, 0.18, 0.19, 0.29, 0, 0.33], 22);
    _m.place(-0.10, 0, 0.72).use(Toy.Cloth, TOY_NAVY).lathe([0.30, -0.12, 0.27, 0.02, 0.18, 0.10, 0, 0.10], 18);
    for (var _s = -1; _s <= 1; _s += 2)
    {
        _m.m = toy_along_x(0.17, _s * 0.11, 1.03);
        _m.use(Toy.Brass).lathe([0.09, 0, 0.09, 0.05, 0.06, 0.06], 14).use(Toy.Rubber).lathe([0.06, 0.045, 0, 0.05], 14);
        _m.place().use(Toy.Brass).tube([0.95, _s * 0.58, 0.28, 0.9, _s * 0.74, 0.22, 0.6, _s * 0.80, 0.14, -0.6, _s * 0.80, 0.10, -1.7, _s * 0.78, 0.08], 0.075, 10);
        _m.m = toy_along_y(-0.55, _s * 0.60, 0.16);
        _m.use(Toy.Paint, TOY_CREAM).lathe(_s < 0 ? [0, -0.10, 0.30, -0.095, 0.33, -0.04, 0.33, 0.05] : [0.33, -0.05, 0.33, 0.04, 0.30, 0.095, 0, 0.10], 26);
        _m.use(Toy.Paint, TOY_NAVY).lathe(_s < 0 ? [0, -0.106, 0.17, -0.103] : [0.17, 0.103, 0, 0.106], 26);
        _m.place(0.55, 0, 0.88).use(Toy.Brass).box(0.03, 0.05, 0.05);
    }
    for (var _x = -1.4; _x < 2; _x += 2.8) { _m.m = toy_along_y(_x, 0, 0); _m.use(Toy.Steel).lathe([0.07, -1.0, 0.07, 1.0], 10); }
    var _cars = group(_m, 1);
    _m = new ToyMesh();
    _m.m = toy_along_y(0, 0, 0);
    _m.use(Toy.Rubber).lathe([0.30, -0.17, 0.42, -0.19, 0.49, -0.13, 0.52, -0.05, 0.52, 0.05, 0.49, 0.13, 0.42, 0.19, 0.30, 0.17], 32);
    for (var _s = -1; _s <= 1; _s += 2) _m.use(Toy.Paint, TOY_CREAM).lathe(_s < 0 ? [0, -0.13, 0.20, -0.13, 0.24, -0.17, 0.30, -0.17, 0.32, -0.12] : [0.32, 0.12, 0.30, 0.17, 0.24, 0.17, 0.20, 0.13, 0, 0.13], 32).use(Toy.Brass).lathe(_s < 0 ? [0, -0.23, 0.07, -0.21, 0.10, -0.13] : [0.10, 0.13, 0.07, 0.21, 0, 0.23], 16);
    for (var _i = 0; _i < 6; _i++) { _m.m = matrix_multiply(toy_along_y(0, 0, 0), matrix_build(0, 0, 0, 0, _i * 60, 0, 1, 1, 1)); for (var _s = -1; _s <= 1; _s += 2) { var _keep = _m.m; _m.m = matrix_multiply(matrix_build(0.16, 0, _s * 0.145, 0, 0, 0, 1, 1, 1), _keep); _m.use(Toy.Paint, TOY_RED).box(0.13, 0.05, 0.02, 0.008); _m.m = _keep; } }
    wheels = group(_m, 4);
    _m = new ToyMesh(); // the key that winds it up
    _m.m = toy_along_x(0, 0, 0);
    _m.use(Toy.Brass).lathe([0.06, -0.55, 0.06, 0.1], 10);
    for (var _s = -1; _s <= 1; _s += 2) { var _line = []; for (var _i = 0; _i <= 14; _i++) array_push(_line, -0.62 - 0.02, _s * 0.27 + dcos(_i * 360 / 14) * 0.20, dsin(_i * 360 / 14) * 0.17); _m.place().tube(_line, 0.055, 8); }
    key = take(group(_m, 1));

    var _hull = jolt_shape_create_compound();
    jolt_shape_compound_add(_hull, jolt_shape_create_box(4.2, 1.15, 0.9, 0.08), 0, 0, 0.12, 0, 0, 0, 0);
    car_body = put(_cars, jolt_shape_create_centered(_hull, 0, 0, -0.38), 13, 11.5, 0.7, c_white, { mass: 1300, rz: 180 });
    car = jolt_vehicle_create(car_body, JoltVehicle.Wheels);
    for (var _i = 0; _i < 4; _i++)
    {
        var _w = jolt_vehicle_add_wheel(car, _i < 2 ? 1.4 : -1.4, _i & 1 ? 1.02 : -1.02, 0.12, 0.52, 0.36);
        jolt_vehicle_wheel_set(car, _w, JoltWheelParam.Slot, take(wheels));
        jolt_vehicle_wheel_set(car, _w, JoltWheelParam.Grip, 2.2);
        jolt_vehicle_wheel_set(car, _w, JoltWheelParam.SideGrip, 2.2);
    }
    jolt_vehicle_set(car, JoltVehicleParam.Torque, 2200);
    jolt_body_set_velocity(car_body, -12, 0, 0);
    car_at = [13, 11.5, 0.7];
    aim = [13, 11.5, 0.7];
    wound = 0;
    goal = 0;
    drive = [0, 0, 0, 0];

    dress_books(-19, 19, 12, [[9, 6.5, 1.5, #6d2a20, 0], [8, 6, 1.1, #274a58, 9], [7.4, 5.4, 1.3, #7a5a1e, -6]]);
    dress_paint(6, 19, TOY_TEAL, 2.2);
    dress_paint(12, 21.5, TOY_YELLOW, 1.8);
    dress_pencils(-3, 20);
    dress_spool(-15, 3.2, TOY_YELLOW, 1.5);
    dress_spool(-11.6, 4.6, TOY_RED, 1.1);
    dress_spool(20, 14, TOY_NAVY, 1.4);

    before_step = function(_dt)
    {
        car_at = [car_m[12], car_m[13], car_m[14]];
        if (auto || self_drive)
        {
            var _n = array_length(way) div 2;
            while (goal < _n - 1 && point_distance(way[goal * 2], way[goal * 2 + 1], car_at[0], car_at[1]) < 4) goal++;
            var _dx = way[goal * 2] - car_at[0], _dy = way[goal * 2 + 1] - car_at[1], _ahead = _dx * car_m[0] + _dy * car_m[1], _side = _dx * car_m[4] + _dy * car_m[5];
            var _v = jolt_vehicle_get(car, JoltVehicleParam.Speed), _fast = car_at[1] > -3 ? 12.5 : 26, _stop = car_at[0] > 21 && car_at[1] < 0;
            drive = [_stop ? 0 : clamp((_fast - _v) * 0.5, -0.3, 1), clamp(_side / max(1, abs(_ahead)) * 1.7, -1, 1), _stop ? 0.8 : 0, 0];
        }
        jolt_vehicle_drive(car, drive[0], drive[1], drive[2], drive[3]);
    };
    matrices_of = function(_body) { car_m = jolt_body_matrix(_body); return car_m; };
    matrices_of(car_body);
    self_drive = true;
    after = function(_dt)
    {
        var _m = matrices_of(car_body), _k = auto ? 1 / 60 : delta_time / 1000000;
        wound += jolt_vehicle_get(car, JoltVehicleParam.Speed) * _dt * 40;
        toy_poke(matrices, key, matrix_multiply(matrix_build(-2.3, 0, 0.12, -wound, 0, 0, 1, 1, 1), _m));
        for (var _i = 0; _i < 3; _i++) aim[_i] = lerp(aim[_i], _m[12 + _i], 1 - exp(-7 * _k));
    };
    control = function(_dt)
    {
        var _left = keyboard_check(vk_left), _right = keyboard_check(vk_right), _up = keyboard_check(vk_up), _down = keyboard_check(vk_down), _touch = os_type == os_android || os_type == os_ios;
        for (var _d = 0; _d < (_touch ? 2 : 0); _d++) if (device_mouse_check_button(_d, mb_left) && device_mouse_y_to_gui(_d) > 60) { _up = true; if (device_mouse_x_to_gui(_d) < DEMO_W * 0.4) _left = true; else if (device_mouse_x_to_gui(_d) > DEMO_W * 0.6) _right = true; }
        if (_left || _right || _up || _down) self_drive = false;
        if (!self_drive) drive = [_up - _down, _right - _left, 0, keyboard_check(vk_space)];
    };
    slow = function() { var _x = car_at[0]; return car_at[1] > 0 ? 1 : (_x > 0.5 && _x < 9.5 ? 0.6 : (_x >= 9.5 ? lerp(0.25, 1, clamp((_x - 16.5) / 3, 0, 1)) : 1)); };
    view_of = function()
    {
        if (!auto && !self_drive) return [aim[0] - car_m[0] * 11, aim[1] - car_m[1] * 11, aim[2] + 4.6, aim[0] + car_m[0] * 2, aim[1] + car_m[1] * 2, aim[2] + 0.8, 48];
        var _p = toy_path([[0, 2, -9, 5.0, 34], [2.2, -14, -14, 3.4, 38], [3.6, -3, -16, 2.8, 38], [5.0, 3, -17, 2.6, 38], [6.6, 9, -17.5, 2.8, 38], [8.2, 14, -17.5, 3.2, 40], [10.2, 17.5, -17.5, 3.6, 42], [13, 19.5, -17.5, 3.9, 43]], clock);
        return [_p[0], _p[1], _p[2], min(aim[0] + clamp(clock - 3.5, 0, 2.4), 16.5), aim[1], min(aim[2] + 0.9, 2.4), _p[3], point_distance_3d(_p[0], _p[1], _p[2], aim[0], aim[1], aim[2])];
    };
    ready();
}

// ---------------------------------------------------------------------------------------------------------------------
// Jointed wooden figures that tumble down the stairs
// ---------------------------------------------------------------------------------------------------------------------
#macro TOY_FIGURES 24

/// The parts of a wooden figure, as large as the shapes of the ragdoll
function toy_figure_mesh(_part, _shape)
{
    var _m = new ToyMesh(), _b = jolt_shape_get_bounds(_shape), _w = [_b.x2 - _b.x1, _b.y2 - _b.y1, _b.z2 - _b.z1], _c = [(_b.x1 + _b.x2) / 2, (_b.y1 + _b.y2) / 2, (_b.z1 + _b.z2) / 2];
    var _thick = 1.3;
    var _axis = _w[0] > _w[1] && _w[0] > _w[2] ? 0 : (_w[1] > _w[2] ? 1 : 2), _h = _w[_axis] / 2, _r = min(_w[(_axis + 1) mod 3], _w[(_axis + 2) mod 3]) / 2 * _thick; // a little thicker than the shapes
    static _along = function(_axis, _c) { return _axis == 0 ? toy_along_x(_c[0], _c[1], _c[2]) : (_axis == 1 ? toy_along_y(_c[0], _c[1], _c[2]) : matrix_build(_c[0], _c[1], _c[2], 0, 0, 0, 1, 1, 1)); };
    _m.m = _along(_axis, _c);
    switch (_part)
    {
        case JoltHuman.Head:
            _m.place(_c[0], _c[1], _c[2]).use(Toy.Wood, #e6b67f, false, 2).ball(0.155, 26, 0.95, 0.9, 1.1);
            _m.place(_c[0], _c[1], _c[2] + 0.035).use(Toy.Paint, c_white, true).lathe([0.158, 0.02, 0.166, 0.045, 0.158, 0.075, 0.115, 0.13, 0.06, 0.16, 0, 0.17], 26, 0.98, 0.9); // a cap
            break;
        case JoltHuman.Hips: case JoltHuman.Belly: case JoltHuman.Chest:
            var _wide = _w[1] / 2, _deep = _w[0] / 2, _z = _w[2] / 2, _paint = _part != JoltHuman.Belly;
            _m.place(_c[0], _c[1], _c[2]);
            if (_paint) _m.use(Toy.Paint, c_white, true, 2); else _m.use(Toy.Wood, #dba66c, false, 2);
            _m.lathe(_part == JoltHuman.Chest ? [0, -_z, 0.62, -_z * 0.94, 0.76, -_z * 0.5, 1.0, _z * 0.35, 0.92, _z * 0.75, 0.5, _z * 0.98, 0, _z] : (_part == JoltHuman.Hips ? [0, -_z, 0.6, -_z * 0.96, 0.96, -_z * 0.4, 0.94, _z * 0.2, 0.7, _z * 0.85, 0, _z] : [0, -_z, 0.6, -_z * 0.9, 0.72, 0, 0.6, _z * 0.9, 0, _z]), 26, max(0.10, _deep) * 1.25, max(0.12, _wide) * 1.15);
            break;
        case JoltHuman.HandL: case JoltHuman.HandR: case JoltHuman.FootL: case JoltHuman.FootR:
            _m.place(_c[0], _c[1], _c[2]).use(Toy.Wood, #e6b67f, false, 0).box(_w[0] * 1.15, _w[1] * 1.5, _w[2] * 1.15, min(_w[0], _w[1] * 1.5, _w[2]) * 0.46);
            break;
        default:
            _m.use(Toy.Wood, #dfad74, false, 2).lathe([0, -_h * 0.97, _r * 0.5, -_h * 0.95, _r * 0.78, -_h * 0.8, _r * 0.95, -_h * 0.2, _r * 1.02, _h * 0.25, _r * 0.8, _h * 0.8, _r * 0.5, _h * 0.95, 0, _h * 0.97], 20);
            _m.m = _along(_axis, _c);
            _m.m[12] += _m.m[8] * _h * 0.92; _m.m[13] += _m.m[9] * _h * 0.92; _m.m[14] += _m.m[10] * _h * 0.92;
            _m.use(Toy.Brass).ball(_r * 0.66, 14);
            _m.m = _along(_axis, _c);
            _m.m[12] -= _m.m[8] * _h * 0.92; _m.m[13] -= _m.m[9] * _h * 0.92; _m.m[14] -= _m.m[10] * _h * 0.92;
            _m.use(Toy.Brass).ball(_r * 0.66, 14);
    }
    return _m;
}

function ToyFigures(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 9];
    help = "click: one more falls   R: again";
    var _def = jolt_ragdoll_def_create_human(1.8, 60), _first = slots, _paint = [TOY_RED, TOY_TEAL, TOY_YELLOW, TOY_NAVY, TOY_GREEN, TOY_CREAM];
    for (var _i = 0; _i < JoltHuman.Count; _i++)
    {
        jolt_ragdoll_def_set(_def, _i, JoltRagdollParam.Slot, slots - _first);
        var _g = group(toy_figure_mesh(_i, jolt_ragdoll_def_get_shape(_def, _i)), TOY_FIGURES);
        for (var _k = 0; _k < TOY_FIGURES; _k++) paint(_g.first + _k, _paint[_k mod 6]);
    }
    // stairs of oak, down along x
    steps = 9;
    var _stairs = new ToyMesh(), _h = 0.72, _d = 0.86, _w = 5.0;
    high = _h * steps;
    for (var _i = 0; _i < steps; _i++)
    {
        var _x = -5.6 + _i * _d, _z = (steps - _i) * _h;
        solid_box(_d, _w, _z, _x, 0, _z / 2, 0, 0, 0, 0.05);
        _stairs.place(_x + 0.04, 0, _z - 0.07).use(Toy.Wood, _i & 1 ? #c58b50 : #bb8148, false, 1).box(_d + 0.12, _w, 0.14, 0.04);
        _stairs.place(_x + _d / 2 - 0.05, 0, _z - 0.14 - (_h - 0.14) / 2).use(Toy.PaintedWood, TOY_CREAM, false, 1).box(0.08, _w - 0.1, _h - 0.14, 0.01);
    }
    for (var _s = -1; _s <= 1; _s += 2)
    {
        for (var _i = 0; _i < steps; _i++) _stairs.place(-5.6 + _i * _d, _s * (_w / 2 - 0.04), (steps - _i) * _h / 2 - 0.07).use(Toy.PaintedWood, #8d3324, false, 0).box(_d + 0.01, 0.10, (steps - _i) * _h - 0.14, 0.01);
        for (var _i = 0; _i < steps; _i += 2)
        {
            var _x = -5.6 + _i * _d, _z = (steps - _i) * _h;
            _stairs.place(_x, _s * (_w / 2 - 0.12), _z).use(Toy.Wood, TOY_PINE, false, 2).lathe([0.09, 0, 0.09, 0.08, 0.05, 0.14, 0.075, 0.42, 0.05, 0.7, 0.07, 0.8, 0.07, 0.9], 14);
        }
        var _x0 = -5.8, _x1 = -5.6 + (steps - 1) * _d + 0.2;
        _stairs.place().use(Toy.Brass).tube([_x0 - 0.3, _s * (_w / 2 - 0.12), steps * _h + 1.0, _x0, _s * (_w / 2 - 0.12), steps * _h + 0.98, _x1, _s * (_w / 2 - 0.12), _h + 0.95, _x1 + 0.3, _s * (_w / 2 - 0.12), _h + 0.7], 0.055, 12);
        var _rail = solid_box(point_distance(_x0, steps * _h, _x1, _h), 0.12, 1.0, (_x0 + _x1) / 2, _s * (_w / 2 - 0.12), (steps + 1) * _h / 2 + 0.45, 0, 0, 0, 0.1);
        jolt_body_set_rotation(_rail, 0, darctan2((steps - 1) * _h, _x1 - _x0), 0);
        rail_turn = [_rail, darctan2((steps - 1) * _h, _x1 - _x0)];
    }
    solid_box(3, _w, steps * _h, -7.6, 0, steps * _h / 2);
    _stairs.place(-7.6, 0, steps * _h - 0.07).use(Toy.Wood, #c58b50, false, 1).box(3.1, _w, 0.14, 0.04).place(-7.6, 0, steps * _h / 2 - 0.07).use(Toy.PaintedWood, #8d3324).box(3, _w - 0.02, steps * _h - 0.14, 0.02);
    prop(_stairs);

    // something soft to land in: felt balls
    var _m = new ToyMesh();
    _m.use(Toy.Cloth, c_white, true).ball(0.3, 22);
    var _balls = group(_m, 70), _ball = jolt_shape_create_sphere(0.3);
    jolt_shape_set(_ball, JoltShapeParam.Density, 60);
    for (var _i = 0; _i < 70; _i++) put(_balls, _ball, 4.2 + (_i mod 5) * 0.62 + random(0.1), -2.2 + (_i div 5 mod 7) * 0.64 + random(0.1), 0.3 + (_i div 35) * 0.6, _paint[irandom(5)], { linear_damping: 0.4, angular_damping: 0.6 });

    figures = [];
    for (var _i = 0; _i < TOY_FIGURES; _i++)
    {
        var _r = jolt_ragdoll_create(world, _def, -60, _i * 2 - 24, 1, 0, 0, 0, 1, -1, _first + _i);
        jolt_ragdoll_set(_r, JoltBodyParam.Friction, 0.05); // polished
        jolt_ragdoll_set(_r, JoltBodyParam.Enabled, 0);
        array_push(figures, _r);
    }
    rest = jolt_buffer_create(1024);
    jolt_ragdoll_read_pose(figures[0], rest, 0);
    next = 0;
    drop = function(_x, _y, _z, _angle, _speed)
    {
        var _r = figures[next], _b = jolt_scratch(1024), _turn = matrix_multiply(matrix_build(60, 24, -1, 0, 0, 0, 1, 1, 1), matrix_build(_x, _y, _z, random_range(-14, 14), 16, _angle, 1, 1, 1));
        next = (next + 1) mod TOY_FIGURES;
        for (var _i = 0; _i < 16; _i++)
        {
            var _m = matrix_multiply(jolt_matrix(rest, _i), _turn);
            for (var _k = 0; _k < 16; _k++) buffer_poke(_b, _i * 64 + _k * 4, buffer_f32, _m[_k]);
        }
        jolt_ragdoll_set(_r, JoltBodyParam.Enabled, 1);
        jolt_ragdoll_set_pose(_r, _b, 0, 0);
        jolt_ragdoll_impulse(_r, _speed * 60, 0, 0);
    };
    for (var _i = 0; _i < 20; _i++) at(_i * 0.42, function() { drop(-6.1, random_range(-1.5, 1.5), high + 1.05, random_range(-50, 50), random_range(4.0, 5.2)); });
    control = function(_dt) { if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 60) drop(-6.1, random_range(-1.5, 1.5), high + 1.05, random_range(-60, 60), 4.5); };
    dress_paint(-2, 6.6, TOY_TEAL, 1.3);
    dress_pencils(3.4, 7.2);
    dress_spool(7.4, 5.4, TOY_YELLOW, 0.9);
    dress_books(-9, 6.5, 20, [[6, 4.4, 1.0, #274a58, 0], [5.4, 4, 0.8, #7a5a1e, 8]]);
    watch = [[0, 4.6, -6.6, 6.6, -3.0, 0, 5.2, 40], [4, 7.0, -6.0, 5.2, -1.4, 0, 3.7, 42], [9, 9.4, -4.4, 3.8, 0.8, 0, 2.0, 42]];
    ready();
}

// ---------------------------------------------------------------------------------------------------------------------
// A rope bridge between two piles of books. It swings, and an iron ball is too heavy for it: the ropes have a BreakForce
// ---------------------------------------------------------------------------------------------------------------------
#macro BRIDGE_PLANKS 24
function ToyBridge(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 15];
    help = "click: an iron ball falls there   space: push the bridge   R: again";
    jolt_world_set(world, JoltWorldParam.VelocityIterations, 24);
    jolt_world_set(world, JoltWorldParam.PositionIterations, 6);
    var _high = 5.6, _part = 0.6, _x0 = -BRIDGE_PLANKS * _part / 2;
    dress_books(_x0 - 3.3, 0, 0, [[6.4, 5.4, 1.6, #7d2a20, 0], [6.2, 5.0, 1.3, #27566a, 3], [6.0, 5.2, 1.5, #8a641e, -3], [6.0, 4.8, 1.2, #3c6a3a, 0]]);
    dress_books(-_x0 + 3.3, 0, 0, [[6.4, 5.4, 1.4, #3c6a3a, 0], [6.2, 5.2, 1.6, #8a641e, -3], [6.0, 5.0, 1.3, #7d2a20, 3], [6.0, 4.8, 1.3, #27566a, 0]]);

    // posts of turned wood on the books
    var _m = new ToyMesh();
    _m.use(Toy.Wood, TOY_PINE, false, 2).lathe([0, 0, 0.30, 0, 0.32, 0.06, 0.30, 0.18, 0.17, 0.28, 0.21, 0.8, 0.15, 1.3, 0.22, 1.42, 0.22, 1.56, 0.12, 1.62], 22);
    _m.use(Toy.Brass).place(0, 0, 1.76).ball(0.19, 18);
    var _posts = group(_m, 4), _post = jolt_shape_create_box(0.4, 0.4, 1.8, 0.05), _ends = [];
    for (var _i = 0; _i < 4; _i++)
    {
        var _s = _i & 1 ? 1 : -1, _e = _i < 2 ? -1 : 1, _x = _e * (-_x0 + 0.55), _slot = take(_posts);
        _ends[_i] = wall(_post, _x, _s * 1.35, _high + 0.9);
        toy_poke(matrices, _slot, matrix_build(_x, _s * 1.35, _high, 0, 0, 0, 1, 1, 1));
    }

    _m = new ToyMesh();
    _m.use(Toy.Wood, c_white, true, 1).box(_part * 0.86, 2.5, 0.14, 0.04);
    for (var _s = -1; _s <= 1; _s += 2) _m.place(0, _s * 1.08, 0.075).use(Toy.Brass).ball(0.05, 10, 1, 1, 0.5);
    var _planks = group(_m, BRIDGE_PLANKS), _plank = jolt_shape_create_box(_part * 0.86, 2.5, 0.14, 0.03);
    planks = [];
    joints = [];    // constraint, kind of rope, body a, place on it, body b, place on it
    ropes = [[], []];
    tie = function(_a, _b, _pa, _pb, _r, _long)
    {
        if (_pa[2] == undefined) { var _m = jolt_body_matrix(_a); _pa[2] = _m[14]; }
        if (_pb[2] == undefined) { var _m = jolt_body_matrix(_b); _pb[2] = _m[14]; }
        var _c = jolt_constraint_create_distance(_a, _b, _pa[0], _pa[1], _pa[2], _pb[0], _pb[1], _pb[2], 0, point_distance_3d(_pa[0], _pa[1], _pa[2], _pb[0], _pb[1], _pb[2]) * _long);
        jolt_constraint_set(_c, JoltConstraintParam.BreakForce, _r == 0.05 ? 270 : 300);
        array_push(joints, { link: _c, a: _a, b: _b, pa: toy_tie_local(_a, _pa), pb: toy_tie_local(_b, _pb), r: _r });
    };
    var _link = jolt_shape_create_capsule(0.045, _part * 0.8, 0), _sag = function(_k) { return -1.1 * (1 - sqr(_k * 2 - 1)); };
    for (var _i = 0; _i < BRIDGE_PLANKS; _i++)
    {
        var _k = (_i + 0.5) / BRIDGE_PLANKS, _x = _x0 + (_i + 0.5) * _part, _z = _high - 0.07 + _sag(_k);
        planks[_i] = put(_planks, _plank, _x, 0, _z, merge_color(#d9a566, #a8703c, random(1)), { mass: 0.9, angular_damping: 0.25, linear_damping: 0.06, friction: 0.8 });
        for (var _s = 0; _s < 2; _s++) ropes[_s][_i] = jolt_body_create_def(world, { shape: _link, x: _x, y: (_s * 2 - 1) * 1.35, z: _z + 1.2 + 0.25 * sqr(_k * 2 - 1), mass: 0.22, angular_damping: 0.5, linear_damping: 0.1 });
    }
    for (var _i = 0; _i <= BRIDGE_PLANKS; _i++) for (var _s = 0; _s < 2; _s++)
    {
        var _y = _s * 2 - 1, _x = _x0 + _i * _part, _end = _i == 0 ? _ends[_s] : _ends[2 + _s], _edge = _i == 0 || _i == BRIDGE_PLANKS;
        tie(_i == 0 ? _end : planks[_i - 1], _i == BRIDGE_PLANKS ? _end : planks[_i], _i == 0 ? [_x - 0.5, _y * 1.35, _high + 0.1] : [_x - _part * 0.5 + 0.24, _y * 1.08, undefined], _i == BRIDGE_PLANKS ? [_x + 0.5, _y * 1.35, _high + 0.1] : [_x + _part * 0.5 - 0.24, _y * 1.08, undefined], 0.045, 1.02);
        tie(_i == 0 ? _end : ropes[_s][_i - 1], _i == BRIDGE_PLANKS ? _end : ropes[_s][_i], _i == 0 ? [_x - 0.5, _y * 1.35, _high + 1.5] : [_x - 0.12, _y * 1.35, undefined], _i == BRIDGE_PLANKS ? [_x + 0.5, _y * 1.35, _high + 1.5] : [_x + 0.12, _y * 1.35, undefined], 0.05, 1.02);
        if (_i < BRIDGE_PLANKS && _i mod 2 == 1) tie(planks[_i], ropes[_s][_i], [_x + _part * 0.5, _y * 1.2, undefined], [_x + _part * 0.5, _y * 1.35, undefined], 0.032, 1.03);
    }
    // one drawn piece of rope for every joint, and one for every link of the hand ropes
    _m = new ToyMesh();
    var _line = [];
    for (var _i = 0; _i <= 12; _i++) array_push(_line, _i & 1 ? 1 : 0.92, _i / 12);
    _m.use(Toy.Cloth, #c9a56a).lathe(_line, 10);
    rope_first = slots;
    rope = group(_m, array_length(joints) + BRIDGE_PLANKS * 2);

    _m = new ToyMesh();
    _m.use(Toy.PaintedWood, c_white, true).ball(0.42, 26);
    marbles = group(_m, 8);
    marble = jolt_shape_create_sphere(0.42);
    var _paint = [TOY_RED, TOY_TEAL, TOY_YELLOW, TOY_CREAM, TOY_NAVY];
    for (var _i = 0; _i < 5; _i++) put(marbles, marble, _x0 - 1.0 - _i * 1.05, random_range(-0.3, 0.3), _high + 0.45, _paint[_i], { mass: 0.8, velocity_x: 3.4, friction: 0.5 });
    _m = new ToyMesh();
    _m.use(Toy.Steel).ball(1.0, 40);
    irons = group(_m, 6);
    iron = jolt_shape_create_sphere(1.0);
    hit = -1;
    broken = 0;
    // a small village under the bridge, to be hit
    var _signs = [TOY_RED, TOY_TEAL, TOY_YELLOW, TOY_GREEN, TOY_NAVY]; // no cream: its sign would not be seen
    var _blocks = group(toy_block(0.9), 40), _block = jolt_shape_create_box(0.89, 0.89, 0.89, 0.03);
    jolt_shape_set(_block, JoltShapeParam.Density, 60);
    var _tx = [-4.6, -0.4, 4.0], _ty = [-2.6, 3.0, -2.4];
    for (var _t = 0; _t < 3; _t++) for (var _i = 0; _i < 6; _i++) put(_blocks, _block, _tx[_t] + (_i mod 2) * 0.93 + (_i div 4) * 0.4, _ty[_t] + random_range(-0.05, 0.05), 0.45 + (_i div 2) * 0.89, _signs[(_i * 2 + _t) mod 5], { rz: irandom(3) * 90, asleep: true });

    drop_iron = function(_x, _y)
    {
        if (irons.used >= 6) return;
        put(irons, iron, _x, _y, 13, c_white, { mass: 320, velocity_z: -8, friction: 0.5, bounce: 0.1 });
    };
    push = function(_v) { for (var _i = 4; _i < BRIDGE_PLANKS - 4; _i++) jolt_body_set_velocity(planks[_i], 0, _v * dsin((_i + 0.5) * 180 / BRIDGE_PLANKS), 0); };
    at(0, function() { push(3.6); });
    at(2.9, function() { drop_iron(0.6, 0.1); });
    broke = function(_e) { if (_e.kind == JoltEvent.Break) { broken++; if (hit < 0) hit = clock; for (var _i = 0; _i < array_length(joints); _i++) if (joints[_i].link == _e.a) joints[_i].link = -1; } };
    before_step = function(_dt) { };
    after = function(_dt)
    {
        jolt_world_each_event(world, broke);
        var _n = array_length(joints), _slot = rope_first;
        for (var _i = 0; _i < _n; _i++)
        {
            var _j = joints[_i], _a = matrix_transform_vertex(jolt_body_matrix(_j.a), _j.pa[0], _j.pa[1], _j.pa[2]), _b = matrix_transform_vertex(jolt_body_matrix(_j.b), _j.pb[0], _j.pb[1], _j.pb[2]);
            toy_rope(matrices, _slot, _a, _b, _j.link == -1 ? 0 : _j.r);
            _slot++;
        }
        for (var _s = 0; _s < 2; _s++) for (var _i = 0; _i < BRIDGE_PLANKS; _i++)
        {
            var _w = jolt_body_matrix(ropes[_s][_i]), _h = 0.20;
            toy_rope(matrices, _slot, matrix_transform_vertex(_w, -_h, 0, 0), matrix_transform_vertex(_w, _h, 0, 0), 0.05);
            _slot++;
        }
    };
    control = function(_dt)
    {
        if (keyboard_check_pressed(vk_space)) push(4);
        if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 60 && device_mouse_y_to_gui(0) < DEMO_H - 60) { var _h = pointed(); if (_h != undefined) drop_iron(clamp(_h.x, -6, 6), clamp(_h.y, -0.8, 0.8)); }
    };
    slow = function() { return hit >= 0 && clock - hit < 2.4 ? lerp(0.22, 1, clamp((clock - hit - 1.6) / 0.8, 0, 1)) : 1; };
    dress_paint(-3, 8.5, TOY_TEAL, 1.7);
    dress_pencils(5, 9);
    dress_spool(1.6, 7.6, TOY_RED, 1.1);
    watch = [[0, 4.6, -9.2, 7.4, 1.0, 0, 4.8, 42], [2.9, 3, -14.2, 7.0, 0.3, 0, 4.7, 46], [5.5, -2.5, -15.5, 5.6, 0.4, 0, 3.9, 46], [9, -7, -14.5, 4.6, 0.4, 0, 3.0, 46]];
    ready();
}

/// Where a place of the world is on a body
function toy_tie_local(_body, _p)
{
    var _m = jolt_body_matrix(_body), _x = _p[0] - _m[12], _y = _p[1] - _m[13], _z = _p[2] - _m[14];
    return [_x * _m[0] + _y * _m[1] + _z * _m[2], _x * _m[4] + _y * _m[5] + _z * _m[6], _x * _m[8] + _y * _m[9] + _z * _m[10]];
}

/// A piece of rope from a to b in a slot
function toy_rope(_buffer, _slot, _a, _b, _r)
{
    var _dx = _b[0] - _a[0], _dy = _b[1] - _a[1], _dz = _b[2] - _a[2], _l = max(0.0001, point_distance_3d(0, 0, 0, _dx, _dy, _dz)), _x = _dx / _l, _y = _dy / _l, _z = _dz / _l;
    var _flat = point_distance(0, 0, _x, _y), _ux = _flat > 0.05 ? -_y / _flat : 1, _uy = _flat > 0.05 ? _x / _flat : 0;
    var _wx = _y * 0 - _z * _uy, _wy = _z * _ux, _wz = _x * _uy - _y * _ux;
    toy_poke(_buffer, _slot, [_ux * _r, _uy * _r, 0, 0, _wx * _r, _wy * _r, _wz * _r, 0, _dx, _dy, _dz, 0, _a[0], _a[1], _a[2], 1]);
}

// ---------------------------------------------------------------------------------------------------------------------
// Cloth, a balloon and jelly
// ---------------------------------------------------------------------------------------------------------------------
function ToySoft(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 11];
    help = "click: a marble falls there   R: again";
    var _m = new ToyMesh(), _paint = [TOY_RED, TOY_TEAL, TOY_YELLOW, TOY_CREAM, TOY_NAVY, TOY_GREEN];
    // a cloth between four posts
    var _n = 27, _cell = 0.2, _w = (_n - 1) * _cell, _h = 2.7;
    cloth_def = jolt_soft_def_create_cloth(_n, _n, _cell);
    for (var _i = 0; _i < _n; _i++) for (var _k = 0; _k < _n; _k++) if ((_i == 0 || _i == _n - 1) && (_k == 0 || _k == _n - 1)) jolt_soft_def_pin(cloth_def, _i + _k * _n, 0);
    cloth = jolt_soft_create(world, cloth_def, 5, 0, 0.6, _h, 0, 0, 0);
    jolt_body_set(cloth, JoltBodyParam.VertexRadius, 0.05);
    jolt_body_set(cloth, JoltBodyParam.Iterations, 12);
    for (var _i = 0; _i < 4; _i++) jolt_soft_move_vertex(cloth, (_i & 1 ? _n - 1 : 0) + (_i & 2 ? _n - 1 : 0) * _n, (_i & 1 ? 1 : -1) * _w * 0.43, 0.6 + (_i & 2 ? 1 : -1) * _w * 0.43, _h); // looser than flat
    soft(cloth, TOY_TEAL, Toy.Cloth, 1);
    for (var _i = 0; _i < 4; _i++)
    {
        var _x = (_i & 1 ? 1 : -1) * (_w * 0.43 + 0.12), _y = 0.6 + (_i & 2 ? 1 : -1) * (_w * 0.43 + 0.12);
        _m.place(_x, _y, 0).use(Toy.Wood, TOY_PINE, false, 2).lathe([0, 0, 0.42, 0, 0.44, 0.08, 0.40, 0.2, 0.17, 0.32, 0.14, 0.9, 0.20, 1.1, 0.14, 1.3, 0.12, 2.3, 0.18, 2.5, 0.18, 2.72, 0.1, 2.8], 22);
        _m.use(Toy.Brass).place(_x, _y, _h + 0.24).ball(0.19, 18);
        solid_box(0.3, 0.3, _h, _x, _y, _h / 2);
    }
    // rims that keep the other two in place
    for (var _k = -1; _k <= 1; _k += 2) for (var _i = 0; _i < 20; _i++) solid_box(0.2, 0.9, 0.5, _k * 5.35 + dcos(_i * 18) * 2.2, -0.4 + dsin(_i * 18) * 2.2, 0.25, 0, 0, -_i * 18, 0.4);
    _m.place(5.35, -0.4, 0).use(Toy.Wood, TOY_OAK).lathe([0, 0.03, 2.0, 0.03, 2.05, 0.42, 2.12, 0.5, 2.24, 0.5, 2.3, 0.42, 2.3, 0.05, 2.25, 0], 48);
    // plates of brass for the other two
    _m.place(-5.35, -0.4, 0).use(Toy.Brass).lathe([0, 0.06, 1.95, 0.06, 2.05, 0.42, 2.12, 0.5, 2.24, 0.5, 2.3, 0.42, 2.28, 0.05, 2.2, 0], 48);
    prop(_m);
    jelly = jolt_soft_create(world, jolt_soft_def_create_cube(2.1, 9), 26, -5.35, -0.4, 2.6, 8, 5, 24);
    jolt_body_set(jelly, JoltBodyParam.Iterations, 3);
    soft(jelly, #c8281e, Toy.Jelly);
    jolt_body_set(jelly, JoltBodyParam.VertexRadius, 0.03);
    solid_box(3.0, 3.0, 0.08, -5.4, -0.4, 0.04);
    balloon = jolt_soft_create(world, jolt_soft_def_create_ball(1.3, 4), 1.2, 5.35, -0.4, 2.9, 0, 0, 0);
    jolt_body_set(balloon, JoltBodyParam.Pressure, 2600);
    jolt_body_set(balloon, JoltBodyParam.VertexRadius, 0.03);
    jolt_body_set(balloon, JoltBodyParam.Bounce, 0.4);
    soft(balloon, #f0a020, Toy.Balloon);

    _m = new ToyMesh();
    _m.use(Toy.PaintedWood, c_white, true).ball(0.36, 26);
    marbles = group(_m, 60);
    marble = jolt_shape_create_sphere(0.36);
    blocks = group(toy_block(0.8), 6);
    block = jolt_shape_create_box(0.79, 0.79, 0.79, 0.03);
    paints = _paint;
    drop = function(_x, _y, _z = 6.5, _mass = 2.2)
    {
        if (marbles.used >= marbles.count) return;
        put(marbles, marble, _x, _y, _z, paints[marbles.used mod 6], { mass: _mass, bounce: 0.3, friction: 0.4 });
    };
    for (var _i = 0; _i < 22; _i++) at(0.5 + _i * 0.27, function() { drop(random_range(-1.3, 1.3), 0.6 + random_range(-1.3, 1.3), 7.2, 1.6); });
    at(1.8, function() { put(blocks, block, -5.35, -0.4, 6.6, TOY_YELLOW, { mass: 9, rx: 20, ry: 30 }); });
    at(2.4, function() { put(blocks, block, 5.3, -0.5, 6.8, TOY_RED, { mass: 5, rx: 30, rz: 30 }); });
    at(4.0, function() { drop(-5.6, -0.6, 7, 7); });
    at(4.5, function() { put(blocks, block, 5.4, -0.5, 7, TOY_TEAL, { mass: 6, ry: 40, rz: 30 }); });
    at(5.2, function() { drop(-5.1, -0.2, 7, 7); });
    before_step = function(_dt) { };
    control = function(_dt) { if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 60 && device_mouse_y_to_gui(0) < DEMO_H - 60) { var _h = pointed(); if (_h != undefined) drop(_h.x, _h.y, 7.5, 3); } };
    dress_paint(-2.4, 7.4, TOY_RED, 1.4);
    dress_pencils(3.2, 7.8);
    dress_spool(8.4, 5.4, TOY_NAVY, 1.1);
    dress_books(-9.5, 6.0, 14, [[6, 4.4, 1.1, #7d2a20, 0], [5.4, 4, 0.9, #27566a, 8]]);
    watch = [[0, -4.0, -13.4, 5.8, -0.6, 0, 2.0, 43], [4.5, 0.6, -14, 5.2, 0, 0, 1.9, 43], [9, 4.4, -13.2, 4.8, 0.5, 0, 1.8, 43]];
    ready();
}

// ---------------------------------------------------------------------------------------------------------------------
// A tin robot that walks up steps, takes the lift and pushes the crates off. A character, not a body
// ---------------------------------------------------------------------------------------------------------------------
function ToyRobot(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 14];
    help = "arrows or left / right side of the screen: walk   space or tap above: jump   R: again";
    var _m = new ToyMesh(), _wood = [ #c58b50, #bb8148];
    for (var _i = 0; _i < 5; _i++) // steps
    {
        var _z = (_i + 1) * 0.34, _x = 5.6 - _i * 0.8;
        solid_box(0.8, 2.6, _z, _x, 0, _z / 2);
        _m.place(_x, 0, _z / 2).use(Toy.PaintedWood, _i & 1 ? TOY_TEAL : TOY_CREAM, false, 1).box(0.79, 2.6, _z, 0.05);
    }
    solid_box(2.0, 2.6, 1.7, 1.4, 0, 0.85);
    _m.place(1.4, 0, 0.8).use(Toy.PaintedWood, TOY_TEAL).box(1.98, 2.56, 1.6, 0.05).place(1.4, 0, 1.64).use(Toy.Wood, TOY_OAK).box(2.04, 2.7, 0.12, 0.03);
    // the high floor on turned posts
    var _top = 4.3;
    solid_box(7.4, 2.8, 0.3, -5.7, 0, _top - 0.15);
    for (var _i = 0; _i < 7; _i++) _m.place(-5.7, -1.2 + _i * 0.4, _top - 0.15).use(Toy.Wood, _wood[_i & 1]).box(7.4, 0.39, 0.3, 0.04);
    for (var _i = 0; _i < 6; _i++)
    {
        var _x = -2.5 - (_i div 2) * 3.2, _y = _i & 1 ? 1.1 : -1.1;
        _m.place(_x, _y, 0).use(Toy.Wood, TOY_PINE, false, 2).lathe([0, 0, 0.34, 0, 0.36, 0.1, 0.32, 0.25, 0.16, 0.4, 0.2, 1.6, 0.27, 2.0, 0.2, 2.4, 0.15, 3.5, 0.26, 3.7, 0.26, _top - 0.3], 20);
        solid_box(0.4, 0.4, _top - 0.3, _x, _y, (_top - 0.3) / 2);
    }
    // the lift: four brass rails and a platform
    for (var _i = 0; _i < 4; _i++)
    {
        var _x = -0.78 + (_i & 1 ? 0.95 : -0.95), _y = _i & 2 ? 1.36 : -1.36;
        _m.place().use(Toy.Brass).tube([_x, _y, 0, _x, _y, 6.6], 0.07, 12);
        _m.place(_x, _y, 6.65).ball(0.13, 14);
    }
    _m.place().use(Toy.Brass).tube([-1.73, -1.36, 6.5, 0.17, -1.36, 6.5], 0.05).tube([-1.73, 1.36, 6.5, 0.17, 1.36, 6.5], 0.05).tube([-1.73, -1.36, 6.5, -1.73, 1.36, 6.5], 0.05).tube([0.17, -1.36, 6.5, 0.17, 1.36, 6.5], 0.05);
    prop(_m);
    _m = new ToyMesh();
    _m.use(Toy.Paint, TOY_RED).box(2.0, 2.6, 0.22, 0.05).use(Toy.Brass).place(0, 0, 0.115).box(1.7, 2.3, 0.02, 0.008);
    for (var _i = 0; _i < 4; _i++) _m.place(_i & 1 ? 0.95 : -0.95, _i & 2 ? 1.36 : -1.36, 0).cylinder(0.13, 0.4, 16);
    lift_z = 1.59;
    lift_body = put(group(_m, 1), jolt_shape_create_box(1.86, 2.6, 0.22, -1), -0.78, 0, lift_z, c_white, { type: JoltBody.Kinematic, friction: 0.9 });
    lift_high = _top - 0.11;

    // crates of slats
    _m = new ToyMesh();
    _m.use(Toy.Wood, #a8713a, true).box(0.92, 0.92, 0.92, 0.02);
    for (var _f = 0; _f < 6; _f++) for (var _k = 0; _k < 5; _k++)
    {
        var _s = _f & 1 ? 1 : -1;
        _m.m = matrix_multiply(matrix_build(_k == 4 ? 0 : (_k < 2 ? 0 : (_k == 2 ? -0.43 : 0.43)), _k == 4 ? 0 : (_k == 0 ? -0.43 : (_k == 1 ? 0.43 : 0)), _s * 0.475, 0, 0, _k == 4 ? 45 : (_k < 2 ? 0 : 90), 1, 1, 1), _f < 2 ? matrix_build_identity() : (_f < 4 ? toy_along_x(0, 0, 0) : toy_along_y(0, 0, 0)));
        _m.use(Toy.Wood, #d6a468).box(_k == 4 ? 1.10 : 1.0, 0.13, _k == 4 ? 0.035 : 0.05, 0.012);
    }
    var _crates = group(_m, 12), _crate = jolt_shape_create_box(1, 1, 1, 0.02);
    crates = [[-5.0, 0.0], [-5.0, 0.0], [-6.3, 0.0], [-7.6, 0.0], [-7.6, 0.0], [-7.6, 0.0], [-10.6, 3.2], [-10.6, 3.2]];
    var _high = [0, 1, 0, 0, 1, 2, -4.3, -3.3];
    for (var _i = 0; _i < 8; _i++) put(_crates, _crate, crates[_i][0], crates[_i][1], _top + 0.5 + _high[_i] * 1.0, c_white, { mass: 9, friction: 0.35, rz: random_range(-2, 2), asleep: true });
    for (var _i = 0; _i < 4; _i++) put(_crates, _crate, -11.6 - (_i & 1) * 1.05, -0.6 + (_i div 2) * 1.1, 0.5, c_white, { mass: 9, rz: random_range(-10, 10), asleep: true });

    // the robot: body, head, leg, arm, key. Its feet are the origin
    parts = [];
    _m = new ToyMesh();
    _m.place(0, 0, 0.98).use(Toy.Paint, TOY_TEAL).box(0.62, 0.82, 0.78, 0.10).use(Toy.Brass).place(0.315, 0, 1.02).box(0.03, 0.52, 0.42, 0.012);
    _m.use(Toy.Paint, TOY_CREAM);
    _m.m = toy_along_x(0.335, 0.11, 1.08);
    _m.lathe([0.11, -0.01, 0.11, 0.012, 0, 0.012], 20);
    _m.place(0.34, 0.11, 1.10).use(Toy.Paint, TOY_RED).box(0.02, 0.018, 0.09, 0.004);
    for (var _i = 0; _i < 3; _i++) { _m.m = toy_along_x(0.33, -0.14, 0.92 + _i * 0.10); _m.use(Toy.Glow, _i == 0 ? #ff4020 : (_i == 1 ? #ffb030 : #40e080)).lathe([0.035, 0, 0.03, 0.025, 0, 0.035], 12); }
    _m.place(0, 0, 0.56).use(Toy.Steel).box(0.5, 0.7, 0.10, 0.03).place(0, 0, 1.42).cylinder(0.15, 0.14, 18);
    for (var _s = -1; _s <= 1; _s += 2) { _m.m = toy_along_y(0, _s * 0.44, 1.18); _m.use(Toy.Brass).lathe([0, -0.06, 0.13, -0.05, 0.13, 0.05, 0, 0.06], 20); }
    array_push(parts, take(group(_m, 1)));
    _m = new ToyMesh();
    _m.place(0, 0, 0.26).use(Toy.Paint, TOY_CREAM).box(0.52, 0.60, 0.46, 0.12).place(0.262, 0, 0.13).use(Toy.Steel).box(0.02, 0.34, 0.09, 0.008);
    for (var _s = -1; _s <= 1; _s += 2) { _m.m = toy_along_x(0.24, _s * 0.14, 0.32); _m.use(Toy.Brass).lathe([0.12, 0, 0.12, 0.05, 0.09, 0.06], 20).use(Toy.Glow, #ffd070).lathe([0.09, 0.045, 0.05, 0.07, 0, 0.075], 16); _m.m = toy_along_y(0, _s * 0.32, 0.26); _m.use(Toy.Brass).lathe([0, -0.05, 0.07, -0.04, 0.07, 0.04, 0, 0.05], 18); }
    _m.place(0, 0, 0.58).use(Toy.Steel).lathe([0.02, -0.1, 0.02, 0.18], 8).place(0, 0, 0.80).use(Toy.Glow, #ff5030).ball(0.06, 14);
    array_push(parts, take(group(_m, 1)));
    _m = new ToyMesh(); // a leg, hanging from the hip
    _m.place(0, 0, -0.2).use(Toy.Steel).cylinder(0.10, 0.42, 14).place(0.07, 0, -0.45).use(Toy.Paint, TOY_RED).box(0.48, 0.28, 0.17, 0.06);
    var _g = group(_m, 2);
    array_push(parts, take(_g), take(_g));
    _m = new ToyMesh(); // an arm
    _m.place(0, 0, -0.22).use(Toy.Steel).cylinder(0.065, 0.46, 12).place(0, 0, -0.46).use(Toy.Paint, TOY_RED).box(0.17, 0.17, 0.15, 0.05);
    for (var _s = -1; _s <= 1; _s += 2) _m.place(0, _s * 0.065, -0.58).use(Toy.Brass).box(0.08, 0.035, 0.14, 0.014);
    _g = group(_m, 2);
    array_push(parts, take(_g), take(_g));
    _m = new ToyMesh();
    _m.m = toy_along_x(0, 0, 0);
    _m.use(Toy.Brass).lathe([0.04, -0.3, 0.04, 0.02], 10);
    for (var _s = -1; _s <= 1; _s += 2) { var _line = []; for (var _i = 0; _i <= 14; _i++) array_push(_line, -0.36, _s * 0.19 + dcos(_i * 360 / 14) * 0.15, dsin(_i * 360 / 14) * 0.13); _m.place().tube(_line, 0.04, 8); }
    array_push(parts, take(group(_m, 1)));

    robot = jolt_character_create(world, { x: 7.6, y: 0, z: 0, height: 1.7, radius: 0.36, step_height: 0.45, strength: 900, jump_speed: 5.4 });
    walk = 0;
    turn = 180;
    push = 0;
    cheer = 0;
    aim = [7.6, 0, 1];
    waited = 0;
    want = [0, 0];
    self_walk = true;
    before_step = function(_dt)
    {
        var _x = jolt_character_get(robot, JoltCharacterParam.X), _z = jolt_character_get(robot, JoltCharacterParam.Z), _on = _x < -0.35 && _x > -1.5 && _z > 1.4;
        if (auto || self_walk)
        {
            want = [-2.9, -jolt_character_get(robot, JoltCharacterParam.Y) * 2];
            if (_x < -0.7 && _x > -1.6 && lift_z < lift_high - 0.02) want = [0, 0];
            if (_x < -8.75) want = [0, 0];
        }
        jolt_character_move(robot, want[0], want[1], 0);
        waited = _on ? waited + _dt : 0;
        if (waited > 0.45) lift_z = min(lift_high, lift_z + 1.5 * _dt * clamp((lift_high - lift_z) * 3 + 0.1, 0, 1) * clamp(waited - 0.45, 0, 1) * 1.3);
        else if (_x > 0.6 || _z < 1.4) lift_z = max(1.59, lift_z - 1.2 * _dt);
        jolt_body_move_to(lift_body, -0.78, 0, lift_z, 0, 0, 0, _dt);
    };
    after = function(_dt)
    {
        var _p = jolt_character_get_position(robot), _v = jolt_character_get(robot, JoltCharacterParam.Speed), _k = 1 - exp(-6 * (auto ? 1 / 60 : delta_time / 1000000));
        walk += _v * _dt * 210;
        if (want[0] != 0 || want[1] != 0) turn += angle_difference(darctan2(want[1], want[0]), turn) * _k;
        var _swing = min(1, _v / 1.6), _rock = dsin(walk) * 5 * _swing, _close = false;
        for (var _i = 0; _i < 3; _i++) aim[_i] = lerp(aim[_i], _i == 0 ? _p.x : (_i == 1 ? _p.y : _p.z), _k * 0.6);
        push = lerp(push, _p.x < -3.6 && _p.z > 4 && _p.x > -8.5 ? 1 : 0, _k * 0.6);
        cheer = lerp(cheer, _p.x < -8.6 && _p.z > 4 && _v < 0.3 ? 1 : 0, _k * 0.7); // done: it waves
        var _base = matrix_multiply(matrix_build(0, 0, 0.02 * abs(dsin(walk)) * _swing, _rock, 0, 0, 1, 1, 1), matrix_build(_p.x, _p.y, _p.z, 0, 0, -turn, 1, 1, 1));
        toy_poke(matrices, parts[0], _base);
        toy_poke(matrices, parts[1], matrix_multiply(matrix_build(0, 0, 1.46, _rock * -0.6, 0, dsin(clock * 90) * 10 * (1 - push), 1, 1, 1), _base));
        for (var _s = 0; _s < 2; _s++)
        {
            var _side = _s ? 1 : -1, _a = dsin(walk) * 32 * _swing * _side;
            toy_poke(matrices, parts[2 + _s], matrix_multiply(matrix_build(0, _side * 0.21, 0.55, 0, _a, 0, 1, 1, 1), _base));
            toy_poke(matrices, parts[4 + _s], matrix_multiply(matrix_build(0, _side * 0.55, 1.18, _side * -4, lerp(lerp(-_a * 0.9, 78, push), 160 + dsin(clock * 700) * 16, _s ? cheer : 0), 0, 1, 1, 1), _base));
        }
        toy_poke(matrices, parts[6], matrix_multiply(matrix_build(-0.33, 0, 1.05, clock * -170, 0, 0, 1, 1, 1), _base));
    };
    control = function(_dt)
    {
        var _r = keyboard_check(vk_right), _l = keyboard_check(vk_left), _u = keyboard_check(vk_up), _d = keyboard_check(vk_down), _jump = keyboard_check_pressed(vk_space);
        if ((os_type == os_android || os_type == os_ios) && mouse_check_button(mb_left) && device_mouse_y_to_gui(0) > 60)
        {
            if (device_mouse_y_to_gui(0) < DEMO_H * 0.4) _jump |= mouse_check_button_pressed(mb_left);
            else if (device_mouse_x_to_gui(0) > DEMO_W * 0.6) _r = true;
            else if (device_mouse_x_to_gui(0) < DEMO_W * 0.4) _l = true;
        }
        if (_r || _l || _u || _d || _jump) self_walk = false;
        if (!self_walk) want = [(_l - _r) * 2.6, (_u - _d) * 2.2];
        if (_jump) jolt_character_jump(robot);
    };
    view_of = function()
    {
        var _k = clamp((5.5 - aim[0]) / 14, 0, 1);
        return [aim[0] - 3.0 + 2.6 * smooth(clamp((-1.5 - aim[0]) / 2.5, 0, 1)) - 3.4 * smooth(clamp((-6.4 - aim[0]) / 2.2, 0, 1)), -8.8, aim[2] + lerp(1.9, 1.7, _k), aim[0] - lerp(0.9, 1.5, _k), 0, aim[2] + 0.8, 42];
    };
    dress_paint(3.6, 6.4, TOY_YELLOW, 1.6);
    dress_pencils(-1.8, 7.4);
    dress_spool(6.6, 5.0, TOY_RED, 1.1);
    dress_books(-9.4, 7.4, 10, [[7, 5.0, 1.3, #7d2a20, 0], [6.4, 4.6, 1.1, #27566a, 6], [6, 4.4, 1.2, #8a641e, -5]]);
    ready();
}

// ---------------------------------------------------------------------------------------------------------------------
// A marble machine: a motor and gears turn a wheel that lets marbles through, they fill a bucket on a rope, and the bucket lets the pendulum go
// ---------------------------------------------------------------------------------------------------------------------
function ToyMachine(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 15];
    help = "space: let the pendulum go   click: a marble falls there   R: again";
    jolt_world_set(world, JoltWorldParam.VelocityIterations, 16);
    var _m = new ToyMesh();
    // the board
    for (var _i = 0; _i < 12; _i++) _m.place(-6.6 + _i * 1.2, 1.25, 5.6).use(Toy.Wood, _i & 1 ? #8a5a34 : #80522e, false, 2).box(1.19, 0.3, 11.2, 0.05);
    _m.place(0, 1.2, 11.3).use(Toy.Wood, TOY_DARK).box(14.8, 0.6, 0.3, 0.08).place(0, 1.0, 0.16).box(14.8, 1.2, 0.32, 0.08);
    for (var _s = -1; _s <= 1; _s += 2) _m.place(_s * 7.4, 1.2, 5.7).use(Toy.Wood, TOY_DARK, false, 2).box(0.34, 0.6, 11.4, 0.08);
    wall(jolt_shape_create_box(15, 0.3, 11.4, -1), 0, 1.25, 5.7, 0, 0, 0, 0.1);
    var _glass = wall(jolt_shape_create_box(15, 0.3, 11.4, -1), 0, -0.68, 5.7, 0, 0, 0, 0.05); // keeps the marbles in, as glass would
    jolt_body_set(_glass, JoltBodyParam.Layer, 1);
    board = _m;

    // slopes for the marbles: from, to
    slope = function(_x1, _z1, _x2, _z2, _color, _friction = 0.5)
    {
        var _l = point_distance(_x1, _z1, _x2, _z2), _a = darctan2(_z2 - _z1, _x2 - _x1), _x = (_x1 + _x2) / 2, _z = (_z1 + _z2) / 2;
        var _b = wall(jolt_shape_create_box(_l, 1.6, 0.16, 0.02), _x, 0.25, _z, 0, _a, 0, _friction);
        var _w = jolt_body_matrix(_b);
        board.m = _w;
        board.use(Toy.PaintedWood, _color).box(_l, 1.6, 0.16, 0.04);
        board.m = matrix_multiply(matrix_build(0, -0.84, 0.12, 0, 0, 0, 1, 1, 1), _w);
        board.use(Toy.Brass).box(_l, 0.06, 0.34, 0.02);
    };
    slope(5.0, 11.4, 2.95, 10.1, TOY_RED, 0.05);     // the funnel
    slope(0.0, 11.4, 2.05, 10.1, TOY_RED, 0.05);
    slope(3.62, 10.1, 3.60, 8.1, TOY_RED, 0.05);
    slope(2.9, 7.75, -3.3, 6.96, TOY_YELLOW, 0.3);
    slope(-6.3, 6.1, 0.3, 5.03, TOY_TEAL, 0.3);
    slope(-6.35, 7.9, -6.35, 6.1, TOY_TEAL);
    slope(2.15, 5.75, 2.15, 2.4, TOY_RED, 0.05); // keeps the fast ones over the bucket

    // gears: teeth, x, z, colour. Each one is turned so that its teeth fit into the one before
    var _train = [[12, 2.5, 8.85], [24, 0, 0, 14], [12, 0, 0, -72], [24, 0, 0, -96], [12, 0, 0, -38]], _size = 0.075, _phase = 0;
    hinges = [];
    gears = [];
    for (var _i = 0; _i < array_length(_train); _i++)
    {
        var _g = _train[_i], _r = _g[0] * _size;
        if (_i > 0) // beside the last one, in the direction of its angle (from +x, up)
        {
            var _q = _train[_i - 1], _d = (_q[0] + _g[0]) * _size;
            _g[1] = _q[1] + dcos(_g[3]) * _d;
            _g[2] = _q[2] + dsin(_g[3]) * _d;
            // angles in the picture of a gear run from z to x
            var _way = 90 - _g[3], _at = frac((_way - _phase) / (360 / _q[0]) + 100); // how far the tooth of the last one is from the line
            _phase = _way + 180 + (_at - 0.5) * 360 / _g[0] + 0;
        }
        _m = new ToyMesh();
        _m.m = matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, 1, 1, 1), toy_along_y(0, 0, 0));
        var _c = dcos(_phase), _s = dsin(_phase);
        _m.m = matrix_multiply([_c, _s, 0, 0, -_s, _c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], toy_along_y(0, 0, 0));
        _m.use(_i & 1 ? Toy.Brass : (_i == 4 ? Toy.Steel : Toy.Brass)).gear(_g[0], _r, 0.26, _g[0] > 20 ? 6 : 4);
        var _shape = jolt_shape_create_cylinder(_r, 0.26, 1), _y = 0.86;
        if (_i == 0) // the wheel that lets marbles through is on the same axle
        {
            _shape = jolt_shape_create_compound();
            jolt_shape_compound_add(_shape, jolt_shape_create_cylinder(0.26, 1.5, 1), 0, -0.72, 0, 0, 0, 0, 0);
            for (var _k = 0; _k < 5; _k++)
            {
                jolt_shape_compound_add(_shape, jolt_shape_create_box(0.12, 1.3, 0.6, 0.02), dsin(_k * 72) * 0.5, -0.76, dcos(_k * 72) * 0.5, 0, -_k * 72 * -1, 0, 0);
                _m.m = matrix_multiply(matrix_build(0, 0, 0.5, 0, 0, 0, 1, 1, 1), matrix_build(0, -0.76, 0, 0, _k * 72, 0, 1, 1, 1));
                _m.use(Toy.PaintedWood, _k & 1 ? TOY_RED : TOY_CREAM).box(0.12, 1.3, 0.6, 0.03);
            }
            _m.m = toy_along_y(0, -0.76, 0);
            _m.use(Toy.Brass).cylinder(0.26, 1.42, 20);
        }
        gears[_i] = put(group(_m, 1), _shape, _g[1], _y, _g[2], c_white, { mass: 4 + _r * 6, angular_damping: 0.02, mask: _i == 0 ? -1 : 0, allow_sleep: false });
        hinges[_i] = jolt_constraint_create_hinge(gears[_i], 0, _g[1], _y, _g[2], 0, 1, 0, -180, 180);
        if (_i > 0) jolt_constraint_create_gear(hinges[_i & 1 ? _i - 1 : _i], hinges[_i & 1 ? _i : _i - 1], 2); // the small one first: Jolt keeps the angles together only when the ratio is a whole number
        board.m = toy_along_y(_g[1], 1.0, _g[2]);
        board.use(Toy.Steel).cylinder(0.13, 0.5, 16);
    }
    jolt_constraint_set(hinges[4], JoltConstraintParam.Motor, JoltMotor.Speed);
    jolt_constraint_set(hinges[4], JoltConstraintParam.MotorSpeed, 105);

    // two buckets on one rope
    rope_top = 6.35;
    _m = new ToyMesh();
    _m.use(Toy.Paint, TOY_NAVY).lathe([0, -0.6, 0.63, -0.6, 0.66, -0.55, 0.74, 0.5], 30).lathe([0.69, 0.5, 0.63, -0.52, 0, -0.52], 30).use(Toy.Brass).lathe([0.72, 0.46, 0.77, 0.48, 0.77, 0.56, 0.67, 0.56, 0.67, 0.48], 30);
    var _line = [];
    for (var _i = 0; _i <= 16; _i++) array_push(_line, dcos(_i * 180 / 16) * 0.72, 0, 0.5 + dsin(_i * 180 / 16) * 0.75);
    _m.tube(_line, 0.035, 8);
    var _buckets = group(_m, 2), _bucket = jolt_shape_create_compound();
    jolt_shape_compound_add(_bucket, jolt_shape_create_cylinder(0.54, 0.08, 2), 0, 0, -0.56, 0, 0, 0, 0);
    for (var _k = 0; _k < 12; _k++) jolt_shape_compound_add(_bucket, jolt_shape_create_box(0.06, 0.38, 1.08, 0.01), dcos(_k * 30) * 0.65, dsin(_k * 30) * 0.65, 0, 0, 0, -_k * 30, 0);
    bucket_x = [1.25, 3.35];
    buckets = [];
    for (var _i = 0; _i < 2; _i++)
    {
        buckets[_i] = put(_buckets, _bucket, bucket_x[_i], 0.1, _i == 0 ? 3.7 : 1.3, c_white, { mass: _i == 0 ? 4.3 : 6.4, linear_damping: 0.5, angular_damping: 3, allow_sleep: false });
        jolt_body_set(buckets[_i], JoltBodyParam.LockX, 1);
        jolt_body_set(buckets[_i], JoltBodyParam.LockY, 1);
        jolt_body_set(buckets[_i], JoltBodyParam.LockTurnX, 1);
        jolt_body_set(buckets[_i], JoltBodyParam.LockTurnY, 1);
        jolt_body_set(buckets[_i], JoltBodyParam.LockTurnZ, 1);
        board.m = toy_along_y(bucket_x[_i], 0.5, rope_top);
        board.use(Toy.Steel).cylinder(0.09, 1.3, 14);
        board.m = toy_along_y(bucket_x[_i], 0.1, rope_top);
        board.use(Toy.Brass).lathe([0, -0.13, 0.42, -0.13, 0.42, -0.09, 0.34, -0.03, 0.34, 0.03, 0.42, 0.09, 0.42, 0.13, 0, 0.13], 28);
    }
    jolt_constraint_create_pulley(buckets[0], buckets[1], bucket_x[0], 0.1, 4.95, bucket_x[0], 0.1, rope_top, bucket_x[1], 0.1, 2.55, bucket_x[1], 0.1, rope_top, 1);
    _m = new ToyMesh();
    _line = [];
    for (var _i = 0; _i <= 12; _i++) array_push(_line, _i & 1 ? 1 : 0.92, _i / 12);
    _m.use(Toy.Cloth, #c9a56a).lathe(_line, 10);
    var _ropes = group(_m, 5);
    ropes = [take(_ropes), take(_ropes), take(_ropes), take(_ropes), take(_ropes)];
    _m = new ToyMesh(); // the weight in the second one
    _m.use(Toy.Brass).cylinder(0.42, 0.5, 26, 0.06).place(0, 0, 0.3).cylinder(0.12, 0.2, 16);
    put(group(_m, 1), jolt_shape_create_cylinder(0.42, 0.5, 2), bucket_x[1], 0.1, 1.05, c_white, { mass: 0.6 });

    // the pendulum and its tower
    pivot = [-3.1, 0.1, 4.75];
    _m = new ToyMesh();
    _m.use(Toy.Steel).ball(0.6, 34).use(Toy.Brass).place(0, 0, 0.62).cylinder(0.1, 0.14, 14);
    var _a = 72, _l = 2.45;
    ball = put(group(_m, 1), jolt_shape_create_sphere(0.6), pivot[0] + dsin(_a) * _l, pivot[1], pivot[2] - dcos(_a) * _l, c_white, { mass: 220, angular_damping: 0.4 });
    jolt_constraint_create_distance(ball, 0, pivot[0] + dsin(_a) * (_l - 0.65), pivot[1], pivot[2] - dcos(_a) * (_l - 0.65), pivot[0], pivot[1], pivot[2], 0, _l - 0.65);
    jolt_body_set(ball, JoltBodyParam.Type, JoltBody.Static); // held
    held = true;
    board.m = toy_along_y(pivot[0], 0.5, pivot[2]);
    board.use(Toy.Brass).cylinder(0.12, 1.4, 16);
    prop(board);
    var _blocks = group(toy_block(0.7), 40), _block = jolt_shape_create_box(0.69, 0.69, 0.69, 0.02), _paint = [TOY_RED, TOY_TEAL, TOY_YELLOW, TOY_NAVY, TOY_GREEN];
    jolt_shape_set(_block, JoltShapeParam.Density, 20);
    for (var _z = 0; _z < 6; _z++) for (var _x = 0; _x < 3; _x++) put(_blocks, _block, -4.4 - _x * 0.7 - (_z & 1) * 0.12, 0.1, 0.665 + _z * 0.69, _paint[(_x * 2 + _z) mod 5], { rx: irandom(3) * 90, asleep: true });
    solid_box(14.8, 1.2, 0.32, 0, 1.0, 0.16);
    solid_box(14.8, 2.0, 0.32, 0, 0, 0.16);
    _m = new ToyMesh();
    _m.use(Toy.Wood, TOY_DARK).box(14.8, 1.6, 0.32, 0.08);
    prop(_m, 0, -0.2, 0.16);

    _m = new ToyMesh();
    _m.use(Toy.Paint, c_white, true).ball(0.29, 24);
    marbles = group(_m, 90);
    marble = jolt_shape_create_sphere(0.29);
    paints = _paint;
    for (var _i = 0; _i < 34; _i++) put(marbles, marble, 2.5 + ((_i mod 6) - 2.5) * 0.6 + (_i div 6 & 1) * 0.12, random_range(-0.05, 0.4), 11.5 + (_i div 6) * 0.6, paints[_i mod 5], { mass: 1, friction: 0.05, bounce: 0.05 });
    // the first ones are already on their way
    for (var _i = 0; _i < 5; _i++) put(marbles, marble, 1.6 - _i * 1.3, 0.2, 8.0 - _i * 0.165, paints[_i mod 5], { mass: 1, friction: 0.05, bounce: 0.05, velocity_x: -1.4 });
    release = function() { if (held) { held = false; jolt_body_set(ball, JoltBodyParam.Type, JoltBody.Dynamic); jolt_body_set(ball, JoltBodyParam.Awake, 1); } };
    before_step = function(_dt) { if (held && jolt_body_get(buckets[0], JoltBodyParam.Z) < 2.7) release(); };
    after = function(_dt)
    {

        for (var _i = 0; _i < 2; _i++) { var _z = jolt_body_matrix(buckets[_i]); toy_rope(matrices, ropes[_i], [bucket_x[_i] + (_i == 0 ? -0.36 : 0.36) * 0, 0.1, _z[14] + 1.22], [bucket_x[_i], 0.1, rope_top], 0.04); }
        toy_rope(matrices, ropes[2], [bucket_x[0], 0.1, rope_top + 0.36], [bucket_x[1], 0.1, rope_top + 0.36], 0.04);
        var _b = jolt_body_matrix(ball);
        toy_rope(matrices, ropes[3], matrix_transform_vertex(_b, 0, 0, 0.6), pivot, 0.045);
        toy_rope(matrices, ropes[4], pivot, pivot, 0);
    };
    control = function(_dt)
    {
        if (keyboard_check_pressed(vk_space)) release();
        if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 60 && device_mouse_y_to_gui(0) < DEMO_H - 60) { var _h = pointed(); if (_h != undefined && marbles.used < 90) put(marbles, marble, _h.x, 0.2, _h.z + 0.5, paints[irandom(4)], { mass: 1, friction: 0.05 }); }
    };
    dress_paint(-9.6, 2.5, TOY_RED, 1.5);
    dress_pencils(9.4, 2.6);
    watch = [[0, 2.8, -11.5, 9.6, 2.4, 0, 8.6, 42], [2.5, 1.5, -14.5, 8.2, 0.8, 0, 7.0, 44], [6, -1.0, -15.5, 6.2, 0.4, 0, 5.2, 44], [10, -2.4, -13.5, 4.6, -1.2, 0, 3.7, 44]];
    ready();
}

// ---------------------------------------------------------------------------------------------------------------------
// Ten thousand painted balls at once
// ---------------------------------------------------------------------------------------------------------------------
function ToyFlood(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 24];
    help = "click: a blast there   R: again";
    many = small ? [12, 12, 14] : [22, 22, 21]; // 10164 balls
    var _n = many[0] * many[1] * many[2], _r = 0.21, _m = new ToyMesh(), _i = 0;
    _m.use(Toy.PaintedWood, c_white, true).ball(_r, global.jt_look == 2 ? 12 : (global.jt_look == 1 ? 8 : 6)); // less to draw while it is played
    var _balls = group(_m, _n), _ball = jolt_shape_create_sphere(_r), _colors = [TOY_RED, #e07020, TOY_YELLOW, TOY_GREEN, TOY_TEAL, TOY_NAVY, #7a3f78];
    jolt_shape_set(_ball, JoltShapeParam.Density, 600);
    for (var _z = 0; _z < many[2]; _z++) for (var _y = 0; _y < many[1]; _y++) for (var _x = 0; _x < many[0]; _x++)
    {
        put(_balls, _ball, (_x - (many[0] - 1) / 2) * _r * 2.02 + random_range(-0.004, 0.004), (_y - (many[1] - 1) / 2) * _r * 2.02 + random_range(-0.004, 0.004), _r + _z * _r * 2.01, _colors[_z * 7 div many[2]], { friction: 0.35, bounce: 0.1, angular_damping: 0.3 });
        _i++;
    }
    // a rim, and toys in the way
    _m = new ToyMesh();
    var _w = 17, _d = 13;
    for (var _s = -1; _s <= 1; _s += 2)
    {
        solid_box(_w * 2 + 0.8, 0.5, 1.6, 0, _s * _d, 0.8);
        solid_box(0.5, _d * 2, 1.6, _s * _w, 0, 0.8);
        _m.place(0, _s * _d, 0.5).use(Toy.Wood, TOY_OAK, false, 0).box(_w * 2 + 0.5, 0.5, 1.0, 0.1).place(_s * _w, 0, 0.5).use(Toy.Wood, TOY_OAK, false, 1).box(0.5, _d * 2, 1.0, 0.1);
    }
    prop(_m);
    var _blocks = group(toy_block(1.5), 40), _block = jolt_shape_create_box(1.49, 1.49, 1.49, 0.04), _k = 0;
    jolt_shape_set(_block, JoltShapeParam.Density, 120);
    var _tx = [9, 10.4, -9, -10.5, 8.5, -8.6], _ty = [-5, 3.5, -4.5, 4.4, 8.8, 9.0], _tn = [4, 5, 5, 4, 3, 3];
    for (var _t = 0; _t < 6; _t++) for (var _z = 0; _z < _tn[_t]; _z++) put(_blocks, _block, _tx[_t], _ty[_t], 0.745 + _z * 1.49, _colors[_k++ mod 7], { rz: random_range(-12, 12), asleep: true });
    control = function(_dt) { if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 60 && device_mouse_y_to_gui(0) < DEMO_H - 60) { var _h = pointed(); if (_h != undefined) jolt_world_explode(world, _h.x, _h.y, _h.z, 6, 14, 0.6, -1); } };
    at(5.4, function() { jolt_world_explode(world, 0, 0, 0.2, 7, 15, 0.8, -1); });
    dress_paint(-7, 17, TOY_TEAL, 2.4);
    dress_paint(0, 18.5, TOY_RED, 2.0);
    dress_pencils(7, 17);
    watch = [[0, 4, -21, 11.5, 0, 0, 3.6, 44], [4, -4, -20.5, 9.5, 0, 0, 2.6, 46], [6, -7, -19.5, 8.5, 0, 0, 2.6, 46], [10, -11, -18, 9.5, 0, 0, 1.8, 46]];
    ready();
}

// ---------------------------------------------------------------------------------------------------------------------
// Two worlds that do exactly the same, and go back to a saved state. The lamps show jolt_world_hash: 16 letters, 16 colours
// ---------------------------------------------------------------------------------------------------------------------
#macro TWIN_AWAY 5.6
function ToyTwins(_auto) : ToyScene(_auto) constructor
{
    pool = [0, 0, 15];
    help = "space: throw a ball in both worlds   B (hold) or a finger at the left: back in time   R: again";
    worlds = [world, jolt_world_create_def({ gravity_z: -9.81, max_bodies: 1024, max_contacts: 8000 })];
    var _top = jolt_shape_create_box(400, 400, 2, -1), _t2 = jolt_body_create(worlds[1], _top, JoltBody.Static, 0, 0, -1, 0, 0, 0);
    jolt_body_set(_t2, JoltBodyParam.Friction, 0.7);
    var _m = new ToyMesh();
    for (var _s = -1; _s <= 1; _s += 2) // a tray and a row of lamps for each world
    {
        var _x = _s * TWIN_AWAY, _c = _s > 0 ? #c0541c : #1f6f94;
        _m.place(_x, 0, 0.06).use(Toy.PaintedWood, _c).box(10.2, 9.6, 0.12, 0.04);
        _m.use(Toy.Wood, TOY_OAK).place(_x, -4.8, 0.2).box(10.6, 0.35, 0.4, 0.08).place(_x, 4.8, 0.2).box(10.6, 0.35, 0.4, 0.08);
        _m.use(Toy.Wood, TOY_OAK, false, 1).place(_x - 5.2, 0, 0.2).box(0.35, 9.4, 0.4, 0.08).place(_x + 5.2, 0, 0.2).box(0.35, 9.4, 0.4, 0.08);
        _m.use(Toy.Paint, #2a211c).place(_x, -5.75, 0.42).box(8.6, 0.8, 0.84, 0.1).use(Toy.Brass).place(_x, -6.16, 0.42).box(8.3, 0.03, 0.62, 0.012);
    }
    prop(_m);
    _m = new ToyMesh();
    _m.m = toy_along_y(0, 0, 0);
    _m.use(Toy.Steel).lathe([0.22, 0.05, 0.22, -0.05, 0.18, -0.07], 20).use(Toy.Glow, c_white, true).lathe([0, -0.13, 0.10, -0.115, 0.18, -0.05], 18);
    lamps = group(_m, 32);
    for (var _i = 0; _i < 32; _i++) toy_poke(matrices, take(lamps), matrix_build((_i < 16 ? 1 : -1) * TWIN_AWAY + 3.75 - (_i mod 16) * 0.5, -6.2, 0.42, 0, 0, 0, 1, 1, 1));

    // the same things in both: slots of the second world come after those of the first
    var _block = jolt_shape_create_box(0.89, 0.89, 0.89, 0.02), _plate = jolt_shape_create_box(2.7, 0.89, 0.3, 0.02), _roof = jolt_shape_create_cylinder(0.42, 0.89, 2), _iron = jolt_shape_create_sphere(0.75);
    jolt_shape_set(_block, JoltShapeParam.Density, 22);
    jolt_shape_set(_plate, JoltShapeParam.Density, 22);
    jolt_shape_set(_roof, JoltShapeParam.Density, 22);
    _m = new ToyMesh();
    _m.use(Toy.PaintedWood, c_white, true).box(2.7, 0.89, 0.3, 0.04);
    var _g = [group(toy_block(0.9), 160), group(_m, 40), undefined, undefined];
    _m = new ToyMesh();
    _m.use(Toy.PaintedWood, c_white, true, 2).cylinder(0.42, 0.89, 22, 0.05);
    _g[2] = group(_m, 80);
    _m = new ToyMesh();
    _m.use(Toy.Steel).ball(0.75, 34);
    _g[3] = group(_m, 16);
    irons = [[], []];
    all_slots = [[], []];
    hashes = ["", ""];
    add = function(_w, _group, _shape, _x, _y, _z, _color)
    {
        put(_group, _shape, _x, _y, _z, _color, { friction: 0.6 });
        array_push(all_slots[_w], _group.first + _group.used - 1);
    };
    for (var _w = 0; _w < 2; _w++)
    {
        world = worlds[_w];
        random_set_seed(11);
        var _c = _w == 0 ? [TOY_RED, TOY_YELLOW, #8f4a2c, #d0702a] : [TOY_TEAL, TOY_NAVY, #3f6fb0, #5fa0b8];
        for (var _y = 0; _y < 3; _y++) for (var _z = 0; _z < 4; _z++)
        {
            for (var _x = -1; _x <= 1; _x += 2) add(_w, _g[_z & 1 ? 2 : 0], _z & 1 ? _roof : _block, _x * 0.9, 0.4 + _y * 1.25, 0.12 + 0.445 + _z * 1.19, _c[(_y + _z + (_x > 0)) mod 4]);
            add(_w, _g[1], _plate, 0, 0.4 + _y * 1.25, 0.12 + 0.89 + 0.15 + _z * 1.19, _c[(_z + 2 * _y) mod 4]);
        }
        for (var _i = 0; _i < 14; _i++) add(_w, _g[_i & 1 ? 2 : 0], _i & 1 ? _roof : _block, (_i & 2 ? 3.2 : -3.2) + random_range(-0.05, 0.05), -1.2 + (_i div 4) * 1.4, 0.12 + 0.445 + (_i & 1) * 0.89, _c[_i mod 4]);
        for (var _i = 0; _i < 4; _i++)
        {
            var _b = jolt_body_create_def(world, { shape: _iron, x: -40, y: _i * 3, z: 0.75, slot: take(_g[3]), mass: 90, type: JoltBody.Static });
            array_push(irons[_w], _b);
            array_push(all_slots[_w], _g[3].first + _g[3].used - 1);
        }
        jolt_world_optimize(world);
    }
    world = worlds[0];
    thrown = 0;
    states = [];
    back = -1;     // the saved state that is shown, or -1: time runs
    rounds = 0;
    throw_ball = function(_i)
    {
        for (var _w = 0; _w < 2; _w++)
        {
            var _b = irons[_w][_i];
            jolt_body_set(_b, JoltBodyParam.Type, JoltBody.Dynamic);
            jolt_body_set_position(_b, 0.5 - _i * 0.55, -4.0, 1.7 + _i * 0.45);
            jolt_body_set_velocity(_b, 0.4 * _i - 0.5, 15, 2.0);
        }
    };
    before_step = function(_dt)
    {
        array_push(states, [jolt_world_save(worlds[0]), jolt_world_save(worlds[1]), thrown]);
        if (array_length(states) > 900) { jolt_state_destroy(states[0][0]); jolt_state_destroy(states[0][1]); array_delete(states, 0, 1); }
        if (auto || !hand) { var _s = array_length(states); if (_s == 15 || _s == 80 || _s == 135) throw_ball(thrown++); }
        jolt_world_step(worlds[1], _dt); // the first world makes the same step after this
    };
    hand = false;
    slow = function() { return back >= 0 ? 0 : 1; };
    after = function(_dt)
    {
        if (auto && back < 0 && rounds == 0 && array_length(states) >= 235) { back = array_length(states) - 1; rounds = 1; }
        if (back >= 0) // back to a state that was saved before
        {
            var _to = auto ? max(0, back - 2) : max(0, array_length(states) - 2);
            for (var _w = 0; _w < 2; _w++) jolt_world_restore(worlds[_w], states[_to][_w]);
            thrown = states[_to][2];
            for (var _i = array_length(states) - 1; _i > _to; _i--) { jolt_state_destroy(states[_i][0]); jolt_state_destroy(states[_i][1]); }
            array_resize(states, _to + 1);
            back = auto && _to == 0 ? -1 : _to;
            if (_to == 0) { jolt_state_destroy(states[0][0]); jolt_state_destroy(states[0][1]); array_resize(states, 0); }
        }
        for (var _w = 0; _w < 2; _w++)
        {
            jolt_world_write_matrices(worlds[_w], matrices, 0, 0, true);
            var _list = all_slots[_w], _away = _w == 0 ? TWIN_AWAY : -TWIN_AWAY, _hash = jolt_world_hash(worlds[_w]);
            for (var _i = 0; _i < array_length(_list); _i++) buffer_poke(matrices, _list[_i] * 64 + 48, buffer_f32, buffer_peek(matrices, _list[_i] * 64 + 48, buffer_f32) + _away);
            for (var _i = 0; _i < 16; _i++) paint(lamps.first + _w * 16 + _i, make_color_hsv((string_pos(string_char_at(_hash, _i + 1), "0123456789abcdef") - 1) * 16, 215, 255), 0);
            hashes[_w] = _hash;
        }
        for (var _i = 0; _i < 32; _i++) toy_poke(matrices, lamps.first + _i, matrix_build((_i < 16 ? 1 : -1) * TWIN_AWAY + 3.75 - (_i mod 16) * 0.5, -6.2, 0.42, 0, 0, 0, 1, 1, 1));
    };
    control = function(_dt)
    {
        var _finger = (os_type == os_android || os_type == os_ios) && mouse_check_button(mb_left) && device_mouse_y_to_gui(0) > 60 && device_mouse_y_to_gui(0) < DEMO_H - 60, _left = device_mouse_x_to_gui(0) < DEMO_W / 2;
        if (keyboard_check(ord("B")) || (_finger && _left)) { hand = true; if (array_length(states) > 0) back = array_length(states) - 1; }
        else back = -1;
        if ((keyboard_check_pressed(vk_space) || (_finger && !_left && mouse_check_button_pressed(mb_left))) && thrown < 4) { hand = true; throw_ball(thrown++); }
        help = $"{hashes[0]}   {hashes[1]}   " + (hashes[0] == hashes[1] ? "the same" : "NOT THE SAME") + "   space: throw   B (hold): back in time   R: again";
    };
    dress_paint(-1, 9.5, TOY_RED, 1.7);
    dress_pencils(4.4, 9.4);
    dress_spool(-6.4, 8.4, TOY_YELLOW, 1.3);
    watch = [[0, 2.4, -18.5, 9.0, 0, -0.9, 1.7, 45], [5, 0, -18.8, 8.2, 0, -0.9, 1.7, 45], [10, -2.4, -18.5, 7.6, 0, -0.9, 1.7, 45]];
    ready();
}

function smooth(_t) { return _t * _t * (3 - 2 * _t); }
