// Questions: rays, moving shapes, overlaps
#include "jt_core.h"

#include <Jolt/Physics/Collision/CastResult.h>
#include <Jolt/Physics/Collision/CollidePointResult.h>
#include <Jolt/Physics/Collision/CollideShape.h>
#include <Jolt/Physics/Collision/CollisionCollectorImpl.h>
#include <Jolt/Physics/Collision/RayCast.h>
#include <Jolt/Physics/Collision/Shape/SphereShape.h>
#include <Jolt/Physics/Collision/ShapeCast.h>

#include <algorithm>

namespace gmjolt
{
namespace
{
namespace S = e::Solid;

class Filter final : public BroadPhaseLayerFilter, public ObjectLayerFilter, public BodyFilter
{
public:
    Filter(double mask, int flags) : mMask(bits30(mask)), mFlags(flags) {}
    std::vector<BodyID> ignored; // few

    bool ShouldCollide(BroadPhaseLayer layer) const override { return (mFlags & (layer == BroadPhaseLayer(0) ? S::NoStatic : S::NoMoving)) == 0; }
    bool ShouldCollide(ObjectLayer layer) const override { return (layer & mMask) != 0 && (mFlags & ((layer & kMovesBit) == 0 ? S::NoStatic : S::NoMoving)) == 0; }
    bool ShouldCollide(const BodyID& id) const override { return std::find(ignored.begin(), ignored.end(), id) == ignored.end(); }
    bool ShouldCollideLocked(const Body& body) const override { return !body.IsSensor() || (mFlags & S::Sensors) != 0; }

private:
    ObjectLayer mMask;
    int mFlags;
};

// The thing a question does not count: 0, or a body, character, vehicle or ragdoll of this world. false + fail
bool readIgnore(const World* w, double handle, Filter& f)
{
    if (handle == 0)
        return true;
    const Thing* t = findThing(handle);
    if (t == nullptr)
        return true; // it is gone: nothing to leave out
    if (t->world == w)
        switch (t->kind)
        {
            case e::Kind::Body: f.ignored.push_back(static_cast<const BodyThing*>(t)->id); return true;
            case e::Kind::Character: f.ignored.push_back(static_cast<const CharacterThing*>(t)->inner->id); return true;
            case e::Kind::Vehicle: f.ignored.push_back(static_cast<const VehicleThing*>(t)->body->id); return true;
            case e::Kind::Ragdoll:
                for (const std::shared_ptr<BodyThing>& b : static_cast<const RagdollThing*>(t)->bodies)
                    f.ignored.push_back(b->id);
                return true;
            default: break;
        }
    fail(e::Error::WrongKind, "ignore must be 0 or a body, character, vehicle or ragdoll of this world");
    return false;
}

const Body* bodyIn(const World* w, const BodyID& id) { return w->system.GetBodyLockInterfaceNoLock().TryGetBody(id); }

// --- rays
RayCastSettings raySettings(int flags)
{
    RayCastSettings s;
    s.mBackFaceModeTriangles = (flags & S::BackFaces) != 0 ? EBackFaceMode::CollideWithBackFaces : EBackFaceMode::IgnoreBackFaces;
    return s;
}
Hit rayHit(const World* w, const RRayCast& ray, const BodyID& id, const SubShapeID& sub, float fraction)
{
    Hit h;
    h.body = id;
    h.sub = sub;
    h.fraction = fraction;
    h.distance = fraction * ray.mDirection.Length();
    const RVec3 at = ray.GetPointOnRay(fraction);
    h.point = Vec3(at);
    h.normal = bodyIn(w, id)->GetWorldSpaceSurfaceNormal(sub, at);
    if (h.normal.Dot(ray.mDirection) > 0 && fraction > 0) // the back of a triangle
        h.normal = -h.normal;
    return h;
}
bool castRay(const World* w, const RRayCast& ray, const RayCastSettings& s, const Filter& f, Hit& out)
{
    if (ray.mDirection.LengthSq() <= 0)
        return false;
    ClosestHitCollisionCollector<CastRayCollector> best;
    w->system.GetNarrowPhaseQueryNoLock().CastRay(ray, s, best, f, f, f);
    if (!best.HadHit())
        return false;
    out = rayHit(w, ray, best.mHit.mBodyID, best.mHit.mSubShapeID2, best.mHit.mFraction);
    return true;
}

// --- shapes
const Shape* movingShape(double handle)
{
    const ShapeThing* t = shapeOf(handle);
    if (t != nullptr && onlyStatic(t->shape))
    {
        fail(e::Error::NotSupported, "a question can't be asked with a mesh, a height field or a plane");
        return nullptr;
    }
    return t != nullptr ? t->shape.GetPtr() : nullptr;
}
ShapeCastSettings castSettings(int flags)
{
    ShapeCastSettings s;
    s.mBackFaceModeTriangles = (flags & S::BackFaces) != 0 ? EBackFaceMode::CollideWithBackFaces : EBackFaceMode::IgnoreBackFaces;
    s.mBackFaceModeConvex = EBackFaceMode::CollideWithBackFaces; // what it starts in counts
    s.mReturnDeepestPoint = (flags & S::Precise) != 0;
    return s;
}
Hit castHit(const ShapeCastResult& r, RVec3Arg base, float length)
{
    Hit h;
    h.body = r.mBodyID2;
    h.sub = r.mSubShapeID2;
    h.fraction = r.mFraction;
    h.distance = r.mFraction > 0 ? r.mFraction * length : -r.mPenetrationDepth;
    h.point = Vec3(base + r.mContactPointOn2);
    h.normal = -r.mPenetrationAxis.NormalizedOr(Vec3::sZero());
    return h;
}

// The best hit of every body
template <class Collector> class PerBody final : public Collector
{
public:
    using Result = typename Collector::ResultType;
    std::vector<Result> hits;
    void AddHit(const Result& r) override
    {
        const BodyID id = idOf(r);
        for (Result& h : hits)
            if (idOf(h) == id)
            {
                if (better(r, h))
                    h = r;
                return;
            }
        hits.push_back(r);
    }

private:
    static BodyID idOf(const CollideShapeResult& r) { return r.mBodyID2; }
    static BodyID idOf(const CollidePointResult& r) { return r.mBodyID; }
    template <class T> static bool better(const T& a, const T& b)
    {
        const float x = a.GetEarlyOutFraction(), y = b.GetEarlyOutFraction();
        return x < y || (x == y && a.mSubShapeID2.GetValue() < b.mSubShapeID2.GetValue());
    }
};

// Nearest (deepest) first, then in the order the bodies were made: the same on every machine
int writeHits(World* w, std::vector<Hit>& hits, GMBuf& buffer, int offset)
{
    const auto seqOf = [w](const Hit& h) { return thingOfBody(*bodyIn(w, h.body))->seq; };
    std::sort(hits.begin(), hits.end(), [&](const Hit& a, const Hit& b) {
        if (a.fraction != b.fraction) return a.fraction < b.fraction;
        if (a.distance != b.distance) return a.distance < b.distance;
        const std::uint32_t x = seqOf(a), y = seqOf(b);
        return x != y ? x < y : a.sub.GetValue() < b.sub.GetValue();
    });
    if (offset < 0)
    {
        fail(e::Error::InvalidArgument, "offset is less than 0");
        return 0;
    }
    const std::size_t n = std::min(hits.size(), roomAt(buffer, offset) / kHitBytes);
    if (n > 0)
    {
        std::uint8_t* p = static_cast<std::uint8_t*>(buffer.data()) + offset;
        Writer out{p};
        for (std::size_t i = 0; i < n; i++)
            writeHit(out, w, hits[i]);
        webWritten(p, n * kHitBytes);
    }
    return static_cast<int>(hits.size());
}
std::optional<gm_structs::JoltHit> hitOut(World* w, const Hit& h)
{
    const Body* body = bodyIn(w, h.body);
    const BodyThing* t = thingOfBody(*body);
    gm_structs::JoltHit o = {};
    o.body = t->handle;
    o.user = t->props->user;
    o.fraction = static_cast<double>(h.fraction);
    o.distance = units(h.distance);
    o.x = units(h.point.GetX());
    o.y = units(h.point.GetY());
    o.z = units(h.point.GetZ());
    o.nx = static_cast<double>(h.normal.GetX());
    o.ny = static_cast<double>(h.normal.GetY());
    o.nz = static_cast<double>(h.normal.GetZ());
    o.part = partOf(body->GetShape(), h.sub);
    o.triangle = triangleOf(body->GetShape(), h.sub);
    return o;
}

int overlap(World* w, const Shape* shape, Vec3Arg pos, QuatArg rot, const Filter& f, int flags, GMBuf& buffer, int offset)
{
    CollideShapeSettings s;
    s.mBackFaceMode = (flags & S::BackFaces) != 0 ? EBackFaceMode::CollideWithBackFaces : EBackFaceMode::IgnoreBackFaces;
    PerBody<CollideShapeCollector> all;
    const RVec3 base(pos);
    w->system.GetNarrowPhaseQueryNoLock().CollideShape(shape, Vec3::sReplicate(1), RMat44::sRotationTranslation(rot, base).PreTranslated(shape->GetCenterOfMass()), s, base, all, f, f, f);
    std::vector<Hit> hits;
    for (const CollideShapeResult& r : all.hits)
    {
        Hit h;
        h.body = r.mBodyID2;
        h.sub = r.mSubShapeID2;
        h.distance = -r.mPenetrationDepth;
        h.point = Vec3(base + r.mContactPointOn2);
        h.normal = -r.mPenetrationAxis.NormalizedOr(Vec3::sZero());
        hits.push_back(h);
    }
    return writeHits(w, hits, buffer, offset);
}
} // namespace

void writeHit(Writer& out, World* w, const Hit& h)
{
    const Body* body = bodyIn(w, h.body);
    const BodyThing* t = thingOfBody(*body);
    out.f64(t->handle);
    out.f64(t->props->user);
    out.f32(h.fraction);
    out.f32(h.distance * gUnits);
    out.vec(h.point * gUnits);
    out.vec(h.normal);
    out.s32(partOf(body->GetShape(), h.sub));
    out.s32(triangleOf(body->GetShape(), h.sub));
}
} // namespace gmjolt

