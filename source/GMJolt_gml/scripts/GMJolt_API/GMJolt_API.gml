// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum JoltError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    WrongKind = -6,
    NotSupported = -7,
    Busy = -8,
    LimitReached = -9,
    NoRoom = -10
}

enum JoltKind
{
    None = 0,
    World = 1,
    Shape = 2,
    Body = 3,
    Constraint = 4,
    Character = 5,
    Vehicle = 6,
    Ragdoll = 7,
    RagdollDef = 8,
    SoftDef = 9,
    State = 10
}

enum JoltBody
{
    Static = 0,
    Kinematic = 1,
    Dynamic = 2,
    Soft = 3
}

enum JoltShape
{
    Sphere = 0,
    Box = 1,
    Capsule = 2,
    TaperedCapsule = 3,
    Cylinder = 4,
    TaperedCylinder = 5,
    Plane = 6,
    Hull = 7,
    Mesh = 8,
    HeightField = 9,
    Compound = 10,
    Moved = 11,
    Scaled = 12,
    Centered = 13,
    Empty = 14
}

enum JoltConstraint
{
    Fixed = 0,
    Point = 1,
    Distance = 2,
    Hinge = 3,
    Slider = 4,
    Cone = 5,
    SwingTwist = 6,
    SixDof = 7,
    Pulley = 8,
    Gear = 9,
    Rack = 10,
    Path = 11
}

enum JoltAxis
{
    MoveX = 0,
    MoveY = 1,
    MoveZ = 2,
    TurnX = 3,
    TurnY = 4,
    TurnZ = 5
}

enum JoltMotor
{
    Off = 0,
    Speed = 1,
    Position = 2,
    Both = 3
}

enum JoltEvent
{
    Begin = 0,
    Stay = 1,
    End = 2,
    Break = 3
}

enum JoltEvents
{
    None = 0,
    Touch = 1,
    Stay = 2
}

enum JoltGround
{
    Standing = 0,
    Sliding = 1,
    Touching = 2,
    Air = 3
}

enum JoltVehicle
{
    Wheels = 0,
    Tracks = 1,
    Motorcycle = 2
}

enum JoltDebug
{
    Shapes = 1,
    Wires = 2,
    Bounds = 4,
    Constraints = 8,
    Contacts = 16,
    Axes = 32,
    Velocities = 64,
    Characters = 128,
    Vehicles = 256,
    Static = 512,
    Sensors = 1024,
    Standard = 1929
}

enum JoltIndex
{
    None = 0,
    U16 = 1,
    U32 = 2
}

enum JoltHeights
{
    F32 = 0,
    U16 = 1,
    U8 = 2,
    S16 = 3
}

enum JoltPathTurn
{
    Free = 0,
    AroundPath = 1,
    AroundUp = 2,
    AroundSide = 3,
    Keep = 4,
    Fixed = 5
}

enum JoltSolid
{
    Default = 0,
    Sensors = 1,
    BackFaces = 2,
    NoStatic = 4,
    NoMoving = 8,
    Precise = 16
}

enum JoltHuman
{
    Hips = 0,
    Belly = 1,
    Chest = 2,
    Head = 3,
    UpperArmL = 4,
    LowerArmL = 5,
    HandL = 6,
    UpperArmR = 7,
    LowerArmR = 8,
    HandR = 9,
    UpperLegL = 10,
    LowerLegL = 11,
    FootL = 12,
    UpperLegR = 13,
    LowerLegR = 14,
    FootR = 15,
    Count = 16
}

enum JoltWorldParam
{
    GravityX = 0,
    GravityY = 1,
    GravityZ = 2,
    StepRate = 3,
    MaxSteps = 4,
    SubSteps = 5,
    Alpha = 6,
    Steps = 7,
    Time = 8,
    VelocityIterations = 9,
    PositionIterations = 10,
    Sleeping = 11,
    SleepTime = 12,
    SleepSpeed = 13,
    BounceSpeed = 14,
    Slop = 15,
    UpX = 16,
    UpY = 17,
    UpZ = 18,
    RightHanded = 19,
    Interpolate = 20,
    Bodies = 21,
    MovingBodies = 22,
    MaxBodies = 23,
    Constraints = 24,
    StepMs = 25,
    Threads = 26
}

enum JoltBodyParam
{
    Type = 0,
    User = 1,
    Shape = 2,
    World = 3,
    Slot = 4,
    Layer = 5,
    Mask = 6,
    Group = 7,
    Sensor = 8,
    Events = 9,
    Friction = 10,
    Bounce = 11,
    Mass = 12,
    InertiaScale = 13,
    GravityScale = 14,
    LinearDamping = 15,
    AngularDamping = 16,
    MaxSpeed = 17,
    MaxTurnSpeed = 18,
    Awake = 19,
    AllowSleep = 20,
    Enabled = 21,
    Bullet = 22,
    LockX = 23,
    LockY = 24,
    LockZ = 25,
    LockTurnX = 26,
    LockTurnY = 27,
    LockTurnZ = 28,
    ForceX = 29,
    ForceY = 30,
    ForceZ = 31,
    TorqueX = 32,
    TorqueY = 33,
    TorqueZ = 34,
    SurfaceX = 35,
    SurfaceY = 36,
    SurfaceZ = 37,
    SurfaceTurn = 38,
    InternalEdges = 39,
    Gyroscopic = 40,
    X = 41,
    Y = 42,
    Z = 43,
    CenterX = 44,
    CenterY = 45,
    CenterZ = 46,
    Speed = 47,
    VelocityX = 48,
    VelocityY = 49,
    VelocityZ = 50,
    TurnX = 51,
    TurnY = 52,
    TurnZ = 53,
    ScaleX = 54,
    ScaleY = 55,
    ScaleZ = 56,
    Pressure = 57,
    Iterations = 58,
    VertexRadius = 59
}

enum JoltShapeParam
{
    Type = 0,
    Density = 1,
    Mass = 2,
    Volume = 3,
    Triangles = 4,
    Parts = 5,
    Bytes = 6,
    InnerRadius = 7
}

enum JoltConstraintParam
{
    Type = 0,
    User = 1,
    World = 2,
    BodyA = 3,
    BodyB = 4,
    Enabled = 5,
    Collide = 6,
    Min = 7,
    Max = 8,
    LimitFrequency = 9,
    LimitDamping = 10,
    Friction = 11,
    Motor = 12,
    MotorSpeed = 13,
    MotorTarget = 14,
    MotorFrequency = 15,
    MotorDamping = 16,
    MotorForce = 17,
    Value = 18,
    Force = 19,
    Torque = 20,
    BreakForce = 21,
    BreakTorque = 22,
    Ratio = 23,
    Priority = 24,
    VelocityIterations = 25,
    PositionIterations = 26
}

enum JoltCharacterParam
{
    X = 0,
    Y = 1,
    Z = 2,
    VelocityX = 3,
    VelocityY = 4,
    VelocityZ = 5,
    Speed = 6,
    Ground = 7,
    GroundNormalX = 8,
    GroundNormalY = 9,
    GroundNormalZ = 10,
    GroundBody = 11,
    AirTime = 12,
    Height = 13,
    Radius = 14,
    User = 15,
    Slot = 16,
    World = 17,
    Body = 18,
    Layer = 19,
    Mask = 20,
    Group = 21,
    Events = 22,
    Enabled = 23,
    MaxSlope = 24,
    StepHeight = 25,
    StickDistance = 26,
    Mass = 27,
    Strength = 28,
    GravityScale = 29,
    Acceleration = 30,
    AirAcceleration = 31,
    JumpSpeed = 32,
    CoyoteTime = 33,
    JumpBuffer = 34,
    Jumps = 35,
    MaxFallSpeed = 36,
    Angle = 37,
    Pushable = 38,
    Fly = 39
}

enum JoltVehicleParam
{
    Type = 0,
    Body = 1,
    Wheels = 2,
    User = 3,
    Enabled = 4,
    Torque = 5,
    MinRpm = 6,
    MaxRpm = 7,
    EngineInertia = 8,
    Gears = 9,
    FirstGear = 10,
    LastGear = 11,
    ReverseGear = 12,
    FinalDrive = 13,
    Automatic = 14,
    Gear = 15,
    ShiftUpRpm = 16,
    ShiftDownRpm = 17,
    ClutchStrength = 18,
    LimitedSlip = 19,
    MaxTilt = 20,
    AntiRoll = 21,
    MaxLean = 22,
    LeanStrength = 23,
    LeanDamping = 24,
    Rpm = 25,
    Speed = 26,
    WheelsOnGround = 27,
    CastRadius = 28
}

