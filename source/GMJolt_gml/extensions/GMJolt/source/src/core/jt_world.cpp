// Worlds: layers, contacts and steps
#include "jt_core.h"

#include <Jolt/Physics/Collision/BroadPhase/BroadPhaseLayer.h>
#include <Jolt/Physics/Collision/CollideShape.h>
#include <Jolt/Physics/SoftBody/SoftBodyContactListener.h>
#include <Jolt/Physics/SoftBody/SoftBodyManifold.h>
#include <Jolt/Physics/SoftBody/SoftBodyMotionProperties.h>

#include <algorithm>
#include <chrono>

namespace gmjolt
{
// ---------------------------------------------------------------------------------------------------------------- layers
// A body's object layer: bits 0-29 what it is, 30-59 what it collides with, 60 set = it can move
constexpr ObjectLayer kBits = 0x3fffffff;

class WorldLayers final : public BroadPhaseLayerInterface, public ObjectVsBroadPhaseLayerFilter, public ObjectLayerPairFilter
{
public:
    uint GetNumBroadPhaseLayers() const override { return 2; }
    BroadPhaseLayer GetBroadPhaseLayer(ObjectLayer layer) const override { return BroadPhaseLayer((layer & kMovesBit) != 0 ? 1 : 0); }
    bool ShouldCollide(ObjectLayer layer, BroadPhaseLayer broad) const override { return (layer & kMovesBit) != 0 || broad == BroadPhaseLayer(1); }
    bool ShouldCollide(ObjectLayer a, ObjectLayer b) const override
    {
        return ((a | b) & kMovesBit) != 0 && ((a & kBits) & (b >> 30)) != 0 && ((b & kBits) & (a >> 30)) != 0;
    }
};

bool WorldGroups::CanCollide(const CollisionGroup& a, const CollisionGroup& b) const
{
    if (a.GetGroupID() == b.GetGroupID() && a.GetGroupID() != 0)
        return false;
    return pairs.empty() || pairs.find(pairKey(a.GetSubGroupID(), b.GetSubGroupID())) == pairs.end();
}
void ignorePair(World* w, std::uint32_t a, std::uint32_t b, int add)
{
    int& n = w->groups->pairs[pairKey(a, b)];
    n += add;
    if (n <= 0)
        w->groups->pairs.erase(pairKey(a, b));
}

// ---------------------------------------------------------------------------------------------------------------- contacts
class WorldListener final : public ContactListener, public SoftBodyContactListener
{
public:
    struct Record
    {
        std::uint64_t pair;
        PairInfo info;
    };
    std::vector<Record> records; // of this step
    World* world = nullptr;

    void OnContactAdded(const Body& a, const Body& b, const ContactManifold& m, ContactSettings& s) override { contact(a, b, m, s); }
    void OnContactPersisted(const Body& a, const Body& b, const ContactManifold& m, ContactSettings& s) override { contact(a, b, m, s); }
    void OnSoftBodyContactAdded(const Body& soft, const SoftBodyManifold& m) override
    {
        const BodyThing* t = thingOfBody(soft);
        for (const SoftBodyVertex& v : m.GetVertices())
            if (m.HasContact(v))
                softContact(t, m.GetContactBodyID(v), soft.GetCenterOfMassTransform() * m.GetLocalContactPoint(v), m.GetContactNormal(v), v.mVelocity);
        for (uint i = 0; i < m.GetNumSensorContacts(); i++)
            softContact(t, m.GetSensorContactBodyID(i), soft.GetCenterOfMassPosition(), Vec3::sAxisZ(), Vec3::sZero());
    }

private:
    std::mutex mMutex;

