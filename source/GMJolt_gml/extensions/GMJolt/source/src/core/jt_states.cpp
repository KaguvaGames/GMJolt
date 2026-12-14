// States: the world as it was.
// A state has two halves. Its structure is what exists, with the settings: states that were saved while nothing changed share one. Its motion is the rest, as bytes
#include "jt_core.h"

#include <Jolt/Physics/SoftBody/SoftBodyMotionProperties.h>

#include <algorithm>

namespace gmjolt
{
namespace
{
constexpr std::uint32_t kMagic = 0x31534a47; // GJS1

template <class F> void eachProps(Thing* t, F f) // f(the Shared of this thing)
{
    switch (t->kind)
    {
        case e::Kind::Body: f(static_cast<BodyThing*>(t)->props); break;
        case e::Kind::Constraint: f(static_cast<ConstraintThing*>(t)->props); break;
        case e::Kind::Character: f(static_cast<CharacterThing*>(t)->props); break;
        case e::Kind::Vehicle: f(static_cast<VehicleThing*>(t)->props); break;
        default: break;
    }
}
template <class T> std::shared_ptr<T> swapProps(Shared<T>& now, const std::shared_ptr<void>& to) // returns the old ones
{
    std::shared_ptr<T> old = now.p;
    now.p = std::static_pointer_cast<T>(to);
    return old;
}
std::vector<Thing*> thingsInOrder(const World* w)
{
    std::vector<Thing*> all;
    all.reserve(w->things.size());
    for (const auto& it : w->things)
        all.push_back(it.second.get());
    std::sort(all.begin(), all.end(), [](const Thing* a, const Thing* b) { return a->seq < b->seq; });
    return all;
}
void clearFlag(Body* b)
{
    if (b->IsCollisionCacheInvalid())
        b->ValidateContactCacheInternal();
}

// ---------------------------------------------------------------------------------------------------------------- motion
template <class S> void settingsIo(S& s, PhysicsSettings& p, void (*io)(S&, float&), void (*ioInt)(S&, std::int32_t&))
{
    std::int32_t velocity = static_cast<std::int32_t>(p.mNumVelocitySteps), position = static_cast<std::int32_t>(p.mNumPositionSteps), sleep = p.mAllowSleeping;
    ioInt(s, velocity);
    ioInt(s, position);
    ioInt(s, sleep);
    io(s, p.mTimeBeforeSleep);
    io(s, p.mPointVelocitySleepThreshold);
    io(s, p.mMinVelocityForRestitution);
    io(s, p.mPenetrationSlop);
    p.mNumVelocitySteps = static_cast<uint>(velocity);
    p.mNumPositionSteps = static_cast<uint>(position);
    p.mAllowSleeping = sleep != 0;
}
template <class S, class F> void podIo(S& s, WorldPod& p, F io) // one by one: no padding in the bytes
{
    io(s, p.steps);
    io(s, p.time);
    io(s, p.accumulator);
    io(s, p.rate);
    io(s, p.alpha);
    io(s, p.lastRate);
    io(s, p.maxSteps);
    io(s, p.subSteps);
    io(s, p.up);
    io(s, p.rightHanded);
    io(s, p.interpolate);
    io(s, p.pendingSteps);
}
struct Put
{
    template <class T> void operator()(Bytes& s, T& v) const { s.Write(v); }
};
struct Get
{
    template <class T> void operator()(Bytes& s, T& v) const { s.Read(v); }
};

void saveMotion(World* w, Bytes& s)
{
    WorldPod pod = w->pod;
    podIo(s, pod, Put());
    PhysicsSettings settings = w->system.GetPhysicsSettings();
    settingsIo<Bytes>(s, settings, [](Bytes& b, float& v) { b.Write(v); }, [](Bytes& b, std::int32_t& v) { b.Write(v); });
    w->system.SaveState(s);
    std::uint32_t tracked = 0, stale = 0;
    for (const BodyThing* b : w->bodies)
    {
        if (!b->body->IsInBroadPhase()) // Jolt leaves these out
            b->body->SaveState(s);
        stale += b->body->IsCollisionCacheInvalid();
    }
    s.Write(stale);
    if (stale > 0)
        for (const BodyThing* b : w->bodies)
            if (b->body->IsCollisionCacheInvalid())
                s.Write(b->seq);
    tracked = static_cast<std::uint32_t>(w->moving.size());
    s.Write(tracked);
    for (const BodyThing* b : w->moving)
    {
        s.Write(b->seq);
        s.Write(static_cast<std::int32_t>(b->idle));
        s.Write(b->prevPos);
        s.Write(b->prevRot);
    }
    for (const CharacterThing* c : w->characters)
        saveCharacter(c, s);
    for (const VehicleThing* v : w->vehicles)
        saveVehicle(v, s);
    // Pairs in a fixed order: two machines write the same bytes
    std::vector<std::pair<std::uint64_t, std::int32_t>> touching(w->touching.begin(), w->touching.end());
    std::sort(touching.begin(), touching.end());
    s.Write(static_cast<std::uint32_t>(touching.size()));
    for (const auto& it : touching)
    {
        s.Write(it.first);
        s.Write(it.second);
    }
    s.Write(static_cast<std::uint32_t>(w->late.size()));
    for (const Event& ev : w->late)
    {
        s.Write(static_cast<std::int32_t>(ev.event));
        s.Write(static_cast<std::int32_t>(ev.step));
        s.Write(ev.a - w->handle); // without the number of the world: the other machine's may be another one
        s.Write(ev.b - w->handle);
        s.Write(ev.userA);
        s.Write(ev.userB);
        s.Write(ev.point);
        s.Write(ev.normal);
        s.Write(ev.speed);
    }
}
bool restoreMotion(World* w, Bytes& s)
{
    podIo(s, w->pod, Get());
    PhysicsSettings settings = w->system.GetPhysicsSettings();
    settingsIo<Bytes>(s, settings, [](Bytes& b, float& v) { b.Read(v); }, [](Bytes& b, std::int32_t& v) { b.Read(v); });
    w->system.SetPhysicsSettings(settings);
    std::vector<std::pair<Vec3, Quat>> were; // before
    were.reserve(w->bodies.size());
    for (const BodyThing* b : w->bodies)
        were.emplace_back(Vec3(b->body->GetPosition()), b->body->GetRotation());
    const std::unordered_set<const Thing*> back(w->restored.begin(), w->restored.end());
    if (!w->system.RestoreState(s))
        return false;
    for (std::size_t i = 0; i < w->bodies.size(); i++)
    {
        BodyThing* b = w->bodies[i];
        if (!b->body->IsInBroadPhase())
            b->body->RestoreState(s);
        clearFlag(b->body);
        b->tracked = false;
        b->prevPos = Vec3(b->body->GetPosition());
        b->prevRot = b->body->GetRotation();
        if (b->owner == 0 && back.count(b) == 0 && (b->prevPos != were[i].first || b->prevRot != were[i].second))
            w->restored.push_back(b);
        touchPicture(b);
    }
    const auto next = [&](int kind) -> Thing* {
        std::uint32_t seq = 0;
        s.Read(seq);
        const auto it = w->things.find(seq);
        return it != w->things.end() && it->second->kind == kind ? it->second.get() : nullptr;
    };
    std::uint32_t n = 0;
    s.Read(n);
    for (std::uint32_t i = 0; i < n; i++)
    {
        BodyThing* b = static_cast<BodyThing*>(next(e::Kind::Body));
        if (b == nullptr)
            return false;
        w->bi().InvalidateContactCache(b->id);
    }
    w->moving.clear();
    s.Read(n);
    for (std::uint32_t i = 0; i < n; i++)
    {
        BodyThing* b = static_cast<BodyThing*>(next(e::Kind::Body));
        if (b == nullptr)
            return false;
        std::int32_t idle = 0;
        s.Read(idle);
        s.Read(b->prevPos);
        s.Read(b->prevRot);
        b->idle = idle;
        b->tracked = true;
        w->moving.push_back(b);
    }
    for (CharacterThing* c : w->characters)
    {
        restoreCharacter(c, s);
        if (back.count(c) == 0)
            w->restored.push_back(c);
    }
    for (VehicleThing* v : w->vehicles)
        restoreVehicle(v, s);
    w->touching.clear();
    s.Read(n);
    for (std::uint32_t i = 0; i < n && !s.IsFailed(); i++)
    {
        std::uint64_t pair = 0;
        std::int32_t stamp = 0;
        s.Read(pair);
        s.Read(stamp);
        w->touching[pair] = stamp;
    }
    w->events.clear();
    w->late.clear();
    s.Read(n);
    for (std::uint32_t i = 0; i < n && !s.IsFailed(); i++)
    {
        Event ev = {};
        std::int32_t event = 0, step = 0;
        s.Read(event);
        s.Read(step);
        s.Read(ev.a);
        s.Read(ev.b);
        s.Read(ev.userA);
        s.Read(ev.userB);
        s.Read(ev.point);
        s.Read(ev.normal);
        s.Read(ev.speed);
        ev.event = event;
        ev.step = step;
        ev.a += w->handle;
        ev.b += w->handle;
        w->late.push_back(ev);
    }
    return !s.IsFailed();
}

// ---------------------------------------------------------------------------------------------------------------- structure
void takeOut(World* w, Thing* t) // a thing the state does not know. Not its number
{
    t->alive = false;
    switch (t->kind)
    {
        case e::Kind::Vehicle:
            detachVehicle(static_cast<VehicleThing*>(t));
            static_cast<VehicleThing*>(t)->body->car = nullptr;
            break;
        case e::Kind::Constraint:
            w->system.RemoveConstraint(static_cast<ConstraintThing*>(t)->joint);
            detachConstraint(static_cast<ConstraintThing*>(t));
            break;
        case e::Kind::Body:
        {
            BodyThing* b = static_cast<BodyThing*>(t);
            clearFlag(b->body);
            detachBody(b);
            b->tracked = b->pending = b->isPushed = false;
            break;
        }
        case e::Kind::Character: static_cast<CharacterThing*>(t)->tracked = static_cast<CharacterThing*>(t)->pending = false; break;
        default: break;
    }
}
void restoreStructure(World* w, const std::shared_ptr<const Structure>& to)
{
    std::unordered_map<std::uint32_t, ThingRef> things;
    things.reserve(to->things.size());
    for (const Structure::Entry& entry : to->things)
        things[entry.thing->seq] = entry.thing;
    // Numbers may have been used twice: after another restore, for another thing
    const auto stays = [&](const Thing* t) {
        const auto it = things.find(t->seq);
        return it != things.end() && it->second.get() == t;
    };
    // Out: what holds others first
    const std::vector<Thing*> now = thingsInOrder(w);
    const std::unordered_map<std::uint32_t, ThingRef> keep = w->things; // until the end of this function
    for (const int kind : {static_cast<int>(e::Kind::Vehicle), static_cast<int>(e::Kind::Constraint), static_cast<int>(e::Kind::Character), static_cast<int>(e::Kind::Body), static_cast<int>(e::Kind::Ragdoll)})
        for (Thing* t : now)
            if (t->kind == kind && !stays(t))
                takeOut(w, t);
    w->things = std::move(things);
    w->nextSeq = to->nextSeq;
    w->freeIds = to->freeIds;
    w->idSequence = to->idSequence;

    // In, as they were when they left
    std::vector<ThingRef> back;
    for (const Structure::Entry& entry : to->things)
        if (!entry.thing->alive)
        {
            entry.thing->alive = true;
            back.push_back(entry.thing);
            if (entry.thing->kind == e::Kind::Body)
                attachBody(static_cast<BodyThing*>(entry.thing.get()));
            if (entry.thing->kind == e::Kind::Character || (entry.thing->kind == e::Kind::Body && static_cast<BodyThing*>(entry.thing.get())->owner == 0))
                w->restored.push_back(entry.thing.get());
        }
    for (const ThingRef& t : back)
        if (t->kind == e::Kind::Constraint)
        {
            attachConstraint(static_cast<ConstraintThing*>(t.get()));
            w->system.AddConstraint(static_cast<ConstraintThing*>(t.get())->joint);
        }
        else if (t->kind == e::Kind::Vehicle)
            static_cast<VehicleThing*>(t.get())->body->car = static_cast<VehicleThing*>(t.get());

    // The lists
    for (const BodyThing* b : w->bodies)
        w->empty(b->props->slot);
    for (const CharacterThing* c : w->characters)
        w->empty(c->props->slot);
    for (const VehicleThing* v : w->vehicles)
        w->emptyWheels(v);
    w->bodies.clear();
    w->breakable.clear();
    w->characters.clear();
    w->vehicles.clear();
    w->pushed.clear();
    w->moving.clear();
    w->pictures.clear();
    for (const Structure::Entry& entry : to->things)
        switch (entry.thing->kind)
        {
            case e::Kind::Body:
            {
                BodyThing* b = static_cast<BodyThing*>(entry.thing.get());
                b->tracked = b->pending = b->isPushed = false;
                w->bodies.push_back(b);
                break;
            }
            case e::Kind::Character:
            {
                CharacterThing* c = static_cast<CharacterThing*>(entry.thing.get());
                c->pending = false;
                w->characters.push_back(c);
                break;
            }
            case e::Kind::Vehicle: w->vehicles.push_back(static_cast<VehicleThing*>(entry.thing.get())); break;
            default: break;
        }

    // The settings. Constraints that collide or not count in groups: out with the old ones, in with the new
    for (const Structure::Entry& entry : to->things)
        switch (entry.thing->kind)
        {
            case e::Kind::Body:
            {
                BodyThing* b = static_cast<BodyThing*>(entry.thing.get());
                const std::shared_ptr<BodyProps> old = swapProps(b->props, entry.props);
                if (old != b->props.p || b->props->force != Vec3::sZero() || b->props->torque != Vec3::sZero()) // also: into the list of the pushed
                    applyBody(b, *old, *b->props);
                break;
            }
            case e::Kind::Constraint:
            {
                ConstraintThing* c = static_cast<ConstraintThing*>(entry.thing.get());
                if (c->props.p != entry.props)
                {
                    detachConstraint(c);
                    swapProps(c->props, entry.props);
                    attachConstraint(c);
                }
                applyConstraint(c);
                break;
            }
            default: break;
        }
    for (const Structure::Entry& entry : to->things) // after their bodies, whose shape they take
        if (entry.thing->kind == e::Kind::Character)
        {
            CharacterThing* c = static_cast<CharacterThing*>(entry.thing.get());
            const std::shared_ptr<CharacterProps> old = swapProps(c->props, entry.props);
            if (old != c->props.p)
                applyCharacter(c, old.get());
        }
    for (const Structure::Entry& entry : to->things)
        if (entry.thing->kind == e::Kind::Vehicle)
        {
            VehicleThing* v = static_cast<VehicleThing*>(entry.thing.get());
            const std::shared_ptr<VehicleProps> old = swapProps(v->props, entry.props);
            if (old != v->props.p || v->attached != v->props->car.GetPtr())
                applyVehicle(v);
        }

    // Pairs that ignore each other
    for (const std::uint64_t pair : w->ignored)
        if (to->ignored.count(pair) == 0)
            ignorePair(w, static_cast<std::uint32_t>(pair >> 32), static_cast<std::uint32_t>(pair), -1);
    for (const std::uint64_t pair : to->ignored)
        if (w->ignored.count(pair) == 0)
            ignorePair(w, static_cast<std::uint32_t>(pair >> 32), static_cast<std::uint32_t>(pair), 1);
    w->ignored = to->ignored;

    // Jolt solves constraints in the order of its list
    const Constraints list = w->system.GetConstraints();
    if (list != to->constraints)
    {
        for (auto it = list.rbegin(); it != list.rend(); ++it)
            w->system.RemoveConstraint(*it);
        for (const Ref<Constraint>& c : to->constraints)
            w->system.AddConstraint(c);
    }
    w->structure = to;
}

void forgetState(StateThing* s)
{
    if (s->of != nullptr)
    {
        std::vector<StateThing*>& all = s->of->states;
        all.erase(std::remove(all.begin(), all.end(), s), all.end());
    }
    forgetGlobal(s);
}
double addState(World* w, const std::shared_ptr<StateThing>& s)
{
    s->of = w;
    w->states.push_back(s.get());
    return addGlobal(s);
}
StateThing* stateOf(double h) { return static_cast<StateThing*>(thingOf(h, e::Kind::State)); }
} // namespace

std::shared_ptr<void> propsOf(Thing* t)
{
    std::shared_ptr<void> p;
    eachProps(t, [&](auto& shared) { p = shared.p; });
    return p;
}
std::shared_ptr<const Structure> structureOf(World* w)
{
    prepareVehicles(w);
    if (w->structure != nullptr)
        return w->structure;
    auto s = std::make_shared<Structure>();
    std::uint64_t h = hashBytes("", 0);
    const auto add = [&](std::int64_t v) { h = hashBytes(&v, 8, h); };
    add(w->maxBodies);
    for (Thing* t : thingsInOrder(w))
    {
        Structure::Entry entry;
        entry.thing = w->things[t->seq];
        entry.props = propsOf(t);
        add(t->seq);
        add(t->kind);
        switch (t->kind)
        {
            case e::Kind::Body:
            {
                const BodyThing* b = static_cast<const BodyThing*>(t);
                entry.id = b->id;
                add(b->id.GetIndexAndSequenceNumber());
                add(b->props->type);
                add(b->props->enabled);
                if (b->isSoft())
                    add(static_cast<std::int64_t>(b->soft->settings->mVertices.size()));
                break;
            }
            case e::Kind::Constraint: add(static_cast<const ConstraintThing*>(t)->type); break;
            case e::Kind::Vehicle:
                add(static_cast<const VehicleThing*>(t)->type);
                add(static_cast<std::int64_t>(static_cast<const VehicleThing*>(t)->props->wheels.size()));
                break;
            default: break;
        }
        s->things.push_back(std::move(entry));
    }
    s->freeIds = w->freeIds;
    s->idSequence = w->idSequence;
    s->nextSeq = w->nextSeq;
    s->constraints = w->system.GetConstraints();
    s->ignored = w->ignored;
    add(static_cast<std::int64_t>(s->constraints.size()));
    s->signature = h;
    w->structure = s;
    return s;
}

void destroyState(StateThing* s) { forgetState(s); }
} // namespace gmjolt

