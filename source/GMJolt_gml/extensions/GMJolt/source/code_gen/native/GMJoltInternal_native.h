// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class JoltError : std::int32_t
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
    };

    enum class JoltKind : std::int32_t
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
    };

    enum class JoltBody : std::int32_t
    {
        Static = 0,
        Kinematic = 1,
        Dynamic = 2,
        Soft = 3
    };

    enum class JoltShape : std::int32_t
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
    };

    enum class JoltConstraint : std::int32_t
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
    };

    enum class JoltAxis : std::int32_t
    {
        MoveX = 0,
        MoveY = 1,
        MoveZ = 2,
        TurnX = 3,
        TurnY = 4,
        TurnZ = 5
    };

    enum class JoltMotor : std::int32_t
    {
        Off = 0,
        Speed = 1,
        Position = 2,
        Both = 3
    };

    enum class JoltEvent : std::int32_t
    {
        Begin = 0,
        Stay = 1,
        End = 2,
        Break = 3
    };

    enum class JoltEvents : std::int32_t
    {
        None = 0,
        Touch = 1,
        Stay = 2
    };

    enum class JoltGround : std::int32_t
    {
        Standing = 0,
        Sliding = 1,
        Touching = 2,
        Air = 3
    };

    enum class JoltVehicle : std::int32_t
    {
        Wheels = 0,
        Tracks = 1,
        Motorcycle = 2
    };

    enum class JoltDebug : std::int32_t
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
    };

    enum class JoltIndex : std::int32_t
    {
        None = 0,
        U16 = 1,
        U32 = 2
    };

    enum class JoltHeights : std::int32_t
    {
        F32 = 0,
        U16 = 1,
        U8 = 2,
        S16 = 3
    };

    enum class JoltPathTurn : std::int32_t
    {
        Free = 0,
        AroundPath = 1,
        AroundUp = 2,
        AroundSide = 3,
        Keep = 4,
        Fixed = 5
    };

    enum class JoltSolid : std::int32_t
    {
        Default = 0,
        Sensors = 1,
        BackFaces = 2,
        NoStatic = 4,
        NoMoving = 8,
        Precise = 16
    };

    enum class JoltHuman : std::int32_t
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
    };

    enum class JoltWorldParam : std::int32_t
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
    };

    enum class JoltBodyParam : std::int32_t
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
    };

    enum class JoltShapeParam : std::int32_t
    {
        Type = 0,
        Density = 1,
        Mass = 2,
        Volume = 3,
        Triangles = 4,
        Parts = 5,
        Bytes = 6,
        InnerRadius = 7
    };

    enum class JoltConstraintParam : std::int32_t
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
    };

    enum class JoltCharacterParam : std::int32_t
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
    };

    enum class JoltVehicleParam : std::int32_t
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
    };

    enum class JoltWheelParam : std::int32_t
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
    };

    enum class JoltRagdollParam : std::int32_t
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
    };

    enum class JoltSoftParam : std::int32_t
    {
        Stretch = 0,
        Shear = 1,
        Bend = 2,
        KeepVolume = 3,
        LongRange = 4,
        Vertices = 5,
        Triangles = 6
    };

}


namespace gm_structs
{
    struct JoltWorldDef;
    struct JoltBodyDef;
    struct JoltCharacterDef;
    struct JoltVec3;
    struct JoltTransform;
    struct JoltBounds;
    struct JoltHit;

    struct JoltWorldDef
    {
        std::optional<double> gravity_x;
        std::optional<double> gravity_y;
        std::optional<double> gravity_z;
        std::optional<double> max_bodies;
        std::optional<double> step_rate;
        std::optional<double> max_contacts;
    };

