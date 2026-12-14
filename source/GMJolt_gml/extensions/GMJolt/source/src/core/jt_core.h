// GMJolt: what the files of src/core share. Everything runs on the game's thread; Jolt calls the listeners from its jobs.
#pragma once

#include <Jolt/Jolt.h>

#include <Jolt/Physics/Body/BodyCreationSettings.h>
#include <Jolt/Physics/Body/BodyInterface.h>
#include <Jolt/Physics/Body/BodyFilter.h>
#include <Jolt/Physics/Character/CharacterVirtual.h>
#include <Jolt/Physics/Collision/ContactListener.h>
#include <Jolt/Physics/Collision/GroupFilter.h>
#include <Jolt/Physics/Collision/Shape/Shape.h>
#include <Jolt/Physics/Constraints/SwingTwistConstraint.h>
#include <Jolt/Physics/Constraints/TwoBodyConstraint.h>
#include <Jolt/Physics/Constraints/MotorSettings.h>
#include <Jolt/Physics/PhysicsSystem.h>
#include <Jolt/Physics/SoftBody/SoftBodySharedSettings.h>
#include <Jolt/Physics/StateRecorder.h>
#include <Jolt/Physics/Vehicle/VehicleConstraint.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "jt_params.h"
#include "native/GMJolt_native.h"
#include "native/web.h"