using namespace gmjolt;

double jolt_world_save(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    auto s = std::make_shared<StateThing>();
    s->structure = structureOf(w);
    s->signature = s->structure->signature;
    if (!w->states.empty())
        s->motion.data.reserve(w->states.back()->motion.data.size() + 4096);
    saveMotion(w, s->motion);
    return addState(w, s);
}
std::int32_t jolt_world_restore(double world, double state)
{
    World* w = worldOf(world);
    StateThing* s = w != nullptr ? stateOf(state) : nullptr;
    if (s == nullptr)
        return jolt_last_error_code();
    if (s->of != w)
        return fail(e::Error::InvalidArgument, "this state was made from another world");
    w->restored.clear();
    if (s->structure != nullptr)
    {
        if (w->structure != s->structure)
        {
            prepareVehicles(w);
            restoreStructure(w, s->structure);
        }
    }
    else if (structureOf(w)->signature != s->signature)
        return fail(e::Error::InvalidData, "this world has other bodies or constraints than the one these bytes came from");
    s->motion.at = 0;
    s->motion.bad = false;
    if (!restoreMotion(w, s->motion))
        return fail(e::Error::InvalidData, "this state does not fit the world");
    return succeed();
}
std::int32_t jolt_state_destroy(double state)
{
    StateThing* s = stateOf(state);
    if (s == nullptr)
        return jolt_last_error_code();
    destroyState(s);
    return succeed();
}