    void softContact(const BodyThing* t, BodyID otherId, Vec3Arg point, Vec3Arg normal, Vec3Arg velocity)
    {
        const Body* other = world->system.GetBodyLockInterfaceNoLock().TryGetBody(otherId);
        if (other == nullptr)
            return;
        const BodyThing* o = thingOfBody(*other);
        if ((t->props->events | o->props->events) != 0)
            add(t, o, point, normal, velocity.Dot(normal), std::uint64_t(otherId.GetIndexAndSequenceNumber()));
    }
    void add(const BodyThing* a, const BodyThing* b, Vec3Arg point, Vec3Arg normal, float speed, std::uint64_t key)
    {
        Record r;
        r.pair = pairKey(a->seq, b->seq);
        r.info.point = point;
        r.info.normal = a->seq < b->seq ? normal : -normal;
        r.info.speed = speed;
        r.info.key = key;
        std::lock_guard<std::mutex> lock(mMutex);
        records.push_back(r);
    }
    void contact(const Body& a, const Body& b, const ContactManifold& m, ContactSettings& s)
    {
        const BodyThing *ta = thingOfBody(a), *tb = thingOfBody(b);
        const BodyProps &pa = *ta->props, &pb = *tb->props;
        // Conveyor belts and turntables
        const bool belt = pa.surface != Vec3::sZero() || pb.surface != Vec3::sZero(), table = pa.surfaceTurn != 0 || pb.surfaceTurn != 0;
        if (belt || table)
        {
            Vec3 linear = b.GetRotation() * pb.surface - a.GetRotation() * pa.surface;
            if (table)
            {
                const Vec3 turnA = a.GetRotation() * Vec3(0, 0, pa.surfaceTurn), turnB = b.GetRotation() * Vec3(0, 0, pb.surfaceTurn);
                linear += turnB.Cross(Vec3(a.GetCenterOfMassPosition() - b.GetCenterOfMassPosition()));
                s.mRelativeAngularSurfaceVelocity = turnB - turnA;
            }
            s.mRelativeLinearSurfaceVelocity = linear;
        }
        if ((pa.events | pb.events) == 0)
            return;
        Vec3 middle = Vec3::sZero();
        for (uint i = 0; i < m.mRelativeContactPointsOn1.size(); i++)
            middle += m.mRelativeContactPointsOn1[i];
        const Vec3 point = Vec3(m.mBaseOffset) + middle / static_cast<float>(std::max<uint>(1, static_cast<uint>(m.mRelativeContactPointsOn1.size())));
        const float speed = (a.GetPointVelocity(point) - b.GetPointVelocity(point)).Dot(m.mWorldSpaceNormal);
        const std::uint64_t key = std::uint64_t(m.mSubShapeID1.GetValue()) << 32 | m.mSubShapeID2.GetValue();
        add(ta, tb, point, m.mWorldSpaceNormal, speed, key);
    }
};

// ---------------------------------------------------------------------------------------------------------------- the world
World::World() : Thing(e::Kind::World), layers(std::make_unique<WorldLayers>()), listener(std::make_unique<WorldListener>()), groups(new WorldGroups()) { listener->world = this; }

void setUpWorld(World* w, Vec3Arg gravity, int maxBodies, std::uint32_t maxContacts)
{
    w->maxBodies = maxBodies;
    const uint pairs = static_cast<uint>(std::min<std::uint64_t>(std::max<std::uint64_t>(2ull * maxContacts, 1024), PhysicsSystem::cMaxBodyPairsLimit));
    w->system.Init(static_cast<uint>(maxBodies), 0, pairs, std::min<uint>(maxContacts, PhysicsSystem::cMaxContactConstraintsLimit), *w->layers, *w->layers, *w->layers);
    w->system.SetGravity(gravity);
    w->system.SetContactListener(w->listener.get());
    w->system.SetSoftBodyContactListener(w->listener.get());
}

World::~World()
{
    callback.reset();
    const std::vector<StateThing*> mine = states;
    for (StateThing* s : mine)
        destroyState(s);
    structure = nullptr;
    for (VehicleThing* v : vehicles)
        detachVehicle(v);
    const Constraints left = system.GetConstraints();
    for (const Ref<Constraint>& c : left)
        system.RemoveConstraint(c);
    vehicles.clear();
    characters.clear();
    breakable.clear();
    bodies.clear();
    moving.clear();
    restored.clear();
    pictures.clear();
    pushed.clear();
    things.clear(); // bodies leave the system here
}

Vec3 World::up() const
{
    if (pod.up != Vec3::sZero())
        return pod.up.Normalized();
    const Vec3 g = system.GetGravity();
    return g.IsNearZero(1e-12f) ? Vec3::sAxisZ() : -g.Normalized();
}

BodyID World::takeId()
{
    if (!freeIds.empty())
    {
        const std::uint32_t index = freeIds.back();
        freeIds.pop_back();
        return BodyID(index, ++idSequence[index]);
    }
    if (static_cast<int>(idSequence.size()) >= maxBodies)
    {
        fail(e::Error::LimitReached, "this world has room for %d bodies (JoltWorldDef.max_bodies)", maxBodies);
        return BodyID();
    }
    idSequence.push_back(1);
    return BodyID(static_cast<uint32>(idSequence.size() - 1), 1);
}

template <class T> static void insertBySeq(std::vector<T*>& list, T* t)
{
    auto at = list.end();
    while (at != list.begin() && (*(at - 1))->seq > t->seq)
        --at;
    list.insert(at, t);
}
template <class T> static void eraseBySeq(std::vector<T*>& list, T* t)
{
    const auto it = std::lower_bound(list.begin(), list.end(), t->seq, [](const T* x, std::uint32_t seq) { return x->seq < seq; });
    if (it != list.end() && *it == t)
        list.erase(it);
}

void World::add(const ThingRef& t, std::uint32_t number)
{
    t->world = this;
    t->seq = number != 0 ? number : nextSeq++;
    t->handle = handle + t->seq;
    t->alive = true;
    things[t->seq] = t;
    switch (t->kind)
    {
        case e::Kind::Body: insertBySeq(bodies, static_cast<BodyThing*>(t.get())); break;
        case e::Kind::Character: insertBySeq(characters, static_cast<CharacterThing*>(t.get())); break;
        case e::Kind::Vehicle: insertBySeq(vehicles, static_cast<VehicleThing*>(t.get())); break;
        default: break;
    }
    changed();
}
void World::emptyWheels(const VehicleThing* v)
{
    for (const auto& wheel : v->props->wheels)
        empty(static_cast<int>(wheel.p[e::WheelParam::Slot]));
}
void World::forget(Thing* t)
{
    t->alive = false;
    changed();
    const auto drop = [t](auto& list) { list.erase(std::remove(list.begin(), list.end(), t), list.end()); };
    switch (t->kind)
    {
        case e::Kind::Body:
        {
            BodyThing* b = static_cast<BodyThing*>(t);
            eraseBySeq(bodies, b);
            if (b->tracked) drop(moving);
            if (b->pending) drop(pictures);
            if (b->isPushed) drop(pushed);
            if (!restored.empty()) drop(restored);
            b->tracked = b->pending = b->isPushed = false;
            empty(b->props->slot);
            break;
        }
        case e::Kind::Character:
        {
            CharacterThing* c = static_cast<CharacterThing*>(t);
            eraseBySeq(characters, c);
            if (c->pending) drop(pictures);
            c->pending = c->tracked = false;
            if (!restored.empty()) drop(restored);
            empty(c->props->slot);
            break;
        }
        case e::Kind::Vehicle:
            emptyWheels(static_cast<VehicleThing*>(t));
            eraseBySeq(vehicles, static_cast<VehicleThing*>(t));
            break;
        case e::Kind::Constraint: drop(breakable); break;
        default: break;
    }
    things.erase(t->seq); // may delete it
}

// ---------------------------------------------------------------------------------------------------------------- what moved
// A body that is not tracked has not moved: its prevPos and prevRot are where it is
void shownAt(const BodyThing* b, Vec3& pos, Quat& rot)
{
    pos = Vec3(b->body->GetPosition());
    rot = b->body->GetRotation();
    const float alpha = b->world->pod.alpha;
    if (!b->tracked || alpha >= 1)
        return;
    pos = b->prevPos + (pos - b->prevPos) * alpha;
    rot = (b->prevRot * (1 - alpha) + (b->prevRot.Dot(rot) < 0 ? -rot : rot) * alpha).Normalized();
}
void touchPicture(Thing* t)
{
    bool& pending = t->kind == e::Kind::Body ? static_cast<BodyThing*>(t)->pending : static_cast<CharacterThing*>(t)->pending;
    if (!pending)
    {
        pending = true;
        t->world->pictures.push_back(t);
    }
}
static void track(World* w, BodyThing* b)
{
    b->idle = 0;
    if (!b->tracked)
    {
        b->tracked = true;
        w->moving.push_back(b);
    }
    touchPicture(b);
}
void touchBody(BodyThing* b)
{
    b->prevPos = Vec3(b->body->GetPosition());
    b->prevRot = b->body->GetRotation();
    track(b->world, b);
}
static void trackBodies(World* w) // after a step
{
    for (const EBodyType type : {EBodyType::RigidBody, EBodyType::SoftBody})
    {
        const uint32 n = w->system.GetNumActiveBodies(type);
        const BodyID* ids = w->system.GetActiveBodiesUnsafe(type);
        for (uint32 i = 0; i < n; i++)
            if (const Body* body = w->system.GetBodyLockInterfaceNoLock().TryGetBody(ids[i]))
                track(w, thingOfBody(*body));
    }
    // What fell asleep is told once more, when the picture has arrived at the last place
    std::size_t keep = 0;
    for (BodyThing* b : w->moving)
    {
        if (!b->body->IsActive() && ++b->idle > 2)
        {
            b->tracked = false;
            b->prevPos = Vec3(b->body->GetPosition());
            b->prevRot = b->body->GetRotation();
        }
        else
            w->moving[keep++] = b;
    }
    w->moving.resize(keep);
}

// ---------------------------------------------------------------------------------------------------------------- events
void sendEvent(World* w, const Event& ev)
{
    w->events.push_back(ev);
    if (w->callback)
        w->callback->call(static_cast<double>(ev.event), ev.a, ev.b, ev.userA, ev.userB, units(ev.point.GetX()), units(ev.point.GetY()), units(ev.point.GetZ()),
                          static_cast<double>(ev.normal.GetX()), static_cast<double>(ev.normal.GetY()), static_cast<double>(ev.normal.GetZ()), units(ev.speed));
}
static BodyThing* bodyBySeq(World* w, std::uint32_t seq)
{
    const auto it = w->things.find(seq);
    return it != w->things.end() && it->second->kind == e::Kind::Body ? static_cast<BodyThing*>(it->second.get()) : nullptr;
}
static std::uint32_t high(std::uint64_t pair) { return static_cast<std::uint32_t>(pair >> 32); }
static std::uint32_t low(std::uint64_t pair) { return static_cast<std::uint32_t>(pair & 0xffffffffu); }
static Event pairEvent(World* w, int kind, std::uint64_t pair, const PairInfo* info)
{
    Event ev = {};
    ev.event = kind;
    ev.step = w->eventStep;
    const BodyThing *a = bodyBySeq(w, high(pair)), *b = bodyBySeq(w, low(pair));
    ev.a = w->handle + high(pair);
    ev.b = w->handle + low(pair);
    ev.userA = a != nullptr ? a->props->user : 0;
    ev.userB = b != nullptr ? b->props->user : 0;
    ev.point = info != nullptr ? info->point : Vec3::sZero();
    ev.normal = info != nullptr ? info->normal : Vec3::sZero();
    ev.speed = info != nullptr ? info->speed : 0;
    return ev;
}

void endTouching(BodyThing* b) // it leaves the world: End for all that touched it, with the events of the next step
{
    World* w = b->world;
    std::vector<std::uint64_t> gone;
    for (const auto& it : w->touching)
        if (high(it.first) == b->seq || low(it.first) == b->seq)
            gone.push_back(it.first);
    std::sort(gone.begin(), gone.end());
    for (const std::uint64_t pair : gone)
    {
        w->late.push_back(pairEvent(w, e::Event::End, pair, nullptr));
        w->touching.erase(pair);
    }
}

static void collectEvents(World* w)
{
    std::vector<WorldListener::Record>& all = w->listener->records;
    if (all.empty() && w->touching.empty())
        return;
    // The jobs wrote in any order: sort, so that the events are the same on every machine
    std::sort(all.begin(), all.end(), [](const WorldListener::Record& a, const WorldListener::Record& b) {
        return a.pair != b.pair ? a.pair < b.pair : a.info.key != b.info.key ? a.info.key < b.info.key : a.info.speed > b.info.speed;
    });
    const int stamp = static_cast<int>(std::fmod(w->pod.steps, 1e9)) + 1;
    for (std::size_t i = 0; i < all.size();)
    {
        const std::uint64_t pair = all[i].pair;
        PairInfo info = all[i].info;
        for (i++; i < all.size() && all[i].pair == pair; i++)
            info.speed = std::max(info.speed, all[i].info.speed);
        info.speed = std::max(info.speed, 0.0f);
        const auto put = w->touching.emplace(pair, stamp);
        if (put.second)
            sendEvent(w, pairEvent(w, e::Event::Begin, pair, &info));
        else
        {
            put.first->second = stamp;
            const BodyThing *a = bodyBySeq(w, high(pair)), *b = bodyBySeq(w, low(pair));
            if (a != nullptr && b != nullptr && ((a->props->events | b->props->events) & e::Events::Stay) != 0)
                sendEvent(w, pairEvent(w, e::Event::Stay, pair, &info));
        }
    }
    all.clear();
    std::vector<std::uint64_t> gone;
    for (auto it = w->touching.begin(); it != w->touching.end();)
    {
        bool still = it->second == stamp;
        if (!still)
        {
            // Nobody looks at two bodies at rest: they still touch
            const BodyThing *a = bodyBySeq(w, high(it->first)), *b = bodyBySeq(w, low(it->first));
            still = a != nullptr && b != nullptr && !a->body->IsActive() && !b->body->IsActive() && a->body->IsInBroadPhase() && b->body->IsInBroadPhase();
        }
        if (still)
            ++it;
        else
        {
            gone.push_back(it->first);
            it = w->touching.erase(it);
        }
    }
    std::sort(gone.begin(), gone.end());
    for (const std::uint64_t pair : gone)
        sendEvent(w, pairEvent(w, e::Event::End, pair, nullptr));
}

static void newEvents(World* w) // the events of the last update are over
{
    w->events.clear();
    w->eventStep = 0;
    for (const Event& ev : w->late)
        sendEvent(w, ev);
    w->late.clear();
}

// ---------------------------------------------------------------------------------------------------------------- steps
bool World::step(float seconds)
{
    const auto begin = std::chrono::steady_clock::now();
    restored.clear();
    prepareVehicles(this);
    for (BodyThing* b : moving)
    {
        b->prevPos = Vec3(b->body->GetPosition());
        b->prevRot = b->body->GetRotation();
    }
    for (VehicleThing* v : vehicles)
        wheelsMoved(v);
    applyPushes(this);
    stepCharacters(this, seconds);
    const int work = static_cast<int>(system.GetNumActiveBodies(EBodyType::RigidBody)) + 8 * static_cast<int>(system.GetNumActiveBodies(EBodyType::SoftBody));
    const EPhysicsUpdateError error = system.Update(seconds, pod.subSteps, scratch(), jobsFor(this, work));
    trackBodies(this);
    collectEvents(this);
    checkBreaks(this, seconds);
    pod.steps++;
    pod.time += static_cast<double>(seconds);
    eventStep++;
    stepMs = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begin).count();
    if (error != EPhysicsUpdateError::None)
    {
        fail(e::Error::LimitReached, "too many contacts in one step: some things fell through others. Raise JoltWorldDef.max_contacts");
        return false;
    }
    return true;
}

