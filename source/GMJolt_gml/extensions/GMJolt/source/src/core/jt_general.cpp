// Errors, units, angles, buffers, and the numbers of things
#include "jt_core.h"

#include <Jolt/Core/Factory.h>
#include <Jolt/Math/Trigonometry.h>
#include <Jolt/RegisterTypes.h>

#include <cstdarg>
#include <cstdio>

#if defined(_MSC_VER)
#include <intrin.h>
#elif defined(__x86_64__) && !defined(__EMSCRIPTEN__)
#include <cpuid.h>
#endif

namespace gmjolt
{
// ---------------------------------------------------------------------------------------------------------------- errors
static int gCode = e::Error::Ok;
static std::string gText;

int fail(int code, const char* format, ...)
{
    char text[512];
    va_list args;
    va_start(args, format);
    std::vsnprintf(text, sizeof text, format, args);
    va_end(args);
    gCode = code;
    gText = text;
    return code;
}
int succeed()
{
    if (gCode != e::Error::Ok)
    {
        gCode = e::Error::Ok;
        gText.clear();
    }
    return e::Error::Ok;
}

bool inRange(double v, double lo, double hi, const char* what)
{
    if (v >= lo && v <= hi)
        return true;
    fail(e::Error::InvalidArgument, "%s must be %g to %g", what, lo, hi);
    return false;
}

// ---------------------------------------------------------------------------------------------------------------- start
// Jolt is compiled for SSE4.2 and popcnt on x64
static bool processorFits()
{
#if defined(__EMSCRIPTEN__) || !(defined(_M_X64) || defined(__x86_64__))
    return true;
#else
    unsigned info[4] = {};
#if defined(_MSC_VER)
    __cpuid(reinterpret_cast<int*>(info), 1);
#else
    __get_cpuid(1, &info[0], &info[1], &info[2], &info[3]);
#endif
    const unsigned need = (1u << 19) | (1u << 20) | (1u << 23); // SSE4.1, SSE4.2, POPCNT
    return (info[2] & need) == need;
#endif
}

static void quiet(const char*, ...) {}

bool start()
{
    static int state = 0;
    if (state == 0)
    {
        state = processorFits() ? 1 : -1;
        if (state == 1)
        {
            RegisterDefaultAllocator();
            Trace = quiet;
            Factory::sInstance = new Factory();
            RegisterTypes();
        }
    }
    if (state < 0)
        fail(e::Error::NotSupported, "this processor has no SSE4.2");
    return state > 0;
}

// ---------------------------------------------------------------------------------------------------------------- units, angles
float gUnits = 1, gMetres = 1;

// matrix_build turns around y first, then x, then z
Quat fromAngles(double rx, double ry, double rz)
{
    // Whole turns go first, in double: the same for 30 and 390 degrees
    const Quat x = Quat::sRotation(Vec3::sAxisX(), -radians(std::fmod(rx, 360.0)));
    const Quat y = Quat::sRotation(Vec3::sAxisY(), -radians(std::fmod(ry, 360.0)));
    const Quat z = Quat::sRotation(Vec3::sAxisZ(), -radians(std::fmod(rz, 360.0)));
    return (z * x * y).Normalized();
}
Vec3 toAngles(QuatArg q)
{
    const Mat44 m = Mat44::sRotation(q);
    const float s = m(2, 1);
    float x, y, z;
    if (s > 0.999999f || s < -0.999999f)
    {
        x = s > 0 ? 0.5f * JPH_PI : -0.5f * JPH_PI;
        y = 0;
        z = ATan2(m(1, 0), m(0, 0));
    }
    else
    {
        x = ASin(s);
        y = ATan2(-m(2, 0), m(2, 2));
        z = ATan2(-m(0, 1), m(1, 1));
    }
    return Vec3(degrees(-x), degrees(-y), degrees(-z));
}
void writeMatrix(float* out, Vec3Arg pos, QuatArg rot, Vec3Arg scale)
{
    const Mat44 m = Mat44::sRotation(rot);
    const Vec3 x = m.GetColumn3(0) * scale.GetX(), y = m.GetColumn3(1) * scale.GetY(), z = m.GetColumn3(2) * scale.GetZ(), p = pos * gUnits;
    const float all[16] = {x.GetX(), x.GetY(), x.GetZ(), 0, y.GetX(), y.GetY(), y.GetZ(), 0, z.GetX(), z.GetY(), z.GetZ(), 0, p.GetX(), p.GetY(), p.GetZ(), 1};
    std::memcpy(out, all, sizeof all);
}
Quat turnFromTo(Vec3Arg from, Vec3Arg to) { return Quat::sFromTo(from, to); }

// ---------------------------------------------------------------------------------------------------------------- buffers
std::size_t roomAt(GMBuf& buffer, int offset)
{
    const std::uint64_t size = buffer.length();
    return buffer.data() != nullptr && offset >= 0 && static_cast<std::uint64_t>(offset) < size ? static_cast<std::size_t>(size - static_cast<std::uint64_t>(offset)) : 0;
}
std::uint8_t* bytesAt(GMBuf& buffer, int offset, std::uint64_t need)
{
    if (offset < 0)
    {
        fail(e::Error::InvalidArgument, "offset is less than 0");
        return nullptr;
    }
    const std::uint64_t have = roomAt(buffer, offset);
    if (have < need || buffer.data() == nullptr)
    {
        fail(e::Error::BufferTooSmall, "%llu bytes needed from offset %d on, the buffer has %llu", static_cast<unsigned long long>(need), offset,
             static_cast<unsigned long long>(have));
        return nullptr;
    }
    return static_cast<std::uint8_t*>(buffer.data()) + offset;
}

std::uint64_t hashBytes(const void* data, std::size_t n, std::uint64_t h)
{
    const std::uint8_t* p = static_cast<const std::uint8_t*>(data);
    for (std::size_t i = 0; i < n; i++)
        h = (h ^ p[i]) * 0x100000001b3ull;
    return h;
}

// ---------------------------------------------------------------------------------------------------------------- numbers of things
static std::unordered_map<std::uint32_t, std::unique_ptr<World>> gWorlds;
static std::unordered_map<std::uint32_t, ThingRef> gGlobals;
static std::uint32_t gNextWorld = 1, gNextGlobal = 1;
static const double kWorldStep = 4294967296.0;

const std::unordered_map<std::uint32_t, std::unique_ptr<World>>& allWorlds() { return gWorlds; }

static bool split(double handle, std::uint32_t& world, std::uint32_t& seq)
{
    if (!(handle >= 1 && handle < 9007199254740992.0))
        return false;
    const std::uint64_t n = static_cast<std::uint64_t>(handle);
    world = static_cast<std::uint32_t>(n >> 32);
    seq = static_cast<std::uint32_t>(n);
    return static_cast<double>(n) == handle;
}
World* liveWorld(std::uint32_t number)
{
    const auto it = gWorlds.find(number);
    return it == gWorlds.end() ? nullptr : it->second.get();
}
Thing* findThing(double handle)
{
    std::uint32_t world, seq;
    if (!split(handle, world, seq))
        return nullptr;
    const std::unordered_map<std::uint32_t, ThingRef>* map = &gGlobals;
    if (world != 0)
    {
        World* w = liveWorld(world);
        if (w == nullptr || seq == 0)
            return w;
        map = &w->things;
    }
    const auto it = map->find(seq);
    return it == map->end() ? nullptr : it->second.get();
}
static const char* const kNames[] = {"thing", "world", "shape", "body", "constraint", "character", "vehicle", "ragdoll", "ragdoll description", "soft body description", "state"};
Thing* thingOf(double handle, int kind)
{
    Thing* t = findThing(handle);
    if (t != nullptr && t->kind == kind)
    {
        succeed();
        return t;
    }
    if (t == nullptr)
        fail(e::Error::InvalidHandle, "there is no %s %.0f%s", kNames[kind], handle, handle >= 1 ? " (any more)" : "");
    else
        fail(e::Error::WrongKind, "%.0f is a %s, not a %s", handle, kNames[t->kind], kNames[kind]);
    return nullptr;
}
World* worldOf(double handle) { return static_cast<World*>(thingOf(handle, e::Kind::World)); }

ThingRef refOf(Thing* t)
{
    const auto& map = t->world != nullptr ? t->world->things : gGlobals;
    const auto it = map.find(t->seq);
    return it == map.end() ? nullptr : it->second;
}
double addGlobal(const ThingRef& t)
{
    t->seq = gNextGlobal++;
    t->handle = t->seq;
    t->alive = true;
    gGlobals[t->seq] = t;
    return t->handle;
}
void forgetGlobal(Thing* t)
{
    t->alive = false;
    gGlobals.erase(t->seq); // may delete it
}

static double newWorld(double gx, double gy, double gz, int maxBodies, double contacts, double rate);
void destroyWorld(World* w) { gWorlds.erase(static_cast<std::uint32_t>(w->handle / kWorldStep)); }

void setUpWorld(World* w, Vec3Arg gravity, int maxBodies, std::uint32_t maxContacts); // jt_world.cpp

static double newWorld(double gx, double gy, double gz, int maxBodies, double contacts, double rate)
{
    succeed();
    if (!start())
        return 0;
    JT_NUMBERS(0, gx, gy, gz, rate, contacts);
    if (gWorlds.size() >= 64)
    {
        fail(e::Error::LimitReached, "there are 64 worlds already");
        return 0;
    }
    if (maxBodies < 1 || maxBodies > 1000000)
    {
        fail(e::Error::InvalidArgument, "max_bodies must be 1 to 1000000");
        return 0;
    }
    if (rate < 1 || rate > 1000)
    {
        fail(e::Error::InvalidArgument, "step_rate must be 1 to 1000");
        return 0;
    }
    if (contacts <= 0)
        contacts = 4.0 * maxBodies;
    auto w = std::make_unique<World>();
    World* p = w.get();
    const std::uint32_t number = gNextWorld++;
    p->handle = number * kWorldStep;
    p->alive = true;
    p->pod.rate = static_cast<float>(rate);
    setUpWorld(p, metres(gx, gy, gz), maxBodies, static_cast<std::uint32_t>(std::min(std::max(contacts, 256.0), 8000000.0)));
    gWorlds[number] = std::move(w);
    return p->handle;
}
} // namespace gmjolt

