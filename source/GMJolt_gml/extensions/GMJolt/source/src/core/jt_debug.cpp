// Pictures of what the physics sees
#include "jt_core.h"

#include <algorithm>

namespace gmjolt
{
namespace
{
namespace D = e::Debug;
constexpr std::size_t kMostVertices = 3000000; // of triangles and of lines

struct Vertex // 24 bytes
{
    float x, y, z;
    std::uint32_t colour; // bytes r, g, b, a
    float u, v;
};
static_assert(sizeof(Vertex) == 24, "the vertices have no padding");
std::vector<Vertex> gTriangles, gLines;
// The triangles of shapes that were drawn lately, from their origins
struct Known
{
    RefConst<Shape> shape;
    std::vector<Float3> corners;
    int used = 0;
};
std::unordered_map<const Shape*, Known> gKnown;
int gBuild = 0;

struct Colour
{
    float r, g, b, a;
};
std::uint32_t packed(const Colour& c, float light)
{
    const auto byte = [](float v) { return static_cast<std::uint32_t>(std::min(std::max(v, 0.0f), 1.0f) * 255.0f + 0.5f); };
    return byte(c.r * light) | byte(c.g * light) << 8 | byte(c.b * light) << 16 | byte(c.a) << 24;
}
void line(Vec3Arg a, Vec3Arg b, const Colour& c)
{
    if (gLines.size() + 2 > kMostVertices)
        return;
    const std::uint32_t colour = packed(c, 1);
    const Vec3 p = a * gUnits, q = b * gUnits;
    gLines.push_back({p.GetX(), p.GetY(), p.GetZ(), colour, 0, 0});
    gLines.push_back({q.GetX(), q.GetY(), q.GetZ(), colour, 1, 0});
}
void cross(Vec3Arg at, float size, const Colour& c)
{
    for (uint i = 0; i < 3; i++)
    {
        Vec3 d = Vec3::sZero();
        d.SetComponent(i, size);
        line(at - d, at + d, c);
    }
}
void triangles(const std::vector<Float3>& corners, const Mat44& m, const Colour& c, Vec3Arg up, bool filled, bool wires)
{
    const Vec3 sun = (up + Vec3(0.45f, 0.3f, 0.15f)).NormalizedOr(up);
    const Colour edge = {c.r * 0.35f, c.g * 0.35f, c.b * 0.35f, 1};
    for (std::size_t i = 0; i + 2 < corners.size(); i += 3)
    {
        const Vec3 p[3] = {m * Vec3(corners[i]), m * Vec3(corners[i + 1]), m * Vec3(corners[i + 2])};
        if (filled)
        {
            if (gTriangles.size() + 3 > kMostVertices)
                return;
            const Vec3 n = (p[1] - p[0]).Cross(p[2] - p[0]).NormalizedOr(up);
            const std::uint32_t colour = packed(c, 0.62f + 0.38f * n.Dot(sun));
            for (const Vec3& corner : p)
            {
                const Vec3 q = corner * gUnits;
                gTriangles.push_back({q.GetX(), q.GetY(), q.GetZ(), colour, 0, 0});
            }
        }
        if (wires)
            for (int k = 0; k < 3; k++)
                line(p[k], p[(k + 1) % 3], edge);
    }
}
void box(const AABox& b, const Colour& c)
{
    const Vec3 p[2] = {b.mMin, b.mMax};
    const auto corner = [&](int i) { return Vec3(p[i & 1].GetX(), p[(i >> 1) & 1].GetY(), p[(i >> 2) & 1].GetZ()); };
    for (int i = 0; i < 8; i++)
        for (int bit = 1; bit < 8; bit <<= 1)
            if ((i & bit) == 0)
                line(corner(i), corner(i | bit), c);
}
Colour colourOf(const BodyThing* b)
{
    const BodyProps& p = *b->props;
    if (p.sensor)
        return {0.3f, 0.95f, 0.5f, 0.35f};
    if (b->isSoft())
        return {0.95f, 0.45f, 0.65f, 1};
    if (p.type == e::Body::Static)
        return {0.55f, 0.58f, 0.62f, 1};
    if (p.type == e::Body::Kinematic)
        return {0.35f, 0.6f, 0.95f, 1};
    if (!b->body->IsActive())
        return {0.5f, 0.48f, 0.7f, 1};
    return {0.98f, 0.7f, 0.25f, 1};
}

struct Builder
{
    World* w;
    int flags;
    Vec3 at;
    float distance; // 0: everything
    Vec3 up;

    bool near(const AABox& b) const { return distance <= 0 || b.GetSqDistanceTo(at) <= distance * distance; }
    bool near(Vec3Arg p) const { return distance <= 0 || (p - at).LengthSq() <= distance * distance; }

