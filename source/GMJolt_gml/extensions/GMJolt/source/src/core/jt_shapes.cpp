// Shapes
#include "jt_core.h"

#include <Jolt/Physics/Collision/CollisionCollectorImpl.h>
#include <Jolt/Physics/Collision/TransformedShape.h>

#include <Jolt/Core/UnorderedSet.h>
#include <Jolt/Physics/Collision/Shape/BoxShape.h>
#include <Jolt/Physics/Collision/Shape/CapsuleShape.h>
#include <Jolt/Physics/Collision/Shape/ConvexHullShape.h>
#include <Jolt/Physics/Collision/Shape/CylinderShape.h>
#include <Jolt/Physics/Collision/Shape/HeightFieldShape.h>
#include <Jolt/Physics/Collision/Shape/MeshShape.h>
#include <Jolt/Physics/Collision/Shape/MutableCompoundShape.h>
#include <Jolt/Physics/Collision/Shape/OffsetCenterOfMassShape.h>
#include <Jolt/Physics/Collision/Shape/PlaneShape.h>
#include <Jolt/Physics/Collision/Shape/RotatedTranslatedShape.h>
#include <Jolt/Physics/Collision/Shape/ScaledShape.h>
#include <Jolt/Physics/Collision/Shape/SphereShape.h>
#include <Jolt/Physics/Collision/Shape/StaticCompoundShape.h>
#include <Jolt/Physics/Collision/Shape/TaperedCapsuleShape.h>
#include <Jolt/Physics/Collision/Shape/TaperedCylinderShape.h>

#include <algorithm>
#include <limits>
#include <unordered_map>

