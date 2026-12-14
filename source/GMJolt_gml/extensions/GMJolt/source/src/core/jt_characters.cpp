// Characters: Jolt's CharacterVirtual moves them, and a kinematic body inside is what others collide with
#include "jt_core.h"

#include <Jolt/Physics/Collision/Shape/CapsuleShape.h>
#include <Jolt/Physics/Collision/Shape/RotatedTranslatedShape.h>
#include <Jolt/Physics/Collision/Shape/SphereShape.h>

#include <algorithm>
#include <cfloat>

namespace gmjolt
{
namespace
{
constexpr float kWall = 0.05f; // a contact whose normal leans up less than this is a wall or a ceiling

CharacterThing* characterFrom(const CharacterVirtual* who) { return reinterpret_cast<CharacterThing*>(static_cast<std::uintptr_t>(who->GetUserData())); }

class CharacterListener final : public CharacterContactListener
{
public:
    void OnAdjustBodyVelocity(const CharacterVirtual*, const Body& body, Vec3& linear, Vec3& angular) override
    {
        const BodyProps& p = *thingOfBody(body)->props; // conveyor belts and turntables
        linear += body.GetRotation() * p.surface;
        angular += body.GetRotation() * Vec3(0, 0, p.surfaceTurn);
    }
    void OnContactAdded(const CharacterVirtual* who, const CharacterContact& c, CharacterContactSettings& s) override { settings(who, c, s); }
    void OnContactPersisted(const CharacterVirtual* who, const CharacterContact& c, CharacterContactSettings& s) override { settings(who, c, s); }

private:
    static void settings(const CharacterVirtual* who, const CharacterContact& c, CharacterContactSettings& s)
    {
        s.mCanPushCharacter = c.mMotionTypeB != EMotionType::Dynamic || characterFrom(who)->props->pushable;
    }
};
CharacterListener gListener;

// What a character collides with: as its body, but not its body
class CharacterFilter final : public BodyFilter
{
public:
    explicit CharacterFilter(const CharacterThing* c) : mBody(c->inner->body) {}
    bool ShouldCollide(const BodyID& id) const override { return id != mBody->GetID(); }
    bool ShouldCollideLocked(const Body& body) const override { return !body.IsSensor() && mBody->GetCollisionGroup().CanCollide(body.GetCollisionGroup()); }

private:
    const Body* mBody;
};
struct Filters
{
    explicit Filters(const CharacterThing* c)
        : layer(layerOf(*c->inner->props)), broad(c->world->system.GetDefaultBroadPhaseLayerFilter(layer)), object(c->world->system.GetDefaultLayerFilter(layer)), body(c)
    {
    }
    ObjectLayer layer;
    DefaultBroadPhaseLayerFilter broad;
    DefaultObjectLayerFilter object;
    CharacterFilter body;
    ShapeFilter shape;
};

RefConst<Shape> capsuleFor(float height, float radius) // its origin is at the feet
{
    const float half = height * 0.5f - radius;
    const Shape* inner = half <= 1e-3f * radius ? static_cast<Shape*>(new SphereShape(radius)) : static_cast<Shape*>(new CapsuleShape(half, radius));
    const float r = 0.70710678f;
    return new RotatedTranslatedShape(Vec3(0, 0, height * 0.5f), Quat(r, 0, 0, r), inner);
}
Vec3 level(Vec3Arg v, Vec3Arg up) { return v - up * v.Dot(up); }

void moveInner(CharacterThing* c)
{
    const CharacterVirtual* who = c->who;
    c->inner->body->IsInBroadPhase() ? c->world->bi().SetPositionAndRotation(c->inner->id, who->GetPosition() + who->GetCharacterPadding() * who->GetUp(), who->GetRotation(), EActivation::DontActivate)
                                     : c->inner->body->SetPositionAndRotationInternal(who->GetPosition() + who->GetCharacterPadding() * who->GetUp(), who->GetRotation());
}
void orient(CharacterThing* c, Vec3Arg up)
{
    c->who->SetUp(up);
    c->who->SetRotation(turnFromTo(Vec3::sAxisZ(), up));
}
void trackCharacter(CharacterThing* c)
{
    c->idle = 0;
    c->tracked = true;
    touchPicture(c);
}
bool grounded(const CharacterThing* c) // it stands, and is not just leaving
{
    const CharacterVirtual* who = c->who;
    return who->GetGroundState() == CharacterBase::EGroundState::OnGround && (who->GetLinearVelocity() - who->GetGroundVelocity()).Dot(who->GetUp()) < 0.1f;
}
bool canJump(const CharacterThing* c, bool ground) { return !c->props->fly && (ground || (c->run.jumped == 0 && c->run.airTime <= c->props->coyote) || c->run.jumpsLeft > 0); }

void stepCharacter(CharacterThing* c, float seconds)
{
    World* w = c->world;
    CharacterVirtual* who = c->who;
    CharacterRun& r = c->run;
    const CharacterProps& p = *c->props;
    const Vec3 up = w->up();
    if (!up.IsClose(who->GetUp(), 1e-10f))
        orient(c, up);
    r.prevPos = Vec3(who->GetPosition());
    r.prevAngle = r.angle;

    who->UpdateGroundVelocity();
    const bool ground = !p.fly && grounded(c);
    const Vec3 gravity = w->system.GetGravity() * (p.fly ? 0.0f : p.gravityScale), old = who->GetLinearVelocity();
    Vec3 velocity;
    if (p.fly)
    {
        r.base = Vec3::sZero();
        r.airTime = 0;
        const Vec3 change = r.want - old;
        const float most = p.acceleration * seconds, length = change.Length();
        velocity = p.acceleration <= 0 || length <= most ? r.want : old + change * (most / length);
    }
    else
    {
        float rise = old.Dot(up);
        if (ground)
        {
            const Vec3 under = who->GetGroundVelocity();
            r.base = level(under, up);
            rise = under.Dot(up);
            r.airTime = 0;
            r.jumpsLeft = p.jumps;
            r.jumped = 0;
            if (const Body* body = w->system.GetBodyLockInterfaceNoLock().TryGetBody(who->GetGroundBodyID())) // the ground turns it
                r.angle -= degrees((body->GetAngularVelocity().Dot(up) + (body->GetRotation() * Vec3(0, 0, thingOfBody(*body)->props->surfaceTurn)).Dot(up)) * seconds);
        }
        else
            r.airTime += seconds;
        // Its speed over the ground goes towards the one it wants
        const Vec3 want = level(r.want, up);
        Vec3 over = level(old, up) - r.base;
        const float acceleration = ground ? p.acceleration : p.airAcceleration, most = acceleration * seconds;
        const Vec3 change = want - over;
        const float length = change.Length();
        over = acceleration <= 0 || length <= most ? want : over + change * (most / length);
        if (r.jumpAsked > 0)
        {
            if (canJump(c, ground))
            {
                if (!ground && (r.jumped != 0 || r.airTime > p.coyote))
                    r.jumpsLeft--;
                rise = std::max(ground ? rise : 0.0f, 0.0f) + p.jumpSpeed;
                r.jumped = 1;
                r.jumpAsked = 0;
                r.jumping = 1;
            }
            else
                r.jumpAsked = std::max(0.0f, r.jumpAsked - seconds);
        }
        velocity = r.base + over + up * rise + gravity * seconds;
        const float fall = velocity.Dot(up);
        if (fall < -p.maxFall)
            velocity -= up * (fall + p.maxFall);
        if (fall <= 0)
            r.jumping = 0;
        if (who->GetGroundState() == CharacterBase::EGroundState::OnSteepGround)
            velocity = who->CancelVelocityTowardsSteepSlopes(velocity);
    }
    who->SetLinearVelocity(velocity);

    const Filters f(c);
    CharacterVirtual::ExtendedUpdateSettings s;
    s.mStickToFloorStepDown = p.fly ? Vec3::sZero() : -up * p.stick;
    s.mWalkStairsStepUp = p.fly ? Vec3::sZero() : up * p.stepHeight;
    who->ExtendedUpdate(seconds, gravity, s, f.broad, f.object, f.body, f.shape, *scratch());

    // Walls and ceilings take the speed towards them away: Jolt leaves that to us
    for (const CharacterContact& contact : who->GetActiveContacts())
    {
        if (!contact.mHadCollision || contact.mWasDiscarded)
            continue;
        const float lean = contact.mContactNormal.Dot(up);
        if (lean > kWall && !p.fly)
            continue;
        const Vec3 n = p.fly || lean < -0.5f ? contact.mContactNormal : level(contact.mContactNormal, up).NormalizedOr(Vec3::sZero());
        const float into = (velocity - contact.mLinearVelocity).Dot(n);
        if (into < 0)
            velocity -= n * into;
    }
    const Vec3 moved = Vec3(who->GetPosition()) - r.prevPos;
    const float fall = velocity.Dot(up), real = moved.Dot(up) / seconds;
    if (!p.fly && fall < -1 && std::abs(real) < -0.02f * fall) // stuck between steep slopes: it does not fall faster and faster
        velocity -= up * (fall - real);
    who->SetLinearVelocity(velocity);

    moveInner(c);
    if (moved.LengthSq() > 1e-12f || r.angle != r.prevAngle)
        trackCharacter(c);
    else if (c->tracked && ++c->idle > 2)
        c->tracked = false;
}
} // namespace

void stepCharacters(World* w, float seconds)
{
    for (CharacterThing* c : w->characters)
        if (c->props->enabled)
            stepCharacter(c, seconds);
}

void characterPlace(const CharacterThing* c, Vec3& pos, Quat& rot)
{
    const float alpha = c->world->pod.alpha;
    const CharacterRun& r = c->run;
    pos = Vec3(c->who->GetPosition());
    float angle = r.angle;
    if (c->tracked && alpha < 1)
    {
        pos = r.prevPos + (pos - r.prevPos) * alpha;
        angle = r.prevAngle + (angle - r.prevAngle) * alpha;
    }
    rot = c->who->GetRotation() * fromAngles(0, 0, static_cast<double>(angle));
}

// Brings Jolt's character to the settings. The shape is as it is: there was room for it
void applyCharacter(CharacterThing* c, const CharacterProps* old)
{
    const CharacterProps& p = *c->props;
    CharacterVirtual* who = c->who;
    who->SetMaxSlopeAngle(radians(static_cast<double>(p.maxSlope)));
    who->SetMass(p.mass);
    who->SetMaxStrength(p.strength);
    if (old != nullptr && (old->height != p.height || old->radius != p.radius))
    {
        const Filters f(c);
        who->SetShape(c->inner->props->shape, FLT_MAX, f.broad, f.object, f.body, f.shape, *scratch());
    }
    touchPicture(c);
}

void destroyCharacter(CharacterThing* c)
{
    World* w = c->world;
    const ThingRef keep = refOf(c);
    destroyBody(c->inner.get());
    w->forget(c);
}

void saveCharacter(const CharacterThing* c, StateRecorder& s)
{
    const CharacterRun& r = c->run;
    c->who->SaveState(s);
    s.Write(c->who->GetUp());
    s.Write(r.want);
    s.Write(r.base);
    s.Write(r.prevPos);
    for (const float f : {r.angle, r.prevAngle, r.airTime, r.jumpAsked})
        s.Write(f);
    for (const std::int32_t i : {r.jumpsLeft, r.jumped, r.jumping, static_cast<std::int32_t>(c->idle), static_cast<std::int32_t>(c->tracked)})
        s.Write(i);
}
void restoreCharacter(CharacterThing* c, StateRecorder& s)
{
    CharacterRun& r = c->run;
    Vec3 up;
    c->who->RestoreState(s);
    s.Read(up);
    c->who->SetUp(up);
    s.Read(r.want);
    s.Read(r.base);
    s.Read(r.prevPos);
    for (float* f : {&r.angle, &r.prevAngle, &r.airTime, &r.jumpAsked})
        s.Read(*f);
    std::int32_t idle = 0, tracked = 0;
    for (std::int32_t* i : {&r.jumpsLeft, &r.jumped, &r.jumping, &idle, &tracked})
        s.Read(*i);
    c->idle = idle;
    c->tracked = tracked != 0;
    touchPicture(c);
}
} // namespace gmjolt

