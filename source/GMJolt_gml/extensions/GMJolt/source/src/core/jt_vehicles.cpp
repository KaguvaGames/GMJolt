// Vehicles.
// A vehicle looks along the +x of its body. Jolt's right is forward x up; in GameMaker's left-handed pictures the player's right is up x forward.
#include "jt_core.h"

#include <Jolt/Physics/Vehicle/MotorcycleController.h>
#include <Jolt/Physics/Vehicle/TrackedVehicleController.h>
#include <Jolt/Physics/Vehicle/VehicleCollisionTester.h>
#include <Jolt/Physics/Vehicle/WheeledVehicleController.h>

#include <algorithm>

namespace gmjolt
{
namespace
{
namespace V = e::VehicleParam;
namespace W = e::WheelParam;

constexpr int kGearsMost = 8;

// What the wheels may touch: what the body collides with
class WheelFilter final : public BodyFilter
{
public:
    explicit WheelFilter(const Body* body) : mBody(body) {}
    bool ShouldCollide(const BodyID& id) const override { return id != mBody->GetID(); }
    bool ShouldCollideLocked(const Body& body) const override { return !body.IsSensor() && mBody->GetCollisionGroup().CanCollide(body.GetCollisionGroup()); }

private:
    const Body* mBody;
};

bool tracks(const VehicleThing* v) { return v->type == e::Vehicle::Tracks; }
WheeledVehicleController* wheeled(const VehicleThing* v, VehicleConstraint* c) { return tracks(v) ? nullptr : static_cast<WheeledVehicleController*>(c->GetController()); }
TrackedVehicleController* tracked(const VehicleThing* v, VehicleConstraint* c) { return tracks(v) ? static_cast<TrackedVehicleController*>(c->GetController()) : nullptr; }
VehicleEngine& engineOf(const VehicleThing* v, VehicleConstraint* c) { return tracks(v) ? tracked(v, c)->GetEngine() : wheeled(v, c)->GetEngine(); }
VehicleTransmission& gearsOf(const VehicleThing* v, VehicleConstraint* c) { return tracks(v) ? tracked(v, c)->GetTransmission() : wheeled(v, c)->GetTransmission(); }

Vec3 placeOf(const WheelProps& w) { return Vec3(w.p[W::X], w.p[W::Y], w.p[W::Z]); }
float sideOf(const VehicleThing* v, const WheelProps& w) { return placeOf(w).Dot(Vec3::sAxisX().Cross(v->up)); } // more than 0: on Jolt's right

// Wheels on both sides at the same distance from the front
int partnerOf(const VehicleThing* v, int wheel)
{
    const std::vector<WheelProps>& all = v->props->wheels;
    const WheelProps& w = all[static_cast<std::size_t>(wheel)];
    const float side = sideOf(v, w);
    int best = -1;
    float nearest = std::max(0.02f, 0.25f * w.p[W::Radius]);
    for (std::size_t i = 0; i < all.size(); i++)
    {
        const float other = sideOf(v, all[i]), away = std::abs(all[i].p[W::X] - w.p[W::X]);
        if (side * other < 0 && std::abs(side + other) < 0.5f * std::abs(side - other) && away < nearest)
        {
            nearest = away;
            best = static_cast<int>(i);
        }
    }
    return best;
}

void applyWheel(const VehicleThing* v, const WheelProps& w, WheelSettings& s)
{
    s.mPosition = placeOf(w);
    s.mRadius = w.p[W::Radius];
    s.mWidth = w.p[W::Width];
    s.mSuspensionMinLength = w.p[W::SuspensionMin];
    s.mSuspensionMaxLength = std::max(w.p[W::SuspensionMin], w.p[W::SuspensionMax]);
    s.mSuspensionSpring = SpringSettings(ESpringMode::FrequencyAndDamping, w.p[W::SuspensionFrequency], w.p[W::SuspensionDamping]);
    const float lean = radians(static_cast<double>(w.p[W::CasterAngle]));
    const Vec3 down = -v->up * Cos(lean) + Vec3::sAxisX() * Sin(lean);
    s.mSuspensionDirection = down.Normalized();
    s.mSteeringAxis = -s.mSuspensionDirection;
    s.mWheelUp = v->up;
    s.mWheelForward = Vec3::sAxisX();
    if (tracks(v))
    {
        WheelSettingsTV& t = static_cast<WheelSettingsTV&>(s);
        t.mLongitudinalFriction = 4 * w.p[W::Grip];
        t.mLateralFriction = 2 * w.p[W::SideGrip];
        return;
    }
    WheelSettingsWV& t = static_cast<WheelSettingsWV&>(s);
    t.mInertia = w.p[W::Inertia];
    t.mMaxSteerAngle = radians(static_cast<double>(w.p[W::MaxSteer]));
    t.mMaxBrakeTorque = w.p[W::Brake];
    t.mMaxHandBrakeTorque = w.p[W::HandBrake];
    t.mLongitudinalFriction.Clear();
    t.mLateralFriction.Clear();
    const float grip = w.p[W::Grip], side = w.p[W::SideGrip];
    t.mLongitudinalFriction.AddPoint(0, 0);
    t.mLongitudinalFriction.AddPoint(0.06f, 1.2f * grip);
    t.mLongitudinalFriction.AddPoint(0.2f, grip);
    t.mLateralFriction.AddPoint(0, 0);
    t.mLateralFriction.AddPoint(3, 1.2f * side);
    t.mLateralFriction.AddPoint(20, side);
}
void applyEngine(const VehicleProps& p, VehicleEngineSettings& engine, VehicleTransmissionSettings& gears)
{
    engine.mMaxTorque = p.p[V::Torque];
    engine.mMaxRPM = std::max(p.p[V::MaxRpm], 1.0f);
    engine.mMinRPM = std::min(p.p[V::MinRpm], engine.mMaxRPM);
    engine.mInertia = p.p[V::EngineInertia];
    gears.mMode = p.p[V::Automatic] != 0 ? ETransmissionMode::Auto : ETransmissionMode::Manual;
    gears.mShiftUpRPM = std::min(p.p[V::ShiftUpRpm], 0.98f * engine.mMaxRPM);
    gears.mShiftDownRPM = std::min(p.p[V::ShiftDownRpm], 0.95f * gears.mShiftUpRPM);
    gears.mClutchStrength = p.p[V::ClutchStrength];
    // The same step of speed from gear to gear
    const int n = static_cast<int>(p.p[V::Gears]);
    gears.mGearRatios.resize(static_cast<std::size_t>(n));
    const float low = 1 / p.p[V::FirstGear], high = 1 / p.p[V::LastGear];
    for (int i = 0; i < n; i++)
        gears.mGearRatios[static_cast<std::size_t>(i)] = n == 1 ? p.p[V::FirstGear] : 1 / (low + (high - low) * static_cast<float>(i) / static_cast<float>(n - 1));
    gears.mReverseGearRatios.resize(1);
    gears.mReverseGearRatios[0] = -p.p[V::ReverseGear];
}

bool canBuild(const VehicleThing* v)
{
    if (v->props->wheels.empty())
        return false;
    if (!tracks(v))
        return true;
    bool left = false, right = false;
    for (const WheelProps& w : v->props->wheels)
        (sideOf(v, w) < 0 ? left : right) = true;
    return left && right;
}
void build(VehicleThing* v) // a new constraint from the settings
{
    const VehicleProps& p = *v->props;
    VehicleConstraintSettings s;
    s.mUp = v->up;
    s.mForward = Vec3::sAxisX();
    for (const WheelProps& w : p.wheels)
    {
        Ref<WheelSettings> wheel = tracks(v) ? static_cast<WheelSettings*>(new WheelSettingsTV()) : static_cast<WheelSettings*>(new WheelSettingsWV());
        applyWheel(v, w, *wheel);
        s.mWheels.push_back(wheel);
    }
    if (tracks(v))
    {
        Ref<TrackedVehicleControllerSettings> c = new TrackedVehicleControllerSettings();
        applyEngine(p, c->mEngine, c->mTransmission);
        float back[2] = {1e9f, 1e9f};
        for (std::size_t i = 0; i < p.wheels.size(); i++)
        {
            const int side = sideOf(v, p.wheels[i]) < 0 ? 0 : 1;
            c->mTracks[side].mWheels.push_back(static_cast<uint>(i));
            const float x = p.wheels[i].p[W::X] + (p.wheels[i].p[W::Drive] > 0 ? 0.0f : 1e6f);
            if (x < back[side]) // the last driven wheel turns the track
            {
                back[side] = x;
                c->mTracks[side].mDrivenWheel = static_cast<uint>(i);
            }
        }
        s.mController = c;
    }
    else if (v->type == e::Vehicle::Motorcycle)
    {
        Ref<MotorcycleControllerSettings> c = new MotorcycleControllerSettings();
        c->mMaxLeanAngle = radians(static_cast<double>(p.p[V::MaxLean]));
        applyEngine(p, c->mEngine, c->mTransmission);
        s.mController = c;
    }
    else
    {
        Ref<WheeledVehicleControllerSettings> c = new WheeledVehicleControllerSettings();
        applyEngine(p, c->mEngine, c->mTransmission);
        s.mController = c;
    }
    Ref<VehicleConstraint> made = new VehicleConstraint(*v->body->body, s);
    if (VehicleConstraint* old = v->attached) // it goes on as it was
    {
        engineOf(v, made).SetCurrentRPM(engineOf(v, old).GetCurrentRPM());
        gearsOf(v, made).Set(std::min(gearsOf(v, old).GetCurrentGear(), static_cast<int>(p.p[V::Gears])), gearsOf(v, old).GetClutchFriction());
        for (std::size_t i = 0; i < std::min(made->GetWheels().size(), old->GetWheels().size()); i++)
        {
            made->GetWheels()[i]->SetAngularVelocity(old->GetWheels()[i]->GetAngularVelocity());
            made->GetWheels()[i]->SetRotationAngle(old->GetWheels()[i]->GetRotationAngle());
            made->GetWheels()[i]->SetSteerAngle(old->GetWheels()[i]->GetSteerAngle());
        }
        if (tracks(v))
            for (int i = 0; i < 2; i++)
                tracked(v, made)->GetTracks()[i].mAngularVelocity = tracked(v, old)->GetTracks()[i].mAngularVelocity;
    }
    v->props.edit().car = made;
}
void input(VehicleThing* v) // what the driver does, for Jolt
{
    VehicleConstraint* c = v->props->car;
    float forward = v->input[0], brake = v->input[2];
    const float right = v->world->pod.rightHanded != 0 ? v->input[1] : -v->input[1], hand = v->input[3];
    const Body* body = v->body->body;
    const float speed = (body->GetRotation().InverseRotate(body->GetLinearVelocity())).GetX();
    if (v->props->p[V::Automatic] != 0 && forward * speed < 0 && std::abs(speed) > 0.5f) // it brakes before it drives the other way
    {
        brake = std::max(brake, std::abs(forward));
        forward = 0;
    }
    if (tracks(v))
    {
        const float turn = std::abs(right);
        float inner = 1 - 1.2f * turn;
        if (forward == 0 && turn > 0.01f && brake == 0) // turns on the spot
        {
            forward = turn;
            inner = -1;
        }
        if (std::abs(inner) < 0.05f)
            inner = inner < 0 ? -0.05f : 0.05f;
        tracked(v, c)->SetDriverInput(forward, right < 0 ? inner : 1, right > 0 ? inner : 1, std::max(brake, hand));
    }
    else
        wheeled(v, c)->SetDriverInput(forward, right, brake, hand);
}
void attach(VehicleThing* v)
{
    VehicleConstraint* car = v->props->car;
    if (v->attached == car)
        return;
    detachVehicle(v);
    if (car != nullptr)
    {
        v->world->system.AddConstraint(car);
        v->world->system.AddStepListener(car);
        v->attached = car;
    }
}
float shortest(float angle) // -pi to pi
{
    return angle > JPH_PI ? angle - 2 * JPH_PI : angle < -JPH_PI ? angle + 2 * JPH_PI : angle;
}
} // namespace

void detachVehicle(VehicleThing* v)
{
    if (v->attached == nullptr)
        return;
    v->world->system.RemoveStepListener(v->attached);
    v->world->system.RemoveConstraint(v->attached);
    v->attached = nullptr;
}

// Brings Jolt's vehicle to the settings
void applyVehicle(VehicleThing* v)
{
    const VehicleProps& p = *v->props;
    VehicleConstraint* c = p.car;
    attach(v);
    if (c == nullptr)
        return;
    c->SetEnabled(p.enabled);
    c->SetMaxPitchRollAngle(radians(static_cast<double>(p.p[V::MaxTilt])));
    for (std::size_t i = 0; i < p.wheels.size(); i++)
        applyWheel(v, p.wheels[i], const_cast<WheelSettings&>(*c->GetWheels()[i]->GetSettings())); // ours: made in build()
    applyEngine(p, engineOf(v, c), gearsOf(v, c));

    std::vector<std::pair<int, int>> pairs; // left, right; -1: none
    std::vector<bool> seen(p.wheels.size(), false);
    for (std::size_t i = 0; i < p.wheels.size(); i++)
    {
        if (seen[i])
            continue;
        const int other = partnerOf(v, static_cast<int>(i));
        const bool mutual = other >= 0 && !seen[static_cast<std::size_t>(other)];
        seen[i] = true;
        if (mutual)
            seen[static_cast<std::size_t>(other)] = true;
        const bool left = sideOf(v, p.wheels[i]) <= 0;
        const int partner = mutual ? other : -1;
        pairs.emplace_back(left ? static_cast<int>(i) : partner, left ? partner : static_cast<int>(i));
    }
    VehicleAntiRollBars& bars = c->GetAntiRollBars();
    bars.clear();
    if (p.p[V::AntiRoll] > 0)
        for (const auto& pair : pairs)
            if (pair.first >= 0 && pair.second >= 0)
            {
                VehicleAntiRollBar bar;
                bar.mLeftWheel = pair.first;
                bar.mRightWheel = pair.second;
                bar.mStiffness = p.p[V::AntiRoll];
                bars.push_back(bar);
            }
    if (TrackedVehicleController* t = tracked(v, c))
    {
        for (VehicleTrack& track : t->GetTracks())
        {
            track.mDifferentialRatio = p.p[V::FinalDrive];
            track.mMaxBrakeTorque = p.wheels[track.mDrivenWheel].p[W::Brake];
        }
        return;
    }
    WheeledVehicleController* w = wheeled(v, c);
    const auto drive = [&](int wheel) { return wheel >= 0 ? p.wheels[static_cast<std::size_t>(wheel)].p[W::Drive] : 0.0f; };
    float all = 0;
    for (const auto& pair : pairs)
        all += drive(pair.first) + drive(pair.second);
    const float slip = std::max(p.p[V::LimitedSlip], 1.001f);
    WheeledVehicleController::Differentials& differentials = w->GetDifferentials();
    differentials.clear();
    for (const auto& pair : pairs)
    {
        const float left = drive(pair.first), right = drive(pair.second);
        if (left + right <= 0)
            continue;
        VehicleDifferentialSettings d;
        d.mLeftWheel = left > 0 ? pair.first : -1;
        d.mRightWheel = right > 0 ? pair.second : -1;
        d.mLeftRightSplit = right / (left + right);
        d.mDifferentialRatio = p.p[V::FinalDrive];
        d.mLimitedSlipRatio = slip;
        d.mEngineTorqueRatio = (left + right) / all;
        differentials.push_back(d);
    }
    w->SetDifferentialLimitedSlipRatio(slip);
    if (v->type == e::Vehicle::Motorcycle)
    {
        static_cast<MotorcycleController*>(w)->SetLeanSpringConstant(p.p[V::LeanStrength]);
        static_cast<MotorcycleController*>(w)->SetLeanSpringDamping(p.p[V::LeanDamping]);
    }
}

void prepareVehicle(VehicleThing* v)
{
    if (v->props->car != nullptr || !canBuild(v))
        return;
    build(v);
    applyVehicle(v);
    const float radius = v->props->p[V::CastRadius];
    Ref<VehicleCollisionTester> tester;
    const ObjectLayer layer = layerOf(*v->body->props);
    if (radius < 0)
        tester = new VehicleCollisionTesterRay(layer, v->world->up());
    else if (radius > 0)
        tester = new VehicleCollisionTesterCastSphere(layer, radius, v->world->up());
    else
        tester = new VehicleCollisionTesterCastCylinder(layer, 0.1f);
    tester->SetBodyFilter(v->filter.get());
    v->props->car->SetVehicleCollisionTester(tester);
    v->world->changed();
}
void prepareVehicles(World* w)
{
    for (VehicleThing* v : w->vehicles)
    {
        prepareVehicle(v);
        if (VehicleConstraint* c = v->props->car)
        {
            const_cast<VehicleCollisionTester*>(c->GetVehicleCollisionTester())->SetObjectLayer(layerOf(*v->body->props));
            input(v);
        }
    }
}

void destroyVehicle(VehicleThing* v)
{
    World* w = v->world;
    const ThingRef keep = refOf(v);
    detachVehicle(v);
    v->body->car = nullptr;
    w->forget(v);
}

void saveVehicle(const VehicleThing* v, StateRecorder& s)
{
    for (const float f : v->input)
        s.Write(f);
    s.Write(static_cast<std::uint32_t>(v->before.size()));
    for (const VehicleThing::Seen& b : v->before)
    {
        s.Write(b.angle);
        s.Write(b.steer);
        s.Write(b.length);
    }
}
void restoreVehicle(VehicleThing* v, StateRecorder& s)
{
    for (float& f : v->input)
        s.Read(f);
    std::uint32_t n = 0;
    s.Read(n);
    v->before.resize(std::min<std::uint32_t>(n, 1000));
    for (VehicleThing::Seen& b : v->before)
    {
        s.Read(b.angle);
        s.Read(b.steer);
        s.Read(b.length);
    }
}

void wheelsMoved(VehicleThing* v)
{
    const VehicleConstraint* c = v->props->car;
    if (c == nullptr)
        return;
    v->before.clear();
    for (const Wheel* w : c->GetWheels())
        v->before.push_back({w->GetRotationAngle(), w->GetSteerAngle(), w->GetSuspensionLength()});
}
void wheelMatrix(const VehicleThing* v, int wheel, float* out)
{
    const WheelProps& p = v->props->wheels[static_cast<std::size_t>(wheel)];
    float angle = 0, steer = 0, length = p.p[W::SuspensionMax];
    if (const VehicleConstraint* c = v->props->car)
    {
        const Wheel* w = c->GetWheels()[static_cast<std::size_t>(wheel)];
        angle = w->GetRotationAngle();
        steer = w->GetSteerAngle();
        length = w->GetSuspensionLength();
        const float alpha = v->world->pod.alpha;
        if (v->body->tracked && alpha < 1 && static_cast<std::size_t>(wheel) < v->before.size())
        {
            const VehicleThing::Seen& b = v->before[static_cast<std::size_t>(wheel)];
            angle = b.angle + shortest(angle - b.angle) * alpha;
            steer = b.steer + (steer - b.steer) * alpha;
            length = b.length + (length - b.length) * alpha;
        }
    }
    const float lean = radians(static_cast<double>(p.p[W::CasterAngle]));
    const Vec3 down = (-v->up * Cos(lean) + Vec3::sAxisX() * Sin(lean)).Normalized();
    // The wheel rolls around Jolt's right; the axle of the picture is y, its up z
    const Vec3 right = Vec3::sAxisX().Cross(v->up);
    const Quat stand = Mat44(Vec4(Vec3::sAxisX(), 0), Vec4(-right, 0), Vec4(v->up, 0), Vec4(0, 0, 0, 1)).GetQuaternion();
    const Quat rot = Quat::sRotation(-down, steer) * Quat::sRotation(right, angle) * stand;
    Vec3 pos;
    Quat body;
    shownAt(v->body.get(), pos, body);
    writeMatrix(out, pos + body * (placeOf(p) + down * length), (body * rot).Normalized(), Vec3::sReplicate(1));
}
} // namespace gmjolt

