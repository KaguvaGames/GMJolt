// Bodies
#include "jt_core.h"

#include <Jolt/Physics/SoftBody/SoftBodyCreationSettings.h>
#include <Jolt/Physics/SoftBody/SoftBodyMotionProperties.h>

#include <algorithm>

namespace gmjolt
{
std::uint32_t bits30(double v)
{
    if (!isNumber(v))
        return 0;
    return static_cast<std::uint32_t>(static_cast<std::int64_t>(v)) & 0x3fffffffu; // -1 becomes all bits
}
ObjectLayer layerOf(const BodyProps& p)
{
    return static_cast<ObjectLayer>(p.layer) | static_cast<ObjectLayer>(p.mask) << 30 | (p.type != e::Body::Static ? kMovesBit : 0);
}
static EMotionType motionOf(int type) { return type == e::Body::Static ? EMotionType::Static : type == e::Body::Kinematic ? EMotionType::Kinematic : EMotionType::Dynamic; }
static EAllowedDOFs freedomOf(const BodyProps& p) { return static_cast<EAllowedDOFs>(~p.locks & 63); }
static MassProperties massFor(const BodyProps& p)
{
    MassProperties m = massOf(p.shape);
    if (p.mass > 0)
        m.ScaleToMass(p.mass);
    m.mInertia = m.mInertia * p.inertiaScale;
    m.mInertia(3, 3) = 1;
    return m;
}
static CollisionGroup groupOf(const World* w, const BodyProps& p, std::uint32_t seq) { return CollisionGroup(w->groups, p.group, seq); }
static SoftBodyMotionProperties* softOf(const BodyThing* b) { return static_cast<SoftBodyMotionProperties*>(b->body->GetMotionProperties()); }

BodyThing::~BodyThing()
{
    if (body == nullptr || world == nullptr)
        return;
    if (!body->GetID().IsInvalid())
        detachBody(this);
    world->bi().DestroyBodyWithoutID(body);
}
void attachBody(BodyThing* b)
{
    World* w = b->world;
    w->bi().AssignBodyID(b->body, b->id);
    if (b->props->enabled)
        w->bi().AddBody(b->id, EActivation::DontActivate);
}
void detachBody(BodyThing* b)
{
    World* w = b->world;
    if (b->body->GetID().IsInvalid())
        return;
    if (b->body->IsInBroadPhase())
        w->bi().RemoveBody(b->id);
    w->bi().UnassignBodyID(b->id);
}

std::shared_ptr<BodyThing> makeBody(World* w, const BodyProps& given, Vec3Arg pos, QuatArg rot, bool awake, const std::shared_ptr<SoftDefThing>& soft)
{
    if (soft == nullptr && given.type == e::Body::Dynamic && onlyStatic(given.shape))
    {
        fail(e::Error::InvalidArgument, "meshes, height fields and planes only work for static and kinematic bodies. For dynamic ones use hulls and compounds");
        return nullptr;
    }
    if ((given.locks & 63) == 63)
    {
        fail(e::Error::InvalidArgument, "a body that is locked in every direction should be static");
        return nullptr;
    }
    const BodyID id = w->takeId();
    if (id.IsInvalid())
        return nullptr;
    auto b = std::make_shared<BodyThing>();
    b->id = id;
    b->soft = soft;
    BodyProps& p = b->props.edit();
    p = given;
    if (soft == nullptr && !(p.mass > 0))
        p.mass = massOf(p.shape).mMass;
    const std::uint64_t self = static_cast<std::uint64_t>(reinterpret_cast<std::uintptr_t>(b.get()));
    w->add(b);
    if (soft == nullptr)
    {
        BodyCreationSettings s(p.shape.GetPtr(), pos, rot, motionOf(p.type), layerOf(p));
        s.mAllowDynamicOrKinematic = true;
        s.mOverrideMassProperties = EOverrideMassProperties::MassAndInertiaProvided;
        s.mMassPropertiesOverride = massFor(p);
        s.mAllowedDOFs = freedomOf(p);
        s.mUserData = self;
        s.mCollisionGroup = groupOf(w, p, b->seq);
        s.mIsSensor = p.sensor;
        s.mMotionQuality = p.bullet ? EMotionQuality::LinearCast : EMotionQuality::Discrete;
        s.mEnhancedInternalEdgeRemoval = p.internalEdges;
        s.mApplyGyroscopicForce = p.gyroscopic;
        s.mAllowSleeping = p.allowSleep;
        s.mFriction = p.friction;
        s.mRestitution = p.bounce;
        s.mLinearDamping = p.linearDamping;
        s.mAngularDamping = p.angularDamping;
        s.mMaxLinearVelocity = p.maxSpeed;
        s.mMaxAngularVelocity = p.maxTurn;
        s.mGravityFactor = p.gravityScale;
        b->body = w->bi().CreateBodyWithoutID(s);
    }
    else
    {
        SoftBodyCreationSettings s(soft->settings, pos, rot, layerOf(p));
        s.mUserData = self;
        s.mCollisionGroup = groupOf(w, p, b->seq);
        s.mNumIterations = static_cast<uint32>(p.iterations);
        s.mLinearDamping = p.linearDamping;
        s.mMaxLinearVelocity = p.maxSpeed;
        s.mRestitution = p.bounce;
        s.mFriction = p.friction;
        s.mPressure = p.pressure;
        s.mGravityFactor = p.gravityScale;
        s.mVertexRadius = p.vertexRadius;
        s.mAllowSleeping = p.allowSleep;
        s.mFacesDoubleSided = soft->kind2 == 0; // cloth
        b->body = w->bi().CreateSoftBodyWithoutID(s);
    }
    w->bi().AssignBodyID(b->body, id);
    if (p.enabled)
        w->bi().AddBody(id, awake && p.type != e::Body::Static ? EActivation::Activate : EActivation::DontActivate);
    b->prevPos = Vec3(b->body->GetPosition());
    b->prevRot = b->body->GetRotation();
    touchBody(b.get());
    return b;
}

void wakeAround(BodyThing* b)
{
    if (!b->body->IsInBroadPhase())
        return;
    AABox box = b->body->GetWorldSpaceBounds();
    box.ExpandBy(Vec3::sReplicate(0.05f));
    b->world->bi().ActivateBodiesInAABox(box, BroadPhaseLayerFilter(), ObjectLayerFilter());
}

void destroyBody(BodyThing* b)
{
    World* w = b->world;
    const ThingRef keep = refOf(b);
    if (b->car != nullptr)
        destroyVehicle(b->car);
    if (b->links > 0)
    {
        std::vector<ConstraintThing*> mine;
        for (const auto& it : w->things)
            if (it.second->kind == e::Kind::Constraint)
            {
                ConstraintThing* c = static_cast<ConstraintThing*>(it.second.get());
                if (c->a.get() == b || c->b.get() == b)
                    mine.push_back(c);
            }
        // In a fixed order: it decides which numbers Jolt gives the others
        std::sort(mine.begin(), mine.end(), [](const ConstraintThing* x, const ConstraintThing* y) { return x->seq < y->seq; });
        std::vector<ThingRef> refs;
        for (ConstraintThing* c : mine)
            refs.push_back(refOf(c));
        for (const ThingRef& c : refs)
            if (c != nullptr && c->alive)
                destroyConstraint(static_cast<ConstraintThing*>(c.get()));
    }
    wakeAround(b);
    if (!w->touching.empty())
        endTouching(b);
    for (auto it = w->ignored.begin(); it != w->ignored.end();)
        if (static_cast<std::uint32_t>(*it >> 32) == b->seq || static_cast<std::uint32_t>(*it) == b->seq)
        {
            ignorePair(w, static_cast<std::uint32_t>(*it >> 32), static_cast<std::uint32_t>(*it), -1);
            it = w->ignored.erase(it);
        }
        else
            ++it;
    detachBody(b);
    w->freeIds.push_back(b->id.GetIndex());
    w->forget(b);
}

// Brings Jolt's body from one set of settings to another
void applyBody(BodyThing* b, const BodyProps& old, const BodyProps& now)
{
    World* w = b->world;
    BodyInterface& bi = w->bi();
    Body* body = b->body;
    if (old.shape != now.shape)
        bi.SetShape(b->id, now.shape, false, EActivation::DontActivate);
    if (old.type != now.type)
        bi.SetMotionType(b->id, motionOf(now.type), EActivation::DontActivate);
    if (layerOf(old) != layerOf(now))
        bi.SetObjectLayer(b->id, layerOf(now));
    if (old.group != now.group)
        body->SetCollisionGroup(groupOf(w, now, b->seq));
    if (layerOf(old) != layerOf(now) || old.group != now.group || old.sensor != now.sensor)
        bi.InvalidateContactCache(b->id);
    body->SetFriction(now.friction);
    body->SetRestitution(now.bounce);
    MotionProperties* m = body->GetMotionPropertiesUnchecked();
    m->SetLinearDamping(now.linearDamping);
    m->SetGravityFactor(now.gravityScale);
    m->SetMaxLinearVelocity(now.maxSpeed);
    if (old.allowSleep != now.allowSleep)
        body->SetAllowSleeping(now.allowSleep);
    if (b->isSoft())
    {
        SoftBodyMotionProperties* s = softOf(b);
        s->SetPressure(now.pressure);
        s->SetNumIterations(static_cast<uint32>(now.iterations));
        s->SetVertexRadius(now.vertexRadius);
    }
    else
    {
        m->SetAngularDamping(now.angularDamping);
        m->SetMaxAngularVelocity(now.maxTurn);
        if (old.sensor != now.sensor)
            body->SetIsSensor(now.sensor);
        if (old.bullet != now.bullet)
            bi.SetMotionQuality(b->id, now.bullet ? EMotionQuality::LinearCast : EMotionQuality::Discrete);
        body->SetEnhancedInternalEdgeRemoval(now.internalEdges);
        body->SetApplyGyroscopicForce(now.gyroscopic);
        if (old.shape != now.shape || old.mass != now.mass || old.inertiaScale != now.inertiaScale || old.locks != now.locks)
        {
            m->SetMassProperties(freedomOf(now), massFor(now));
            if (!body->IsStatic()) // what is locked now must not go on moving
            {
                body->SetLinearVelocity(body->GetLinearVelocity());
                body->SetAngularVelocity(body->GetAngularVelocity());
            }
        }
    }
    if (old.enabled != now.enabled)
    {
        if (now.enabled)
            bi.AddBody(b->id, EActivation::DontActivate);
        else if (body->IsInBroadPhase())
            bi.RemoveBody(b->id);
        refreshLinks(b);
    }
    const bool pushed = now.type == e::Body::Dynamic && (now.force != Vec3::sZero() || now.torque != Vec3::sZero());
    if (pushed != b->isPushed)
    {
        b->isPushed = pushed;
        if (pushed)
            w->pushed.push_back(b);
        else
            w->pushed.erase(std::remove(w->pushed.begin(), w->pushed.end(), b), w->pushed.end());
    }
    if (old.slot != now.slot)
        w->empty(old.slot);
    if (old.slot != now.slot || old.enabled != now.enabled || old.scale != now.scale || old.shape != now.shape)
        touchPicture(b);
}

void applyPushes(World* w)
{
    for (BodyThing* b : w->pushed)
        if (b->body->IsInBroadPhase())
            w->bi().AddForceAndTorque(b->id, b->props->force, b->props->torque);
}

void placeBody(BodyThing* b, Vec3Arg pos, QuatArg rot)
{
    wakeAround(b);
    b->world->bi().SetPositionAndRotation(b->id, pos, rot, b->props->type != e::Body::Static && b->body->IsInBroadPhase() ? EActivation::Activate : EActivation::DontActivate);
    if (b->props->type == e::Body::Static)
        wakeAround(b);
    touchBody(b);
}

// ---------------------------------------------------------------------------------------------------------------- settings
static bool onlyForSoft(int param) { return param == e::BodyParam::Pressure || param == e::BodyParam::Iterations || param == e::BodyParam::VertexRadius; }
static bool notForSoft(int param)
{
    switch (param)
    {
        case e::BodyParam::Type: case e::BodyParam::Shape: case e::BodyParam::Sensor: case e::BodyParam::Mass: case e::BodyParam::InertiaScale: case e::BodyParam::AngularDamping:
        case e::BodyParam::MaxTurnSpeed: case e::BodyParam::Bullet: case e::BodyParam::InternalEdges: case e::BodyParam::Gyroscopic: case e::BodyParam::TurnX: case e::BodyParam::TurnY:
        case e::BodyParam::TurnZ: return true;
        default: return (param >= e::BodyParam::LockX && param <= e::BodyParam::LockTurnZ) || (param >= e::BodyParam::ForceX && param <= e::BodyParam::SurfaceTurn);
    }
}
static void setPart(Vec3& v, int part, float value) { v.SetComponent(static_cast<uint32>(part), value); }

double getBody(BodyThing* b, int param)
{
    const BodyProps& p = *b->props;
    const Body* body = b->body;
    const auto part = [](Vec3Arg v, int i) { return v[static_cast<uint>(i)]; };
    switch (param)
    {
        case e::BodyParam::Type: return b->isSoft() ? static_cast<int>(e::Body::Soft) : p.type;
        case e::BodyParam::User: return p.user;
        case e::BodyParam::Shape: return findThing(p.shapeHandle) != nullptr ? p.shapeHandle : 0;
        case e::BodyParam::World: return b->world->handle;
        case e::BodyParam::Slot: return p.slot;
        case e::BodyParam::Layer: return p.layer;
        case e::BodyParam::Mask: return p.mask;
        case e::BodyParam::Group: return p.group;
        case e::BodyParam::Sensor: return p.sensor;
        case e::BodyParam::Events: return p.events;
        case e::BodyParam::Friction: return static_cast<double>(p.friction);
        case e::BodyParam::Bounce: return static_cast<double>(p.bounce);
        case e::BodyParam::Mass: return static_cast<double>(p.mass);
        case e::BodyParam::InertiaScale: return static_cast<double>(p.inertiaScale);
        case e::BodyParam::GravityScale: return static_cast<double>(p.gravityScale);
        case e::BodyParam::LinearDamping: return static_cast<double>(p.linearDamping);
        case e::BodyParam::AngularDamping: return static_cast<double>(p.angularDamping);
        case e::BodyParam::MaxSpeed: return units(p.maxSpeed);
        case e::BodyParam::MaxTurnSpeed: return static_cast<double>(degrees(p.maxTurn));
        case e::BodyParam::Awake: return body->IsActive();
        case e::BodyParam::AllowSleep: return p.allowSleep;
        case e::BodyParam::Enabled: return p.enabled;
        case e::BodyParam::Bullet: return p.bullet;
        case e::BodyParam::LockX: case e::BodyParam::LockY: case e::BodyParam::LockZ: case e::BodyParam::LockTurnX: case e::BodyParam::LockTurnY: case e::BodyParam::LockTurnZ:
            return (p.locks >> (param - e::BodyParam::LockX)) & 1;
        case e::BodyParam::ForceX: case e::BodyParam::ForceY: case e::BodyParam::ForceZ: return units(part(p.force, param - e::BodyParam::ForceX));
        case e::BodyParam::TorqueX: case e::BodyParam::TorqueY: case e::BodyParam::TorqueZ: return -units(part(p.torque, param - e::BodyParam::TorqueX)) * static_cast<double>(gUnits);
        case e::BodyParam::SurfaceX: case e::BodyParam::SurfaceY: case e::BodyParam::SurfaceZ: return units(part(p.surface, param - e::BodyParam::SurfaceX));
        case e::BodyParam::SurfaceTurn: return static_cast<double>(degrees(-p.surfaceTurn));
        case e::BodyParam::InternalEdges: return p.internalEdges;
        case e::BodyParam::Gyroscopic: return p.gyroscopic;
        case e::BodyParam::X: case e::BodyParam::Y: case e::BodyParam::Z:
        {
            Vec3 pos;
            Quat rot;
            shownAt(b, pos, rot);
            return units(part(pos, param - e::BodyParam::X));
        }
        case e::BodyParam::CenterX: case e::BodyParam::CenterY: case e::BodyParam::CenterZ:
        {
            Vec3 pos;
            Quat rot;
            shownAt(b, pos, rot);
            return units(part(pos + rot * body->GetShape()->GetCenterOfMass(), param - e::BodyParam::CenterX));
        }
        case e::BodyParam::Speed: return units(body->GetLinearVelocity().Length());
        case e::BodyParam::VelocityX: case e::BodyParam::VelocityY: case e::BodyParam::VelocityZ: return units(part(body->GetLinearVelocity(), param - e::BodyParam::VelocityX));
        case e::BodyParam::TurnX: case e::BodyParam::TurnY: case e::BodyParam::TurnZ: return static_cast<double>(part(turnOut(body->GetAngularVelocity()), param - e::BodyParam::TurnX));
        case e::BodyParam::ScaleX: case e::BodyParam::ScaleY: case e::BodyParam::ScaleZ: return static_cast<double>(part(p.scale, param - e::BodyParam::ScaleX));
        case e::BodyParam::Pressure: return static_cast<double>(p.pressure);
        case e::BodyParam::Iterations: return p.iterations;
        case e::BodyParam::VertexRadius: return units(p.vertexRadius);
        default: fail(e::Error::InvalidArgument, "%d is not a JoltBodyParam", param); return 0;
    }
}

int setBody(BodyThing* b, int param, double value)
{
    constexpr int bad = e::Error::InvalidArgument;
    World* w = b->world;
    Body* body = b->body;
    if (param < 0 || param > e::BodyParam::VertexRadius)
        return fail(bad, "%d is not a JoltBodyParam", param);
    if (!isNumber(value) && param != e::BodyParam::User)
        return fail(bad, "this value is not a number");
    if (b->isSoft() ? notForSoft(param) : onlyForSoft(param))
        return fail(e::Error::NotSupported, b->isSoft() ? "soft bodies have no such parameter" : "only soft bodies have this parameter");
    const float v = static_cast<float>(value);
    const bool on = value != 0;

    // What is not a setting but a state
    switch (param)
    {
        case e::BodyParam::Awake:
            if (!body->IsInBroadPhase() || b->props->type == e::Body::Static)
                return fail(e::Error::NotSupported, "static and disabled bodies are never awake");
            if (on)
                w->bi().ActivateBody(b->id);
            else
                w->bi().DeactivateBody(b->id);
            return succeed();
        case e::BodyParam::X: case e::BodyParam::Y: case e::BodyParam::Z:
        {
            Vec3 pos = Vec3(body->GetPosition());
            setPart(pos, param - e::BodyParam::X, metres(value));
            placeBody(b, pos, body->GetRotation());
            return succeed();
        }
        case e::BodyParam::VelocityX: case e::BodyParam::VelocityY: case e::BodyParam::VelocityZ:
        {
            if (b->props->type == e::Body::Static)
                return fail(e::Error::NotSupported, "a static body does not move");
            Vec3 to = body->GetLinearVelocity();
            setPart(to, param - e::BodyParam::VelocityX, metres(value));
            w->bi().SetLinearVelocity(b->id, to);
            return succeed();
        }
        case e::BodyParam::TurnX: case e::BodyParam::TurnY: case e::BodyParam::TurnZ:
        {
            if (b->props->type == e::Body::Static)
                return fail(e::Error::NotSupported, "a static body does not turn");
            Vec3 to = body->GetAngularVelocity();
            setPart(to, param - e::BodyParam::TurnX, -radians(value));
            w->bi().SetAngularVelocity(b->id, to);
            return succeed();
        }
        case e::BodyParam::World: case e::BodyParam::CenterX: case e::BodyParam::CenterY: case e::BodyParam::CenterZ: case e::BodyParam::Speed:
            return fail(e::Error::NotSupported, "this JoltBodyParam can only be read");
        default: break;
    }
    if (b->owner != 0 && param != e::BodyParam::User && param != e::BodyParam::Events && param != e::BodyParam::Friction && param != e::BodyParam::Bounce)
        return fail(e::Error::NotSupported, "this body belongs to a character: use jolt_character_set");

    const std::shared_ptr<BodyProps> before = b->props.p; // keeps the old settings: edit() makes a copy
    BodyProps& p = b->props.edit();
    const auto undo = [&](int code) {
        b->props.p = before;
        return code;
    };
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltBodyParam"); };
    bool wake = false;
    switch (param)
    {
        case e::BodyParam::Type:
            if (!range(e::Body::Static, e::Body::Dynamic))
                return undo(bad);
            p.type = static_cast<int>(value);
            if (p.type == e::Body::Dynamic && onlyStatic(p.shape))
                return undo(fail(bad, "meshes, height fields and planes only work for static and kinematic bodies"));
            if (b->car != nullptr && p.type != e::Body::Dynamic)
                return undo(fail(e::Error::Busy, "the body of a vehicle must be dynamic"));
            wake = true;
            break;
        case e::BodyParam::User: p.user = value; break;
        case e::BodyParam::Shape:
        {
            const ShapeThing* s = shapeOf(value);
            if (s == nullptr)
                return undo(jolt_last_error_code());
            if (p.type == e::Body::Dynamic && onlyStatic(s->shape))
                return undo(fail(bad, "meshes, height fields and planes only work for static and kinematic bodies"));
            p.shape = s->shape.GetPtr();
            p.shapeHandle = value;
            wake = true;
            break;
        }
        case e::BodyParam::Slot: if (!range(-1, 1e8)) return undo(bad); p.slot = static_cast<int>(value); break;
        case e::BodyParam::Layer: p.layer = bits30(value); wake = true; break;
        case e::BodyParam::Mask: p.mask = bits30(value); wake = true; break;
        case e::BodyParam::Group: if (!range(0, 4e9)) return undo(bad); p.group = static_cast<std::uint32_t>(value); wake = true; break;
        case e::BodyParam::Sensor: p.sensor = on; wake = true; break;
        case e::BodyParam::Events:
            if (!range(0, 3)) return undo(bad);
            p.events = static_cast<int>(value);
            if (p.events != 0) // what touches already is told, too
                wake = before->events == 0;
            break;
        case e::BodyParam::Friction: if (!range(0, 1e6)) return undo(bad); p.friction = v; break;
        case e::BodyParam::Bounce: if (!range(0, 1)) return undo(bad); p.bounce = v; break;
        case e::BodyParam::Mass: if (!range(1e-6, 1e12)) return undo(bad); p.mass = v; break;
        case e::BodyParam::InertiaScale: if (!range(1e-6, 1e9)) return undo(bad); p.inertiaScale = v; break;
        case e::BodyParam::GravityScale: p.gravityScale = v; wake = true; break;
        case e::BodyParam::LinearDamping: if (!range(0, 1e6)) return undo(bad); p.linearDamping = v; break;
        case e::BodyParam::AngularDamping: if (!range(0, 1e6)) return undo(bad); p.angularDamping = v; break;
        case e::BodyParam::MaxSpeed: if (!range(0, 1e9)) return undo(bad); p.maxSpeed = metres(value); break;
        case e::BodyParam::MaxTurnSpeed: if (!range(0, 1e9)) return undo(bad); p.maxTurn = radians(value); break;
        case e::BodyParam::AllowSleep: p.allowSleep = on; wake = !on; break;
        case e::BodyParam::Enabled:
            if (!on && b->car != nullptr && before->enabled)
                return undo(fail(e::Error::Busy, "disable the vehicle (JoltVehicleParam.Enabled) instead"));
            if (!on)
                wakeAround(b);
            p.enabled = on;
            wake = on;
            break;
        case e::BodyParam::Bullet: p.bullet = on; break;
        case e::BodyParam::LockX: case e::BodyParam::LockY: case e::BodyParam::LockZ: case e::BodyParam::LockTurnX: case e::BodyParam::LockTurnY: case e::BodyParam::LockTurnZ:
        {
            const int bit = 1 << (param - e::BodyParam::LockX);
            p.locks = static_cast<std::uint8_t>(on ? p.locks | bit : p.locks & ~bit);
            if (p.locks == 63)
                return undo(fail(bad, "a body that is locked in every direction should be static"));
            wake = true;
            break;
        }
        case e::BodyParam::ForceX: case e::BodyParam::ForceY: case e::BodyParam::ForceZ: setPart(p.force, param - e::BodyParam::ForceX, metres(value)); break;
        case e::BodyParam::TorqueX: case e::BodyParam::TorqueY: case e::BodyParam::TorqueZ: setPart(p.torque, param - e::BodyParam::TorqueX, -metres(value) * gMetres); break;
        case e::BodyParam::SurfaceX: case e::BodyParam::SurfaceY: case e::BodyParam::SurfaceZ: setPart(p.surface, param - e::BodyParam::SurfaceX, metres(value)); wakeAround(b); break;
        case e::BodyParam::SurfaceTurn: p.surfaceTurn = -radians(value); wakeAround(b); break;
        case e::BodyParam::InternalEdges: p.internalEdges = on; break;
        case e::BodyParam::Gyroscopic: p.gyroscopic = on; break;
        case e::BodyParam::ScaleX: case e::BodyParam::ScaleY: case e::BodyParam::ScaleZ: setPart(p.scale, param - e::BodyParam::ScaleX, v); break;
        case e::BodyParam::Pressure: if (!range(0, 1e12)) return undo(bad); p.pressure = v; wake = true; break;
        case e::BodyParam::Iterations: if (!range(1, 100)) return undo(bad); p.iterations = static_cast<int>(value); break;
        case e::BodyParam::VertexRadius: if (!range(0, 1e6)) return undo(bad); p.vertexRadius = metres(value); break;
        default: break;
    }
    applyBody(b, *before, p);
    w->changed();
    if (wake && body->IsInBroadPhase())
    {
        wakeAround(b);
        if (p.type != e::Body::Static)
            w->bi().ActivateBody(b->id);
    }
    return succeed();
}
} // namespace gmjolt