enum JoltWheelParam
{
    X = 0,
    Y = 1,
    Z = 2,
    Radius = 3,
    Width = 4,
    SuspensionMin = 5,
    SuspensionMax = 6,
    SuspensionFrequency = 7,
    SuspensionDamping = 8,
    MaxSteer = 9,
    Drive = 10,
    Brake = 11,
    HandBrake = 12,
    Grip = 13,
    SideGrip = 14,
    Inertia = 15,
    Slot = 16,
    CasterAngle = 17,
    OnGround = 18,
    GroundBody = 19,
    Rotation = 20,
    Steer = 21,
    Suspension = 22,
    Rpm = 23,
    Slip = 24,
    SideSlip = 25,
    GroundX = 26,
    GroundY = 27,
    GroundZ = 28
}

enum JoltRagdollParam
{
    Mass = 0,
    SwingY = 1,
    SwingZ = 2,
    TwistMin = 3,
    TwistMax = 4,
    AnchorX = 5,
    AnchorY = 6,
    AnchorZ = 7,
    AxisX = 8,
    AxisY = 9,
    AxisZ = 10,
    Friction = 11,
    Strength = 12,
    Slot = 13
}

enum JoltSoftParam
{
    Stretch = 0,
    Shear = 1,
    Bend = 2,
    KeepVolume = 3,
    LongRange = 4,
    Vertices = 5,
    Triangles = 6
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.JoltWorldDef}
 */
function JoltWorldDef() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3241392361;

    self.gravity_x = undefined;
    self.gravity_y = undefined;
    self.gravity_z = undefined;
    self.max_bodies = undefined;
    self.step_rate = undefined;
    self.max_contacts = undefined;

}

/**
 * @returns {Struct.JoltBodyDef}
 */
function JoltBodyDef() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2418673769;

    self.shape = undefined;
    self.type = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.rx = undefined;
    self.ry = undefined;
    self.rz = undefined;
    self.qx = undefined;
    self.qy = undefined;
    self.qz = undefined;
    self.qw = undefined;
    self.velocity_x = undefined;
    self.velocity_y = undefined;
    self.velocity_z = undefined;
    self.turn_x = undefined;
    self.turn_y = undefined;
    self.turn_z = undefined;
    self.user = undefined;
    self.slot = undefined;
    self.layer = undefined;
    self.mask = undefined;
    self.group = undefined;
    self.sensor = undefined;
    self.events = undefined;
    self.friction = undefined;
    self.bounce = undefined;
    self.mass = undefined;
    self.gravity_scale = undefined;
    self.linear_damping = undefined;
    self.angular_damping = undefined;
    self.bullet = undefined;
    self.allow_sleep = undefined;
    self.asleep = undefined;
    self.internal_edges = undefined;

}

/**
 * @returns {Struct.JoltCharacterDef}
 */
function JoltCharacterDef() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2842285312;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.height = undefined;
    self.radius = undefined;
    self.user = undefined;
    self.slot = undefined;
    self.layer = undefined;
    self.mask = undefined;
    self.group = undefined;
    self.max_slope = undefined;
    self.step_height = undefined;
    self.mass = undefined;
    self.strength = undefined;
    self.jump_speed = undefined;
    self.acceleration = undefined;
    self.air_acceleration = undefined;
    self.gravity_scale = undefined;
    self.jumps = undefined;

}

/**
 * @returns {Struct.JoltVec3}
 */
function JoltVec3() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3140536733;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;

}

/**
 * @returns {Struct.JoltTransform}
 */
function JoltTransform() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1251371366;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.rx = undefined;
    self.ry = undefined;
    self.rz = undefined;
    self.qx = undefined;
    self.qy = undefined;
    self.qz = undefined;
    self.qw = undefined;

}

/**
 * @returns {Struct.JoltBounds}
 */
function JoltBounds() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 482427695;

    self.x1 = undefined;
    self.y1 = undefined;
    self.z1 = undefined;
    self.x2 = undefined;
    self.y2 = undefined;
    self.z2 = undefined;

}

/**
 * @returns {Struct.JoltHit}
 */
function JoltHit() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3941979407;

    self.body = undefined;
    self.user = undefined;
    self.fraction = undefined;
    self.distance = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.nx = undefined;
    self.ny = undefined;
    self.nz = undefined;
    self.part = undefined;
    self.triangle = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __JoltWorldDef_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltWorldDef} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltWorldDef_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: gravity_x, type: optional<Float64>
        if (is_undefined(self.gravity_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gravity_x)) show_error($"{_where} :: self.gravity_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.gravity_x);
        }

        // field: gravity_y, type: optional<Float64>
        if (is_undefined(self.gravity_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gravity_y)) show_error($"{_where} :: self.gravity_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.gravity_y);
        }

        // field: gravity_z, type: optional<Float64>
        if (is_undefined(self.gravity_z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gravity_z)) show_error($"{_where} :: self.gravity_z expected number", true);
            buffer_write(_buffer, buffer_f64, self.gravity_z);
        }

        // field: max_bodies, type: optional<Float64>
        if (is_undefined(self.max_bodies))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_bodies)) show_error($"{_where} :: self.max_bodies expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_bodies);
        }

        // field: step_rate, type: optional<Float64>
        if (is_undefined(self.step_rate))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.step_rate)) show_error($"{_where} :: self.step_rate expected number", true);
            buffer_write(_buffer, buffer_f64, self.step_rate);
        }

        // field: max_contacts, type: optional<Float64>
        if (is_undefined(self.max_contacts))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_contacts)) show_error($"{_where} :: self.max_contacts expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_contacts);
        }

    }
}

/**
 * @func __JoltWorldDef_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltWorldDef}
 * @ignore
 */
function __JoltWorldDef_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltWorldDef();
    with (_inst)
    {
        // field: gravity_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gravity_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gravity_x = undefined;
        }

        // field: gravity_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gravity_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gravity_y = undefined;
        }

        // field: gravity_z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gravity_z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gravity_z = undefined;
        }

        // field: max_bodies, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_bodies = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_bodies = undefined;
        }

        // field: step_rate, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.step_rate = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.step_rate = undefined;
        }

        // field: max_contacts, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_contacts = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_contacts = undefined;
        }

    }

    return _inst;
}