// --- as bytes: magic, 4 unused, signature, length, hash of the rest, the rest
static constexpr std::size_t kHeader = 32;
std::int32_t jolt_state_count_bytes(double state)
{
    const StateThing* s = stateOf(state);
    return s == nullptr ? 0 : static_cast<std::int32_t>(kHeader + s->motion.data.size());
}
std::int32_t jolt_state_write(double state, GMBuf buffer, std::int32_t offset)
{
    const StateThing* s = stateOf(state);
    if (s == nullptr)
        return 0;
    const std::vector<std::uint8_t>& d = s->motion.data;
    std::uint8_t* p = bytesAt(buffer, offset, kHeader + d.size());
    if (p == nullptr)
        return 0;
    const std::uint32_t head[2] = {kMagic, 0};
    const std::uint64_t rest[3] = {s->signature, d.size(), hashBytes(d.data(), d.size())};
    std::memcpy(p, head, 8);
    std::memcpy(p + 8, rest, 24);
    std::memcpy(p + kHeader, d.data(), d.size());
    webWritten(p, kHeader + d.size());
    return static_cast<std::int32_t>(kHeader + d.size());
}
double jolt_state_read(double world, GMBuf buffer, std::int32_t offset, std::int32_t size)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    const std::uint8_t* p = size < static_cast<std::int32_t>(kHeader) ? nullptr : bytesAt(buffer, offset, static_cast<std::uint64_t>(size));
    if (p == nullptr)
    {
        if (size < static_cast<std::int32_t>(kHeader))
            fail(e::Error::InvalidData, "these bytes are not a state");
        return 0;
    }
    webReading(p, static_cast<std::size_t>(size));
    std::uint32_t magic;
    std::uint64_t rest[3];
    std::memcpy(&magic, p, 4);
    std::memcpy(rest, p + 8, 24);
    if (magic != kMagic || rest[1] > static_cast<std::uint64_t>(size) - kHeader || hashBytes(p + kHeader, static_cast<std::size_t>(rest[1])) != rest[2])
    {
        fail(e::Error::InvalidData, "these bytes are not a state, or damaged");
        return 0;
    }
    auto s = std::make_shared<StateThing>();
    s->signature = rest[0];
    s->motion.data.assign(p + kHeader, p + kHeader + rest[1]);
    return addState(w, s);
}