static int beginUpdate(World* w, double seconds)
{
    newEvents(w);
    WorldPod& p = w->pod;
    p.accumulator += std::max(0.0, seconds);
    const double length = 1.0 / static_cast<double>(p.rate);
    int n = static_cast<int>(std::min(p.accumulator / length + 1e-6, 1e6));
    if (n > p.maxSteps)
    {
        n = p.maxSteps;
        p.accumulator = n * length; // time beyond that is dropped
    }
    p.accumulator = std::max(0.0, p.accumulator - n * length);
    p.pendingSteps = n;
    // Game logic inside the steps sees where things really are
    p.alpha = n > 0 || p.interpolate == 0 ? 1 : static_cast<float>(std::min(1.0, p.accumulator / length));
    return n;
}
static bool updateStep(World* w)
{
    const bool good = w->step(1.0f / w->pod.rate);
    if (--w->pod.pendingSteps <= 0)
    {
        w->pod.pendingSteps = 0;
        if (w->pod.interpolate != 0)
            w->pod.alpha = static_cast<float>(std::min(1.0, w->pod.accumulator * static_cast<double>(w->pod.rate)));
    }
    return good;
}
static void wakeAll(World* w)
{
    for (BodyThing* b : w->bodies)
        if (b->props->type != e::Body::Static && b->body->IsInBroadPhase())
            w->bi().ActivateBody(b->id);
}
} // namespace gmjolt