using namespace gmjolt;

#define JT_QUESTION(bad, ...) \
    World* w = worldOf(world); \
    if (w == nullptr) \
        return bad; \
    JT_NUMBERS(bad, __VA_ARGS__); \
    Filter f(mask, flags); \
    if (!readIgnore(w, ignore, f)) \
        return bad

std::optional<gm_structs::JoltHit> jolt_raycast(double world, double x, double y, double z, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags)
{
    JT_QUESTION(std::nullopt, x, y, z, dx, dy, dz);
    Hit h;
    if (!castRay(w, RRayCast(metres(x, y, z), metres(dx, dy, dz)), raySettings(flags), f, h))
        return std::nullopt;
    return hitOut(w, h);
}
std::int32_t jolt_raycast_all(double world, double x, double y, double z, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, x, y, z, dx, dy, dz);
    const RRayCast ray(metres(x, y, z), metres(dx, dy, dz));
    if (ray.mDirection.LengthSq() <= 0)
        return 0;
    AllHitCollisionCollector<CastRayCollector> all;
    w->system.GetNarrowPhaseQueryNoLock().CastRay(ray, raySettings(flags), all, f, f, f);
    std::vector<Hit> hits;
    hits.reserve(all.mHits.size());
    for (const RayCastResult& r : all.mHits)
        hits.push_back(rayHit(w, ray, r.mBodyID, r.mSubShapeID2, r.mFraction));
    return writeHits(w, hits, buffer, offset);
}
std::int32_t jolt_raycast_many(double world, GMBuf rays, std::int32_t rays_offset, std::int32_t count, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, 0.0);
    if (!inRange(count, 0, 1e7, "count"))
        return 0;
    const std::size_t n = static_cast<std::size_t>(count);
    const std::uint8_t* in = bytesAt(rays, rays_offset, n * 24);
    std::uint8_t* p = in != nullptr ? bytesAt(buffer, offset, n * kHitBytes) : nullptr;
    if (p == nullptr || n == 0)
        return 0;
    webReading(in, n * 24);
    const RayCastSettings s = raySettings(flags);
    Writer out{p};
    int found = 0;
    for (std::size_t i = 0; i < n; i++)
    {
        const Vec3 from = readVec(in + i * 24) * gMetres;
        const Vec3 way = readVec(in + i * 24 + 12) * gMetres;
        Hit h;
        if (finiteVec(from) && finiteVec(way) && castRay(w, RRayCast(from, way), s, f, h))
        {
            writeHit(out, w, h);
            found++;
            continue;
        }
        std::memset(out.p, 0, kHitBytes);
        out.p += 16;
        out.f32(1); // all the way
        out.f32(finiteVec(way) ? way.Length() * gUnits : 0.0f);
        out.p += kHitBytes - 24;
    }
    webWritten(p, n * kHitBytes);
    return found;
}

