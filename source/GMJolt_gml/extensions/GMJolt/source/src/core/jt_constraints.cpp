// Constraints.
// Jolt measures how its second body moves, seen from the first one. That is b seen from a; and a seen from the world when there is no b.
#include "jt_core.h"

#include <Jolt/Physics/Constraints/ConeConstraint.h>
#include <Jolt/Physics/Constraints/DistanceConstraint.h>
#include <Jolt/Physics/Constraints/FixedConstraint.h>
#include <Jolt/Physics/Constraints/GearConstraint.h>
#include <Jolt/Physics/Constraints/HingeConstraint.h>
#include <Jolt/Physics/Constraints/PathConstraint.h>
#include <Jolt/Physics/Constraints/PathConstraintPathHermite.h>
#include <Jolt/Physics/Constraints/PointConstraint.h>
#include <Jolt/Physics/Constraints/PulleyConstraint.h>
#include <Jolt/Physics/Constraints/RackAndPinionConstraint.h>
#include <Jolt/Physics/Constraints/SixDOFConstraint.h>
#include <Jolt/Physics/Constraints/SliderConstraint.h>
#include <Jolt/Physics/Constraints/SwingTwistConstraint.h>

#include <algorithm>
#include <cfloat>

namespace gmjolt
{
namespace
{
using EAxis = SixDOFConstraintSettings::EAxis;
constexpr float kFree = 1e9f; // a limit beyond this is none

template <class T> T* as(const ConstraintThing* c) { return static_cast<T*>(c->joint.GetPtr()); }
bool severalAxes(int type) { return type == e::Constraint::SwingTwist || type == e::Constraint::SixDof; }
bool hasMotor(int type) { return type == e::Constraint::Hinge || type == e::Constraint::Slider || type == e::Constraint::Path || severalAxes(type); }
bool hasLimits(int type) { return type == e::Constraint::Distance || type == e::Constraint::Hinge || type == e::Constraint::Slider || type == e::Constraint::Cone || type == e::Constraint::Pulley || severalAxes(type); }
bool hasSpring(int type, int axis) { return type == e::Constraint::Distance || type == e::Constraint::Hinge || type == e::Constraint::Slider || (type == e::Constraint::SixDof && axis <= e::Axis::MoveZ); }
// What its numbers are: angles, or distances
bool turns(int type, int axis) { return type == e::Constraint::Hinge || type == e::Constraint::Cone || type == e::Constraint::Gear || type == e::Constraint::Rack || (severalAxes(type) && axis >= e::Axis::TurnX); }

// These axes turn the other way round than Jolt's, as all angles. (A hinge has its axis turned round instead)
bool flips(int type, int axis) { return severalAxes(type) && axis >= e::Axis::TurnX; }

float readLimit(double v, bool angle) { return angle ? radians(v) : v <= -static_cast<double>(kFree) ? -FLT_MAX : v >= static_cast<double>(kFree) ? FLT_MAX : metres(v); }
double writeLimit(float v, bool angle) { return angle ? static_cast<double>(degrees(v)) : v <= -kFree ? -static_cast<double>(kFree) : v >= kFree ? static_cast<double>(kFree) : units(v); }
float readForce(double v, bool torque) { return torque ? metres(v) * gMetres : metres(v); } // kg units / s^2, and kg units^2 / s^2
double writeForce(float v, bool torque) { return torque ? units(v) * static_cast<double>(gUnits) : units(v); }

SpringSettings spring(const AxisProps& p) { return SpringSettings(ESpringMode::FrequencyAndDamping, p.frequency, p.damping); }
void applyMotor(MotorSettings& m, const AxisProps& p)
{
    const float most = p.motorForce > 0 ? p.motorForce : FLT_MAX;
    m.mSpringSettings = SpringSettings(ESpringMode::FrequencyAndDamping, p.motorFrequency, p.motorDamping);
    m.SetForceLimit(most);
    m.SetTorqueLimit(most);
}

Body* joltBody(const std::shared_ptr<BodyThing>& b) { return b != nullptr ? b->body : &Body::sFixedToWorld; }
Vec3 anchor(const ConstraintThing* c, bool second)
{
    const Body* body = second ? c->joint->GetBody2() : c->joint->GetBody1();
    return body->GetCenterOfMassTransform() * (second ? c->joint->GetConstraintToBody2Matrix() : c->joint->GetConstraintToBody1Matrix()).GetTranslation();
}
Vec3 firstAxis(const ConstraintThing* c, bool second)
{
    const Body* body = second ? c->joint->GetBody2() : c->joint->GetBody1();
    return body->GetRotation() * (second ? c->joint->GetConstraintToBody2Matrix() : c->joint->GetConstraintToBody1Matrix()).GetAxisX();
}
float halfAngle(float sine, float cosine) { return 2 * ATan2(sine, cosine); }
float valueOf(const ConstraintThing* c, int axis)
{
    switch (c->type)
    {
        case e::Constraint::Distance: return (anchor(c, true) - anchor(c, false)).Length();
        case e::Constraint::Hinge: return as<HingeConstraint>(c)->GetCurrentAngle();
        case e::Constraint::Slider: return as<SliderConstraint>(c)->GetCurrentPosition();
        case e::Constraint::Cone: return ACos(Clamp(firstAxis(c, false).Dot(firstAxis(c, true)), -1.0f, 1.0f));
        case e::Constraint::Pulley: return (anchor(c, false) - c->fixed[0]).Length() + c->ratio * (anchor(c, true) - c->fixed[1]).Length();
        case e::Constraint::Path: return as<PathConstraint>(c)->GetPathFraction();
        case e::Constraint::SwingTwist:
        case e::Constraint::SixDof:
        {
            if (axis <= e::Axis::MoveZ)
            {
                const Body* body = c->joint->GetBody1();
                const Mat44 frame = body->GetCenterOfMassTransform() * c->joint->GetConstraintToBody1Matrix();
                return frame.Multiply3x3Transposed(anchor(c, true) - anchor(c, false))[static_cast<uint>(axis)];
            }
            Quat q = c->type == e::Constraint::SixDof ? as<SixDOFConstraint>(c)->GetRotationInConstraintSpace() : as<SwingTwistConstraint>(c)->GetRotationInConstraintSpace();
            Quat swing, twist;
            q.EnsureWPositive().GetSwingTwist(swing, twist);
            return axis == e::Axis::TurnX ? halfAngle(twist.GetX(), twist.GetW()) : axis == e::Axis::TurnY ? halfAngle(swing.GetY(), swing.GetW()) : halfAngle(swing.GetZ(), swing.GetW());
        }
        default: return 0;
    }
}

float square(float v) { return v * v; }
// The impulses of the last (sub)step
void impulses(const ConstraintThing* c, float& force, float& torque)
{
    float f = 0, t = 0;
    switch (c->type)
    {
        case e::Constraint::Fixed: f = as<FixedConstraint>(c)->GetTotalLambdaPosition().LengthSq(); t = as<FixedConstraint>(c)->GetTotalLambdaRotation().LengthSq(); break;
        case e::Constraint::Point: f = as<PointConstraint>(c)->GetTotalLambdaPosition().LengthSq(); break;
        case e::Constraint::Distance: f = square(as<DistanceConstraint>(c)->GetTotalLambdaPosition()); break;
        case e::Constraint::Hinge:
        {
            const HingeConstraint* j = as<HingeConstraint>(c);
            const Vector<2> r = j->GetTotalLambdaRotation();
            f = j->GetTotalLambdaPosition().LengthSq();
            t = square(r[0]) + square(r[1]) + square(j->GetTotalLambdaRotationLimits() + j->GetTotalLambdaMotor());
            break;
        }
        case e::Constraint::Slider:
        {
            const SliderConstraint* j = as<SliderConstraint>(c);
            const Vector<2> p = j->GetTotalLambdaPosition();
            f = square(p[0]) + square(p[1]) + square(j->GetTotalLambdaPositionLimits() + j->GetTotalLambdaMotor());
            t = j->GetTotalLambdaRotation().LengthSq();
            break;
        }
        case e::Constraint::Cone: f = as<ConeConstraint>(c)->GetTotalLambdaPosition().LengthSq(); t = square(as<ConeConstraint>(c)->GetTotalLambdaRotation()); break;
        case e::Constraint::SwingTwist:
        {
            const SwingTwistConstraint* j = as<SwingTwistConstraint>(c);
            f = j->GetTotalLambdaPosition().LengthSq();
            t = (Vec3(j->GetTotalLambdaTwist(), j->GetTotalLambdaSwingY(), j->GetTotalLambdaSwingZ()) + j->GetTotalLambdaMotor()).LengthSq();
            break;
        }
        case e::Constraint::SixDof:
        {
            const SixDOFConstraint* j = as<SixDOFConstraint>(c);
            f = (j->GetTotalLambdaPosition() + j->GetTotalLambdaMotorTranslation()).LengthSq();
            t = (j->GetTotalLambdaRotation() + j->GetTotalLambdaMotorRotation()).LengthSq();
            break;
        }
        case e::Constraint::Pulley: f = square(as<PulleyConstraint>(c)->GetTotalLambdaPosition()); break;
        case e::Constraint::Gear: t = square(as<GearConstraint>(c)->GetTotalLambda()); break;
        case e::Constraint::Rack: t = square(as<RackAndPinionConstraint>(c)->GetTotalLambda()); break;
        case e::Constraint::Path:
        {
            const PathConstraint* j = as<PathConstraint>(c);
            const Vector<2> p = j->GetTotalLambdaPosition(), h = j->GetTotalLambdaRotationHinge();
            f = square(p[0]) + square(p[1]) + square(j->GetTotalLambdaPositionLimits() + j->GetTotalLambdaMotor());
            t = square(h[0]) + square(h[1]) + j->GetTotalLambdaRotation().LengthSq();
            break;
        }
        default: break;
    }
    force = std::sqrt(f);
    torque = std::sqrt(t);
}

void wakeBodies(const ConstraintThing* c)
{
    for (BodyThing* b : {c->a.get(), c->b.get()})
        if (b != nullptr && b->props->type != e::Body::Static && b->body->IsInBroadPhase())
            b->world->bi().ActivateBody(b->id);
}
bool bothEnabled(const ConstraintThing* c) { return (c->a == nullptr || c->a->props->enabled) && (c->b == nullptr || c->b->props->enabled); }
std::shared_ptr<BodyThing> sharedBody(BodyThing* b) { return std::static_pointer_cast<BodyThing>(refOf(b)); }
std::shared_ptr<ConstraintThing> sharedConstraint(ConstraintThing* c) { return std::static_pointer_cast<ConstraintThing>(refOf(c)); }

// The bodies of a new constraint. nullptr + fail
std::shared_ptr<ConstraintThing> newConstraint(int type, double a, double b)
{
    succeed();
    if (a == 0 && b == 0)
    {
        fail(e::Error::InvalidArgument, "a constraint needs a body");
        return nullptr;
    }
    BodyThing *ta = nullptr, *tb = nullptr;
    if ((a != 0 && (ta = bodyOf(a)) == nullptr) || (b != 0 && (tb = bodyOf(b)) == nullptr))
        return nullptr;
    if (ta == tb || (ta != nullptr && tb != nullptr && ta->world != tb->world))
    {
        fail(e::Error::InvalidArgument, "two different bodies of the same world are needed");
        return nullptr;
    }
    if ((ta != nullptr && ta->isSoft()) || (tb != nullptr && tb->isSoft()))
    {
        fail(e::Error::NotSupported, "constraints can't hold soft bodies: use jolt_soft_def_pin and jolt_soft_move_vertex");
        return nullptr;
    }
    auto c = std::make_shared<ConstraintThing>();
    c->type = type;
    if (ta != nullptr)
        c->a = sharedBody(ta);
    if (tb != nullptr)
        c->b = sharedBody(tb);
    return c;
}
void connect(const std::shared_ptr<ConstraintThing>& c, const TwoBodyConstraintSettings& s)
{
    Body *one = joltBody(c->b != nullptr ? c->a : nullptr), *two = joltBody(c->b != nullptr ? c->b : c->a);
    c->joint = s.Create(*one, *two);
    c->start = one->GetRotation().Conjugated() * two->GetRotation();
}
bool axisFrom(double x, double y, double z, Vec3& out)
{
    const Vec3 v(static_cast<float>(x), static_cast<float>(y), static_cast<float>(z));
    if (v.LengthSq() < 1e-12f)
    {
        fail(e::Error::InvalidArgument, "the axis has no direction");
        return false;
    }
    out = v.Normalized();
    return true;
}
World* worldOfBodies(const ConstraintThing* c) { return c->a != nullptr ? c->a->world : c->b->world; }
double finish(const std::shared_ptr<ConstraintThing>& c) { return addConstraint(worldOfBodies(c.get()), c); }
} // namespace

// ---------------------------------------------------------------------------------------------------------------- their life
void attachConstraint(ConstraintThing* c)
{
    for (BodyThing* b : {c->a.get(), c->b.get()})
        if (b != nullptr)
            b->links++;
    for (ConstraintThing* t : {c->first.get(), c->second.get()})
        if (t != nullptr)
            t->coupled++;
    if (!c->props->collide && c->a != nullptr && c->b != nullptr)
        ignorePair(c->world, c->a->seq, c->b->seq, 1);
}
void detachConstraint(ConstraintThing* c)
{
    for (BodyThing* b : {c->a.get(), c->b.get()})
        if (b != nullptr)
            b->links--;
    for (ConstraintThing* t : {c->first.get(), c->second.get()})
        if (t != nullptr)
            t->coupled--;
    if (!c->props->collide && c->a != nullptr && c->b != nullptr)
        ignorePair(c->world, c->a->seq, c->b->seq, -1);
}
static void collisionsChanged(const ConstraintThing* c) // the pair starts or stops to collide
{
    if (c->a != nullptr && c->b != nullptr)
        for (BodyThing* b : {c->a.get(), c->b.get()})
            c->world->bi().InvalidateContactCache(b->id);
}
double addConstraint(World* w, const std::shared_ptr<ConstraintThing>& c)
{
    w->add(c);
    attachConstraint(c.get());
    applyConstraint(c.get());
    w->system.AddConstraint(c->joint);
    if (!c->props->collide)
        collisionsChanged(c.get());
    wakeBodies(c.get());
    return c->handle;
}
void destroyConstraint(ConstraintThing* c)
{
    World* w = c->world;
    const ThingRef keep = refOf(c);
    if (c->coupled > 0)
    {
        std::vector<ThingRef> gears;
        for (const auto& it : w->things)
            if (it.second->kind == e::Kind::Constraint)
            {
                const ConstraintThing* t = static_cast<const ConstraintThing*>(it.second.get());
                if (t->first.get() == c || t->second.get() == c)
                    gears.push_back(it.second);
            }
        std::sort(gears.begin(), gears.end(), [](const ThingRef& x, const ThingRef& y) { return x->seq < y->seq; });
        for (const ThingRef& t : gears)
            destroyConstraint(static_cast<ConstraintThing*>(t.get()));
    }
    w->system.RemoveConstraint(c->joint);
    detachConstraint(c);
    if (!c->props->collide)
        collisionsChanged(c);
    wakeBodies(c);
    w->forget(c);
}
void refreshLinks(BodyThing* b) // after it was enabled or disabled
{
    if (b->links == 0)
        return;
    for (const auto& it : b->world->things)
        if (it.second->kind == e::Kind::Constraint)
        {
            ConstraintThing* c = static_cast<ConstraintThing*>(it.second.get());
            if (c->a.get() == b || c->b.get() == b)
                c->joint->SetEnabled(c->props->enabled && bothEnabled(c));
        }
}

// Brings Jolt's constraint to the settings
void applyConstraint(ConstraintThing* c)
{
    const ConstraintProps& p = *c->props;
    const AxisProps& one = p.axis[0];
    c->joint->SetEnabled(p.enabled && bothEnabled(c));
    c->joint->SetConstraintPriority(static_cast<uint32>(p.priority));
    c->joint->SetNumVelocityStepsOverride(static_cast<uint>(p.velocityIterations));
    c->joint->SetNumPositionStepsOverride(static_cast<uint>(p.positionIterations));
    switch (c->type)
    {
        case e::Constraint::Distance:
            as<DistanceConstraint>(c)->SetDistance(one.lo, std::max(one.lo, one.hi));
            as<DistanceConstraint>(c)->SetLimitsSpringSettings(spring(one));
            break;
        case e::Constraint::Hinge:
        {
            HingeConstraint* j = as<HingeConstraint>(c);
            j->SetLimits(one.lo, one.hi);
            j->SetLimitsSpringSettings(spring(one));
            j->SetMaxFrictionTorque(one.friction);
            applyMotor(j->GetMotorSettings(), one);
            break;
        }
        case e::Constraint::Slider:
        {
            SliderConstraint* j = as<SliderConstraint>(c);
            const bool any = one.lo != 0 || one.hi != 0;
            j->SetLimits(any ? one.lo : -FLT_MAX, any ? one.hi : FLT_MAX);
            j->SetLimitsSpringSettings(spring(one));
            j->SetMaxFrictionForce(one.friction);
            applyMotor(j->GetMotorSettings(), one);
            break;
        }
        case e::Constraint::Cone: as<ConeConstraint>(c)->SetHalfConeAngle(one.hi); break;
        case e::Constraint::SwingTwist:
        {
            SwingTwistConstraint* j = as<SwingTwistConstraint>(c);
            const AxisProps &x = p.axis[e::Axis::TurnX], &y = p.axis[e::Axis::TurnY], &z = p.axis[e::Axis::TurnZ];
            j->SetTwistMaxAngle(JPH_PI); // never less than the minimum, not even in between
            j->SetTwistMinAngle(x.lo);
            j->SetTwistMaxAngle(std::max(x.lo, x.hi));
            j->SetPlaneHalfConeAngle(y.hi);
            j->SetNormalHalfConeAngle(z.hi);
            j->SetMaxFrictionTorque(x.friction);
            applyMotor(j->GetTwistMotorSettings(), x);
            applyMotor(j->GetSwingMotorSettings(), y);
            break;
        }
        case e::Constraint::SixDof:
        {
            SixDOFConstraint* j = as<SixDOFConstraint>(c);
            Vec3 lo[2], hi[2];
            for (int i = 0; i < 6; i++)
            {
                const AxisProps& a = p.axis[i];
                lo[i / 3].SetComponent(static_cast<uint32>(i % 3), a.lo);
                hi[i / 3].SetComponent(static_cast<uint32>(i % 3), std::max(a.lo, a.hi));
                j->SetMaxFriction(static_cast<EAxis>(i), a.friction);
                applyMotor(j->GetMotorSettings(static_cast<EAxis>(i)), a);
                if (i < 3)
                    j->SetLimitsSpringSettings(static_cast<EAxis>(i), spring(a));
            }
            j->SetTranslationLimits(lo[0], hi[0]);
            j->SetRotationLimits(lo[1], hi[1]);
            break;
        }
        case e::Constraint::Pulley: as<PulleyConstraint>(c)->SetLength(one.lo, std::max(one.lo, one.hi)); break;
        case e::Constraint::Path:
            as<PathConstraint>(c)->SetMaxFrictionForce(one.friction);
            applyMotor(as<PathConstraint>(c)->GetPositionMotorSettings(), one);
            break;
        default: break;
    }
    // The list of those that can break
    std::vector<ConstraintThing*>& list = c->world->breakable;
    const auto at = std::lower_bound(list.begin(), list.end(), c->seq, [](const ConstraintThing* x, std::uint32_t seq) { return x->seq < seq; });
    const bool in = at != list.end() && *at == c, should = p.breakForce > 0 || p.breakTorque > 0;
    if (should && !in)
        list.insert(at, c);
    else if (in && !should)
        list.erase(at);
}

void checkBreaks(World* w, float seconds)
{
    const float rate = static_cast<float>(w->pod.subSteps) / seconds;
    w->pod.lastRate = rate;
    std::vector<ThingRef> broken;
    for (ConstraintThing* c : w->breakable)
    {
        if (!c->joint->GetEnabled())
            continue;
        const ConstraintProps& p = *c->props;
        float force, torque;
        impulses(c, force, torque);
        force *= rate;
        torque *= rate;
        if (!((p.breakForce > 0 && force > p.breakForce) || (p.breakTorque > 0 && torque > p.breakTorque)))
            continue;
        Event ev = {};
        ev.event = e::Event::Break;
        ev.step = w->eventStep;
        ev.a = c->handle;
        ev.userA = p.user;
        ev.point = anchor(c, false);
        ev.normal = Vec3::sZero();
        ev.speed = force;
        sendEvent(w, ev);
        broken.push_back(refOf(c));
    }
    for (const ThingRef& c : broken)
        if (c->alive)
            destroyConstraint(static_cast<ConstraintThing*>(c.get()));
}

std::shared_ptr<ConstraintThing> makeSwingTwist(const std::shared_ptr<BodyThing>& a, const std::shared_ptr<BodyThing>& b, Vec3Arg at, Vec3Arg twist, Vec3Arg plane, float swingY, float swingZ, float twistMin, float twistMax)
{
    auto c = std::make_shared<ConstraintThing>();
    c->type = e::Constraint::SwingTwist;
    c->a = a;
    c->b = b;
    ConstraintProps& p = c->props.edit();
    p.axis[e::Axis::TurnX].lo = twistMin;
    p.axis[e::Axis::TurnX].hi = twistMax;
    p.axis[e::Axis::TurnY].lo = -swingY;
    p.axis[e::Axis::TurnY].hi = swingY;
    p.axis[e::Axis::TurnZ].lo = -swingZ;
    p.axis[e::Axis::TurnZ].hi = swingZ;
    SwingTwistConstraintSettings s;
    s.mPosition1 = s.mPosition2 = at;
    s.mTwistAxis1 = s.mTwistAxis2 = twist;
    s.mPlaneAxis1 = s.mPlaneAxis2 = plane;
    connect(c, s);
    return c;
}

// ---------------------------------------------------------------------------------------------------------------- settings
// axis < 0: of the constraint itself
static double getConstraint(const ConstraintThing* c, int param, int axis)
{
    const ConstraintProps& p = *c->props;
    const bool several = severalAxes(c->type);
    const int i = axis >= 0 ? axis : several ? static_cast<int>(e::Axis::TurnX) : 0;
    const AxisProps& a = p.axis[i];
    const bool angle = turns(c->type, i);
    const auto no = [] {
        fail(e::Error::NotSupported, "this constraint has no such parameter");
        return 0.0;
    };
    switch (param)
    {
        case e::ConstraintParam::Type: return c->type;
        case e::ConstraintParam::User: return p.user;
        case e::ConstraintParam::World: return c->world->handle;
        case e::ConstraintParam::BodyA: return c->a != nullptr ? c->a->handle : 0;
        case e::ConstraintParam::BodyB: return c->b != nullptr ? c->b->handle : 0;
        case e::ConstraintParam::Enabled: return p.enabled;
        case e::ConstraintParam::Collide: return p.collide;
        case e::ConstraintParam::Min: return hasLimits(c->type) ? writeLimit(flips(c->type, i) ? -a.hi : a.lo, angle) : no();
        case e::ConstraintParam::Max: return hasLimits(c->type) ? writeLimit(flips(c->type, i) ? -a.lo : a.hi, angle) : no();
        case e::ConstraintParam::LimitFrequency: return hasSpring(c->type, i) ? static_cast<double>(a.frequency) : no();
        case e::ConstraintParam::LimitDamping: return hasSpring(c->type, i) ? static_cast<double>(a.damping) : no();
        case e::ConstraintParam::Friction: return hasMotor(c->type) ? writeForce(a.friction, angle) : no();
        case e::ConstraintParam::MotorFrequency: return hasMotor(c->type) ? static_cast<double>(a.motorFrequency) : no();
        case e::ConstraintParam::MotorDamping: return hasMotor(c->type) ? static_cast<double>(a.motorDamping) : no();
        case e::ConstraintParam::MotorForce: return hasMotor(c->type) ? writeForce(a.motorForce, angle) : no();
        case e::ConstraintParam::Motor:
            switch (c->type)
            {
                case e::Constraint::Hinge: return static_cast<int>(as<HingeConstraint>(c)->GetMotorState());
                case e::Constraint::Slider: return static_cast<int>(as<SliderConstraint>(c)->GetMotorState());
                case e::Constraint::Path: return static_cast<int>(as<PathConstraint>(c)->GetPositionMotorState());
                case e::Constraint::SwingTwist: return static_cast<int>(i == e::Axis::TurnX ? as<SwingTwistConstraint>(c)->GetTwistMotorState() : as<SwingTwistConstraint>(c)->GetSwingMotorState());
                case e::Constraint::SixDof: return static_cast<int>(as<SixDOFConstraint>(c)->GetMotorState(static_cast<EAxis>(i)));
                default: return no();
            }
        case e::ConstraintParam::MotorSpeed:
            switch (c->type)
            {
                case e::Constraint::Hinge: return static_cast<double>(degrees(as<HingeConstraint>(c)->GetTargetAngularVelocity()));
                case e::Constraint::Slider: return units(as<SliderConstraint>(c)->GetTargetVelocity());
                case e::Constraint::Path: return units(as<PathConstraint>(c)->GetTargetVelocity());
                case e::Constraint::SwingTwist: return static_cast<double>(turnOut(as<SwingTwistConstraint>(c)->GetTargetAngularVelocityCS())[static_cast<uint>(i % 3)]);
                case e::Constraint::SixDof:
                    return i < 3 ? units(as<SixDOFConstraint>(c)->GetTargetVelocityCS()[static_cast<uint>(i)]) : static_cast<double>(turnOut(as<SixDOFConstraint>(c)->GetTargetAngularVelocityCS())[static_cast<uint>(i - 3)]);
                default: return no();
            }
        case e::ConstraintParam::MotorTarget:
            switch (c->type)
            {
                case e::Constraint::Hinge: return static_cast<double>(degrees(as<HingeConstraint>(c)->GetTargetAngle()));
                case e::Constraint::Slider: return units(as<SliderConstraint>(c)->GetTargetPosition());
                case e::Constraint::Path: return static_cast<double>(as<PathConstraint>(c)->GetTargetPathFraction());
                case e::Constraint::SixDof: return i < 3 ? units(as<SixDOFConstraint>(c)->GetTargetPositionCS()[static_cast<uint>(i)]) : no();
                default: return no();
            }
        case e::ConstraintParam::Value:
        {
            if (c->type == e::Constraint::Fixed || c->type == e::Constraint::Point || c->type == e::Constraint::Gear || c->type == e::Constraint::Rack)
                return no();
            const float v = flips(c->type, i) ? -valueOf(c, i) : valueOf(c, i);
            return c->type == e::Constraint::Path ? static_cast<double>(v) : angle ? static_cast<double>(degrees(v)) : units(v);
        }
        case e::ConstraintParam::Force:
        case e::ConstraintParam::Torque:
        {
            float force, torque;
            impulses(c, force, torque);
            const bool turn = param == e::ConstraintParam::Torque;
            return writeForce((turn ? torque : force) * c->world->pod.lastRate, turn);
        }
        case e::ConstraintParam::BreakForce: return writeForce(p.breakForce, false);
        case e::ConstraintParam::BreakTorque: return writeForce(p.breakTorque, true);
        case e::ConstraintParam::Ratio: return c->type == e::Constraint::Rack ? static_cast<double>(degrees(c->ratio) * gMetres) : c->type == e::Constraint::Gear || c->type == e::Constraint::Pulley ? static_cast<double>(c->ratio) : no();
        case e::ConstraintParam::Priority: return p.priority;
        case e::ConstraintParam::VelocityIterations: return p.velocityIterations;
        case e::ConstraintParam::PositionIterations: return p.positionIterations;
        default: fail(e::Error::InvalidArgument, "%d is not a JoltConstraintParam", param); return 0;
    }
}

static int setConstraint(ConstraintThing* c, int param, double value, int axis)
{
    constexpr int bad = e::Error::InvalidArgument;
    JT_NUMBERS(bad, value);
    if (param < 0 || param > e::ConstraintParam::PositionIterations)
        return fail(bad, "%d is not a JoltConstraintParam", param);
    const int type = c->type;
    const bool several = severalAxes(type);
    const int i = axis >= 0 ? axis : several ? static_cast<int>(e::Axis::TurnX) : 0;
    const bool angle = turns(type, i);
    const auto no = [] { return fail(e::Error::NotSupported, "this constraint has no such parameter"); };
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltConstraintParam"); };

    // The motor is a state of Jolt's constraint
    if (param == e::ConstraintParam::Motor)
    {
        if (!hasMotor(type))
            return no();
        if (!range(0, 3))
            return bad;
        const EMotorState m = static_cast<EMotorState>(static_cast<int>(value));
        switch (type)
        {
            case e::Constraint::Hinge: as<HingeConstraint>(c)->SetMotorState(m); break;
            case e::Constraint::Slider: as<SliderConstraint>(c)->SetMotorState(m); break;
            case e::Constraint::Path: as<PathConstraint>(c)->SetPositionMotorState(m); break;
            case e::Constraint::SwingTwist:
                if (axis < 0 || axis == e::Axis::TurnX) as<SwingTwistConstraint>(c)->SetTwistMotorState(m);
                if (axis < 0 || axis != e::Axis::TurnX) as<SwingTwistConstraint>(c)->SetSwingMotorState(m);
                break;
            default:
                for (int k = axis < 0 ? 0 : axis; k < (axis < 0 ? 6 : axis + 1); k++)
                    as<SixDOFConstraint>(c)->SetMotorState(static_cast<EAxis>(k), m);
        }
        wakeBodies(c);
        return succeed();
    }
    if (param == e::ConstraintParam::MotorSpeed)
    {
        const float turn = flips(type, i) ? -radians(value) : radians(value), move = metres(value);
        switch (type)
        {
            case e::Constraint::Hinge: as<HingeConstraint>(c)->SetTargetAngularVelocity(turn); break;
            case e::Constraint::Slider: as<SliderConstraint>(c)->SetTargetVelocity(move); break;
            case e::Constraint::Path: as<PathConstraint>(c)->SetTargetVelocity(move); break;
            case e::Constraint::SwingTwist:
            {
                Vec3 v = as<SwingTwistConstraint>(c)->GetTargetAngularVelocityCS();
                v.SetComponent(static_cast<uint32>(i % 3), turn);
                as<SwingTwistConstraint>(c)->SetTargetAngularVelocityCS(v);
                break;
            }
            case e::Constraint::SixDof:
            {
                SixDOFConstraint* j = as<SixDOFConstraint>(c);
                Vec3 v = i < 3 ? j->GetTargetVelocityCS() : j->GetTargetAngularVelocityCS();
                v.SetComponent(static_cast<uint32>(i % 3), i < 3 ? move : turn);
                if (i < 3)
                    j->SetTargetVelocityCS(v);
                else
                    j->SetTargetAngularVelocityCS(v);
                break;
            }
            default: return no();
        }
        wakeBodies(c);
        return succeed();
    }
    if (param == e::ConstraintParam::MotorTarget)
    {
        switch (type)
        {
            case e::Constraint::Hinge: as<HingeConstraint>(c)->SetTargetAngle(radians(value)); break;
            case e::Constraint::Slider: as<SliderConstraint>(c)->SetTargetPosition(metres(value)); break;
            case e::Constraint::Path:
            {
                PathConstraint* j = as<PathConstraint>(c);
                if (!j->GetPath()->IsLooping() && !range(0, static_cast<double>(j->GetPath()->GetPathMaxFraction())))
                    return bad;
                j->SetTargetPathFraction(static_cast<float>(value));
                break;
            }
            case e::Constraint::SixDof:
                if (i < 3)
                {
                    Vec3 v = as<SixDOFConstraint>(c)->GetTargetPositionCS();
                    v.SetComponent(static_cast<uint32>(i), metres(value));
                    as<SixDOFConstraint>(c)->SetTargetPositionCS(v);
                    break;
                }
                [[fallthrough]];
            case e::Constraint::SwingTwist: return fail(e::Error::NotSupported, "set the rotation it turns to with jolt_constraint_set_target");
            default: return no();
        }
        wakeBodies(c);
        return succeed();
    }

    const std::shared_ptr<ConstraintProps> before = c->props.p;
    ConstraintProps& p = c->props.edit();
    const auto undo = [&](int code) {
        c->props.p = before;
        return code;
    };
    // Without an axis: all of them
    const int from = axis < 0 && several ? (type == e::Constraint::SwingTwist ? 3 : 0) : i, to = axis < 0 && several ? 6 : i + 1;
    const auto each = [&](float AxisProps::*field, auto convert) {
        for (int k = from; k < to; k++)
            p.axis[k].*field = convert(turns(type, k));
    };
    const auto plain = [&](bool) { return static_cast<float>(value); };
    const auto force = [&](bool turn) { return readForce(value, turn); };
    switch (param)
    {
        case e::ConstraintParam::User: p.user = value; break;
        case e::ConstraintParam::Enabled: p.enabled = value != 0; break;
        case e::ConstraintParam::Collide:
        {
            const bool on = value != 0;
            if (on != before->collide)
            {
                p.collide = on;
                if (c->a != nullptr && c->b != nullptr)
                    ignorePair(c->world, c->a->seq, c->b->seq, on ? -1 : 1);
                collisionsChanged(c);
            }
            break;
        }
        case e::ConstraintParam::Min:
        case e::ConstraintParam::Max:
        {
            if (!hasLimits(type))
                return undo(no());
            if (several && axis < 0)
                return undo(fail(bad, "which axis? Use jolt_constraint_set_axis"));
            const bool low = param == e::ConstraintParam::Min;
            AxisProps& a = p.axis[i];
            switch (type)
            {
                case e::Constraint::Hinge: if (!(low ? range(-180, 0) : range(0, 180))) return undo(bad); break;
                case e::Constraint::Slider: if (!(low ? range(-1e12, 0) : range(0, 1e12))) return undo(bad); break;
                case e::Constraint::Distance:
                case e::Constraint::Pulley: if (!range(0, 1e12)) return undo(bad); break;
                case e::Constraint::Cone: if (low) return undo(no()); if (!range(0, 180)) return undo(bad); break;
                default: if (angle && !range(-180, 180)) return undo(bad); break;
            }
            if (flips(type, i))
                (low ? a.hi : a.lo) = -readLimit(value, true);
            else
                (low ? a.lo : a.hi) = readLimit(value, angle);
            if (type == e::Constraint::SwingTwist && i != e::Axis::TurnX) // the same to both sides
            {
                a.hi = std::abs(readLimit(value, true));
                a.lo = -a.hi;
            }
            break;
        }
        case e::ConstraintParam::LimitFrequency:
        case e::ConstraintParam::LimitDamping:
            if (!hasSpring(type, i) && !(type == e::Constraint::SixDof && axis < 0)) return undo(no());
            if (!range(0, 1e6)) return undo(bad);
            each(param == e::ConstraintParam::LimitFrequency ? &AxisProps::frequency : &AxisProps::damping, plain);
            break;
        case e::ConstraintParam::Friction: if (!hasMotor(type)) return undo(no()); if (!range(0, 1e12)) return undo(bad); each(&AxisProps::friction, force); break;
        case e::ConstraintParam::MotorFrequency: if (!hasMotor(type)) return undo(no()); if (!range(1e-3, 1e6)) return undo(bad); each(&AxisProps::motorFrequency, plain); break;
        case e::ConstraintParam::MotorDamping: if (!hasMotor(type)) return undo(no()); if (!range(0, 1e6)) return undo(bad); each(&AxisProps::motorDamping, plain); break;
        case e::ConstraintParam::MotorForce: if (!hasMotor(type)) return undo(no()); if (!range(0, 1e12)) return undo(bad); each(&AxisProps::motorForce, force); break;
        case e::ConstraintParam::BreakForce: if (!range(0, 1e12)) return undo(bad); p.breakForce = readForce(value, false); break;
        case e::ConstraintParam::BreakTorque: if (!range(0, 1e12)) return undo(bad); p.breakTorque = readForce(value, true); break;
        case e::ConstraintParam::Priority: if (!range(0, 1e9)) return undo(bad); p.priority = static_cast<int>(value); break;
        case e::ConstraintParam::VelocityIterations: if (!range(0, 255)) return undo(bad); p.velocityIterations = static_cast<int>(value); break;
        case e::ConstraintParam::PositionIterations: if (!range(0, 255)) return undo(bad); p.positionIterations = static_cast<int>(value); break;
        default: return undo(fail(e::Error::NotSupported, "this JoltConstraintParam can only be read"));
    }
    if (type == e::Constraint::SwingTwist) // one motor and one friction for what Jolt keeps together
    {
        AxisProps &y = p.axis[e::Axis::TurnY], &z = p.axis[e::Axis::TurnZ];
        const AxisProps& source = i == e::Axis::TurnZ ? z : y;
        const float f = source.motorFrequency, d = source.motorDamping, m = source.motorForce;
        y.motorFrequency = z.motorFrequency = f;
        y.motorDamping = z.motorDamping = d;
        y.motorForce = z.motorForce = m;
        const float friction = p.axis[i].friction;
        for (int k = 3; k < 6; k++)
            p.axis[k].friction = friction;
    }
    applyConstraint(c);
    c->world->changed();
    if (param != e::ConstraintParam::User)
        wakeBodies(c);
    return succeed();
}
} // namespace gmjolt