/**
 * @func __JoltBodyDef_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltBodyDef} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltBodyDef_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: shape, type: optional<Float64>
        if (is_undefined(self.shape))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.shape)) show_error($"{_where} :: self.shape expected number", true);
            buffer_write(_buffer, buffer_f64, self.shape);
        }

        // field: type, type: optional<Float64>
        if (is_undefined(self.type))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
            buffer_write(_buffer, buffer_f64, self.type);
        }

        // field: x, type: optional<Float64>
        if (is_undefined(self.x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
            buffer_write(_buffer, buffer_f64, self.x);
        }

        // field: y, type: optional<Float64>
        if (is_undefined(self.y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
            buffer_write(_buffer, buffer_f64, self.y);
        }

        // field: z, type: optional<Float64>
        if (is_undefined(self.z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
            buffer_write(_buffer, buffer_f64, self.z);
        }

        // field: rx, type: optional<Float64>
        if (is_undefined(self.rx))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rx)) show_error($"{_where} :: self.rx expected number", true);
            buffer_write(_buffer, buffer_f64, self.rx);
        }

        // field: ry, type: optional<Float64>
        if (is_undefined(self.ry))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.ry)) show_error($"{_where} :: self.ry expected number", true);
            buffer_write(_buffer, buffer_f64, self.ry);
        }

        // field: rz, type: optional<Float64>
        if (is_undefined(self.rz))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rz)) show_error($"{_where} :: self.rz expected number", true);
            buffer_write(_buffer, buffer_f64, self.rz);
        }

        // field: qx, type: optional<Float64>
        if (is_undefined(self.qx))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.qx)) show_error($"{_where} :: self.qx expected number", true);
            buffer_write(_buffer, buffer_f64, self.qx);
        }

        // field: qy, type: optional<Float64>
        if (is_undefined(self.qy))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.qy)) show_error($"{_where} :: self.qy expected number", true);
            buffer_write(_buffer, buffer_f64, self.qy);
        }

        // field: qz, type: optional<Float64>
        if (is_undefined(self.qz))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.qz)) show_error($"{_where} :: self.qz expected number", true);
            buffer_write(_buffer, buffer_f64, self.qz);
        }

        // field: qw, type: optional<Float64>
        if (is_undefined(self.qw))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.qw)) show_error($"{_where} :: self.qw expected number", true);
            buffer_write(_buffer, buffer_f64, self.qw);
        }

        // field: velocity_x, type: optional<Float64>
        if (is_undefined(self.velocity_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.velocity_x)) show_error($"{_where} :: self.velocity_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.velocity_x);
        }

        // field: velocity_y, type: optional<Float64>
        if (is_undefined(self.velocity_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.velocity_y)) show_error($"{_where} :: self.velocity_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.velocity_y);
        }

        // field: velocity_z, type: optional<Float64>
        if (is_undefined(self.velocity_z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.velocity_z)) show_error($"{_where} :: self.velocity_z expected number", true);
            buffer_write(_buffer, buffer_f64, self.velocity_z);
        }

        // field: turn_x, type: optional<Float64>
        if (is_undefined(self.turn_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.turn_x)) show_error($"{_where} :: self.turn_x expected number", true);
            buffer_write(_buffer, buffer_f64, self.turn_x);
        }

        // field: turn_y, type: optional<Float64>
        if (is_undefined(self.turn_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.turn_y)) show_error($"{_where} :: self.turn_y expected number", true);
            buffer_write(_buffer, buffer_f64, self.turn_y);
        }

        // field: turn_z, type: optional<Float64>
        if (is_undefined(self.turn_z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.turn_z)) show_error($"{_where} :: self.turn_z expected number", true);
            buffer_write(_buffer, buffer_f64, self.turn_z);
        }

        // field: user, type: optional<Float64>
        if (is_undefined(self.user))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.user)) show_error($"{_where} :: self.user expected number", true);
            buffer_write(_buffer, buffer_f64, self.user);
        }

        // field: slot, type: optional<Float64>
        if (is_undefined(self.slot))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slot)) show_error($"{_where} :: self.slot expected number", true);
            buffer_write(_buffer, buffer_f64, self.slot);
        }

        // field: layer, type: optional<Float64>
        if (is_undefined(self.layer))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.layer)) show_error($"{_where} :: self.layer expected number", true);
            buffer_write(_buffer, buffer_f64, self.layer);
        }

        // field: mask, type: optional<Float64>
        if (is_undefined(self.mask))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mask)) show_error($"{_where} :: self.mask expected number", true);
            buffer_write(_buffer, buffer_f64, self.mask);
        }

        // field: group, type: optional<Float64>
        if (is_undefined(self.group))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.group)) show_error($"{_where} :: self.group expected number", true);
            buffer_write(_buffer, buffer_f64, self.group);
        }

        // field: sensor, type: optional<Bool>
        if (is_undefined(self.sensor))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.sensor)) show_error($"{_where} :: self.sensor expected bool", true);
            buffer_write(_buffer, buffer_bool, self.sensor);
        }

        // field: events, type: optional<Float64>
        if (is_undefined(self.events))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.events)) show_error($"{_where} :: self.events expected number", true);
            buffer_write(_buffer, buffer_f64, self.events);
        }

        // field: friction, type: optional<Float64>
        if (is_undefined(self.friction))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.friction)) show_error($"{_where} :: self.friction expected number", true);
            buffer_write(_buffer, buffer_f64, self.friction);
        }

        // field: bounce, type: optional<Float64>
        if (is_undefined(self.bounce))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.bounce)) show_error($"{_where} :: self.bounce expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounce);
        }

        // field: mass, type: optional<Float64>
        if (is_undefined(self.mass))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mass)) show_error($"{_where} :: self.mass expected number", true);
            buffer_write(_buffer, buffer_f64, self.mass);
        }

        // field: gravity_scale, type: optional<Float64>
        if (is_undefined(self.gravity_scale))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gravity_scale)) show_error($"{_where} :: self.gravity_scale expected number", true);
            buffer_write(_buffer, buffer_f64, self.gravity_scale);
        }

        // field: linear_damping, type: optional<Float64>
        if (is_undefined(self.linear_damping))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.linear_damping)) show_error($"{_where} :: self.linear_damping expected number", true);
            buffer_write(_buffer, buffer_f64, self.linear_damping);
        }

        // field: angular_damping, type: optional<Float64>
        if (is_undefined(self.angular_damping))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.angular_damping)) show_error($"{_where} :: self.angular_damping expected number", true);
            buffer_write(_buffer, buffer_f64, self.angular_damping);
        }

        // field: bullet, type: optional<Bool>
        if (is_undefined(self.bullet))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.bullet)) show_error($"{_where} :: self.bullet expected bool", true);
            buffer_write(_buffer, buffer_bool, self.bullet);
        }

        // field: allow_sleep, type: optional<Bool>
        if (is_undefined(self.allow_sleep))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.allow_sleep)) show_error($"{_where} :: self.allow_sleep expected bool", true);
            buffer_write(_buffer, buffer_bool, self.allow_sleep);
        }

        // field: asleep, type: optional<Bool>
        if (is_undefined(self.asleep))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.asleep)) show_error($"{_where} :: self.asleep expected bool", true);
            buffer_write(_buffer, buffer_bool, self.asleep);
        }

        // field: internal_edges, type: optional<Bool>
        if (is_undefined(self.internal_edges))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.internal_edges)) show_error($"{_where} :: self.internal_edges expected bool", true);
            buffer_write(_buffer, buffer_bool, self.internal_edges);
        }

    }
}

/**
 * @func __JoltBodyDef_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltBodyDef}
 * @ignore
 */
function __JoltBodyDef_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltBodyDef();
    with (_inst)
    {
        // field: shape, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.shape = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.shape = undefined;
        }

        // field: type, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.type = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.type = undefined;
        }

        // field: x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.x = undefined;
        }

        // field: y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.y = undefined;
        }

        // field: z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.z = undefined;
        }

        // field: rx, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rx = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.rx = undefined;
        }

        // field: ry, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.ry = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.ry = undefined;
        }

        // field: rz, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rz = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.rz = undefined;
        }

        // field: qx, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.qx = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.qx = undefined;
        }

        // field: qy, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.qy = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.qy = undefined;
        }

        // field: qz, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.qz = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.qz = undefined;
        }

        // field: qw, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.qw = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.qw = undefined;
        }

        // field: velocity_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.velocity_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.velocity_x = undefined;
        }

        // field: velocity_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.velocity_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.velocity_y = undefined;
        }

        // field: velocity_z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.velocity_z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.velocity_z = undefined;
        }

        // field: turn_x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.turn_x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.turn_x = undefined;
        }

        // field: turn_y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.turn_y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.turn_y = undefined;
        }

        // field: turn_z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.turn_z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.turn_z = undefined;
        }

        // field: user, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.user = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.user = undefined;
        }

        // field: slot, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slot = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slot = undefined;
        }

        // field: layer, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.layer = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.layer = undefined;
        }

        // field: mask, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mask = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mask = undefined;
        }

        // field: group, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.group = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.group = undefined;
        }

        // field: sensor, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.sensor = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.sensor = undefined;
        }

        // field: events, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.events = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.events = undefined;
        }

        // field: friction, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.friction = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.friction = undefined;
        }

        // field: bounce, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bounce = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.bounce = undefined;
        }

        // field: mass, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mass = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mass = undefined;
        }

        // field: gravity_scale, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gravity_scale = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gravity_scale = undefined;
        }

        // field: linear_damping, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.linear_damping = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.linear_damping = undefined;
        }

        // field: angular_damping, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.angular_damping = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.angular_damping = undefined;
        }

        // field: bullet, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.bullet = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.bullet = undefined;
        }

        // field: allow_sleep, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.allow_sleep = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.allow_sleep = undefined;
        }

        // field: asleep, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.asleep = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.asleep = undefined;
        }

        // field: internal_edges, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.internal_edges = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.internal_edges = undefined;
        }

    }

    return _inst;
}