    void shape(const Shape* s, Vec3Arg pos, QuatArg rot, const Colour& c, bool soft)
    {
        const bool filled = (flags & D::Shapes) != 0, wires = (flags & D::Wires) != 0;
        if (!filled && !wires)
            return;
        const Mat44 m = Mat44::sRotationTranslation(rot, pos);
        if (soft || (onlyStatic(s) && distance > 0)) // it changes; or it may be huge: only the part that is near
        {
            std::vector<Float3> corners;
            const Vec3 center = rot.InverseRotate(at - pos);
            collectTriangles(s, distance > 0 ? AABox(center - Vec3::sReplicate(distance), center + Vec3::sReplicate(distance)) : everywhere(), corners, kMostVertices);
            triangles(corners, m, c, up, filled, wires);
            return;
        }
        Known& k = gKnown[s];
        if (k.shape == nullptr)
        {
            k.shape = s;
            collectTriangles(s, everywhere(), k.corners, kMostVertices);
        }
        k.used = gBuild;
        triangles(k.corners, m, c, up, filled, wires);
    }
    void body(const BodyThing* b)
    {
        const BodyProps& p = *b->props;
        if (!b->body->IsInBroadPhase() || b->owner != 0 || !near(b->body->GetWorldSpaceBounds()))
            return;
        Vec3 pos;
        Quat rot;
        shownAt(b, pos, rot);
        if ((p.type != e::Body::Static || (flags & D::Static) != 0) && (!p.sensor || (flags & D::Sensors) != 0))
            shape(b->body->GetShape(), pos, rot, colourOf(b), b->isSoft());
        const AABox& bounds = b->body->GetWorldSpaceBounds();
        if ((flags & D::Bounds) != 0)
            box(bounds, {0.4f, 0.9f, 0.95f, 1});
        const Vec3 center = pos + rot * b->body->GetShape()->GetCenterOfMass();
        if ((flags & D::Axes) != 0 && p.type != e::Body::Static)
        {
            const float size = 0.75f * bounds.GetExtent().ReduceMax();
            line(center, center + rot * Vec3(size, 0, 0), {1, 0.2f, 0.2f, 1});
            line(center, center + rot * Vec3(0, size, 0), {0.2f, 1, 0.2f, 1});
            line(center, center + rot * Vec3(0, 0, size), {0.3f, 0.45f, 1, 1});
        }
        if ((flags & D::Velocities) != 0 && b->body->IsActive())
        {
            line(center, center + b->body->GetLinearVelocity() * 0.2f, {1, 1, 0.3f, 1});
            line(center, center + b->body->GetAngularVelocity() * 0.2f, {1, 0.4f, 1, 1});
        }
    }
    void constraint(const ConstraintThing* c)
    {
        if (!c->joint->GetEnabled())
            return;
        const Colour mine = {0.95f, 0.95f, 0.95f, 1};
        Vec3 ends[2];
        const Body* bodies[2] = {c->joint->GetBody1(), c->joint->GetBody2()};
        const Mat44 frames[2] = {c->joint->GetConstraintToBody1Matrix(), c->joint->GetConstraintToBody2Matrix()};
        for (int i = 0; i < 2; i++)
        {
            const BodyThing* t = bodies[i] == &Body::sFixedToWorld ? nullptr : thingOfBody(*bodies[i]);
            Vec3 pos = Vec3::sZero(), center = Vec3::sZero();
            Quat rot = Quat::sIdentity();
            if (t != nullptr)
            {
                shownAt(t, pos, rot);
                center = pos + rot * t->body->GetShape()->GetCenterOfMass();
            }
            ends[i] = center + rot * frames[i].GetTranslation();
            if (!near(ends[i]))
                return;
            if (t != nullptr)
                line(center, ends[i], {0.6f, 0.6f, 0.65f, 1});
            const Quat turn = rot * frames[i].GetQuaternion();
            const float size = i == 0 ? 0.15f : 0.1f;
            line(ends[i], ends[i] + turn * Vec3(size, 0, 0), {1, 0.2f, 0.2f, 1});
            line(ends[i], ends[i] + turn * Vec3(0, size, 0), {0.2f, 1, 0.2f, 1});
            line(ends[i], ends[i] + turn * Vec3(0, 0, size), {0.3f, 0.45f, 1, 1});
        }
        if (c->type == e::Constraint::Pulley)
        {
            line(ends[0], c->fixed[0], mine);
            line(c->fixed[0], c->fixed[1], mine);
            line(c->fixed[1], ends[1], mine);
        }
        else
            line(ends[0], ends[1], mine);
    }
    void vehicle(VehicleThing* v)
    {
        prepareVehicle(v);
        const VehicleConstraint* car = v->props->car;
        if (car == nullptr || !near(v->body->body->GetWorldSpaceBounds()))
            return;
        constexpr int kSides = 20;
        std::vector<Float3> corners;
        for (std::size_t i = 0; i < v->props->wheels.size(); i++)
        {
            const WheelProps& p = v->props->wheels[i];
            const float r = p.p[e::WheelParam::Radius], h = 0.5f * p.p[e::WheelParam::Width];
            corners.clear();
            for (int k = 0; k < kSides; k++)
            {
                const float a = 2 * JPH_PI * static_cast<float>(k) / kSides, b = 2 * JPH_PI * static_cast<float>(k + 1) / kSides;
                const Float3 p0(r * Cos(a), -h, r * Sin(a)), p1(r * Cos(b), -h, r * Sin(b)), q0(p0.x, h, p0.z), q1(p1.x, h, p1.z);
                for (const Float3& c : {p0, q0, q1, p0, q1, p1, Float3(0, -h, 0), p0, p1, Float3(0, h, 0), q1, q0})
                    corners.push_back(c);
            }
            float m[16];
            wheelMatrix(v, static_cast<int>(i), m);
            const Mat44 place(Vec4(m[0], m[1], m[2], 0), Vec4(m[4], m[5], m[6], 0), Vec4(m[8], m[9], m[10], 0), Vec4(Vec3(m[12], m[13], m[14]) * gMetres, 1));
            triangles(corners, place, car->GetWheels()[i]->HasContact() ? Colour{0.3f, 0.32f, 0.36f, 1} : Colour{0.65f, 0.35f, 0.35f, 1}, up, (flags & D::Shapes) != 0, true);
            Vec3 pos;
            Quat rot;
            shownAt(v->body.get(), pos, rot);
            line(pos + rot * Vec3(p.p[e::WheelParam::X], p.p[e::WheelParam::Y], p.p[e::WheelParam::Z]), place.GetTranslation(), {1, 0.6f, 0.2f, 1});
        }
    }
};
} // namespace

void debugClear()
{
    gTriangles = {};
    gLines = {};
    gKnown.clear();
}
static int readVertices(const std::vector<Vertex>& all, GMBuf& buffer, int offset)
{
    const std::size_t bytes = all.size() * sizeof(Vertex);
    std::uint8_t* p = bytesAt(buffer, offset, bytes);
    if (p == nullptr || bytes == 0)
        return 0;
    std::memcpy(p, all.data(), bytes);
    webWritten(p, bytes);
    return static_cast<int>(all.size());
}
} // namespace gmjolt