using namespace gmjolt;

double jolt_vehicle_create(double body, std::int32_t type)
{
    BodyThing* b = bodyOf(body);
    if (b == nullptr)
        return 0;
    if (!inRange(type, e::Vehicle::Wheels, e::Vehicle::Motorcycle, "type"))
        return 0;
    if (b->isSoft() || b->owner != 0 || b->props->type != e::Body::Dynamic || b->car != nullptr || !b->props->enabled)
    {
        fail(b->car != nullptr ? e::Error::Busy : e::Error::NotSupported, b->car != nullptr ? "this body is a vehicle already" : "a vehicle needs an enabled dynamic body");
        return 0;
    }
    auto v = std::make_shared<VehicleThing>();
    v->type = type;
    v->body = std::static_pointer_cast<BodyThing>(refOf(b));
    v->filter = std::make_shared<WheelFilter>(b->body);
    // Which side of the body is up now
    const Vec3 up = b->body->GetRotation().InverseRotate(b->world->up());
    v->up = std::abs(up.GetY()) > std::abs(up.GetZ()) * 1.0001f ? Vec3(0, up.GetY() < 0 ? -1.0f : 1.0f, 0) : Vec3(0, 0, up.GetZ() < 0 ? -1.0f : 1.0f);
    float* p = v->props.edit().p;
    const bool tank = type == e::Vehicle::Tracks, bike = type == e::Vehicle::Motorcycle;
    p[V::Torque] = bike ? 150.0f : 500.0f;
    p[V::MinRpm] = tank ? 500.0f : 1000.0f;
    p[V::MaxRpm] = tank ? 4000.0f : bike ? 10000.0f : 6000.0f;
    p[V::EngineInertia] = bike ? 0.05f : 0.5f;
    p[V::Gears] = tank ? 4.0f : bike ? 6.0f : 5.0f;
    p[V::FirstGear] = tank ? 4.0f : bike ? 2.27f : 2.66f;
    p[V::LastGear] = tank ? 1.0f : bike ? 0.88f : 0.74f;
    p[V::ReverseGear] = tank ? 4.0f : bike ? 4.0f : 2.9f;
    p[V::FinalDrive] = tank ? 6.0f : bike ? 4.825f : 3.42f;
    p[V::Automatic] = 1;
    p[V::ShiftUpRpm] = tank ? 3500.0f : bike ? 8000.0f : 4000.0f;
    p[V::ShiftDownRpm] = tank ? 1000.0f : 2000.0f;
    p[V::ClutchStrength] = bike ? 2.0f : 10.0f;
    p[V::LimitedSlip] = 1.4f;
    p[V::MaxTilt] = 180;
    p[V::AntiRoll] = tank ? 0.0f : 1000.0f;
    p[V::MaxLean] = 45;
    p[V::LeanStrength] = 5000;
    p[V::LeanDamping] = 1000;
    b->world->add(v);
    b->car = v.get();
    succeed();
    return v->handle;
}
std::int32_t jolt_vehicle_destroy(double vehicle)
{
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return jolt_last_error_code();
    destroyVehicle(v);
    return succeed();
}
std::int32_t jolt_vehicle_add_wheel(double vehicle, double x, double y, double z, double radius, double width)
{
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return -1;
    JT_NUMBERS(-1, x, y, z, radius, width);
    if (metres(radius) < 1e-3f || metres(width) < 1e-3f)
    {
        fail(e::Error::InvalidArgument, "radius and width must be more than 0");
        return -1;
    }
    if (v->props->wheels.size() >= 64)
    {
        fail(e::Error::LimitReached, "a vehicle has at most 64 wheels");
        return -1;
    }
    const bool tank = tracks(v), bike = v->type == e::Vehicle::Motorcycle, front = x > 0;
    WheelProps w;
    w.p[W::X] = metres(x);
    w.p[W::Y] = metres(y);
    w.p[W::Z] = metres(z);
    w.p[W::Radius] = metres(radius);
    w.p[W::Width] = metres(width);
    w.p[W::SuspensionMin] = 0.3f;
    w.p[W::SuspensionMax] = 0.5f;
    w.p[W::SuspensionFrequency] = bike && !front ? 2.0f : 1.5f;
    w.p[W::SuspensionDamping] = 0.5f;
    w.p[W::MaxSteer] = front && !tank ? 30.0f : 0.0f;
    w.p[W::Drive] = front && !tank ? 0.0f : 1.0f;
    w.p[W::Brake] = tank ? 15000.0f : bike ? (front ? 500.0f : 250.0f) : 1500.0f;
    w.p[W::HandBrake] = front || tank ? 0.0f : 4000.0f;
    w.p[W::Grip] = w.p[W::SideGrip] = 1;
    w.p[W::Inertia] = 0.9f;
    w.p[W::Slot] = -1;
    w.p[W::CasterAngle] = bike && front ? 30.0f : 0.0f;
    VehicleProps& p = v->props.edit();
    p.wheels.push_back(w);
    p.car = nullptr;
    v->world->changed();
    succeed();
    return static_cast<int>(p.wheels.size()) - 1;
}