namespace gmjolt
{
double addShape(Ref<Shape> shape, int type)
{
    auto t = std::make_shared<ShapeThing>();
    t->shape = std::move(shape);
    t->type = type;
    succeed();
    return addGlobal(t);
}
double addShape(const ShapeSettings::ShapeResult& result, int type, const char* what)
{
    if (result.HasError())
    {
        fail(e::Error::InvalidArgument, "%s: %s", what, result.GetError().c_str());
        return 0;
    }
    return addShape(result.Get(), type);
}

// A compound is built when it is needed first. Parts can be added until something uses it
static ShapeThing* peekShape(double handle)
{
    ShapeThing* t = static_cast<ShapeThing*>(thingOf(handle, e::Kind::Shape));
    if (t == nullptr || t->shape != nullptr)
        return t;
    if (t->parts.empty())
    {
        fail(e::Error::InvalidArgument, "this compound has no parts yet");
        return nullptr;
    }
    ShapeSettings::ShapeResult result;
    const auto fill = [&](CompoundShapeSettings& s) {
        for (const ShapeThing::Part& p : t->parts)
            s.AddShape(p.pos, p.rot, p.shape.GetPtr(), p.user);
    };
    if (t->parts.size() == 1)
    {
        MutableCompoundShapeSettings s; // a static one with a single part would lose the part's number
        fill(s);
        result = s.Create();
    }
    else
    {
        StaticCompoundShapeSettings s;
        fill(s);
        result = s.Create();
    }
    if (result.HasError())
    {
        fail(e::Error::InvalidArgument, "compound: %s", result.GetError().c_str());
        return nullptr;
    }
    t->shape = result.Get();
    return t;
}
ShapeThing* shapeOf(double handle)
{
    ShapeThing* t = peekShape(handle);
    if (t != nullptr)
        t->used = true;
    return t;
}

static bool isCompound(const Shape* s) { return s->GetSubType() == EShapeSubType::StaticCompound || s->GetSubType() == EShapeSubType::MutableCompound; }
static const Shape* innerOf(const Shape* s) // without one wrapper, or nullptr
{
    return s->GetType() == EShapeType::Decorated ? static_cast<const DecoratedShape*>(s)->GetInnerShape() : nullptr;
}
int partOf(const Shape* shape, const SubShapeID& id)
{
    while (const Shape* inner = innerOf(shape))
        shape = inner;
    if (!isCompound(shape))
        return 0;
    const CompoundShape* c = static_cast<const CompoundShape*>(shape);
    SubShapeID rest;
    return static_cast<int>(c->GetCompoundUserData(c->GetSubShapeIndexFromID(id, rest)));
}
// A height field keeps its columns and rows in its user data
static int columnsOf(const Shape* field) { return static_cast<int>(field->GetUserData() & 0xffff); }
static int rowsOf(const Shape* field) { return static_cast<int>((field->GetUserData() >> 16) & 0xffff); }
int triangleOf(const Shape* shape, const SubShapeID& id)
{
    SubShapeID rest;
    const Shape* leaf = shape->GetLeafShape(id, rest);
    if (leaf == nullptr)
        return -1;
    if (leaf->GetSubType() == EShapeSubType::Mesh)
        return static_cast<int>(static_cast<const MeshShape*>(leaf)->GetTriangleUserData(rest));
    if (leaf->GetSubType() == EShapeSubType::HeightField)
    {
        const HeightFieldShape* field = static_cast<const HeightFieldShape*>(leaf);
        uint x, y, half;
        field->GetSubShapeCoordinates(rest, x, y, half);
        const int row = static_cast<int>(field->GetSampleCount()) - 2 - static_cast<int>(y);
        return (row * (columnsOf(leaf) - 1) + static_cast<int>(x)) * 2 + static_cast<int>(half);
    }
    return -1;
}

MassProperties massOf(const Shape* shape)
{
    MassProperties m;
    if (!shape->MustBeStatic())
        m = shape->GetMassProperties();
    if (!(m.mMass > 0))
    {
        m.mMass = 1;
        m.mInertia = Mat44::sScale(0.4f);
    }
    return m;
}
bool onlyStatic(const Shape* shape) { return shape->MustBeStatic(); }

// ---------------------------------------------------------------------------------------------------------------- pictures
void collectTriangles(const Shape* shape, const AABox& box, std::vector<Float3>& out, std::size_t most)
{
    // Only simple shapes give triangles by themselves: shapes made of others give simple ones
    AllHitCollisionCollector<TransformedShapeCollector> leaves;
    shape->CollectTransformedShapes(box, shape->GetCenterOfMass(), Quat::sIdentity(), Vec3::sReplicate(1), SubShapeIDCreator(), leaves, ShapeFilter());
    constexpr int kMany = 1024;
    for (const TransformedShape& leaf : leaves.mHits)
    {
        Shape::GetTrianglesContext context;
        leaf.GetTrianglesStart(context, box, RVec3::sZero());
        while (out.size() < most)
        {
            const std::size_t old = out.size();
            out.resize(old + kMany * 3);
            const int n = leaf.GetTrianglesNext(context, kMany, out.data() + old);
            out.resize(old + static_cast<std::size_t>(n) * 3);
            if (n == 0)
                break;
        }
    }
}
// Vertices with normals that are smooth over gentle edges (less than 40 degrees) and the size of a metre in the texture
int writeVertices(const std::vector<Float3>& corners, std::uint8_t* out)
{
    const std::size_t triangles = corners.size() / 3;
    std::vector<Vec3> normals(triangles); // as long as the triangle is large
    struct Key
    {
        Float3 p;
        bool operator==(const Key& k) const { return p == k.p; }
    };
    struct Hash
    {
        std::size_t operator()(const Key& k) const { return static_cast<std::size_t>(hashBytes(&k.p, 12)); }
    };
    std::unordered_map<Key, std::int32_t, Hash> first;
    std::vector<std::int32_t> next(corners.size(), -1); // corners at the same place
    first.reserve(corners.size() / 2);
    for (std::size_t t = 0; t < triangles; t++)
    {
        const Vec3 a(corners[3 * t]), b(corners[3 * t + 1]), c(corners[3 * t + 2]);
        normals[t] = (b - a).Cross(c - a);
    }
    const auto keyOf = [&](std::size_t i) {
        const Float3& p = corners[i];
        return Key{Float3(p.x + 0.0f, p.y + 0.0f, p.z + 0.0f)}; // no -0
    };
    for (std::size_t i = 0; i < corners.size(); i++)
    {
        const auto put = first.emplace(keyOf(i), static_cast<std::int32_t>(i));
        if (!put.second)
        {
            next[i] = put.first->second;
            put.first->second = static_cast<std::int32_t>(i);
        }
    }
    Writer w{out};
    for (std::size_t i = 0; i < corners.size(); i++)
    {
        const Vec3 p(corners[i]), flat = normals[i / 3].NormalizedOr(Vec3::sAxisZ());
        Vec3 sum = Vec3::sZero();
        for (std::int32_t j = first.find(keyOf(i))->second; j >= 0; j = next[static_cast<std::size_t>(j)])
        {
            const Vec3 n = normals[static_cast<std::size_t>(j) / 3];
            if (n.Dot(flat) > 0.766f * n.Length())
                sum += n;
        }
        w.vec(p * gUnits);
        w.vec(sum.NormalizedOr(flat));
        w.u32(0xffffffffu);
        const Vec3 f = flat.Abs();
        if (f.GetZ() >= f.GetX() && f.GetZ() >= f.GetY())
        {
            w.f32(p.GetX());
            w.f32(p.GetY());
        }
        else if (f.GetX() >= f.GetY())
        {
            w.f32(p.GetY());
            w.f32(-p.GetZ());
        }
        else
        {
            w.f32(p.GetX());
            w.f32(-p.GetZ());
        }
    }
    return static_cast<int>(corners.size());
}
int writeTriangles(const Shape* shape, std::uint8_t* out)
{
    std::vector<Float3> corners;
    collectTriangles(shape, everywhere(), corners, ~std::size_t(0));
    return out == nullptr ? static_cast<int>(corners.size()) : writeVertices(corners, out);
}

// ---------------------------------------------------------------------------------------------------------------- helpers
static bool positive(double v, const char* what)
{
    if (isNumber(v) && metres(v) >= 1e-5f)
        return true;
    fail(e::Error::InvalidArgument, "%s must be more than 0", what);
    return false;
}
// Jolt's capsules and cylinders stand along y. shift: along the axis
static double addAlong(const ShapeSettings::ShapeResult& result, int axis, float shift, int type, const char* what)
{
    if (axis < 0 || axis > 2)
    {
        fail(e::Error::InvalidArgument, "axis must be 0 (x), 1 (y) or 2 (z)");
        return 0;
    }
    if (result.HasError() || (axis == 1 && shift == 0))
        return addShape(result, type, what);
    const float r = 0.70710678f;
    const Quat turn = axis == 0 ? Quat(0, 0, -r, r) : axis == 2 ? Quat(r, 0, 0, r) : Quat::sIdentity(); // y becomes the axis
    return addShape(RotatedTranslatedShapeSettings(turn * Vec3(0, shift, 0), turn, result.Get().GetPtr()).Create(), type, what);
}
// How much the corners are rounded
static float rounding(double corner, float half)
{
    return corner < 0 ? std::min(cDefaultConvexRadius, half * 0.5f) : std::min(metres(corner), half);
}

// The height field inside, or nullptr + fail
static HeightFieldShape* fieldOf(double handle)
{
    ShapeThing* t = static_cast<ShapeThing*>(thingOf(handle, e::Kind::Shape));
    if (t == nullptr)
        return nullptr;
    if (t->type != e::Shape::HeightField)
    {
        fail(e::Error::WrongKind, "this shape is not a height field");
        return nullptr;
    }
    return const_cast<HeightFieldShape*>(static_cast<const HeightFieldShape*>(innerOf(t->shape)));
}
} // namespace gmjolt