using namespace gmjolt;

double jolt_character_create(double world, const gm_structs::JoltCharacterDef& def)
{
    World* w = worldOf(world);
    if (w == nullptr)
        return 0;
    for (const std::optional<double>* v : {&def.x, &def.y, &def.z, &def.height, &def.radius, &def.user, &def.slot, &def.layer, &def.mask, &def.group, &def.max_slope, &def.step_height, &def.mass, &def.strength, &def.jump_speed,
                                           &def.acceleration, &def.air_acceleration, &def.gravity_scale, &def.jumps})
        if (v->has_value() && !isNumber(**v))
        {
            fail(e::Error::InvalidArgument, "a field of the JoltCharacterDef is not a number");
            return 0;
        }
    const auto length = [](const std::optional<double>& v, float other) { return v ? metres(*v) : other; };
    const auto plain = [](const std::optional<double>& v, float other) { return v ? static_cast<float>(*v) : other; };
    CharacterProps p;
    p.user = def.user.value_or(0);
    p.slot = static_cast<int>(std::min(std::max(def.slot.value_or(-1), -1.0), 1e8));
    p.height = length(def.height, p.height);
    p.radius = length(def.radius, p.radius);
    p.maxSlope = plain(def.max_slope, p.maxSlope);
    p.stepHeight = length(def.step_height, p.stepHeight);
    p.mass = plain(def.mass, p.mass);
    p.strength = def.strength ? metres(*def.strength) : p.strength;
    p.jumpSpeed = length(def.jump_speed, p.jumpSpeed);
    p.acceleration = length(def.acceleration, p.acceleration);
    p.airAcceleration = length(def.air_acceleration, p.airAcceleration);
    p.gravityScale = plain(def.gravity_scale, p.gravityScale);
    p.jumps = static_cast<int>(std::min(std::max(def.jumps.value_or(0), 0.0), 1000.0));
    if (!(p.radius >= 1e-3f) || p.height < 2 * p.radius * 0.999f)
    {
        fail(e::Error::InvalidArgument, "radius must be more than 0 and height at least 2 * radius");
        return 0;
    }
    if (!inRange(static_cast<double>(p.maxSlope), 0, 180, "max_slope") || !inRange(static_cast<double>(p.stepHeight), 0, 1e9, "step_height") || !inRange(static_cast<double>(p.mass), 1e-6, 1e12, "mass") ||
        !inRange(static_cast<double>(p.strength), 0, 1e12, "strength"))
        return 0;
    const Vec3 up = w->up(), feet = metres(def.x.value_or(0), def.y.value_or(0), def.z.value_or(0));
    const Quat rot = turnFromTo(Vec3::sAxisZ(), up);

    BodyProps b;
    b.shape = capsuleFor(p.height, p.radius);
    b.type = e::Body::Kinematic;
    b.user = p.user;
    b.layer = bits30(def.layer.value_or(1));
    b.mask = bits30(def.mask.value_or(-1));
    b.group = static_cast<std::uint32_t>(std::min(std::max(def.group.value_or(0), 0.0), 4e9));
    b.allowSleep = false;
    auto c = std::make_shared<CharacterThing>();
    c->props.edit() = p;
    c->inner = makeBody(w, b, feet, rot, true);
    if (c->inner == nullptr)
        return 0;

    CharacterVirtualSettings s;
    s.mID = CharacterID(c->inner->seq);
    s.mShape = b.shape;
    s.mUp = up;
    s.mSupportingVolume = Plane(Vec3::sAxisZ(), -p.radius); // only what touches the lower ball holds it
    s.mMaxSlopeAngle = radians(static_cast<double>(p.maxSlope));
    s.mMass = p.mass;
    s.mMaxStrength = p.strength;
    s.mCharacterPadding = std::min(0.02f, p.radius * 0.1f);
    s.mPredictiveContactDistance = std::min(0.1f, p.radius * 0.5f);
    s.mEnhancedInternalEdgeRemoval = true; // it does not stumble over the edges of flat ground
    c->who = new CharacterVirtual(&s, feet, rot, static_cast<uint64>(reinterpret_cast<std::uintptr_t>(c.get())), &w->system);
    c->who->SetListener(&gListener);
    c->run.prevPos = feet;
    c->run.jumpsLeft = p.jumps;
    c->run.airTime = 1e3f; // it has not stood yet
    w->add(c);
    c->inner->owner = c->handle;
    moveInner(c.get());
    touchPicture(c.get());
    const Filters f(c.get());
    c->who->RefreshContacts(f.broad, f.object, f.body, f.shape, *scratch());
    return c->handle;
}
std::int32_t jolt_character_destroy(double character)
{
    CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return jolt_last_error_code();
    destroyCharacter(c);
    return succeed();
}