using namespace gmjolt;

// ---------------------------------------------------------------------------------------------------------------- making them
double jolt_constraint_create_fixed(double a, double b)
{
    const auto c = newConstraint(e::Constraint::Fixed, a, b);
    if (c == nullptr)
        return 0;
    FixedConstraintSettings s;
    s.mAutoDetectPoint = true;
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_point(double a, double b, double x, double y, double z)
{
    const auto c = newConstraint(e::Constraint::Point, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z);
    PointConstraintSettings s;
    s.mPoint1 = s.mPoint2 = metres(x, y, z);
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_distance(double a, double b, double x1, double y1, double z1, double x2, double y2, double z2, double minimum, double maximum)
{
    const auto c = newConstraint(e::Constraint::Distance, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x1, y1, z1, x2, y2, z2, minimum, maximum);
    Vec3 one = metres(x1, y1, z1), two = metres(x2, y2, z2);
    const float now = (two - one).Length(), lo = minimum < 0 ? now : metres(minimum), hi = maximum < 0 ? now : metres(maximum);
    if (lo > hi)
    {
        fail(e::Error::InvalidArgument, "minimum is more than maximum");
        return 0;
    }
    AxisProps& p = c->props.edit().axis[0];
    p.lo = lo;
    p.hi = hi;
    if (c->b == nullptr) // Jolt's first body is the world
        std::swap(one, two);
    DistanceConstraintSettings s;
    s.mPoint1 = one;
    s.mPoint2 = two;
    s.mMinDistance = lo;
    s.mMaxDistance = hi;
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_hinge(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum)
{
    const auto c = newConstraint(e::Constraint::Hinge, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, ax, ay, az);
    Vec3 axis;
    if (!axisFrom(ax, ay, az, axis) || !inRange(minimum, -180, 0, "minimum") || !inRange(maximum, 0, 180, "maximum"))
        return 0;
    AxisProps& p = c->props.edit().axis[0];
    p.lo = std::max(radians(minimum), -JPH_PI);
    p.hi = std::min(radians(maximum), JPH_PI);
    HingeConstraintSettings s;
    s.mPoint1 = s.mPoint2 = metres(x, y, z);
    s.mHingeAxis1 = s.mHingeAxis2 = -axis; // positive angles as in matrix_build
    s.mNormalAxis1 = s.mNormalAxis2 = axis.GetNormalizedPerpendicular();
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_slider(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum)
{
    const auto c = newConstraint(e::Constraint::Slider, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, ax, ay, az);
    Vec3 axis;
    if (!axisFrom(ax, ay, az, axis) || !inRange(minimum, -1e12, 0, "minimum") || !inRange(maximum, 0, 1e12, "maximum"))
        return 0;
    AxisProps& p = c->props.edit().axis[0];
    p.lo = readLimit(minimum, false);
    p.hi = readLimit(maximum, false);
    SliderConstraintSettings s;
    s.mPoint1 = s.mPoint2 = metres(x, y, z);
    s.SetSliderAxis(axis);
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_cone(double a, double b, double x, double y, double z, double ax, double ay, double az, double angle)
{
    const auto c = newConstraint(e::Constraint::Cone, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, ax, ay, az);
    Vec3 axis;
    if (!axisFrom(ax, ay, az, axis) || !inRange(angle, 0, 180, "angle"))
        return 0;
    c->props.edit().axis[0].hi = radians(angle);
    ConeConstraintSettings s;
    s.mPoint1 = s.mPoint2 = metres(x, y, z);
    s.mTwistAxis1 = s.mTwistAxis2 = axis;
    s.mHalfConeAngle = radians(angle);
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_swing_twist(double a, double b, double x, double y, double z, double ax, double ay, double az, double swing_y, double swing_z, double twist_min, double twist_max)
{
    const auto c = newConstraint(e::Constraint::SwingTwist, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, ax, ay, az);
    Vec3 axis;
    if (!axisFrom(ax, ay, az, axis) || !inRange(swing_y, 0, 180, "swing_y") || !inRange(swing_z, 0, 180, "swing_z") || !inRange(twist_min, -180, 180, "twist_min") || !inRange(twist_max, twist_min, 180, "twist_max"))
        return 0;
    // y: level, across the bone. z: across both
    const Vec3 up = worldOfBodies(c.get())->up(), side = up.Cross(axis);
    const Vec3 level = side.LengthSq() > 1e-6f ? side.Normalized() : axis.GetNormalizedPerpendicular();
    return finish(makeSwingTwist(c->a, c->b, metres(x, y, z), axis, axis.Cross(level).Normalized(), radians(swing_y), radians(swing_z), -radians(twist_max), -radians(twist_min)));
}
double jolt_constraint_create_six_dof(double a, double b, double x, double y, double z, double rx, double ry, double rz)
{
    const auto c = newConstraint(e::Constraint::SixDof, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, rx, ry, rz);
    ConstraintProps& p = c->props.edit();
    for (int i = 0; i < 6; i++)
    {
        p.axis[i].lo = i < 3 ? -FLT_MAX : -JPH_PI;
        p.axis[i].hi = i < 3 ? FLT_MAX : JPH_PI;
    }
    const Quat turn = fromAngles(rx, ry, rz);
    SixDOFConstraintSettings s;
    s.mPosition1 = s.mPosition2 = metres(x, y, z);
    s.mAxisX1 = s.mAxisX2 = turn.RotateAxisX();
    s.mAxisY1 = s.mAxisY2 = turn.RotateAxisY();
    s.mSwingType = ESwingType::Pyramid; // each axis has its own limits
    connect(c, s);
    return finish(c);
}
double jolt_constraint_create_pulley(double a, double b, double x1, double y1, double z1, double fixed_x1, double fixed_y1, double fixed_z1, double x2, double y2, double z2, double fixed_x2, double fixed_y2, double fixed_z2, double ratio)
{
    const auto c = newConstraint(e::Constraint::Pulley, a, b);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, x1, y1, z1, fixed_x1, fixed_y1, fixed_z1, x2, y2, z2, fixed_x2, fixed_y2, fixed_z2);
    if (c->a == nullptr || c->b == nullptr)
    {
        fail(e::Error::InvalidArgument, "a pulley needs two bodies");
        return 0;
    }
    if (!inRange(ratio, 1e-3, 1e3, "ratio"))
        return 0;
    PulleyConstraintSettings s;
    s.mBodyPoint1 = metres(x1, y1, z1);
    s.mBodyPoint2 = metres(x2, y2, z2);
    s.mFixedPoint1 = c->fixed[0] = metres(fixed_x1, fixed_y1, fixed_z1);
    s.mFixedPoint2 = c->fixed[1] = metres(fixed_x2, fixed_y2, fixed_z2);
    s.mRatio = c->ratio = static_cast<float>(ratio);
    connect(c, s);
    c->props.edit().axis[0].hi = as<PulleyConstraint>(c.get())->GetMaxLength();
    return finish(c);
}
// What two constraints move: the bodies that a gear or a rack couples
static std::shared_ptr<ConstraintThing> couple(int type, double one, double two, int kind2)
{
    succeed();
    ConstraintThing* x = constraintOf(one);
    ConstraintThing* y = x != nullptr ? constraintOf(two) : nullptr;
    if (y == nullptr)
        return nullptr;
    if (x->type != e::Constraint::Hinge || y->type != kind2)
    {
        fail(e::Error::WrongKind, kind2 == e::Constraint::Hinge ? "two hinges are needed" : "a hinge and a slider are needed");
        return nullptr;
    }
    const std::shared_ptr<BodyThing> &a = x->b != nullptr ? x->b : x->a, &b = y->b != nullptr ? y->b : y->a;
    if (a == b || x->world != y->world)
    {
        fail(e::Error::InvalidArgument, "they must turn two different bodies of the same world");
        return nullptr;
    }
    auto c = std::make_shared<ConstraintThing>();
    c->type = type;
    c->a = a;
    c->b = b;
    c->first = sharedConstraint(x);
    c->second = sharedConstraint(y);
    return c;
}
double jolt_constraint_create_gear(double hinge_a, double hinge_b, double ratio)
{
    const auto c = couple(e::Constraint::Gear, hinge_a, hinge_b, e::Constraint::Hinge);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, ratio);
    if (std::abs(ratio) < 1e-3 || !inRange(ratio, -1e3, 1e3, "ratio"))
    {
        fail(e::Error::InvalidArgument, "ratio must not be 0");
        return 0;
    }
    c->ratio = static_cast<float>(ratio);
    GearConstraintSettings s;
    s.mHingeAxis1 = firstAxis(c->first.get(), true);
    s.mHingeAxis2 = firstAxis(c->second.get(), true);
    s.mRatio = c->ratio;
    connect(c, s);
    as<GearConstraint>(c.get())->SetConstraints(c->first->joint, c->second->joint);
    return finish(c);
}
double jolt_constraint_create_rack(double hinge, double slider, double ratio)
{
    const auto c = couple(e::Constraint::Rack, hinge, slider, e::Constraint::Slider);
    if (c == nullptr)
        return 0;
    JT_NUMBERS(0, ratio);
    if (std::abs(ratio) < 1e-6)
    {
        fail(e::Error::InvalidArgument, "ratio must not be 0");
        return 0;
    }
    c->ratio = radians(ratio) * gUnits;
    RackAndPinionConstraintSettings s;
    s.mHingeAxis = firstAxis(c->first.get(), true);
    s.mSliderAxis = firstAxis(c->second.get(), true);
    s.mRatio = c->ratio;
    connect(c, s);
    as<RackAndPinionConstraint>(c.get())->SetConstraints(c->first->joint, c->second->joint);
    return finish(c);
}
double jolt_constraint_create_path(double a, double b, GMBuf points, std::int32_t offset, std::int32_t count, bool loop, std::int32_t turn)
{
    const auto c = newConstraint(e::Constraint::Path, a, b);
    if (c == nullptr)
        return 0;
    if (c->b == nullptr)
    {
        fail(e::Error::InvalidArgument, "b is the body that moves on the path: it can't be 0");
        return 0;
    }
    if (!inRange(count, loop ? 3 : 2, 100000, "count") || !inRange(turn, e::PathTurn::Free, e::PathTurn::Fixed, "turn"))
        return 0;
    const std::size_t bytes = static_cast<std::size_t>(count) * 24;
    const std::uint8_t* p = bytesAt(points, offset, bytes);
    if (p == nullptr)
        return 0;
    webReading(p, bytes);
    std::vector<Vec3> at, up;
    for (int i = 0; i < count; i++)
    {
        at.push_back(readVec(p + i * 24));
        up.push_back(readVec(p + i * 24 + 12));
        if (!finiteVec(at.back()) || !finiteVec(up.back()) || up.back().LengthSq() < 1e-12f)
        {
            fail(e::Error::InvalidData, "point %d of the path is not a number, or its up has no direction", i);
            return 0;
        }
        at.back() *= gMetres;
    }
    Ref<PathConstraintPathHermite> path = new PathConstraintPathHermite();
    const std::size_t n = at.size();
    for (std::size_t i = 0; i < n; i++)
    {
        const Vec3 next = i + 1 < n ? at[i + 1] : loop ? at[0] : at[i], last = i > 0 ? at[i - 1] : loop ? at[n - 1] : at[i];
        const Vec3 tangent = (next - last) * (next.IsClose(at[i], 0.0f) || last.IsClose(at[i], 0.0f) ? 1.0f : 0.5f);
        const Vec3 normal = up[i] - tangent * (up[i].Dot(tangent) / std::max(tangent.LengthSq(), 1e-12f));
        if (tangent.LengthSq() < 1e-10f || normal.LengthSq() < 1e-10f || (next - at[i]).LengthSq() + (i + 1 == n && !loop ? 1.0f : 0.0f) < 1e-10f)
        {
            fail(e::Error::InvalidData, "point %d of the path is where the next one is, or its up goes along the path", static_cast<int>(i));
            return 0;
        }
        path->AddPoint(at[i], tangent, normal.Normalized());
    }
    path->SetIsLooping(loop);
    const Body* one = joltBody(c->a);
    const Quat back = one->GetRotation().Conjugated();
    PathConstraintSettings s;
    s.mPath = path;
    s.mPathRotation = back;
    s.mPathPosition = -(back * Vec3(one->GetPosition()));
    s.mPathFraction = path->GetClosestPoint(Vec3(c->b->body->GetCenterOfMassPosition()), 0);
    s.mRotationConstraintType = static_cast<EPathRotationConstraintType>(turn);
    // With a world as the first body, b comes second: connect() does the same
    Body* first = joltBody(c->a);
    c->joint = s.Create(*first, *c->b->body);
    c->start = first->GetRotation().Conjugated() * c->b->body->GetRotation();
    as<PathConstraint>(c.get())->SetTargetPathFraction(s.mPathFraction);
    return finish(c);
}
std::int32_t jolt_constraint_destroy(double constraint)
{
    ConstraintThing* c = constraintOf(constraint);
    if (c == nullptr)
        return jolt_last_error_code();
    destroyConstraint(c);
    return succeed();
}

double jolt_constraint_get(double constraint, std::int32_t param)
{
    const ConstraintThing* c = constraintOf(constraint);
    return c == nullptr ? 0 : getConstraint(c, param, -1);
}
std::int32_t jolt_constraint_set(double constraint, std::int32_t param, double value)
{
    ConstraintThing* c = constraintOf(constraint);
    return c == nullptr ? jolt_last_error_code() : setConstraint(c, param, value, -1);
}
static ConstraintThing* axisOf(double constraint, int axis)
{
    ConstraintThing* c = constraintOf(constraint);
    if (c == nullptr)
        return nullptr;
    if (!severalAxes(c->type))
    {
        fail(e::Error::NotSupported, "only swing-twist and six-DOF constraints have axes: use jolt_constraint_get and jolt_constraint_set");
        return nullptr;
    }
    if (axis < (c->type == e::Constraint::SwingTwist ? e::Axis::TurnX : e::Axis::MoveX) || axis > e::Axis::TurnZ)
    {
        fail(e::Error::InvalidArgument, "this constraint has no axis %d", axis);
        return nullptr;
    }
    return c;
}
double jolt_constraint_get_axis(double constraint, std::int32_t axis, std::int32_t param)
{
    const ConstraintThing* c = axisOf(constraint, axis);
    return c == nullptr ? 0 : getConstraint(c, param, axis);
}
std::int32_t jolt_constraint_set_axis(double constraint, std::int32_t axis, std::int32_t param, double value)
{
    ConstraintThing* c = axisOf(constraint, axis);
    return c == nullptr ? jolt_last_error_code() : setConstraint(c, param, value, axis);
}
std::int32_t jolt_constraint_set_target(double constraint, double rx, double ry, double rz)
{
    ConstraintThing* c = axisOf(constraint, e::Axis::TurnX);
    if (c == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, rx, ry, rz);
    const Quat q = (fromAngles(rx, ry, rz) * c->start).Normalized();
    if (c->type == e::Constraint::SixDof)
        as<SixDOFConstraint>(c)->SetTargetOrientationBS(q);
    else
        as<SwingTwistConstraint>(c)->SetTargetOrientationBS(q);
    wakeBodies(c);
    return succeed();
}
std::optional<gm_structs::JoltVec3> jolt_constraint_get_position(double constraint, std::int32_t which)
{
    const ConstraintThing* c = constraintOf(constraint);
    if (c == nullptr)
        return std::nullopt;
    if (which != 0 && which != 1)
    {
        fail(e::Error::InvalidArgument, "which must be 0 (a) or 1 (b)");
        return std::nullopt;
    }
    return vecOut(anchor(c, c->b != nullptr ? which == 1 : which == 0) * gUnits);
}