double jolt_vehicle_get(double vehicle, std::int32_t param)
{
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return 0;
    prepareVehicle(v);
    const VehicleProps& p = *v->props;
    VehicleConstraint* c = p.car;
    switch (param)
    {
        case V::Type: return v->type;
        case V::Body: return v->body->handle;
        case V::Wheels: return static_cast<double>(p.wheels.size());
        case V::User: return p.user;
        case V::Enabled: return p.enabled;
        case V::Gear: return c != nullptr ? gearsOf(v, c).GetCurrentGear() : 0;
        case V::Rpm: return c != nullptr ? static_cast<double>(engineOf(v, c).GetCurrentRPM()) : 0;
        case V::Speed: return units(v->body->body->GetRotation().InverseRotate(v->body->body->GetLinearVelocity()).GetX());
        case V::WheelsOnGround:
        {
            int n = 0;
            if (c != nullptr)
                for (const Wheel* w : c->GetWheels())
                    n += w->HasContact();
            return n;
        }
        case V::CastRadius: return p.p[V::CastRadius] < 0 ? -1 : units(p.p[V::CastRadius]);
        default:
            if (param >= 0 && param <= V::CastRadius)
                return static_cast<double>(p.p[param]);
            fail(e::Error::InvalidArgument, "%d is not a JoltVehicleParam", param);
            return 0;
    }
}
std::int32_t jolt_vehicle_set(double vehicle, std::int32_t param, double value)
{
    constexpr int bad = e::Error::InvalidArgument;
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return jolt_last_error_code();
    if (param < 0 || param > V::CastRadius)
        return fail(bad, "%d is not a JoltVehicleParam", param);
    JT_NUMBERS(bad, value);
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltVehicleParam"); };
    bool rebuild = false;
    float number = static_cast<float>(value);
    switch (param)
    {
        case V::User: v->props.edit().user = value; v->world->changed(); return succeed();
        case V::Enabled: v->props.edit().enabled = value != 0; break;
        case V::Gear:
            if (!range(-1, static_cast<double>(v->props->p[V::Gears])))
                return bad;
            prepareVehicle(v);
            if (v->props->car == nullptr)
                return fail(e::Error::NotSupported, "this vehicle has no wheels yet");
            gearsOf(v, v->props->car).Set(static_cast<int>(value), 1);
            return succeed();
        case V::Torque: case V::AntiRoll: case V::LeanStrength: case V::LeanDamping: if (!range(0, 1e12)) return bad; break;
        case V::MinRpm: case V::MaxRpm: case V::ShiftUpRpm: case V::ShiftDownRpm: if (!range(1, 1e6)) return bad; break;
        case V::EngineInertia: case V::ClutchStrength: case V::FirstGear: case V::LastGear: case V::ReverseGear: case V::FinalDrive: if (!range(1e-3, 1e6)) return bad; break;
        case V::Gears: if (!range(1, kGearsMost)) return bad; number = static_cast<float>(static_cast<int>(value)); break;
        case V::Automatic: number = value != 0; break;
        case V::LimitedSlip: if (!range(1, 1e6)) return bad; break;
        case V::MaxTilt: if (!range(0, 180)) return bad; break;
        case V::MaxLean: if (!range(0, 89)) return bad; rebuild = true; break;
        case V::CastRadius: number = value < 0 ? -1 : metres(value); rebuild = true; break;
        default: return fail(e::Error::NotSupported, "this JoltVehicleParam can only be read");
    }
    VehicleProps& p = v->props.edit();
    p.p[param] = number;
    if (rebuild)
        p.car = nullptr;
    else if (p.car != nullptr)
        applyVehicle(v);
    v->world->changed();
    v->world->bi().ActivateBody(v->body->id);
    return succeed();
}

