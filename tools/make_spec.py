#!/usr/bin/env python3
"""Writes spec.gmidl (extgen's input) and the enums of src/core/jt_params.h from the tables below. Edit this file, not those.
   python tools/make_spec.py      (tools/mac/extgen.sh runs it and then extgen)"""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXT = os.path.join(ROOT, 'source/GMJolt_gml/extensions/GMJolt/source')
o, hdr = [], []
w = o.append

w('''[gml_api]
module GMJolt;

// GMJolt: Jolt Physics (MIT licence, Jorrit Rouwe) for GameMaker. Written by tools/make_spec.py: edit that, not this file.
//
// Axes: GameMaker's, and z goes UP: gravity is (0, 0, -9.81). Any other direction works too: give the world that gravity
// and characters and vehicles stand the other way round. Lengths are metres, unless jolt_set_units says how many units of
// the game make a metre. Mass is in kilograms, density in kg per cubic metre, time in seconds. Forces are kg * units / s^2,
// impulses kg * units / s: impulse = mass * change of speed.
//
// Angles are degrees. Rotations are the three angles of matrix_build (xrotation, yrotation, zrotation), or a quaternion.
//
// Handles: worlds, shapes, bodies, constraints, characters, vehicles, ragdolls and states are numbers above 0. The number of
// something that was destroyed is never used again (except by jolt_world_restore, which brings things back with their number).
// A function that makes something returns 0 when it fails. Functions that change something return a JoltError (Ok = 0).
// jolt_last_error() says what went wrong in the last call.
//
// Buffers: little-endian, described at each function. buffer, offset: where in the buffer, in bytes.
''')


def enum(name, comment, items):
    w('// ' + comment)
    w('[global, bind = typed_gml]')
    w('enum %s : int32\n{' % name)
    v, out = -1, []
    for i, it in enumerate(items):
        n, c = it[0], it[-1]
        v = it[1] if len(it) == 3 else v + 1
        out.append((n, v))
        w('    %s = %d%s%s' % (n, v, ',' if i < len(items) - 1 else '', ('     // ' + c) if c else ''))
    w('}\n')
    hdr.append('namespace %s\n{\nenum : int { %s };\n}' % (name[4:], ', '.join('%s = %d' % x for x in out)))


enum('JoltError', 'Result of functions that change something, and of jolt_last_error_code()', [
    ('Ok', 0, ''),
    ('InvalidHandle', -1, 'no such thing (any more)'),
    ('InvalidArgument', -2, 'a value out of range (jolt_last_error() says which)'),
    ('OutOfMemory', -3, ''),
    ('BufferTooSmall', -4, 'the buffer ends too early'),
    ('InvalidData', -5, 'damaged, of another version, or of another world'),
    ('WrongKind', -6, 'a body where a shape is needed...'),
    ('NotSupported', -7, 'this constraint, body or vehicle has no such parameter'),
    ('Busy', -8, 'not now: a shape that is in use already, units after the first shape'),
    ('LimitReached', -9, 'the world is full (JoltWorldDef.max_bodies), or 64 worlds'),
    ('NoRoom', -10, 'something is in the way: a crouching character that should stand up')])
enum('JoltKind', 'What a number is (jolt_handle_kind)', [
    ('None', ''), ('World', ''), ('Shape', ''), ('Body', ''), ('Constraint', ''), ('Character', ''), ('Vehicle', ''),
    ('Ragdoll', ''), ('RagdollDef', ''), ('SoftDef', ''), ('State', '')])
enum('JoltBody', 'Kinds of bodies', [
    ('Static', 'never moves: ground, walls'), ('Kinematic', 'moved by its velocity or jolt_body_move_to; pushes and is never pushed: lifts, doors'),
    ('Dynamic', 'moved by gravity, forces and collisions'), ('Soft', 'read only: made by jolt_soft_create')])
enum('JoltShape', 'Kinds of shapes (jolt_shape_get with JoltShapeParam.Type)', [
    ('Sphere', ''), ('Box', ''), ('Capsule', ''), ('TaperedCapsule', ''), ('Cylinder', ''), ('TaperedCylinder', ''), ('Plane', ''), ('Hull', ''),
    ('Mesh', 'only for static and kinematic bodies'), ('HeightField', 'only for static and kinematic bodies'), ('Compound', ''), ('Moved', ''),
    ('Scaled', ''), ('Centered', 'another centre of mass'), ('Empty', '')])
enum('JoltConstraint', 'Kinds of constraints', [
    ('Fixed', 'glue'), ('Point', 'a ball joint'), ('Distance', 'a rope, a rod or a spring'), ('Hinge', 'a door, a wheel'), ('Slider', 'a drawer, a lift'),
    ('Cone', 'a ball joint that only swings so far'), ('SwingTwist', 'a shoulder: how far it swings and twists'),
    ('SixDof', 'every direction free, limited, fixed or driven by itself'), ('Pulley', ''), ('Gear', ''), ('Rack', 'a rack and its pinion'),
    ('Path', 'a body that stays on a curve: rails')])
enum('JoltAxis', 'Axis of swing-twist and six-DOF constraints (jolt_constraint_set_axis)', [
    ('MoveX', 'six-DOF only'), ('MoveY', ''), ('MoveZ', ''), ('TurnX', 'the twist'), ('TurnY', 'a swing'), ('TurnZ', 'a swing')])
enum('JoltMotor', 'JoltConstraintParam.Motor', [
    ('Off', ''), ('Speed', 'goes at MotorSpeed'), ('Position', 'goes to MotorTarget, like a spring (MotorFrequency, MotorDamping)'), ('Both', '')])
enum('JoltEvent', 'What happened (jolt_world_on_contact)', [
    ('Begin', 'two bodies started touching'), ('Stay', 'they still touch. Only for bodies with JoltEvents.Stay'),
    ('End', 'they stopped touching, or one was destroyed'), ('Break', 'a constraint broke (BreakForce, BreakTorque): a is the constraint')])
enum('JoltEvents', 'JoltBodyParam.Events: which events a body makes. Add them together', [
    ('None', 0, ''), ('Touch', 1, 'Begin and End'), ('Stay', 2, 'every step')])
enum('JoltGround', 'JoltCharacterParam.Ground', [
    ('Standing', 'on ground it can walk on'), ('Sliding', 'on a slope that is too steep'), ('Touching', 'against something, not held up'), ('Air', '')])
enum('JoltVehicle', 'Kinds of vehicles', [
    ('Wheels', 'cars, trucks'), ('Tracks', 'tanks'), ('Motorcycle', 'two wheels, and it leans into the curves')])
enum('JoltDebug', 'What jolt_world_draw draws. Add them together', [
    ('Shapes', 1, 'filled shapes'), ('Wires', 2, 'edges of the triangles'), ('Bounds', 4, 'boxes around the bodies'), ('Constraints', 8, 'anchors and axes'),
    ('Contacts', 16, 'contact points of bodies that make events'), ('Axes', 32, 'x red, y green, z blue, at the centre of mass'), ('Velocities', 64, ''),
    ('Characters', 128, ''), ('Vehicles', 256, 'wheels and suspension'), ('Static', 512, 'static bodies too'), ('Sensors', 1024, ''),
    ('Standard', 1929, 'Shapes, Constraints, Characters, Vehicles, Static and Sensors')])
