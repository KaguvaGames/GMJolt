// Ragdolls: bodies and swing-twist constraints from one description
#include "jt_core.h"

#include <Jolt/Physics/Collision/CollideShape.h>
#include <Jolt/Physics/Collision/CollisionCollectorImpl.h>
#include <Jolt/Physics/Collision/CollisionDispatch.h>

#include <algorithm>
#include <limits>

namespace gmjolt
{
namespace
{
namespace R = e::RagdollParam;
const float kUnset = std::numeric_limits<float>::quiet_NaN();
bool isSet(float v) { return !(v != v); }
float orElse(float v, float other) { return isSet(v) ? v : other; }

// A place in the matrices of a game: 16 floats as for matrix_set
bool readPlace(const std::uint8_t* p, Vec3& pos, Quat& rot)
{
    Vec3 axes[3];
    for (int i = 0; i < 3; i++)
    {
        axes[i] = readVec(p + i * 16);
        if (!finiteVec(axes[i]) || axes[i].LengthSq() < 1e-20f)
            return false;
        axes[i] = axes[i].Normalized();
    }
    pos = readVec(p + 48);
    if (!finiteVec(pos) || axes[0].Cross(axes[1]).Dot(axes[2]) < 0.1f)
        return false;
    pos *= gMetres;
    axes[2] = axes[0].Cross(axes[1]).Normalized(); // no shear
    axes[1] = axes[2].Cross(axes[0]);
    rot = Mat44(Vec4(axes[0], 0), Vec4(axes[1], 0), Vec4(axes[2], 0), Vec4(0, 0, 0, 1)).GetQuaternion().Normalized();
    return true;
}
bool readPose(const RagdollThing* r, GMBuf& matrices, int offset, std::vector<Vec3>& pos, std::vector<Quat>& rot)
{
    const std::size_t n = r->bodies.size();
    const std::uint8_t* p = bytesAt(matrices, offset, n * 64);
    if (p == nullptr)
        return false;
    webReading(p, n * 64);
    pos.resize(n);
    rot.resize(n);
    for (std::size_t i = 0; i < n; i++)
        if (!readPlace(p + i * 64, pos[i], rot[i]))
        {
            fail(e::Error::InvalidData, "matrix %d is not a place: position and rotation, scale above 0", static_cast<int>(i));
            return false;
        }
    return true;
}

// Parts that touch although no joint holds them (two thighs) do not collide: the ragdoll would shake
void ignoreOverlaps(World* w, const RagdollThing* r)
{
    const std::size_t n = r->bodies.size();
    const CollideShapeSettings settings;
    for (std::size_t i = 0; i < n; i++)
        for (std::size_t j = i + 1; j < n; j++)
        {
            const BodyThing *a = r->bodies[i].get(), *b = r->bodies[j].get();
            if (!a->body->GetWorldSpaceBounds().Overlaps(b->body->GetWorldSpaceBounds()) || w->groups->pairs.count(pairKey(a->seq, b->seq)) != 0)
                continue;
            AnyHitCollisionCollector<CollideShapeCollector> hit;
            CollisionDispatch::sCollideShapeVsShape(a->body->GetShape(), b->body->GetShape(), Vec3::sReplicate(1), Vec3::sReplicate(1), a->body->GetCenterOfMassTransform(), b->body->GetCenterOfMassTransform(), SubShapeIDCreator(),
                                                    SubShapeIDCreator(), settings, hit);
            if (hit.HadHit() && w->ignored.insert(pairKey(a->seq, b->seq)).second)
                ignorePair(w, a->seq, b->seq, 1);
        }
}
int partsOf(const RagdollDefThing* d) { return static_cast<int>(d->parts.size()); }
} // namespace

void destroyRagdoll(RagdollThing* r)
{
    World* w = r->world;
    const ThingRef keep = refOf(r);
    for (auto it = r->bodies.rbegin(); it != r->bodies.rend(); ++it)
        if ((*it)->alive)
            destroyBody(it->get());
    w->forget(r);
}
} // namespace gmjolt

using namespace gmjolt;