using namespace gmjolt;

// ---------------------------------------------------------------------------------------------------------------- simple shapes
double jolt_shape_create_box(double width, double depth, double height, double corner)
{
    succeed();
    if (!start() || !positive(width, "width") || !positive(depth, "depth") || !positive(height, "height"))
        return 0;
    JT_NUMBERS(0, corner);
    const Vec3 half = metres(width, depth, height) * 0.5f;
    return addShape(BoxShapeSettings(half, rounding(corner, half.ReduceMin())).Create(), e::Shape::Box, "box");
}
double jolt_shape_create_sphere(double radius)
{
    succeed();
    if (!start() || !positive(radius, "radius"))
        return 0;
    return addShape(SphereShapeSettings(metres(radius)).Create(), e::Shape::Sphere, "sphere");
}
double jolt_shape_create_capsule(double radius, double height, std::int32_t axis)
{
    succeed();
    if (!start() || !positive(radius, "radius") || !positive(height, "height"))
        return 0;
    const float r = metres(radius), half = metres(height) * 0.5f - r;
    if (half < -1e-4f * r)
    {
        fail(e::Error::InvalidArgument, "the height of a capsule counts its round ends: at least 2 * radius");
        return 0;
    }
    if (half <= 1e-4f * r)
        return addAlong(SphereShapeSettings(r).Create(), axis, 0, e::Shape::Capsule, "capsule");
    return addAlong(CapsuleShapeSettings(half, r).Create(), axis, 0, e::Shape::Capsule, "capsule");
}
static float filled(const ConvexShape* c);
double jolt_shape_create_tapered_capsule(double radius_bottom, double radius_top, double height, std::int32_t axis)
{
    succeed();
    if (!start() || !positive(radius_bottom, "radius_bottom") || !positive(radius_top, "radius_top") || !positive(height, "height"))
        return 0;
    const float rb = metres(radius_bottom), rt = metres(radius_top), half = 0.5f * (metres(height) - rb - rt);
    if (2 * half <= std::abs(rb - rt))
    {
        fail(e::Error::InvalidArgument, "the height must be more than twice the larger radius, else one ball is inside the other");
        return 0;
    }
    const ShapeSettings::ShapeResult made = TaperedCapsuleShapeSettings(half, rt, rb).Create();
    if (made.IsValid())
    {
        ConvexShape* c = static_cast<ConvexShape*>(made.Get().GetPtr());
        c->SetDensity(c->GetDensity() * filled(c));
    }
    return addAlong(made, axis, 0.5f * (rb - rt), e::Shape::TaperedCapsule, "tapered capsule");
}
double jolt_shape_create_cylinder(double radius, double height, std::int32_t axis)
{
    succeed();
    if (!start() || !positive(radius, "radius") || !positive(height, "height"))
        return 0;
    const float r = metres(radius), half = 0.5f * metres(height);
    return addAlong(CylinderShapeSettings(half, r, rounding(-1, std::min(r, half))).Create(), axis, 0, e::Shape::Cylinder, "cylinder");
}
double jolt_shape_create_tapered_cylinder(double radius_bottom, double radius_top, double height, std::int32_t axis)
{
    succeed();
    if (!start() || !positive(height, "height"))
        return 0;
    JT_NUMBERS(0, radius_bottom, radius_top);
    if (radius_bottom < 0 || radius_top < 0 || radius_bottom + radius_top <= 0)
    {
        fail(e::Error::InvalidArgument, "a radius must not be less than 0, and one must be more");
        return 0;
    }
    const float rb = metres(radius_bottom), rt = metres(radius_top), half = 0.5f * metres(height);
    return addAlong(TaperedCylinderShapeSettings(half, rt, rb, std::min(rounding(-1, half), std::min(rb, rt))).Create(), axis, 0, e::Shape::TaperedCylinder, "tapered cylinder");
}
double jolt_shape_create_plane(double nx, double ny, double nz, double distance, double size)
{
    succeed();
    if (!start() || !positive(size, "size"))
        return 0;
    JT_NUMBERS(0, nx, ny, nz, distance);
    const Vec3 n(static_cast<float>(nx), static_cast<float>(ny), static_cast<float>(nz));
    const float length = n.Length();
    if (length < 1e-6f)
    {
        fail(e::Error::InvalidArgument, "the normal has no direction");
        return 0;
    }
    return addShape(PlaneShapeSettings(Plane(n / length, -metres(distance) / length), nullptr, metres(size) * 0.5f).Create(), e::Shape::Plane, "plane");
}

// ---------------------------------------------------------------------------------------------------------------- from buffers
double jolt_shape_create_hull(GMBuf vertices, std::int32_t offset, std::int32_t stride, std::int32_t count)
{
    succeed();
    if (!start())
        return 0;
    Array<Vec3> points;
    if (!readPoints(vertices, offset, stride, count, 3, points))
        return 0;
    AABox box;
    for (const Vec3& p : points)
        box.Encapsulate(p);
    ConvexHullShapeSettings s(points, rounding(-1, box.GetExtent().ReduceMin()));
    s.mHullTolerance = std::min(1.0e-3f, 1.0e-3f * box.GetExtent().ReduceMax());
    return addShape(s.Create(), e::Shape::Hull, "hull");
}