/**
 * @func __JoltCharacterDef_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltCharacterDef} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltCharacterDef_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: optional<Float64>
        if (is_undefined(self.x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
            buffer_write(_buffer, buffer_f64, self.x);
        }

        // field: y, type: optional<Float64>
        if (is_undefined(self.y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
            buffer_write(_buffer, buffer_f64, self.y);
        }

        // field: z, type: optional<Float64>
        if (is_undefined(self.z))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
            buffer_write(_buffer, buffer_f64, self.z);
        }

        // field: height, type: optional<Float64>
        if (is_undefined(self.height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
            buffer_write(_buffer, buffer_f64, self.height);
        }

        // field: radius, type: optional<Float64>
        if (is_undefined(self.radius))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.radius)) show_error($"{_where} :: self.radius expected number", true);
            buffer_write(_buffer, buffer_f64, self.radius);
        }

        // field: user, type: optional<Float64>
        if (is_undefined(self.user))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.user)) show_error($"{_where} :: self.user expected number", true);
            buffer_write(_buffer, buffer_f64, self.user);
        }

        // field: slot, type: optional<Float64>
        if (is_undefined(self.slot))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.slot)) show_error($"{_where} :: self.slot expected number", true);
            buffer_write(_buffer, buffer_f64, self.slot);
        }

        // field: layer, type: optional<Float64>
        if (is_undefined(self.layer))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.layer)) show_error($"{_where} :: self.layer expected number", true);
            buffer_write(_buffer, buffer_f64, self.layer);
        }

        // field: mask, type: optional<Float64>
        if (is_undefined(self.mask))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mask)) show_error($"{_where} :: self.mask expected number", true);
            buffer_write(_buffer, buffer_f64, self.mask);
        }

        // field: group, type: optional<Float64>
        if (is_undefined(self.group))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.group)) show_error($"{_where} :: self.group expected number", true);
            buffer_write(_buffer, buffer_f64, self.group);
        }

        // field: max_slope, type: optional<Float64>
        if (is_undefined(self.max_slope))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_slope)) show_error($"{_where} :: self.max_slope expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_slope);
        }

        // field: step_height, type: optional<Float64>
        if (is_undefined(self.step_height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.step_height)) show_error($"{_where} :: self.step_height expected number", true);
            buffer_write(_buffer, buffer_f64, self.step_height);
        }

        // field: mass, type: optional<Float64>
        if (is_undefined(self.mass))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mass)) show_error($"{_where} :: self.mass expected number", true);
            buffer_write(_buffer, buffer_f64, self.mass);
        }

        // field: strength, type: optional<Float64>
        if (is_undefined(self.strength))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.strength)) show_error($"{_where} :: self.strength expected number", true);
            buffer_write(_buffer, buffer_f64, self.strength);
        }

        // field: jump_speed, type: optional<Float64>
        if (is_undefined(self.jump_speed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.jump_speed)) show_error($"{_where} :: self.jump_speed expected number", true);
            buffer_write(_buffer, buffer_f64, self.jump_speed);
        }

        // field: acceleration, type: optional<Float64>
        if (is_undefined(self.acceleration))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.acceleration)) show_error($"{_where} :: self.acceleration expected number", true);
            buffer_write(_buffer, buffer_f64, self.acceleration);
        }

        // field: air_acceleration, type: optional<Float64>
        if (is_undefined(self.air_acceleration))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.air_acceleration)) show_error($"{_where} :: self.air_acceleration expected number", true);
            buffer_write(_buffer, buffer_f64, self.air_acceleration);
        }

        // field: gravity_scale, type: optional<Float64>
        if (is_undefined(self.gravity_scale))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gravity_scale)) show_error($"{_where} :: self.gravity_scale expected number", true);
            buffer_write(_buffer, buffer_f64, self.gravity_scale);
        }

        // field: jumps, type: optional<Float64>
        if (is_undefined(self.jumps))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.jumps)) show_error($"{_where} :: self.jumps expected number", true);
            buffer_write(_buffer, buffer_f64, self.jumps);
        }

    }
}

/**
 * @func __JoltCharacterDef_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltCharacterDef}
 * @ignore
 */
function __JoltCharacterDef_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltCharacterDef();
    with (_inst)
    {
        // field: x, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.x = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.x = undefined;
        }

        // field: y, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.y = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.y = undefined;
        }

        // field: z, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.z = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.z = undefined;
        }

        // field: height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.height = undefined;
        }

        // field: radius, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.radius = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.radius = undefined;
        }

        // field: user, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.user = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.user = undefined;
        }

        // field: slot, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.slot = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.slot = undefined;
        }

        // field: layer, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.layer = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.layer = undefined;
        }

        // field: mask, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mask = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mask = undefined;
        }

        // field: group, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.group = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.group = undefined;
        }

        // field: max_slope, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_slope = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_slope = undefined;
        }

        // field: step_height, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.step_height = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.step_height = undefined;
        }

        // field: mass, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mass = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.mass = undefined;
        }

        // field: strength, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.strength = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.strength = undefined;
        }

        // field: jump_speed, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.jump_speed = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.jump_speed = undefined;
        }

        // field: acceleration, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.acceleration = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.acceleration = undefined;
        }

        // field: air_acceleration, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.air_acceleration = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.air_acceleration = undefined;
        }

        // field: gravity_scale, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gravity_scale = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.gravity_scale = undefined;
        }

        // field: jumps, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.jumps = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.jumps = undefined;
        }

    }

    return _inst;
}

/**
 * @func __JoltVec3_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltVec3} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltVec3_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

    }
}

/**
 * @func __JoltVec3_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltVec3}
 * @ignore
 */
function __JoltVec3_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltVec3();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __JoltTransform_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltTransform} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltTransform_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: rx, type: Float64
        if (!is_numeric(self.rx)) show_error($"{_where} :: self.rx expected number", true);
        buffer_write(_buffer, buffer_f64, self.rx);

        // field: ry, type: Float64
        if (!is_numeric(self.ry)) show_error($"{_where} :: self.ry expected number", true);
        buffer_write(_buffer, buffer_f64, self.ry);

        // field: rz, type: Float64
        if (!is_numeric(self.rz)) show_error($"{_where} :: self.rz expected number", true);
        buffer_write(_buffer, buffer_f64, self.rz);

        // field: qx, type: Float64
        if (!is_numeric(self.qx)) show_error($"{_where} :: self.qx expected number", true);
        buffer_write(_buffer, buffer_f64, self.qx);

        // field: qy, type: Float64
        if (!is_numeric(self.qy)) show_error($"{_where} :: self.qy expected number", true);
        buffer_write(_buffer, buffer_f64, self.qy);

        // field: qz, type: Float64
        if (!is_numeric(self.qz)) show_error($"{_where} :: self.qz expected number", true);
        buffer_write(_buffer, buffer_f64, self.qz);

        // field: qw, type: Float64
        if (!is_numeric(self.qw)) show_error($"{_where} :: self.qw expected number", true);
        buffer_write(_buffer, buffer_f64, self.qw);

    }
}

/**
 * @func __JoltTransform_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltTransform}
 * @ignore
 */