// ---------------------------------------------------------------------------------------------------------------- descriptions
double jolt_ragdoll_def_create()
{
    succeed();
    return start() ? addGlobal(std::make_shared<RagdollDefThing>()) : 0;
}
static int addPart(RagdollDefThing* d, int parent, double shape, Vec3Arg pos, QuatArg rot)
{
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return -1;
    const int n = partsOf(d);
    if (n == 0 ? parent != -1 : parent < 0 || parent >= n)
    {
        fail(e::Error::InvalidArgument, n == 0 ? "the first part has no parent: -1" : "parent must be the number of an earlier part");
        return -1;
    }
    if (onlyStatic(s->shape))
    {
        fail(e::Error::InvalidArgument, "parts move: no meshes, height fields or planes");
        return -1;
    }
    if (n >= 256)
    {
        fail(e::Error::LimitReached, "a ragdoll has at most 256 parts");
        return -1;
    }
    RagdollPart p;
    p.parent = parent;
    p.shapeHandle = shape;
    p.shape = s->shape.GetPtr();
    p.pos = pos;
    p.rot = rot;
    std::fill(std::begin(p.p), std::end(p.p), kUnset);
    d->parts.push_back(p);
    return n;
}
std::int32_t jolt_ragdoll_def_add(double def, std::int32_t parent, double shape, double x, double y, double z, double rx, double ry, double rz)
{
    RagdollDefThing* d = ragdollDefOf(def);
    if (d == nullptr)
        return -1;
    JT_NUMBERS(-1, x, y, z, rx, ry, rz);
    return addPart(d, parent, shape, metres(x, y, z), fromAngles(rx, ry, rz));
}
double jolt_ragdoll_def_create_human(double height, double mass)
{
    succeed();
    if (!start() || !inRange(height, 1e-3 * static_cast<double>(gUnits), 1e9, "height") || !inRange(mass, 1e-3, 1e9, "mass"))
        return 0;
    struct Part
    {
        int parent;
        bool box;          // else a capsule along z: radius, -, height
        float size[3];     // of a person of 1.8 m
        float at[3];       // its middle
        float joint[3];
        float axis[3];
        float swingY, swingZ, twistMin, twistMax, share, strength;
    };
    constexpr float L = -1, RI = 1; // looking along +x with z up, the right hand is at +y
#define JT_ARM(parent, s) \
    {parent, false, {0.045f, 0, 0.29f}, {0, s * 0.24f, 1.315f}, {0, s * 0.24f, 1.44f}, {0, 0, -1}, 90, 70, -45, 45, 0.03f, 150}
#define JT_FOREARM(parent, s) \
    {parent, false, {0.04f, 0, 0.27f}, {0, s * 0.24f, 1.035f}, {0, s * 0.24f, 1.17f}, {0, 1, 0}, 3, 3, 0, 140, 0.018f, 100}
#define JT_HAND(parent, s) \
    {parent, true, {0.07f, 0.035f, 0.17f}, {0, s * 0.24f, 0.82f}, {0, s * 0.24f, 0.90f}, {0, 0, -1}, 40, 25, -20, 20, 0.007f, 30}
#define JT_THIGH(parent, s) \
    {parent, false, {0.07f, 0, 0.43f}, {0, s * 0.10f, 0.715f}, {0, s * 0.10f, 0.90f}, {0, 0, -1}, 60, 25, -20, 20, 0.11f, 500}
#define JT_SHIN(parent, s) \
    {parent, false, {0.05f, 0, 0.41f}, {0, s * 0.10f, 0.295f}, {0, s * 0.10f, 0.50f}, {0, 1, 0}, 3, 3, -130, 2, 0.045f, 400}
#define JT_FOOT(parent, s) \
    {parent, true, {0.26f, 0.09f, 0.08f}, {0.06f, s * 0.10f, 0.04f}, {0, s * 0.10f, 0.09f}, {0, 0, -1}, 30, 12, -10, 10, 0.0155f, 150}
    static const Part kParts[e::Human::Count] = {
        {-1, true, {0.20f, 0.32f, 0.16f}, {0, 0, 1.00f}, {0, 0, 1.00f}, {0, 0, 1}, 0, 0, 0, 0, 0.14f, 600},
        {e::Human::Hips, true, {0.18f, 0.28f, 0.16f}, {0, 0, 1.16f}, {0, 0, 1.08f}, {0, 0, 1}, 25, 15, -15, 15, 0.13f, 600},
        {e::Human::Belly, true, {0.22f, 0.36f, 0.26f}, {0, 0, 1.37f}, {0, 0, 1.24f}, {0, 0, 1}, 25, 15, -20, 20, 0.18f, 600},
        {e::Human::Chest, false, {0.10f, 0, 0.28f}, {0, 0, 1.66f}, {0, 0, 1.51f}, {0, 0, 1}, 40, 30, -50, 50, 0.08f, 100},
        JT_ARM(e::Human::Chest, L), JT_FOREARM(e::Human::UpperArmL, L), JT_HAND(e::Human::LowerArmL, L),
        JT_ARM(e::Human::Chest, RI), JT_FOREARM(e::Human::UpperArmR, RI), JT_HAND(e::Human::LowerArmR, RI),
        JT_THIGH(e::Human::Hips, L), JT_SHIN(e::Human::UpperLegL, L), JT_FOOT(e::Human::LowerLegL, L),
        JT_THIGH(e::Human::Hips, RI), JT_SHIN(e::Human::UpperLegR, RI), JT_FOOT(e::Human::LowerLegR, RI),
    };
#undef JT_ARM
#undef JT_FOREARM
#undef JT_HAND
#undef JT_THIGH
#undef JT_SHIN
#undef JT_FOOT
    float all = 0;
    for (const Part& p : kParts)
        all += p.share;
    auto d = std::make_shared<RagdollDefThing>();
    const double s = height / 1.8;
    const float m = metres(s);
    const float heavy = static_cast<float>(mass) / 75;
    for (const Part& p : kParts)
    {
        const double shape = p.box ? jolt_shape_create_box(static_cast<double>(p.size[0]) * s, static_cast<double>(p.size[1]) * s, static_cast<double>(p.size[2]) * s, 0.015 * s)
                                   : jolt_shape_create_capsule(static_cast<double>(p.size[0]) * s, static_cast<double>(p.size[2]) * s, 2);
        if (shape == 0 || addPart(d.get(), p.parent, shape, Vec3(p.at[0], p.at[1], p.at[2]) * m, Quat::sIdentity()) < 0)
        {
            for (const double h : d->own)
                forgetGlobal(findThing(h));
            return 0;
        }
        d->own.push_back(shape);
        float* out = d->parts.back().p;
        out[R::Mass] = static_cast<float>(mass) * p.share / all;
        out[R::SwingY] = p.swingY;
        out[R::SwingZ] = p.swingZ;
        out[R::TwistMin] = p.twistMin;
        out[R::TwistMax] = p.twistMax;
        out[R::Strength] = p.strength * heavy;
        out[R::Friction] = 2 * heavy;
        for (int i = 0; i < 3; i++)
        {
            out[R::AnchorX + i] = p.joint[i] * m;
            out[R::AxisX + i] = p.axis[i];
        }
    }
    succeed();
    return addGlobal(d);
}
std::int32_t jolt_ragdoll_def_set(double def, std::int32_t part, std::int32_t param, double value)
{
    constexpr int bad = e::Error::InvalidArgument;
    RagdollDefThing* d = ragdollDefOf(def);
    if (d == nullptr)
        return jolt_last_error_code();
    const int n = partsOf(d);
    if (part < -1 || part >= n || param < 0 || param > R::Slot)
        return fail(bad, "no such part or JoltRagdollParam");
    JT_NUMBERS(bad, value);
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltRagdollParam"); };
    float v = static_cast<float>(value);
    switch (param)
    {
        case R::Mass: if (!range(1e-6, 1e12)) return bad; break;
        case R::SwingY: case R::SwingZ: if (!range(0, 180)) return bad; break;
        case R::TwistMin: case R::TwistMax: if (!range(-180, 180)) return bad; break;
        case R::AnchorX: case R::AnchorY: case R::AnchorZ: v = metres(value); break;
        case R::Friction: case R::Strength: if (!range(0, 1e12)) return bad; break;
        case R::Slot: if (!range(-1, 1e7)) return bad; break;
        default: break;
    }
    for (int i = part < 0 ? 0 : part; i < (part < 0 ? n : part + 1); i++)
        d->parts[static_cast<std::size_t>(i)].p[param] = v;
    return succeed();
}
std::int32_t jolt_ragdoll_def_count(double def)
{
    const RagdollDefThing* d = ragdollDefOf(def);
    return d == nullptr ? 0 : partsOf(d);
}
double jolt_ragdoll_def_get_shape(double def, std::int32_t part)
{
    const RagdollDefThing* d = ragdollDefOf(def);
    if (d == nullptr)
        return 0;
    if (part < 0 || part >= partsOf(d))
    {
        fail(e::Error::InvalidArgument, "no such part");
        return 0;
    }
    return d->parts[static_cast<std::size_t>(part)].shapeHandle;
}
std::int32_t jolt_ragdoll_def_destroy(double def)
{
    RagdollDefThing* d = ragdollDefOf(def);
    if (d == nullptr)
        return jolt_last_error_code();
    const std::vector<double> own = d->own;
    forgetGlobal(d);
    for (const double h : own) // the shapes of a human
        if (Thing* t = findThing(h))
            forgetGlobal(t);
    return succeed();
}