namespace gmjolt
{
bool readPoints(GMBuf& buffer, int offset, int stride, int count, int least, Array<Vec3>& out)
{
    if (stride == 0)
        stride = 12;
    if (stride < 12 || count < least || count > 50000000)
    {
        fail(e::Error::InvalidArgument, stride < 12 ? "stride must be 0, or 12 and more" : "at least %d vertices are needed", least);
        return false;
    }
    const std::size_t bytes = static_cast<std::size_t>(count - 1) * static_cast<std::size_t>(stride) + 12;
    const std::uint8_t* p = bytesAt(buffer, offset, bytes);
    if (p == nullptr)
        return false;
    webReading(p, bytes);
    out.resize(static_cast<std::size_t>(count));
    for (int i = 0; i < count; i++)
    {
        const Vec3 v = readVec(p + static_cast<std::size_t>(i) * static_cast<std::size_t>(stride));
        if (!finiteVec(v))
        {
            fail(e::Error::InvalidData, "vertex %d is not a number", i);
            return false;
        }
        out[static_cast<std::size_t>(i)] = v * gMetres;
    }
    return true;
}
bool readIndices(GMBuf& buffer, int offset, int count, int type, int vertices, std::vector<std::uint32_t>& out)
{
    if (type == e::Index::None)
    {
        count = vertices;
        out.resize(static_cast<std::size_t>(count));
        for (int i = 0; i < count; i++)
            out[static_cast<std::size_t>(i)] = static_cast<std::uint32_t>(i);
    }
    else if (type == e::Index::U16 || type == e::Index::U32)
    {
        if (count < 3)
        {
            fail(e::Error::InvalidArgument, "at least 3 indices are needed");
            return false;
        }
        const std::size_t size = type == e::Index::U16 ? 2 : 4, bytes = static_cast<std::size_t>(count) * size;
        const std::uint8_t* p = bytesAt(buffer, offset, bytes);
        if (p == nullptr)
            return false;
        webReading(p, bytes);
        out.resize(static_cast<std::size_t>(count));
        for (std::size_t i = 0; i < out.size(); i++)
        {
            std::uint32_t v = 0;
            std::memcpy(&v, p + i * size, size); // little-endian everywhere GameMaker runs
            if (v >= static_cast<std::uint32_t>(vertices))
            {
                fail(e::Error::InvalidData, "index %u is %u, but there are %d vertices", static_cast<unsigned>(i), v, vertices);
                return false;
            }
            out[i] = v;
        }
    }
    else
    {
        fail(e::Error::InvalidArgument, "index_type must be a JoltIndex");
        return false;
    }
    if (count % 3 != 0)
    {
        fail(e::Error::InvalidArgument, "three indices make a triangle: %d is not a multiple of 3", count);
        return false;
    }
    return true;
}
} // namespace gmjolt

double jolt_shape_create_mesh(GMBuf vertices, std::int32_t offset, std::int32_t stride, std::int32_t vertex_count, GMBuf indices, std::int32_t index_offset, std::int32_t index_count, std::int32_t index_type)
{
    succeed();
    if (!start())
        return 0;
    Array<Vec3> points;
    std::vector<std::uint32_t> index;
    if (!readPoints(vertices, offset, stride, vertex_count, 3, points) || !readIndices(indices, index_offset, index_count, index_type, vertex_count, index))
        return 0;
    VertexList v;
    v.reserve(points.size());
    for (const Vec3& p : points)
        v.emplace_back(p.GetX(), p.GetY(), p.GetZ());
    IndexedTriangleList t;
    t.reserve(index.size() / 3);
    for (std::size_t i = 0; i + 2 < index.size(); i += 3)
        t.emplace_back(index[i], index[i + 1], index[i + 2], 0, static_cast<uint32>(i / 3));
    MeshShapeSettings s(std::move(v), std::move(t));
    s.mPerTriangleUserData = true;
    return addShape(s.Create(), e::Shape::Mesh, "mesh");
}