enum('JoltIndex', 'Type of the indices of a mesh', [('None', 'three vertices in a row are a triangle'), ('U16', ''), ('U32', '')])
enum('JoltHeights', 'Type of the numbers of a height field. All are multiplied by z_scale', [('F32', ''), ('U16', ''), ('U8', ''), ('S16', '')])
enum('JoltPathTurn', 'How a body turns on a path (jolt_constraint_create_path)', [
    ('Free', ''), ('AroundPath', 'it may roll around the curve'), ('AroundUp', ''), ('AroundSide', ''), ('Keep', 'follows the curve'), ('Fixed', 'keeps the rotation it has')])
enum('JoltSolid', 'Flags of jolt_raycast, casts and overlaps. Add them together', [
    ('Default', 0, ''), ('Sensors', 1, 'sensors count too'), ('BackFaces', 2, 'triangles are solid from behind too'), ('NoStatic', 4, 'static bodies do not count'),
    ('NoMoving', 8, 'only static bodies count'), ('Precise', 16, 'shape casts: exact normal and depth, also when it starts inside something')])
enum('JoltHuman', 'Parts of jolt_ragdoll_def_create_human', [
    ('Hips', ''), ('Belly', ''), ('Chest', ''), ('Head', ''), ('UpperArmL', ''), ('LowerArmL', ''), ('HandL', ''), ('UpperArmR', ''), ('LowerArmR', ''), ('HandR', ''),
    ('UpperLegL', ''), ('LowerLegL', ''), ('FootL', ''), ('UpperLegR', ''), ('LowerLegR', ''), ('FootR', ''), ('Count', '')])

enum('JoltWorldParam', 'jolt_world_get / jolt_world_set', [
    ('GravityX', ''), ('GravityY', ''), ('GravityZ', 'Default -9.81'),
    ('StepRate', 'steps per second of jolt_world_update. Default 60'),
    ('MaxSteps', 'most steps of one jolt_world_update; time beyond that is dropped. Default 5'),
    ('SubSteps', 'collision steps per step. Default 1. Use 2 to 4 for very fast or very heavy things'),
    ('Alpha', 'read only: 0 to 1, how far drawing is between the last two steps'),
    ('Steps', 'read only: steps since the world was made'), ('Time', 'read only: simulated seconds'),
    ('VelocityIterations', 'Default 10'), ('PositionIterations', 'Default 2'),
    ('Sleeping', '0 / 1: bodies at rest may sleep'), ('SleepTime', 'seconds. Default 0.5'), ('SleepSpeed', 'slower than this is at rest. Default 0.03 m/s'),
    ('BounceSpeed', 'slower hits do not bounce. Default 1 m/s'), ('Slop', 'how deep bodies may stay inside each other. Default 0.02 m'),
    ('UpX', 'what is up for characters and vehicles. Default: against gravity'), ('UpY', ''), ('UpZ', ''),
    ('RightHanded', '1 when the camera of the game shows mirrored (right-handed) pictures: vehicles then steer the other way. Default 0'),
    ('Interpolate', '1: positions are between the last two steps after jolt_world_update. Default 1'),
    ('Bodies', 'read only'), ('MovingBodies', 'read only: dynamic and kinematic bodies that are awake'), ('MaxBodies', 'read only'), ('Constraints', 'read only'),
    ('StepMs', 'read only: milliseconds the last step took'), ('Threads', 'read only: threads that worked on the last step')])
enum('JoltBodyParam', 'jolt_body_get / jolt_body_set', [
    ('Type', 'JoltBody'), ('User', 'your own number: an instance id, an index. Default 0'), ('Shape', 'the shape. Setting it keeps the mass'),
    ('World', 'read only'), ('Slot', 'which matrix of jolt_world_write_matrices is its own. Default -1: none'),
    ('Layer', 'bits (30) of what it is. Default 1'), ('Mask', 'bits of what it collides with. Default -1: everything'),
    ('Group', 'bodies of the same group never collide. Default 0: no group'),
    ('Sensor', '0 / 1: only notices others'), ('Events', 'JoltEvents added together'),
    ('Friction', 'Default 0.5'), ('Bounce', '0 to 1. Default 0'), ('Mass', 'kilograms'), ('InertiaScale', 'larger: harder to turn. Default 1'),
    ('GravityScale', 'Default 1'), ('LinearDamping', 'Default 0.05'), ('AngularDamping', 'Default 0.05'),
    ('MaxSpeed', 'Default 500 m/s'), ('MaxTurnSpeed', 'degrees per second. Default 2700'),
    ('Awake', '0 / 1'), ('AllowSleep', '0 / 1'), ('Enabled', '0 / 1: a disabled body is not in the world, and its matrix is zeros'),
    ('Bullet', '1: never passes through thin things, however fast'),
    ('LockX', '0 / 1: does not move along x'), ('LockY', ''), ('LockZ', ''), ('LockTurnX', '0 / 1: does not turn around x'), ('LockTurnY', ''), ('LockTurnZ', ''),
    ('ForceX', 'a force that pushes it in every step'), ('ForceY', ''), ('ForceZ', ''), ('TorqueX', ''), ('TorqueY', ''), ('TorqueZ', ''),
    ('SurfaceX', 'speed of its surface, for conveyor belts, in its own directions'), ('SurfaceY', ''), ('SurfaceZ', ''), ('SurfaceTurn', 'degrees per second around its z, for turntables'),
    ('InternalEdges', '1: it does not trip over the edges between the triangles of a mesh. Default 0'), ('Gyroscopic', '1: spinning things wobble as they should. Default 0'),
    ('X', 'position of the origin of the shape'), ('Y', ''), ('Z', ''), ('CenterX', 'read only: centre of mass'), ('CenterY', ''), ('CenterZ', ''),
    ('Speed', 'read only'), ('VelocityX', ''), ('VelocityY', ''), ('VelocityZ', ''), ('TurnX', 'turning speed in degrees per second'), ('TurnY', ''), ('TurnZ', ''),
    ('ScaleX', 'size of the picture, only for the matrices. Default 1'), ('ScaleY', ''), ('ScaleZ', ''),
    ('Pressure', 'soft bodies: gas inside a closed one'), ('Iterations', 'soft bodies: more is stiffer. Default 5'), ('VertexRadius', 'soft bodies: how far it stays from others')])
enum('JoltShapeParam', 'jolt_shape_get / jolt_shape_set', [
    ('Type', 'read only: JoltShape'), ('Density', 'Default 1000 (water). Set it before the shape is used'), ('Mass', 'read only: kilograms with this density'), ('Volume', 'read only'),
    ('Triangles', 'read only: of a mesh or height field'), ('Parts', 'read only: of a compound'), ('Bytes', 'read only: memory'),
    ('InnerRadius', 'read only: radius of the largest ball inside. Things thinner than one step of movement can tunnel: use Bullet')])