namespace gmjolt
{
using namespace JPH;

// ---------------------------------------------------------------------------------------------------------------- results
int fail(int code, const char* format, ...); // remembers why; returns code
int succeed();                               // forgets the last error; returns Ok
bool start();                                // Jolt is ready (once); false + fail when this computer can't run it

bool inRange(double v, double lo, double hi, const char* what); // false + fail

inline bool isNumber(double v) { return v > -1e12 && v < 1e12; }
template <class... T> bool isNumber(double v, T... more) { return isNumber(v) && isNumber(more...); }
// All numbers of a call must be numbers: one NaN would spread through the whole world
#define JT_NUMBERS(bad, ...) \
    if (!isNumber(__VA_ARGS__)) \
    { \
        fail(e::Error::InvalidArgument, "a coordinate is not a number, or larger than 1e12"); \
        return bad; \
    }

// ---------------------------------------------------------------------------------------------------------------- units
extern float gUnits;  // units of the game per metre
extern float gMetres; // metres per unit
constexpr ObjectLayer kMovesBit = ObjectLayer(1) << 60; // of an object layer: not static

inline float metres(double v) { return static_cast<float>(v) * gMetres; }
inline Vec3 metres(double x, double y, double z) { return Vec3(static_cast<float>(x), static_cast<float>(y), static_cast<float>(z)) * gMetres; }
inline double units(float v) { return static_cast<double>(v * gUnits); }
inline float radians(double v) { return static_cast<float>(v) * (JPH_PI / 180.0f); }
inline float degrees(float v) { return v * (180.0f / JPH_PI); }
// Turning: the angles of matrix_build (and image_angle) grow the other way round than Jolt's. Vectors that turn (speeds, torques) change their sign here
inline Vec3 turnIn(double x, double y, double z) { return -Vec3(radians(x), radians(y), radians(z)); } // degrees per second -> Jolt
inline Vec3 turnOut(Vec3Arg v) { return v * (-180.0f / JPH_PI); }

inline gm_structs::JoltBounds boundsOut(const AABox& b) { return {units(b.mMin.GetX()), units(b.mMin.GetY()), units(b.mMin.GetZ()), units(b.mMax.GetX()), units(b.mMax.GetY()), units(b.mMax.GetZ())}; }
inline gm_structs::JoltVec3 vecOut(Vec3Arg v) { return {static_cast<double>(v.GetX()), static_cast<double>(v.GetY()), static_cast<double>(v.GetZ())}; }

Quat fromAngles(double rx, double ry, double rz); // the rotation of matrix_build(0, 0, 0, rx, ry, rz, 1, 1, 1)
Vec3 toAngles(QuatArg q);                         // degrees
void writeMatrix(float* out, Vec3Arg pos, QuatArg rot, Vec3Arg scale); // 16 floats for matrix_set; pos in metres
Quat turnFromTo(Vec3Arg from, Vec3Arg to);        // the shortest rotation; both normalized

// ---------------------------------------------------------------------------------------------------------------- buffers
using GMBuf = gm::wire::GMBuffer;
std::uint8_t* bytesAt(GMBuf& buffer, int offset, std::uint64_t need); // nullptr + fail(BufferTooSmall) when they are not there
std::size_t roomAt(GMBuf& buffer, int offset);                        // bytes from offset to the end

struct Writer // little-endian records into a game buffer
{
    std::uint8_t* p;
    void f64(double v) { std::memcpy(p, &v, 8); p += 8; }
    void f32(float v) { std::memcpy(p, &v, 4); p += 4; }
    void s32(std::int32_t v) { std::memcpy(p, &v, 4); p += 4; }
    void u32(std::uint32_t v) { std::memcpy(p, &v, 4); p += 4; }
    void vec(Vec3Arg v) { f32(v.GetX()); f32(v.GetY()); f32(v.GetZ()); }
};
inline float readF32(const std::uint8_t* p) { float v; std::memcpy(&v, p, 4); return v; }
inline Vec3 readVec(const std::uint8_t* p) { const float x = readF32(p), y = readF32(p + 4), z = readF32(p + 8); return Vec3(x, y, z); }
inline bool finiteVec(Vec3Arg v) { return isNumber(v.GetX(), v.GetY(), v.GetZ()); }

// A growing block of bytes as Jolt's state recorder
class Bytes final : public StateRecorder
{
public:
    std::vector<std::uint8_t> data;
    std::size_t at = 0;
    bool bad = false;
    void WriteBytes(const void* in, size_t n) override
    {
        const std::size_t old = data.size();
        data.resize(old + n);
        if (n) std::memcpy(data.data() + old, in, n);
    }
    void ReadBytes(void* out, size_t n) override
    {
        if (at + n > data.size()) { bad = true; std::memset(out, 0, n); return; }
        if (n) std::memcpy(out, data.data() + at, n);
        at += n;
    }
    bool IsEOF() const override { return bad; } // Jolt asks after it has read
    bool IsFailed() const override { return bad; }
};

std::uint64_t hashBytes(const void* data, std::size_t n, std::uint64_t seed = 0xcbf29ce484222325ull);

// ---------------------------------------------------------------------------------------------------------------- things
struct World;

struct Thing
{
    explicit Thing(int k) : kind(k) {}
    virtual ~Thing() = default;
    Thing(const Thing&) = delete;
    Thing& operator=(const Thing&) = delete;
    const int kind;
    double handle = 0;
    std::uint32_t seq = 0;   // the number inside its world
    World* world = nullptr;  // nullptr: shapes, descriptions
    bool alive = false;      // in the world now (else only a state keeps it)
};
using ThingRef = std::shared_ptr<Thing>;

// Settings of a thing. States share them: the first change after a state was saved makes a copy
template <class P> class Shared
{
public:
    Shared() : p(std::make_shared<P>()) {}
    const P* operator->() const { return p.get(); }
    const P& operator*() const { return *p; }
    P& edit()
    {
        if (p.use_count() > 1) p = std::make_shared<P>(*p);
        return *p;
    }
    std::shared_ptr<P> p;
};

// --- shapes
struct ShapeThing final : Thing
{
    ShapeThing() : Thing(e::Kind::Shape) {}
    Ref<Shape> shape;        // nullptr: a compound without parts, or one that is not built yet
    int type = 0;            // e::Shape
    bool used = false;       // a body or another shape has it: no more changes
    struct Part { RefConst<Shape> shape; Vec3 pos; Quat rot; std::uint32_t user; };
    std::vector<Part> parts; // of a compound
};
ShapeThing* shapeOf(double handle);               // ready to use (builds compounds), or nullptr + fail
double addShape(Ref<Shape> shape, int type);      // the handle
double addShape(const ShapeSettings::ShapeResult& result, int type, const char* what);
int partOf(const Shape* shape, const SubShapeID& id);     // user number of the part of a compound, else 0
int triangleOf(const Shape* shape, const SubShapeID& id); // number of the triangle of a mesh, else -1
bool readPoints(GMBuf& buffer, int offset, int stride, int count, int least, Array<Vec3>& out); // f32 x, y, z; in metres. false + fail
bool readIndices(GMBuf& buffer, int offset, int count, int type, int vertices, std::vector<std::uint32_t>& out);
int writeVertices(const std::vector<Float3>& corners, std::uint8_t* out); // three per triangle, 36 bytes each
inline AABox everywhere() { return AABox(Vec3::sReplicate(-1e15f), Vec3::sReplicate(1e15f)); } // unlike AABox::sBiggest this one can be turned
void collectTriangles(const Shape* shape, const AABox& box, std::vector<Float3>& out, std::size_t most); // corners, from the origin of the shape. box: only what is near it, where that can be told
int writeTriangles(const Shape* shape, std::uint8_t* out); // 36 bytes per vertex; out nullptr: only counts. Returns the vertices
MassProperties massOf(const Shape* shape);                 // of one that has none: a ball of 1 kg
bool onlyStatic(const Shape* shape);                       // meshes, height fields, planes

// --- bodies
struct BodyProps
{
    RefConst<Shape> shape;
    double shapeHandle = 0;
    double user = 0;
    int type = e::Body::Dynamic;
    int slot = -1;
    std::uint32_t layer = 1, mask = 0x3fffffff, group = 0;
    int events = 0;
    bool sensor = false, allowSleep = true, enabled = true, bullet = false, internalEdges = false, gyroscopic = false;
    std::uint8_t locks = 0; // bits: move x y z, turn x y z
    float friction = 0.5f, bounce = 0, mass = 0 /* 0: from the shape */, inertiaScale = 1, gravityScale = 1, linearDamping = 0.05f, angularDamping = 0.05f;
    float maxSpeed = 500, maxTurn = 0.25f * JPH_PI * 60.0f;
    Vec3 force = Vec3::sZero(), torque = Vec3::sZero(), surface = Vec3::sZero();
    float surfaceTurn = 0;
    Vec3 scale = Vec3::sReplicate(1);
    float pressure = 0, vertexRadius = 0; // soft
    int iterations = 5;
};
struct SoftDefThing;
struct BodyThing final : Thing
{
    BodyThing() : Thing(e::Kind::Body) {}
    ~BodyThing() override;
    Shared<BodyProps> props;
    Body* body = nullptr; // ours: also while it is not in the world
    BodyID id;            // its number in Jolt; kept when it leaves the world
    // Pictures between two steps
    Vec3 prevPos = Vec3::sZero();
    Quat prevRot = Quat::sIdentity();
    int idle = 0;         // steps since it moved
    bool tracked = false; // in World::moving
    bool pending = false; // in World::pictures
    int links = 0;        // constraints that hold it
    bool isPushed = false; // in World::pushed
    double owner = 0;     // the character whose body this is
    struct VehicleThing* car = nullptr; // the vehicle it is the body of
    std::shared_ptr<SoftDefThing> soft; // the description of a soft body
    bool isSoft() const { return soft != nullptr; }
};

// --- constraints
struct AxisProps
{
    float lo = 0, hi = 0, frequency = 0, damping = 1, friction = 0, motorFrequency = 2, motorDamping = 1, motorForce = 0;
};
struct ConstraintProps
{
    double user = 0;
    bool collide = false, enabled = true;
    float breakForce = 0, breakTorque = 0;
    int priority = 0, velocityIterations = 0, positionIterations = 0;
    AxisProps axis[6];
};
struct ConstraintThing final : Thing
{
    ConstraintThing() : Thing(e::Kind::Constraint) {}
    Shared<ConstraintProps> props;
    int type = 0;
    Ref<TwoBodyConstraint> joint;
    std::shared_ptr<BodyThing> a, b;              // nullptr: the world
    std::shared_ptr<ConstraintThing> first, second; // what a gear or a rack couples
    float ratio = 1;
    Vec3 fixed[2] = {Vec3::sZero(), Vec3::sZero()}; // of a pulley
    Quat start = Quat::sIdentity();                 // Jolt's second body seen from the first when it was made
    int coupled = 0;                                // gears and racks that need it
};

// --- characters
struct CharacterProps
{
    double user = 0;
    int slot = -1;
    float height = 1.8f, radius = 0.3f, maxSlope = 50, stepHeight = 0.4f, stick = 0.5f, mass = 70, strength = 100, gravityScale = 1;
    float acceleration = 60, airAcceleration = 15, jumpSpeed = 5, coyote = 0.1f, jumpBuffer = 0.1f, maxFall = 50;
    int jumps = 0;
    bool enabled = true, pushable = true, fly = false;
};
struct CharacterRun // what changes while it runs: part of every state. Only floats, ints and Vec3
{
    Vec3 want = Vec3::sZero(), base = Vec3::sZero() /* speed of the ground it stood on last */, prevPos = Vec3::sZero();
    float angle = 0, prevAngle = 0, airTime = 0, jumpAsked = 0;
    std::int32_t jumpsLeft = 0, jumped = 0 /* since it stood */, jumping = 0 /* still rising */;
};
struct CharacterThing final : Thing
{
    CharacterThing() : Thing(e::Kind::Character) {}
    Shared<CharacterProps> props;
    CharacterRun run;
    Ref<CharacterVirtual> who;
    std::shared_ptr<BodyThing> inner; // what others collide with
    int idle = 0;
    bool tracked = false, pending = false;
};

// --- vehicles
struct WheelProps
{
    float p[e::WheelParam::GroundZ + 1] = {}; // by e::WheelParam, in metres and degrees
};
struct VehicleProps
{
    double user = 0;
    bool enabled = true;
    float p[e::VehicleParam::CastRadius + 1] = {}; // by e::VehicleParam
    std::vector<WheelProps> wheels;
    Ref<VehicleConstraint> car; // nullptr: must be built
};
struct VehicleThing final : Thing
{
    VehicleThing() : Thing(e::Kind::Vehicle) {}
    Shared<VehicleProps> props;
    int type = 0;
    std::shared_ptr<BodyThing> body;
    std::shared_ptr<BodyFilter> filter;    // what the wheels may touch
    VehicleConstraint* attached = nullptr; // what is in the system now
    Vec3 up = Vec3::sAxisZ();              // in the body
    float input[4] = {};                   // forward, right, brake, hand brake
    struct Seen { float angle, steer, length; };
    std::vector<Seen> before;              // the wheels one step ago, for pictures between two steps
};

// --- ragdolls
struct RagdollPart
{
    int parent = -1;
    double shapeHandle = 0;
    RefConst<Shape> shape;
    Vec3 pos;
    Quat rot;
    float p[e::RagdollParam::Slot + 1]; // by e::RagdollParam; NaN: not set
};
struct RagdollDefThing final : Thing
{
    RagdollDefThing() : Thing(e::Kind::RagdollDef) {}
    std::vector<RagdollPart> parts;
    std::vector<double> own; // shapes that go with it
};
struct RagdollThing final : Thing
{
    RagdollThing() : Thing(e::Kind::Ragdoll) {}
    std::vector<std::shared_ptr<BodyThing>> bodies;
    std::vector<std::shared_ptr<ConstraintThing>> joints; // [0] and parts without a parent: nullptr
    std::vector<float> strength;
    std::vector<int> slots; // counted from the first one
};

// --- soft bodies
struct SoftDefThing final : Thing
{
    SoftDefThing() : Thing(e::Kind::SoftDef) {}
    Ref<SoftBodySharedSettings> settings;
    float p[e::SoftParam::Triangles + 1] = {};
    std::vector<std::uint32_t> source; // a cloth, a ball...: kept for the constraints that are made later
    int kind2 = 0;                     // 0 cloth, 1 ball, 2 cube, 3 mesh
    int cells = 0;
    std::vector<float> u, v;           // per vertex
    bool used = false;
};
void buildSoft(SoftDefThing* d); // makes its constraints, before the first body

// --- states
struct Structure // what exists, shared by all states that were saved while nothing was made, destroyed or changed
{
    struct Entry { ThingRef thing; std::shared_ptr<void> props; BodyID id; };
    std::vector<Entry> things; // by number
    std::vector<std::uint32_t> freeIds;
    std::vector<std::uint8_t> idSequence;
    std::uint32_t nextSeq = 1;
    Constraints constraints; // in Jolt's order
    std::unordered_set<std::uint64_t> ignored;
    std::uint64_t signature = 0;
};
struct StateThing final : Thing
{
    StateThing() : Thing(e::Kind::State) {}
    World* of = nullptr;
    std::shared_ptr<const Structure> structure; // nullptr: from bytes, the world must fit
    std::uint64_t signature = 0;
    Bytes motion;
};

// --- worlds
struct PairInfo // two bodies that touch
{
    Vec3 point, normal; // from the one with the lower number to the other
    float speed = 0;
    std::uint64_t key = ~0ull; // the lowest sub-shape pair: the same choice on every machine
};
struct Event
{
    int event, step;
    double a, b, userA, userB;
    Vec3 point, normal;
    float speed;
};

class WorldLayers;
class WorldListener;
inline std::uint64_t pairKey(std::uint32_t a, std::uint32_t b) { return a < b ? (std::uint64_t(a) << 32 | b) : (std::uint64_t(b) << 32 | a); }

// Bodies of one group, pairs that ignore each other, and bodies held by a constraint never collide
class WorldGroups final : public GroupFilter
{
public:
    std::unordered_map<std::uint64_t, int> pairs; // how many reasons there are
    bool CanCollide(const CollisionGroup& a, const CollisionGroup& b) const override;
};

struct WorldPod // goes into every state as it is
{
    double steps = 0, time = 0, accumulator = 0;
    float rate = 60, alpha = 1, lastRate = 60; // lastRate: solver steps per second in the last step
    std::int32_t maxSteps = 5, subSteps = 1;
    Vec3 up = Vec3::sZero(); // zero: against gravity
    std::int32_t rightHanded = 0, interpolate = 1, pendingSteps = 0;
};

struct World final : Thing
{
    World();
    ~World() override;

