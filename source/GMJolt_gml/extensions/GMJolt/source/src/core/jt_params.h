// Written by tools/make_spec.py: the enums of spec.gmidl for the C++ side
#pragma once

namespace gmjolt::e
{
namespace Error
{
enum : int { Ok = 0, InvalidHandle = -1, InvalidArgument = -2, OutOfMemory = -3, BufferTooSmall = -4, InvalidData = -5, WrongKind = -6, NotSupported = -7, Busy = -8, LimitReached = -9, NoRoom = -10 };
}
namespace Kind
{
enum : int { None = 0, World = 1, Shape = 2, Body = 3, Constraint = 4, Character = 5, Vehicle = 6, Ragdoll = 7, RagdollDef = 8, SoftDef = 9, State = 10 };
}
namespace Body
{
enum : int { Static = 0, Kinematic = 1, Dynamic = 2, Soft = 3 };
}
namespace Shape
{
enum : int { Sphere = 0, Box = 1, Capsule = 2, TaperedCapsule = 3, Cylinder = 4, TaperedCylinder = 5, Plane = 6, Hull = 7, Mesh = 8, HeightField = 9, Compound = 10, Moved = 11, Scaled = 12, Centered = 13, Empty = 14 };
}
namespace Constraint
{
enum : int { Fixed = 0, Point = 1, Distance = 2, Hinge = 3, Slider = 4, Cone = 5, SwingTwist = 6, SixDof = 7, Pulley = 8, Gear = 9, Rack = 10, Path = 11 };
}
namespace Axis
{
enum : int { MoveX = 0, MoveY = 1, MoveZ = 2, TurnX = 3, TurnY = 4, TurnZ = 5 };
}
namespace Motor
{
enum : int { Off = 0, Speed = 1, Position = 2, Both = 3 };
}
namespace Event
{
enum : int { Begin = 0, Stay = 1, End = 2, Break = 3 };
}
namespace Events
{
enum : int { None = 0, Touch = 1, Stay = 2 };
}
namespace Ground
{
enum : int { Standing = 0, Sliding = 1, Touching = 2, Air = 3 };
}
namespace Vehicle
{
enum : int { Wheels = 0, Tracks = 1, Motorcycle = 2 };
}
namespace Debug
{
enum : int { Shapes = 1, Wires = 2, Bounds = 4, Constraints = 8, Contacts = 16, Axes = 32, Velocities = 64, Characters = 128, Vehicles = 256, Static = 512, Sensors = 1024, Standard = 1929 };
}
namespace Index
{
enum : int { None = 0, U16 = 1, U32 = 2 };
}
namespace Heights
{
enum : int { F32 = 0, U16 = 1, U8 = 2, S16 = 3 };
}
namespace PathTurn
{
enum : int { Free = 0, AroundPath = 1, AroundUp = 2, AroundSide = 3, Keep = 4, Fixed = 5 };
}
namespace Solid
{
enum : int { Default = 0, Sensors = 1, BackFaces = 2, NoStatic = 4, NoMoving = 8, Precise = 16 };
}
namespace Human
{
enum : int { Hips = 0, Belly = 1, Chest = 2, Head = 3, UpperArmL = 4, LowerArmL = 5, HandL = 6, UpperArmR = 7, LowerArmR = 8, HandR = 9, UpperLegL = 10, LowerLegL = 11, FootL = 12, UpperLegR = 13, LowerLegR = 14, FootR = 15, Count = 16 };
}
namespace WorldParam
{
enum : int { GravityX = 0, GravityY = 1, GravityZ = 2, StepRate = 3, MaxSteps = 4, SubSteps = 5, Alpha = 6, Steps = 7, Time = 8, VelocityIterations = 9, PositionIterations = 10, Sleeping = 11, SleepTime = 12, SleepSpeed = 13, BounceSpeed = 14, Slop = 15, UpX = 16, UpY = 17, UpZ = 18, RightHanded = 19, Interpolate = 20, Bodies = 21, MovingBodies = 22, MaxBodies = 23, Constraints = 24, StepMs = 25, Threads = 26 };
}
namespace BodyParam
{
enum : int { Type = 0, User = 1, Shape = 2, World = 3, Slot = 4, Layer = 5, Mask = 6, Group = 7, Sensor = 8, Events = 9, Friction = 10, Bounce = 11, Mass = 12, InertiaScale = 13, GravityScale = 14, LinearDamping = 15, AngularDamping = 16, MaxSpeed = 17, MaxTurnSpeed = 18, Awake = 19, AllowSleep = 20, Enabled = 21, Bullet = 22, LockX = 23, LockY = 24, LockZ = 25, LockTurnX = 26, LockTurnY = 27, LockTurnZ = 28, ForceX = 29, ForceY = 30, ForceZ = 31, TorqueX = 32, TorqueY = 33, TorqueZ = 34, SurfaceX = 35, SurfaceY = 36, SurfaceZ = 37, SurfaceTurn = 38, InternalEdges = 39, Gyroscopic = 40, X = 41, Y = 42, Z = 43, CenterX = 44, CenterY = 45, CenterZ = 46, Speed = 47, VelocityX = 48, VelocityY = 49, VelocityZ = 50, TurnX = 51, TurnY = 52, TurnZ = 53, ScaleX = 54, ScaleY = 55, ScaleZ = 56, Pressure = 57, Iterations = 58, VertexRadius = 59 };
}
namespace ShapeParam
{
enum : int { Type = 0, Density = 1, Mass = 2, Volume = 3, Triangles = 4, Parts = 5, Bytes = 6, InnerRadius = 7 };
}
namespace ConstraintParam
{
enum : int { Type = 0, User = 1, World = 2, BodyA = 3, BodyB = 4, Enabled = 5, Collide = 6, Min = 7, Max = 8, LimitFrequency = 9, LimitDamping = 10, Friction = 11, Motor = 12, MotorSpeed = 13, MotorTarget = 14, MotorFrequency = 15, MotorDamping = 16, MotorForce = 17, Value = 18, Force = 19, Torque = 20, BreakForce = 21, BreakTorque = 22, Ratio = 23, Priority = 24, VelocityIterations = 25, PositionIterations = 26 };
}
namespace CharacterParam
{
enum : int { X = 0, Y = 1, Z = 2, VelocityX = 3, VelocityY = 4, VelocityZ = 5, Speed = 6, Ground = 7, GroundNormalX = 8, GroundNormalY = 9, GroundNormalZ = 10, GroundBody = 11, AirTime = 12, Height = 13, Radius = 14, User = 15, Slot = 16, World = 17, Body = 18, Layer = 19, Mask = 20, Group = 21, Events = 22, Enabled = 23, MaxSlope = 24, StepHeight = 25, StickDistance = 26, Mass = 27, Strength = 28, GravityScale = 29, Acceleration = 30, AirAcceleration = 31, JumpSpeed = 32, CoyoteTime = 33, JumpBuffer = 34, Jumps = 35, MaxFallSpeed = 36, Angle = 37, Pushable = 38, Fly = 39 };
}
namespace VehicleParam
{
enum : int { Type = 0, Body = 1, Wheels = 2, User = 3, Enabled = 4, Torque = 5, MinRpm = 6, MaxRpm = 7, EngineInertia = 8, Gears = 9, FirstGear = 10, LastGear = 11, ReverseGear = 12, FinalDrive = 13, Automatic = 14, Gear = 15, ShiftUpRpm = 16, ShiftDownRpm = 17, ClutchStrength = 18, LimitedSlip = 19, MaxTilt = 20, AntiRoll = 21, MaxLean = 22, LeanStrength = 23, LeanDamping = 24, Rpm = 25, Speed = 26, WheelsOnGround = 27, CastRadius = 28 };
}
namespace WheelParam
{
enum : int { X = 0, Y = 1, Z = 2, Radius = 3, Width = 4, SuspensionMin = 5, SuspensionMax = 6, SuspensionFrequency = 7, SuspensionDamping = 8, MaxSteer = 9, Drive = 10, Brake = 11, HandBrake = 12, Grip = 13, SideGrip = 14, Inertia = 15, Slot = 16, CasterAngle = 17, OnGround = 18, GroundBody = 19, Rotation = 20, Steer = 21, Suspension = 22, Rpm = 23, Slip = 24, SideSlip = 25, GroundX = 26, GroundY = 27, GroundZ = 28 };
}
namespace RagdollParam
{
enum : int { Mass = 0, SwingY = 1, SwingZ = 2, TwistMin = 3, TwistMax = 4, AnchorX = 5, AnchorY = 6, AnchorZ = 7, AxisX = 8, AxisY = 9, AxisZ = 10, Friction = 11, Strength = 12, Slot = 13 };
}
namespace SoftParam
{
enum : int { Stretch = 0, Shear = 1, Bend = 2, KeepVolume = 3, LongRange = 4, Vertices = 5, Triangles = 6 };
}
} // namespace gmjolt::e