using namespace gmjolt;

std::int32_t jolt_world_update(double world, double seconds)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    JT_NUMBERS(0, seconds);
    const int n = beginUpdate(w, seconds);
    for (int i = 0; i < n; i++)
        updateStep(w);
    jobsDone();
    return n;
}
std::int32_t jolt_world_update_begin(double world, double seconds)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    JT_NUMBERS(0, seconds);
    return beginUpdate(w, seconds);
}
std::int32_t jolt_world_update_step(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    if (w->pod.pendingSteps <= 0)
        return fail(e::Error::Busy, "call jolt_world_update_step only as often as jolt_world_update_begin said");
    updateStep(w);
    jobsDone();
    return jolt_last_error_code();
}
std::int32_t jolt_world_step(double world, double seconds)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    if (!(seconds > 0 && seconds <= 1))
        return fail(e::Error::InvalidArgument, "the length of a step must be more than 0 and at most 1 second");
    newEvents(w);
    w->pod.alpha = 1;
    w->step(static_cast<float>(seconds));
    jobsDone();
    return jolt_last_error_code();
}
std::int32_t jolt_world_optimize(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    w->system.OptimizeBroadPhase();
    return succeed();
}

double jolt_world_get(double world, std::int32_t param)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    const PhysicsSettings& s = w->system.GetPhysicsSettings();
    const Vec3 g = w->system.GetGravity(), up = w->up();
    switch (param)
    {
        case e::WorldParam::GravityX: return units(g.GetX());
        case e::WorldParam::GravityY: return units(g.GetY());
        case e::WorldParam::GravityZ: return units(g.GetZ());
        case e::WorldParam::StepRate: return static_cast<double>(w->pod.rate);
        case e::WorldParam::MaxSteps: return w->pod.maxSteps;
        case e::WorldParam::SubSteps: return w->pod.subSteps;
        case e::WorldParam::Alpha: return static_cast<double>(w->pod.alpha);
        case e::WorldParam::Steps: return w->pod.steps;
        case e::WorldParam::Time: return w->pod.time;
        case e::WorldParam::VelocityIterations: return s.mNumVelocitySteps;
        case e::WorldParam::PositionIterations: return s.mNumPositionSteps;
        case e::WorldParam::Sleeping: return s.mAllowSleeping ? 1 : 0;
        case e::WorldParam::SleepTime: return static_cast<double>(s.mTimeBeforeSleep);
        case e::WorldParam::SleepSpeed: return units(s.mPointVelocitySleepThreshold);
        case e::WorldParam::BounceSpeed: return units(s.mMinVelocityForRestitution);
        case e::WorldParam::Slop: return units(s.mPenetrationSlop);
        case e::WorldParam::UpX: return static_cast<double>(up.GetX());
        case e::WorldParam::UpY: return static_cast<double>(up.GetY());
        case e::WorldParam::UpZ: return static_cast<double>(up.GetZ());
        case e::WorldParam::RightHanded: return w->pod.rightHanded;
        case e::WorldParam::Interpolate: return w->pod.interpolate;
        case e::WorldParam::Bodies: return static_cast<double>(w->bodies.size());
        case e::WorldParam::MovingBodies: return w->system.GetNumActiveBodies(EBodyType::RigidBody) + w->system.GetNumActiveBodies(EBodyType::SoftBody);
        case e::WorldParam::MaxBodies: return w->maxBodies;
        case e::WorldParam::Constraints:
        {
            int n = 0;
            for (const auto& t : w->things)
                n += t.second->kind == e::Kind::Constraint;
            return n;
        }
        case e::WorldParam::StepMs: return w->stepMs;
        case e::WorldParam::Threads: return w->stepThreads;
        default: fail(e::Error::InvalidArgument, "%d is not a JoltWorldParam", param); return 0;
    }
}
std::int32_t jolt_world_set(double world, std::int32_t param, double value)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, value);
    PhysicsSettings s = w->system.GetPhysicsSettings();
    const float v = static_cast<float>(value);
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltWorldParam"); };
    constexpr int bad = e::Error::InvalidArgument;
    switch (param)
    {
        case e::WorldParam::GravityX:
        case e::WorldParam::GravityY:
        case e::WorldParam::GravityZ:
        {
            Vec3 g = w->system.GetGravity();
            g.SetComponent(static_cast<uint32>(param - e::WorldParam::GravityX), metres(value));
            w->system.SetGravity(g);
            wakeAll(w);
            break;
        }
        case e::WorldParam::StepRate: if (!range(1, 1000)) return bad; w->pod.rate = v; break;
        case e::WorldParam::MaxSteps: if (!range(1, 1000)) return bad; w->pod.maxSteps = static_cast<int>(value); break;
        case e::WorldParam::SubSteps: if (!range(1, 16)) return bad; w->pod.subSteps = static_cast<int>(value); break;
        case e::WorldParam::VelocityIterations: if (!range(2, 255)) return bad; s.mNumVelocitySteps = static_cast<uint>(value); break;
        case e::WorldParam::PositionIterations: if (!range(1, 255)) return bad; s.mNumPositionSteps = static_cast<uint>(value); break;
        case e::WorldParam::Sleeping: s.mAllowSleeping = value != 0; if (value == 0) wakeAll(w); break;
        case e::WorldParam::SleepTime: if (!range(0, 1e6)) return bad; s.mTimeBeforeSleep = v; break;
        case e::WorldParam::SleepSpeed: if (!range(0, 1e9)) return bad; s.mPointVelocitySleepThreshold = metres(value); break;
        case e::WorldParam::BounceSpeed: if (!range(0, 1e9)) return bad; s.mMinVelocityForRestitution = metres(value); break;
        case e::WorldParam::Slop: if (!range(0, 1e9)) return bad; s.mPenetrationSlop = metres(value); break;
        case e::WorldParam::UpX:
        case e::WorldParam::UpY:
        case e::WorldParam::UpZ: w->pod.up.SetComponent(static_cast<uint32>(param - e::WorldParam::UpX), v); break;
        case e::WorldParam::RightHanded: w->pod.rightHanded = value != 0; break;
        case e::WorldParam::Interpolate: w->pod.interpolate = value != 0; if (value == 0) w->pod.alpha = 1; break;
        default:
            if (param < 0 || param > e::WorldParam::Threads)
                return fail(bad, "%d is not a JoltWorldParam", param);
            return fail(e::Error::NotSupported, "this JoltWorldParam can only be read");
    }
    w->system.SetPhysicsSettings(s);
    return succeed();
}

std::int32_t jolt_world_on_contact(double world, const std::optional<gm::wire::GMFunction>& callback)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    w->callback = callback;
    return succeed();
}
std::int32_t jolt_world_count_events(double world)
{
    World* w = worldOf(world);
    return w == nullptr ? 0 : static_cast<int>(w->events.size());
}
std::int32_t jolt_world_read_events(double world, GMBuf buffer, std::int32_t offset)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    const std::size_t bytes = w->events.size() * 72;
    std::uint8_t* p = bytesAt(buffer, offset, bytes);
    if (p == nullptr || bytes == 0)
        return 0;
    Writer out{p};
    for (const Event& ev : w->events)
    {
        out.s32(ev.event);
        out.s32(ev.step);
        out.f64(ev.a);
        out.f64(ev.b);
        out.f64(ev.userA);
        out.f64(ev.userB);
        out.vec(ev.point * gUnits);
        out.vec(ev.normal);
        out.f32(ev.speed * gUnits);
        out.s32(0);
    }
    webWritten(p, bytes);
    return static_cast<int>(w->events.size());
}