using namespace gmjolt;

// A body that may be changed from outside, or nullptr + fail
static BodyThing* freeBody(double handle)
{
    BodyThing* b = bodyOf(handle);
    if (b != nullptr && b->owner != 0)
    {
        fail(e::Error::NotSupported, "this body belongs to a character: use the jolt_character functions");
        return nullptr;
    }
    return b;
}
static BodyThing* movableBody(double handle, bool dynamicOnly) // dynamic (or kinematic), and enabled
{
    BodyThing* b = freeBody(handle);
    if (b == nullptr)
        return nullptr;
    const int type = b->props->type;
    if (type == e::Body::Static || (dynamicOnly && type != e::Body::Dynamic))
    {
        fail(e::Error::NotSupported, dynamicOnly ? "only dynamic bodies can be pushed" : "a static body does not move");
        return nullptr;
    }
    if (!b->body->IsInBroadPhase())
    {
        fail(e::Error::NotSupported, "this body is disabled");
        return nullptr;
    }
    return b;
}

double jolt_body_create(double world, double shape, std::int32_t type, double x, double y, double z, double rx, double ry, double rz)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, rx, ry, rz);
    if (!inRange(type, e::Body::Static, e::Body::Dynamic, "type"))
        return 0;
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return 0;
    BodyProps p;
    p.shape = s->shape.GetPtr();
    p.shapeHandle = shape;
    p.type = type;
    const auto b = makeBody(w, p, metres(x, y, z), fromAngles(rx, ry, rz), true);
    return b != nullptr ? b->handle : 0;
}
double jolt_body_create_def(double world, const gm_structs::JoltBodyDef& def)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    const auto num = [](const std::optional<double>& v, double other) { return v.value_or(other); };
    const double shape = num(def.shape, 0);
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return 0;
    for (const std::optional<double>* v : {&def.x, &def.y, &def.z, &def.rx, &def.ry, &def.rz, &def.qx, &def.qy, &def.qz, &def.qw, &def.velocity_x, &def.velocity_y, &def.velocity_z, &def.turn_x, &def.turn_y, &def.turn_z,
                                           &def.type, &def.slot, &def.layer, &def.mask, &def.group, &def.events, &def.friction, &def.bounce, &def.mass, &def.gravity_scale, &def.linear_damping, &def.angular_damping})
        if (v->has_value() && !isNumber(**v))
        {
            fail(e::Error::InvalidArgument, "a field of the JoltBodyDef is not a number");
            return 0;
        }
    BodyProps p;
    p.shape = s->shape.GetPtr();
    p.shapeHandle = shape;
    const double type = num(def.type, e::Body::Dynamic), slot = num(def.slot, -1), group = num(def.group, 0), events = num(def.events, 0), friction = num(def.friction, 0.5), bounce = num(def.bounce, 0);
    const double mass = num(def.mass, 0), linear = num(def.linear_damping, 0.05), angular = num(def.angular_damping, 0.05);
    if (!inRange(type, e::Body::Static, e::Body::Dynamic, "type") || !inRange(slot, -1, 1e8, "slot") || !inRange(group, 0, 4e9, "group") || !inRange(events, 0, 3, "events") || !inRange(friction, 0, 1e6, "friction") ||
        !inRange(bounce, 0, 1, "bounce") || !inRange(mass, 0, 1e12, "mass") || !inRange(linear, 0, 1e6, "linear_damping") || !inRange(angular, 0, 1e6, "angular_damping"))
        return 0;
    p.type = static_cast<int>(type);
    p.user = num(def.user, 0);
    p.slot = static_cast<int>(slot);
    p.layer = bits30(num(def.layer, 1));
    p.mask = bits30(num(def.mask, -1));
    p.group = static_cast<std::uint32_t>(group);
    p.sensor = def.sensor.value_or(false);
    p.events = static_cast<int>(events);
    p.friction = static_cast<float>(friction);
    p.bounce = static_cast<float>(bounce);
    p.mass = static_cast<float>(mass);
    p.gravityScale = static_cast<float>(num(def.gravity_scale, 1));
    p.linearDamping = static_cast<float>(linear);
    p.angularDamping = static_cast<float>(angular);
    p.bullet = def.bullet.value_or(false);
    p.allowSleep = def.allow_sleep.value_or(true);
    p.internalEdges = def.internal_edges.value_or(false);
    Quat rot;
    if (def.qx || def.qy || def.qz || def.qw)
    {
        rot = Quat(static_cast<float>(num(def.qx, 0)), static_cast<float>(num(def.qy, 0)), static_cast<float>(num(def.qz, 0)), static_cast<float>(num(def.qw, 0)));
        if (rot.LengthSq() < 1e-12f)
        {
            fail(e::Error::InvalidArgument, "the quaternion has no direction");
            return 0;
        }
        rot = rot.Normalized();
    }
    else
        rot = fromAngles(num(def.rx, 0), num(def.ry, 0), num(def.rz, 0));
    const auto b = makeBody(w, p, metres(num(def.x, 0), num(def.y, 0), num(def.z, 0)), rot, !def.asleep.value_or(false));
    if (b == nullptr)
        return 0;
    const Vec3 velocity = metres(num(def.velocity_x, 0), num(def.velocity_y, 0), num(def.velocity_z, 0)), turn = turnIn(num(def.turn_x, 0), num(def.turn_y, 0), num(def.turn_z, 0));
    if (p.type != e::Body::Static && (velocity != Vec3::sZero() || turn != Vec3::sZero()))
        w->bi().SetLinearAndAngularVelocity(b->id, velocity, turn);
    return b->handle;
}
std::int32_t jolt_body_create_many(double world, double shape, std::int32_t type, GMBuf buffer, std::int32_t offset, std::int32_t count, std::int32_t first_slot, GMBuf handles, std::int32_t handles_offset)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    if (!inRange(type, e::Body::Static, e::Body::Dynamic, "type") || !inRange(count, 0, 1000000, "count") || !inRange(first_slot, -1, 1e8, "first_slot"))
        return 0;
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return 0;
    const std::size_t in = static_cast<std::size_t>(count) * 24, out = static_cast<std::size_t>(count) * 8;
    const std::uint8_t* from = bytesAt(buffer, offset, in);
    std::uint8_t* to = from != nullptr ? bytesAt(handles, handles_offset, out) : nullptr;
    if (to == nullptr || count == 0)
        return 0;
    webReading(from, in);
    BodyProps p;
    p.shape = s->shape.GetPtr();
    p.shapeHandle = shape;
    p.type = type;
    if (!onlyStatic(p.shape))
        p.mass = massOf(p.shape).mMass;
    std::vector<double> made(static_cast<std::size_t>(count), 0.0);
    int n = 0;
    for (; n < count; n++)
    {
        const std::uint8_t* at = from + static_cast<std::size_t>(n) * 24;
        const Vec3 pos = readVec(at), turn = readVec(at + 12);
        if (!finiteVec(pos) || !finiteVec(turn))
        {
            fail(e::Error::InvalidData, "a number of body %d is not one", n);
            break;
        }
        p.slot = first_slot < 0 ? -1 : first_slot + n;
        const auto b = makeBody(w, p, pos * gMetres, fromAngles(static_cast<double>(turn.GetX()), static_cast<double>(turn.GetY()), static_cast<double>(turn.GetZ())), true);
        if (b == nullptr)
            break;
        made[static_cast<std::size_t>(n)] = b->handle;
    }
    std::memcpy(to, made.data(), out);
    webWritten(to, out);
    return n;
}
std::int32_t jolt_body_destroy(double body)
{
    BodyThing* b = freeBody(body);
    if (b == nullptr)
        return jolt_last_error_code();
    destroyBody(b);
    return succeed();
}