enum('JoltConstraintParam', 'jolt_constraint_get / jolt_constraint_set', [
    ('Type', 'read only: JoltConstraint'), ('User', 'your own number'), ('World', 'read only'), ('BodyA', 'read only'), ('BodyB', 'read only'),
    ('Enabled', '0 / 1'), ('Collide', '1: the two bodies collide with each other. Default 0'),
    ('Min', 'lowest angle or distance. Pulley: shortest rope'), ('Max', 'highest angle or distance. Cone: how far it swings. Pulley: longest rope'),
    ('LimitFrequency', 'the limits are springs of so many swings per second. 0 = hard. Default 0'), ('LimitDamping', '0 = swings on, 1 = does not swing. Default 1'),
    ('Friction', 'force or torque that brakes it'),
    ('Motor', 'JoltMotor'), ('MotorSpeed', 'units or degrees per second'), ('MotorTarget', 'units or degrees. Path: 0 to its number of points'), ('MotorFrequency', 'how hard it pulls to the target. Default 2'),
    ('MotorDamping', 'Default 1'), ('MotorForce', 'most force or torque. Default 0: no limit'),
    ('Value', 'read only: the angle or distance now. Path: where on the path'), ('Force', 'read only: force in the last step'), ('Torque', 'read only: torque in the last step'),
    ('BreakForce', 'above this it breaks and is destroyed (JoltEvent.Break). 0 = never, the default'), ('BreakTorque', ''),
    ('Ratio', 'read only: gear, rack, pulley'), ('Priority', 'higher ones are solved last and win. Default 0'), ('VelocityIterations', '0 = as the world'), ('PositionIterations', '')])
enum('JoltCharacterParam', 'jolt_character_get / jolt_character_set', [
    ('X', 'the feet'), ('Y', ''), ('Z', ''), ('VelocityX', ''), ('VelocityY', ''), ('VelocityZ', ''), ('Speed', 'read only: along the ground, compared with the ground'),
    ('Ground', 'read only: JoltGround'), ('GroundNormalX', 'read only'), ('GroundNormalY', ''), ('GroundNormalZ', ''), ('GroundBody', 'read only: what it stands on, 0 = nothing'),
    ('AirTime', 'read only: seconds since it left the ground'), ('Height', 'setting it crouches and stands up. NoRoom when something is in the way'), ('Radius', 'read only'),
    ('User', 'your own number'), ('Slot', 'which matrix of jolt_world_write_matrices is its own. Default -1'), ('World', 'read only'), ('Body', 'read only: the body others collide with'),
    ('Layer', ''), ('Mask', ''), ('Group', ''), ('Events', 'JoltEvents of its body'), ('Enabled', '0 / 1'),
    ('MaxSlope', 'steepest ground it walks on, degrees. Default 50'), ('StepHeight', 'Default 0.4 m'), ('StickDistance', 'how far down it follows stairs and slopes. Default 0.5 m'),
    ('Mass', 'how heavy it is on the things it stands on. Default 70'), ('Strength', 'force it pushes bodies with, kg units / s^2. Default 100 N'),
    ('GravityScale', 'Default 1'), ('Acceleration', 'on the ground. Default 60 m/s^2. 0 = at once'), ('AirAcceleration', 'Default 15'),
    ('JumpSpeed', 'Default 5 m/s'), ('CoyoteTime', 'seconds after an edge when it still can jump. Default 0.1'), ('JumpBuffer', 'seconds a jump is remembered before landing. Default 0.1'),
    ('Jumps', 'jumps in the air. Default 0'), ('MaxFallSpeed', 'Default 50 m/s'), ('Angle', 'where it looks, degrees around up. Only for its matrix; turning ground changes it'),
    ('Pushable', '1: dynamic bodies push it when they hit it. Default 1'), ('Fly', '1: no gravity, and all three numbers of jolt_character_move count: swimming, flying')])
enum('JoltVehicleParam', 'jolt_vehicle_get / jolt_vehicle_set', [
    ('Type', 'read only: JoltVehicle'), ('Body', 'read only'), ('Wheels', 'read only'), ('User', 'your own number'), ('Enabled', '0 / 1'),
    ('Torque', 'of the engine, N m. Default 500 (motorcycle 150)'), ('MinRpm', 'Default 1000 (tracks 500)'), ('MaxRpm', 'Default 6000 (tracks 4000, motorcycle 10000)'), ('EngineInertia', 'kg m^2: slower to rev up. Default 0.5 (motorcycle 0.05)'),
    ('Gears', 'forward gears, 1 to 8. Default 5 (tracks 4, motorcycle 6)'), ('FirstGear', 'ratio of the first gear. Default 2.66 (tracks 4, motorcycle 2.27)'), ('LastGear', 'ratio of the last one. Default 0.74 (tracks 1, motorcycle 0.88)'), ('ReverseGear', 'Default 2.9 (tracks, motorcycle 4)'),
    ('FinalDrive', 'ratio of the differential. Default 3.42 (tracks 6, motorcycle 4.83)'), ('Automatic', '0 / 1: changes gears by itself. Default 1'), ('Gear', '-1 reverse, 0 neutral, 1... Setting it changes gear by hand'),
    ('ShiftUpRpm', 'Default 4000 (tracks 3500, motorcycle 8000)'), ('ShiftDownRpm', 'Default 2000 (tracks 1000)'), ('ClutchStrength', 'Default 10 (motorcycle 2)'),
    ('LimitedSlip', 'how many times faster one driven wheel may turn than the other. Default 1.4'),
    ('MaxTilt', 'it never leans further than this, degrees. Default 180: no limit'), ('AntiRoll', 'stiffness of the bars between the left and right wheels, N/m. Default 1000 (tracks 0)'),
    ('MaxLean', 'motorcycle: degrees. Default 45'), ('LeanStrength', 'motorcycle: Default 5000'), ('LeanDamping', 'motorcycle: Default 1000'),
    ('Rpm', 'read only'), ('Speed', 'read only: forwards, units per second'), ('WheelsOnGround', 'read only'),
    ('CastRadius', 'wheels feel the ground with: -1 a ray, 0 a cylinder, more: a sphere of this radius. Default 0')])
enum('JoltWheelParam', 'jolt_vehicle_wheel_get / jolt_vehicle_wheel_set', [
    ('X', 'where the suspension is fixed, from the origin of the body'), ('Y', ''), ('Z', ''), ('Radius', ''), ('Width', ''),
    ('SuspensionMin', 'length when pressed in. Default 0.3 m'), ('SuspensionMax', 'length when it hangs. Default 0.5 m'), ('SuspensionFrequency', 'Default 1.5'), ('SuspensionDamping', 'Default 0.5'),
    ('MaxSteer', 'degrees. 0 = it does not steer'), ('Drive', 'part of the engine it gets. 0 = not driven'), ('Brake', 'torque, N m. Default 1500 (tracks 15000, motorcycle 500 and 250)'), ('HandBrake', 'torque, N m. 0 = none'),
    ('Grip', 'lengthwise. Default 1'), ('SideGrip', 'Default 1'), ('Inertia', 'kg m^2. Default 0.9'), ('Slot', 'which matrix of jolt_world_write_matrices is its own. Default -1'),
    ('CasterAngle', 'degrees the suspension and the steering lean back. Default 0 (front wheel of a motorcycle 30)'),
    ('OnGround', 'read only'), ('GroundBody', 'read only'), ('Rotation', 'read only: degrees it has turned'), ('Steer', 'read only: degrees to the right'), ('Suspension', 'read only: length now'),
    ('Rpm', 'read only'), ('Slip', 'read only: lengthwise, 0 = rolls'), ('SideSlip', 'read only: degrees'), ('GroundX', 'read only: where it touches'), ('GroundY', ''), ('GroundZ', '')])