double jolt_shape_create_heightfield(GMBuf heights, std::int32_t offset, std::int32_t type, std::int32_t columns, std::int32_t rows, double cell, double z_scale, double hole)
{
    succeed();
    if (!start() || !positive(cell, "cell"))
        return 0;
    JT_NUMBERS(0, z_scale);
    if (columns < 2 || rows < 2 || columns > 4096 || rows > 4096 || type < e::Heights::F32 || type > e::Heights::S16)
    {
        fail(e::Error::InvalidArgument, "a height field has 2 to 4096 columns and rows, and a JoltHeights type");
        return 0;
    }
    const std::size_t size = type == e::Heights::F32 ? 4 : type == e::Heights::U8 ? 1 : 2;
    const std::size_t bytes = static_cast<std::size_t>(columns) * static_cast<std::size_t>(rows) * size;
    const std::uint8_t* p = bytesAt(heights, offset, bytes);
    if (p == nullptr)
        return 0;
    webReading(p, bytes);
    // Jolt wants a square with y up. Turned by 90 degrees around x, its y is our z and its z our -y: the rows go in backwards
    const int larger = std::max(columns, rows), block = larger >= 8 ? 4 : 2;
    const int n = std::max(2 * block, (larger + block - 1) / block * block);
    std::vector<float> samples(static_cast<std::size_t>(n) * static_cast<std::size_t>(n), HeightFieldShapeConstants::cNoCollisionValue);
    const float scale = metres(z_scale);
    bool any = false;
    for (int r = 0; r < rows; r++)
        for (int c = 0; c < columns; c++)
        {
            const std::uint8_t* at = p + (static_cast<std::size_t>(r) * static_cast<std::size_t>(columns) + static_cast<std::size_t>(c)) * size;
            float h;
            if (type == e::Heights::F32)
                h = readF32(at);
            else if (type == e::Heights::U8)
                h = *at;
            else
            {
                std::uint16_t u;
                std::memcpy(&u, at, 2);
                h = type == e::Heights::U16 ? static_cast<float>(u) : static_cast<float>(static_cast<std::int16_t>(u));
            }
            if (static_cast<double>(h) == hole || !isNumber(static_cast<double>(h)))
                continue;
            any = true;
            samples[static_cast<std::size_t>(n - 1 - r) * static_cast<std::size_t>(n) + static_cast<std::size_t>(c)] = h * scale;
        }
    if (!any)
    {
        fail(e::Error::InvalidData, "every height is a hole");
        return 0;
    }
    const float d = metres(cell);
    HeightFieldShapeSettings s(samples.data(), Vec3(0, 0, -static_cast<float>(n - 1) * d), Vec3(d, 1, d), static_cast<uint32>(n));
    s.mBlockSize = static_cast<uint32>(block);
    s.mUserData = static_cast<uint64>(columns) | static_cast<uint64>(rows) << 16;
    const ShapeSettings::ShapeResult result = s.Create();
    if (result.HasError())
        return addShape(result, e::Shape::HeightField, "height field");
    const float r = 0.70710678f;
    return addShape(RotatedTranslatedShapeSettings(Vec3::sZero(), Quat(r, 0, 0, r), result.Get().GetPtr()).Create(), e::Shape::HeightField, "height field");
}
double jolt_shape_create_blocks(GMBuf blocks, std::int32_t offset, std::int32_t type, std::int32_t width, std::int32_t length, std::int32_t height, std::int32_t border, double cell, GMBuf solid, std::int32_t solid_count)
{
    succeed();
    if (!start() || !positive(cell, "cell"))
        return 0;
    const int size[3] = {width, length, height}, edge = border != 0 ? 1 : 0;
    for (const int n : size)
        if (n < 1 + 2 * edge || n > 1000)
        {
            fail(e::Error::InvalidArgument, "%d x %d x %d blocks: 1 to 1000 each, and two more for a border", width, length, height);
            return 0;
        }
    if ((type != e::Heights::U8 && type != e::Heights::U16) || solid_count < 0)
    {
        fail(e::Error::InvalidArgument, "blocks are JoltHeights.U8 or U16 numbers, and solid_count is not below 0");
        return 0;
    }
    const std::size_t w = static_cast<std::size_t>(width), l = static_cast<std::size_t>(length), count = w * l * static_cast<std::size_t>(height), each = type == e::Heights::U8 ? 1 : 2;
    const std::uint8_t* p = bytesAt(blocks, offset, count * each);
    const std::uint8_t* table = solid_count > 0 ? bytesAt(solid, 0, static_cast<std::size_t>(solid_count)) : nullptr;
    if (p == nullptr || (solid_count > 0 && table == nullptr))
        return 0;
    webReading(p, count * each);
    if (table != nullptr)
        webReading(table, static_cast<std::size_t>(solid_count));
    std::vector<std::uint8_t> full(count);
    for (std::size_t i = 0; i < count; i++)
    {
        const unsigned b = each == 1 ? p[i] : static_cast<unsigned>(p[i * 2] | p[i * 2 + 1] << 8);
        full[i] = b != 0 && (b >= static_cast<unsigned>(solid_count) || table[b] != 0);
    }
    const std::size_t step[3] = {1, w, w * l};
    const float d = metres(cell);
    VertexList points;
    IndexedTriangleList triangles;
    std::unordered_map<std::uint32_t, std::uint32_t> known; // corner of the grid -> point
    const auto corner = [&](const int (&c)[3]) {
        const std::uint32_t key = static_cast<std::uint32_t>(c[0]) | static_cast<std::uint32_t>(c[1]) << 10 | static_cast<std::uint32_t>(c[2]) << 20;
        const auto it = known.emplace(key, static_cast<std::uint32_t>(points.size()));
        if (it.second)
            points.emplace_back(static_cast<float>(c[0]) * d, static_cast<float>(c[1]) * d, static_cast<float>(c[2]) * d);
        return it.first->second;
    };
    std::vector<std::uint8_t> open;
    for (int axis = 0; axis < 3; axis++)
    {
        const int ua = (axis + 1) % 3, va = (axis + 2) % 3; // u x v = the axis
        const int nu = size[ua] - 2 * edge, nv = size[va] - 2 * edge, na = size[axis] - 2 * edge;
        open.assign(static_cast<std::size_t>(nu) * static_cast<std::size_t>(nv), 0);
        for (int side = -1; side <= 1; side += 2)
            for (int a = 0; a < na; a++)
            {
                const auto openAt = [&](int u, int v) -> std::uint8_t& { return open[static_cast<std::size_t>(v) * static_cast<std::size_t>(nu) + static_cast<std::size_t>(u)]; };
                const bool last = a + edge + side < 0 || a + edge + side >= size[axis];
                for (int v = 0; v < nv; v++)
                    for (int u = 0; u < nu; u++)
                    {
                        const std::size_t i = static_cast<std::size_t>(a + edge) * step[axis] + static_cast<std::size_t>(u + edge) * step[ua] + static_cast<std::size_t>(v + edge) * step[va];
                        openAt(u, v) = full[i] && (last || !full[side > 0 ? i + step[axis] : i - step[axis]]);
                    }
                // Large rectangles: as wide as it goes, then as long as it goes
                for (int v = 0; v < nv; v++)
                    for (int u = 0; u < nu; u++)
                    {
                        if (!openAt(u, v))
                            continue;
                        int u2 = u + 1, v2 = v + 1;
                        while (u2 < nu && openAt(u2, v))
                            u2++;
                        for (bool more = true; more && v2 < nv; v2 += more)
                            for (int k = u; k < u2 && more; k++)
                                more = openAt(k, v2) != 0;
                        for (int y = v; y < v2; y++)
                            for (int x = u; x < u2; x++)
                                openAt(x, y) = 0;
                        std::uint32_t q[4];
                        const int us[4] = {u, u2, u2, u}, vs[4] = {v, v, v2, v2};
                        for (int k = 0; k < 4; k++)
                        {
                            int c[3];
                            c[axis] = a + (side > 0 ? 1 : 0);
                            c[ua] = us[k];
                            c[va] = vs[k];
                            q[side > 0 ? k : 3 - k] = corner(c);
                        }
                        const uint32 n = static_cast<uint32>(triangles.size());
                        triangles.emplace_back(q[0], q[1], q[2], 0, n);
                        triangles.emplace_back(q[0], q[2], q[3], 0, n + 1);
                    }
            }
    }
    if (triangles.empty())
    {
        fail(e::Error::InvalidData, "nothing here is solid, or all of it is inside");
        return 0;
    }
    MeshShapeSettings s(std::move(points), std::move(triangles));
    s.mPerTriangleUserData = true;
    return addShape(s.Create(), e::Shape::Mesh, "blocks");
}