double jolt_body_get(double body, std::int32_t param)
{
    BodyThing* b = bodyOf(body);
    return b == nullptr ? 0 : getBody(b, param);
}
std::int32_t jolt_body_set(double body, std::int32_t param, double value)
{
    BodyThing* b = bodyOf(body);
    return b == nullptr ? jolt_last_error_code() : setBody(b, param, value);
}
std::optional<gm_structs::JoltTransform> jolt_body_get_transform(double body)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    Vec3 pos;
    Quat q;
    shownAt(b, pos, q);
    const gm_structs::JoltVec3 p = vecOut(pos * gUnits), r = vecOut(toAngles(q));
    return gm_structs::JoltTransform{p.x, p.y, p.z, r.x, r.y, r.z, static_cast<double>(q.GetX()), static_cast<double>(q.GetY()), static_cast<double>(q.GetZ()), static_cast<double>(q.GetW())};
}
std::optional<gm_structs::JoltVec3> jolt_body_get_center(double body)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    Vec3 pos;
    Quat q;
    shownAt(b, pos, q);
    return vecOut((pos + q * b->body->GetShape()->GetCenterOfMass()) * gUnits);
}
std::optional<gm_structs::JoltBounds> jolt_body_get_bounds(double body)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    return boundsOut(b->body->GetWorldSpaceBounds());
}

