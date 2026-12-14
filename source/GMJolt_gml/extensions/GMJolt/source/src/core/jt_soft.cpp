// Soft bodies: cloth, balloons, jelly
#include "jt_core.h"

#include <Jolt/Physics/SoftBody/SoftBodyCreationSettings.h>
#include <Jolt/Physics/SoftBody/SoftBodyMotionProperties.h>

#include <algorithm>
#include <cfloat>

namespace gmjolt
{
namespace
{
namespace S = e::SoftParam;
enum { Cloth = 0, Ball = 1, Cube = 2, Mesh = 3 };

using Settings = SoftBodySharedSettings;

std::shared_ptr<SoftDefThing> newDef(int kind2)
{
    auto d = std::make_shared<SoftDefThing>();
    d->kind2 = kind2;
    d->settings = new Settings();
    d->p[S::Stretch] = d->p[S::Shear] = 1e-5f;
    d->p[S::Bend] = d->p[S::KeepVolume] = 1e-4f;
    d->p[S::LongRange] = 1;
    return d;
}
void addVertex(SoftDefThing* d, Vec3Arg p)
{
    Settings::Vertex v;
    p.StoreFloat3(&v.mPosition);
    d->settings->mVertices.push_back(v);
}
// A point of the description by the number the game knows it by; -1 + fail
int pointOf(const SoftDefThing* d, int vertex)
{
    const int n = static_cast<int>(d->source.empty() ? d->settings->mVertices.size() : d->source.size());
    if (vertex < 0 || vertex >= n)
    {
        fail(e::Error::InvalidArgument, "there is no vertex %d: 0 to %d", vertex, n - 1);
        return -1;
    }
    return d->source.empty() ? vertex : static_cast<int>(d->source[static_cast<std::size_t>(vertex)]);
}
SoftDefThing* freshDef(double def)
{
    SoftDefThing* d = softDefOf(def);
    if (d != nullptr && d->used)
    {
        fail(e::Error::Busy, "a body was made from this description: change it before");
        return nullptr;
    }
    return d;
}
BodyThing* softBody(double handle)
{
    BodyThing* b = bodyOf(handle);
    if (b != nullptr && !b->isSoft())
    {
        fail(e::Error::WrongKind, "this is not a soft body");
        return nullptr;
    }
    return b;
}
SoftBodyMotionProperties* motionOf(const BodyThing* b) { return static_cast<SoftBodyMotionProperties*>(b->body->GetMotionProperties()); }
// Where its points are shown, between two steps. In metres, in the world
struct Shown
{
    explicit Shown(const BodyThing* b) : rot(b->body->GetRotation()), center(b->body->GetCenterOfMassPosition()), back(b->tracked ? (1 - b->world->pod.alpha) / b->world->pod.rate : 0.0f) {}
    Vec3 operator()(const SoftBodyVertex& v) const { return center + rot * (v.mPosition - v.mVelocity * back); }
    Quat rot;
    Vec3 center;
    float back;
};
} // namespace

void buildSoft(SoftDefThing* d)
{
    if (d->used)
        return;
    d->used = true;
    Settings& s = *d->settings;
    if (d->kind2 == Cube)
    {
        for (Settings::Edge& edge : s.mEdgeConstraints)
            edge.mCompliance = d->p[S::Stretch];
        for (Settings::Volume& volume : s.mVolumeConstraints)
            volume.mCompliance = d->p[S::KeepVolume];
        // Jolt's cube has edges along x, y and z only: nothing keeps them square, and it leans over until it lies flat. So every
        // side of every cell gets both diagonals
        const int n = d->cells;
        const auto at = [n](int x, int y, int z) { return static_cast<uint32>(x + (n + 1) * (y + (n + 1) * z)); };
        const auto diagonal = [&](uint32 a, uint32 b) { s.mEdgeConstraints.push_back(Settings::Edge(a, b, d->p[S::Shear])); };
        for (int i = 0; i <= n; i++)
            for (int j = 0; j < n; j++)
                for (int k = 0; k < n; k++)
                {
                    diagonal(at(i, j, k), at(i, j + 1, k + 1));
                    diagonal(at(i, j + 1, k), at(i, j, k + 1));
                    diagonal(at(j, i, k), at(j + 1, i, k + 1));
                    diagonal(at(j + 1, i, k), at(j, i, k + 1));
                    diagonal(at(j, k, i), at(j + 1, k + 1, i));
                    diagonal(at(j + 1, k, i), at(j, k + 1, i));
                }
        s.CalculateEdgeLengths();
        s.Optimize();
        return;
    }
    bool pinned = false;
    for (const Settings::Vertex& v : s.mVertices)
        pinned |= v.mInvMass == 0;
    const Settings::VertexAttributes a(d->p[S::Stretch], d->p[S::Shear], std::max(d->p[S::Bend], 0.0f), pinned && d->kind2 != Ball && d->p[S::LongRange] != 0 ? Settings::ELRAType::EuclideanDistance : Settings::ELRAType::None, 1.0f);
    s.CreateConstraints(&a, 1, d->p[S::Bend] < 0 ? Settings::EBendType::None : Settings::EBendType::Distance);
    s.Optimize();
}
} // namespace gmjolt