std::int32_t jolt_shape_heightfield_set(double shape, std::int32_t column, std::int32_t row, std::int32_t columns, std::int32_t rows, GMBuf heights, std::int32_t offset)
{
    HeightFieldShape* field = fieldOf(shape);
    if (field == nullptr)
        return jolt_last_error_code();
    if (column < 0 || row < 0 || columns < 1 || rows < 1 || column > columnsOf(field) - columns || row > rowsOf(field) - rows)
        return fail(e::Error::InvalidArgument, "this rectangle is not inside the height field of %d x %d", columnsOf(field), rowsOf(field));
    const std::size_t bytes = static_cast<std::size_t>(columns) * static_cast<std::size_t>(rows) * 4;
    const std::uint8_t* p = bytesAt(heights, offset, bytes);
    if (p == nullptr)
        return e::Error::BufferTooSmall;
    webReading(p, bytes);
    // Whole blocks: read them, change them, write them back
    const int n = static_cast<int>(field->GetSampleCount()), block = static_cast<int>(field->GetBlockSize());
    const int y0 = n - row - rows, x1 = std::min(n, (column + columns + block - 1) / block * block), y1 = std::min(n, (y0 + rows + block - 1) / block * block);
    const int bx = column / block * block, by = y0 / block * block, w = x1 - bx, h = y1 - by;
    std::vector<float> samples(static_cast<std::size_t>(w) * static_cast<std::size_t>(h));
    field->GetHeights(static_cast<uint>(bx), static_cast<uint>(by), static_cast<uint>(w), static_cast<uint>(h), samples.data(), w);
    for (int r = 0; r < rows; r++)
        for (int c = 0; c < columns; c++)
        {
            const float v = readF32(p + (static_cast<std::size_t>(r) * static_cast<std::size_t>(columns) + static_cast<std::size_t>(c)) * 4);
            samples[static_cast<std::size_t>(n - 1 - (row + r) - by) * static_cast<std::size_t>(w) + static_cast<std::size_t>(column + c - bx)] =
                isNumber(static_cast<double>(v)) ? v * gMetres : HeightFieldShapeConstants::cNoCollisionValue;
        }
    field->SetHeights(static_cast<uint>(bx), static_cast<uint>(by), static_cast<uint>(w), static_cast<uint>(h), samples.data(), w, *scratch());
    const Shape* whole = static_cast<ShapeThing*>(findThing(shape))->shape;
    for (const auto& it : allWorlds())
        for (BodyThing* b : it.second->bodies)
            if (b->body->GetShape() == whole)
                it.second->bi().InvalidateContactCache(b->id);
    return succeed();
}
double jolt_shape_heightfield_get(double shape, double x, double y)
{
    const HeightFieldShape* field = fieldOf(shape);
    const double none = std::numeric_limits<double>::quiet_NaN();
    if (field == nullptr)
        return none;
    JT_NUMBERS(none, x, y);
    Vec3 surface;
    SubShapeID id;
    if (!field->ProjectOntoSurface(Vec3(metres(x), 0, -metres(y)), surface, id))
        return none;
    return units(surface.GetY());
}