std::optional<gm_structs::JoltHit> jolt_shapecast(double world, double shape, double x, double y, double z, double rx, double ry, double rz, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags)
{
    JT_QUESTION(std::nullopt, x, y, z, rx, ry, rz, dx, dy, dz);
    const Shape* s = movingShape(shape);
    if (s == nullptr)
        return std::nullopt;
    const RVec3 base(metres(x, y, z));
    const Vec3 way = metres(dx, dy, dz);
    ClosestHitCollisionCollector<CastShapeCollector> best;
    w->system.GetNarrowPhaseQueryNoLock().CastShape(RShapeCast::sFromWorldTransform(s, Vec3::sReplicate(1), RMat44::sRotationTranslation(fromAngles(rx, ry, rz), base), way), castSettings(flags), base, best, f, f, f);
    if (!best.HadHit())
        return std::nullopt;
    return hitOut(w, castHit(best.mHit, base, way.Length()));
}
std::int32_t jolt_shapecast_all(double world, double shape, double x, double y, double z, double rx, double ry, double rz, double dx, double dy, double dz, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, x, y, z, rx, ry, rz, dx, dy, dz);
    const Shape* s = movingShape(shape);
    if (s == nullptr)
        return 0;
    const RVec3 base(metres(x, y, z));
    const Vec3 way = metres(dx, dy, dz);
    PerBody<CastShapeCollector> all;
    w->system.GetNarrowPhaseQueryNoLock().CastShape(RShapeCast::sFromWorldTransform(s, Vec3::sReplicate(1), RMat44::sRotationTranslation(fromAngles(rx, ry, rz), base), way), castSettings(flags), base, all, f, f, f);
    std::vector<Hit> hits;
    for (const ShapeCastResult& r : all.hits)
        hits.push_back(castHit(r, base, way.Length()));
    return writeHits(w, hits, buffer, offset);
}