using namespace gmjolt;

// ---------------------------------------------------------------------------------------------------------------- descriptions
double jolt_soft_def_create_cloth(std::int32_t columns, std::int32_t rows, double cell)
{
    succeed();
    if (!start() || !inRange(columns, 2, 512, "columns") || !inRange(rows, 2, 512, "rows") || !inRange(cell, 1e-4 * static_cast<double>(gUnits), 1e9, "cell"))
        return 0;
    auto d = newDef(Cloth);
    const float c = metres(cell), x0 = -0.5f * c * static_cast<float>(columns - 1), y0 = -0.5f * c * static_cast<float>(rows - 1);
    for (int r = 0; r < rows; r++)
        for (int i = 0; i < columns; i++)
        {
            addVertex(d.get(), Vec3(x0 + c * static_cast<float>(i), y0 + c * static_cast<float>(r), 0));
            d->u.push_back(static_cast<float>(i) / static_cast<float>(columns - 1));
            d->v.push_back(static_cast<float>(r) / static_cast<float>(rows - 1));
        }
    for (int r = 0; r + 1 < rows; r++)
        for (int i = 0; i + 1 < columns; i++)
        {
            const uint32 a = static_cast<uint32>(r * columns + i), b = a + 1, e = a + static_cast<uint32>(columns), f = e + 1;
            d->settings->AddFace(Settings::Face(a, b, f));
            d->settings->AddFace(Settings::Face(a, f, e));
        }
    return addGlobal(d);
}
double jolt_soft_def_create_ball(double radius, std::int32_t detail)
{
    succeed();
    if (!start() || !inRange(radius, 1e-3 * static_cast<double>(gUnits), 1e9, "radius") || !inRange(detail, 1, 4, "detail"))
        return 0;
    // An icosahedron whose triangles are cut into four, detail times
    const float g = 0.5f * (1.0f + std::sqrt(5.0f));
    std::vector<Vec3> points;
    const float ico[12][3] = {{-1, g, 0}, {1, g, 0}, {-1, -g, 0}, {1, -g, 0}, {0, -1, g}, {0, 1, g}, {0, -1, -g}, {0, 1, -g}, {g, 0, -1}, {g, 0, 1}, {-g, 0, -1}, {-g, 0, 1}};
    for (const auto& p : ico)
        points.push_back(Vec3(p[0], p[1], p[2]).Normalized());
    std::vector<uint32> t = {0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1};
    for (int k = 0; k < detail; k++)
    {
        std::unordered_map<std::uint64_t, uint32> middles;
        const auto middle = [&](uint32 a, uint32 b) {
            const auto put = middles.emplace(pairKey(a, b), static_cast<uint32>(points.size()));
            if (put.second)
                points.push_back((points[a] + points[b]).Normalized());
            return put.first->second;
        };
        std::vector<uint32> finer;
        finer.reserve(t.size() * 4);
        for (std::size_t i = 0; i < t.size(); i += 3)
        {
            const uint32 a = t[i], b = t[i + 1], c = t[i + 2];
            const uint32 ab = middle(a, b);
            const uint32 bc = middle(b, c);
            const uint32 ca = middle(c, a);
            finer.insert(finer.end(), {a, ab, ca, b, bc, ab, c, ca, bc, ab, bc, ca});
        }
        t.swap(finer);
    }
    auto d = newDef(Ball);
    for (const Vec3& p : points)
        addVertex(d.get(), p * metres(radius));
    for (std::size_t i = 0; i < t.size(); i += 3)
        d->settings->AddFace(Settings::Face(t[i], t[i + 1], t[i + 2]));
    return addGlobal(d);
}
double jolt_soft_def_create_cube(double width, std::int32_t cells)
{
    succeed();
    if (!start() || !inRange(width, 1e-3 * static_cast<double>(gUnits), 1e9, "width") || !inRange(cells, 1, 12, "cells"))
        return 0;
    auto d = newDef(Cube);
    d->cells = cells;
    d->settings = Settings::sCreateCube(static_cast<uint>(cells + 1), metres(width) / static_cast<float>(cells));
    return addGlobal(d);
}
double jolt_soft_def_create_mesh(GMBuf vertices, std::int32_t offset, std::int32_t stride, std::int32_t vertex_count, GMBuf indices, std::int32_t index_offset, std::int32_t index_count, std::int32_t index_type)
{
    succeed();
    if (!start())
        return 0;
    Array<Vec3> points;
    std::vector<std::uint32_t> index;
    if (!readPoints(vertices, offset, stride, vertex_count, 3, points) || !readIndices(indices, index_offset, index_count, index_type, vertex_count, index))
        return 0;
    auto d = newDef(Mesh);
    struct Less
    {
        bool operator()(const Float3& a, const Float3& b) const { return a.x != b.x ? a.x < b.x : a.y != b.y ? a.y < b.y : a.z < b.z; }
    };
    std::vector<std::pair<Float3, std::uint32_t>> sorted;
    for (std::size_t i = 0; i < points.size(); i++)
        sorted.emplace_back(Float3(points[i].GetX() + 0.0f, points[i].GetY() + 0.0f, points[i].GetZ() + 0.0f), static_cast<std::uint32_t>(i));
    std::stable_sort(sorted.begin(), sorted.end(), [](const auto& a, const auto& b) { return Less()(a.first, b.first); });
    std::vector<std::uint32_t> first(points.size()); // the lowest number at the same place
    for (std::size_t i = 0; i < sorted.size(); i++)
        first[sorted[i].second] = i > 0 && sorted[i].first == sorted[i - 1].first ? first[sorted[i - 1].second] : sorted[i].second;
    d->source.resize(points.size());
    for (std::size_t i = 0; i < points.size(); i++)
    {
        if (first[i] == i)
        {
            d->source[i] = static_cast<std::uint32_t>(d->settings->mVertices.size());
            addVertex(d.get(), points[i]);
        }
        else
            d->source[i] = d->source[first[i]];
    }
    for (std::size_t i = 0; i + 2 < index.size(); i += 3)
    {
        const Settings::Face f(d->source[index[i]], d->source[index[i + 1]], d->source[index[i + 2]]);
        if (!f.IsDegenerate())
            d->settings->AddFace(f);
    }
    if (d->settings->mFaces.empty())
    {
        fail(e::Error::InvalidData, "there is no triangle with three different corners");
        return 0;
    }
    if (d->settings->mVertices.size() > 100000)
    {
        fail(e::Error::LimitReached, "a soft body has at most 100000 points");
        return 0;
    }
    return addGlobal(d);
}
std::int32_t jolt_soft_def_pin(double def, std::int32_t vertex, double mass)
{
    SoftDefThing* d = freshDef(def);
    if (d == nullptr)
        return jolt_last_error_code();
    const int i = pointOf(d, vertex);
    if (i < 0 || !inRange(mass, 0, 1e6, "mass"))
        return e::Error::InvalidArgument;
    d->settings->mVertices[static_cast<std::size_t>(i)].mInvMass = mass <= 0 ? 0 : 1 / static_cast<float>(mass);
    return succeed();
}
std::int32_t jolt_soft_def_set(double def, std::int32_t param, double value)
{
    SoftDefThing* d = freshDef(def);
    if (d == nullptr)
        return jolt_last_error_code();
    if (param < 0 || param > S::LongRange)
        return fail(param < 0 || param > S::Triangles ? e::Error::InvalidArgument : e::Error::NotSupported, "this JoltSoftParam can't be set");
    if (!inRange(value, param == S::Bend ? -1 : 0, 1e6, "this JoltSoftParam"))
        return e::Error::InvalidArgument;
    d->p[param] = static_cast<float>(value);
    return succeed();
}
double jolt_soft_def_get(double def, std::int32_t param)
{
    const SoftDefThing* d = softDefOf(def);
    if (d == nullptr)
        return 0;
    if (param == S::Vertices)
        return static_cast<double>(d->settings->mVertices.size());
    if (param == S::Triangles)
        return static_cast<double>(d->settings->mFaces.size());
    if (param < 0 || param > S::LongRange)
    {
        fail(e::Error::InvalidArgument, "%d is not a JoltSoftParam", param);
        return 0;
    }
    return static_cast<double>(d->p[param]);
}
std::int32_t jolt_soft_def_destroy(double def)
{
    SoftDefThing* d = softDefOf(def);
    if (d == nullptr)
        return jolt_last_error_code();
    forgetGlobal(d);
    return succeed();
}