// ---------------------------------------------------------------------------------------------------------------- shapes of shapes
double jolt_shape_create_compound()
{
    succeed();
    return start() ? addShape(Ref<Shape>(), e::Shape::Compound) : 0;
}
std::int32_t jolt_shape_compound_add(double compound, double shape, double x, double y, double z, double rx, double ry, double rz, std::int32_t user)
{
    ShapeThing* c = static_cast<ShapeThing*>(thingOf(compound, e::Kind::Shape));
    if (c == nullptr)
        return -1;
    if (c->type != e::Shape::Compound || c->used || (c->parts.empty() && c->shape != nullptr))
    {
        fail(c->type != e::Shape::Compound ? e::Error::WrongKind : e::Error::Busy, c->type != e::Shape::Compound ? "this shape is not a compound" : "this compound is in use already: add the parts first");
        return -1;
    }
    JT_NUMBERS(-1, x, y, z, rx, ry, rz);
    if (compound == shape)
    {
        fail(e::Error::InvalidArgument, "a compound can't be a part of itself");
        return -1;
    }
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return -1;
    c->parts.push_back({s->shape.GetPtr(), metres(x, y, z), fromAngles(rx, ry, rz), static_cast<std::uint32_t>(user)});
    c->shape = nullptr;
    return static_cast<int>(c->parts.size()) - 1;
}
double jolt_shape_create_moved(double shape, double x, double y, double z, double rx, double ry, double rz)
{
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z, rx, ry, rz);
    return addShape(RotatedTranslatedShapeSettings(metres(x, y, z), fromAngles(rx, ry, rz), s->shape.GetPtr()).Create(), e::Shape::Moved, "moved shape");
}
double jolt_shape_create_scaled(double shape, double sx, double sy, double sz)
{
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return 0;
    JT_NUMBERS(0, sx, sy, sz);
    const Vec3 scale(static_cast<float>(sx), static_cast<float>(sy), static_cast<float>(sz));
    if (scale.Abs().ReduceMin() < 1e-6f || !s->shape->IsValidScale(scale))
    {
        fail(e::Error::InvalidArgument, "this shape can't have the scale %g, %g, %g: balls and capsules need the same number on all axes", sx, sy, sz);
        return 0;
    }
    return addShape(ScaledShapeSettings(s->shape.GetPtr(), scale).Create(), e::Shape::Scaled, "scaled shape");
}
double jolt_shape_create_centered(double shape, double x, double y, double z)
{
    const ShapeThing* s = shapeOf(shape);
    if (s == nullptr)
        return 0;
    JT_NUMBERS(0, x, y, z);
    return addShape(OffsetCenterOfMassShapeSettings(metres(x, y, z), s->shape.GetPtr()).Create(), e::Shape::Centered, "centered shape");
}
std::int32_t jolt_shape_destroy(double shape)
{
    Thing* t = thingOf(shape, e::Kind::Shape);
    if (t == nullptr)
        return jolt_last_error_code();
    forgetGlobal(t);
    return succeed();
}

// ---------------------------------------------------------------------------------------------------------------- questions
// The convex shape that has the density, or nullptr. Not through shapes that were made from other ones
static ConvexShape* solidOf(ShapeThing* t)
{
    if (t->type >= e::Shape::Mesh || t->type == e::Shape::Plane)
        return nullptr;
    Shape* s = t->shape;
    while (const Shape* inner = innerOf(s))
        s = const_cast<Shape*>(inner);
    return s->GetType() == EShapeType::Convex ? static_cast<ConvexShape*>(s) : nullptr;
}
// Jolt takes a tapered capsule for the box around it. This is the part of that box it really fills
static float filled(const ConvexShape* c)
{
    if (c->GetSubType() != EShapeSubType::TaperedCapsule)
        return 1;
    const TaperedCapsuleShape* t = static_cast<const TaperedCapsuleShape*>(c);
    const float a = t->GetBottomRadius(), b = t->GetTopRadius(), h = 2 * t->GetHalfHeight(), s = (a - b) / h, k = 1 - s * s; // s: how much the side leans
    const float middle = h * k * k * (a * a + a * b + b * b) / 3, below = Square(a * (1 + s)) * a * (2 - s) / 3, above = Square(b * (1 - s)) * b * (2 + s) / 3;
    return JPH_PI * (middle + below + above) / t->GetVolume();
}
double jolt_shape_get(double shape, std::int32_t param)
{
    ShapeThing* t = static_cast<ShapeThing*>(thingOf(shape, e::Kind::Shape));
    if (t == nullptr)
        return 0;
    if (param == e::ShapeParam::Type)
        return t->type;
    if (param == e::ShapeParam::Parts)
        return t->shape != nullptr && isCompound(t->shape) ? static_cast<const CompoundShape*>(t->shape.GetPtr())->GetNumSubShapes() : static_cast<double>(t->parts.size());
    if (peekShape(shape) == nullptr)
        return 0;
    const double u = static_cast<double>(gUnits);
    switch (param)
    {
        case e::ShapeParam::Density:
        {
            const ConvexShape* c = solidOf(t);
            return c != nullptr ? static_cast<double>(c->GetDensity() / filled(c)) : onlyStatic(t->shape) || !(t->shape->GetVolume() > 0) ? 0 : static_cast<double>(t->shape->GetMassProperties().mMass / t->shape->GetVolume());
        }
        case e::ShapeParam::Mass: return onlyStatic(t->shape) ? 0 : static_cast<double>(t->shape->GetMassProperties().mMass);
        case e::ShapeParam::Volume:
        {
            const ConvexShape* c = solidOf(t);
            return onlyStatic(t->shape) ? 0 : static_cast<double>(t->shape->GetVolume() * (c != nullptr ? filled(c) : 1.0f)) * u * u * u;
        }
        case e::ShapeParam::Triangles:
        {
            Shape::VisitedShapes seen;
            return t->shape->GetStatsRecursive(seen).mNumTriangles;
        }
        case e::ShapeParam::Bytes:
        {
            Shape::VisitedShapes seen;
            return static_cast<double>(t->shape->GetStatsRecursive(seen).mSizeBytes);
        }
        case e::ShapeParam::InnerRadius: return units(t->shape->GetInnerRadius());
        default: fail(e::Error::InvalidArgument, "%d is not a JoltShapeParam", param); return 0;
    }
}
std::int32_t jolt_shape_set(double shape, std::int32_t param, double value)
{
    ShapeThing* t = peekShape(shape);
    if (t == nullptr)
        return jolt_last_error_code();
    if (param != e::ShapeParam::Density)
        return param < 0 || param > e::ShapeParam::InnerRadius ? fail(e::Error::InvalidArgument, "%d is not a JoltShapeParam", param) : fail(e::Error::NotSupported, "this JoltShapeParam can only be read");
    ConvexShape* c = solidOf(t);
    if (c == nullptr)
        return fail(e::Error::NotSupported, "set the density of the simple shapes this one is made of, or JoltBodyParam.Mass");
    if (t->used)
        return fail(e::Error::Busy, "this shape is in use: set the density first, or JoltBodyParam.Mass");
    if (!inRange(value, 1e-6, 1e9, "Density"))
        return e::Error::InvalidArgument;
    c->SetDensity(static_cast<float>(value) * filled(c));
    return succeed();
}
std::optional<gm_structs::JoltBounds> jolt_shape_get_bounds(double shape)
{
    const ShapeThing* t = peekShape(shape);
    if (t == nullptr)
        return std::nullopt;
    AABox box = t->shape->GetLocalBounds();
    box.Translate(t->shape->GetCenterOfMass());
    if (t->type == e::Shape::HeightField) // inside it is a square
    {
        const HeightFieldShape* field = fieldOf(shape);
        const float cell = box.mMax.GetX() / static_cast<float>(field->GetSampleCount() - 1);
        box.mMax.SetX(cell * static_cast<float>(columnsOf(field) - 1));
        box.mMax.SetY(cell * static_cast<float>(rowsOf(field) - 1));
    }
    return boundsOut(box);
}