std::int32_t jolt_character_move(double character, double x, double y, double z)
{
    CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    c->run.want = metres(x, y, z);
    return succeed();
}
bool jolt_character_jump(double character)
{
    CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return false;
    c->run.jumpAsked = std::max(c->props->jumpBuffer, 1e-6f);
    return c->props->enabled && canJump(c, grounded(c));
}
std::int32_t jolt_character_cut_jump(double character, double factor)
{
    CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return jolt_last_error_code();
    if (!inRange(factor, 0, 1, "factor"))
        return e::Error::InvalidArgument;
    c->run.jumpAsked = 0;
    const Vec3 up = c->who->GetUp(), v = c->who->GetLinearVelocity();
    const float rise = v.Dot(up);
    if (c->run.jumping != 0 && rise > 0)
        c->who->SetLinearVelocity(v - up * (rise * (1 - static_cast<float>(factor))));
    c->run.jumping = 0;
    return succeed();
}
std::int32_t jolt_character_push(double character, double x, double y, double z)
{
    CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    c->who->SetLinearVelocity(c->who->GetLinearVelocity() + metres(x, y, z));
    return succeed();
}
static void teleport(CharacterThing* c, Vec3Arg pos)
{
    c->who->SetPosition(pos);
    c->run.prevPos = pos;
    c->run.prevAngle = c->run.angle;
    moveInner(c);
    touchPicture(c);
    const Filters f(c);
    c->who->RefreshContacts(f.broad, f.object, f.body, f.shape, *scratch());
}
std::int32_t jolt_character_teleport(double character, double x, double y, double z)
{
    CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    c->who->SetLinearVelocity(Vec3::sZero());
    c->run.base = Vec3::sZero();
    teleport(c, metres(x, y, z));
    return succeed();
}