// ---------------------------------------------------------------------------------------------------------------- ragdolls
double jolt_ragdoll_create(double world, double def, double x, double y, double z, double rx, double ry, double rz, double layer, double mask, std::int32_t first_slot)
{
    World* w = worldOf(world);
    const RagdollDefThing* d = w != nullptr ? ragdollDefOf(def) : nullptr;
    if (d == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, rx, ry, rz, layer, mask);
    if (d->parts.empty())
    {
        fail(e::Error::InvalidArgument, "this description has no parts yet");
        return 0;
    }
    if (static_cast<int>(w->idSequence.size() - w->freeIds.size()) + partsOf(d) > w->maxBodies)
    {
        fail(e::Error::LimitReached, "this world has room for %d bodies (JoltWorldDef.max_bodies)", w->maxBodies);
        return 0;
    }
    const Vec3 origin = metres(x, y, z);
    const Quat turn = fromAngles(rx, ry, rz);
    auto r = std::make_shared<RagdollThing>();
    for (std::size_t i = 0; i < d->parts.size(); i++)
    {
        const RagdollPart& part = d->parts[i];
        BodyProps p;
        p.shape = part.shape;
        p.shapeHandle = part.shapeHandle;
        p.layer = bits30(layer);
        p.mask = bits30(mask);
        p.mass = orElse(part.p[R::Mass], 0);
        p.bullet = true; // arms and legs are thin: a fall from a roof would take them through the ground
        const int slot = static_cast<int>(orElse(part.p[R::Slot], static_cast<float>(i)));
        r->slots.push_back(slot);
        p.slot = first_slot < 0 || slot < 0 ? -1 : first_slot + slot;
        r->bodies.push_back(makeBody(w, p, origin + turn * part.pos, (turn * part.rot).Normalized(), true));
        if (r->bodies.back() == nullptr)
        {
            r->bodies.pop_back();
            const std::string why = jolt_last_error();
            for (const std::shared_ptr<BodyThing>& b : r->bodies)
                destroyBody(b.get());
            fail(e::Error::LimitReached, "%s", why.c_str());
            return 0;
        }
    }
    for (std::size_t i = 0; i < d->parts.size(); i++)
    {
        const RagdollPart& part = d->parts[i];
        r->strength.push_back(orElse(part.p[R::Strength], 300));
        if (part.parent < 0)
        {
            r->joints.push_back(nullptr);
            continue;
        }
        // In the description: the joint, the bone and what is level across it
        const Vec3 anchor(orElse(part.p[R::AnchorX], part.pos.GetX()), orElse(part.p[R::AnchorY], part.pos.GetY()), orElse(part.p[R::AnchorZ], part.pos.GetZ()));
        const Vec3 middle = part.pos + part.rot * part.shape->GetCenterOfMass();
        Vec3 axis(orElse(part.p[R::AxisX], 0), orElse(part.p[R::AxisY], 0), orElse(part.p[R::AxisZ], 0));
        if (axis.LengthSq() < 1e-10f)
            axis = middle - anchor;
        if (axis.LengthSq() < 1e-10f)
            axis = anchor - d->parts[static_cast<std::size_t>(part.parent)].pos;
        axis = axis.NormalizedOr(Vec3::sAxisZ());
        const Vec3 side = Vec3::sAxisZ().Cross(axis);
        const Vec3 level = side.LengthSq() > 1e-4f ? side.Normalized() : (Vec3::sAxisY() - axis * axis.GetY()).Normalized();
        const float lo = orElse(part.p[R::TwistMin], -20), hi = orElse(part.p[R::TwistMax], 20);
        const auto c = makeSwingTwist(r->bodies[static_cast<std::size_t>(part.parent)], r->bodies[i], origin + turn * anchor, (turn * axis).Normalized(), (turn * axis.Cross(level)).Normalized(),
                                      radians(static_cast<double>(orElse(part.p[R::SwingY], 45))), radians(static_cast<double>(orElse(part.p[R::SwingZ], 45))), -radians(static_cast<double>(std::max(lo, hi))),
                                      -radians(static_cast<double>(std::min(lo, hi))));
        ConstraintProps& p = c->props.edit();
        for (int k = e::Axis::TurnX; k <= e::Axis::TurnZ; k++)
        {
            p.axis[k].friction = orElse(part.p[R::Friction], 2);
            p.axis[k].motorFrequency = 8;
        }
        addConstraint(w, c);
        r->joints.push_back(c);
    }
    ignoreOverlaps(w, r.get());
    w->add(r);
    succeed();
    return r->handle;
}
std::int32_t jolt_ragdoll_destroy(double ragdoll)
{
    RagdollThing* r = ragdollOf(ragdoll);
    if (r == nullptr)
        return jolt_last_error_code();
    destroyRagdoll(r);
    return succeed();
}
std::int32_t jolt_ragdoll_count(double ragdoll)
{
    const RagdollThing* r = ragdollOf(ragdoll);
    return r == nullptr ? 0 : static_cast<int>(r->bodies.size());
}
static const RagdollThing* partOfRagdoll(double ragdoll, int part)
{
    const RagdollThing* r = ragdollOf(ragdoll);
    if (r != nullptr && (part < 0 || part >= static_cast<int>(r->bodies.size())))
    {
        fail(e::Error::InvalidArgument, "no such part");
        return nullptr;
    }
    return r;
}
double jolt_ragdoll_get_body(double ragdoll, std::int32_t part)
{
    const RagdollThing* r = partOfRagdoll(ragdoll, part);
    return r != nullptr && r->bodies[static_cast<std::size_t>(part)]->alive ? r->bodies[static_cast<std::size_t>(part)]->handle : 0;
}
double jolt_ragdoll_get_constraint(double ragdoll, std::int32_t part)
{
    const RagdollThing* r = partOfRagdoll(ragdoll, part);
    const ConstraintThing* c = r != nullptr ? r->joints[static_cast<std::size_t>(part)].get() : nullptr;
    return c != nullptr && c->alive ? c->handle : 0;
}