// ---------------------------------------------------------------------------------------------------------------- bodies
double jolt_soft_create(double world, double def, double mass, double x, double y, double z, double rx, double ry, double rz)
{
    World* w = worldOf(world);
    SoftDefThing* d = w != nullptr ? softDefOf(def) : nullptr;
    if (d == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, rx, ry, rz);
    if (!inRange(mass, 1e-6, 1e9, "mass"))
        return 0;
    buildSoft(d);
    BodyProps p;
    p.type = e::Body::Dynamic;
    p.mass = static_cast<float>(mass);
    p.friction = 0.2f;
    p.linearDamping = 0.1f;
    const auto b = makeBody(w, p, metres(x, y, z), fromAngles(rx, ry, rz), true, std::static_pointer_cast<SoftDefThing>(refOf(d)));
    if (b == nullptr)
        return 0;
    // The description says how the mass is shared
    float all = 0;
    for (const Settings::Vertex& v : d->settings->mVertices)
        all += v.mInvMass > 0 ? 1 / v.mInvMass : 0;
    SoftBodyMotionProperties* m = motionOf(b.get());
    for (SoftBodyVertex& v : m->GetVertices())
        v.mInvMass *= all / p.mass;
    m->CalculateMassAndInertia();
    return b->handle;
}
std::int32_t jolt_soft_count_vertices(double body)
{
    const BodyThing* b = softBody(body);
    return b == nullptr ? 0 : static_cast<int>(b->soft->settings->mFaces.size()) * 3;
}
std::int32_t jolt_soft_write_mesh(double body, GMBuf buffer, std::int32_t offset)
{
    const BodyThing* b = softBody(body);
    if (b == nullptr)
        return 0;
    const SoftBodyMotionProperties* m = motionOf(b);
    const auto& faces = m->GetFaces();
    const std::size_t bytes = faces.size() * 3 * 36;
    std::uint8_t* p = bytesAt(buffer, offset, bytes);
    if (p == nullptr)
        return 0;
    const Shown shown(b);
    std::vector<Vec3> at, normals(m->GetVertices().size(), Vec3::sZero());
    at.reserve(normals.size());
    for (const SoftBodyVertex& v : m->GetVertices())
        at.push_back(shown(v));
    for (const Settings::Face& f : faces)
    {
        const Vec3 n = (at[f.mVertex[1]] - at[f.mVertex[0]]).Cross(at[f.mVertex[2]] - at[f.mVertex[0]]);
        for (const uint32 i : f.mVertex)
            normals[i] += n;
    }
    for (Vec3& n : normals)
        n = n.NormalizedOr(Vec3::sAxisZ());
    Writer out{p};
    const SoftDefThing& d = *b->soft;
    for (const Settings::Face& f : faces)
    {
        // The texture lies as it did at the start
        const Vec3 rest[3] = {Vec3(d.settings->mVertices[f.mVertex[0]].mPosition), Vec3(d.settings->mVertices[f.mVertex[1]].mPosition), Vec3(d.settings->mVertices[f.mVertex[2]].mPosition)};
        const Vec3 flat = (rest[1] - rest[0]).Cross(rest[2] - rest[0]).Abs();
        const int side = flat.GetZ() >= flat.GetX() && flat.GetZ() >= flat.GetY() ? 2 : flat.GetX() >= flat.GetY() ? 0 : 1;
        for (int k = 0; k < 3; k++)
        {
            const uint32 i = f.mVertex[k];
            out.vec(at[i] * gUnits);
            out.vec(normals[i]);
            out.u32(0xffffffffu);
            if (!d.u.empty())
            {
                out.f32(d.u[i]);
                out.f32(d.v[i]);
            }
            else
            {
                out.f32(side == 0 ? rest[k].GetY() : rest[k].GetX());
                out.f32(side == 2 ? rest[k].GetY() : -rest[k].GetZ());
            }
        }
    }
    webWritten(p, bytes);
    return static_cast<int>(faces.size()) * 3;
}
std::optional<gm_structs::JoltVec3> jolt_soft_get_vertex(double body, std::int32_t vertex)
{
    const BodyThing* b = softBody(body);
    const int i = b != nullptr ? pointOf(b->soft.get(), vertex) : -1;
    if (i < 0)
        return std::nullopt;
    return vecOut(Shown(b)(motionOf(b)->GetVertex(static_cast<uint>(i))) * gUnits);
}
std::int32_t jolt_soft_move_vertex(double body, std::int32_t vertex, double x, double y, double z)
{
    BodyThing* b = softBody(body);
    const int i = b != nullptr ? pointOf(b->soft.get(), vertex) : -1;
    if (i < 0)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z);
    SoftBodyVertex& v = motionOf(b)->GetVertex(static_cast<uint>(i));
    if (v.mInvMass > 0)
        return fail(e::Error::NotSupported, "only points that were pinned with mass 0 (jolt_soft_def_pin) can be moved");
    v.mPosition = b->body->GetRotation().InverseRotate(metres(x, y, z) - Vec3(b->body->GetCenterOfMassPosition()));
    v.mVelocity = Vec3::sZero();
    if (b->body->IsInBroadPhase())
        b->world->bi().ActivateBody(b->id);
    return succeed();
}
std::int32_t jolt_soft_wind(double body, double x, double y, double z, double seconds)
{
    BodyThing* b = softBody(body);
    if (b == nullptr)
        return jolt_last_error_code();
    JT_NUMBERS(e::Error::InvalidArgument, x, y, z, seconds);
    if (seconds <= 0)
        return fail(e::Error::InvalidArgument, "seconds must be more than 0");
    if (!b->body->IsInBroadPhase())
        return succeed();
    SoftBodyMotionProperties* m = motionOf(b);
    const Vec3 wind = b->body->GetRotation().InverseRotate(metres(x, y, z));
    Array<SoftBodyVertex>& all = m->GetVertices();
    const float air = 0.5f * 1.2f * static_cast<float>(seconds); // half of the density of air, kg/m^3
    for (const Settings::Face& f : m->GetFaces())
    {
        SoftBodyVertex &v0 = all[f.mVertex[0]], &v1 = all[f.mVertex[1]], &v2 = all[f.mVertex[2]];
        const Vec3 twice = (v1.mPosition - v0.mPosition).Cross(v2.mPosition - v0.mPosition);
        const float length = twice.Length();
        if (length < 1e-12f)
            continue;
        const Vec3 n = twice / length;
        const float through = (wind - (v0.mVelocity + v1.mVelocity + v2.mVelocity) / 3.0f).Dot(n), most = 0.25f * std::abs(through);
        const float impulse = air * std::abs(through) * (0.5f * length) / 3.0f;
        for (SoftBodyVertex* v : {&v0, &v1, &v2})
        {
            const float change = std::min(impulse * std::abs(through) * v->mInvMass, most); // never faster than the wind
            v->mVelocity += n * (through < 0 ? -change : change);
        }
    }
    b->world->bi().ActivateBody(b->id);
    return succeed();
}