using namespace gmjolt;

std::int32_t jolt_debug_build(double world, std::int32_t flags, double x, double y, double z, double distance)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, distance);
    gTriangles.clear();
    gLines.clear();
    gBuild++;
    Builder b{w, flags, metres(x, y, z), metres(distance), w->up()};
    for (const BodyThing* body : w->bodies)
        b.body(body);
    if ((flags & D::Constraints) != 0)
        for (const auto& it : w->things)
            if (it.second->kind == e::Kind::Constraint)
                b.constraint(static_cast<const ConstraintThing*>(it.second.get()));
    if ((flags & D::Characters) != 0)
        for (const CharacterThing* c : w->characters)
        {
            Vec3 pos;
            Quat rot;
            characterPlace(c, pos, rot);
            if (b.near(pos))
                b.shape(c->inner->body->GetShape(), pos, c->who->GetRotation(), {0.35f, 0.85f, 0.8f, 1}, false);
        }
    if ((flags & D::Vehicles) != 0)
        for (VehicleThing* v : w->vehicles)
            b.vehicle(v);
    if ((flags & D::Contacts) != 0)
        for (const Event& ev : w->events)
            if (ev.event <= e::Event::Stay && b.near(ev.point))
            {
                cross(ev.point, 0.04f, {1, 0.25f, 0.2f, 1});
                line(ev.point, ev.point + ev.normal * 0.25f, {1, 0.25f, 0.2f, 1});
            }
    for (auto it = gKnown.begin(); it != gKnown.end();)
        it = it->second.used < gBuild - 120 || it->second.shape->GetRefCount() == 1 ? gKnown.erase(it) : std::next(it);
    return static_cast<int>(gTriangles.size());
}
std::int32_t jolt_debug_count_lines() { return succeed(), static_cast<int>(gLines.size()); }
std::int32_t jolt_debug_read_triangles(GMBuf buffer, std::int32_t offset) { return succeed(), readVertices(gTriangles, buffer, offset); }
std::int32_t jolt_debug_read_lines(GMBuf buffer, std::int32_t offset) { return succeed(), readVertices(gLines, buffer, offset); }