enum('JoltRagdollParam', 'jolt_ragdoll_def_set: one part of a ragdoll', [
    ('Mass', 'kilograms. Default: volume and density of its shape'), ('SwingY', 'how far it swings one way, degrees. Default 45'), ('SwingZ', 'and the other way. Default 45'),
    ('TwistMin', 'degrees. Default -20'), ('TwistMax', 'Default 20'), ('AnchorX', 'the joint with its parent, from the origin of the ragdoll. Default: the position of the part'), ('AnchorY', ''), ('AnchorZ', ''),
    ('AxisX', 'the twist axis: along the bone. Default: from the joint to the middle of the part'), ('AxisY', ''), ('AxisZ', ''),
    ('Friction', 'torque that brakes the joint, N m. Default 2'), ('Strength', 'most torque when it follows a pose, N m. Default 300'), ('Slot', 'matrix number counted from the first slot. Default: the part number')])
enum('JoltSoftParam', 'jolt_soft_def_set. Softness: 0 = hard, 0.00001 = cloth, 0.001 = very loose', [
    ('Stretch', 'softness along the threads. Default 0.00001'), ('Shear', 'softness across. Default 0.00001'), ('Bend', 'softness of folding. Default 0.0001. Less than 0: folds freely'),
    ('KeepVolume', 'cubes of jelly: softness of the volume. Default 0.0001'), ('LongRange', '1: cloth never hangs further from its pins than it is long. Default 1'),
    ('Vertices', 'read only'), ('Triangles', 'read only')])


def struct(name, comment, fields, out=False):
    w('// ' + comment)
    w('[global]')
    w('class `[[%s]]` prototype Object\n{' % name)
    for n, t, c in fields:
        if c:
            w('    // ' + c)
        if out:
            w('    [field] property %s : %s { get; set; }' % (n, t))
        else:
            w('    [field, type_hint = `%s?`]\n    property %s : gmval { get; set; }' % (t, n))
    w('}\n')


def reals(text):
    return [(n.strip(), 'real', '') for n in text.split(',')]


struct('JoltWorldDef', 'jolt_world_create_def(def): every field is optional', reals('gravity_x, gravity_y') + [
    ('gravity_z', 'real', 'Default -9.81'), ('max_bodies', 'real', 'bodies that fit, with the characters. Default 4096, at most 1000000'),
    ('step_rate', 'real', 'Default 60'), ('max_contacts', 'real', 'pairs of touching bodies per step. Default 4 * max_bodies')])
struct('JoltBodyDef', 'jolt_body_create_def(world, def): only shape is needed. The other fields are as in JoltBodyParam', [
    ('shape', 'real', ''), ('type', 'real', 'JoltBody. Default Dynamic')] + reals('x, y, z') + [('rx', 'real', 'rotation as in matrix_build')] + reals('ry, rz') + [
    ('qx', 'real', 'or a quaternion')] + reals('qy, qz, qw, velocity_x, velocity_y, velocity_z, turn_x, turn_y, turn_z, user, slot, layer, mask, group') + [
    ('sensor', 'bool', ''), ('events', 'real', 'JoltEvents'), ('friction', 'real', ''), ('bounce', 'real', ''), ('mass', 'real', 'Default: volume and density of the shape'),
    ('gravity_scale', 'real', ''), ('linear_damping', 'real', ''), ('angular_damping', 'real', ''), ('bullet', 'bool', ''), ('allow_sleep', 'bool', ''),
    ('asleep', 'bool', 'starts asleep: a wall of bricks that stands until it is hit'), ('internal_edges', 'bool', '')])
struct('JoltCharacterDef', 'jolt_character_create(world, def): every field is optional. The other settings are JoltCharacterParam', [
    ('x', 'real', 'the feet')] + reals('y, z') + [('height', 'real', 'with the round ends. Default 1.8 m'), ('radius', 'real', 'Default 0.3 m')] + reals('user, slot, layer, mask, group') + [
    ('max_slope', 'real', '')] + reals('step_height, mass, strength, jump_speed, acceleration, air_acceleration, gravity_scale') + [('jumps', 'real', '')])
struct('JoltVec3', 'x, y and z', reals('x, y, z'), True)
struct('JoltTransform', 'Where a body is: position, the three angles of matrix_build, and the same rotation as a quaternion', reals('x, y, z, rx, ry, rz, qx, qy, qz, qw'), True)
struct('JoltBounds', 'A box along the axes', reals('x1, y1, z1, x2, y2, z2'), True)
struct('JoltHit', 'jolt_raycast, jolt_shapecast', [
    ('body', 'real', 'what was hit'), ('user', 'real', 'its JoltBodyParam.User'), ('fraction', 'real', 'part of the way, 0 to 1'), ('distance', 'real', 'in units'),
    ('x', 'real', 'where')] + reals('y, z') + [('nx', 'real', 'normal: away from what was hit')] + reals('ny, nz') + [
    ('part', 'real', 'user number of the part of a compound, else 0'), ('triangle', 'real', 'number of the triangle of a mesh, else -1')], True)


def sec(t):
    w('// ' + '-' * 110 + '\n// ' + t + '\n// ' + '-' * 110)


def fn(sig, comment, attr=''):
    """name(a, b:i, c:b, d:buf, e:Struct, f:s, g:fn) -> ret. Types: i int32, b bool, s string, u nothing, default real. No "->": a JoltError"""
    name, rest = sig.split('(', 1)
    args, ret = rest.rsplit(')', 1)
    ret = ret.replace('->', '').strip() or 'e'
    T = {'i': 'int32', 'b': 'bool', 's': 'string', 'r': 'real', 'e': 'int32', 'u': 'unit'}
    al = []
    for a in [x.strip() for x in args.split(',') if x.strip()]:
        n, _, t = a.partition(':')
        if t == 'buf':
            al.append('[type_hint = buffer] %s : gmval' % n)
        elif t == 'fn':
            al.append('[type_hint = `func?`] %s : gmval' % n)
        elif t and t[0].isupper():
            al.append('[type_hint = `%s`] %s : gmval' % (t, n))
        else:
            al.append('%s : %s' % (n, T[t or 'r']))
    assert len(al) <= 16, name
    for l in comment.split('\n'):
        if l:
            w('// ' + l)
    if ret[0].isupper():
        w('[global, bind = typed_gml, type_hint = `%s?`]' % ret)
        r = 'gmval'
    else:
        w('[global, %sbind = typed_gml]' % attr)
        r = T[ret]
    w('function jolt_%s(%s) : %s;\n' % (name, ', '.join(al), r))