static bool isLength(int param) { return param <= W::SuspensionMax; }
double jolt_vehicle_wheel_get(double vehicle, std::int32_t wheel, std::int32_t param)
{
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return 0;
    if (wheel < 0 || wheel >= static_cast<int>(v->props->wheels.size()) || param < 0 || param > W::GroundZ)
    {
        fail(e::Error::InvalidArgument, "no such wheel or JoltWheelParam");
        return 0;
    }
    prepareVehicle(v);
    const WheelProps& p = v->props->wheels[static_cast<std::size_t>(wheel)];
    if (param <= W::CasterAngle)
        return isLength(param) ? units(p.p[param]) : static_cast<double>(p.p[param]);
    const VehicleConstraint* c = v->props->car;
    if (c == nullptr)
        return 0;
    const Wheel* w = c->GetWheels()[static_cast<std::size_t>(wheel)];
    const WheelWV* rolling = tracks(v) ? nullptr : static_cast<const WheelWV*>(w);
    switch (param)
    {
        case W::OnGround: return w->HasContact();
        case W::GroundBody:
        {
            const Body* body = w->HasContact() ? v->world->system.GetBodyLockInterfaceNoLock().TryGetBody(w->GetContactBodyID()) : nullptr;
            return body != nullptr ? thingOfBody(*body)->handle : 0;
        }
        case W::Rotation: return static_cast<double>(degrees(w->GetRotationAngle()));
        case W::Steer: return static_cast<double>(degrees(w->GetSteerAngle()) * (v->world->pod.rightHanded != 0 ? -1.0f : 1.0f));
        case W::Suspension: return units(w->GetSuspensionLength());
        case W::Rpm: return static_cast<double>(w->GetAngularVelocity() * VehicleEngine::cAngularVelocityToRPM);
        case W::Slip: return rolling != nullptr && w->HasContact() ? static_cast<double>(rolling->mLongitudinalSlip) : 0;
        case W::SideSlip: return rolling != nullptr && w->HasContact() ? static_cast<double>(degrees(rolling->mLateralSlip)) : 0;
        default: return w->HasContact() ? units(Vec3(w->GetContactPosition())[static_cast<uint>(param - W::GroundX)]) : 0;
    }
}
std::int32_t jolt_vehicle_wheel_set(double vehicle, std::int32_t wheel, std::int32_t param, double value)
{
    constexpr int bad = e::Error::InvalidArgument;
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return jolt_last_error_code();
    const int n = static_cast<int>(v->props->wheels.size());
    if (wheel < -1 || wheel >= n || param < 0 || param > W::GroundZ)
        return fail(bad, "no such wheel or JoltWheelParam");
    JT_NUMBERS(bad, value);
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltWheelParam"); };
    bool rebuild = false;
    switch (param)
    {
        case W::X: case W::Y: case W::Z: case W::Drive: rebuild = tracks(v); if (param == W::Drive && !range(0, 1e6)) return bad; break;
        case W::Radius: case W::Width: if (!range(units(1e-3f), 1e9)) return bad; break;
        case W::SuspensionMin: case W::SuspensionMax: if (!range(0, 1e9)) return bad; break;
        case W::SuspensionFrequency: case W::Inertia: if (!range(1e-3, 1e6)) return bad; break;
        case W::SuspensionDamping: case W::Brake: case W::HandBrake: case W::Grip: case W::SideGrip: if (!range(0, 1e9)) return bad; break;
        case W::MaxSteer: case W::CasterAngle: if (!range(-89, 89)) return bad; break;
        case W::Slot: if (!range(-1, 1e7)) return bad; v->world->emptyWheels(v); break;
        default: return fail(e::Error::NotSupported, "this JoltWheelParam can only be read");
    }
    VehicleProps& p = v->props.edit();
    for (int i = wheel < 0 ? 0 : wheel; i < (wheel < 0 ? n : wheel + 1); i++)
        p.wheels[static_cast<std::size_t>(i)].p[param] = isLength(param) ? metres(value) : static_cast<float>(value);
    if (rebuild)
        p.car = nullptr;
    else if (p.car != nullptr)
        applyVehicle(v);
    v->world->changed();
    touchPicture(v->body.get());
    v->world->bi().ActivateBody(v->body->id);
    return succeed();
}