std::int32_t jolt_overlap(double world, double shape, double x, double y, double z, double rx, double ry, double rz, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, x, y, z, rx, ry, rz);
    const Shape* s = movingShape(shape);
    return s == nullptr ? 0 : overlap(w, s, metres(x, y, z), fromAngles(rx, ry, rz), f, flags, buffer, offset);
}
std::int32_t jolt_overlap_sphere(double world, double x, double y, double z, double radius, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, x, y, z, radius);
    if (metres(radius) < 1e-5f)
    {
        fail(e::Error::InvalidArgument, "radius must be more than 0");
        return 0;
    }
    SphereShape ball(metres(radius));
    ball.SetEmbedded();
    return overlap(w, &ball, metres(x, y, z), Quat::sIdentity(), f, flags, buffer, offset);
}
std::int32_t jolt_overlap_box(double world, double x1, double y1, double z1, double x2, double y2, double z2, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, x1, y1, z1, x2, y2, z2);
    const AABox box = AABox::sFromTwoPoints(metres(x1, y1, z1), metres(x2, y2, z2));
    AllHitCollisionCollector<CollideShapeBodyCollector> all;
    w->system.GetBroadPhaseQuery().CollideAABox(box, all, f, f);
    std::vector<Hit> hits;
    for (const BodyID& id : all.mHits)
    {
        const Body* body = bodyIn(w, id);
        if (body == nullptr || !f.ShouldCollide(id) || !f.ShouldCollideLocked(*body) || !body->GetWorldSpaceBounds().Overlaps(box))
            continue;
        Hit h;
        h.body = id;
        hits.push_back(h);
    }
    return writeHits(w, hits, buffer, offset);
}
std::int32_t jolt_overlap_point(double world, double x, double y, double z, double mask, double ignore, std::int32_t flags, GMBuf buffer, std::int32_t offset)
{
    JT_QUESTION(0, x, y, z);
    const Vec3 at = metres(x, y, z);
    PerBody<CollidePointCollector> all;
    w->system.GetNarrowPhaseQueryNoLock().CollidePoint(RVec3(at), all, f, f, f);
    std::vector<Hit> hits;
    for (const CollidePointResult& r : all.hits)
    {
        Hit h;
        h.body = r.mBodyID;
        h.sub = r.mSubShapeID2;
        h.point = at;
        hits.push_back(h);
    }
    return writeHits(w, hits, buffer, offset);
}