std::int32_t jolt_body_set_position(double body, double x, double y, double z)
{
    BodyThing* b = freeBody(body);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    placeBody(b, metres(x, y, z), b->body->GetRotation());
    return succeed();
}
std::int32_t jolt_body_set_rotation(double body, double rx, double ry, double rz)
{
    BodyThing* b = freeBody(body);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, rx, ry, rz);
    placeBody(b, Vec3(b->body->GetPosition()), fromAngles(rx, ry, rz));
    return succeed();
}
std::int32_t jolt_body_set_quaternion(double body, double qx, double qy, double qz, double qw)
{
    BodyThing* b = freeBody(body);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, qx, qy, qz, qw);
    const Quat q(static_cast<float>(qx), static_cast<float>(qy), static_cast<float>(qz), static_cast<float>(qw));
    if (q.LengthSq() < 1e-12f)
        return fail(e::Error::InvalidArgument, "the quaternion has no direction");
    placeBody(b, Vec3(b->body->GetPosition()), q.Normalized());
    return succeed();
}
std::int32_t jolt_body_move_to(double body, double x, double y, double z, double rx, double ry, double rz, double seconds)
{
    BodyThing* b = movableBody(body, false);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z, rx, ry, rz, seconds);
    if (b->props->type != e::Body::Kinematic)
        return fail(e::Error::NotSupported, "only kinematic bodies can be moved to a place");
    if (seconds <= 0)
        return fail(e::Error::InvalidArgument, "seconds must be more than 0");
    b->world->bi().MoveKinematic(b->id, metres(x, y, z), fromAngles(rx, ry, rz), static_cast<float>(seconds));
    return succeed();
}