HITS = '56 bytes each: f64 body, f64 user, f32 fraction, f32 distance, f32 x, y, z, f32 nx, ny, nz, s32 part, s32 triangle'
MESH = '36 bytes per vertex, three per triangle: f32 x, y, z, f32 normal x, y, z, colour (white), f32 u, v. GML helpers: jolt_shape_to_vbuff, jolt_soft_to_vbuff'

sec('General')
fn('get_version() -> s', '"GMJolt 1.0.0 (Jolt Physics 5.7.0)", "" when this computer cannot run it')
fn('last_error_code() -> i', 'JoltError of the last call (Ok when it worked)')
fn('last_error() -> s', 'Why the last call failed ("" after a call that worked)')
fn('is_valid(handle) -> b', 'true while this is a live world, shape, body...')
fn('handle_kind(handle) -> i', 'JoltKind of a number')
fn('destroy_all() -> u', 'Destroys everything. Also runs by itself when the game ends', 'finish_fn, ')
fn('set_units(units_per_metre)', 'How many units of the game make a metre. Jolt works best with things of 0.1 to 10 metres: in a game where a person is 60 units tall use 32 or so.\nOnly before the first world and shape. Default 1')
fn('get_units() -> r', 'Units per metre')
fn('set_threads(threads:i)', 'How many threads may work on a step: 1 = only the game, -1 = as many as help (the default). Results are the same with any number.\nWith the extension GMJobs its threads are used, else GMJolt starts its own. Browsers: always 1')
fn('get_threads() -> i', 'Threads a step may use')

sec('Worlds')
fn('world_create(gravity_x, gravity_y, gravity_z) -> r', 'Makes a world for 4096 bodies. Usually jolt_world_create(0, 0, -9.81)')
fn('world_create_def(def:JoltWorldDef) -> r', 'Makes a world from a JoltWorldDef')
fn('world_destroy(world)', 'Destroys a world and all in it')
fn('world_get(world, param:i) -> r', 'JoltWorldParam value')
fn('world_set(world, param:i, value)', 'Sets a JoltWorldParam')
fn('world_update(world, seconds) -> i', 'Lets time pass (delta_time / 1000000) in fixed steps of 1 / StepRate, so the game plays the same at 30, 60 and 120 fps. Returns the steps (0 is normal\nat high frame rates). What is read afterwards lies between the last two steps, for smooth pictures')
fn('world_update_begin(world, seconds) -> i', 'For game logic in every fixed step: returns how many to run; call jolt_world_update_step that often. jolt_world_update_with does it')
fn('world_update_step(world)', 'One fixed step of jolt_world_update_begin')
fn('world_step(world, seconds)', 'One step of exactly this length, for games with their own fixed steps')
fn('world_optimize(world)', 'Makes the first steps faster after a level with many bodies was loaded')
fn('world_write_matrices(world, buffer:buf, offset:i, stride:i, all:b) -> i', 'The matrices of all that has a Slot (bodies, characters, wheels) in one call: 16 f32 each, as matrix_set and shader_set_uniform_f_buffer want them, at\noffset + slot * stride. stride 0 = 64 bytes. all = false: only what moved since the last call. Returns how many.\nDisabled bodies, and slots whose body was destroyed, become zeros: nothing is drawn there. Slots that do not fit are left out')
fn('world_count_moved(world) -> i', 'How many records jolt_world_read_moved would write')
fn('world_read_moved(world, buffer:buf, offset:i) -> i', 'All bodies and characters that moved since the last step or update, 48 bytes each: f64 handle, f64 user, f32 x, y, z, f32 rx, ry, rz, f32 speed, s32 slot.\nOne that stops is written once more. jolt_world_sync moves instances with it. Returns how many')
fn('world_on_contact(world, callback:fn)', 'callback(event, body_a, body_b, user_a, user_b, x, y, z, nx, ny, nz, speed): for bodies with JoltBodyParam.Events, a JoltEvent each, in the frame after.\nThe normal points from a to b; speed is how fast they hit. undefined = no callback. jolt_world_each_event reads them in the same frame')
fn('world_count_events(world) -> i', 'Events of the last step or update')
fn('world_read_events(world, buffer:buf, offset:i) -> i', '72 bytes each: s32 event, s32 step (0 = first step of the update), f64 a, f64 b, f64 user a, f64 user b, f32 x, y, z, f32 nx, ny, nz, f32 speed, 4 unused.\njolt_world_each_event gives structs instead. Returns how many')
fn('world_wake(world, x1, y1, z1, x2, y2, z2)', 'Wakes the bodies in a box, after the ground under them changed. Destroying or moving a body does it by itself')
fn('world_explode(world, x, y, z, radius, speed, lift, mask) -> i', 'Pushes every dynamic body in a ball away from its middle: by speed at the middle, 0 at the edge. lift: upwards too, as part of speed. Returns how many')
fn('world_hash(world) -> s', '16 letters that are the same on two machines when everything that moves in the two worlds is the same, to the last bit. For network games')
fn('world_get_bounds(world) -> JoltBounds', 'The box around all bodies')

sec('States: go back in time, for rollback netcode and replays')
fn('world_save(world) -> r', 'Keeps everything: bodies, speeds, contacts, constraints, characters, vehicles, also what was made or destroyed since. Cheap enough for every frame')
fn('world_restore(world, state)', 'Puts the world back. Things destroyed since come back with the same numbers, newer ones go away. The same steps then give the same result, bit by bit')
fn('state_destroy(state)', 'Forgets a state')
fn('state_count_bytes(state) -> i', 'Bytes jolt_state_write needs')
fn('state_write(state, buffer:buf, offset:i) -> i', 'What moves, as bytes for another machine. It must have built the same world with the same calls. Returns the bytes')
fn('state_read(world, buffer:buf, offset:i, size:i) -> r', 'The state in such bytes, for jolt_world_restore. Only from machines you trust')

