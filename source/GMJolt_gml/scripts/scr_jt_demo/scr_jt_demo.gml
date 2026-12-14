// The demo: a playground to walk, drive, shoot and go back in time in. DemoScene builds it and lets it run; everything that
// moves is read from one buffer of matrices (jolt_world_write_matrices) and drawn by a few JoltBatches.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // tools/windows/jt_apk.ps1 -Autotest turns it on: Android has no environment variables

// Where the matrices of the things are
#macro SLOT_BOXES 0        // 1024
#macro SLOT_BALLS 1024     // 96
#macro SLOT_PLANKS 1120    // 32
#macro SLOT_WHEELS 1152    // 8
#macro SLOT_THINGS 1160    // 24: one of each
#macro SLOT_PEOPLE 1184    // 16 parts x 8 people. The last one is the player
#macro SLOT_COUNT 1312

enum Thing { Car, Lift, Plate, Door, Ball, Rope, SeeSaw, Wheel, Ramp, Count }

function demo_text(_x, _y, _text, _color = c_white, _scale = 1)
{
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
}

/// Height of the land: flat in the middle, hills around it
function demo_height(_x, _y)
{
    var _far = max(0, point_distance(0, 0, _x, _y) - 45) / 50;
    return min(1, _far * _far) * (9 + 5 * dsin(_x * 4.1 + 30) + 5 * dcos(_y * 3.7) + 2 * dsin((_x + _y) * 9));
}

// ---------------------------------------------------------------------------------------------------------------------
// The player: a ragdoll that walks. While it walks, its picture is made here from a few angles (a real game would use an
// animation); when it falls, the same pose goes to the ragdoll and physics goes on from there
// ---------------------------------------------------------------------------------------------------------------------
function DemoPose(_ragdoll) constructor
{
    static parent = [-1, 0, 1, 2, 2, 4, 5, 2, 7, 8, 0, 10, 11, 0, 13, 14]; // JoltHuman
    // how the parts stand around the origin, and where their joints are
    rest = [];
    anchor = [];
    var _b = jolt_scratch(16 * 64);
    jolt_ragdoll_read_pose(_ragdoll, _b, 0);
    for (var _i = 0; _i < JoltHuman.Count; _i++) rest[_i] = jolt_matrix(_b, _i);
    for (var _i = 0; _i < JoltHuman.Count; _i++) anchor[_i] = _i == 0 ? { x: 0, y: 0, z: rest[0][14] } : jolt_constraint_get_position(jolt_ragdoll_get_constraint(_ragdoll, _i), 0);
    now = jolt_buffer_create(16 * 64);
    last = jolt_buffer_create(16 * 64);
    phase = 0;
    stride = 0;
    crouch = 0;

    /// Turns all joints: angles around y (forwards and back), then puts the person at x, y, z. air: 0 to 1
    static make = function(_x, _y, _z, _angle, _speed, _air, _seconds)
    {
        static _turn = array_create(16, 0), _all = array_create(16);
        stride = lerp(stride, min(1, _speed / 5), 1 - power(0.0001, _seconds));
        phase += _speed * _seconds * 105;
        var _s = dsin(phase) * stride, _c = dcos(phase) * stride;
        _turn[JoltHuman.UpperLegL] = lerp(-_s * 34, -45, _air);
        _turn[JoltHuman.UpperLegR] = lerp(_s * 34, 8, _air);
        _turn[JoltHuman.LowerLegL] = lerp(max(0, -_c) * 60 + stride * 8, 70, _air);
        _turn[JoltHuman.LowerLegR] = lerp(max(0, _c) * 60 + stride * 8, 40, _air);
        _turn[JoltHuman.UpperArmL] = lerp(_s * 32, -50, _air);
        _turn[JoltHuman.UpperArmR] = lerp(-_s * 32, 30, _air);
        _turn[JoltHuman.LowerArmL] = -12 - stride * 45;
        _turn[JoltHuman.LowerArmR] = -12 - stride * 45;
        _turn[JoltHuman.Chest] = stride * 5;
        _turn[JoltHuman.Head] = -stride * 4;
        buffer_copy(now, 0, 1024, last, 0);
        _all[0] = matrix_build(_x, _y, _z + abs(_s) * -0.05 + stride * 0.02, 0, 0, -_angle, 1, 1, 1); // matrix_build turns against dcos and dsin
        for (var _i = 0; _i < 16; _i++)
        {
            if (_i > 0)
            {
                var _a = anchor[_i];
                _all[_i] = matrix_multiply(matrix_multiply(matrix_build(-_a.x, -_a.y, -_a.z, 0, 0, 0, 1, 1, 1), matrix_build(_a.x, _a.y, _a.z, 0, -_turn[_i], 0, 1, 1, 1)), _all[parent[_i]]);
            }
            var _m = matrix_multiply(rest[_i], _all[_i]);
            for (var _k = 0; _k < 16; _k++) buffer_poke(now, _i * 64 + _k * 4, buffer_f32, _m[_k]);
        }
    };

    static destroy = function()
    {
        buffer_delete(now);
        buffer_delete(last);
    };
}