    struct JoltBodyDef
    {
        std::optional<double> shape;
        std::optional<double> type;
        std::optional<double> x;
        std::optional<double> y;
        std::optional<double> z;
        std::optional<double> rx;
        std::optional<double> ry;
        std::optional<double> rz;
        std::optional<double> qx;
        std::optional<double> qy;
        std::optional<double> qz;
        std::optional<double> qw;
        std::optional<double> velocity_x;
        std::optional<double> velocity_y;
        std::optional<double> velocity_z;
        std::optional<double> turn_x;
        std::optional<double> turn_y;
        std::optional<double> turn_z;
        std::optional<double> user;
        std::optional<double> slot;
        std::optional<double> layer;
        std::optional<double> mask;
        std::optional<double> group;
        std::optional<bool> sensor;
        std::optional<double> events;
        std::optional<double> friction;
        std::optional<double> bounce;
        std::optional<double> mass;
        std::optional<double> gravity_scale;
        std::optional<double> linear_damping;
        std::optional<double> angular_damping;
        std::optional<bool> bullet;
        std::optional<bool> allow_sleep;
        std::optional<bool> asleep;
        std::optional<bool> internal_edges;
    };

    struct JoltCharacterDef
    {
        std::optional<double> x;
        std::optional<double> y;
        std::optional<double> z;
        std::optional<double> height;
        std::optional<double> radius;
        std::optional<double> user;
        std::optional<double> slot;
        std::optional<double> layer;
        std::optional<double> mask;
        std::optional<double> group;
        std::optional<double> max_slope;
        std::optional<double> step_height;
        std::optional<double> mass;
        std::optional<double> strength;
        std::optional<double> jump_speed;
        std::optional<double> acceleration;
        std::optional<double> air_acceleration;
        std::optional<double> gravity_scale;
        std::optional<double> jumps;
    };

    struct JoltVec3
    {
        double x;
        double y;
        double z;
    };

    struct JoltTransform
    {
        double x;
        double y;
        double z;
        double rx;
        double ry;
        double rz;
        double qx;
        double qy;
        double qz;
        double qw;
    };

    struct JoltBounds
    {
        double x1;
        double y1;
        double z1;
        double x2;
        double y2;
        double z2;
    };