sec('Shapes. One shape can be used by any number of bodies. A shape may be destroyed right after the bodies are made: they keep it')
fn('shape_create_box(width, depth, height, corner) -> r', 'Full sizes along x, y and z, around the middle. corner: rounds the edges a little for collisions; -1 = the usual 0.05 m (less for small boxes)')
fn('shape_create_sphere(radius) -> r', 'A ball')
fn('shape_create_capsule(radius, height, axis:i) -> r', 'height with the round ends. axis: 0 = along x, 1 = y, 2 = z')
fn('shape_create_tapered_capsule(radius_bottom, radius_top, height, axis:i) -> r', 'Two balls of different sizes and what lies between. Bottom is the lower end of the axis')
fn('shape_create_cylinder(radius, height, axis:i) -> r', 'axis: 0 = along x, 1 = y, 2 = z')
fn('shape_create_tapered_cylinder(radius_bottom, radius_top, height, axis:i) -> r', 'radius_top 0 = a cone')
fn('shape_create_plane(nx, ny, nz, distance, size) -> r', 'Solid below a plane: points with nx * x + ny * y + nz * z = distance lie on it. size: how far it reaches. Static bodies only')
fn('shape_create_hull(vertices:buf, offset:i, stride:i, count:i) -> r', 'The convex shape around points: f32 x, y, z every stride bytes (0 = 12)')
fn('shape_create_mesh(vertices:buf, offset:i, stride:i, vertex_count:i, indices:buf, index_offset:i, index_count:i, index_type:i) -> r', 'Triangles, for static and kinematic bodies: f32 x, y, z every stride bytes (0 = 12). The front is the side that (b - a) x (c - a) points to; bodies and rays\npass through the back. index_type: JoltIndex; with None give the vertices again as indices. jolt_shape_create_mesh_vbuff takes a vertex buffer')
fn('shape_create_heightfield(heights:buf, offset:i, type:i, columns:i, rows:i, cell, z_scale, hole) -> r', 'Ground from heights, row after row (x first): corner (0, 0) at the origin, cell apart. type: JoltHeights. A height of exactly `hole` is a hole (NaN works too).\nAny size from 2 x 2 to 4096 x 4096')
fn('shape_create_blocks(blocks:buf, offset:i, type:i, width:i, length:i, height:i, border:i, cell, solid:buf, solid_count:i) -> r', 'The sides of a world of blocks: width * length * height numbers (x first, then y, then z; JoltHeights.U8 or U16), cell apart from the origin on. 0 is air.\nsolid: a byte for each of the first solid_count numbers, 0 = not solid (water); without it (solid_count 0) all but 0 are solid. border 1: the outermost layer of\nnumbers all around belongs to the neighbours and only hides sides (the first block inside it is at the origin), so things do not trip where two chunks meet. Static and kinematic bodies only.\n0 with JoltError.InvalidData when there is nothing solid')
fn('shape_heightfield_set(shape, column:i, row:i, columns:i, rows:i, heights:buf, offset:i)', 'Changes a rectangle of heights (f32, tightly packed) while it is in use, for craters. They are kept between the lowest and the highest height at the start.\nNot undone by jolt_world_restore. Wake the bodies on it yourself')
fn('shape_heightfield_get(shape, x, y) -> r', 'Height at a place, from the origin of the shape, between the corners. NaN over a hole or outside')
fn('shape_create_compound() -> r', 'An empty compound. Add parts, then use it')
fn('shape_compound_add(compound, shape, x, y, z, rx, ry, rz, user:i) -> i', 'Puts a shape into a compound that is not in use yet. user: what hits say as part. Returns the number of the part')
fn('shape_create_moved(shape, x, y, z, rx, ry, rz) -> r', 'The same shape somewhere else from the origin')
fn('shape_create_scaled(shape, sx, sy, sz) -> r', 'Larger or smaller; less than 0 mirrors. Balls and capsules only by the same number on all axes')
fn('shape_create_centered(shape, x, y, z) -> r', 'The same shape with its centre of mass moved by this: lower for cars that do not fall over')
fn('shape_destroy(shape)', 'Bodies that use it keep it')
fn('shape_get(shape, param:i) -> r', 'JoltShapeParam value')
fn('shape_set(shape, param:i, value)', 'Sets a JoltShapeParam')
fn('shape_get_bounds(shape) -> JoltBounds', 'The box around it')
fn('shape_count_bytes(shape) -> i', 'Bytes jolt_shape_write needs')
fn('shape_write(shape, buffer:buf, offset:i) -> i', 'Saves a finished shape, so that large meshes load without being built again. Returns the bytes')
fn('shape_read(buffer:buf, offset:i, size:i) -> r', 'Loads what jolt_shape_write wrote. Only from files you trust')
fn('shape_count_vertices(shape) -> i', 'Vertices jolt_shape_write_mesh writes')
fn('shape_write_mesh(shape, buffer:buf, offset:i) -> i', 'A picture of the shape. ' + MESH + '. Returns the vertices')

sec('Bodies')
fn('body_create(world, shape, type:i, x, y, z, rx, ry, rz) -> r', 'Makes a body. type: JoltBody')
fn('body_create_def(world, def:JoltBodyDef) -> r', 'Makes a body from a JoltBodyDef')
fn('body_create_many(world, shape, type:i, buffer:buf, offset:i, count:i, first_slot:i, handles:buf, handles_offset:i) -> i', 'Many bodies in one call: f32 x, y, z, rx, ry, rz each. first_slot: slots from this number on, -1 = none. Their numbers go to handles (f64 each).\nReturns how many were made')
fn('body_destroy(body)', 'Destroys a body and its constraints')
fn('body_get(body, param:i) -> r', 'JoltBodyParam value')
fn('body_set(body, param:i, value)', 'Sets a JoltBodyParam')
fn('body_get_transform(body) -> JoltTransform', 'Where it is now, between two steps after jolt_world_update')
fn('body_get_center(body) -> JoltVec3', 'Centre of mass')
fn('body_get_bounds(body) -> JoltBounds', 'The box around it')
fn('body_set_position(body, x, y, z)', 'Puts it somewhere else at once. Kinematic bodies that should push others: jolt_body_move_to')
fn('body_set_rotation(body, rx, ry, rz)', 'Turns it at once')
fn('body_set_quaternion(body, qx, qy, qz, qw)', 'Turns it at once')
fn('body_move_to(body, x, y, z, rx, ry, rz, seconds)', 'Gives a kinematic body the velocity that brings it there in so many seconds: pass the length of a step, in every step')
fn('body_set_velocity(body, x, y, z)', 'Units per second')
fn('body_add_velocity(body, x, y, z)', 'Units per second')
fn('body_set_turn(body, x, y, z)', 'Turning speed around the axes of the world, degrees per second')
fn('body_get_velocity(body) -> JoltVec3', 'Units per second')
fn('body_get_turn(body) -> JoltVec3', 'Degrees per second')
fn('body_get_point_velocity(body, x, y, z) -> JoltVec3', 'Speed of the place of the body that is there in the world')
fn('body_impulse(body, x, y, z)', 'A push at the centre of mass: mass * change of speed')
fn('body_impulse_at(body, x, y, z, px, py, pz)', 'A push at a place in the world: also turns it')
fn('body_turn_impulse(body, x, y, z)', 'A push that only turns it: kg * units^2 / s around the axes of the world')
fn('body_force(body, x, y, z)', 'A force during the next step. With jolt_world_update call it from jolt_world_update_with, or set JoltBodyParam.ForceX, ForceY and ForceZ once')
fn('body_force_at(body, x, y, z, px, py, pz)', 'A force at a place in the world during the next step')
fn('body_torque(body, x, y, z)', 'A torque during the next step')
fn('body_float(body, x, y, z, nx, ny, nz, buoyancy, drag, turn_drag, flow_x, flow_y, flow_z, seconds) -> b', 'Water: pushes a body up that is below the surface through (x, y, z) with the normal (nx, ny, nz). buoyancy: 1 = floats just so, 2 = half out.\ndrag about 0.5, turn_drag about 0.05. Call it in every step with the length of a step. true when it is in the water')
fn('body_to_world(body, x, y, z) -> JoltVec3', 'Where a point of the body is in the world')
fn('body_to_local(body, x, y, z) -> JoltVec3', 'Where a point of the world is for the body')
fn('body_is_touching(body, body_b) -> b', 'Whether they touched in the last step. One of them needs JoltEvents.Touch')
fn('body_read_touching(body, buffer:buf, offset:i) -> i', 'Bodies it touches (f64 each) when it has JoltEvents.Touch: what is inside a sensor. Returns how many')
fn('body_set_collision(body, body_b, collide:b)', 'Lets two bodies pass through each other, or not any more')

