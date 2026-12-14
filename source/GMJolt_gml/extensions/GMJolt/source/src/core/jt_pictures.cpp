// What a world tells about all its bodies in one call: matrices, moved records, the hash, the bounds; and explosions
#include "jt_core.h"

#include <Jolt/Physics/SoftBody/SoftBodyMotionProperties.h>

#include <cstdio>

using namespace gmjolt;

namespace
{
// Collects matrices into slots. Slots without gaps between them go to the web's buffer in one copy
struct Slots
{
    std::uint8_t* base;
    std::uint64_t room, stride;
    int written = 0;
    std::uint8_t *from = nullptr, *to = nullptr;

    void put(int slot, const float* m)
    {
        const std::uint64_t at = static_cast<std::uint64_t>(slot) * stride;
        if (slot < 0 || at + 64 > room)
            return;
        std::uint8_t* p = base + at;
        std::memcpy(p, m, 64);
        written++;
        if (p != to)
        {
            flush();
            from = p;
        }
        to = p + 64;
    }
    void flush()
    {
        if (from != nullptr)
            webWritten(from, static_cast<std::size_t>(to - from));
        from = to = nullptr;
    }
    void body(const BodyThing* b)
    {
        float m[16] = {};
        if (!b->props->enabled) // not in the world: nothing to see
        {
            if (b->props->slot >= 0)
                put(b->props->slot, m);
            if (b->car != nullptr)
                for (const auto& wheel : b->car->props->wheels)
                    if (wheel.p[e::WheelParam::Slot] >= 0)
                        put(static_cast<int>(wheel.p[e::WheelParam::Slot]), m);
            return;
        }
        if (b->props->slot >= 0)
        {
            Vec3 pos;
            Quat rot;
            shownAt(b, pos, rot);
            writeMatrix(m, pos, rot, b->props->scale);
            put(b->props->slot, m);
        }
        if (b->car == nullptr)
            return;
        prepareVehicle(b->car);
        for (std::size_t i = 0; i < b->car->props->wheels.size(); i++)
        {
            const int slot = static_cast<int>(b->car->props->wheels[i].p[e::WheelParam::Slot]);
            if (slot >= 0)
            {
                wheelMatrix(b->car, static_cast<int>(i), m);
                put(slot, m);
            }
        }
    }
    void character(const CharacterThing* c)
    {
        if (c->props->slot < 0)
            return;
        float m[16] = {};
        if (c->props->enabled)
        {
            Vec3 pos;
            Quat rot;
            characterPlace(c, pos, rot);
            writeMatrix(m, pos, rot, Vec3::sReplicate(1));
        }
        put(c->props->slot, m);
    }
};

template <class F> void eachMoved(World* w, F f)
{
    for (const BodyThing* b : w->moving)
        if (b->owner == 0)
            f(static_cast<const Thing*>(b));
    for (const CharacterThing* c : w->characters)
        if (c->tracked)
            f(static_cast<const Thing*>(c));
    for (const Thing* t : w->restored)
        if (t->kind == e::Kind::Body ? !static_cast<const BodyThing*>(t)->tracked : !static_cast<const CharacterThing*>(t)->tracked)
            f(t);
}
} // namespace

std::int32_t jolt_world_write_matrices(double world, GMBuf buffer, std::int32_t offset, std::int32_t stride, bool all)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    if (stride == 0)
        stride = 64;
    if (stride < 64 || (stride & 3) != 0)
    {
        fail(e::Error::InvalidArgument, "stride must be 0, or at least 64 and a multiple of 4");
        return 0;
    }
    std::uint8_t* base = bytesAt(buffer, offset, 0);
    if (base == nullptr)
        return 0;
    Slots out{base, roomAt(buffer, offset), static_cast<std::uint64_t>(stride)};
    static const float kNothing[16] = {};
    for (const int slot : w->emptied)
        out.put(slot, kNothing);
    w->emptied.clear();
    out.written = 0;
    if (all)
    {
        for (const BodyThing* b : w->bodies)
            out.body(b);
        for (const CharacterThing* c : w->characters)
            out.character(c);
    }
    else
    {
        std::size_t keep = 0;
        for (Thing* t : w->pictures)
        {
            bool still; // it moves on: again next time
            if (t->kind == e::Kind::Body)
            {
                BodyThing* b = static_cast<BodyThing*>(t);
                out.body(b);
                still = b->pending = b->tracked;
            }
            else
            {
                CharacterThing* c = static_cast<CharacterThing*>(t);
                out.character(c);
                still = c->pending = c->tracked;
            }
            if (still)
                w->pictures[keep++] = t;
        }
        w->pictures.resize(keep);
    }
    out.flush();
    succeed();
    return out.written;
}