using namespace gmjolt;

std::string jolt_get_version() { return start() ? (succeed(), "GMJolt 1.0.0 (Jolt Physics 5.7.0)") : ""; }
std::int32_t jolt_last_error_code() { return gCode; }
std::string jolt_last_error() { return gText; }
bool jolt_is_valid(double handle) { return findThing(handle) != nullptr; }
std::int32_t jolt_handle_kind(double handle)
{
    const Thing* t = findThing(handle);
    return t == nullptr ? e::Kind::None : t->kind;
}
void jolt_destroy_all()
{
    succeed();
    debugClear();
    gWorlds.clear();
    gGlobals.clear();
    jobsShutdown();
}
std::int32_t jolt_set_units(double units_per_metre)
{
    if (!(units_per_metre >= 0.0001 && units_per_metre <= 1000000))
        return fail(e::Error::InvalidArgument, "units per metre must be 0.0001 to 1000000");
    if (static_cast<float>(units_per_metre) == gUnits)
        return succeed();
    if (!gWorlds.empty() || !gGlobals.empty())
        return fail(e::Error::Busy, "set the units before the first world and shape");
    gUnits = static_cast<float>(units_per_metre);
    gMetres = static_cast<float>(1.0 / units_per_metre);
    return succeed();
}
double jolt_get_units() { return succeed(), static_cast<double>(gUnits); }
std::int32_t jolt_set_threads(std::int32_t threads)
{
    if (threads < -1 || threads == 0 || threads > 64)
        return fail(e::Error::InvalidArgument, "threads must be 1 to 64, or -1");
    setThreads(threads);
    return succeed();
}
std::int32_t jolt_get_threads() { return succeed(), threadsNow(); }

double jolt_world_create(double gravity_x, double gravity_y, double gravity_z) { return newWorld(gravity_x, gravity_y, gravity_z, 4096, 0, 60); }
double jolt_world_create_def(const gm_structs::JoltWorldDef& def)
{
    const double bodies = def.max_bodies.value_or(4096);
    return newWorld(def.gravity_x.value_or(0), def.gravity_y.value_or(0), def.gravity_z.value_or(-9.81 * static_cast<double>(gUnits)), isNumber(bodies) ? static_cast<int>(std::min(std::max(bodies, -1.0), 2e6)) : -1,
                    def.max_contacts.value_or(0), def.step_rate.value_or(60));
}
std::int32_t jolt_world_destroy(double world)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return jolt_last_error_code();
    destroyWorld(w);
    return succeed();
}