    struct JoltHit
    {
        double body;
        double user;
        double fraction;
        double distance;
        double x;
        double y;
        double z;
        double nx;
        double ny;
        double nz;
        double part;
        double triangle;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::JoltWorldDef>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltWorldDef& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.gravity_x);
        gm::wire::codec::writeValue(_buf, obj.gravity_y);
        gm::wire::codec::writeValue(_buf, obj.gravity_z);
        gm::wire::codec::writeValue(_buf, obj.max_bodies);
        gm::wire::codec::writeValue(_buf, obj.step_rate);
        gm::wire::codec::writeValue(_buf, obj.max_contacts);
    }

    template<>
    inline gm_structs::JoltWorldDef readValue<gm_structs::JoltWorldDef>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltWorldDef obj;
        obj.gravity_x = gm::wire::codec::readOptional<double>(_buf);
        obj.gravity_y = gm::wire::codec::readOptional<double>(_buf);
        obj.gravity_z = gm::wire::codec::readOptional<double>(_buf);
        obj.max_bodies = gm::wire::codec::readOptional<double>(_buf);
        obj.step_rate = gm::wire::codec::readOptional<double>(_buf);
        obj.max_contacts = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::JoltBodyDef>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltBodyDef& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.shape);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.rx);
        gm::wire::codec::writeValue(_buf, obj.ry);
        gm::wire::codec::writeValue(_buf, obj.rz);
        gm::wire::codec::writeValue(_buf, obj.qx);
        gm::wire::codec::writeValue(_buf, obj.qy);
        gm::wire::codec::writeValue(_buf, obj.qz);
        gm::wire::codec::writeValue(_buf, obj.qw);
        gm::wire::codec::writeValue(_buf, obj.velocity_x);
        gm::wire::codec::writeValue(_buf, obj.velocity_y);
        gm::wire::codec::writeValue(_buf, obj.velocity_z);
        gm::wire::codec::writeValue(_buf, obj.turn_x);
        gm::wire::codec::writeValue(_buf, obj.turn_y);
        gm::wire::codec::writeValue(_buf, obj.turn_z);
        gm::wire::codec::writeValue(_buf, obj.user);
        gm::wire::codec::writeValue(_buf, obj.slot);
        gm::wire::codec::writeValue(_buf, obj.layer);
        gm::wire::codec::writeValue(_buf, obj.mask);
        gm::wire::codec::writeValue(_buf, obj.group);
        gm::wire::codec::writeValue(_buf, obj.sensor);
        gm::wire::codec::writeValue(_buf, obj.events);
        gm::wire::codec::writeValue(_buf, obj.friction);
        gm::wire::codec::writeValue(_buf, obj.bounce);
        gm::wire::codec::writeValue(_buf, obj.mass);
        gm::wire::codec::writeValue(_buf, obj.gravity_scale);
        gm::wire::codec::writeValue(_buf, obj.linear_damping);
        gm::wire::codec::writeValue(_buf, obj.angular_damping);
        gm::wire::codec::writeValue(_buf, obj.bullet);
        gm::wire::codec::writeValue(_buf, obj.allow_sleep);
        gm::wire::codec::writeValue(_buf, obj.asleep);
        gm::wire::codec::writeValue(_buf, obj.internal_edges);
    }

    template<>
    inline gm_structs::JoltBodyDef readValue<gm_structs::JoltBodyDef>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltBodyDef obj;
        obj.shape = gm::wire::codec::readOptional<double>(_buf);
        obj.type = gm::wire::codec::readOptional<double>(_buf);
        obj.x = gm::wire::codec::readOptional<double>(_buf);
        obj.y = gm::wire::codec::readOptional<double>(_buf);
        obj.z = gm::wire::codec::readOptional<double>(_buf);
        obj.rx = gm::wire::codec::readOptional<double>(_buf);
        obj.ry = gm::wire::codec::readOptional<double>(_buf);
        obj.rz = gm::wire::codec::readOptional<double>(_buf);
        obj.qx = gm::wire::codec::readOptional<double>(_buf);
        obj.qy = gm::wire::codec::readOptional<double>(_buf);
        obj.qz = gm::wire::codec::readOptional<double>(_buf);
        obj.qw = gm::wire::codec::readOptional<double>(_buf);
        obj.velocity_x = gm::wire::codec::readOptional<double>(_buf);
        obj.velocity_y = gm::wire::codec::readOptional<double>(_buf);
        obj.velocity_z = gm::wire::codec::readOptional<double>(_buf);
        obj.turn_x = gm::wire::codec::readOptional<double>(_buf);
        obj.turn_y = gm::wire::codec::readOptional<double>(_buf);
        obj.turn_z = gm::wire::codec::readOptional<double>(_buf);
        obj.user = gm::wire::codec::readOptional<double>(_buf);
        obj.slot = gm::wire::codec::readOptional<double>(_buf);
        obj.layer = gm::wire::codec::readOptional<double>(_buf);
        obj.mask = gm::wire::codec::readOptional<double>(_buf);
        obj.group = gm::wire::codec::readOptional<double>(_buf);
        obj.sensor = gm::wire::codec::readOptional<bool>(_buf);
        obj.events = gm::wire::codec::readOptional<double>(_buf);
        obj.friction = gm::wire::codec::readOptional<double>(_buf);
        obj.bounce = gm::wire::codec::readOptional<double>(_buf);
        obj.mass = gm::wire::codec::readOptional<double>(_buf);
        obj.gravity_scale = gm::wire::codec::readOptional<double>(_buf);
        obj.linear_damping = gm::wire::codec::readOptional<double>(_buf);
        obj.angular_damping = gm::wire::codec::readOptional<double>(_buf);
        obj.bullet = gm::wire::codec::readOptional<bool>(_buf);
        obj.allow_sleep = gm::wire::codec::readOptional<bool>(_buf);
        obj.asleep = gm::wire::codec::readOptional<bool>(_buf);
        obj.internal_edges = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::JoltCharacterDef>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltCharacterDef& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.radius);
        gm::wire::codec::writeValue(_buf, obj.user);
        gm::wire::codec::writeValue(_buf, obj.slot);
        gm::wire::codec::writeValue(_buf, obj.layer);
        gm::wire::codec::writeValue(_buf, obj.mask);
        gm::wire::codec::writeValue(_buf, obj.group);
        gm::wire::codec::writeValue(_buf, obj.max_slope);
        gm::wire::codec::writeValue(_buf, obj.step_height);
        gm::wire::codec::writeValue(_buf, obj.mass);
        gm::wire::codec::writeValue(_buf, obj.strength);
        gm::wire::codec::writeValue(_buf, obj.jump_speed);
        gm::wire::codec::writeValue(_buf, obj.acceleration);
        gm::wire::codec::writeValue(_buf, obj.air_acceleration);
        gm::wire::codec::writeValue(_buf, obj.gravity_scale);
        gm::wire::codec::writeValue(_buf, obj.jumps);
    }

    template<>
    inline gm_structs::JoltCharacterDef readValue<gm_structs::JoltCharacterDef>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltCharacterDef obj;
        obj.x = gm::wire::codec::readOptional<double>(_buf);
        obj.y = gm::wire::codec::readOptional<double>(_buf);
        obj.z = gm::wire::codec::readOptional<double>(_buf);
        obj.height = gm::wire::codec::readOptional<double>(_buf);
        obj.radius = gm::wire::codec::readOptional<double>(_buf);
        obj.user = gm::wire::codec::readOptional<double>(_buf);
        obj.slot = gm::wire::codec::readOptional<double>(_buf);
        obj.layer = gm::wire::codec::readOptional<double>(_buf);
        obj.mask = gm::wire::codec::readOptional<double>(_buf);
        obj.group = gm::wire::codec::readOptional<double>(_buf);
        obj.max_slope = gm::wire::codec::readOptional<double>(_buf);
        obj.step_height = gm::wire::codec::readOptional<double>(_buf);
        obj.mass = gm::wire::codec::readOptional<double>(_buf);
        obj.strength = gm::wire::codec::readOptional<double>(_buf);
        obj.jump_speed = gm::wire::codec::readOptional<double>(_buf);
        obj.acceleration = gm::wire::codec::readOptional<double>(_buf);
        obj.air_acceleration = gm::wire::codec::readOptional<double>(_buf);
        obj.gravity_scale = gm::wire::codec::readOptional<double>(_buf);
        obj.jumps = gm::wire::codec::readOptional<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::JoltVec3>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltVec3& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
    }

    template<>
    inline gm_structs::JoltVec3 readValue<gm_structs::JoltVec3>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltVec3 obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::JoltTransform>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltTransform& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.rx);
        gm::wire::codec::writeValue(_buf, obj.ry);
        gm::wire::codec::writeValue(_buf, obj.rz);
        gm::wire::codec::writeValue(_buf, obj.qx);
        gm::wire::codec::writeValue(_buf, obj.qy);
        gm::wire::codec::writeValue(_buf, obj.qz);
        gm::wire::codec::writeValue(_buf, obj.qw);
    }

    template<>
    inline gm_structs::JoltTransform readValue<gm_structs::JoltTransform>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltTransform obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.rx = gm::wire::codec::readValue<double>(_buf);
        obj.ry = gm::wire::codec::readValue<double>(_buf);
        obj.rz = gm::wire::codec::readValue<double>(_buf);
        obj.qx = gm::wire::codec::readValue<double>(_buf);
        obj.qy = gm::wire::codec::readValue<double>(_buf);
        obj.qz = gm::wire::codec::readValue<double>(_buf);
        obj.qw = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::JoltBounds>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltBounds& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x1);
        gm::wire::codec::writeValue(_buf, obj.y1);
        gm::wire::codec::writeValue(_buf, obj.z1);
        gm::wire::codec::writeValue(_buf, obj.x2);
        gm::wire::codec::writeValue(_buf, obj.y2);
        gm::wire::codec::writeValue(_buf, obj.z2);
    }

    template<>
    inline gm_structs::JoltBounds readValue<gm_structs::JoltBounds>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltBounds obj;
        obj.x1 = gm::wire::codec::readValue<double>(_buf);
        obj.y1 = gm::wire::codec::readValue<double>(_buf);
        obj.z1 = gm::wire::codec::readValue<double>(_buf);
        obj.x2 = gm::wire::codec::readValue<double>(_buf);
        obj.y2 = gm::wire::codec::readValue<double>(_buf);
        obj.z2 = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::JoltHit>(gm::byteio::IByteWriter& _buf, const gm_structs::JoltHit& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.body);
        gm::wire::codec::writeValue(_buf, obj.user);
        gm::wire::codec::writeValue(_buf, obj.fraction);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.nx);
        gm::wire::codec::writeValue(_buf, obj.ny);
        gm::wire::codec::writeValue(_buf, obj.nz);
        gm::wire::codec::writeValue(_buf, obj.part);
        gm::wire::codec::writeValue(_buf, obj.triangle);
    }

    template<>
    inline gm_structs::JoltHit readValue<gm_structs::JoltHit>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::JoltHit obj;
        obj.body = gm::wire::codec::readValue<double>(_buf);
        obj.user = gm::wire::codec::readValue<double>(_buf);
        obj.fraction = gm::wire::codec::readValue<double>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.nx = gm::wire::codec::readValue<double>(_buf);
        obj.ny = gm::wire::codec::readValue<double>(_buf);
        obj.nz = gm::wire::codec::readValue<double>(_buf);
        obj.part = gm::wire::codec::readValue<double>(_buf);
        obj.triangle = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::JoltWorldDef>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::JoltBodyDef>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::JoltCharacterDef>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::JoltVec3>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::JoltTransform>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::JoltBounds>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::JoltHit>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

}