sec('Constraints. b = 0: fixed to the world. Places and directions are in the world, at the moment the constraint is made.\n// Angles and distances are those of b seen from a; with b = 0, those of a seen from the world. Forces: kg units / s^2, torques: kg units^2 / s^2')
fn('constraint_create_fixed(a, b) -> r', 'Glues two bodies as they are now')
fn('constraint_create_point(a, b, x, y, z) -> r', 'A ball joint')
fn('constraint_create_distance(a, b, x1, y1, z1, x2, y2, z2, minimum, maximum) -> r', 'Between a place of a and a place of b. -1 = the distance now. A rope: minimum 0. A spring: JoltConstraintParam.LimitFrequency')
fn('constraint_create_hinge(a, b, x, y, z, ax, ay, az, minimum, maximum) -> r', 'Turns around the axis (ax, ay, az). Limits in degrees from -180 to 180; the angle now is 0, and -180, 180 = turns freely')
fn('constraint_create_slider(a, b, x, y, z, ax, ay, az, minimum, maximum) -> r', 'Slides along the axis. The place now is 0: minimum <= 0 <= maximum. minimum = maximum = 0: slides freely')
fn('constraint_create_cone(a, b, x, y, z, ax, ay, az, angle) -> r', 'A ball joint whose axis leans up to angle degrees')
fn('constraint_create_swing_twist(a, b, x, y, z, ax, ay, az, swing_y, swing_z, twist_min, twist_max) -> r', 'A ball joint for limbs: (ax, ay, az) goes along the bone and is its axis x. y is level, z is across both')
fn('constraint_create_six_dof(a, b, x, y, z, rx, ry, rz) -> r', 'All six directions are free at first: limit, fix or drive them with jolt_constraint_set_axis. (rx, ry, rz) turns its axes')
fn('constraint_create_pulley(a, b, x1, y1, z1, fixed_x1, fixed_y1, fixed_z1, x2, y2, z2, fixed_x2, fixed_y2, fixed_z2, ratio) -> r', 'A rope from a over two fixed places to b. ratio 2: b goes up half as far')
fn('constraint_create_gear(hinge_a, hinge_b, ratio) -> r', 'Two hinges turn together. ratio: teeth of the second / teeth of the first')
fn('constraint_create_rack(hinge, slider, ratio) -> r', 'A hinge drives a slider. ratio: degrees per unit')
fn('constraint_create_path(a, b, points:buf, offset:i, count:i, loop:b, turn:i) -> r', 'b stays on a curve that belongs to a (0 = the world): f32 x, y, z and f32 up x, y, z per point. turn: JoltPathTurn')
fn('constraint_destroy(constraint)', 'The bodies stay')
fn('constraint_get(constraint, param:i) -> r', 'JoltConstraintParam value')
fn('constraint_set(constraint, param:i, value)', 'Sets a JoltConstraintParam and wakes the bodies')
fn('constraint_get_axis(constraint, axis:i, param:i) -> r', 'The same for one axis (JoltAxis) of a swing-twist or six-DOF constraint')
fn('constraint_set_axis(constraint, axis:i, param:i, value)', 'Min, Max, Friction, LimitFrequency, LimitDamping, Motor... of one axis. Min = Max = 0 fixes it')
fn('constraint_set_target(constraint, rx, ry, rz)', 'Swing-twist and six-DOF: the rotation of b seen from a that position motors turn to, compared with the start')
fn('constraint_get_position(constraint, which:i) -> JoltVec3', 'Where the anchor on a (0) or b (1) is now')

sec('Characters: an upright capsule that walks, climbs steps, rides on moving ground and pushes things. Moved by itself in every step')
fn('character_create(world, def:JoltCharacterDef) -> r', 'Makes a character')
fn('character_destroy(character)', 'Destroys it')
fn('character_move(character, x, y, z)', 'The speed it wants, until the next call. The part along up only counts with JoltCharacterParam.Fly')
fn('character_jump(character) -> b', 'Jumps now or when it lands within JumpBuffer. true when it leaves the ground now')
fn('character_cut_jump(character, factor)', 'For short hops, when the button is released: multiplies the speed upwards, for example with 0.5')
fn('character_push(character, x, y, z)', 'Adds speed: explosions, jump pads')
fn('character_teleport(character, x, y, z)', 'Puts its feet somewhere else')
fn('character_get(character, param:i) -> r', 'JoltCharacterParam value')
fn('character_set(character, param:i, value)', 'Sets a JoltCharacterParam')
fn('character_get_position(character) -> JoltVec3', 'The feet, between two steps after jolt_world_update')
fn('character_read_contacts(character, buffer:buf, offset:i) -> i', 'What it touches. ' + HITS + '. fraction is 0, distance how far away. Returns how many')

sec('Vehicles: wheels with suspension, engine and gears for a body. The body looks along its +x, and up is the up of the world')
fn('vehicle_create(body, type:i) -> r', 'Makes a vehicle out of a dynamic body. type: JoltVehicle. Then add the wheels')
fn('vehicle_destroy(vehicle)', 'The body stays')
fn('vehicle_add_wheel(vehicle, x, y, z, radius, width) -> i', 'A wheel whose suspension starts at this place of the body. Wheels in front steer, those behind are driven and have the hand brake: change it with\njolt_vehicle_wheel_set. Tracks: the side decides the track. Returns its number')
fn('vehicle_get(vehicle, param:i) -> r', 'JoltVehicleParam value')
fn('vehicle_set(vehicle, param:i, value)', 'Sets a JoltVehicleParam')
fn('vehicle_wheel_get(vehicle, wheel:i, param:i) -> r', 'JoltWheelParam value')
fn('vehicle_wheel_set(vehicle, wheel:i, param:i, value)', 'Sets a JoltWheelParam. wheel -1 = all')
fn('vehicle_drive(vehicle, forward, right, brake, hand_brake)', 'Pedals and wheel until the next call: forward -1 to 1, right -1 to 1, brake and hand_brake 0 to 1. With automatic gears, forward against\nthe way it goes brakes first')
fn('vehicle_write_wheels(vehicle, buffer:buf, offset:i) -> i', 'Matrices of the wheels, 16 f32 each, for a wheel picture whose axle is y, as large as it is (with scale 1). Returns how many')