    PhysicsSystem system;
    std::unique_ptr<WorldLayers> layers;
    std::unique_ptr<WorldListener> listener;
    Ref<WorldGroups> groups;
    WorldPod pod;
    int maxBodies = 0;

    std::unordered_map<std::uint32_t, ThingRef> things;
    std::uint32_t nextSeq = 1;
    // In the order they were made
    std::vector<BodyThing*> bodies;
    std::vector<ConstraintThing*> breakable;
    std::vector<CharacterThing*> characters;
    std::vector<VehicleThing*> vehicles;
    std::vector<BodyThing*> pushed; // with a constant force

    // Body numbers: the last one that became free is used first. Part of the structure, so that both machines use the same ones
    std::vector<std::uint32_t> freeIds;
    std::vector<std::uint8_t> idSequence;

    std::vector<BodyThing*> moving;   // what moved in the last step, or just stopped
    std::vector<Thing*> pictures;     // bodies and characters whose matrix changed since the last jolt_world_write_matrices(all = false)

    std::vector<Thing*> restored;     // bodies and characters that jolt_world_restore put somewhere else, until the next step
    std::vector<int> emptied;         // slots without an owner now: their matrices become zeros

    std::unordered_set<std::uint64_t> ignored;       // jolt_body_set_collision
    std::unordered_map<std::uint64_t, int> touching; // pairs (lower number first) of bodies with events; value: the step they were last seen
    std::vector<Event> events, late; // late: of things destroyed between two steps
    int eventStep = 0;
    std::optional<gm::wire::GMFunction> callback;