std::int32_t jolt_vehicle_drive(double vehicle, double forward, double right, double brake, double hand_brake)
{
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, forward, right, brake, hand_brake);
    const auto clamped = [](double x, double lo) { return static_cast<float>(std::min(std::max(x, lo), 1.0)); };
    v->input[0] = clamped(forward, -1);
    v->input[1] = clamped(right, -1);
    v->input[2] = clamped(brake, 0);
    v->input[3] = clamped(hand_brake, 0);
    if ((v->input[0] != 0 || (tracks(v) && v->input[1] != 0)) && !v->body->body->IsActive())
        v->world->bi().ActivateBody(v->body->id);
    return succeed();
}
std::int32_t jolt_vehicle_write_wheels(double vehicle, GMBuf buffer, std::int32_t offset)
{
    VehicleThing* v = vehicleOf(vehicle);
    if (v == nullptr)
        return 0;
    prepareVehicle(v);
    const std::size_t n = v->props->wheels.size();
    std::uint8_t* p = bytesAt(buffer, offset, n * 64);
    if (p == nullptr || n == 0)
        return 0;
    for (std::size_t i = 0; i < n; i++)
    {
        float m[16];
        wheelMatrix(v, static_cast<int>(i), m);
        std::memcpy(p + i * 64, m, 64);
    }
    webWritten(p, n * 64);
    return static_cast<int>(n);
}