// ---------------------------------------------------------------------------------------------------------------- files
namespace
{
constexpr std::uint32_t kMagic = 0x53544a47; // "GJTS"
constexpr int kHeader = 24;                   // magic, version, type, bytes of data, hash of the data (64 bits)
} // namespace
static bool pack(double shape, Bytes& out, int& type)
{
    const ShapeThing* t = peekShape(shape);
    if (t == nullptr)
        return false;
    Shape::ShapeToIDMap shapes;
    Shape::MaterialToIDMap materials;
    t->shape->SaveWithChildren(out, shapes, materials);
    type = t->type;
    return true;
}
std::int32_t jolt_shape_count_bytes(double shape)
{
    Bytes b;
    int type;
    return pack(shape, b, type) ? static_cast<int>(b.data.size()) + kHeader : 0;
}
std::int32_t jolt_shape_write(double shape, GMBuf buffer, std::int32_t offset)
{
    Bytes b;
    int type;
    if (!pack(shape, b, type))
        return 0;
    std::uint8_t* p = bytesAt(buffer, offset, b.data.size() + kHeader);
    if (p == nullptr)
        return 0;
    Writer w{p};
    const std::uint64_t h = hashBytes(b.data.data(), b.data.size());
    w.u32(kMagic);
    w.s32(1);
    w.s32(type);
    w.u32(static_cast<std::uint32_t>(b.data.size()));
    std::memcpy(w.p, &h, 8);
    std::memcpy(p + kHeader, b.data.data(), b.data.size());
    webWritten(p, b.data.size() + kHeader);
    return static_cast<int>(b.data.size()) + kHeader;
}
double jolt_shape_read(GMBuf buffer, std::int32_t offset, std::int32_t size)
{
    succeed();
    if (!start())
        return 0;
    const std::uint8_t* p = bytesAt(buffer, offset, static_cast<std::uint64_t>(std::max(size, kHeader)));
    if (p == nullptr)
        return 0;
    webReading(p, static_cast<std::size_t>(std::max(size, kHeader)));
    std::uint32_t head[4];
    std::uint64_t h;
    std::memcpy(head, p, 16);
    std::memcpy(&h, p + 16, 8);
    if (head[0] != kMagic || head[1] != 1 || head[2] > e::Shape::Empty || static_cast<std::uint64_t>(head[3]) + kHeader > static_cast<std::uint64_t>(size) || hashBytes(p + kHeader, head[3]) != h)
    {
        fail(e::Error::InvalidData, "these bytes are not a whole shape of jolt_shape_write");
        return 0;
    }
    Bytes b;
    b.data.assign(p + kHeader, p + kHeader + head[3]);
    Shape::IDToShapeMap shapes;
    Shape::IDToMaterialMap materials;
    const Shape::ShapeResult result = Shape::sRestoreWithChildren(b, shapes, materials);
    if (result.HasError() || b.bad || result.Get() == nullptr)
    {
        fail(e::Error::InvalidData, "this shape can't be read: %s", result.HasError() ? result.GetError().c_str() : "it ends too early");
        return 0;
    }
    return addShape(result.Get(), static_cast<int>(head[2]));
}

std::int32_t jolt_shape_count_vertices(double shape)
{
    const ShapeThing* t = peekShape(shape);
    return t == nullptr ? 0 : writeTriangles(t->shape, nullptr);
}
std::int32_t jolt_shape_write_mesh(double shape, GMBuf buffer, std::int32_t offset)
{
    const ShapeThing* t = peekShape(shape);
    if (t == nullptr)
        return 0;
    std::vector<Float3> corners;
    collectTriangles(t->shape, everywhere(), corners, ~std::size_t(0));
    std::uint8_t* p = bytesAt(buffer, offset, corners.size() * 36);
    if (p == nullptr || corners.empty())
        return 0;
    const int n = writeVertices(corners, p);
    webWritten(p, corners.size() * 36);
    return n;
}