sec('Ragdolls: bodies and swing-twist constraints made from one description')
fn('ragdoll_def_create() -> r', 'An empty description')
fn('ragdoll_def_create_human(height, mass) -> r', 'A person of 16 parts that stands at the origin, looks along +x, arms down. JoltHuman numbers the parts')
fn('ragdoll_def_add(def, parent:i, shape, x, y, z, rx, ry, rz) -> i', 'A part; parent: number of the part it hangs on, -1 for the first. Returns its number')
fn('ragdoll_def_set(def, part:i, param:i, value)', 'Sets a JoltRagdollParam of a part. part -1 = all')
fn('ragdoll_def_count(def) -> i', 'Number of parts')
fn('ragdoll_def_get_shape(def, part:i) -> r', 'The shape of a part, for its picture')
fn('ragdoll_def_destroy(def)', 'Ragdolls made from it stay')
fn('ragdoll_create(world, def, x, y, z, rx, ry, rz, layer, mask, first_slot:i) -> r', 'Makes the bodies, all with JoltBodyParam.Bullet. first_slot: the matrix of part 0, -1 = none')
fn('ragdoll_destroy(ragdoll)', 'With its bodies')
fn('ragdoll_count(ragdoll) -> i', 'Number of parts')
fn('ragdoll_get_body(ragdoll, part:i) -> r', 'The body of a part, for every jolt_body function')
fn('ragdoll_get_constraint(ragdoll, part:i) -> r', 'The constraint between a part and its parent, 0 for the first')
fn('ragdoll_set_pose(ragdoll, matrices:buf, offset:i, seconds)', 'Puts all parts at these matrices (16 f32 each, in the world). seconds > 0: with the speed they get from where they were this long ago, so that an animation\nturns into a fall without a jump')
fn('ragdoll_follow_pose(ragdoll, matrices:buf, offset:i, strength)', 'The joints pull towards this pose until the next call: 0 = limp, 1 = as strong as JoltRagdollParam.Strength. The first part is not held')
fn('ragdoll_read_pose(ragdoll, buffer:buf, offset:i) -> i', 'The matrices of all parts now, 16 f32 each. Returns how many')
fn('ragdoll_set(ragdoll, param:i, value)', 'Sets a JoltBodyParam of all its bodies')
fn('ragdoll_impulse(ragdoll, x, y, z)', 'A push for all of it, shared by mass')

sec('Soft bodies: cloth, balloons, jelly. A description first, then any number of bodies')
fn('soft_def_create_cloth(columns:i, rows:i, cell) -> r', 'A cloth of columns x rows points, lying flat around the origin. Point number: column + row * columns')
fn('soft_def_create_ball(radius, detail:i) -> r', 'A closed ball, for JoltBodyParam.Pressure. detail 1 to 4')
fn('soft_def_create_cube(width, cells:i) -> r', 'A block of jelly that keeps its volume. cells: 1 to 12 along each side')
fn('soft_def_create_mesh(vertices:buf, offset:i, stride:i, vertex_count:i, indices:buf, index_offset:i, index_count:i, index_type:i) -> r', 'From triangles, as jolt_shape_create_mesh. Points at the same place become one')
fn('soft_def_pin(def, vertex:i, mass)', 'mass 0: this point stays where it is (until jolt_soft_move_vertex). Else how heavy it is compared with the others (1)')
fn('soft_def_set(def, param:i, value)', 'Sets a JoltSoftParam. Not after the first body was made')
fn('soft_def_get(def, param:i) -> r', 'JoltSoftParam value')
fn('soft_def_destroy(def)', 'Bodies made from it stay')
fn('soft_create(world, def, mass, x, y, z, rx, ry, rz) -> r', 'Makes a soft body: a body for jolt_body_get, jolt_body_set, queries and events. Its JoltBodyParam.Type is Soft')
fn('soft_count_vertices(body) -> i', 'Vertices jolt_soft_write_mesh writes')
fn('soft_write_mesh(body, buffer:buf, offset:i) -> i', 'Its picture now, in the world. ' + MESH + '. Returns the vertices')
fn('soft_get_vertex(body, vertex:i) -> JoltVec3', 'Where a point is in the world')
fn('soft_move_vertex(body, vertex:i, x, y, z)', 'Puts a pinned point somewhere else: the hand that holds a flag')
fn('soft_wind(body, x, y, z, seconds)', 'Wind that presses on its faces, units per second. Call it in every step with the length of a step')

sec('Questions. mask: layers that count (-1 = all). ignore: a body, character, vehicle or ragdoll that does not count, or 0. flags: JoltSolid')
fn('raycast(world, x, y, z, dx, dy, dz, mask, ignore, flags:i) -> JoltHit', 'The first thing on the way from (x, y, z) to (x + dx, y + dy, z + dz). undefined = nothing')
fn('raycast_all(world, x, y, z, dx, dy, dz, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'Everything on the way, nearest first. ' + HITS + '. Returns how many; only those that fit are written')
fn('raycast_many(world, rays:buf, rays_offset:i, count:i, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'Many rays in one call: f32 x, y, z, dx, dy, dz each. One record per ray, body 0 = nothing. ' + HITS + '. Returns how many hit')
fn('shapecast(world, shape, x, y, z, rx, ry, rz, dx, dy, dz, mask, ignore, flags:i) -> JoltHit', 'The first thing a moving shape meets. fraction: how far it gets. 0 = it starts inside something, then distance is less than 0: how deep')
fn('shapecast_all(world, shape, x, y, z, rx, ry, rz, dx, dy, dz, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'Everything a moving shape meets, nearest first, once per body. ' + HITS)
fn('overlap(world, shape, x, y, z, rx, ry, rz, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'What a shape touches there, deepest first, once per body. ' + HITS + '. distance is less than 0: how deep. Returns how many')
fn('overlap_sphere(world, x, y, z, radius, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'The same with a ball: for blasts, or to look around')
fn('overlap_box(world, x1, y1, z1, x2, y2, z2, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'Bodies whose box touches this one: quick and rough. Only body and user of the records are set')
fn('overlap_point(world, x, y, z, mask, ignore, flags:i, buffer:buf, offset:i) -> i', 'What a point lies in')

sec('Drawing for debugging: jolt_world_draw uses these')
fn('debug_build(world, flags:i, x, y, z, distance) -> i', 'Collects what lies within distance of a place (distance 0 = all). flags: JoltDebug. Returns the vertices of its triangles')
fn('debug_count_lines() -> i', 'Vertices of the lines')
fn('debug_read_triangles(buffer:buf, offset:i) -> i', '24 bytes per vertex: f32 x, y, z, colour, f32 u, v. The light is in the colour')
fn('debug_read_lines(buffer:buf, offset:i) -> i', 'The same format')

open(os.path.join(EXT, 'spec.gmidl'), 'w', newline='\n').write('\n'.join(o))
os.makedirs(os.path.join(EXT, 'src/core'), exist_ok=True)
open(os.path.join(EXT, 'src/core/jt_params.h'), 'w', newline='\n').write(
    '// Written by tools/make_spec.py: the enums of spec.gmidl for the C++ side\n#pragma once\n\nnamespace gmjolt::e\n{\n' + '\n'.join(hdr) + '\n} // namespace gmjolt::e\n')
print('wrote spec.gmidl:', sum(1 for l in o if l.startswith('function')), 'functions')