std::int32_t jolt_body_set_velocity(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, false);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().SetLinearVelocity(b->id, metres(x, y, z));
    return succeed();
}
std::int32_t jolt_body_add_velocity(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, false);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().AddLinearVelocity(b->id, metres(x, y, z));
    return succeed();
}
std::int32_t jolt_body_set_turn(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, false);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().SetAngularVelocity(b->id, turnIn(x, y, z));
    return succeed();
}
std::optional<gm_structs::JoltVec3> jolt_body_get_velocity(double body)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    return vecOut(b->body->GetLinearVelocity() * gUnits);
}
std::optional<gm_structs::JoltVec3> jolt_body_get_turn(double body)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    return vecOut(turnOut(b->body->GetAngularVelocity()));
}
std::optional<gm_structs::JoltVec3> jolt_body_get_point_velocity(double body, double x, double y, double z)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    JT_NUMBERS(std::nullopt, x, y, z);
    return vecOut(b->body->GetPointVelocity(metres(x, y, z)) * gUnits);
}

std::int32_t jolt_body_impulse(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().AddImpulse(b->id, metres(x, y, z));
    return succeed();
}
std::int32_t jolt_body_impulse_at(double body, double x, double y, double z, double px, double py, double pz)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z, px, py, pz);
    b->world->bi().AddImpulse(b->id, metres(x, y, z), metres(px, py, pz));
    return succeed();
}
std::int32_t jolt_body_turn_impulse(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().AddAngularImpulse(b->id, metres(x, y, z) * -gMetres);
    return succeed();
}
std::int32_t jolt_body_force(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().AddForce(b->id, metres(x, y, z));
    return succeed();
}
std::int32_t jolt_body_force_at(double body, double x, double y, double z, double px, double py, double pz)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z, px, py, pz);
    b->world->bi().AddForce(b->id, metres(x, y, z), metres(px, py, pz));
    return succeed();
}
std::int32_t jolt_body_torque(double body, double x, double y, double z)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    b->world->bi().AddTorque(b->id, metres(x, y, z) * -gMetres);
    return succeed();
}
bool jolt_body_float(double body, double x, double y, double z, double nx, double ny, double nz, double buoyancy, double drag, double turn_drag, double flow_x, double flow_y, double flow_z, double seconds)
{
    BodyThing* b = movableBody(body, true);
    if (b == nullptr)
        return false;
    JT_NUMBERS(false, x, y, z, nx, ny, nz, buoyancy, drag, turn_drag, flow_x, flow_y, flow_z, seconds);
    const Vec3 n(static_cast<float>(nx), static_cast<float>(ny), static_cast<float>(nz));
    if (n.LengthSq() < 1e-12f || seconds <= 0 || b->isSoft())
    {
        fail(b->isSoft() ? e::Error::NotSupported : e::Error::InvalidArgument, b->isSoft() ? "soft bodies do not float" : "the normal has no direction, or seconds is not more than 0");
        return false;
    }
    return b->world->bi().ApplyBuoyancyImpulse(b->id, metres(x, y, z), n.Normalized(), static_cast<float>(buoyancy), static_cast<float>(drag), static_cast<float>(turn_drag), metres(flow_x, flow_y, flow_z),
                                               b->world->system.GetGravity(), static_cast<float>(seconds));
}