std::int32_t jolt_ragdoll_set_pose(double ragdoll, GMBuf matrices, std::int32_t offset, double seconds)
{
    RagdollThing* r = ragdollOf(ragdoll);
    if (r == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, seconds);
    std::vector<Vec3> pos;
    std::vector<Quat> rot;
    if (!readPose(r, matrices, offset, pos, rot))
        return jolt_last_error_code();
    BodyInterface& bi = r->world->bi();
    for (std::size_t i = 0; i < pos.size(); i++)
    {
        BodyThing* b = r->bodies[i].get();
        if (!b->alive)
            continue;
        Vec3 speed = Vec3::sZero(), turn = Vec3::sZero();
        if (seconds > 0)
        {
            const float rate = 1 / static_cast<float>(seconds);
            const Vec3 center = b->body->GetShape()->GetCenterOfMass();
            speed = (pos[i] + rot[i] * center - Vec3(b->body->GetCenterOfMassPosition())) * rate;
            Quat change = (rot[i] * b->body->GetRotation().Conjugated()).EnsureWPositive();
            Vec3 axis;
            float angle;
            change.GetAxisAngle(axis, angle);
            turn = axis * (angle * rate);
        }
        placeBody(b, pos[i], rot[i]);
        if (b->props->type != e::Body::Static)
            bi.SetLinearAndAngularVelocity(b->id, speed, turn);
    }
    return succeed();
}
std::int32_t jolt_ragdoll_follow_pose(double ragdoll, GMBuf matrices, std::int32_t offset, double strength)
{
    RagdollThing* r = ragdollOf(ragdoll);
    if (r == nullptr)
        return jolt_last_error_code();
    if (!inRange(strength, 0, 1e6, "strength"))
        return e::Error::InvalidArgument;
    std::vector<Vec3> pos;
    std::vector<Quat> rot;
    if (strength > 0 && !readPose(r, matrices, offset, pos, rot))
        return jolt_last_error_code();
    for (std::size_t i = 0; i < r->bodies.size(); i++)
    {
        ConstraintThing* c = r->joints[i].get();
        if (c == nullptr || !c->alive)
            continue;
        SwingTwistConstraint* j = static_cast<SwingTwistConstraint*>(c->joint.GetPtr());
        const EMotorState state = strength > 0 ? EMotorState::Position : EMotorState::Off;
        if (j->GetTwistMotorState() != state)
        {
            j->SetTwistMotorState(state);
            j->SetSwingMotorState(state);
        }
        if (strength <= 0)
            continue;
        std::size_t parent = 0;
        while (parent < i && r->bodies[parent] != c->a)
            parent++;
        j->SetTargetOrientationBS((rot[parent].Conjugated() * rot[i]).Normalized());
        const float most = std::max(static_cast<float>(strength) * r->strength[i], 1e-6f);
        if (c->props->axis[e::Axis::TurnX].motorForce != most)
        {
            ConstraintProps& p = c->props.edit();
            for (int k = e::Axis::TurnX; k <= e::Axis::TurnZ; k++)
                p.axis[k].motorForce = most;
            applyConstraint(c);
            r->world->changed();
        }
        BodyThing* b = r->bodies[i].get();
        if (b->props->type != e::Body::Static && b->body->IsInBroadPhase())
            r->world->bi().ActivateBody(b->id);
    }
    return succeed();
}
std::int32_t jolt_ragdoll_read_pose(double ragdoll, GMBuf buffer, std::int32_t offset)
{
    const RagdollThing* r = ragdollOf(ragdoll);
    if (r == nullptr)
        return 0;
    const std::size_t n = r->bodies.size();
    std::uint8_t* p = bytesAt(buffer, offset, n * 64);
    if (p == nullptr)
        return 0;
    for (std::size_t i = 0; i < n; i++)
    {
        float m[16] = {};
        if (r->bodies[i]->alive)
        {
            Vec3 pos;
            Quat rot;
            shownAt(r->bodies[i].get(), pos, rot);
            writeMatrix(m, pos, rot, Vec3::sReplicate(1));
        }
        std::memcpy(p + i * 64, m, 64);
    }
    webWritten(p, n * 64);
    return static_cast<int>(n);
}
std::int32_t jolt_ragdoll_set(double ragdoll, std::int32_t param, double value)
{
    RagdollThing* r = ragdollOf(ragdoll);
    if (r == nullptr)
        return jolt_last_error_code();
    int result = succeed();
    for (std::size_t i = 0; i < r->bodies.size() && result == e::Error::Ok; i++)
        if (r->bodies[i]->alive)
            result = setBody(r->bodies[i].get(), param, param == e::BodyParam::Slot ? (value < 0 || r->slots[i] < 0 ? -1 : value + r->slots[i]) : value);
    return result;
}
std::int32_t jolt_ragdoll_impulse(double ragdoll, double x, double y, double z)
{
    RagdollThing* r = ragdollOf(ragdoll);
    if (r == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    float mass = 0;
    const auto pushed = [](const BodyThing* b) { return b->alive && b->props->type == e::Body::Dynamic && b->body->IsInBroadPhase(); };
    for (const std::shared_ptr<BodyThing>& b : r->bodies)
        if (pushed(b.get()))
            mass += b->props->mass;
    if (mass <= 0)
        return fail(e::Error::NotSupported, "nothing of this ragdoll can be pushed");
    const Vec3 speed = metres(x, y, z) / mass;
    for (const std::shared_ptr<BodyThing>& b : r->bodies)
        if (pushed(b.get()))
            r->world->bi().AddLinearVelocity(b->id, speed);
    return succeed();
}