std::int32_t jolt_world_count_moved(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    int n = 0;
    eachMoved(w, [&](const Thing*) { n++; });
    return n;
}
std::int32_t jolt_world_read_moved(double world, GMBuf buffer, std::int32_t offset)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    const int n = jolt_world_count_moved(world);
    std::uint8_t* p = bytesAt(buffer, offset, static_cast<std::uint64_t>(n) * 48);
    if (p == nullptr || n == 0)
        return 0;
    Writer out{p};
    eachMoved(w, [&](const Thing* t) {
        Vec3 pos;
        Quat rot;
        double user;
        float speed;
        int slot;
        if (t->kind == e::Kind::Body)
        {
            const BodyThing* b = static_cast<const BodyThing*>(t);
            shownAt(b, pos, rot);
            user = b->props->user;
            slot = b->props->slot;
            speed = b->body->GetLinearVelocity().Length();
        }
        else
        {
            const CharacterThing* c = static_cast<const CharacterThing*>(t);
            characterPlace(c, pos, rot);
            user = c->props->user;
            slot = c->props->slot;
            speed = c->who->GetLinearVelocity().Length();
        }
        out.f64(t->handle);
        out.f64(user);
        out.vec(pos * gUnits);
        out.vec(toAngles(rot));
        out.f32(speed * gUnits);
        out.s32(slot);
    });
    webWritten(p, static_cast<std::size_t>(n) * 48);
    return n;
}

std::int32_t jolt_world_wake(double world, double x1, double y1, double z1, double x2, double y2, double z2)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x1, y1, z1, x2, y2, z2);
    w->bi().ActivateBodiesInAABox(AABox::sFromTwoPoints(metres(x1, y1, z1), metres(x2, y2, z2)), BroadPhaseLayerFilter(), ObjectLayerFilter());
    return e::Error::Ok;
}
std::int32_t jolt_world_explode(double world, double x, double y, double z, double radius, double speed, double lift, double mask)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, radius, speed, lift, mask);
    if (radius <= 0)
    {
        fail(e::Error::InvalidArgument, "radius must be more than 0");
        return 0;
    }
    const Vec3 middle = metres(x, y, z), up = w->up();
    const float r = metres(radius), s = metres(speed), l = static_cast<float>(lift);
    const std::uint32_t bits = bits30(mask);
    int n = 0;
    Vec3 v;
    const auto push = [&](Vec3Arg at) { // the change of speed there
        const Vec3 d = at - middle;
        const float length = d.Length();
        if (length >= r)
            return false;
        v = (d.NormalizedOr(up) + up * l) * (s * (1 - length / r));
        return true;
    };
    for (BodyThing* b : w->bodies)
    {
        if ((b->props->layer & bits) == 0 || b->props->sensor || !b->body->IsInBroadPhase())
            continue;
        if (b->isSoft())
        {
            bool any = false;
            SoftBodyMotionProperties* m = static_cast<SoftBodyMotionProperties*>(b->body->GetMotionProperties());
            const Mat44 to = b->body->GetCenterOfMassTransform();
            for (SoftBodyVertex& vertex : m->GetVertices())
                if (vertex.mInvMass > 0 && push(to * vertex.mPosition))
                {
                    vertex.mVelocity += to.Multiply3x3Transposed(v);
                    any = true;
                }
            if (any)
            {
                w->bi().ActivateBody(b->id);
                n++;
            }
        }
        else if (b->props->type == e::Body::Dynamic && push(Vec3(b->body->GetCenterOfMassPosition())))
        {
            w->bi().ActivateBody(b->id);
            b->body->SetLinearVelocityClamped(b->body->GetLinearVelocity() + v);
            n++;
        }
    }
    return n;
}

std::string jolt_world_hash(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return "";
    std::uint64_t h = hashBytes("", 0);
    const auto add = [&](Vec3Arg v) {
        const float f[3] = {v.GetX(), v.GetY(), v.GetZ()};
        h = hashBytes(f, 12, h);
    };
    for (const BodyThing* b : w->bodies)
    {
        h = hashBytes(&b->seq, 4, h);
        add(Vec3(b->body->GetCenterOfMassPosition()));
        const Quat q = b->body->GetRotation();
        const float f[4] = {q.GetX(), q.GetY(), q.GetZ(), q.GetW()};
        h = hashBytes(f, 16, h);
        if (b->props->type == e::Body::Static)
            continue;
        add(b->body->GetLinearVelocity());
        add(b->body->GetAngularVelocity());
        if (b->isSoft())
            for (const SoftBodyVertex& v : static_cast<const SoftBodyMotionProperties*>(b->body->GetMotionProperties())->GetVertices())
            {
                add(v.mPosition);
                add(v.mVelocity);
            }
    }
    for (const CharacterThing* c : w->characters)
    {
        add(Vec3(c->who->GetPosition()));
        add(c->who->GetLinearVelocity());
    }
    for (const VehicleThing* v : w->vehicles)
        if (v->props->car != nullptr)
            for (const Wheel* wheel : v->props->car->GetWheels())
                add(Vec3(wheel->GetAngularVelocity(), wheel->GetRotationAngle(), wheel->GetSuspensionLength()));
    char text[20];
    std::snprintf(text, sizeof text, "%016llx", static_cast<unsigned long long>(h));
    return text;
}

std::optional<gm_structs::JoltBounds> jolt_world_get_bounds(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return std::nullopt;
    AABox all;
    for (const BodyThing* b : w->bodies)
        if (b->body->IsInBroadPhase())
            all.Encapsulate(b->body->GetWorldSpaceBounds());
    if (!all.IsValid())
        return std::nullopt;
    return boundsOut(all);
}