std::string jolt_get_version();
std::int32_t jolt_last_error_code();
std::string jolt_last_error();
bool jolt_is_valid(double handle);
std::int32_t jolt_handle_kind(double handle);
void jolt_destroy_all();
std::int32_t jolt_set_units(double units_per_metre);
double jolt_get_units();
std::int32_t jolt_set_threads(std::int32_t threads);
std::int32_t jolt_get_threads();
double jolt_world_create(double gravity_x, double gravity_y, double gravity_z);
double jolt_world_create_def(const gm_structs::JoltWorldDef& def);
std::int32_t jolt_world_destroy(double world);
double jolt_world_get(double world, std::int32_t param);
std::int32_t jolt_world_set(double world, std::int32_t param, double value);
std::int32_t jolt_world_update(double world, double seconds);
std::int32_t jolt_world_update_begin(double world, double seconds);
std::int32_t jolt_world_update_step(double world);
std::int32_t jolt_world_step(double world, double seconds);
std::int32_t jolt_world_optimize(double world);
std::int32_t jolt_world_write_matrices(double world, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t stride, bool all);
std::int32_t jolt_world_count_moved(double world);
std::int32_t jolt_world_read_moved(double world, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_world_on_contact(double world, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t jolt_world_count_events(double world);
std::int32_t jolt_world_read_events(double world, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_world_wake(double world, double x1, double y1, double z1, double x2, double y2, double z2);
std::int32_t jolt_world_explode(double world, double x, double y, double z, double radius, double speed, double lift, double mask);
std::string jolt_world_hash(double world);
std::optional<gm_structs::JoltBounds> jolt_world_get_bounds(double world);
double jolt_world_save(double world);
std::int32_t jolt_world_restore(double world, double state);
std::int32_t jolt_state_destroy(double state);
std::int32_t jolt_state_count_bytes(double state);
std::int32_t jolt_state_write(double state, gm::wire::GMBuffer buffer, std::int32_t offset);
double jolt_state_read(double world, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
double jolt_shape_create_box(double width, double depth, double height, double corner);
double jolt_shape_create_sphere(double radius);
double jolt_shape_create_capsule(double radius, double height, std::int32_t axis);
double jolt_shape_create_tapered_capsule(double radius_bottom, double radius_top, double height, std::int32_t axis);
double jolt_shape_create_cylinder(double radius, double height, std::int32_t axis);
double jolt_shape_create_tapered_cylinder(double radius_bottom, double radius_top, double height, std::int32_t axis);
double jolt_shape_create_plane(double nx, double ny, double nz, double distance, double size);
double jolt_shape_create_hull(gm::wire::GMBuffer vertices, std::int32_t offset, std::int32_t stride, std::int32_t count);
double jolt_shape_create_mesh(gm::wire::GMBuffer vertices, std::int32_t offset, std::int32_t stride, std::int32_t vertex_count, gm::wire::GMBuffer indices, std::int32_t index_offset, std::int32_t index_count, std::int32_t index_type);
double jolt_shape_create_heightfield(gm::wire::GMBuffer heights, std::int32_t offset, std::int32_t type, std::int32_t columns, std::int32_t rows, double cell, double z_scale, double hole);
double jolt_shape_create_blocks(gm::wire::GMBuffer blocks, std::int32_t offset, std::int32_t type, std::int32_t width, std::int32_t length, std::int32_t height, std::int32_t border, double cell, gm::wire::GMBuffer solid, std::int32_t solid_count);
std::int32_t jolt_shape_heightfield_set(double shape, std::int32_t column, std::int32_t row, std::int32_t columns, std::int32_t rows, gm::wire::GMBuffer heights, std::int32_t offset);
double jolt_shape_heightfield_get(double shape, double x, double y);
double jolt_shape_create_compound();
std::int32_t jolt_shape_compound_add(double compound, double shape, double x, double y, double z, double rx, double ry, double rz, std::int32_t user);
double jolt_shape_create_moved(double shape, double x, double y, double z, double rx, double ry, double rz);
double jolt_shape_create_scaled(double shape, double sx, double sy, double sz);
double jolt_shape_create_centered(double shape, double x, double y, double z);
std::int32_t jolt_shape_destroy(double shape);
double jolt_shape_get(double shape, std::int32_t param);
std::int32_t jolt_shape_set(double shape, std::int32_t param, double value);
std::optional<gm_structs::JoltBounds> jolt_shape_get_bounds(double shape);
std::int32_t jolt_shape_count_bytes(double shape);
std::int32_t jolt_shape_write(double shape, gm::wire::GMBuffer buffer, std::int32_t offset);
double jolt_shape_read(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t size);
std::int32_t jolt_shape_count_vertices(double shape);
std::int32_t jolt_shape_write_mesh(double shape, gm::wire::GMBuffer buffer, std::int32_t offset);
double jolt_body_create(double world, double shape, std::int32_t type, double x, double y, double z, double rx, double ry, double rz);
double jolt_body_create_def(double world, const gm_structs::JoltBodyDef& def);
std::int32_t jolt_body_create_many(double world, double shape, std::int32_t type, gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t count, std::int32_t first_slot, gm::wire::GMBuffer handles, std::int32_t handles_offset);
std::int32_t jolt_body_destroy(double body);
double jolt_body_get(double body, std::int32_t param);
std::int32_t jolt_body_set(double body, std::int32_t param, double value);
std::optional<gm_structs::JoltTransform> jolt_body_get_transform(double body);
std::optional<gm_structs::JoltVec3> jolt_body_get_center(double body);
std::optional<gm_structs::JoltBounds> jolt_body_get_bounds(double body);
std::int32_t jolt_body_set_position(double body, double x, double y, double z);
std::int32_t jolt_body_set_rotation(double body, double rx, double ry, double rz);
std::int32_t jolt_body_set_quaternion(double body, double qx, double qy, double qz, double qw);
std::int32_t jolt_body_move_to(double body, double x, double y, double z, double rx, double ry, double rz, double seconds);
std::int32_t jolt_body_set_velocity(double body, double x, double y, double z);
std::int32_t jolt_body_add_velocity(double body, double x, double y, double z);
std::int32_t jolt_body_set_turn(double body, double x, double y, double z);
std::optional<gm_structs::JoltVec3> jolt_body_get_velocity(double body);
std::optional<gm_structs::JoltVec3> jolt_body_get_turn(double body);
std::optional<gm_structs::JoltVec3> jolt_body_get_point_velocity(double body, double x, double y, double z);
std::int32_t jolt_body_impulse(double body, double x, double y, double z);
std::int32_t jolt_body_impulse_at(double body, double x, double y, double z, double px, double py, double pz);
std::int32_t jolt_body_turn_impulse(double body, double x, double y, double z);
std::int32_t jolt_body_force(double body, double x, double y, double z);
std::int32_t jolt_body_force_at(double body, double x, double y, double z, double px, double py, double pz);
std::int32_t jolt_body_torque(double body, double x, double y, double z);
bool jolt_body_float(double body, double x, double y, double z, double nx, double ny, double nz, double buoyancy, double drag, double turn_drag, double flow_x, double flow_y, double flow_z, double seconds);
std::optional<gm_structs::JoltVec3> jolt_body_to_world(double body, double x, double y, double z);
std::optional<gm_structs::JoltVec3> jolt_body_to_local(double body, double x, double y, double z);
bool jolt_body_is_touching(double body, double body_b);
std::int32_t jolt_body_read_touching(double body, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_body_set_collision(double body, double body_b, bool collide);
double jolt_constraint_create_fixed(double a, double b);
double jolt_constraint_create_point(double a, double b, double x, double y, double z);
double jolt_constraint_create_distance(double a, double b, double x1, double y1, double z1, double x2, double y2, double z2, double minimum, double maximum);
double jolt_constraint_create_hinge(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum);
double jolt_constraint_create_slider(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum);
double jolt_constraint_create_cone(double a, double b, double x, double y, double z, double ax, double ay, double az, double angle);
double jolt_constraint_create_swing_twist(double a, double b, double x, double y, double z, double ax, double ay, double az, double swing_y, double swing_z, double twist_min, double twist_max);
double jolt_constraint_create_six_dof(double a, double b, double x, double y, double z, double rx, double ry, double rz);
double jolt_constraint_create_pulley(double a, double b, double x1, double y1, double z1, double fixed_x1, double fixed_y1, double fixed_z1, double x2, double y2, double z2, double fixed_x2, double fixed_y2, double fixed_z2, double ratio);
double jolt_constraint_create_gear(double hinge_a, double hinge_b, double ratio);
double jolt_constraint_create_rack(double hinge, double slider, double ratio);
double jolt_constraint_create_path(double a, double b, gm::wire::GMBuffer points, std::int32_t offset, std::int32_t count, bool loop, std::int32_t turn);
std::int32_t jolt_constraint_destroy(double constraint);
double jolt_constraint_get(double constraint, std::int32_t param);
std::int32_t jolt_constraint_set(double constraint, std::int32_t param, double value);
double jolt_constraint_get_axis(double constraint, std::int32_t axis, std::int32_t param);
std::int32_t jolt_constraint_set_axis(double constraint, std::int32_t axis, std::int32_t param, double value);
std::int32_t jolt_constraint_set_target(double constraint, double rx, double ry, double rz);
std::optional<gm_structs::JoltVec3> jolt_constraint_get_position(double constraint, std::int32_t which);
double jolt_character_create(double world, const gm_structs::JoltCharacterDef& def);
std::int32_t jolt_character_destroy(double character);
std::int32_t jolt_character_move(double character, double x, double y, double z);
bool jolt_character_jump(double character);
std::int32_t jolt_character_cut_jump(double character, double factor);
std::int32_t jolt_character_push(double character, double x, double y, double z);
std::int32_t jolt_character_teleport(double character, double x, double y, double z);
double jolt_character_get(double character, std::int32_t param);
std::int32_t jolt_character_set(double character, std::int32_t param, double value);
std::optional<gm_structs::JoltVec3> jolt_character_get_position(double character);
std::int32_t jolt_character_read_contacts(double character, gm::wire::GMBuffer buffer, std::int32_t offset);
double jolt_vehicle_create(double body, std::int32_t type);
std::int32_t jolt_vehicle_destroy(double vehicle);
std::int32_t jolt_vehicle_add_wheel(double vehicle, double x, double y, double z, double radius, double width);
double jolt_vehicle_get(double vehicle, std::int32_t param);
std::int32_t jolt_vehicle_set(double vehicle, std::int32_t param, double value);
double jolt_vehicle_wheel_get(double vehicle, std::int32_t wheel, std::int32_t param);
std::int32_t jolt_vehicle_wheel_set(double vehicle, std::int32_t wheel, std::int32_t param, double value);
std::int32_t jolt_vehicle_drive(double vehicle, double forward, double right, double brake, double hand_brake);
std::int32_t jolt_vehicle_write_wheels(double vehicle, gm::wire::GMBuffer buffer, std::int32_t offset);
double jolt_ragdoll_def_create();
double jolt_ragdoll_def_create_human(double height, double mass);
std::int32_t jolt_ragdoll_def_add(double def, std::int32_t parent, double shape, double x, double y, double z, double rx, double ry, double rz);
std::int32_t jolt_ragdoll_def_set(double def, std::int32_t part, std::int32_t param, double value);
std::int32_t jolt_ragdoll_def_count(double def);
double jolt_ragdoll_def_get_shape(double def, std::int32_t part);
std::int32_t jolt_ragdoll_def_destroy(double def);
double jolt_ragdoll_create(double world, double def, double x, double y, double z, double rx, double ry, double rz, double layer, double mask, std::int32_t first_slot);
std::int32_t jolt_ragdoll_destroy(double ragdoll);
std::int32_t jolt_ragdoll_count(double ragdoll);
double jolt_ragdoll_get_body(double ragdoll, std::int32_t part);
double jolt_ragdoll_get_constraint(double ragdoll, std::int32_t part);
std::int32_t jolt_ragdoll_set_pose(double ragdoll, gm::wire::GMBuffer matrices, std::int32_t offset, double seconds);
std::int32_t jolt_ragdoll_follow_pose(double ragdoll, gm::wire::GMBuffer matrices, std::int32_t offset, double strength);
std::int32_t jolt_ragdoll_read_pose(double ragdoll, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_ragdoll_set(double ragdoll, std::int32_t param, double value);
std::int32_t jolt_ragdoll_impulse(double ragdoll, double x, double y, double z);
double jolt_soft_def_create_cloth(std::int32_t columns, std::int32_t rows, double cell);
double jolt_soft_def_create_ball(double radius, std::int32_t detail);
double jolt_soft_def_create_cube(double width, std::int32_t cells);
double jolt_soft_def_create_mesh(gm::wire::GMBuffer vertices, std::int32_t offset, std::int32_t stride, std::int32_t vertex_count, gm::wire::GMBuffer indices, std::int32_t index_offset, std::int32_t index_count, std::int32_t index_type);
std::int32_t jolt_soft_def_pin(double def, std::int32_t vertex, double mass);
std::int32_t jolt_soft_def_set(double def, std::int32_t param, double value);
double jolt_soft_def_get(double def, std::int32_t param);
std::int32_t jolt_soft_def_destroy(double def);
double jolt_soft_create(double world, double def, double mass, double x, double y, double z, double rx, double ry, double rz);
std::int32_t jolt_soft_count_vertices(double body);
std::int32_t jolt_soft_write_mesh(double body, gm::wire::GMBuffer buffer, std::int32_t offset);
std::optional<gm_structs::JoltVec3> jolt_soft_get_vertex(double body, std::int32_t vertex);
std::int32_t jolt_soft_move_vertex(double body, std::int32_t vertex, double x, double y, double z);
std::int32_t jolt_soft_wind(double body, double x, double y, double z, double seconds);
std::optional<gm_structs::JoltHit> jolt_raycast(double world, double x, double y, double z, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags);
std::int32_t jolt_raycast_all(double world, double x, double y, double z, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_raycast_many(double world, gm::wire::GMBuffer rays, std::int32_t rays_offset, std::int32_t count, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::optional<gm_structs::JoltHit> jolt_shapecast(double world, double shape, double x, double y, double z, double rx, double ry, double rz, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags);
std::int32_t jolt_shapecast_all(double world, double shape, double x, double y, double z, double rx, double ry, double rz, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_overlap(double world, double shape, double x, double y, double z, double rx, double ry, double rz, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_overlap_sphere(double world, double x, double y, double z, double radius, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_overlap_box(double world, double x1, double y1, double z1, double x2, double y2, double z2, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_overlap_point(double world, double x, double y, double z, double mask, double ignore, std::int32_t flags, gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_debug_build(double world, std::int32_t flags, double x, double y, double z, double distance);
std::int32_t jolt_debug_count_lines();
std::int32_t jolt_debug_read_triangles(gm::wire::GMBuffer buffer, std::int32_t offset);
std::int32_t jolt_debug_read_lines(gm::wire::GMBuffer buffer, std::int32_t offset);