double jolt_character_get(double character, std::int32_t param)
{
    const CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return 0;
    const CharacterProps& p = *c->props;
    const BodyProps& b = *c->inner->props;
    const CharacterVirtual* who = c->who;
    const Vec3 v = who->GetLinearVelocity(), n = who->GetGroundNormal();
    switch (param)
    {
        case e::CharacterParam::X:
        case e::CharacterParam::Y:
        case e::CharacterParam::Z:
        {
            Vec3 pos;
            Quat rot;
            characterPlace(c, pos, rot);
            return units(pos[static_cast<uint>(param - e::CharacterParam::X)]);
        }
        case e::CharacterParam::VelocityX: return units(v.GetX());
        case e::CharacterParam::VelocityY: return units(v.GetY());
        case e::CharacterParam::VelocityZ: return units(v.GetZ());
        case e::CharacterParam::Speed: return units(p.fly ? v.Length() : level(v - c->run.base, who->GetUp()).Length());
        case e::CharacterParam::Ground:
            switch (who->GetGroundState())
            {
                case CharacterBase::EGroundState::OnGround: return e::Ground::Standing;
                case CharacterBase::EGroundState::OnSteepGround: return e::Ground::Sliding;
                case CharacterBase::EGroundState::NotSupported: return e::Ground::Touching;
                default: return e::Ground::Air;
            }
        case e::CharacterParam::GroundNormalX: return static_cast<double>(n.GetX());
        case e::CharacterParam::GroundNormalY: return static_cast<double>(n.GetY());
        case e::CharacterParam::GroundNormalZ: return static_cast<double>(n.GetZ());
        case e::CharacterParam::GroundBody:
        {
            const Body* body = who->GetGroundState() == CharacterBase::EGroundState::InAir ? nullptr : c->world->system.GetBodyLockInterfaceNoLock().TryGetBody(who->GetGroundBodyID());
            return body != nullptr ? thingOfBody(*body)->handle : 0;
        }
        case e::CharacterParam::AirTime: return static_cast<double>(c->run.airTime);
        case e::CharacterParam::Height: return units(p.height);
        case e::CharacterParam::Radius: return units(p.radius);
        case e::CharacterParam::User: return p.user;
        case e::CharacterParam::Slot: return p.slot;
        case e::CharacterParam::World: return c->world->handle;
        case e::CharacterParam::Body: return c->inner->handle;
        case e::CharacterParam::Layer: return b.layer;
        case e::CharacterParam::Mask: return b.mask;
        case e::CharacterParam::Group: return b.group;
        case e::CharacterParam::Events: return b.events;
        case e::CharacterParam::Enabled: return p.enabled;
        case e::CharacterParam::MaxSlope: return static_cast<double>(p.maxSlope);
        case e::CharacterParam::StepHeight: return units(p.stepHeight);
        case e::CharacterParam::StickDistance: return units(p.stick);
        case e::CharacterParam::Mass: return static_cast<double>(p.mass);
        case e::CharacterParam::Strength: return units(p.strength);
        case e::CharacterParam::GravityScale: return static_cast<double>(p.gravityScale);
        case e::CharacterParam::Acceleration: return units(p.acceleration);
        case e::CharacterParam::AirAcceleration: return units(p.airAcceleration);
        case e::CharacterParam::JumpSpeed: return units(p.jumpSpeed);
        case e::CharacterParam::CoyoteTime: return static_cast<double>(p.coyote);
        case e::CharacterParam::JumpBuffer: return static_cast<double>(p.jumpBuffer);
        case e::CharacterParam::Jumps: return p.jumps;
        case e::CharacterParam::MaxFallSpeed: return units(p.maxFall);
        case e::CharacterParam::Angle: return static_cast<double>(c->run.angle);
        case e::CharacterParam::Pushable: return p.pushable;
        case e::CharacterParam::Fly: return p.fly;
        default: fail(e::Error::InvalidArgument, "%d is not a JoltCharacterParam", param); return 0;
    }
}