    std::shared_ptr<const Structure> structure; // of now, when nothing changed since it was made
    std::vector<StateThing*> states;
    double stepMs = 0;
    int stepThreads = 1;

    void empty(int slot) { if (slot >= 0) emptied.push_back(slot); }
    void emptyWheels(const VehicleThing* v);
    void changed() { structure = nullptr; } // something was made, destroyed or set
    Vec3 up() const;
    BodyInterface& bi() { return system.GetBodyInterfaceNoLock(); }

    BodyID takeId(); // invalid: full
    void add(const ThingRef& t, std::uint32_t seq = 0); // a number and a place in the lists
    void forget(Thing* t);                              // out of the lists and the numbers
    bool step(float seconds);
};

void sendEvent(World* w, const Event& ev);
void endTouching(BodyThing* b);

World* worldOf(double handle);
World* liveWorld(std::uint32_t number);
const std::unordered_map<std::uint32_t, std::unique_ptr<World>>& allWorlds();
Thing* thingOf(double handle, int kind); // nullptr + fail when it is not a live thing of this kind
Thing* findThing(double handle);         // nullptr without an error
ThingRef refOf(Thing* t);
double addGlobal(const ThingRef& t);     // shapes, descriptions, states: returns the handle
void forgetGlobal(Thing* t);
void destroyWorld(World* w);

inline BodyThing* bodyOf(double h) { return static_cast<BodyThing*>(thingOf(h, e::Kind::Body)); }
inline ConstraintThing* constraintOf(double h) { return static_cast<ConstraintThing*>(thingOf(h, e::Kind::Constraint)); }
inline CharacterThing* characterOf(double h) { return static_cast<CharacterThing*>(thingOf(h, e::Kind::Character)); }
inline VehicleThing* vehicleOf(double h) { return static_cast<VehicleThing*>(thingOf(h, e::Kind::Vehicle)); }
inline RagdollThing* ragdollOf(double h) { return static_cast<RagdollThing*>(thingOf(h, e::Kind::Ragdoll)); }
inline RagdollDefThing* ragdollDefOf(double h) { return static_cast<RagdollDefThing*>(thingOf(h, e::Kind::RagdollDef)); }
inline SoftDefThing* softDefOf(double h) { return static_cast<SoftDefThing*>(thingOf(h, e::Kind::SoftDef)); }
inline BodyThing* thingOfBody(const Body& b) { return reinterpret_cast<BodyThing*>(static_cast<std::uintptr_t>(b.GetUserData())); }

// jt_bodies.cpp
std::uint32_t bits30(double v); // -1 = all
ObjectLayer layerOf(const BodyProps& p);
std::shared_ptr<BodyThing> makeBody(World* w, const BodyProps& props, Vec3Arg pos, QuatArg rot, bool awake, const std::shared_ptr<SoftDefThing>& soft = nullptr); // nullptr + fail
void destroyBody(BodyThing* b);
void applyBody(BodyThing* b, const BodyProps& old, const BodyProps& now); // brings Jolt's body up to date
int setBody(BodyThing* b, int param, double value);
double getBody(BodyThing* b, int param);
void placeBody(BodyThing* b, Vec3Arg pos, QuatArg rot); // at once, without a trail between two steps
void shownAt(const BodyThing* b, Vec3& pos, Quat& rot); // where the picture is: between two steps
void touchBody(BodyThing* b);                           // it is somewhere else now, without a trail
void touchPicture(Thing* t);                            // its matrix must be written again
void attachBody(BodyThing* b);                          // into Jolt, with b->id
void detachBody(BodyThing* b);                          // out of Jolt, but kept
void wakeAround(BodyThing* b);
void applyPushes(World* w);

// jt_constraints.cpp
void destroyConstraint(ConstraintThing* c);
void applyConstraint(ConstraintThing* c);
void attachConstraint(ConstraintThing* c); // counts and ignored pairs, not Jolt's list
void detachConstraint(ConstraintThing* c);
void refreshLinks(BodyThing* b);
void checkBreaks(World* w, float seconds);
double addConstraint(World* w, const std::shared_ptr<ConstraintThing>& c);
std::shared_ptr<ConstraintThing> makeSwingTwist(const std::shared_ptr<BodyThing>& a, const std::shared_ptr<BodyThing>& b, Vec3Arg at, Vec3Arg twist, Vec3Arg plane, float swingY, float swingZ, float twistMin, float twistMax);
void ignorePair(World* w, std::uint32_t a, std::uint32_t b, int add);

// jt_characters.cpp
void applyCharacter(CharacterThing* c, const CharacterProps* old);
void stepCharacters(World* w, float seconds);
void destroyCharacter(CharacterThing* c);
void saveCharacter(const CharacterThing* c, StateRecorder& s);
void restoreCharacter(CharacterThing* c, StateRecorder& s);
void characterPlace(const CharacterThing* c, Vec3& pos, Quat& rot); // the picture

// jt_vehicles.cpp
void applyVehicle(VehicleThing* v);
void prepareVehicle(VehicleThing* v); // builds it when wheels were added, before a step or a question
void prepareVehicles(World* w);
void detachVehicle(VehicleThing* v);
void destroyVehicle(VehicleThing* v);
void saveVehicle(const VehicleThing* v, StateRecorder& s);
void restoreVehicle(VehicleThing* v, StateRecorder& s);
void wheelMatrix(const VehicleThing* v, int wheel, float* out);
void wheelsMoved(VehicleThing* v);

// jt_ragdolls.cpp
void destroyRagdoll(RagdollThing* r);

// jt_queries.cpp
struct Hit
{
    BodyID body;
    SubShapeID sub;
    float fraction = 0, distance = 0;
    Vec3 point = Vec3::sZero(), normal = Vec3::sZero();
};
void writeHit(Writer& out, World* w, const Hit& h);
constexpr int kHitBytes = 56;

// jt_states.cpp
void destroyState(StateThing* s);
std::shared_ptr<const Structure> structureOf(World* w);
std::shared_ptr<void> propsOf(Thing* t);

// jt_jobs.cpp
JobSystem* jobsFor(World* w, int work); // work: moving bodies. Sets World::stepThreads
void jobsDone();                         // the step is over: helpers may go home
TempAllocator* scratch();
int threadsNow();
void setThreads(int n);
void jobsShutdown();

// jt_debug.cpp
void debugClear();
} // namespace gmjolt