std::optional<gm_structs::JoltVec3> jolt_body_to_world(double body, double x, double y, double z)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    JT_NUMBERS(std::nullopt, x, y, z);
    Vec3 pos;
    Quat q;
    shownAt(b, pos, q);
    return vecOut((pos + q * metres(x, y, z)) * gUnits);
}
std::optional<gm_structs::JoltVec3> jolt_body_to_local(double body, double x, double y, double z)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return std::nullopt;
    JT_NUMBERS(std::nullopt, x, y, z);
    Vec3 pos;
    Quat q;
    shownAt(b, pos, q);
    return vecOut((q.Conjugated() * (metres(x, y, z) - pos)) * gUnits);
}

bool jolt_body_is_touching(double body, double body_b)
{
    const BodyThing* a = bodyOf(body);
    const BodyThing* b = a != nullptr ? bodyOf(body_b) : nullptr;
    if (b == nullptr || a->world != b->world)
        return false;
    return a->world->touching.count(pairKey(a->seq, b->seq)) != 0;
}
std::int32_t jolt_body_read_touching(double body, GMBuf buffer, std::int32_t offset)
{
    const BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return 0;
    std::vector<std::uint32_t> all;
    for (const auto& it : b->world->touching)
    {
        const std::uint32_t hi = static_cast<std::uint32_t>(it.first >> 32), lo = static_cast<std::uint32_t>(it.first);
        if (hi == b->seq || lo == b->seq)
            all.push_back(hi == b->seq ? lo : hi);
    }
    std::sort(all.begin(), all.end());
    std::uint8_t* p = bytesAt(buffer, offset, all.size() * 8);
    if (p == nullptr || all.empty())
        return 0;
    Writer out{p};
    for (const std::uint32_t seq : all)
        out.f64(b->world->handle + seq);
    webWritten(p, all.size() * 8);
    return static_cast<int>(all.size());
}
std::int32_t jolt_body_set_collision(double body, double body_b, bool collide)
{
    BodyThing* a = bodyOf(body);
    BodyThing* b = a != nullptr ? bodyOf(body_b) : nullptr;
    if (b == nullptr)
        return jolt_last_error_code();
    World* w = a->world;
    if (w != b->world || a == b)
        return fail(e::Error::InvalidArgument, "two different bodies of the same world are needed");
    const std::uint64_t key = pairKey(a->seq, b->seq);
    if (collide ? w->ignored.erase(key) != 0 : w->ignored.insert(key).second)
    {
        ignorePair(w, a->seq, b->seq, collide ? -1 : 1);
        w->changed();
        for (BodyThing* t : {a, b})
        {
            w->bi().InvalidateContactCache(t->id);
            if (t->props->type != e::Body::Static && t->body->IsInBroadPhase())
                w->bi().ActivateBody(t->id);
        }
    }
    return succeed();
}