// ---------------------------------------------------------------------------------------------------------------------
function DemoScene(_auto) constructor
{
    auto = _auto;
    random_set_seed(7);
    world = jolt_world_create(0, 0, -9.81);
    matrices = jolt_buffer_create(SLOT_COUNT * 64);
    things = array_create(Thing.Count, 0);      // bodies
    pictures = array_create(Thing.Count, undefined);
    time = 0;
    vbuffs = [];

    // the land
    var _n = 121, _b = jolt_scratch(_n * _n * 4);
    buffer_seek(_b, buffer_seek_start, 0);
    for (var _y = 0; _y < _n; _y++) for (var _x = 0; _x < _n; _x++) buffer_write(_b, buffer_f32, demo_height(_x * 1.5 - 90, _y * 1.5 - 90));
    var _land = jolt_shape_create_heightfield(_b, 0, JoltHeights.F32, _n, _n, 1.5, 1, -1000);
    ground = jolt_body_create(world, _land, JoltBody.Static, -90, -90, 0, 0, 0, 0);
    jolt_body_set(ground, JoltBodyParam.Friction, 0.8);
    land = jolt_shape_to_vbuff(_land);

    // boxes, balls, planks and wheels: one shape each, drawn in batches
    shape_box = jolt_shape_create_box(0.8, 0.8, 0.8, -1);
    shape_ball = jolt_shape_create_sphere(0.35);
    jolt_shape_set(shape_ball, JoltShapeParam.Density, 600);
    jolt_shape_set(shape_box, JoltShapeParam.Density, 200);
    shape_plank = jolt_shape_create_box(0.55, 2, 0.12, -1);
    shape_wheel = jolt_shape_create_cylinder(0.38, 0.28, 1);
    batch_box = new JoltBatch(shape_box);
    batch_ball = new JoltBatch(shape_ball);
    batch_plank = new JoltBatch(shape_plank);
    batch_wheel = new JoltBatch(shape_wheel);
    colors = jolt_buffer_create(SLOT_COUNT * 16);
    var _palette = [ #e07a5f, #f2cc8f, #81b29a, #3d7ea6, #f4f1de, #c86b85];
    for (var _i = 0; _i < SLOT_COUNT; _i++)
    {
        var _c = _i >= SLOT_PEOPLE ? #ffffff : _palette[(_i * 7 + _i div 5) mod 6];
        if (_i >= SLOT_PLANKS && _i < SLOT_WHEELS) _c = #b08454;
        if (_i >= SLOT_WHEELS && _i < SLOT_THINGS) _c = #3a4048;
        buffer_poke(colors, _i * 16, buffer_f32, color_get_red(_c) / 255);
        buffer_poke(colors, _i * 16 + 4, buffer_f32, color_get_green(_c) / 255);
        buffer_poke(colors, _i * 16 + 8, buffer_f32, color_get_blue(_c) / 255);
        buffer_poke(colors, _i * 16 + 12, buffer_f32, _i < SLOT_BALLS ? 0.1 : (_i < SLOT_PLANKS ? 0.35 : (_i >= SLOT_WHEELS && _i < SLOT_THINGS ? 0.45 : 0)));
    }
    boxes = 0;

    // a wall of bricks that sleeps until something hits it, and a pyramid
    for (var _z = 0; _z < 12; _z++) for (var _y = 0; _y < 14 - (_z & 1); _y++) add_box(22, -5.6 + _y * 0.81 + (_z & 1) * 0.4, 0.4 + _z * 0.8);
    for (var _z = 0; _z < 9; _z++) for (var _y = 0; _y < 9 - _z; _y++) for (var _x = 0; _x < 9 - _z; _x++) add_box(10 + (_x + _z / 2) * 0.82, 22 + (_y + _z / 2) * 0.82, 0.4 + _z * 0.8);

    // balls to throw: made now and switched off, so that going back in time needs nothing else
    balls = [];
    next_ball = 0;
    for (var _i = 0; _i < 96; _i++)
    {
        var _ball = jolt_body_create_def(world, { shape: shape_ball, z: -50, slot: SLOT_BALLS + _i, bounce: 0.5, bullet: true });
        jolt_body_set(_ball, JoltBodyParam.Enabled, 0);
        array_push(balls, _ball);
    }

    // a hanging bridge
    var _last = make_static(0.6, 2.6, 4, -20, 12, 2), _plank = 0;
    for (var _i = 0; _i < 20; _i++)
    {
        _plank = jolt_body_create_def(world, { shape: shape_plank, x: -19.4 + _i * 0.6, y: 12, z: 3.94, slot: SLOT_PLANKS + _i, angular_damping: 0.6 });
        for (var _s = -1; _s <= 1; _s += 2) jolt_constraint_create_point(_last, _plank, -19.7 + _i * 0.6, 12 + _s * 0.9, 3.94);
        _last = _plank;
    }
    var _end = make_static(0.6, 2.6, 4, -7.4, 12, 2);
    for (var _s = -1; _s <= 1; _s += 2) jolt_constraint_create_point(_last, _end, -7.7, 12 + _s * 0.9, 3.94);
    for (var _k = 0; _k < 2; _k++) for (var _i = 0; _i < 13; _i++) make_static(0.5, 2.6, 4 - _i * 0.3, _k == 0 ? -20.55 - _i * 0.5 : -6.85 + _i * 0.5, 12, 2 - _i * 0.15); // stairs

    // a lift, a turntable, a door, a wrecking ball, a seesaw, a driven wheel and a ramp
    var _s = jolt_shape_create_box(3, 3, 0.3, -1);
    things[Thing.Lift] = jolt_body_create_def(world, { shape: _s, type: JoltBody.Kinematic, x: -14, y: -8, z: 0.15, slot: SLOT_THINGS + Thing.Lift });
    picture(Thing.Lift, _s);
    make_static(3, 6, 5, -17.1, -8, 2.5);
    _s = jolt_shape_create_cylinder(3, 0.3, 2);
    things[Thing.Plate] = jolt_body_create_def(world, { shape: _s, type: JoltBody.Kinematic, x: -6, y: -10, z: 0.15, turn_z: 60, slot: SLOT_THINGS + Thing.Plate });
    picture(Thing.Plate, _s);
    make_static(0.3, 0.3, 3, -10, 2.2, 1.5);
    make_static(0.3, 0.3, 3, -10, 4.8, 1.5);
    make_static(0.3, 2.9, 0.3, -10, 3.5, 3.15);
    _s = jolt_shape_create_box(0.12, 2.2, 2.8, -1);
    jolt_shape_set(_s, JoltShapeParam.Density, 100);
    things[Thing.Door] = jolt_body_create_def(world, { shape: _s, x: -10, y: 3.5, z: 1.5, slot: SLOT_THINGS + Thing.Door });
    picture(Thing.Door, _s);
    var _hinge = jolt_constraint_create_hinge(things[Thing.Door], 0, -10, 2.4, 1.5, 0, 0, 1, -110, 110);
    jolt_constraint_set(_hinge, JoltConstraintParam.Motor, JoltMotor.Position); // closes by itself
    jolt_constraint_set(_hinge, JoltConstraintParam.MotorFrequency, 0.5);
    jolt_constraint_set(_hinge, JoltConstraintParam.MotorForce, 120);
    _s = jolt_shape_create_sphere(1);
    jolt_shape_set(_s, JoltShapeParam.Density, 1500);
    things[Thing.Ball] = jolt_body_create_def(world, { shape: _s, x: 12, y: -14, z: 9, slot: SLOT_THINGS + Thing.Ball });
    picture(Thing.Ball, _s);
    jolt_constraint_create_distance(things[Thing.Ball], 0, 12, -14, 10, 20, -14, 10, 0, -1);
    make_static(0.5, 0.5, 10, 20, -17, 5);
    make_static(0.4, 3.5, 0.4, 20, -15.3, 10.2);
    _s = jolt_shape_create_box(6, 1.6, 0.2, -1);
    things[Thing.SeeSaw] = jolt_body_create_def(world, { shape: _s, x: 4, y: -20, z: 1, slot: SLOT_THINGS + Thing.SeeSaw });
    picture(Thing.SeeSaw, _s);
    jolt_constraint_create_hinge(things[Thing.SeeSaw], 0, 4, -20, 1, 0, 1, 0, -18, 18);
    _s = jolt_shape_create_box(5, 0.3, 0.6, -1); // a cross that turns
    var _cross = jolt_shape_create_compound();
    jolt_shape_compound_add(_cross, _s, 0, 0, 0, 0, 0, 0, 0);
    jolt_shape_compound_add(_cross, _s, 0, 0, 0, 0, 90, 0, 0);
    things[Thing.Wheel] = jolt_body_create_def(world, { shape: _cross, x: 30, y: 12, z: 3, slot: SLOT_THINGS + Thing.Wheel });
    picture(Thing.Wheel, _cross);
    _hinge = jolt_constraint_create_hinge(things[Thing.Wheel], 0, 30, 12, 3, 0, 1, 0, -180, 180);
    jolt_constraint_set(_hinge, JoltConstraintParam.Motor, JoltMotor.Speed);
    jolt_constraint_set(_hinge, JoltConstraintParam.MotorSpeed, 70);
    _s = jolt_shape_create_hull_array([0, -2, 0, 0, 2, 0, 8, -2, 0, 8, 2, 0, 8, -2, 2, 8, 2, 2]);
    things[Thing.Ramp] = jolt_body_create_def(world, { shape: _s, type: JoltBody.Static, x: 0, y: -32, slot: SLOT_THINGS + Thing.Ramp });
    picture(Thing.Ramp, _s);

    // the car: the body looks along its +x, its weight is low
    var _car = jolt_shape_create_compound(), _hull = jolt_shape_create_hull_array([-0.9, -0.75, 0.7, 0.5, -0.75, 0.7, -0.9, 0.75, 0.7, 0.5, 0.75, 0.7, -1.5, -0.85, 0.2, 1.2, -0.85, 0.2, -1.5, 0.85, 0.2, 1.2, 0.85, 0.2]);
    jolt_shape_compound_add(_car, jolt_shape_create_box(4.2, 1.9, 0.5, 0.1), 0, 0, 0, 0, 0, 0, 0);
    jolt_shape_compound_add(_car, _hull, 0, 0, 0, 0, 0, 0, 1);
    things[Thing.Car] = jolt_body_create_def(world, { shape: jolt_shape_create_centered(_car, 0, 0, -0.45), x: -14, y: -32, z: 1.2, mass: 1300, slot: SLOT_THINGS + Thing.Car });
    picture(Thing.Car, _car);
    car = jolt_vehicle_create(things[Thing.Car], JoltVehicle.Wheels);
    for (var _i = 0; _i < 4; _i++) jolt_vehicle_wheel_set(car, jolt_vehicle_add_wheel(car, _i < 2 ? 1.35 : -1.35, _i & 1 ? 0.85 : -0.85, 0, 0.38, 0.28), JoltWheelParam.Slot, SLOT_WHEELS + _i);
    jolt_vehicle_set(car, JoltVehicleParam.Torque, 700);
    driving = false;

    // soft things: a flag on a pole, a block of jelly, a balloon
    make_static(0.15, 0.15, 6, 2, 12, 3);
    var _cloth = jolt_soft_def_create_cloth(22, 14, 0.14);
    for (var _i = 0; _i < 14; _i++) jolt_soft_def_pin(_cloth, _i * 22, 0);
    flag = jolt_soft_create(world, _cloth, 0.6, 3.6, 12, 5, 90, 0, 0);
    var _jelly = jolt_soft_def_create_cube(1.6, 6);
    jelly = jolt_soft_create(world, _jelly, 60, 5, 5, 1.5, 0, 0, 20);
    var _balloon = jolt_soft_def_create_ball(0.8, 3);
    balloon = jolt_soft_create(world, _balloon, 2, 8, 6, 2, 0, 0, 0);
    jolt_body_set(balloon, JoltBodyParam.Pressure, 900);
    soft = [flag, jelly, balloon];
    soft_color = [ #d1495b, #7fb069, #edae49];
    soft_vbuff = [undefined, undefined, undefined];

    // people: the parts of all of them that look the same lie in a row
    human = jolt_ragdoll_def_create_human(1.8, 75);
    for (var _i = 0; _i < JoltHuman.Count; _i++) jolt_ragdoll_def_set(human, _i, JoltRagdollParam.Slot, _i * 8);
    var _model = jolt_ragdoll_create(world, human, 0, 0, 0, 0, 0, 0, 1, -1, -1);
    pose = new DemoPose(_model);
    jolt_ragdoll_destroy(_model);
    people = [];
    batch_part = [];
    next_person = 0;
    for (var _i = 0; _i < 8; _i++)
    {
        var _r = jolt_ragdoll_create(world, human, _i * 2, 40, 1, 0, 0, 0, 1, -1, SLOT_PEOPLE + _i);
        jolt_ragdoll_set(_r, JoltBodyParam.Enabled, 0);
        array_push(people, _r);
    }
    for (var _i = 0; _i < JoltHuman.Count; _i++)
    {
        array_push(batch_part, new JoltBatch(jolt_ragdoll_def_get_shape(human, _i)));
        var _skin = _i == JoltHuman.Head || _i == JoltHuman.HandL || _i == JoltHuman.HandR || _i == JoltHuman.LowerArmL || _i == JoltHuman.LowerArmR;
        for (var _k = 0; _k < 8; _k++)
        {
            var _shirt = _i <= JoltHuman.UpperArmR && _i != JoltHuman.Hips, _c = _skin ? #e8b796 : (_shirt ? (_k == 7 ? #e4572e : _palette[(_k + 2) mod 6]) : (_i == JoltHuman.FootL || _i == JoltHuman.FootR ? #2b2d33 : #33475b));
            var _o = (SLOT_PEOPLE + _i * 8 + _k) * 16;
            buffer_poke(colors, _o, buffer_f32, color_get_red(_c) / 255);
            buffer_poke(colors, _o + 4, buffer_f32, color_get_green(_c) / 255);
            buffer_poke(colors, _o + 8, buffer_f32, color_get_blue(_c) / 255);
        }
    }

    // who walks
    character = jolt_character_create(world, { x: 0, y: 0, z: 0, jumps: 1, step_height: 0.4, strength: 600, jump_speed: 6 });
    angle = 0;
    fallen = 0; // seconds it has been lying
    move_x = 0;
    move_y = 0;
    drive = [0, 0, 0, 0];
    jolt_world_optimize(world);

    // the camera, and going back in time
    turn = 25;
    tilt = -16;
    fov = 60;
    camera = camera_create();
    eye = [0, 0, 5];
    look = [1, 0, 0];
    fixed = undefined; // autotest: eye and target
    states = [];
    state_steps = 0;
    rewinding = false;
    debug = false;
    paused = false;
    shadow = new JoltShadow(2048);
    sun = [0.55, 0.35, -0.8];
    ms_world = 0;
    ms_read = 0;
    stick = -1;
    stick_x = 0;
    stick_y = 0;
    turner = -1;
    turner_x = 0;
    turner_y = 0;
    touch = os_type == os_android || os_type == os_ios;
    locked = false;
    message = "";
    message_time = 0;
    hits = 0;
    jolt_world_write_matrices(world, matrices, 0, 0, true);

    static add_box = function(_x, _y, _z)
    {
        jolt_body_create_def(world, { shape: shape_box, x: _x, y: _y, z: _z, slot: SLOT_BOXES + boxes, asleep: true });
        boxes++;
    };
    static make_static = function(_w, _d, _h, _x, _y, _z) // a box that stands still, with a picture of its own
    {
        var _shape = jolt_shape_create_box(_w, _d, _h, -1), _body = jolt_body_create(world, _shape, JoltBody.Static, _x, _y, _z, 0, 0, 0);
        array_push(vbuffs, [jolt_shape_to_vbuff(_shape), matrix_build(_x, _y, _z, 0, 0, 0, 1, 1, 1)]);
        jolt_shape_destroy(_shape);
        return _body;
    };
    static picture = function(_thing, _shape) { pictures[_thing] = jolt_shape_to_vbuff(_shape); };
    static say = function(_text)
    {
        message = _text;
        message_time = 2.5;
    };

    static throw_ball = function(_speed = 32)
    {
        var _ball = balls[next_ball];
        next_ball = (next_ball + 1) mod 96;
        jolt_body_set(_ball, JoltBodyParam.Enabled, 1);
        jolt_body_set_position(_ball, eye[0] + look[0] * 2, eye[1] + look[1] * 2, eye[2] + look[2] * 2 - 0.2);
        jolt_body_set_velocity(_ball, look[0] * _speed, look[1] * _speed, look[2] * _speed + 2);
        jolt_body_set_turn(_ball, 0, -300, 0);
    };
    static drop_person = function(_x, _y, _z)
    {
        var _r = people[next_person], _b = jolt_scratch(1024);
        next_person = (next_person + 1) mod 7;
        for (var _i = 0; _i < 16; _i++)
        {
            var _m = matrix_multiply(pose.rest[_i], matrix_build(_x, _y, _z, next_person * 40, 60, next_person * 77, 1, 1, 1));
            for (var _k = 0; _k < 16; _k++) buffer_poke(_b, _i * 64 + _k * 4, buffer_f32, _m[_k]);
        }
        jolt_ragdoll_set(_r, JoltBodyParam.Enabled, 1);
        jolt_ragdoll_set_pose(_r, _b, 0, 0);
    };
    /// The player becomes a ragdoll, with the speed its parts have right now
    static fall = function()
    {
        if (fallen > 0 || driving) return;
        var _r = people[7];
        jolt_ragdoll_set(_r, JoltBodyParam.Enabled, 1);
        jolt_ragdoll_set_pose(_r, pose.last, 0, 0);
        jolt_ragdoll_set_pose(_r, pose.now, 0, pose_seconds);
        jolt_character_set(character, JoltCharacterParam.Enabled, 0);
        fallen = 0.001;
    };
    static stand_up = function()
    {
        var _t = jolt_body_get_transform(jolt_ragdoll_get_body(people[7], JoltHuman.Hips));
        jolt_ragdoll_set(people[7], JoltBodyParam.Enabled, 0);
        jolt_character_set(character, JoltCharacterParam.Enabled, 1);
        jolt_character_teleport(character, _t.x, _t.y, max(_t.z - 0.1, demo_height(_t.x, _t.y)));
        fallen = 0;
    };
    static enter_car = function()
    {
        var _t = jolt_body_get_transform(things[Thing.Car]);
        if (!driving)
        {
            if (fallen > 0 || point_distance(_t.x, _t.y, jolt_character_get(character, JoltCharacterParam.X), jolt_character_get(character, JoltCharacterParam.Y)) > 5) { say("too far from the car"); return; }
            jolt_character_set(character, JoltCharacterParam.Enabled, 0);
        }
        else
        {
            var _p = jolt_body_to_world(things[Thing.Car], 0, -2, 0);
            jolt_character_set(character, JoltCharacterParam.Enabled, 1);
            jolt_character_teleport(character, _p.x, _p.y, max(_p.z, demo_height(_p.x, _p.y)));
            drive = [0, 0, 1, 0];
        }
        driving = !driving;
    };
    pose_seconds = 1 / 60;

    /// What a game does in every fixed step
    static before_step = function(_dt)
    {
        time += _dt;
        jolt_vehicle_drive(car, drive[0], drive[1], drive[2], drive[3]);
        jolt_character_move(character, move_x, move_y, 0);
        jolt_body_move_to(things[Thing.Lift], -14, -8, 2.6 - 2.45 * dcos(time * 40), 0, 0, 0, _dt);
        jolt_soft_wind(flag, 7 + 2 * dsin(time * 70), 3 * dsin(time * 130), 0, _dt);
        // a state every 4 steps, 20 seconds long
        state_steps++;
        if (state_steps mod 4 == 0)
        {
            array_push(states, [jolt_world_save(world), time, fallen, driving, next_ball, next_person]);
            if (array_length(states) > 300) { jolt_state_destroy(states[0][0]); array_delete(states, 0, 1); }
        }
    };
    static rewind = function()
    {
        if (array_length(states) < 2) return;
        var _s = array_pop(states);
        jolt_state_destroy(_s[0]);
        _s = array_last(states);
        jolt_world_restore(world, _s[0]);
        time = _s[1];
        fallen = _s[2];
        driving = _s[3];
        next_ball = _s[4];
        next_person = _s[5];
    };

    static controls = function(_dt)
    {
        var _gx = device_mouse_x_to_gui(0), _gy = device_mouse_y_to_gui(0), _ahead = 0, _right = 0, _jump = false, _jump_off = false, _throw = false;
        if (touch)
        {
            for (var _d = 0; _d < 5; _d++)
            {
                var _x = device_mouse_x_to_gui(_d), _y = device_mouse_y_to_gui(_d);
                if (device_mouse_check_button_pressed(_d, mb_left) && _y > 44)
                {
                    var _button = -1;
                    for (var _i = 0; _i < 5; _i++) if (point_distance(_x, _y, DEMO_W - 70, DEMO_H - 70 - _i * 110) < 52) _button = _i;
                    if (_button == 0) _jump = true;
                    else if (_button == 1) _throw = true;
                    else if (_button == 2) enter_car();
                    else if (_button == 3) { if (fallen > 0) stand_up(); else fall(); }
                    else if (_button == 4) rewinding = true;
                    else if (_x < DEMO_W / 2) { stick = _d; stick_x = _x; stick_y = _y; }
                    else { turner = _d; turner_x = _x; turner_y = _y; }
                }
                if (!device_mouse_check_button(_d, mb_left)) { if (stick == _d) stick = -1; if (turner == _d) turner = -1; if (_d == 0) rewinding = false; }
                if (stick == _d) { _right = clamp((_x - stick_x) / 60, -1, 1); _ahead = clamp((stick_y - _y) / 60, -1, 1); }
                if (turner == _d) { turn += (_x - turner_x) * 0.3; tilt = clamp(tilt - (_y - turner_y) * 0.2, -80, 40); turner_x = _x; turner_y = _y; }
            }
        }
        else
        {
            if (locked)
            {
                turn += window_mouse_get_delta_x() * 0.12;
                tilt = clamp(tilt - window_mouse_get_delta_y() * 0.1, -80, 40);
                if (mouse_check_button_pressed(mb_left)) _throw = true;
                if (mouse_check_button_pressed(mb_right)) { var _h = jolt_raycast(world, eye[0] + look[0] * 3, eye[1] + look[1] * 3, eye[2] + look[2] * 3, look[0] * 200, look[1] * 200, look[2] * 200, -1, character, 0); if (_h != undefined) jolt_world_explode(world, _h.x, _h.y, _h.z, 6, 14, 0.4, -1); }
                if (keyboard_check_pressed(vk_escape)) release();
            }
            else if (mouse_check_button_pressed(mb_left) && _gy > 44)
            {
                locked = true;
                window_mouse_set_locked(true);
                window_set_cursor(cr_none);
            }
            _ahead = (keyboard_check(ord("W")) || keyboard_check(vk_up)) - (keyboard_check(ord("S")) || keyboard_check(vk_down));
            _right = (keyboard_check(ord("D")) || keyboard_check(vk_right)) - (keyboard_check(ord("A")) || keyboard_check(vk_left));
            _jump = keyboard_check_pressed(vk_space);
            _jump_off = keyboard_check_released(vk_space);
            rewinding = keyboard_check(ord("Z"));
            if (keyboard_check_pressed(ord("E"))) enter_car();
            if (keyboard_check_pressed(ord("R"))) { if (fallen > 0) stand_up(); else fall(); }
            if (keyboard_check_pressed(ord("F"))) drop_person(eye[0] + look[0] * 10, eye[1] + look[1] * 10, 6);
            if (keyboard_check_pressed(ord("T"))) debug = !debug;
        }
        if (_throw) throw_ball();
        if (driving) drive = [_ahead, _right, 0, touch ? _jump : keyboard_check(vk_space)];
        else
        {
            var _length = max(1, point_distance(0, 0, _ahead, _right)), _speed = (keyboard_check(vk_shift) ? 9 : 5) / _length;
            move_x = (dcos(turn) * _ahead - dsin(turn) * _right) * _speed;
            move_y = (dsin(turn) * _ahead + dcos(turn) * _right) * _speed;
            if (_jump) { if (fallen > 0.5) stand_up(); else jolt_character_jump(character); }
            if (_jump_off) jolt_character_cut_jump(character, 0.5);
        }
    };

    static step = function()
    {
        var _dt = auto ? 1 / 60 : min(0.1, delta_time / 1000000);
        message_time -= _dt;
        if (!auto) controls(_dt);
        var _t = get_timer();
        if (rewinding) rewind();
        else if (!paused)
        {
            jolt_world_update_with(world, _dt, before_step);
            if (fallen > 0) fallen += _dt;
        }
        ms_world = lerp(ms_world, (get_timer() - _t) / 1000, 0.1);

        // the player's picture
        _t = get_timer();
        jolt_world_write_matrices(world, matrices, 0, 0, false);
        ms_read = lerp(ms_read, (get_timer() - _t) / 1000, 0.1);
        if (!driving && fallen == 0)
        {
            var _p = jolt_character_get_position(character), _vx = jolt_character_get(character, JoltCharacterParam.VelocityX), _vy = jolt_character_get(character, JoltCharacterParam.VelocityY);
            if (point_distance(0, 0, move_x, move_y) > 0.5) angle -= clamp(angle_difference(angle, darctan2(move_y, move_x)), -900 * _dt, 900 * _dt);
            pose_seconds = max(0.001, _dt);
            pose.make(_p.x, _p.y, _p.z, angle, jolt_character_get(character, JoltCharacterParam.Speed), clamp(jolt_character_get(character, JoltCharacterParam.AirTime) * 5 - 0.4, 0, 1), _dt);
            for (var _i = 0; _i < 16; _i++) jolt_buffer_copy(pose.now, _i * 64, 64, matrices, (SLOT_PEOPLE + _i * 8 + 7) * 64);
        }
        else if (driving) for (var _i = 0; _i < 16; _i++) buffer_fill(matrices, (SLOT_PEOPLE + _i * 8 + 7) * 64, buffer_u32, 0, 64);
        for (var _i = 0; _i < 3; _i++) soft_vbuff[_i] = jolt_soft_to_vbuff(soft[_i], soft_vbuff[_i]);
        place_camera(_dt);
    };

    static place_camera = function(_dt)
    {
        if (fixed != undefined)
        {
            eye = [fixed[0], fixed[1], fixed[2]];
            var _length = point_distance_3d(fixed[0], fixed[1], fixed[2], fixed[3], fixed[4], fixed[5]);
            look = [(fixed[3] - fixed[0]) / _length, (fixed[4] - fixed[1]) / _length, (fixed[5] - fixed[2]) / _length];
            return;
        }
        var _p, _far = driving ? 8 : 5, _up = driving ? 1.6 : 1.5, _skip = driving ? things[Thing.Car] : character;
        if (driving)
        {
            _p = jolt_body_get_transform(things[Thing.Car]);
            if (jolt_vehicle_get(car, JoltVehicleParam.Speed) > 3) turn -= angle_difference(turn, -_p.rz) * (1 - power(0.15, _dt)); // the camera comes round behind it
        }
        else if (fallen > 0) { _p = jolt_body_get_transform(jolt_ragdoll_get_body(people[7], JoltHuman.Chest)); _up = 0.6; _skip = people[7]; }
        else _p = jolt_character_get_position(character);
        look = [dcos(turn) * dcos(tilt), dsin(turn) * dcos(tilt), dsin(tilt)];
        // never behind a wall
        var _hit = jolt_raycast(world, _p.x, _p.y, _p.z + _up, -look[0] * _far, -look[1] * _far, -look[2] * _far, -1, _skip, JoltSolid.NoMoving);
        if (_hit != undefined) _far = max(0.5, _hit.distance - 0.3);
        eye = [_p.x - look[0] * _far, _p.y - look[1] * _far, _p.z + _up - look[2] * _far];
    };

    static release = function()
    {
        locked = false;
        window_mouse_set_locked(false);
        window_set_cursor(cr_default);
    };

    /// Everything, for the shadow map and for the picture
    static draw_all = function()
    {
        batch_box.draw(matrices, SLOT_BOXES, boxes, colors_at(SLOT_BOXES));
        batch_ball.draw(matrices, SLOT_BALLS, 96, colors_at(SLOT_BALLS));
        batch_plank.draw(matrices, SLOT_PLANKS, 20, colors_at(SLOT_PLANKS));
        batch_wheel.draw(matrices, SLOT_WHEELS, 4, colors_at(SLOT_WHEELS));
        for (var _i = 0; _i < JoltHuman.Count; _i++) batch_part[_i].draw(matrices, SLOT_PEOPLE + _i * 8, 8, colors_at(SLOT_PEOPLE + _i * 8));
        static _color = [ #d1495b, #5c8d89, #5c8d89, #9c6644, #30343b, #ffffff, #b08454, #c86b85, #8d99ae];
        for (var _i = 0; _i < Thing.Count; _i++) if (pictures[_i] != undefined)
        {
            jolt_shader_color(_color[_i], _i == Thing.Plate || _i == Thing.Ball ? 0.2 : 0);
            jolt_shader_draw(pictures[_i], jolt_matrix(matrices, SLOT_THINGS + _i));
        }
        jolt_shader_color(#a7adba);
        for (var _i = 0; _i < array_length(vbuffs); _i++) jolt_shader_draw(vbuffs[_i][0], vbuffs[_i][1]);
        for (var _i = 0; _i < 3; _i++)
        {
            jolt_shader_color(soft_color[_i]);
            jolt_shader_draw(soft_vbuff[_i], matrix_build_identity());
        }
    };
    /// JoltBatch takes the colours from the start of a buffer: one buffer for each batch
    static colors_at = function(_slot)
    {
        static _made = {};
        var _key = $"s{_slot}", _b = _made[$ _key];
        if (_b != undefined && buffer_exists(_b)) return _b;
        var _n = min(1024, SLOT_COUNT - _slot) * 16;
        _b = jolt_buffer_create(_n);
        jolt_buffer_copy(colors, _slot * 16, _n, _b, 0);
        _made[$ _key] = _b;
        return _b;
    };

    static draw_world = function()
    {
        var _sky = #a9cfe8;
        // the shadow map: around a place ahead of the camera
        var _r = fixed != undefined ? 34 : 28;
        shadow.start(eye[0] + look[0] * _r * 0.7, eye[1] + look[1] * _r * 0.7, 2, _r, sun[0], sun[1], sun[2]);
        draw_all();
        shadow.finish();

        draw_clear(_sky);
        // GameMaker's surfaces are upside down: negative angles turn the picture round again. z is up, +y is right of +x
        camera_set_view_mat(camera, matrix_build_lookat(eye[0], eye[1], eye[2], eye[0] + look[0], eye[1] + look[1], eye[2] + look[2], 0, 0, 1));
        camera_set_proj_mat(camera, matrix_build_projection_perspective_fov(-fov, -DEMO_W / DEMO_H, 0.1, 400));
        camera_apply(camera);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(cull_noculling);
        if (debug) jolt_world_draw(world, JoltDebug.Standard, eye[0], eye[1], eye[2], 90);
        else
        {
            jolt_shader_begin(sun[0], sun[1], sun[2], 0.5, _sky, 260, shadow);
            jolt_shader_color(#86a873, -0.22);
            jolt_shader_draw(land, matrix_build(-90, -90, 0, 0, 0, 0, 1, 1, 1));
            draw_all();
            jolt_shader_end();
            draw_ropes();
        }
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        matrix_set(matrix_world, matrix_build_identity());
    };
    static draw_ropes = function()
    {
        static _format = undefined;
        if (_format == undefined)
        {
            vertex_format_begin();
            vertex_format_add_position_3d();
            vertex_format_add_colour();
            _format = vertex_format_end();
        }
        var _p = jolt_body_to_world(things[Thing.Ball], 0, 0, 1), _v = vertex_create_buffer();
        vertex_begin(_v, _format);
        vertex_position_3d(_v, _p.x, _p.y, _p.z);
        vertex_colour(_v, #30343b, 1);
        vertex_position_3d(_v, 20, -14, 10);
        vertex_colour(_v, #30343b, 1);
        vertex_end(_v);
        vertex_submit(_v, pr_linelist, -1);
        vertex_delete_buffer(_v);
    };

    static draw = function()
    {
        var _info = $"{fps} fps   {jolt_world_get(world, JoltWorldParam.Bodies)} bodies, {jolt_world_get(world, JoltWorldParam.MovingBodies)} moving   physics {string_format(ms_world, 1, 2)} ms, all matrices {string_format(ms_read, 1, 3)} ms   {jolt_get_threads()} threads";
        demo_text(17, 53, _info, c_black);
        demo_text(16, 52, _info);
        if (auto) return;
        if (!touch)
        {
            var _help = locked ? "WASD walk / drive  shift run  space jump / hand brake  left throw  right blast  E car  R fall  F drop a person  Z back in time  T debug" : "click to play";
            demo_text(17, 75, _help, c_black);
            demo_text(16, 74, _help, locked ? #dfe8f2 : #f2cc8f);
            draw_set_color(c_white);
            draw_rectangle(DEMO_W / 2 - 1, DEMO_H / 2 - 1, DEMO_W / 2 + 1, DEMO_H / 2 + 1, false);
        }
        else
        {
            var _names = ["jump", "throw", "car", "fall", "back"];
            for (var _i = 0; _i < 5; _i++)
            {
                draw_set_alpha(0.4);
                draw_set_color(c_black);
                draw_circle(DEMO_W - 70, DEMO_H - 70 - _i * 110, 48, false);
                draw_set_alpha(1);
                demo_text(DEMO_W - 96, DEMO_H - 82 - _i * 110, _names[_i], c_white, 1.3);
            }
            draw_set_color(c_white);
            if (stick >= 0) draw_circle(stick_x, stick_y, 70, true);
        }
        if (rewinding) demo_text(DEMO_W / 2 - 60, 110, "<< back in time", #f2cc8f, 1.6);
        if (message_time > 0) demo_text(16, 100, message, #f2cc8f, 1.4);
    };

    static clean = function()
    {
        if (locked) release();
        for (var _i = 0; _i < array_length(vbuffs); _i++) vertex_delete_buffer(vbuffs[_i][0]);
        for (var _i = 0; _i < Thing.Count; _i++) if (pictures[_i] != undefined) vertex_delete_buffer(pictures[_i]);
        for (var _i = 0; _i < 3; _i++) if (soft_vbuff[_i] != undefined) vertex_delete_buffer(soft_vbuff[_i]);
        for (var _i = 0; _i < array_length(batch_part); _i++) batch_part[_i].destroy();
        batch_box.destroy();
        batch_ball.destroy();
        batch_plank.destroy();
        batch_wheel.destroy();
        vertex_delete_buffer(land);
        shadow.destroy();
        pose.destroy();
        buffer_delete(matrices);
        buffer_delete(colors);
        camera_destroy(camera);
        jolt_destroy_all();
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Pictures for the autotest: [how many frames it runs, then a picture]
// ---------------------------------------------------------------------------------------------------------------------
#macro DEMO_SHOTS 8

/// Prepares a picture. Returns after how many frames it is taken
function demo_place(_s, _shot)
{
    _s.debug = false;
    switch (_shot)
    {
        case 0: // all of it
            _s.fixed = [-34, -44, 24, 0, -4, 0];
            return 20;
        case 1: // balls against the wall
            _s.fixed = [6, -9, 5, 22, 0, 4];
            for (var _i = 0; _i < 14; _i++)
            {
                var _ball = _s.balls[_i];
                jolt_body_set(_ball, JoltBodyParam.Enabled, 1);
                jolt_body_set_position(_ball, 2 - _i * 1.5, -4 + (_i mod 5) * 2, 3 + (_i mod 3));
                jolt_body_set_velocity(_ball, 45, 0, 2);
            }
            return 50;
        case 2: // walking on the hanging bridge
            jolt_character_teleport(_s.character, -18.5, 12, 4.1);
            _s.move_x = 4;
            _s.fixed = [-15, 2.5, 6, -13, 12, 3.6];
            return 85;
        case 3: // falling off it: the player as a ragdoll, and others
            _s.move_x = 0;
            _s.move_y = 5;
            repeat (14) _s.step();
            _s.fall();
            for (var _i = 0; _i < 7; _i++) _s.drop_person(-14 + (_i mod 3), 17 + (_i div 3), 3 + _i * 1.3);
            _s.fixed = [-8, 22, 4, -13.5, 16, 0.6];
            return 150;
        case 4: // the car over the ramp
            jolt_body_set_position(_s.things[Thing.Car], -22, -32, 1);
            jolt_body_set_rotation(_s.things[Thing.Car], 0, 0, 0);
            jolt_body_set_velocity(_s.things[Thing.Car], 14, 0, 0);
            _s.drive = [1, 0, 0, 0];
            _s.fixed = [7, -43, 4, 8, -32, 2.2];
            return 118;
        case 5: // soft things
            _s.drive = [0, 0, 1, 0];
            _s.fixed = [-1.5, 1.5, 4, 5, 8.5, 2.4];
            return 40;
        case 6: // what the physics sees
            _s.debug = true;
            _s.fixed = [-30, -40, 22, 0, -4, 0];
            return 5;
        case 7: // back in time: the wall stands again
            _s.rewinding = true;
            _s.fixed = [6, -9, 5, 22, 0, 4];
            return 110;
    }
}
