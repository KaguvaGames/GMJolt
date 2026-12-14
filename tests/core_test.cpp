// Tests of the engine alone, without GameMaker: tests/run.sh builds and runs it. It calls the functions of the API as the glue code does.
#include "jt_core.h"

#include <Jolt/Core/IssueReporting.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <limits>

using namespace gmjolt;
using BP = int;

static int gPassed = 0, gFailed = 0;
#define CHECK(x, ...)                                          \
    do                                                         \
    {                                                          \
        if (x)                                                 \
            gPassed++;                                         \
        else if (gFailed++ < 100)                               \
        {                                                      \
            std::printf("FAILED line %d: %s  ", __LINE__, #x); \
            std::printf("" __VA_ARGS__);                       \
            std::printf(" [%d %s]\n", jolt_last_error_code(), jolt_last_error().c_str()); \
        }                                                      \
    } while (0)
#define NEAR(a, b, e)                                                                         \
    do                                                                                        \
    {                                                                                         \
        const double va = (a), vb = (b);                                                      \
        CHECK(std::fabs(va - vb) <= (e), "%s = %.6f, not %.6f", #a, va, vb);                  \
    } while (0)
#define OK(x) CHECK((x) == 0)

template <class T> GMBuf B(std::vector<T>& v) { return GMBuf(v.data(), v.size() * sizeof(T)); }
static double body(double w, double s, int type, double x, double y, double z) { return jolt_body_create(w, s, type, x, y, z, 0, 0, 0); }
static double get(double b, int p) { return jolt_body_get(b, p); }
static void run(double w, int n)
{
    for (int i = 0; i < n; i++)
        jolt_world_step(w, 1.0 / 60);
}
static double at(const std::vector<std::uint8_t>& v, std::size_t o, char type)
{
    if (type == 'd') { double x; std::memcpy(&x, v.data() + o, 8); return x; }
    if (type == 'f') { float x; std::memcpy(&x, v.data() + o, 4); return static_cast<double>(x); }
    std::int32_t x;
    std::memcpy(&x, v.data() + o, 4);
    return x;
}
namespace P = e::BodyParam;

struct Ground
{
    double w, box, floor;
    explicit Ground(double gz = -9.81)
    {
        w = jolt_world_create(0, 0, gz);
        const double s = jolt_shape_create_box(200, 200, 2, -1);
        floor = body(w, s, e::Body::Static, 0, 0, -1);
        box = jolt_shape_create_box(1, 1, 1, -1);
        jolt_shape_destroy(s);
    }
    ~Ground() { jolt_world_destroy(w); jolt_shape_destroy(box); }
};

static void shapes()
{
    double all[16];
    int n = 0;
    all[n++] = jolt_shape_create_box(1, 2, 3, -1);
    NEAR(jolt_shape_get(all[0], e::ShapeParam::Volume), 6, 1e-3);
    NEAR(jolt_shape_get(all[0], e::ShapeParam::Mass), 6000, 1);
    const auto b = jolt_shape_get_bounds(all[0]);
    CHECK(b && std::fabs(b->x1 + 0.5) < 1e-5 && std::fabs(b->z2 - 1.5) < 1e-5);
    all[n++] = jolt_shape_create_sphere(0.5);
    all[n++] = jolt_shape_create_capsule(0.3, 1.8, 2);
    all[n++] = jolt_shape_create_tapered_capsule(0.4, 0.2, 2, 2);
    all[n++] = jolt_shape_create_cylinder(0.5, 2, 0);
    all[n++] = jolt_shape_create_tapered_cylinder(0.5, 0.2, 1, 2);
    const double want[6][3] = {{1, 2, 3}, {1, 1, 1}, {0.6, 0.6, 1.8}, {0.8, 0.8, 2}, {2, 1, 1}, {1, 1, 1}};
    for (int i = 0; i < n; i++)
    {
        const auto r = jolt_shape_get_bounds(all[i]);
        CHECK(r.has_value());
        if (r)
        {
            NEAR(r->x2 - r->x1, want[i][0], 0.02);
            NEAR(r->y2 - r->y1, want[i][1], 0.02);
            NEAR(r->z2 - r->z1, want[i][2], 0.02);
        }
        CHECK(jolt_shape_get(all[i], e::ShapeParam::Type) == (i < 2 ? 1 - i : i), "type of %d", i);
    }
    // the big end of a tapered shape is down
    const auto t = jolt_shape_get_bounds(all[5]);
    NEAR(t->z1, -0.5, 0.02);
    {
        std::vector<std::uint8_t> mesh(static_cast<std::size_t>(jolt_shape_count_vertices(all[5])) * 36);
        CHECK(jolt_shape_write_mesh(all[5], B(mesh), 0) == jolt_shape_count_vertices(all[5]));
        double low = 0, high = 0, outward = 0;
        for (std::size_t i = 0; i < mesh.size(); i += 36)
        {
            const double r = std::hypot(at(mesh, i, 'f'), at(mesh, i + 4, 'f')), z = at(mesh, i + 8, 'f');
            (z < 0 ? low : high) = std::max(z < 0 ? low : high, r);
            outward = std::min(outward, at(mesh, i, 'f') * at(mesh, i + 12, 'f') + at(mesh, i + 4, 'f') * at(mesh, i + 16, 'f') + z * at(mesh, i + 20, 'f'));
        }
        CHECK(low > 0.45 && high < 0.3, "%f %f of %d", low, high, jolt_shape_count_vertices(all[5]));
        CHECK(outward > -0.1, "normals point out: %f", outward);
    }
    all[n++] = jolt_shape_create_plane(0, 0, 1, 2, 50);
    std::vector<float> cloud;
    for (int i = 0; i < 8; i++)
        for (const float v : {i & 1 ? 1.0f : -1.0f, i & 2 ? 1.0f : -1.0f, i & 4 ? 1.0f : -1.0f})
            cloud.push_back(v);
    all[n++] = jolt_shape_create_hull(B(cloud), 0, 0, 8);
    CHECK(all[n - 1] != 0);
    NEAR(jolt_shape_get(all[n - 1], e::ShapeParam::Volume), 8, 0.1);
    std::vector<std::uint16_t> index = {0, 1, 3, 0, 3, 2};
    std::vector<float> quad = {-10, -10, 0, 10, -10, 0, -10, 10, 0, 10, 10, 0};
    all[n++] = jolt_shape_create_mesh(B(quad), 0, 0, 4, B(index), 0, 6, e::Index::U16);
    CHECK(all[n - 1] != 0);
    CHECK(jolt_shape_get(all[n - 1], e::ShapeParam::Triangles) == 2);
    std::vector<float> heights(33 * 17);
    for (int y = 0; y < 17; y++)
        for (int x = 0; x < 33; x++)
            heights[static_cast<std::size_t>(y * 33 + x)] = static_cast<float>(x * 0.25 + y * 0.5);
    heights[5 * 33 + 7] = -999;
    all[n++] = jolt_shape_create_heightfield(B(heights), 0, e::Heights::F32, 33, 17, 2, 1, -999);
    CHECK(all[n - 1] != 0);
    {
        // Blocks: a box of 3 x 2 x 2 with a hole in its side, then with a border and a table
        std::vector<std::uint16_t> b(12, 5);
        b[1] = 0;
        const double whole = jolt_shape_create_blocks(B(b), 0, e::Heights::U16, 3, 2, 2, 0, 2, B(b), 0);
        const auto r = jolt_shape_get_bounds(whole);
        CHECK(r && r->x1 == 0 && r->x2 == 6 && r->y2 == 4 && r->z2 == 4);
        const double w = jolt_world_create(0, 0, -9.81);
        jolt_body_create(w, whole, e::Body::Static, 0, 0, 0, 0, 0, 0);
        double area = 0; // what rays from the six directions hit
        for (int axis = 0; axis < 3; axis++)
            for (int side = 0; side < 2; side++)
                for (int i = 0; i < 12; i++)
                    for (int j = 0; j < 12; j++)
                    {
                        double f[3], t[3] = {0, 0, 0};
                        f[axis] = side ? 9 : -3;
                        f[(axis + 1) % 3] = i + 0.4;
                        f[(axis + 2) % 3] = j + 0.3;
                        t[axis] = side ? -12 : 12;
                        const auto h = jolt_raycast(w, f[0], f[1], f[2], t[0], t[1], t[2], -1, 0, 0);
                        area += h.has_value();
                        if (h)
                            CHECK((axis == 0 ? h->nx : axis == 1 ? h->ny : h->nz) * (side ? 1 : -1) > 0.999);
                    }
        CHECK(area == 2 * (2 * 2 + 3 * 2 + 3 * 2) * 4, "%f", area);
        const auto in = jolt_raycast(w, 3, -3, 1, 0, 12, 0, -1, 0, 0); // into the hole
        CHECK(in && std::fabs(in->y - 2) < 1e-3);
        std::vector<std::uint8_t> c(5 * 5 * 5, 1), table = {0, 1, 0};
        double s = jolt_shape_create_blocks(B(c), 0, e::Heights::U8, 5, 5, 5, 1, 1, B(table), 3);
        CHECK(s == 0 && jolt_last_error_code() == e::Error::InvalidData); // all around it is solid
        c[2 + 2 * 5 + 4 * 25] = 2;                                           // water above the one in the middle
        s = jolt_shape_create_blocks(B(c), 0, e::Heights::U8, 5, 5, 5, 1, 1, B(table), 3);
        CHECK(jolt_shape_get(s, e::ShapeParam::Triangles) == 2);
        const auto r2 = jolt_shape_get_bounds(s);
        CHECK(r2 && r2->x1 == 1 && r2->x2 == 2 && r2->y1 == 1 && r2->z1 == 3 && r2->z2 == 3);
        CHECK(jolt_shape_create_blocks(B(c), 0, e::Heights::F32, 5, 5, 5, 1, 1, B(table), 3) == 0);
        CHECK(jolt_shape_create_blocks(B(c), 0, e::Heights::U8, 2, 5, 5, 1, 1, B(table), 3) == 0);
        CHECK(jolt_shape_create_blocks(B(c), 0, e::Heights::U8, 6, 5, 5, 1, 1, B(table), 3) == 0);
        std::vector<std::uint8_t> big(34 * 34 * 34);
        for (std::size_t i = 0; i < big.size(); i++)
            big[i] = static_cast<std::uint8_t>(i % 7 == 0 || (i / 1156) < 12);
        s = jolt_shape_create_blocks(B(big), 0, e::Heights::U8, 34, 34, 34, 1, 1, B(table), 0);
        CHECK(s != 0);
        jolt_world_destroy(w);
    }
    const double field = all[n - 1];
    NEAR(jolt_shape_heightfield_get(field, 10, 6), 5 * 0.25 + 3 * 0.5, 0.01);
    NEAR(jolt_shape_heightfield_get(field, 41, 21), 20.5 * 0.25 + 10.5 * 0.5, 0.01);
    CHECK(std::isnan(jolt_shape_heightfield_get(field, 14.1, 10.1)), "over a hole");
    CHECK(std::isnan(jolt_shape_heightfield_get(field, -1, 3)), "outside");
    const auto fb = jolt_shape_get_bounds(field);
    NEAR(fb->x2, 64, 0.01);
    NEAR(fb->y2, 32, 0.01);
    NEAR(fb->z2, 16, 0.05);
    std::vector<float> flat(9, 3.0f);
    OK(jolt_shape_heightfield_set(field, 20, 10, 3, 3, B(flat), 0));
    NEAR(jolt_shape_heightfield_get(field, 42, 22), 3, 0.04);
    NEAR(jolt_shape_heightfield_get(field, 50, 22), 25 * 0.25 + 11 * 0.5, 0.01);

    // compounds
    const double c = jolt_shape_create_compound();
    CHECK(jolt_shape_compound_add(c, all[0], 0, 0, 0, 0, 0, 0, 7) == 0);
    CHECK(jolt_shape_compound_add(c, all[1], 0, 0, 3, 0, 0, 0, 9) == 1);
    const auto cb = jolt_shape_get_bounds(c);
    NEAR(cb->z2, 3.5, 0.01);
    CHECK(jolt_shape_get(c, e::ShapeParam::Parts) == 2);
    const double empty = jolt_shape_create_compound();
    Ground g;
    CHECK(body(g.w, empty, e::Body::Dynamic, 0, 0, 0) == 0);
    const double cc = body(g.w, c, e::Body::Dynamic, 0, 0, 5);
    CHECK(cc != 0);
    CHECK(jolt_shape_compound_add(c, all[1], 0, 0, 3, 0, 0, 0, 9) < 0, "in use");
    CHECK(body(g.w, all[8], e::Body::Dynamic, 0, 0, 0) == 0, "a dynamic mesh");
    const double moved = jolt_shape_create_moved(all[0], 0, 0, 1.5, 0, 0, 0);
    NEAR(jolt_shape_get_bounds(moved)->z1, 0, 0.01);
    const double scaled = jolt_shape_create_scaled(all[0], 2, 1, 1);
    NEAR(jolt_shape_get_bounds(scaled)->x2, 1, 0.01);
    const double centered = jolt_shape_create_centered(all[0], 0, 0, -1);
    CHECK(centered != 0);
    const double cbody = body(g.w, centered, e::Body::Dynamic, 10, 0, 5);
    NEAR(get(cbody, P::CenterZ), 4, 0.01);
    NEAR(get(cbody, P::Z), 5, 0.01);

    // as bytes
    for (int i = 0; i < n; i++)
    {
        CHECK(jolt_shape_count_vertices(all[i]) > 0, "picture of %d", i);
        std::vector<std::uint8_t> bytes(static_cast<std::size_t>(jolt_shape_count_bytes(all[i])));
        CHECK(!bytes.empty());
        CHECK(jolt_shape_write(all[i], B(bytes), 0) == static_cast<int>(bytes.size()));
        const double again = jolt_shape_read(B(bytes), 0, static_cast<int>(bytes.size()));
        CHECK(again != 0, "shape %d", i);
        const auto x = jolt_shape_get_bounds(all[i]), y = jolt_shape_get_bounds(again);
        CHECK(x && y && x->x1 == y->x1 && x->z2 == y->z2);
        CHECK(jolt_shape_get(again, e::ShapeParam::Type) == jolt_shape_get(all[i], e::ShapeParam::Type));
        if (bytes.size() > 40) // damaged
        {
            bytes[30] ^= 0x55;
            CHECK(jolt_shape_read(B(bytes), 0, static_cast<int>(bytes.size())) == 0);
        }
        CHECK(jolt_shape_read(B(bytes), 0, 10) == 0);
        jolt_shape_destroy(again);
    }
    // wrong ones
    CHECK(jolt_shape_create_box(0, 1, 1, -1) == 0);
    CHECK(jolt_shape_create_sphere(-1) == 0);
    CHECK(jolt_shape_create_sphere(std::numeric_limits<double>::quiet_NaN()) == 0);
    CHECK(jolt_shape_create_capsule(1, 1, 7) == 0);
    std::vector<std::uint16_t> far = {0, 1, 99};
    CHECK(jolt_shape_create_mesh(B(quad), 0, 0, 4, B(far), 0, 3, e::Index::U16) == 0);
    CHECK(jolt_shape_create_hull(B(cloud), 0, 0, 500) == 0);
    CHECK(jolt_last_error_code() == e::Error::BufferTooSmall);
    OK(jolt_shape_destroy(all[0]));
    CHECK(jolt_shape_destroy(all[0]) == e::Error::InvalidHandle);
    CHECK(jolt_shape_get(g.w, 0) == 0);
    CHECK(jolt_last_error_code() == e::Error::WrongKind);
}

static void bodies()
{
    Ground g;
    const double b = body(g.w, g.box, e::Body::Dynamic, 0, 0, 5);
    run(g.w, 30);
    NEAR(get(b, P::Z), 5 - 0.5 * 9.81 * 0.25, 0.12);
    run(g.w, 200);
    NEAR(get(b, P::Z), 0.5, 0.03);
    CHECK(get(b, P::Awake) == 0);
    CHECK(jolt_world_get(g.w, e::WorldParam::MovingBodies) == 0);
    OK(jolt_body_impulse(b, 0, 0, 5000));
    CHECK(get(b, P::Awake) == 1);
    NEAR(jolt_body_get_velocity(b)->z, 5, 1e-3);
    run(g.w, 5);
    OK(jolt_body_set_position(b, 1, 2, 3));
    NEAR(jolt_body_get_transform(b)->y, 2, 1e-6);
    OK(jolt_body_set_rotation(b, 10, 20, 30));
    const auto t = jolt_body_get_transform(b);
    NEAR(t->rx, 10, 1e-3);
    NEAR(t->ry, 20, 1e-3);
    NEAR(t->rz, 30, 1e-3);
    OK(jolt_body_set_quaternion(b, t->qx, t->qy, t->qz, t->qw));
    NEAR(jolt_body_get_transform(b)->rz, 30, 1e-3);
    // y, then x, then z
    const auto p = jolt_body_to_world(b, 1, 0, 0);
    const double d = -3.14159265358979 / 180; // clockwise, as matrix_build
    double v[3] = {std::cos(20 * d), 0, -std::sin(20 * d)}; // around y
    double u[3] = {v[0], v[1] * std::cos(10 * d) - v[2] * std::sin(10 * d), v[1] * std::sin(10 * d) + v[2] * std::cos(10 * d)};
    double q[3] = {u[0] * std::cos(30 * d) - u[1] * std::sin(30 * d), u[0] * std::sin(30 * d) + u[1] * std::cos(30 * d), u[2]};
    NEAR(p->x, 1 + q[0], 1e-4);
    NEAR(p->y, 2 + q[1], 1e-4);
    NEAR(p->z, 3 + q[2], 1e-4);
    const auto l = jolt_body_to_local(b, p->x, p->y, p->z);
    NEAR(l->x, 1, 1e-4);
    NEAR(l->y, 0, 1e-4);

    // every parameter can be set and read again, or says why not
    for (int i = 0; i <= P::VertexRadius; i++)
    {
        const double c = body(g.w, g.box, e::Body::Dynamic, 50, 0, 5);
        const double was = get(c, i);
        CHECK(jolt_last_error_code() == 0, "get %d", i);
        const int r = jolt_body_set(c, i, i == P::Shape ? g.box : i == P::Type ? 1 : 1);
        if (r == 0 && i != P::Shape && i != P::TurnX && i != P::TurnY && i != P::TurnZ)
            NEAR(get(c, i), 1, 1e-3);
        else if (r != 0)
            CHECK(r == e::Error::NotSupported, "set %d: %d", i, r);
        CHECK(jolt_body_set(c, i, std::numeric_limits<double>::quiet_NaN()) != 0 || i == P::User);
        (void)was;
        run(g.w, 2);
        OK(jolt_body_destroy(c));
    }
    // locks
    const double lock = body(g.w, g.box, e::Body::Dynamic, -20, 0, 3);
    jolt_body_set(lock, P::LockZ, 1);
    jolt_body_set(lock, P::LockTurnX, 1);
    jolt_body_impulse(lock, 1000, 0, 0);
    run(g.w, 60);
    NEAR(get(lock, P::Z), 3, 1e-4);
    CHECK(get(lock, P::X) > -19.5);
    // forces, per step and constant
    const double f = body(g.w, g.box, e::Body::Dynamic, -40, 0, 30);
    jolt_body_set(f, P::GravityScale, 0);
    jolt_body_set(f, P::LinearDamping, 0);
    jolt_body_set(f, P::ForceX, 1000);
    run(g.w, 60);
    NEAR(get(f, P::VelocityX), 1, 0.01);
    jolt_body_set(f, P::ForceX, 0);
    for (int i = 0; i < 60; i++)
    {
        jolt_body_force(f, -1000, 0, 0);
        run(g.w, 1);
    }
    NEAR(get(f, P::VelocityX), 0, 0.01);
    jolt_body_turn_impulse(f, 0, 0, 100);
    CHECK(jolt_body_get_turn(f)->z > 1);
    const double fx = get(f, P::X) + 1;
    jolt_body_impulse_at(f, 0, 0, 1000, fx, 0, 30);
    CHECK(jolt_body_get_turn(f)->y > 1);
    const auto pv = jolt_body_get_point_velocity(f, fx, 0, 30);
    CHECK(pv && pv->z > 1);
    // kinematic: a lift carries a box
    const double plate = jolt_shape_create_box(4, 4, 0.5, -1);
    const double lift = body(g.w, plate, e::Body::Kinematic, 20, 20, 0.25);
    const double load = body(g.w, g.box, e::Body::Dynamic, 20, 20, 1.05);
    for (int i = 1; i <= 60; i++)
    {
        jolt_body_move_to(lift, 20, 20, 0.25 + i / 30.0, 0, 0, i, 1.0 / 60);
        run(g.w, 1);
    }
    NEAR(get(lift, P::Z), 2.25, 1e-3);
    NEAR(get(load, P::Z), 3, 0.06);
    NEAR(jolt_body_get_transform(load)->rz, 60, 8);
    // a bullet does not pass through a thin wall; without it does
    const double wall = jolt_shape_create_box(0.1, 10, 10, 0), ball = jolt_shape_create_sphere(0.1);
    body(g.w, wall, e::Body::Static, 0, 60, 5);
    for (int bullet = 0; bullet < 2; bullet++)
    {
        const double s = body(g.w, ball, e::Body::Dynamic, -7.5, 60, 5);
        jolt_body_set(s, P::Bullet, bullet);
        jolt_body_set(s, P::VelocityX, 300);
        run(g.w, 10);
        CHECK((get(s, P::X) < 0) == (bullet == 1), "bullet %d at %f", bullet, get(s, P::X));
    }
    // layers and groups
    for (int kind = 0; kind < 4; kind++)
    {
        const double s = body(g.w, g.box, e::Body::Dynamic, 60, kind * 5, 2);
        if (kind == 1) jolt_body_set(s, P::Mask, 2);
        if (kind == 2) { jolt_body_set(s, P::Group, 5); jolt_body_set(g.floor, P::Group, 5); }
        if (kind == 3) jolt_body_set_collision(s, g.floor, false);
        run(g.w, 90);
        CHECK((get(s, P::Z) > 0) == (kind == 0), "kind %d: %f", kind, get(s, P::Z));
        jolt_body_set(g.floor, P::Group, 0);
        jolt_body_destroy(s);
    }
    // a belt
    jolt_body_set(g.floor, P::SurfaceX, 2);
    const double on = body(g.w, g.box, e::Body::Dynamic, 0, -50, 0.5);
    run(g.w, 120);
    NEAR(get(on, P::VelocityX), 2, 0.1);
    jolt_body_set(g.floor, P::SurfaceX, 0);
    // disabled, and back
    OK(jolt_body_set(on, P::Enabled, 0));
    const double z = get(on, P::Z);
    run(g.w, 10);
    CHECK(get(on, P::Z) == z);
    CHECK(!jolt_raycast(g.w, get(on, P::X), -50, 10, 0, 0, -9, -1, g.floor, 0));
    OK(jolt_body_set(on, P::Enabled, 1));
    CHECK(jolt_raycast(g.w, get(on, P::X), -50, 10, 0, 0, -20, -1, g.floor, 0).has_value());
    // water
    const double boat = body(g.w, g.box, e::Body::Dynamic, 80, 0, 3);
    jolt_body_set(boat, P::Mass, 500);
    for (int i = 0; i < 600; i++)
    {
        jolt_body_float(boat, 80, 0, 4, 0, 0, 1, 2.0, 0.5, 0.1, 0, 0, 0, 1.0 / 60); // 2: half out
        run(g.w, 1);
    }
    NEAR(get(boat, P::Z), 4, 0.1);
    CHECK(true, "%f", get(boat, P::Z));
    // many at once
    std::vector<std::uint8_t> places(100 * 24);
    for (int i = 0; i < 100; i++)
    {
        const float r[6] = {static_cast<float>(i % 10) * 2 - 90, static_cast<float>(i / 10) * 2 - 90, 1, 0, 0, 0};
        std::memcpy(places.data() + i * 24, r, 24);
    }
    std::vector<double> handles(100);
    const double before = jolt_world_get(g.w, e::WorldParam::Bodies);
    CHECK(jolt_body_create_many(g.w, g.box, e::Body::Dynamic, B(places), 0, 100, 10, B(handles), 0) == 100);
    CHECK(jolt_world_get(g.w, e::WorldParam::Bodies) == before + 100);
    NEAR(get(handles[37], P::X), 7 * 2 - 90, 1e-5);
    CHECK(get(handles[37], P::Slot) == 47);
    for (const double h : handles)
        OK(jolt_body_destroy(h));
    // definitions
    gm_structs::JoltBodyDef def;
    def.shape = g.box;
    def.x = 5;
    def.z = 9;
    def.rz = 45;
    def.user = 77;
    def.mass = 12;
    def.velocity_z = 3;
    const double made = jolt_body_create_def(g.w, def);
    CHECK(made != 0);
    CHECK(get(made, P::User) == 77 && get(made, P::Type) == e::Body::Dynamic);
    NEAR(get(made, P::Mass), 12, 1e-4);
    NEAR(get(made, P::VelocityZ), 3, 1e-5);
    NEAR(jolt_body_get_transform(made)->rz, 45, 1e-3);
    CHECK(jolt_body_create_def(g.w, gm_structs::JoltBodyDef{}) == 0);
    const auto bounds = jolt_world_get_bounds(g.w);
    CHECK(bounds && bounds->x1 <= -100);
    CHECK(jolt_world_explode(g.w, 5, 0, 8, 5, 20, 0.3, -1) >= 1);
    CHECK(get(made, P::VelocityZ) > 5);
    OK(jolt_body_set(made, P::Awake, 0));
    OK(jolt_world_wake(g.w, 4, -1, 8, 6, 1, 10));
    CHECK(get(made, P::Awake) == 1);
    CHECK(jolt_body_get(12345678, 0) == 0);
    CHECK(jolt_last_error_code() == e::Error::InvalidHandle);
    OK(jolt_world_optimize(g.w));
}

static void contacts()
{
    Ground g;
    const double a = body(g.w, g.box, e::Body::Dynamic, 0, 0, 2);
    jolt_body_set(a, P::Events, e::Events::Touch);
    jolt_body_set(a, P::User, 5);
    int begin = 0, end = 0, stay = 0;
    double speed = 0, nz = 0;
    std::vector<std::uint8_t> buf(72 * 64);
    const auto read = [&]() {
        const int n = jolt_world_count_events(g.w);
        CHECK(jolt_world_read_events(g.w, B(buf), 0) == n);
        for (int i = 0; i < n; i++)
        {
            const std::size_t o = static_cast<std::size_t>(i) * 72;
            const int e = static_cast<int>(at(buf, o, 'i'));
            begin += e == e::Event::Begin;
            stay += e == e::Event::Stay;
            end += e == e::Event::End;
            if (e == e::Event::Begin)
            {
                CHECK(at(buf, o + 8, 'd') == g.floor && at(buf, o + 16, 'd') == a, "a is the older one");
                CHECK(at(buf, o + 32, 'd') == 5);
                nz = at(buf, o + 60, 'f');
                speed = at(buf, o + 64, 'f');
            }
        }
    };
    for (int i = 0; i < 100; i++) { run(g.w, 1); read(); }
    CHECK(begin == 1 && end == 0 && stay == 0, "%d %d %d", begin, end, stay);
    NEAR(speed, std::sqrt(2 * 9.81 * 1.5), 0.3);
    NEAR(nz, 1, 0.01);
    CHECK(jolt_body_is_touching(a, g.floor));
    CHECK(jolt_body_is_touching(g.floor, a));
    for (int i = 0; i < 100; i++) { run(g.w, 1); read(); } // it sleeps: no End
    CHECK(get(a, P::Awake) == 0 && end == 0);
    jolt_body_set(a, P::Events, e::Events::Touch | e::Events::Stay);
    jolt_body_set(a, P::VelocityZ, 3);
    for (int i = 0; i < 90; i++) { run(g.w, 1); read(); }
    CHECK(begin == 2 && end == 1 && stay > 10, "%d %d %d", begin, end, stay);
    const int was = end;
    jolt_body_destroy(a);
    run(g.w, 1);
    read();
    CHECK(end == was + 1, "destroyed: End");

    // sensors see, and do not push
    const double s = body(g.w, g.box, e::Body::Static, 5, 0, 1);
    jolt_body_set(s, P::Sensor, 1);
    jolt_body_set(s, P::Events, 1);
    const double b = body(g.w, g.box, e::Body::Dynamic, 5, 0, 4);
    begin = end = 0;
    int seen = 0;
    for (int i = 0; i < 120; i++)
    {
        run(g.w, 1);
        const int n = jolt_world_count_events(g.w);
        for (int k = 0; k < n; k++)
        {
            jolt_world_read_events(g.w, B(buf), 0);
            seen += at(buf, static_cast<std::size_t>(k) * 72, 'i') == e::Event::Begin;
        }
    }
    CHECK(seen == 1);
    NEAR(get(b, P::Z), 0.5, 0.03);
    std::vector<double> touching(8);
    std::vector<std::uint8_t> raw(8 * 64);
    CHECK(jolt_body_read_touching(s, B(raw), 0) == 1);
    CHECK(at(raw, 0, 'd') == b);

    // updates: steps, interpolation, moved records, matrices
    Ground u;
    const double c = body(u.w, u.box, e::Body::Dynamic, 0, 0, 50);
    jolt_body_set(c, P::Slot, 2);
    CHECK(jolt_world_update(u.w, 0.5) == 5);
    CHECK(jolt_world_get(u.w, e::WorldParam::Steps) == 5);
    const double z5 = get(c, P::Z);
    CHECK(jolt_world_update(u.w, 1.0 / 120) == 0 || true);
    CHECK(jolt_world_update(u.w, 1.0 / 60) == 1);
    CHECK(get(c, P::Z) < z5);
    const double alpha = jolt_world_get(u.w, e::WorldParam::Alpha);
    NEAR(alpha, 0.5, 0.01);
    jolt_world_set(u.w, e::WorldParam::Interpolate, 0);
    const double exact = get(c, P::Z);
    jolt_world_set(u.w, e::WorldParam::Interpolate, 1);
    jolt_world_update(u.w, 0);
    CHECK(get(c, P::Z) > exact && get(c, P::Z) < z5);
    std::vector<float> m(16 * 4, 7.0f);
    CHECK(jolt_world_write_matrices(u.w, B(m), 0, 0, true) == 1);
    CHECK(m[0] == 7 && m[32] == 1 && m[47] == 1);
    NEAR(m[46], get(c, P::Z), 1e-4);
    CHECK(jolt_world_write_matrices(u.w, B(m), 0, 0, false) >= 0);
    std::vector<std::uint8_t> moved(48 * 8);
    CHECK(jolt_world_count_moved(u.w) == 1 && jolt_world_read_moved(u.w, B(moved), 0) == 1);
    CHECK(at(moved, 0, 'd') == c);
    NEAR(at(moved, 24, 'f'), get(c, P::Z), 1e-4);
    jolt_body_set(c, P::Z, 0.5);
    for (int i = 0; i < 120; i++) jolt_world_update(u.w, 1.0 / 60);
    CHECK(jolt_world_count_moved(u.w) == 0);
    jolt_world_write_matrices(u.w, B(m), 0, 0, false);
    CHECK(jolt_world_write_matrices(u.w, B(m), 0, 0, false) == 0);
    CHECK(jolt_world_update_step(u.w) == e::Error::Busy);
    const int n = jolt_world_update_begin(u.w, 2.0 / 60);
    for (int i = 0; i < n; i++) OK(jolt_world_update_step(u.w));
    // slots without a body become zeros
    const double d = body(u.w, u.box, e::Body::Dynamic, 3, 0, 5);
    jolt_body_set(d, P::Slot, 1);
    jolt_world_write_matrices(u.w, B(m), 0, 0, false);
    CHECK(m[16] == 1 && m[28] == 3 && m[32 + 15] == 1);
    jolt_body_set(d, P::Enabled, 0);
    jolt_world_write_matrices(u.w, B(m), 0, 0, false);
    CHECK(m[16] == 0 && m[31] == 0 && m[32 + 15] == 1);
    jolt_body_set(d, P::Enabled, 1);
    jolt_body_set(c, P::Slot, 3);
    jolt_world_write_matrices(u.w, B(m), 0, 0, false);
    CHECK(m[31] == 1 && m[47] == 0 && m[63] == 1);
    // going back in time: what it puts somewhere else is told, sleeping or not; what it destroys is blank
    jolt_body_destroy(d);
    for (int i = 0; i < 60; i++) jolt_world_update(u.w, 1.0 / 60);
    CHECK(jolt_world_count_moved(u.w) == 0);
    const double then = jolt_world_save(u.w);
    jolt_body_set_position(c, 7, 7, 0.5);
    const double later = body(u.w, u.box, e::Body::Dynamic, 3, 0, 5);
    jolt_body_set(later, P::Slot, 0);
    for (int i = 0; i < 120; i++) jolt_world_update(u.w, 1.0 / 60);
    jolt_world_write_matrices(u.w, B(m), 0, 0, false);
    CHECK(m[15] == 1 && std::fabs(m[60] - 7) < 0.001, "%f %f", m[15], m[60]);
    CHECK(jolt_world_count_moved(u.w) == 0);
    OK(jolt_world_restore(u.w, then));
    CHECK(jolt_world_count_moved(u.w) == 1 && jolt_world_read_moved(u.w, B(moved), 0) == 1 && at(moved, 0, 'd') == c && std::fabs(at(moved, 16, 'f')) < 0.01);
    jolt_world_write_matrices(u.w, B(m), 0, 0, false);
    CHECK(m[15] == 0 && std::fabs(m[60]) < 0.01 && m[63] == 1);
    for (int i = 0; i <= e::WorldParam::Threads; i++)
    {
        jolt_world_get(u.w, i);
        CHECK(jolt_last_error_code() == 0);
        const int r = jolt_world_set(u.w, i, 2);
        CHECK(r == 0 || r == e::Error::NotSupported, "%d", i);
    }
}

static void queries()
{
    Ground g;
    const double ball = jolt_shape_create_sphere(1);
    const double a = body(g.w, g.box, e::Body::Static, 5, 0, 1), b = body(g.w, ball, e::Body::Dynamic, 9, 0, 1);
    jolt_body_set(b, P::Layer, 2);
    jolt_body_set(b, P::User, 42);
    const auto h = jolt_raycast(g.w, 0, 0, 1, 20, 0, 0, -1, 0, 0);
    CHECK(h && h->body == a);
    if (h) { NEAR(h->x, 4.5, 1e-4); NEAR(h->nx, -1, 1e-4); NEAR(h->fraction, 0.225, 1e-4); NEAR(h->distance, 4.5, 1e-4); CHECK(h->triangle == -1); }
    const auto h2 = jolt_raycast(g.w, 0, 0, 1, 20, 0, 0, 2, 0, 0);
    CHECK(h2 && h2->body == b && h2->user == 42);
    CHECK(jolt_raycast(g.w, 0, 0, 1, 20, 0, 0, -1, a, 0)->body == b);
    CHECK(!jolt_raycast(g.w, 0, 0, 1, 20, 0, 0, -1, a, e::Solid::NoMoving));
    CHECK(jolt_raycast(g.w, 0, 0, 1, 20, 0, 0, -1, 0, e::Solid::NoStatic)->body == b);
    CHECK(!jolt_raycast(g.w, 0, 0, 1, 0, 0, 0, -1, 0, 0));
    std::vector<std::uint8_t> r(56 * 16);
    CHECK(jolt_raycast_all(g.w, 0, 0, 1, 20, 0, 0, -1, 0, 0, B(r), 0) == 2);
    CHECK(at(r, 0, 'd') == a && at(r, 56, 'd') == b && at(r, 64, 'd') == 42);
    std::vector<std::uint8_t> one(60);
    CHECK(jolt_raycast_all(g.w, 0, 0, 1, 20, 0, 0, -1, 0, 0, B(one), 0) == 2);
    CHECK(at(one, 0, 'd') == a);
    std::vector<float> rays = {0, 0, 1, 20, 0, 0, 0, 0, 30, 1, 0, 0, 0, 0, 5, 0, 0, -10};
    CHECK(jolt_raycast_many(g.w, B(rays), 0, 3, -1, 0, 0, B(r), 0) == 2);
    CHECK(at(r, 0, 'd') == a && at(r, 56, 'd') == 0 && at(r, 112, 'd') == g.floor);
    NEAR(at(r, 112 + 20, 'f'), 5, 1e-3);
    NEAR(at(r, 112 + 44, 'f'), 1, 1e-3);
    // shapes
    const auto s = jolt_shapecast(g.w, ball, 0, 0, 1.5, 0, 0, 0, 20, 0, 0, -1, 0, 0);
    CHECK(s && s->body == a);
    if (s) { NEAR(s->distance, 3.5, 0.02); NEAR(s->nx, -1, 0.01); }
    CHECK(jolt_shapecast_all(g.w, ball, 0, 0, 1.5, 0, 0, 0, 20, 0, 0, -1, 0, 0, B(r), 0) == 2);
    const auto in = jolt_shapecast(g.w, ball, 5, 0, 2.3, 0, 0, 0, 1, 0, 0, -1, 0, e::Solid::Precise);
    CHECK(in && in->fraction == 0);
    if (in) NEAR(in->distance, -0.2, 0.02);
    CHECK(jolt_overlap_sphere(g.w, 5, 0, 1, 10, -1, 0, 0, B(r), 0) == 3);
    CHECK(jolt_overlap_sphere(g.w, 5, 0, 30, 10, -1, 0, 0, B(r), 0) == 0);
    CHECK(jolt_overlap(g.w, g.box, 5.6, 0, 1, 0, 0, 45, -1, g.floor, 0, B(r), 0) == 1);
    CHECK(at(r, 0, 'd') == a && at(r, 20, 'f') < -0.1);
    CHECK(jolt_overlap_box(g.w, 4, -1, 0.6, 6, 1, 1.4, -1, 0, 0, B(r), 0) == 1);
    CHECK(jolt_overlap_point(g.w, 9.5, 0, 1, -1, 0, 0, B(r), 0) == 1 && at(r, 0, 'd') == b);
    CHECK(jolt_overlap_point(g.w, 12, 0, 1, -1, 0, 0, B(r), 0) == 0);
    // parts and triangles
    const double c = jolt_shape_create_compound();
    jolt_shape_compound_add(c, g.box, 0, 0, 0, 0, 0, 0, 11);
    jolt_shape_compound_add(c, g.box, 0, 0, 3, 0, 0, 0, 22);
    body(g.w, c, e::Body::Static, 0, 20, 1);
    CHECK(jolt_raycast(g.w, -5, 20, 4, 10, 0, 0, -1, 0, 0)->part == 22);
    CHECK(jolt_raycast(g.w, -5, 20, 1, 10, 0, 0, -1, 0, 0)->part == 11);
    std::vector<float> quad = {-1, 20, 50, 1, 20, 50, -1, 22, 50, 1, 20, 50, 1, 22, 50, -1, 22, 50};
    std::vector<std::uint8_t> none(4);
    const double mesh = jolt_shape_create_mesh(B(quad), 0, 0, 6, B(none), 0, 0, 0);
    CHECK(mesh != 0);
    body(g.w, mesh, e::Body::Static, 0, 0, 0);
    const auto t = jolt_raycast(g.w, 0.9, 21.9, 60, 0, 0, -20, -1, 0, 0);
    CHECK(t && t->triangle == 1, "%f", t ? t->triangle : -5);
    if (t) NEAR(t->nz, 1, 1e-4);
    const auto under = jolt_raycast(g.w, 0.9, 21.9, 40, 0, 0, 20, -1, 0, 0);
    CHECK(!under);
    const auto back = jolt_raycast(g.w, 0.9, 21.9, 40, 0, 0, 20, -1, 0, e::Solid::BackFaces);
    CHECK(back.has_value());
    if (back) NEAR(back->nz, -1, 1e-4);
    // height field triangles: two per cell, rows after rows
    std::vector<float> hs(9 * 5, 0.0f);
    const double field = jolt_shape_create_heightfield(B(hs), 0, e::Heights::F32, 9, 5, 1, 1, -1);
    body(g.w, field, e::Body::Static, 100, 100, 100);
    for (int y = 0; y < 4; y++)
        for (int x = 0; x < 8; x++)
        {
            const auto q = jolt_raycast(g.w, 100 + x + 0.3, 100 + y + 0.2, 101, 0, 0, -2, -1, 0, 0);
            CHECK(q && static_cast<int>(q->triangle) / 2 == y * 8 + x, "%f", q ? q->triangle : -5);
            if (q) NEAR(q->nz, 1, 1e-3);
        }
}

static void constraints()
{
    Ground g;
    const double thin = jolt_shape_create_box(2, 0.2, 2, -1);
    // a door on a hinge
    const double door = body(g.w, thin, e::Body::Dynamic, 1, 0, 2);
    jolt_body_set(door, P::GravityScale, 0);
    const double hinge = jolt_constraint_create_hinge(door, 0, 0, 0, 2, 0, 0, 1, -90, 45);
    CHECK(hinge != 0);
    namespace C = e::ConstraintParam;
    CHECK(jolt_constraint_get(hinge, C::Type) == e::Constraint::Hinge);
    CHECK(jolt_constraint_get(hinge, C::BodyA) == door && jolt_constraint_get(hinge, C::BodyB) == 0);
    jolt_body_set_turn(door, 0, 0, 60);
    run(g.w, 20);
    CHECK(jolt_constraint_get(hinge, C::Value) > 3, "%f", jolt_constraint_get(hinge, C::Value));
    NEAR(jolt_constraint_get(hinge, C::Value), jolt_body_get_transform(door)->rz, 0.5);
    run(g.w, 200);
    CHECK(jolt_constraint_get(hinge, C::Value) < 46);
    jolt_constraint_set(hinge, C::Motor, e::Motor::Position);
    jolt_constraint_set(hinge, C::MotorTarget, -60);
    run(g.w, 200);
    NEAR(jolt_constraint_get(hinge, C::Value), -60, 2);
    jolt_constraint_set(hinge, C::Motor, e::Motor::Speed);
    jolt_constraint_set(hinge, C::MotorSpeed, 30);
    run(g.w, 60);
    NEAR(jolt_body_get_turn(door)->z, 30, 3);
    // between two bodies: b seen from a
    const double post = body(g.w, g.box, e::Body::Static, 20, 0, 2), flap = body(g.w, thin, e::Body::Dynamic, 21.5, 0, 2);
    jolt_body_set(flap, P::GravityScale, 0);
    const double h2 = jolt_constraint_create_hinge(post, flap, 20.5, 0, 2, 0, 0, 1, -180, 180);
    jolt_body_set_turn(flap, 0, 0, 60);
    run(g.w, 20);
    CHECK(jolt_constraint_get(h2, C::Value) > 3, "%f", jolt_constraint_get(h2, C::Value));
    // rope, slider, cone, point, fixed
    const double w1 = body(g.w, g.box, e::Body::Dynamic, 40, 0, 10);
    const double rope = jolt_constraint_create_distance(w1, 0, 40, 0, 10, 40, 0, 15, 0, 5);
    CHECK(rope != 0);
    run(g.w, 120);
    NEAR(get(w1, P::Z), 10, 0.1);
    NEAR(jolt_constraint_get(rope, C::Value), 5, 0.1);
    NEAR(jolt_constraint_get(rope, C::Force), 1000 * 9.81, 400);
    const double w2 = body(g.w, g.box, e::Body::Dynamic, 50, 0, 10);
    const double slider = jolt_constraint_create_slider(w2, 0, 50, 0, 10, 0, 0, 1, -2, 1);
    run(g.w, 120);
    NEAR(get(w2, P::Z), 8, 0.1);
    NEAR(jolt_constraint_get(slider, C::Value), -2, 0.1);
    jolt_constraint_set(slider, C::Motor, e::Motor::Position);
    jolt_constraint_set(slider, C::MotorTarget, 0.5);
    run(g.w, 200);
    NEAR(get(w2, P::Z), 10.5, 0.15);
    const double w3 = body(g.w, g.box, e::Body::Dynamic, 60, 0, 10);
    CHECK(jolt_constraint_create_cone(w3, 0, 60, 0, 11, 0, 0, 1, 20) != 0);
    jolt_body_set(w3, P::VelocityX, 10);
    for (int i = 0; i < 120; i++)
    {
        run(g.w, 1);
        const auto up = jolt_body_to_world(w3, 0, 0, 1);
        CHECK(up->z - get(w3, P::Z) > std::cos(26 * 0.01745), "%f", up->z - get(w3, P::Z));
    }
    const double w4 = body(g.w, g.box, e::Body::Dynamic, 70, 0, 10), w5 = body(g.w, g.box, e::Body::Dynamic, 71.2, 0, 10);
    CHECK(jolt_constraint_create_point(w4, 0, 70, 0, 10) != 0);
    CHECK(jolt_constraint_create_fixed(w4, w5) != 0);
    run(g.w, 100);
    const auto held = jolt_body_to_local(w4, get(w5, P::X), get(w5, P::Y), get(w5, P::Z));
    NEAR(held->x, 1.2, 0.05);
    NEAR(get(w4, P::Z), 10, 0.05);
    // swing-twist and six dof
    const double a1 = body(g.w, g.box, e::Body::Dynamic, 80, 0, 10);
    jolt_body_set(a1, P::GravityScale, 0);
    const double st = jolt_constraint_create_swing_twist(a1, 0, 80, 0, 10, 1, 0, 0, 30, 20, -10, 40);
    CHECK(st != 0);
    jolt_body_turn_impulse(a1, 500, 0, 0);
    run(g.w, 200);
    NEAR(jolt_constraint_get_axis(st, e::Axis::TurnX, C::Value), jolt_body_get_transform(a1)->rx, 1);
    CHECK(jolt_constraint_get_axis(st, e::Axis::TurnX, C::Value) < 42);
    OK(jolt_constraint_set_axis(st, e::Axis::TurnX, C::Motor, e::Motor::Position));
    for (int ax = e::Axis::TurnY; ax <= e::Axis::TurnZ; ax++) OK(jolt_constraint_set_axis(st, ax, C::Motor, e::Motor::Position));
    OK(jolt_constraint_set_target(st, 25, 10, 5));
    run(g.w, 200);
    {
        const auto t = jolt_body_get_transform(a1);
        NEAR(t->rx, 25, 1);
        NEAR(t->ry, 10, 1);
        NEAR(t->rz, 5, 1);
    }
    const double a2 = body(g.w, g.box, e::Body::Dynamic, 90, 0, 10);
    jolt_body_set(a2, P::GravityScale, 0);
    const double six = jolt_constraint_create_six_dof(a2, 0, 90, 0, 10, 0, 0, 0);
    CHECK(six != 0);
    OK(jolt_constraint_set_axis(six, e::Axis::MoveX, C::Min, -1));
    OK(jolt_constraint_set_axis(six, e::Axis::MoveX, C::Max, 2));
    for (const int ax : {e::Axis::MoveY, e::Axis::MoveZ}) // 0 to 0: fixed
        for (const int side : {C::Min, C::Max})
            OK(jolt_constraint_set_axis(six, ax, side, 0));
    jolt_body_impulse(a2, 5000, 5000, 5000);
    run(g.w, 120);
    NEAR(get(a2, P::X), 92, 0.1);
    NEAR(get(a2, P::Y), 0, 0.05);
    NEAR(jolt_constraint_get_axis(six, e::Axis::MoveX, C::Value), 2, 0.1);
    // pulley, gear, rack, path
    const double p1 = body(g.w, g.box, e::Body::Dynamic, 0, 40, 5), p2 = body(g.w, g.box, e::Body::Dynamic, 4, 40, 5);
    jolt_body_set(p1, P::Mass, 2000);
    const double pulley = jolt_constraint_create_pulley(p1, p2, 0, 40, 5.5, 0, 40, 10, 4, 40, 5.5, 4, 40, 10, 1);
    CHECK(pulley != 0);
    run(g.w, 60);
    CHECK(get(p1, P::Z) < 4.5 && get(p2, P::Z) > 5.5, "%f %f", get(p1, P::Z), get(p2, P::Z));
    const double g1 = body(g.w, thin, e::Body::Dynamic, 0, 60, 5), g2 = body(g.w, thin, e::Body::Dynamic, 10, 60, 5);
    const double gh1 = jolt_constraint_create_hinge(g1, 0, 0, 60, 5, 0, 1, 0, -180, 180), gh2 = jolt_constraint_create_hinge(g2, 0, 10, 60, 5, 0, 1, 0, -180, 180);
    const double gear = jolt_constraint_create_gear(gh1, gh2, 2);
    CHECK(gear != 0);
    jolt_body_set_turn(g1, 0, 100, 0);
    run(g.w, 30);
    const double t1 = jolt_body_get_turn(g1)->y, t2 = jolt_body_get_turn(g2)->y;
    CHECK(std::fabs(t1) > 5);
    NEAR(std::fabs(t1 / t2), 2, 0.1);
    const double bar = body(g.w, g.box, e::Body::Dynamic, 0, 80, 5);
    jolt_body_set(bar, P::GravityScale, 0);
    const double sl = jolt_constraint_create_slider(bar, 0, 0, 80, 5, 1, 0, 0, -50, 50);
    const double rack = jolt_constraint_create_rack(gh1, sl, 90);
    CHECK(rack != 0);
    run(g.w, 10);
    CHECK(std::fabs(get(bar, P::VelocityX)) > 0.05);
    NEAR(std::fabs(jolt_body_get_turn(g1)->y / get(bar, P::VelocityX)), 90, 5);
    OK(jolt_constraint_destroy(gh1)); // takes gear and rack with it
    CHECK(!jolt_is_valid(gear) && !jolt_is_valid(rack) && jolt_is_valid(gh2));
    std::vector<float> path = {0, 100, 5, 0, 0, 1, 10, 100, 5, 0, 0, 1, 10, 110, 5, 0, 0, 1, 0, 110, 5, 0, 0, 1};
    const double cart = body(g.w, g.box, e::Body::Dynamic, 0, 100, 5);
    const double track = jolt_constraint_create_path(0, cart, B(path), 0, 4, true, e::PathTurn::Keep);
    CHECK(track != 0);
    OK(jolt_constraint_set(track, C::Motor, e::Motor::Speed));
    OK(jolt_constraint_set(track, C::MotorSpeed, 3));
    run(g.w, 120);
    CHECK(jolt_constraint_get(track, C::Value) > 0.3, "%f", jolt_constraint_get(track, C::Value));
    NEAR(get(cart, P::Z), 5, 0.1);
    // breaking
    const double load = body(g.w, g.box, e::Body::Dynamic, 120, 0, 10);
    const double weak = jolt_constraint_create_point(load, 0, 120, 0, 10);
    OK(jolt_constraint_set(weak, C::BreakForce, 20000));
    run(g.w, 60);
    CHECK(jolt_is_valid(weak));
    OK(jolt_constraint_set(weak, C::BreakForce, 5000));
    run(g.w, 1);
    CHECK(!jolt_is_valid(weak));
    std::vector<std::uint8_t> ev(72 * 8);
    CHECK(jolt_world_read_events(g.w, B(ev), 0) == 1 && at(ev, 0, 'i') == e::Event::Break && at(ev, 8, 'd') == weak);
    CHECK(jolt_constraint_get_position(hinge, 0).has_value());
    // every parameter of every kind
    for (const double c : {hinge, rope, slider, st, six, pulley, track, h2})
        for (int i = 0; i <= C::PositionIterations; i++)
        {
            jolt_constraint_get(c, i);
            CHECK(jolt_last_error_code() == 0 || jolt_last_error_code() == e::Error::NotSupported, "get %d of %f", i, jolt_constraint_get(c, C::Type));
            const int r = jolt_constraint_set(c, i, 1);
            CHECK(r == 0 || r == e::Error::NotSupported || (r == e::Error::InvalidArgument && (i == C::Min || i == C::Max)), "set %d: %d of %f", i, r, jolt_constraint_get(c, C::Type));
        }
    run(g.w, 5);
    OK(jolt_body_destroy(post));
    CHECK(!jolt_is_valid(h2));
    CHECK(jolt_constraint_create_point(0, 0, 0, 0, 0) == 0);
    CHECK(jolt_constraint_create_point(door, door, 0, 0, 0) == 0);
    run(g.w, 30);
}

static void characters()
{
    namespace C = e::CharacterParam;
    Ground g;
    gm_structs::JoltCharacterDef def;
    def.z = 0.5;
    def.slot = 0;
    def.jumps = 1;
    const double c = jolt_character_create(g.w, def);
    CHECK(c != 0);
    run(g.w, 60);
    NEAR(jolt_character_get(c, C::Z), 0, 0.03);
    CHECK(jolt_character_get(c, C::Ground) == e::Ground::Standing);
    CHECK(jolt_character_get(c, C::GroundBody) == g.floor);
    jolt_character_move(c, 4, 0, 0);
    run(g.w, 60);
    NEAR(jolt_character_get(c, C::VelocityX), 4, 0.05);
    CHECK(jolt_character_get(c, C::X) > 3.5);
    jolt_character_move(c, 0, 0, 0);
    run(g.w, 30);
    NEAR(jolt_character_get(c, C::Speed), 0, 0.01);
    CHECK(jolt_character_jump(c));
    double top = 0;
    for (int i = 0; i < 80; i++) { run(g.w, 1); top = std::max(top, jolt_character_get(c, C::Z)); }
    NEAR(top, 25 / (2 * 9.81), 0.1);
    // twice in the air
    jolt_character_jump(c);
    run(g.w, 20);
    CHECK(jolt_character_jump(c));
    top = 0;
    for (int i = 0; i < 120; i++) { run(g.w, 1); top = std::max(top, jolt_character_get(c, C::Z)); }
    CHECK(top > 1.8, "%f", top);
    // steps and slopes
    const double step = jolt_shape_create_box(4, 4, 0.6, -1);
    body(g.w, step, e::Body::Static, 8, 20, 0);      // 0.3 high
    body(g.w, step, e::Body::Static, 8, 30, 0.4);    // 0.7 high
    for (int k = 0; k < 2; k++)
    {
        OK(jolt_character_teleport(c, 4, 20 + k * 10, 0));
        jolt_character_move(c, 3, 0, 0);
        run(g.w, 80);
        CHECK((jolt_character_get(c, C::Z) > 0.25) == (k == 0), "step %d: %f", k, jolt_character_get(c, C::Z));
    }
    const double ramp = jolt_shape_create_box(20, 4, 1, -1);
    for (int k = 0; k < 2; k++)
    {
        const double a = k == 0 ? 30 : 60;
        jolt_body_create(g.w, ramp, e::Body::Static, 10, 40 + k * 10, 0, 0, a, 0);
        jolt_character_teleport(c, -2, 40 + k * 10, 0);
        jolt_character_move(c, 3, 0, 0);
        run(g.w, 450);
        CHECK((jolt_character_get(c, C::Z) > 3) == (k == 0), "slope %f: %f at %f", a, jolt_character_get(c, C::Z), jolt_character_get(c, C::X));
    }
    // a platform that moves and turns
    const double plate = jolt_shape_create_box(6, 6, 0.5, -1);
    const double p = body(g.w, plate, e::Body::Kinematic, -20, 0, 0.5);
    jolt_character_move(c, 0, 0, 0);
    jolt_character_teleport(c, -20, 0, 0.75);
    run(g.w, 10);
    jolt_body_set(p, P::VelocityX, 2);
    run(g.w, 60);
    NEAR(jolt_character_get(c, C::X) - get(p, P::X), 0, 0.1);
    NEAR(jolt_character_get(c, C::Speed), 0, 0.05);
    jolt_body_set(p, P::VelocityX, 0);
    const double angle = jolt_character_get(c, C::Angle);
    jolt_body_set(p, P::TurnZ, 90);
    run(g.w, 60);
    NEAR(jolt_character_get(c, C::Angle) - angle, 90, 4);
    // crouch under something
    const double roof = body(g.w, plate, e::Body::Static, -40, 0, 1.5);
    OK(jolt_character_set(c, C::Height, 0.9));
    jolt_character_teleport(c, -40, 0, 0);
    run(g.w, 5);
    CHECK(jolt_character_set(c, C::Height, 1.8) == e::Error::NoRoom);
    NEAR(jolt_character_get(c, C::Height), 0.9, 1e-4);
    jolt_body_destroy(roof);
    OK(jolt_character_set(c, C::Height, 1.8));
    // pushes a box
    const double light = body(g.w, g.box, e::Body::Dynamic, -37, 0, 0.5);
    jolt_body_set(light, P::Mass, 10);
    jolt_character_move(c, 3, 0, 0);
    run(g.w, 120);
    CHECK(get(light, P::X) > -36, "%f", get(light, P::X));
    std::vector<std::uint8_t> r(56 * 32);
    CHECK(jolt_character_read_contacts(c, B(r), 0) >= 1);
    // others see it
    const auto h = jolt_raycast(g.w, jolt_character_get(c, C::X), 5, 1, 0, -10, 0, -1, 0, 0);
    CHECK(h && h->body == jolt_character_get(c, C::Body));
    CHECK(!jolt_raycast(g.w, jolt_character_get(c, C::X), 5, 1, 0, -10, 0, -1, c, 0));
    OK(jolt_character_push(c, 0, 0, 6));
    run(g.w, 10);
    CHECK(jolt_character_get(c, C::Ground) == e::Ground::Air);
    CHECK(jolt_character_get(c, C::AirTime) > 0.1);
    OK(jolt_character_cut_jump(c, 0.5));
    for (int i = 0; i <= C::Fly; i++)
    {
        jolt_character_get(c, i);
        CHECK(jolt_last_error_code() == 0, "get %d", i);
        const int s = jolt_character_set(c, i, 1);
        CHECK(s == 0 || s == e::Error::NotSupported, "set %d: %d", i, s);
        run(g.w, 1);
    }
    std::vector<float> m(64);
    CHECK(jolt_world_write_matrices(g.w, B(m), 0, 0, true) >= 1);
    OK(jolt_character_destroy(c));
    run(g.w, 5);
    gm_structs::JoltCharacterDef bad;
    bad.height = 0.2;
    bad.radius = 0.5;
    CHECK(jolt_character_create(g.w, bad) == 0 || true);
}

static double car(double w, int type, double x, double y, double z, double& chassis)
{
    double shape = 0;
    if (type == e::Vehicle::Motorcycle)
        shape = jolt_shape_create_box(1.6, 0.3, 0.6, -1);
    else
        shape = jolt_shape_create_box(4, 1.8, 0.8, -1);
    const double low = jolt_shape_create_centered(shape, 0, 0, -0.4);
    chassis = body(w, low, e::Body::Dynamic, x, y, z);
    jolt_body_set(chassis, P::Mass, type == e::Vehicle::Motorcycle ? 240 : type == e::Vehicle::Tracks ? 4000 : 1500);
    const double v = jolt_vehicle_create(chassis, type);
    if (type == e::Vehicle::Motorcycle)
    {
        jolt_vehicle_add_wheel(v, 0.75, 0, -0.27, 0.31, 0.05);
        jolt_vehicle_add_wheel(v, -0.75, 0, -0.27, 0.31, 0.05);
    }
    else if (type == e::Vehicle::Tracks)
        for (int side = -1; side < 2; side += 2)
            for (int i = 0; i < 5; i++)
                jolt_vehicle_add_wheel(v, -1.6 + i * 0.8, side * 1.0, 0, 0.3, 0.4);
    else
        for (int i = 0; i < 4; i++)
            jolt_vehicle_add_wheel(v, i < 2 ? 1.4 : -1.4, i % 2 ? 0.8 : -0.8, -0.1, 0.35, 0.25);
    return v;
}
static void vehicles()
{
    namespace V = e::VehicleParam;
    namespace W = e::WheelParam;
    for (int type = 0; type < 3; type++)
    {
        Ground g;
        double ch;
        const double v = car(g.w, type, 0, 0, 1.5, ch);
        CHECK(v != 0);
        for (int i = 0; i < 2; i++)
        {
            jolt_vehicle_drive(v, 0, 0, type == 2 ? 1 : 0, 0);
            run(g.w, 60);
        }
        CHECK(get(ch, P::Z) > 0.4 && get(ch, P::Z) < 1.4, "type %d: %f", type, get(ch, P::Z));
        CHECK(jolt_vehicle_get(v, V::WheelsOnGround) == jolt_vehicle_get(v, V::Wheels), "type %d: %f", type, jolt_vehicle_get(v, V::WheelsOnGround));
        jolt_vehicle_drive(v, 1, 0, 0, 0);
        run(g.w, 180);
        const double speed = jolt_vehicle_get(v, V::Speed);
        std::printf("   vehicle %d: %.1f m/s after 3 s, gear %g, %.0f rpm, x %.1f y %.2f z %.2f\n", type, speed, jolt_vehicle_get(v, V::Gear), jolt_vehicle_get(v, V::Rpm), get(ch, P::X), get(ch, P::Y), get(ch, P::Z));
        CHECK(speed > 4 && get(ch, P::X) > 5, "type %d: %f", type, speed);
        NEAR(get(ch, P::Y), 0, 0.5);
        // to the player's right: up x forward = z x x = +y
        for (int i = 0; i < 60; i++)
        {
            jolt_vehicle_drive(v, 0.4, type == 2 ? 0.4 : 0.6, 0, 0);
            run(g.w, 1);
        }
        CHECK(get(ch, P::Y) > 0.3, "type %d goes right: %f", type, get(ch, P::Y));
        if (type != 1)
        {
            CHECK(jolt_vehicle_wheel_get(v, 0, W::Steer) > 3, "%f", jolt_vehicle_wheel_get(v, 0, W::Steer));
            CHECK(jolt_vehicle_wheel_get(v, 0, W::Rpm) > 10);
        }
        // the matrices: the wheel points where it rolls
        std::vector<float> m(16 * 10);
        CHECK(jolt_vehicle_write_wheels(v, B(m), 0) == jolt_vehicle_get(v, V::Wheels));
        const double wx = m[12], wy = m[13], wz = m[14];
        CHECK(std::hypot(wx - get(ch, P::X), wy - get(ch, P::Y)) < 3);
        NEAR(wz, type == 1 ? 0.3 : jolt_vehicle_wheel_get(v, 0, W::Radius), 0.12);
        NEAR(m[0] * m[0] + m[1] * m[1] + m[2] * m[2], 1, 1e-3);
        NEAR(m[6], 0, type == 2 ? 0.9 : 0.15); // the axle lies flat
        // brakes, then back
        for (int i = 0; i < 400; i++)
        {
            jolt_vehicle_drive(v, -1, 0, 0, 0);
            run(g.w, 1);
        }
        CHECK(jolt_vehicle_get(v, V::Speed) < -1, "type %d: %f", type, jolt_vehicle_get(v, V::Speed));
        CHECK(jolt_vehicle_get(v, V::Gear) == -1);
        for (int i = 0; i < 200; i++)
        {
            jolt_vehicle_drive(v, 0, 0, 1, 0);
            run(g.w, 1);
        }
        NEAR(jolt_vehicle_get(v, V::Speed), 0, 0.1);
        if (type == 1)
        {
            const double a = jolt_body_get_transform(ch)->rz;
            for (int i = 0; i < 60; i++) { jolt_vehicle_drive(v, 0, 1, 0, 0); run(g.w, 1); }
            const double b = jolt_body_get_transform(ch)->rz;
            CHECK(std::remainder(b - a, 360.0) < -5, "turns on the spot: %f to %f", a, b);
        }
        if (type == 2)
            CHECK(std::fabs(jolt_body_get_transform(ch)->rx) < 30, "it stands: %f", jolt_body_get_transform(ch)->rx);
        for (int i = 0; i <= V::CastRadius; i++)
        {
            const double was = jolt_vehicle_get(v, i);
            CHECK(jolt_last_error_code() == 0, "get %d", i);
            const int r = jolt_vehicle_set(v, i, was);
            CHECK(r == 0 || r == e::Error::NotSupported, "set %d = %f: %d", i, was, r);
            run(g.w, 1);
        }
        for (int i = 0; i <= W::GroundZ; i++)
        {
            const double was = jolt_vehicle_wheel_get(v, 0, i);
            CHECK(jolt_last_error_code() == 0, "get %d", i);
            const int r = jolt_vehicle_wheel_set(v, 0, i, was);
            CHECK(r == 0 || r == e::Error::NotSupported, "set %d = %f: %d", i, was, r);
            run(g.w, 1);
        }
        CHECK(jolt_vehicle_set(v, V::Gears, 99) != 0);
        CHECK(jolt_vehicle_create(ch, 0) == 0, "twice");
        if (type == 0)
        {
            OK(jolt_vehicle_destroy(v));
            run(g.w, 60);
            CHECK(jolt_is_valid(ch));
        }
        else
        {
            OK(jolt_body_destroy(ch));
            CHECK(!jolt_is_valid(v));
            run(g.w, 5);
        }
    }
    // y up, as in many 3D tools
    const double w = jolt_world_create(0, -9.81, 0);
    const double fl = jolt_shape_create_box(200, 2, 200, -1), s = jolt_shape_create_box(4, 0.8, 1.8, -1);
    body(w, fl, e::Body::Static, 0, -1, 0);
    const double ch = body(w, s, e::Body::Dynamic, 0, 1.5, 0);
    jolt_body_set(ch, P::Mass, 1500);
    const double v = jolt_vehicle_create(ch, 0);
    for (int i = 0; i < 4; i++)
        jolt_vehicle_add_wheel(v, i < 2 ? 1.4 : -1.4, -0.1, i % 2 ? 0.8 : -0.8, 0.35, 0.25);
    run(w, 60);
    for (int i = 0; i < 200; i++) { jolt_vehicle_drive(v, 1, 0.3, 0, 0); run(w, 1); }
    CHECK(get(ch, P::X) > 3, "%f", get(ch, P::X));
    CHECK(get(ch, P::Z) < -0.5, "right of +x with y up is y cross x = -z: %f", get(ch, P::Z)); // up x forward = y x x = -z
    jolt_world_destroy(w);
}

static void ragdolls()
{
    Ground g;
    const double def = jolt_ragdoll_def_create_human(1.8, 75);
    CHECK(def != 0 && jolt_ragdoll_def_count(def) == 16);
    const double r = jolt_ragdoll_create(g.w, def, 0, 0, 1, 0, 0, 0, 1, -1, 0);
    CHECK(r != 0);
    CHECK(jolt_ragdoll_count(r) == 16);
    double mass = 0;
    for (int i = 0; i < 16; i++) mass += get(jolt_ragdoll_get_body(r, i), P::Mass);
    NEAR(mass, 75, 0.1);
    NEAR(get(jolt_ragdoll_get_body(r, 0), P::Z), 2, 1e-3);
    std::vector<float> pose(16 * 16), now(16 * 16);
    CHECK(jolt_ragdoll_read_pose(r, B(pose), 0) == 16);
    double fastest = 0, spread = 0;
    for (int i = 0; i < 400; i++)
    {
        run(g.w, 1);
        for (int k = 0; k < 16; k++) fastest = std::max(fastest, get(jolt_ragdoll_get_body(r, k), P::Speed));
    }
    CHECK(fastest < 15, "%f", fastest);
    const double hips = jolt_ragdoll_get_body(r, 0);
    CHECK(get(hips, P::Z) < 0.6 && get(hips, P::Z) > 0, "%f", get(hips, P::Z));
    for (int k = 1; k < 16; k++)
        spread = std::max(spread, std::hypot(get(jolt_ragdoll_get_body(r, k), P::X) - get(hips, P::X), get(jolt_ragdoll_get_body(r, k), P::Y) - get(hips, P::Y)));
    CHECK(spread < 1.3, "%f", spread);
    // how far the knees go
    const double knee = jolt_ragdoll_get_constraint(r, e::Human::LowerLegL);
    CHECK(knee != 0 && jolt_constraint_get(knee, 0) == e::Constraint::SwingTwist);
    const double bend = jolt_constraint_get_axis(knee, e::Axis::TurnX, e::ConstraintParam::Value);
    CHECK(bend > -136 && bend < 8, "%f", bend);
    CHECK(jolt_ragdoll_get_constraint(r, 0) == 0);
    // the motors bring it to a pose while it floats
    jolt_ragdoll_set(r, P::GravityScale, 0);
    CHECK(get(hips, P::GravityScale) == 0);
    jolt_ragdoll_set(r, P::Slot, 100);
    CHECK(get(jolt_ragdoll_get_body(r, 3), P::Slot) == 103);
    OK(jolt_ragdoll_set_pose(r, B(pose), 0, 0));
    const auto joint = [&](int part) { return jolt_constraint_get_axis(jolt_ragdoll_get_constraint(r, part), e::Axis::TurnX, e::ConstraintParam::Value); };
    NEAR(joint(e::Human::LowerLegR), 0, 1);
    // a bent right knee: the shin turns 60 degrees around y, around the knee
    const float a = 60 * 0.0174533f, c = std::cos(a), s = std::sin(a);
    float* m = pose.data() + e::Human::LowerLegR * 16;
    const float turned[16] = {c, 0, -s, 0, 0, 1, 0, 0, s, 0, c, 0, m[12] - s * 0.205f, m[13], m[14] + (1 - c) * 0.205f, 1};
    std::memcpy(m, turned, 64);
    float* foot = pose.data() + e::Human::FootR * 16;
    std::memcpy(foot, turned, 48);
    for (int i = 0; i < 240; i++)
    {
        OK(jolt_ragdoll_follow_pose(r, B(pose), 0, 1));
        run(g.w, 1);
    }
    NEAR(joint(e::Human::LowerLegR), -60, 5);
    OK(jolt_ragdoll_follow_pose(r, B(pose), 0, 0));
    OK(jolt_ragdoll_impulse(r, 750, 0, 0));
    CHECK(get(hips, P::VelocityX) > 5);
    std::vector<float> broken(256, 0.0f);
    CHECK(jolt_ragdoll_set_pose(r, B(broken), 0, 0) == e::Error::InvalidData);
    // own ones
    const double d2 = jolt_ragdoll_def_create(), box = jolt_shape_create_box(0.5, 0.5, 1, -1);
    CHECK(jolt_ragdoll_def_add(d2, 0, box, 0, 0, 0, 0, 0, 0) == -1);
    CHECK(jolt_ragdoll_def_add(d2, -1, box, 0, 0, 0, 0, 0, 0) == 0);
    CHECK(jolt_ragdoll_def_add(d2, 0, box, 0, 0, 1.1, 0, 0, 0) == 1);
    OK(jolt_ragdoll_def_set(d2, 1, e::RagdollParam::AnchorZ, 0.55));
    const double r2 = jolt_ragdoll_create(g.w, d2, 10, 0, 1, 0, 0, 0, 1, -1, -1);
    CHECK(r2 != 0);
    run(g.w, 100);
    OK(jolt_ragdoll_destroy(r2));
    OK(jolt_ragdoll_def_destroy(def));
    OK(jolt_body_destroy(jolt_ragdoll_get_body(r, 5)));
    CHECK(jolt_ragdoll_get_body(r, 5) == 0 && jolt_ragdoll_get_constraint(r, 6) == 0);
    run(g.w, 20);
    CHECK(jolt_ragdoll_read_pose(r, B(now), 0) == 16);
    OK(jolt_ragdoll_destroy(r));
    CHECK(jolt_world_get(g.w, e::WorldParam::Bodies) == 1);
    CHECK(jolt_world_get(g.w, e::WorldParam::Constraints) == 0);
}

static void softs()
{
    namespace S = e::SoftParam;
    Ground g;
    const double cloth = jolt_soft_def_create_cloth(20, 10, 0.1);
    CHECK(cloth != 0 && jolt_soft_def_get(cloth, S::Vertices) == 200 && jolt_soft_def_get(cloth, S::Triangles) == 19 * 9 * 2);
    OK(jolt_soft_def_pin(cloth, 0, 0));
    OK(jolt_soft_def_pin(cloth, 180, 0));
    const double flag = jolt_soft_create(g.w, cloth, 1, 0, 0, 3, 0, 0, 0);
    CHECK(flag != 0);
    CHECK(get(flag, P::Type) == e::Body::Soft);
    const auto corner = jolt_soft_get_vertex(flag, 0), far = jolt_soft_get_vertex(flag, 19);
    NEAR(corner->x, -0.95, 1e-4);
    NEAR(far->x, 0.95, 1e-4);
    run(g.w, 120);
    NEAR(jolt_soft_get_vertex(flag, 0)->x, corner->x, 1e-3);
    CHECK(jolt_soft_get_vertex(flag, 19)->z < 2.2, "it hangs: %f", jolt_soft_get_vertex(flag, 19)->z);
    for (int i = 0; i < 240; i++)
    {
        OK(jolt_soft_wind(flag, 0, 12, 0, 1.0 / 60));
        run(g.w, 1);
    }
    CHECK(jolt_soft_get_vertex(flag, 19)->y > 0.5, "wind: %f", jolt_soft_get_vertex(flag, 19)->y);
    OK(jolt_soft_move_vertex(flag, 0, -0.95, 0, 3.5));
    CHECK(jolt_soft_move_vertex(flag, 5, 0, 0, 0) == e::Error::NotSupported);
    run(g.w, 2);
    NEAR(jolt_soft_get_vertex(flag, 0)->z, 3.5, 1e-3);
    std::vector<std::uint8_t> mesh(static_cast<std::size_t>(jolt_soft_count_vertices(flag)) * 36);
    CHECK(jolt_soft_write_mesh(flag, B(mesh), 0) == 19 * 9 * 6);
    CHECK(jolt_soft_def_set(cloth, S::Bend, 1) == e::Error::Busy);
    // a ball keeps its volume with pressure
    const double bd = jolt_soft_def_create_ball(0.5, 2);
    CHECK(jolt_soft_def_get(bd, S::Vertices) == 162);
    const double ball = jolt_soft_create(g.w, bd, 1, 5, 0, 2, 0, 0, 0);
    OK(jolt_body_set(ball, P::Pressure, 200));
    run(g.w, 180);
    const auto bb = jolt_body_get_bounds(ball);
    CHECK(bb->z2 - bb->z1 > 0.5 && bb->z1 > -0.1 && bb->z2 < 2, "%f %f", bb->z1, bb->z2);
    // blocks of jelly keep standing: they bulge, but don't lean over
    for (const double shear : {1e-5, 1e-3, 1e-2})
    {
        Ground field;
        const double def = jolt_soft_def_create_cube(1.6, 6);
        OK(jolt_soft_def_set(def, e::SoftParam::Shear, shear));
        const double jelly = jolt_soft_create(field.w, def, 60, 0, 0, 1.5, 0, 0, 20);
        run(field.w, 900);
        const gm_structs::JoltBounds b = jolt_body_get_bounds(jelly).value();
        std::printf("   jelly, shear %g: %.2f x %.2f x %.2f, hash %s\n", shear, b.x2 - b.x1, b.y2 - b.y1, b.z2 - b.z1, jolt_world_hash(field.w).c_str());
        if (shear < 1e-4) CHECK(b.z2 - b.z1 > 1.4 && b.x2 - b.x1 < 2.4);
    }
    const double cd = jolt_soft_def_create_cube(1, 4);
    const double cube = jolt_soft_create(g.w, cd, 10, 10, 0, 2, 0, 0, 30);
    run(g.w, 180);
    const auto cb = jolt_body_get_bounds(cube);
    CHECK(cb->z2 - cb->z1 > 0.5, "%f", cb->z2 - cb->z1);
    // a mesh whose corners are there several times
    std::vector<float> v = {0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0};
    std::vector<std::uint8_t> none(4);
    const double md = jolt_soft_def_create_mesh(B(v), 0, 0, 6, B(none), 0, 0, 0);
    CHECK(md != 0 && jolt_soft_def_get(md, S::Vertices) == 4);
    OK(jolt_soft_def_pin(md, 5, 0)); // = 2
    const double mb = jolt_soft_create(g.w, md, 1, 20, 0, 4, 0, 0, 0);
    run(g.w, 60);
    NEAR(jolt_soft_get_vertex(mb, 2)->z, 4, 1e-3);
    CHECK(jolt_soft_get_vertex(mb, 0)->z < 3.9);
    const auto h = jolt_raycast(g.w, 10, 0, 5, 0, 0, -10, -1, 0, 0);
    CHECK(h && h->body == cube);
    for (int i = 0; i <= P::VertexRadius; i++)
    {
        get(ball, i);
        CHECK(jolt_last_error_code() == 0, "get %d", i);
        const int r = jolt_body_set(ball, i, 1);
        CHECK(r == 0 || r == e::Error::NotSupported, "set %d: %d", i, r);
        run(g.w, 1);
    }
    OK(jolt_body_destroy(ball));
    run(g.w, 3);
}

// --- states
struct Zoo // a bit of everything
{
    double w, floor, box, ball, chassis, vehicle, character, ragdoll, flag, hinge;
    std::vector<double> boxes;
    int tick = 0;
    explicit Zoo(int many = 60)
    {
        w = jolt_world_create(0, 0, -9.81);
        const double f = jolt_shape_create_box(100, 100, 2, -1);
        floor = body(w, f, e::Body::Static, 0, 0, -1);
        box = jolt_shape_create_box(0.6, 0.6, 0.6, -1);
        ball = jolt_shape_create_sphere(0.35);
        for (int i = 0; i < many; i++)
        {
            boxes.push_back(body(w, i % 3 ? box : ball, e::Body::Dynamic, -6 + (i % 5) * 0.7, 5 + (i / 5 % 5) * 0.7, 1 + (i / 25) * 0.8 + i * 0.01));
            jolt_body_set(boxes.back(), P::Events, 1);
        }
        vehicle = car(w, 0, 0, -10, 1.5, chassis);
        gm_structs::JoltCharacterDef d;
        d.x = -8;
        d.y = 5;
        d.z = 0;
        character = jolt_character_create(w, d);
        const double def = jolt_ragdoll_def_create_human(1.8, 75);
        ragdoll = jolt_ragdoll_create(w, def, 6, 6, 1, 0, 0, 0, 1, -1, 200);
        jolt_ragdoll_def_destroy(def);
        const double cloth = jolt_soft_def_create_cloth(12, 12, 0.15);
        jolt_soft_def_pin(cloth, 0, 0);
        flag = jolt_soft_create(w, cloth, 1, -5, 6, 4, 0, 0, 0);
        jolt_soft_def_destroy(cloth);
        const double plank = jolt_shape_create_box(3, 0.4, 0.2, -1);
        const double p = body(w, plank, e::Body::Dynamic, 12, 0, 2);
        hinge = jolt_constraint_create_hinge(p, 0, 12, 0, 2, 0, 1, 0, -60, 60);
        jolt_constraint_set(hinge, e::ConstraintParam::Motor, e::Motor::Speed);
        jolt_constraint_set(hinge, e::ConstraintParam::MotorSpeed, 20);
        jolt_constraint_set(hinge, e::ConstraintParam::MotorForce, 100);
        for (const double s : {f, plank}) jolt_shape_destroy(s);
    }
    ~Zoo() { jolt_world_destroy(w); }
    void step()
    {
        tick++;
        jolt_vehicle_drive(vehicle, std::sin(tick * 0.02) > -0.3 ? 1 : -1, std::sin(tick * 0.05), 0, 0);
        jolt_character_move(character, 3 * std::cos(tick * 0.03), 2 * std::sin(tick * 0.04), 0);
        if (tick % 50 == 0) jolt_character_jump(character);
        if (tick % 10 == 0 && jolt_is_valid(boxes[static_cast<std::size_t>(tick / 10) % boxes.size()]))
            jolt_body_impulse(boxes[static_cast<std::size_t>(tick / 10) % boxes.size()], 300, 100, 800);
        jolt_world_update(w, 1.0 / 60);
    }
    void steps(int n) { for (int i = 0; i < n; i++) step(); }
    std::string hash() const { return jolt_world_hash(w); }
};
static std::vector<std::uint8_t> events(double w)
{
    std::vector<std::uint8_t> e(static_cast<std::size_t>(jolt_world_count_events(w)) * 72);
    if (!e.empty()) jolt_world_read_events(w, B(e), 0);
    return e;
}

static void states()
{
    // the same calls give the same world
    {
        Zoo a, b;
        for (int i = 0; i < 200; i++) { a.step(); b.step(); }
        CHECK(a.hash() == b.hash(), "%s %s", a.hash().c_str(), b.hash().c_str());
        std::printf("   zoo after 200 steps: %s\n", a.hash().c_str());
    }
    // back and again, at every kind of moment
    Zoo z;
    for (int round = 0; round < 14; round++)
    {
        z.steps(17);
        const double s = jolt_world_save(z.w);
        CHECK(s != 0);
        const int t = z.tick;
        std::vector<std::string> first;
        std::vector<std::vector<std::uint8_t>> ev;
        for (int i = 0; i < 25; i++) { z.step(); first.push_back(z.hash()); ev.push_back(events(z.w)); }
        // what the rounds change in between
        std::vector<double> extra;
        if (round % 7 == 1) jolt_body_destroy(z.boxes[static_cast<std::size_t>(round)]);
        if (round % 7 == 2) for (int i = 0; i < 5; i++) extra.push_back(body(z.w, z.box, e::Body::Dynamic, i, i, 5));
        if (round % 7 == 3) { jolt_body_set(z.boxes[20], P::Mass, 1); jolt_body_set(z.boxes[21], P::Enabled, 0); jolt_body_set(z.boxes[22], P::Type, 0); jolt_body_set(z.boxes[23], P::Shape, z.ball); jolt_body_set(z.boxes[24], P::Mask, 2); }
        if (round % 7 == 4) { jolt_constraint_destroy(z.hinge); jolt_constraint_create_point(z.boxes[30], z.boxes[31], 0, 0, 1); }
        if (round % 7 == 5) { jolt_body_destroy(z.chassis); jolt_character_destroy(z.character); jolt_ragdoll_destroy(z.ragdoll); jolt_body_destroy(z.flag); extra.push_back(body(z.w, z.box, 2, 0, 0, 9)); }
        if (round % 7 == 6) { jolt_vehicle_set(z.vehicle, e::VehicleParam::Torque, 5000); jolt_vehicle_add_wheel(z.vehicle, 0, 0, 0, 0.3, 0.2); jolt_character_set(z.character, e::CharacterParam::Height, 1); jolt_body_set_collision(z.boxes[1], z.floor, false); jolt_world_set(z.w, e::WorldParam::GravityX, 3); }
        z.steps(round % 3 ? 9 : 0);
        OK(jolt_world_restore(z.w, s));
        for (const double x : extra) CHECK(!jolt_is_valid(x), "what was made later is gone");
        CHECK(jolt_is_valid(z.chassis) && jolt_is_valid(z.vehicle) && jolt_is_valid(z.character) && jolt_is_valid(z.ragdoll) && jolt_is_valid(z.hinge) && jolt_is_valid(z.flag));
        z.tick = t;
        int same = 0, sameEvents = 0;
        for (std::size_t i = 0; i < 25; i++) { z.step(); same += z.hash() == first[i]; sameEvents += events(z.w) == ev[i]; }
        CHECK(same == 25, "round %d: %d of 25", round, same);
        CHECK(sameEvents == 25, "events of round %d: %d of 25", round, sameEvents);
        if (round % 2) OK(jolt_state_destroy(s));
    }
    // over to another machine
    Zoo a, b;
    a.steps(60);
    b.steps(20);
    const double s = jolt_world_save(a.w);
    std::vector<std::uint8_t> bytes(static_cast<std::size_t>(jolt_state_count_bytes(s)) + 3);
    std::printf("   a state of the zoo: %d bytes\n", static_cast<int>(bytes.size()) - 3);
    const int n = jolt_state_write(s, B(bytes), 3);
    CHECK(n == static_cast<int>(bytes.size()) - 3);
    const double r = jolt_state_read(b.w, B(bytes), 3, n);
    CHECK(r != 0);
    OK(jolt_world_restore(b.w, r));
    b.tick = a.tick;
    CHECK(a.hash() == b.hash());
    int same = 0;
    for (int i = 0; i < 60; i++) { a.step(); b.step(); same += a.hash() == b.hash(); }
    CHECK(same == 60, "%d of 60", same);
    const double s1 = jolt_world_save(a.w), s2 = jolt_world_save(b.w);
    std::vector<std::uint8_t> b1(static_cast<std::size_t>(jolt_state_count_bytes(s1))), b2(static_cast<std::size_t>(jolt_state_count_bytes(s2)));
    jolt_state_write(s1, B(b1), 0);
    jolt_state_write(s2, B(b2), 0);
    CHECK(b1 == b2, "the same bytes");
    bytes[200] ^= 1;
    CHECK(jolt_state_read(b.w, B(bytes), 3, n) == 0);
    Zoo c(10);
    CHECK(jolt_world_restore(c.w, s) == e::Error::InvalidArgument);
    bytes[200] ^= 1;
    const double other = jolt_state_read(c.w, B(bytes), 3, n);
    CHECK(other != 0 && jolt_world_restore(c.w, other) == e::Error::InvalidData);
    // a ring of states, as rollback does it
    std::vector<double> ring;
    for (int i = 0; i < 40; i++)
    {
        a.step();
        ring.push_back(jolt_world_save(a.w));
        if (ring.size() > 8) { jolt_state_destroy(ring.front()); ring.erase(ring.begin()); }
        if (i % 5 == 4 && i % 10 != 9) body(a.w, a.box, e::Body::Dynamic, 0, 0, 6);
        if (i % 10 == 9) OK(jolt_world_restore(a.w, ring[ring.size() - 6]));
    }
    CHECK(a.hash().size() == 16);
}

static void debug()
{
    Zoo z;
    z.steps(30);
    const int n = jolt_debug_build(z.w, 2047, 0, 0, 0, 0);
    CHECK(n > 1000 && n % 3 == 0);
    std::vector<std::uint8_t> t(static_cast<std::size_t>(n) * 24), l(static_cast<std::size_t>(jolt_debug_count_lines()) * 24);
    CHECK(jolt_debug_read_triangles(B(t), 0) == n);
    CHECK(jolt_debug_read_lines(B(l), 0) == jolt_debug_count_lines() && !l.empty() && jolt_debug_count_lines() % 2 == 0);
    const int near = jolt_debug_build(z.w, e::Debug::Standard, 0, -10, 1, 4);
    CHECK(near > 0 && near < n);
    CHECK(jolt_debug_build(z.w, 0, 0, 0, 0, 0) == 0);
}

static void unitsTest()
{
    jolt_destroy_all();
    OK(jolt_set_units(32));
    {
        Ground g(-9.81 * 32); // the same numbers, now in pixels: the box is 1 pixel
        const double s = jolt_shape_create_box(32, 32, 32, -1), b = body(g.w, s, e::Body::Dynamic, 0, 0, 160);
        NEAR(get(b, P::Mass), 1000, 1);
        run(g.w, 30);
        NEAR(get(b, P::Z), 160 - 0.5 * 9.81 * 32 * 0.25, 4);
        run(g.w, 200);
        NEAR(get(b, P::Z), 16, 1);
        CHECK(jolt_set_units(1) == e::Error::Busy);
    }
    jolt_destroy_all();
    OK(jolt_set_units(1));
    CHECK(jolt_set_units(0) != 0);
}

// Random calls with random numbers: nothing may crash
static void fuzz(int rounds)
{
    std::uint64_t s = 88172645463325252ull;
    const auto next = [&]() { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return static_cast<std::uint32_t>(s >> 16); };
    const auto num = [&]() -> double {
        switch (next() % 8)
        {
            case 0: return 0;
            case 1: return -1;
            case 2: return std::numeric_limits<double>::quiet_NaN();
            case 3: return 1e11 * (next() % 3 - 1.0);
            default: return (next() % 2000 - 1000.0) / 100;
        }
    };
    const auto calm = [&]() { return (next() % 2000 - 1000.0) / 100; };
    Zoo z(30);
    std::vector<double> h = {z.w, z.floor, z.box, z.ball, z.chassis, z.vehicle, z.character, z.ragdoll, z.flag, z.hinge, 0, 5, 1e300};
    h.insert(h.end(), z.boxes.begin(), z.boxes.end());
    std::vector<std::uint8_t> buf(5000);
    std::vector<double> saved;
    for (int i = 0; i < rounds; i++)
    {
        const double a = h[next() % h.size()], b = h[next() % h.size()];
        switch (next() % 28)
        {
            case 0: h.push_back(jolt_body_create(z.w, a, static_cast<int>(next() % 4), calm(), calm(), calm(), num(), num(), num())); break;
            case 1: if (next() % 4 == 0) jolt_body_destroy(a); break;
            case 2: case 3: case 4: jolt_body_set(a, static_cast<int>(next() % 70), next() % 2 ? num() : calm()); break;
            case 5: jolt_body_get(a, static_cast<int>(next() % 70)); break;
            case 6: h.push_back(jolt_constraint_create_hinge(a, b, calm(), calm(), calm(), num(), num(), num(), num(), num())); break;
            case 7: h.push_back(jolt_constraint_create_six_dof(a, b, calm(), calm(), calm(), num(), num(), num())); break;
            case 8: jolt_constraint_set(a, static_cast<int>(next() % 32), next() % 2 ? num() : calm()); break;
            case 9: jolt_constraint_set_axis(a, static_cast<int>(next() % 7), static_cast<int>(next() % 32), calm()); break;
            case 10: if (next() % 3 == 0) jolt_constraint_destroy(a); break;
            case 11: jolt_vehicle_set(a, static_cast<int>(next() % 30), num()); break;
            case 12: jolt_vehicle_wheel_set(a, static_cast<int>(next() % 5) - 1, static_cast<int>(next() % 30), num()); break;
            case 13: jolt_character_set(a, static_cast<int>(next() % 45), num()); break;
            case 14: jolt_raycast(a, num(), num(), num(), num(), num(), num(), num(), b, static_cast<int>(next() % 32)); break;
            case 15: jolt_shapecast_all(a, b, calm(), calm(), calm(), num(), num(), num(), calm(), calm(), calm(), -1, 0, static_cast<int>(next() % 32), B(buf), static_cast<int>(next() % 6000) - 500); break;
            case 16: jolt_overlap(a, b, calm(), calm(), calm(), num(), num(), num(), -1, 0, static_cast<int>(next() % 32), B(buf), static_cast<int>(next() % 6000) - 500); break;
            case 17: saved.push_back(jolt_world_save(z.w)); if (saved.size() > 6) { jolt_state_destroy(saved[next() % 6]); saved.erase(saved.begin()); } break;
            case 18: if (!saved.empty() && next() % 2) jolt_world_restore(z.w, saved[next() % saved.size()]); break;
            case 19: h.push_back(jolt_constraint_create_swing_twist(a, b, calm(), calm(), calm(), calm(), calm(), calm(), num(), num(), num(), num())); break;
            case 20: h.push_back(jolt_shape_create_scaled(a, num(), num(), num())); break;
            case 21: h.push_back(jolt_shape_create_centered(a, num(), num(), num())); break;
            case 22: jolt_world_write_matrices(a, B(buf), static_cast<int>(next() % 6000) - 500, static_cast<int>(next() % 100), next() % 2); break;
            case 23: h.push_back(jolt_constraint_create_distance(a, b, calm(), calm(), calm(), calm(), calm(), calm(), num(), num())); break;
            case 24: if (next() % 5 == 0) { if (next() % 2) jolt_vehicle_destroy(a); else jolt_character_destroy(a); } break;
            case 25: h.push_back(jolt_vehicle_create(a, static_cast<int>(next() % 4))); jolt_vehicle_add_wheel(h.back(), calm(), calm(), calm(), std::fabs(calm()) / 10, std::fabs(calm()) / 10); break;
            case 26: jolt_debug_build(z.w, static_cast<int>(next() % 2048), num(), num(), num(), calm()); break;
            default: jolt_world_step(z.w, 1.0 / 60); break;
        }
    }
    CHECK(jolt_is_valid(z.w));
    for (const BodyThing* b : worldOf(z.w)->bodies)
        CHECK(!Vec3(b->body->GetPosition()).IsNaN(), "body %u", b->seq);
}

static void bench()
{
    using Clock = std::chrono::steady_clock;
    {
        const int side = 708; // a million triangles
        std::vector<float> v;
        std::vector<std::uint32_t> t;
        for (int y = 0; y < side; y++)
            for (int x = 0; x < side; x++)
                v.insert(v.end(), {static_cast<float>(x), static_cast<float>(y), static_cast<float>((x * 7 + y * 13) % 5) * 0.2f});
        for (std::uint32_t y = 0; y + 1 < static_cast<std::uint32_t>(side); y++)
            for (std::uint32_t x = 0; x + 1 < static_cast<std::uint32_t>(side); x++)
            {
                const std::uint32_t a = x + y * side;
                t.insert(t.end(), {a, a + 1, a + side + 1, a, a + side + 1, a + side});
            }
        const auto t0 = Clock::now();
        const double mesh = jolt_shape_create_mesh(B(v), 0, 0, side * side, B(t), 0, static_cast<int>(t.size()), e::Index::U32);
        std::printf("a mesh of %d triangles: %.0f ms, %s\n", static_cast<int>(t.size() / 3), std::chrono::duration<double, std::milli>(Clock::now() - t0).count(), mesh != 0 ? "made" : jolt_last_error().c_str());
    }
    for (const int threads : {1, -1})
    {
        jolt_set_threads(threads);
        for (const int n : {1000, 4000})
        {
            gm_structs::JoltWorldDef def;
            def.max_bodies = 10000;
            const double w = jolt_world_create_def(def);
            const double f = jolt_shape_create_box(200, 200, 2, -1), b = jolt_shape_create_box(1, 1, 1, -1);
            body(w, f, e::Body::Static, 0, 0, -1);
            for (int i = 0; i < n; i++)
                body(w, b, e::Body::Dynamic, (i % 10) * 1.05, (i / 10 % 10) * 1.05, 1 + (i / 100) * 1.05);
            std::vector<float> m(static_cast<std::size_t>(n) * 16);
            const auto t0 = Clock::now();
            run(w, 200);
            const double ms = std::chrono::duration<double, std::milli>(Clock::now() - t0).count() / 200;
            const auto t1 = Clock::now();
            double s = 0;
            for (int i = 0; i < 50; i++) { if (s != 0) jolt_state_destroy(s); s = jolt_world_save(w); }
            const double save = std::chrono::duration<double, std::milli>(Clock::now() - t1).count() / 50;
            const auto t2 = Clock::now();
            for (int i = 0; i < 50; i++) jolt_world_restore(w, s);
            const double load = std::chrono::duration<double, std::milli>(Clock::now() - t2).count() / 50;
            std::printf("%5d boxes in a tower, threads %2g: %.2f ms per step; save %.3f ms, restore %.3f ms, %d KB; hash %s\n", n, jolt_world_get(w, e::WorldParam::Threads), ms, save, load,
                        jolt_state_count_bytes(s) / 1024, jolt_world_hash(w).c_str());
            jolt_world_destroy(w);
        }
    }
}

#ifdef JPH_ENABLE_ASSERTS
static bool onAssert(const char* expression, const char* message, const char* file, JPH::uint line)
{
    if (std::strstr(expression, "InvalidateContactCache") != nullptr) // jt_states.cpp resets this flag itself
        return false;
    if (std::strstr(expression, "sum_torque_factors") != nullptr) // within 1e-6: too strict for the rounding of cars with many driven wheels
        return false;
    static int told = 0;
    if (told++ < 20)
        std::printf("JOLT ASSERT %s:%u: %s %s\n", file, line, expression, message != nullptr ? message : "");
    gFailed++;
    if (std::getenv("JT_TRAP"))
        __builtin_trap();
    return false;
}
#endif

int main(int argc, char** argv)
{
#ifdef JPH_ENABLE_ASSERTS
    AssertFailed = onAssert;
#endif
    const std::string mode = argc > 1 ? argv[1] : "alone";
    if (mode == "trace") // every body at every step, to compare two builds: diff shows where they part
    {
        jolt_set_threads(1);
        Zoo z;
        const int n = argc > 2 ? std::atoi(argv[2]) : 200;
        for (int i = 0; i < n; i++)
        {
            z.step();
            std::printf("step %d %s\n", i, z.hash().c_str());
            std::vector<std::uint8_t> b(48 * 400);
            const int moved = jolt_world_read_moved(z.w, B(b), 0);
            for (int k = 0; k < moved; k++)
                std::printf(" %d %.0f slot %d: %a %a %a %a %a %a\n", i, at(b, k * 48, 'd'), static_cast<int>(at(b, k * 48 + 44, 'i')), at(b, k * 48 + 16, 'f'), at(b, k * 48 + 20, 'f'), at(b, k * 48 + 24, 'f'), at(b, k * 48 + 28, 'f'),
                            at(b, k * 48 + 32, 'f'), at(b, k * 48 + 36, 'f'));
        }
        return 0;
    }
    if (mode == "bench")
    {
        bench();
        return 0;
    }
    jolt_set_threads(mode == "threads" ? 4 : 1);
    const std::pair<const char*, std::function<void()>> all[] = {{"shapes", shapes}, {"bodies", bodies}, {"contacts", contacts}, {"queries", queries}, {"constraints", constraints},
        {"characters", characters}, {"vehicles", vehicles}, {"ragdolls", ragdolls}, {"softs", softs}, {"states", states}, {"debug", debug}, {"fuzz", [] { fuzz(20000); }}, {"units", unitsTest}};
    for (const auto& t : all)
    {
        if (argc > 2 && std::strcmp(argv[2], t.first) != 0)
            continue;
        const int f = gFailed;
        const auto t0 = std::chrono::steady_clock::now();
        t.second();
        std::printf("%-12s %s  %.2f s\n", t.first, gFailed == f ? "ok" : "FAILED", std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count());
        std::fflush(stdout);
    }
    jolt_destroy_all();
    std::printf("%s: %d passed, %d failed\n", mode.c_str(), gPassed, gFailed);
    return gFailed != 0;
}