static int setCharacter(CharacterThing* c, int param, double value)
{
    constexpr int bad = e::Error::InvalidArgument;
    if (param < 0 || param > e::CharacterParam::Fly)
        return fail(bad, "%d is not a JoltCharacterParam", param);
    if (!isNumber(value) && param != e::CharacterParam::User)
        return fail(bad, "this value is not a number");
    const auto range = [&](double lo, double hi) { return inRange(value, lo, hi, "this JoltCharacterParam"); };
    World* w = c->world;
    switch (param) // what is a state
    {
        case e::CharacterParam::X:
        case e::CharacterParam::Y:
        case e::CharacterParam::Z:
        {
            Vec3 pos = Vec3(c->who->GetPosition());
            pos.SetComponent(static_cast<uint32>(param - e::CharacterParam::X), metres(value));
            teleport(c, pos);
            return succeed();
        }
        case e::CharacterParam::VelocityX:
        case e::CharacterParam::VelocityY:
        case e::CharacterParam::VelocityZ:
        {
            Vec3 v = c->who->GetLinearVelocity();
            v.SetComponent(static_cast<uint32>(param - e::CharacterParam::VelocityX), metres(value));
            c->who->SetLinearVelocity(v);
            return succeed();
        }
        case e::CharacterParam::Angle:
            c->run.angle = c->run.prevAngle = static_cast<float>(value);
            touchPicture(c);
            return succeed();
        default: break;
    }
    // What its body has
    if (param == e::CharacterParam::Layer || param == e::CharacterParam::Mask || param == e::CharacterParam::Group || param == e::CharacterParam::Events || param == e::CharacterParam::User || param == e::CharacterParam::Enabled)
    {
        if ((param == e::CharacterParam::Group && !range(0, 4e9)) || (param == e::CharacterParam::Events && !range(0, 3)))
            return bad;
        const std::shared_ptr<BodyProps> before = c->inner->props.p;
        BodyProps& b = c->inner->props.edit();
        switch (param)
        {
            case e::CharacterParam::Layer: b.layer = bits30(value); break;
            case e::CharacterParam::Mask: b.mask = bits30(value); break;
            case e::CharacterParam::Group: b.group = static_cast<std::uint32_t>(value); break;
            case e::CharacterParam::Events: b.events = static_cast<int>(value); break;
            case e::CharacterParam::User: b.user = c->props.edit().user = value; break;
            default: b.enabled = c->props.edit().enabled = value != 0; break;
        }
        if (param == e::CharacterParam::Enabled && before->enabled && !b.enabled)
            wakeAround(c->inner.get());
        applyBody(c->inner.get(), *before, b);
        if (b.enabled && c->inner->body->IsInBroadPhase())
            w->bi().ActivateBody(c->inner->id);
        touchPicture(c);
        w->changed();
        return succeed();
    }
    const CharacterProps old = *c->props;
    CharacterProps p = old;
    switch (param)
    {
        case e::CharacterParam::Height:
        {
            if (!range(units(2 * p.radius) * 0.999, 1e9))
                return bad;
            p.height = std::max(metres(value), 2 * p.radius);
            if (p.height == old.height)
                return succeed();
            const RefConst<Shape> shape = capsuleFor(p.height, p.radius);
            const Filters f(c);
            if (!c->who->SetShape(shape, p.height < old.height ? FLT_MAX : 1.5f * w->system.GetPhysicsSettings().mPenetrationSlop, f.broad, f.object, f.body, f.shape, *scratch()))
                return fail(e::Error::NoRoom, "there is no room to stand up");
            const std::shared_ptr<BodyProps> before = c->inner->props.p;
            BodyProps& b = c->inner->props.edit();
            b.shape = shape;
            applyBody(c->inner.get(), *before, b);
            break;
        }
        case e::CharacterParam::Slot: if (!range(-1, 1e8)) return bad; w->empty(p.slot); p.slot = static_cast<int>(value); break;
        case e::CharacterParam::MaxSlope: if (!range(0, 180)) return bad; p.maxSlope = static_cast<float>(value); break;
        case e::CharacterParam::StepHeight: if (!range(0, 1e9)) return bad; p.stepHeight = metres(value); break;
        case e::CharacterParam::StickDistance: if (!range(0, 1e9)) return bad; p.stick = metres(value); break;
        case e::CharacterParam::Mass: if (!range(1e-6, 1e12)) return bad; p.mass = static_cast<float>(value); break;
        case e::CharacterParam::Strength: if (!range(0, 1e12)) return bad; p.strength = metres(value); break;
        case e::CharacterParam::GravityScale: p.gravityScale = static_cast<float>(value); break;
        case e::CharacterParam::Acceleration: if (!range(0, 1e12)) return bad; p.acceleration = metres(value); break;
        case e::CharacterParam::AirAcceleration: if (!range(0, 1e12)) return bad; p.airAcceleration = metres(value); break;
        case e::CharacterParam::JumpSpeed: if (!range(0, 1e9)) return bad; p.jumpSpeed = metres(value); break;
        case e::CharacterParam::CoyoteTime: if (!range(0, 100)) return bad; p.coyote = static_cast<float>(value); break;
        case e::CharacterParam::JumpBuffer: if (!range(0, 100)) return bad; p.jumpBuffer = static_cast<float>(value); break;
        case e::CharacterParam::Jumps: if (!range(0, 1000)) return bad; p.jumps = static_cast<int>(value); break;
        case e::CharacterParam::MaxFallSpeed: if (!range(0, 1e9)) return bad; p.maxFall = metres(value); break;
        case e::CharacterParam::Pushable: p.pushable = value != 0; break;
        case e::CharacterParam::Fly: p.fly = value != 0; break;
        default: return fail(e::Error::NotSupported, "this JoltCharacterParam can only be read");
    }
    c->props.edit() = p;
    applyCharacter(c, nullptr);
    w->changed();
    return succeed();
}
std::int32_t jolt_character_set(double character, std::int32_t param, double value)
{
    CharacterThing* c = characterOf(character);
    return c == nullptr ? jolt_last_error_code() : setCharacter(c, param, value);
}
std::optional<gm_structs::JoltVec3> jolt_character_get_position(double character)
{
    const CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return std::nullopt;
    Vec3 pos;
    Quat rot;
    characterPlace(c, pos, rot);
    return vecOut(pos * gUnits);
}
std::int32_t jolt_character_read_contacts(double character, GMBuf buffer, std::int32_t offset)
{
    const CharacterThing* c = characterOf(character);
    if (c == nullptr)
        return 0;
    std::vector<Hit> hits;
    const BodyLockInterface& bodies = c->world->system.GetBodyLockInterfaceNoLock();
    for (const CharacterContact& contact : c->who->GetActiveContacts())
    {
        if (contact.mIsSensorB || contact.mWasDiscarded || bodies.TryGetBody(contact.mBodyB) == nullptr)
            continue;
        Hit h;
        h.body = contact.mBodyB;
        h.sub = contact.mSubShapeIDB;
        h.distance = contact.mDistance;
        h.point = Vec3(contact.mPosition);
        h.normal = contact.mSurfaceNormal;
        hits.push_back(h);
    }
    std::uint8_t* p = bytesAt(buffer, offset, hits.size() * kHitBytes);
    if (p == nullptr || hits.empty())
        return 0;
    Writer out{p};
    for (const Hit& h : hits)
        writeHit(out, c->world, h);
    webWritten(p, hits.size() * kHitBytes);
    return static_cast<int>(hits.size());
}