function __JoltTransform_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltTransform();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: rx, type: Float64
        self.rx = buffer_read(_buffer, buffer_f64);

        // field: ry, type: Float64
        self.ry = buffer_read(_buffer, buffer_f64);

        // field: rz, type: Float64
        self.rz = buffer_read(_buffer, buffer_f64);

        // field: qx, type: Float64
        self.qx = buffer_read(_buffer, buffer_f64);

        // field: qy, type: Float64
        self.qy = buffer_read(_buffer, buffer_f64);

        // field: qz, type: Float64
        self.qz = buffer_read(_buffer, buffer_f64);

        // field: qw, type: Float64
        self.qw = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __JoltBounds_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltBounds} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltBounds_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x1, type: Float64
        if (!is_numeric(self.x1)) show_error($"{_where} :: self.x1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x1);

        // field: y1, type: Float64
        if (!is_numeric(self.y1)) show_error($"{_where} :: self.y1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y1);

        // field: z1, type: Float64
        if (!is_numeric(self.z1)) show_error($"{_where} :: self.z1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.z1);

        // field: x2, type: Float64
        if (!is_numeric(self.x2)) show_error($"{_where} :: self.x2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x2);

        // field: y2, type: Float64
        if (!is_numeric(self.y2)) show_error($"{_where} :: self.y2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y2);

        // field: z2, type: Float64
        if (!is_numeric(self.z2)) show_error($"{_where} :: self.z2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.z2);

    }
}

/**
 * @func __JoltBounds_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltBounds}
 * @ignore
 */
function __JoltBounds_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltBounds();
    with (_inst)
    {
        // field: x1, type: Float64
        self.x1 = buffer_read(_buffer, buffer_f64);

        // field: y1, type: Float64
        self.y1 = buffer_read(_buffer, buffer_f64);

        // field: z1, type: Float64
        self.z1 = buffer_read(_buffer, buffer_f64);

        // field: x2, type: Float64
        self.x2 = buffer_read(_buffer, buffer_f64);

        // field: y2, type: Float64
        self.y2 = buffer_read(_buffer, buffer_f64);

        // field: z2, type: Float64
        self.z2 = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __JoltHit_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.JoltHit} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __JoltHit_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: body, type: Float64
        if (!is_numeric(self.body)) show_error($"{_where} :: self.body expected number", true);
        buffer_write(_buffer, buffer_f64, self.body);

        // field: user, type: Float64
        if (!is_numeric(self.user)) show_error($"{_where} :: self.user expected number", true);
        buffer_write(_buffer, buffer_f64, self.user);

        // field: fraction, type: Float64
        if (!is_numeric(self.fraction)) show_error($"{_where} :: self.fraction expected number", true);
        buffer_write(_buffer, buffer_f64, self.fraction);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: nx, type: Float64
        if (!is_numeric(self.nx)) show_error($"{_where} :: self.nx expected number", true);
        buffer_write(_buffer, buffer_f64, self.nx);

        // field: ny, type: Float64
        if (!is_numeric(self.ny)) show_error($"{_where} :: self.ny expected number", true);
        buffer_write(_buffer, buffer_f64, self.ny);

        // field: nz, type: Float64
        if (!is_numeric(self.nz)) show_error($"{_where} :: self.nz expected number", true);
        buffer_write(_buffer, buffer_f64, self.nz);

        // field: part, type: Float64
        if (!is_numeric(self.part)) show_error($"{_where} :: self.part expected number", true);
        buffer_write(_buffer, buffer_f64, self.part);

        // field: triangle, type: Float64
        if (!is_numeric(self.triangle)) show_error($"{_where} :: self.triangle expected number", true);
        buffer_write(_buffer, buffer_f64, self.triangle);

    }
}

/**
 * @func __JoltHit_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.JoltHit}
 * @ignore
 */
function __JoltHit_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new JoltHit();
    with (_inst)
    {
        // field: body, type: Float64
        self.body = buffer_read(_buffer, buffer_f64);

        // field: user, type: Float64
        self.user = buffer_read(_buffer, buffer_f64);

        // field: fraction, type: Float64
        self.fraction = buffer_read(_buffer, buffer_f64);

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: nx, type: Float64
        self.nx = buffer_read(_buffer, buffer_f64);

        // field: ny, type: Float64
        self.ny = buffer_read(_buffer, buffer_f64);

        // field: nz, type: Float64
        self.nz = buffer_read(_buffer, buffer_f64);

        // field: part, type: Float64
        self.part = buffer_read(_buffer, buffer_f64);

        // field: triangle, type: Float64
        self.triangle = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function jolt_get_version (no wrapper is required)


// Skipping function jolt_last_error_code (no wrapper is required)


// Skipping function jolt_last_error (no wrapper is required)


// Skipping function jolt_is_valid (no wrapper is required)


// Skipping function jolt_handle_kind (no wrapper is required)


// Skipping function jolt_destroy_all (no wrapper is required)


// Skipping function jolt_set_units (no wrapper is required)


// Skipping function jolt_get_units (no wrapper is required)


// Skipping function jolt_set_threads (no wrapper is required)


// Skipping function jolt_get_threads (no wrapper is required)


// Skipping function jolt_world_create (no wrapper is required)


/**
 * @param {Struct.JoltWorldDef} _def
 * @returns {Real}
 */
function jolt_world_create_def(_def)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _def, type: struct JoltWorldDef
    if (!is_instanceof(_def, JoltWorldDef)) _def = __jolt_def(_def, new JoltWorldDef(), _GMFUNCTION_);
    __JoltWorldDef_encode(_def, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __jolt_world_create_def(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_world_destroy (no wrapper is required)


// Skipping function jolt_world_get (no wrapper is required)


// Skipping function jolt_world_set (no wrapper is required)


// Skipping function jolt_world_update (no wrapper is required)


// Skipping function jolt_world_update_begin (no wrapper is required)


// Skipping function jolt_world_update_step (no wrapper is required)


// Skipping function jolt_world_step (no wrapper is required)


// Skipping function jolt_world_optimize (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _stride
 * @param {Bool} _all
 * @returns {Real}
 */
function jolt_world_write_matrices(_world, _buffer, _offset, _stride, _all)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _all, type: Bool
    if (!is_bool(_all)) show_error($"{_GMFUNCTION_} :: _all expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _all);

    var __return_value__ = __jolt_world_write_matrices(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_world_count_moved (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_world_read_moved(_world, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_world_read_moved(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Function} _callback
 * @returns {Real}
 */
function jolt_world_on_contact(_world, _callback)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMJolt_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __jolt_world_on_contact(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_world_count_events (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_world_read_events(_world, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_world_read_events(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_world_wake (no wrapper is required)


// Skipping function jolt_world_explode (no wrapper is required)


// Skipping function jolt_world_hash (no wrapper is required)


/**
 * @param {Real} _world
 * @returns {Struct.JoltBounds}
 */
function jolt_world_get_bounds(_world)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_world_get_bounds(_world, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function jolt_world_save (no wrapper is required)


// Skipping function jolt_world_restore (no wrapper is required)


// Skipping function jolt_state_destroy (no wrapper is required)


// Skipping function jolt_state_count_bytes (no wrapper is required)


/**
 * @param {Real} _state
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_state_write(_state, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _state, type: Float64
    if (!is_numeric(_state)) show_error($"{_GMFUNCTION_} :: _state expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _state);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_state_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function jolt_state_read(_world, _buffer, _offset, _size)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __jolt_state_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_shape_create_box (no wrapper is required)


// Skipping function jolt_shape_create_sphere (no wrapper is required)


// Skipping function jolt_shape_create_capsule (no wrapper is required)


// Skipping function jolt_shape_create_tapered_capsule (no wrapper is required)


// Skipping function jolt_shape_create_cylinder (no wrapper is required)


// Skipping function jolt_shape_create_tapered_cylinder (no wrapper is required)


// Skipping function jolt_shape_create_plane (no wrapper is required)


/**
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @param {Real} _stride
 * @param {Real} _count
 * @returns {Real}
 */
function jolt_shape_create_hull(_vertices, _offset, _stride, _count)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __jolt_shape_create_hull(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @param {Real} _stride
 * @param {Real} _vertex_count
 * @param {Id.Buffer} _indices
 * @param {Real} _index_offset
 * @param {Real} _index_count
 * @param {Real} _index_type
 * @returns {Real}
 */
function jolt_shape_create_mesh(_vertices, _offset, _stride, _vertex_count, _indices, _index_offset, _index_count, _index_type)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _vertex_count, type: Int32
    if (!is_numeric(_vertex_count)) show_error($"{_GMFUNCTION_} :: _vertex_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_count);

    // param: _indices, type: Buffer
    if (!buffer_exists(_indices)) show_error($"{_GMFUNCTION_} :: _indices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_indices), buffer_get_size(_indices));

    // param: _index_offset, type: Int32
    if (!is_numeric(_index_offset)) show_error($"{_GMFUNCTION_} :: _index_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_offset);

    // param: _index_count, type: Int32
    if (!is_numeric(_index_count)) show_error($"{_GMFUNCTION_} :: _index_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_count);

    // param: _index_type, type: Int32
    if (!is_numeric(_index_type)) show_error($"{_GMFUNCTION_} :: _index_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_type);

    var __return_value__ = __jolt_shape_create_mesh(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _heights
 * @param {Real} _offset
 * @param {Real} _type
 * @param {Real} _columns
 * @param {Real} _rows
 * @param {Real} _cell
 * @param {Real} _z_scale
 * @param {Real} _hole
 * @returns {Real}
 */
function jolt_shape_create_heightfield(_heights, _offset, _type, _columns, _rows, _cell, _z_scale, _hole)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _heights, type: Buffer
    if (!buffer_exists(_heights)) show_error($"{_GMFUNCTION_} :: _heights expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_heights), buffer_get_size(_heights));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _type, type: Int32
    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    // param: _columns, type: Int32
    if (!is_numeric(_columns)) show_error($"{_GMFUNCTION_} :: _columns expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _columns);

    // param: _rows, type: Int32
    if (!is_numeric(_rows)) show_error($"{_GMFUNCTION_} :: _rows expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rows);

    // param: _cell, type: Float64
    if (!is_numeric(_cell)) show_error($"{_GMFUNCTION_} :: _cell expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cell);

    // param: _z_scale, type: Float64
    if (!is_numeric(_z_scale)) show_error($"{_GMFUNCTION_} :: _z_scale expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z_scale);

    // param: _hole, type: Float64
    if (!is_numeric(_hole)) show_error($"{_GMFUNCTION_} :: _hole expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _hole);

    var __return_value__ = __jolt_shape_create_heightfield(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _blocks
 * @param {Real} _offset
 * @param {Real} _type
 * @param {Real} _width
 * @param {Real} _length
 * @param {Real} _height
 * @param {Real} _border
 * @param {Real} _cell
 * @param {Id.Buffer} _solid
 * @param {Real} _solid_count
 * @returns {Real}
 */
function jolt_shape_create_blocks(_blocks, _offset, _type, _width, _length, _height, _border, _cell, _solid, _solid_count)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _blocks, type: Buffer
    if (!buffer_exists(_blocks)) show_error($"{_GMFUNCTION_} :: _blocks expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_blocks), buffer_get_size(_blocks));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _type, type: Int32
    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _length, type: Int32
    if (!is_numeric(_length)) show_error($"{_GMFUNCTION_} :: _length expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _length);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _border, type: Int32
    if (!is_numeric(_border)) show_error($"{_GMFUNCTION_} :: _border expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _border);

    // param: _cell, type: Float64
    if (!is_numeric(_cell)) show_error($"{_GMFUNCTION_} :: _cell expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cell);

    // param: _solid, type: Buffer
    if (!buffer_exists(_solid)) show_error($"{_GMFUNCTION_} :: _solid expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_solid), buffer_get_size(_solid));

    // param: _solid_count, type: Int32
    if (!is_numeric(_solid_count)) show_error($"{_GMFUNCTION_} :: _solid_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _solid_count);

    var __return_value__ = __jolt_shape_create_blocks(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _shape
 * @param {Real} _column
 * @param {Real} _row
 * @param {Real} _columns
 * @param {Real} _rows
 * @param {Id.Buffer} _heights
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_shape_heightfield_set(_shape, _column, _row, _columns, _rows, _heights, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _column, type: Int32
    if (!is_numeric(_column)) show_error($"{_GMFUNCTION_} :: _column expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _column);

    // param: _row, type: Int32
    if (!is_numeric(_row)) show_error($"{_GMFUNCTION_} :: _row expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _row);

    // param: _columns, type: Int32
    if (!is_numeric(_columns)) show_error($"{_GMFUNCTION_} :: _columns expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _columns);

    // param: _rows, type: Int32
    if (!is_numeric(_rows)) show_error($"{_GMFUNCTION_} :: _rows expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rows);

    // param: _heights, type: Buffer
    if (!buffer_exists(_heights)) show_error($"{_GMFUNCTION_} :: _heights expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_heights), buffer_get_size(_heights));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_shape_heightfield_set(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_shape_heightfield_get (no wrapper is required)


// Skipping function jolt_shape_create_compound (no wrapper is required)


// Skipping function jolt_shape_compound_add (no wrapper is required)


// Skipping function jolt_shape_create_moved (no wrapper is required)


// Skipping function jolt_shape_create_scaled (no wrapper is required)


// Skipping function jolt_shape_create_centered (no wrapper is required)


// Skipping function jolt_shape_destroy (no wrapper is required)


// Skipping function jolt_shape_get (no wrapper is required)


// Skipping function jolt_shape_set (no wrapper is required)


/**
 * @param {Real} _shape
 * @returns {Struct.JoltBounds}
 */
function jolt_shape_get_bounds(_shape)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_shape_get_bounds(_shape, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function jolt_shape_count_bytes (no wrapper is required)


/**
 * @param {Real} _shape
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_shape_write(_shape, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_shape_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function jolt_shape_read(_buffer, _offset, _size)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __jolt_shape_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_shape_count_vertices (no wrapper is required)


/**
 * @param {Real} _shape
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_shape_write_mesh(_shape, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_shape_write_mesh(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_body_create (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Struct.JoltBodyDef} _def
 * @returns {Real}
 */
function jolt_body_create_def(_world, _def)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _def, type: struct JoltBodyDef
    if (!is_instanceof(_def, JoltBodyDef)) _def = __jolt_def(_def, new JoltBodyDef(), _GMFUNCTION_);
    __JoltBodyDef_encode(_def, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __jolt_body_create_def(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _shape
 * @param {Real} _type
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Real} _first_slot
 * @param {Id.Buffer} _handles
 * @param {Real} _handles_offset
 * @returns {Real}
 */
function jolt_body_create_many(_world, _shape, _type, _buffer, _offset, _count, _first_slot, _handles, _handles_offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _type, type: Int32
    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _first_slot, type: Int32
    if (!is_numeric(_first_slot)) show_error($"{_GMFUNCTION_} :: _first_slot expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _first_slot);

    // param: _handles, type: Buffer
    if (!buffer_exists(_handles)) show_error($"{_GMFUNCTION_} :: _handles expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_handles), buffer_get_size(_handles));

    // param: _handles_offset, type: Int32
    if (!is_numeric(_handles_offset)) show_error($"{_GMFUNCTION_} :: _handles_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handles_offset);

    var __return_value__ = __jolt_body_create_many(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_body_destroy (no wrapper is required)


// Skipping function jolt_body_get (no wrapper is required)


// Skipping function jolt_body_set (no wrapper is required)


/**
 * @param {Real} _body
 * @returns {Struct.JoltTransform}
 */
function jolt_body_get_transform(_body)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_get_transform(_body, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltTransform_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _body
 * @returns {Struct.JoltVec3}
 */
function jolt_body_get_center(_body)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_get_center(_body, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _body
 * @returns {Struct.JoltBounds}
 */
function jolt_body_get_bounds(_body)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_get_bounds(_body, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function jolt_body_set_position (no wrapper is required)


// Skipping function jolt_body_set_rotation (no wrapper is required)


// Skipping function jolt_body_set_quaternion (no wrapper is required)


// Skipping function jolt_body_move_to (no wrapper is required)


// Skipping function jolt_body_set_velocity (no wrapper is required)


// Skipping function jolt_body_add_velocity (no wrapper is required)


// Skipping function jolt_body_set_turn (no wrapper is required)


/**
 * @param {Real} _body
 * @returns {Struct.JoltVec3}
 */
function jolt_body_get_velocity(_body)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_get_velocity(_body, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _body
 * @returns {Struct.JoltVec3}
 */
function jolt_body_get_turn(_body)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_get_turn(_body, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _body
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @returns {Struct.JoltVec3}
 */
function jolt_body_get_point_velocity(_body, _x, _y, _z)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _body, type: Float64
    if (!is_numeric(_body)) show_error($"{_GMFUNCTION_} :: _body expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _body);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_get_point_velocity(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function jolt_body_impulse (no wrapper is required)


// Skipping function jolt_body_impulse_at (no wrapper is required)


// Skipping function jolt_body_turn_impulse (no wrapper is required)


// Skipping function jolt_body_force (no wrapper is required)


// Skipping function jolt_body_force_at (no wrapper is required)


// Skipping function jolt_body_torque (no wrapper is required)


// Skipping function jolt_body_float (no wrapper is required)


/**
 * @param {Real} _body
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @returns {Struct.JoltVec3}
 */
function jolt_body_to_world(_body, _x, _y, _z)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _body, type: Float64
    if (!is_numeric(_body)) show_error($"{_GMFUNCTION_} :: _body expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _body);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_to_world(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _body
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @returns {Struct.JoltVec3}
 */
function jolt_body_to_local(_body, _x, _y, _z)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _body, type: Float64
    if (!is_numeric(_body)) show_error($"{_GMFUNCTION_} :: _body expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _body);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_body_to_local(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function jolt_body_is_touching (no wrapper is required)


/**
 * @param {Real} _body
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_body_read_touching(_body, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _body, type: Float64
    if (!is_numeric(_body)) show_error($"{_GMFUNCTION_} :: _body expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _body);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_body_read_touching(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_body_set_collision (no wrapper is required)


// Skipping function jolt_constraint_create_fixed (no wrapper is required)


// Skipping function jolt_constraint_create_point (no wrapper is required)


// Skipping function jolt_constraint_create_distance (no wrapper is required)


// Skipping function jolt_constraint_create_hinge (no wrapper is required)


// Skipping function jolt_constraint_create_slider (no wrapper is required)


// Skipping function jolt_constraint_create_cone (no wrapper is required)


// Skipping function jolt_constraint_create_swing_twist (no wrapper is required)


// Skipping function jolt_constraint_create_six_dof (no wrapper is required)


// Skipping function jolt_constraint_create_pulley (no wrapper is required)


// Skipping function jolt_constraint_create_gear (no wrapper is required)


// Skipping function jolt_constraint_create_rack (no wrapper is required)


/**
 * @param {Real} _a
 * @param {Real} _b
 * @param {Id.Buffer} _points
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Bool} _loop
 * @param {Real} _turn
 * @returns {Real}
 */
function jolt_constraint_create_path(_a, _b, _points, _offset, _count, _loop, _turn)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _a, type: Float64
    if (!is_numeric(_a)) show_error($"{_GMFUNCTION_} :: _a expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _a);

    // param: _b, type: Float64
    if (!is_numeric(_b)) show_error($"{_GMFUNCTION_} :: _b expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _b);

    // param: _points, type: Buffer
    if (!buffer_exists(_points)) show_error($"{_GMFUNCTION_} :: _points expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_points), buffer_get_size(_points));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _loop, type: Bool
    if (!is_bool(_loop)) show_error($"{_GMFUNCTION_} :: _loop expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _loop);

    // param: _turn, type: Int32
    if (!is_numeric(_turn)) show_error($"{_GMFUNCTION_} :: _turn expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _turn);

    var __return_value__ = __jolt_constraint_create_path(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_constraint_destroy (no wrapper is required)


// Skipping function jolt_constraint_get (no wrapper is required)


// Skipping function jolt_constraint_set (no wrapper is required)


// Skipping function jolt_constraint_get_axis (no wrapper is required)


// Skipping function jolt_constraint_set_axis (no wrapper is required)


// Skipping function jolt_constraint_set_target (no wrapper is required)


/**
 * @param {Real} _constraint
 * @param {Real} _which
 * @returns {Struct.JoltVec3}
 */
function jolt_constraint_get_position(_constraint, _which)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_constraint_get_position(_constraint, _which, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _world
 * @param {Struct.JoltCharacterDef} _def
 * @returns {Real}
 */
function jolt_character_create(_world, _def)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _def, type: struct JoltCharacterDef
    if (!is_instanceof(_def, JoltCharacterDef)) _def = __jolt_def(_def, new JoltCharacterDef(), _GMFUNCTION_);
    __JoltCharacterDef_encode(_def, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    var __return_value__ = __jolt_character_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_character_destroy (no wrapper is required)


// Skipping function jolt_character_move (no wrapper is required)


// Skipping function jolt_character_jump (no wrapper is required)


// Skipping function jolt_character_cut_jump (no wrapper is required)


// Skipping function jolt_character_push (no wrapper is required)


// Skipping function jolt_character_teleport (no wrapper is required)


// Skipping function jolt_character_get (no wrapper is required)


// Skipping function jolt_character_set (no wrapper is required)


/**
 * @param {Real} _character
 * @returns {Struct.JoltVec3}
 */
function jolt_character_get_position(_character)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_character_get_position(_character, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _character
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_character_read_contacts(_character, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _character, type: Float64
    if (!is_numeric(_character)) show_error($"{_GMFUNCTION_} :: _character expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _character);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_character_read_contacts(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_vehicle_create (no wrapper is required)


// Skipping function jolt_vehicle_destroy (no wrapper is required)


// Skipping function jolt_vehicle_add_wheel (no wrapper is required)


// Skipping function jolt_vehicle_get (no wrapper is required)


// Skipping function jolt_vehicle_set (no wrapper is required)


// Skipping function jolt_vehicle_wheel_get (no wrapper is required)


// Skipping function jolt_vehicle_wheel_set (no wrapper is required)


// Skipping function jolt_vehicle_drive (no wrapper is required)


/**
 * @param {Real} _vehicle
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_vehicle_write_wheels(_vehicle, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vehicle, type: Float64
    if (!is_numeric(_vehicle)) show_error($"{_GMFUNCTION_} :: _vehicle expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _vehicle);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_vehicle_write_wheels(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_ragdoll_def_create (no wrapper is required)


// Skipping function jolt_ragdoll_def_create_human (no wrapper is required)


// Skipping function jolt_ragdoll_def_add (no wrapper is required)


// Skipping function jolt_ragdoll_def_set (no wrapper is required)


// Skipping function jolt_ragdoll_def_count (no wrapper is required)


// Skipping function jolt_ragdoll_def_get_shape (no wrapper is required)


// Skipping function jolt_ragdoll_def_destroy (no wrapper is required)


// Skipping function jolt_ragdoll_create (no wrapper is required)


// Skipping function jolt_ragdoll_destroy (no wrapper is required)


// Skipping function jolt_ragdoll_count (no wrapper is required)


// Skipping function jolt_ragdoll_get_body (no wrapper is required)


// Skipping function jolt_ragdoll_get_constraint (no wrapper is required)


/**
 * @param {Real} _ragdoll
 * @param {Id.Buffer} _matrices
 * @param {Real} _offset
 * @param {Real} _seconds
 * @returns {Real}
 */
function jolt_ragdoll_set_pose(_ragdoll, _matrices, _offset, _seconds)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _ragdoll, type: Float64
    if (!is_numeric(_ragdoll)) show_error($"{_GMFUNCTION_} :: _ragdoll expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ragdoll);

    // param: _matrices, type: Buffer
    if (!buffer_exists(_matrices)) show_error($"{_GMFUNCTION_} :: _matrices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_matrices), buffer_get_size(_matrices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _seconds, type: Float64
    if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seconds);

    var __return_value__ = __jolt_ragdoll_set_pose(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _ragdoll
 * @param {Id.Buffer} _matrices
 * @param {Real} _offset
 * @param {Real} _strength
 * @returns {Real}
 */
function jolt_ragdoll_follow_pose(_ragdoll, _matrices, _offset, _strength)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _ragdoll, type: Float64
    if (!is_numeric(_ragdoll)) show_error($"{_GMFUNCTION_} :: _ragdoll expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ragdoll);

    // param: _matrices, type: Buffer
    if (!buffer_exists(_matrices)) show_error($"{_GMFUNCTION_} :: _matrices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_matrices), buffer_get_size(_matrices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _strength, type: Float64
    if (!is_numeric(_strength)) show_error($"{_GMFUNCTION_} :: _strength expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _strength);

    var __return_value__ = __jolt_ragdoll_follow_pose(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _ragdoll
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_ragdoll_read_pose(_ragdoll, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _ragdoll, type: Float64
    if (!is_numeric(_ragdoll)) show_error($"{_GMFUNCTION_} :: _ragdoll expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ragdoll);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_ragdoll_read_pose(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_ragdoll_set (no wrapper is required)


// Skipping function jolt_ragdoll_impulse (no wrapper is required)


// Skipping function jolt_soft_def_create_cloth (no wrapper is required)


// Skipping function jolt_soft_def_create_ball (no wrapper is required)


// Skipping function jolt_soft_def_create_cube (no wrapper is required)


/**
 * @param {Id.Buffer} _vertices
 * @param {Real} _offset
 * @param {Real} _stride
 * @param {Real} _vertex_count
 * @param {Id.Buffer} _indices
 * @param {Real} _index_offset
 * @param {Real} _index_count
 * @param {Real} _index_type
 * @returns {Real}
 */
function jolt_soft_def_create_mesh(_vertices, _offset, _stride, _vertex_count, _indices, _index_offset, _index_count, _index_type)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _vertices, type: Buffer
    if (!buffer_exists(_vertices)) show_error($"{_GMFUNCTION_} :: _vertices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_vertices), buffer_get_size(_vertices));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _stride, type: Int32
    if (!is_numeric(_stride)) show_error($"{_GMFUNCTION_} :: _stride expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stride);

    // param: _vertex_count, type: Int32
    if (!is_numeric(_vertex_count)) show_error($"{_GMFUNCTION_} :: _vertex_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _vertex_count);

    // param: _indices, type: Buffer
    if (!buffer_exists(_indices)) show_error($"{_GMFUNCTION_} :: _indices expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_indices), buffer_get_size(_indices));

    // param: _index_offset, type: Int32
    if (!is_numeric(_index_offset)) show_error($"{_GMFUNCTION_} :: _index_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_offset);

    // param: _index_count, type: Int32
    if (!is_numeric(_index_count)) show_error($"{_GMFUNCTION_} :: _index_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_count);

    // param: _index_type, type: Int32
    if (!is_numeric(_index_type)) show_error($"{_GMFUNCTION_} :: _index_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _index_type);

    var __return_value__ = __jolt_soft_def_create_mesh(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_soft_def_pin (no wrapper is required)


// Skipping function jolt_soft_def_set (no wrapper is required)


// Skipping function jolt_soft_def_get (no wrapper is required)


// Skipping function jolt_soft_def_destroy (no wrapper is required)


// Skipping function jolt_soft_create (no wrapper is required)


// Skipping function jolt_soft_count_vertices (no wrapper is required)


/**
 * @param {Real} _body
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_soft_write_mesh(_body, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _body, type: Float64
    if (!is_numeric(_body)) show_error($"{_GMFUNCTION_} :: _body expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _body);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_soft_write_mesh(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _body
 * @param {Real} _vertex
 * @returns {Struct.JoltVec3}
 */
function jolt_soft_get_vertex(_body, _vertex)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_soft_get_vertex(_body, _vertex, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltVec3_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function jolt_soft_move_vertex (no wrapper is required)


// Skipping function jolt_soft_wind (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @returns {Struct.JoltHit}
 */
function jolt_raycast(_world, _x, _y, _z, _dx, _dy, _dz, _mask, _ignore, _flags)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_raycast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_raycast_all(_world, _x, _y, _z, _dx, _dy, _dz, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_raycast_all(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Id.Buffer} _rays
 * @param {Real} _rays_offset
 * @param {Real} _count
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_raycast_many(_world, _rays, _rays_offset, _count, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _rays, type: Buffer
    if (!buffer_exists(_rays)) show_error($"{_GMFUNCTION_} :: _rays expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_rays), buffer_get_size(_rays));

    // param: _rays_offset, type: Int32
    if (!is_numeric(_rays_offset)) show_error($"{_GMFUNCTION_} :: _rays_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rays_offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_raycast_many(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _shape
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _rx
 * @param {Real} _ry
 * @param {Real} _rz
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @returns {Struct.JoltHit}
 */
function jolt_shapecast(_world, _shape, _x, _y, _z, _rx, _ry, _rz, _dx, _dy, _dz, _mask, _ignore, _flags)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _rx, type: Float64
    if (!is_numeric(_rx)) show_error($"{_GMFUNCTION_} :: _rx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rx);

    // param: _ry, type: Float64
    if (!is_numeric(_ry)) show_error($"{_GMFUNCTION_} :: _ry expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ry);

    // param: _rz, type: Float64
    if (!is_numeric(_rz)) show_error($"{_GMFUNCTION_} :: _rz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rz);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __jolt_shapecast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __JoltHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _world
 * @param {Real} _shape
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _rx
 * @param {Real} _ry
 * @param {Real} _rz
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_shapecast_all(_world, _shape, _x, _y, _z, _rx, _ry, _rz, _dx, _dy, _dz, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _rx, type: Float64
    if (!is_numeric(_rx)) show_error($"{_GMFUNCTION_} :: _rx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rx);

    // param: _ry, type: Float64
    if (!is_numeric(_ry)) show_error($"{_GMFUNCTION_} :: _ry expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ry);

    // param: _rz, type: Float64
    if (!is_numeric(_rz)) show_error($"{_GMFUNCTION_} :: _rz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rz);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_shapecast_all(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _shape
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _rx
 * @param {Real} _ry
 * @param {Real} _rz
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_overlap(_world, _shape, _x, _y, _z, _rx, _ry, _rz, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _rx, type: Float64
    if (!is_numeric(_rx)) show_error($"{_GMFUNCTION_} :: _rx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rx);

    // param: _ry, type: Float64
    if (!is_numeric(_ry)) show_error($"{_GMFUNCTION_} :: _ry expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ry);

    // param: _rz, type: Float64
    if (!is_numeric(_rz)) show_error($"{_GMFUNCTION_} :: _rz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _rz);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_overlap(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _radius
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_overlap_sphere(_world, _x, _y, _z, _radius, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _radius, type: Float64
    if (!is_numeric(_radius)) show_error($"{_GMFUNCTION_} :: _radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_overlap_sphere(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _z1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Real} _z2
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_overlap_box(_world, _x1, _y1, _z1, _x2, _y2, _z2, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _z1, type: Float64
    if (!is_numeric(_z1)) show_error($"{_GMFUNCTION_} :: _z1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _z2, type: Float64
    if (!is_numeric(_z2)) show_error($"{_GMFUNCTION_} :: _z2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z2);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_overlap_box(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _mask
 * @param {Real} _ignore
 * @param {Real} _flags
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_overlap_point(_world, _x, _y, _z, _mask, _ignore, _flags, _buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    // param: _ignore, type: Float64
    if (!is_numeric(_ignore)) show_error($"{_GMFUNCTION_} :: _ignore expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ignore);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_overlap_point(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function jolt_debug_build (no wrapper is required)


// Skipping function jolt_debug_count_lines (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_debug_read_triangles(_buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_debug_read_triangles(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function jolt_debug_read_lines(_buffer, _offset)
{
    var __available__ = __GMJolt_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMJolt_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __jolt_debug_read_lines(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMJolt_get_decoders()
{
    static __decoders__ = [
        __JoltWorldDef_decode,
        __JoltBodyDef_decode,
        __JoltCharacterDef_decode,
        __JoltVec3_decode,
        __JoltTransform_decode,
        __JoltBounds_decode,
        __JoltHit_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMJolt_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMJolt_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMJolt_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMJolt_is_available()
{
    static __available__ = extension_exists("GMJolt");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export JoltError, JoltKind, JoltBody, JoltShape, JoltConstraint, JoltAxis, JoltMotor, JoltEvent, JoltEvents, JoltGround, JoltVehicle, JoltDebug, JoltIndex, JoltHeights, JoltPathTurn, JoltSolid, JoltHuman, JoltWorldParam, JoltBodyParam, JoltShapeParam, JoltConstraintParam, JoltCharacterParam, JoltVehicleParam, JoltWheelParam, JoltRagdollParam, JoltSoftParam, JoltWorldDef, JoltBodyDef, JoltCharacterDef, JoltVec3, JoltTransform, JoltBounds, JoltHit, jolt_world_create_def, jolt_world_write_matrices, jolt_world_read_moved, jolt_world_on_contact, jolt_world_read_events, jolt_world_get_bounds, jolt_state_write, jolt_state_read, jolt_shape_create_hull, jolt_shape_create_mesh, jolt_shape_create_heightfield, jolt_shape_create_blocks, jolt_shape_heightfield_set, jolt_shape_get_bounds, jolt_shape_write, jolt_shape_read, jolt_shape_write_mesh, jolt_body_create_def, jolt_body_create_many, jolt_body_get_transform, jolt_body_get_center, jolt_body_get_bounds, jolt_body_get_velocity, jolt_body_get_turn, jolt_body_get_point_velocity, jolt_body_to_world, jolt_body_to_local, jolt_body_read_touching, jolt_constraint_create_path, jolt_constraint_get_position, jolt_character_create, jolt_character_get_position, jolt_character_read_contacts, jolt_vehicle_write_wheels, jolt_ragdoll_set_pose, jolt_ragdoll_follow_pose, jolt_ragdoll_read_pose, jolt_soft_def_create_mesh, jolt_soft_write_mesh, jolt_soft_get_vertex, jolt_raycast, jolt_raycast_all, jolt_raycast_many, jolt_shapecast, jolt_shapecast_all, jolt_overlap, jolt_overlap_sphere, jolt_overlap_box, jolt_overlap_point, jolt_debug_read_triangles, jolt_debug_read_lines

/// Copies a plain struct into a definition. A name that is not one of its fields is an error: it is a typing mistake
/// @ignore
function __jolt_def(_from, _def, _where)
{
    if (!is_struct(_from)) show_error($"{_where} :: expected a struct", true);
    var _names = struct_get_names(_from);
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        if (!struct_exists(_def, _names[_i])) show_error($"{_where} :: there is no field {_names[_i]}", true);
        _def[$ _names[_i]] = _from[$ _names[_i]];
    }
    return _def;
}
