// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMJoltInternal_native.h"
#include "GMJoltInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMJolt_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMJolt_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__jolt_get_version()
{
    static std::string __result;
    __result = jolt_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__jolt_last_error_code()
{
    auto&& __result = jolt_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__jolt_last_error()
{
    static std::string __result;
    __result = jolt_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__jolt_is_valid(double handle)
{
    auto&& __result = jolt_is_valid(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_handle_kind(double handle)
{
    auto&& __result = jolt_handle_kind(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_destroy_all()
{
    jolt_destroy_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_set_units(double units_per_metre)
{
    auto&& __result = jolt_set_units(static_cast<double>(units_per_metre));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_get_units()
{
    auto&& __result = jolt_get_units();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_set_threads(double threads)
{
    auto&& __result = jolt_set_threads(static_cast<std::int32_t>(threads));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_get_threads()
{
    auto&& __result = jolt_get_threads();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_create(double gravity_x, double gravity_y, double gravity_z)
{
    auto&& __result = jolt_world_create(static_cast<double>(gravity_x), static_cast<double>(gravity_y), static_cast<double>(gravity_z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_create_def(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: def, type: struct JoltWorldDef
    gm_structs::JoltWorldDef def = gm::wire::codec::readValue<gm_structs::JoltWorldDef>(__br);

    auto&& __result = jolt_world_create_def(def);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_destroy(double world)
{
    auto&& __result = jolt_world_destroy(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_get(double world, double param)
{
    auto&& __result = jolt_world_get(static_cast<double>(world), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_set(double world, double param, double value)
{
    auto&& __result = jolt_world_set(static_cast<double>(world), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_update(double world, double seconds)
{
    auto&& __result = jolt_world_update(static_cast<double>(world), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_update_begin(double world, double seconds)
{
    auto&& __result = jolt_world_update_begin(static_cast<double>(world), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_update_step(double world)
{
    auto&& __result = jolt_world_update_step(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_step(double world, double seconds)
{
    auto&& __result = jolt_world_step(static_cast<double>(world), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_optimize(double world)
{
    auto&& __result = jolt_world_optimize(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_write_matrices(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: all, type: Bool
    bool all = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = jolt_world_write_matrices(world, buffer, offset, stride, all);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_count_moved(double world)
{
    auto&& __result = jolt_world_count_moved(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_read_moved(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_world_read_moved(world, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_on_contact(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = jolt_world_on_contact(world, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_count_events(double world)
{
    auto&& __result = jolt_world_count_events(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_read_events(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_world_read_events(world, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_wake(double world, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto&& __result = jolt_world_wake(static_cast<double>(world), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_explode(double world, double x, double y, double z, double radius, double speed, double lift, double mask)
{
    auto&& __result = jolt_world_explode(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius), static_cast<double>(speed), static_cast<double>(lift), static_cast<double>(mask));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__jolt_world_hash(double world)
{
    static std::string __result;
    __result = jolt_world_hash(static_cast<double>(world));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__jolt_world_get_bounds(double world, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_world_get_bounds(static_cast<double>(world));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltBounds>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_world_save(double world)
{
    auto&& __result = jolt_world_save(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_world_restore(double world, double state)
{
    auto&& __result = jolt_world_restore(static_cast<double>(world), static_cast<double>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_state_destroy(double state)
{
    auto&& __result = jolt_state_destroy(static_cast<double>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_state_count_bytes(double state)
{
    auto&& __result = jolt_state_count_bytes(static_cast<double>(state));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_state_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: state, type: Float64
    double state = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_state_write(state, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_state_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_state_read(world, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_box(double width, double depth, double height, double corner)
{
    auto&& __result = jolt_shape_create_box(static_cast<double>(width), static_cast<double>(depth), static_cast<double>(height), static_cast<double>(corner));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_sphere(double radius)
{
    auto&& __result = jolt_shape_create_sphere(static_cast<double>(radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_capsule(double radius, double height, double axis)
{
    auto&& __result = jolt_shape_create_capsule(static_cast<double>(radius), static_cast<double>(height), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_tapered_capsule(double radius_bottom, double radius_top, double height, double axis)
{
    auto&& __result = jolt_shape_create_tapered_capsule(static_cast<double>(radius_bottom), static_cast<double>(radius_top), static_cast<double>(height), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_cylinder(double radius, double height, double axis)
{
    auto&& __result = jolt_shape_create_cylinder(static_cast<double>(radius), static_cast<double>(height), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_tapered_cylinder(double radius_bottom, double radius_top, double height, double axis)
{
    auto&& __result = jolt_shape_create_tapered_cylinder(static_cast<double>(radius_bottom), static_cast<double>(radius_top), static_cast<double>(height), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_plane(double nx, double ny, double nz, double distance, double size)
{
    auto&& __result = jolt_shape_create_plane(static_cast<double>(nx), static_cast<double>(ny), static_cast<double>(nz), static_cast<double>(distance), static_cast<double>(size));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_hull(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_create_hull(vertices, offset, stride, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_mesh(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertex_count, type: Int32
    std::int32_t vertex_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: indices, type: Buffer
    gm::wire::GMBuffer indices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: index_offset, type: Int32
    std::int32_t index_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_count, type: Int32
    std::int32_t index_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_type, type: Int32
    std::int32_t index_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_create_mesh(vertices, offset, stride, vertex_count, indices, index_offset, index_count, index_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_heightfield(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: heights, type: Buffer
    gm::wire::GMBuffer heights = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: Int32
    std::int32_t type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: columns, type: Int32
    std::int32_t columns = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: rows, type: Int32
    std::int32_t rows = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cell, type: Float64
    double cell = gm::wire::codec::readValue<double>(__br);

    // field: z_scale, type: Float64
    double z_scale = gm::wire::codec::readValue<double>(__br);

    // field: hole, type: Float64
    double hole = gm::wire::codec::readValue<double>(__br);

    auto&& __result = jolt_shape_create_heightfield(heights, offset, type, columns, rows, cell, z_scale, hole);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_blocks(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: blocks, type: Buffer
    gm::wire::GMBuffer blocks = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: Int32
    std::int32_t type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: length, type: Int32
    std::int32_t length = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: border, type: Int32
    std::int32_t border = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cell, type: Float64
    double cell = gm::wire::codec::readValue<double>(__br);

    // field: solid, type: Buffer
    gm::wire::GMBuffer solid = __buffer_queue.front();
    __buffer_queue.pop();

    // field: solid_count, type: Int32
    std::int32_t solid_count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_create_blocks(blocks, offset, type, width, length, height, border, cell, solid, solid_count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_heightfield_set(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: column, type: Int32
    std::int32_t column = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: row, type: Int32
    std::int32_t row = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: columns, type: Int32
    std::int32_t columns = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: rows, type: Int32
    std::int32_t rows = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: heights, type: Buffer
    gm::wire::GMBuffer heights = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_heightfield_set(shape, column, row, columns, rows, heights, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_heightfield_get(double shape, double x, double y)
{
    auto&& __result = jolt_shape_heightfield_get(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_compound()
{
    auto&& __result = jolt_shape_create_compound();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_compound_add(double compound, double shape, double x, double y, double z, double rx, double ry, double rz, double user)
{
    auto&& __result = jolt_shape_compound_add(static_cast<double>(compound), static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz), static_cast<std::int32_t>(user));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_moved(double shape, double x, double y, double z, double rx, double ry, double rz)
{
    auto&& __result = jolt_shape_create_moved(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_scaled(double shape, double sx, double sy, double sz)
{
    auto&& __result = jolt_shape_create_scaled(static_cast<double>(shape), static_cast<double>(sx), static_cast<double>(sy), static_cast<double>(sz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_create_centered(double shape, double x, double y, double z)
{
    auto&& __result = jolt_shape_create_centered(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_destroy(double shape)
{
    auto&& __result = jolt_shape_destroy(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_get(double shape, double param)
{
    auto&& __result = jolt_shape_get(static_cast<double>(shape), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_set(double shape, double param, double value)
{
    auto&& __result = jolt_shape_set(static_cast<double>(shape), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_get_bounds(double shape, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_shape_get_bounds(static_cast<double>(shape));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltBounds>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_shape_count_bytes(double shape)
{
    auto&& __result = jolt_shape_count_bytes(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_write(shape, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_read(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_count_vertices(double shape)
{
    auto&& __result = jolt_shape_count_vertices(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shape_write_mesh(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shape_write_mesh(shape, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_create(double world, double shape, double type, double x, double y, double z, double rx, double ry, double rz)
{
    auto&& __result = jolt_body_create(static_cast<double>(world), static_cast<double>(shape), static_cast<std::int32_t>(type), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_create_def(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: def, type: struct JoltBodyDef
    gm_structs::JoltBodyDef def = gm::wire::codec::readValue<gm_structs::JoltBodyDef>(__br);

    auto&& __result = jolt_body_create_def(world, def);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_create_many(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: type, type: Int32
    std::int32_t type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: first_slot, type: Int32
    std::int32_t first_slot = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: handles, type: Buffer
    gm::wire::GMBuffer handles = __buffer_queue.front();
    __buffer_queue.pop();

    // field: handles_offset, type: Int32
    std::int32_t handles_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_body_create_many(world, shape, type, buffer, offset, count, first_slot, handles, handles_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_destroy(double body)
{
    auto&& __result = jolt_body_destroy(static_cast<double>(body));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_get(double body, double param)
{
    auto&& __result = jolt_body_get(static_cast<double>(body), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_set(double body, double param, double value)
{
    auto&& __result = jolt_body_set(static_cast<double>(body), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_get_transform(double body, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_body_get_transform(static_cast<double>(body));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltTransform>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_get_center(double body, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_body_get_center(static_cast<double>(body));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_get_bounds(double body, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_body_get_bounds(static_cast<double>(body));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltBounds>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_set_position(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_set_position(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_set_rotation(double body, double rx, double ry, double rz)
{
    auto&& __result = jolt_body_set_rotation(static_cast<double>(body), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_set_quaternion(double body, double qx, double qy, double qz, double qw)
{
    auto&& __result = jolt_body_set_quaternion(static_cast<double>(body), static_cast<double>(qx), static_cast<double>(qy), static_cast<double>(qz), static_cast<double>(qw));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_move_to(double body, double x, double y, double z, double rx, double ry, double rz, double seconds)
{
    auto&& __result = jolt_body_move_to(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_set_velocity(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_set_velocity(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_add_velocity(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_add_velocity(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_set_turn(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_set_turn(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_get_velocity(double body, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_body_get_velocity(static_cast<double>(body));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_get_turn(double body, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_body_get_turn(static_cast<double>(body));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_get_point_velocity(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: body, type: Float64
    double body = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    auto&& __result = jolt_body_get_point_velocity(body, x, y, z);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_impulse(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_impulse(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_impulse_at(double body, double x, double y, double z, double px, double py, double pz)
{
    auto&& __result = jolt_body_impulse_at(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(px), static_cast<double>(py), static_cast<double>(pz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_turn_impulse(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_turn_impulse(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_force(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_force(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_force_at(double body, double x, double y, double z, double px, double py, double pz)
{
    auto&& __result = jolt_body_force_at(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(px), static_cast<double>(py), static_cast<double>(pz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_torque(double body, double x, double y, double z)
{
    auto&& __result = jolt_body_torque(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_float(double body, double x, double y, double z, double nx, double ny, double nz, double buoyancy, double drag, double turn_drag, double flow_x, double flow_y, double flow_z, double seconds)
{
    auto&& __result = jolt_body_float(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(nx), static_cast<double>(ny), static_cast<double>(nz), static_cast<double>(buoyancy), static_cast<double>(drag), static_cast<double>(turn_drag), static_cast<double>(flow_x), static_cast<double>(flow_y), static_cast<double>(flow_z), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_to_world(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: body, type: Float64
    double body = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    auto&& __result = jolt_body_to_world(body, x, y, z);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_to_local(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: body, type: Float64
    double body = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    auto&& __result = jolt_body_to_local(body, x, y, z);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_body_is_touching(double body, double body_b)
{
    auto&& __result = jolt_body_is_touching(static_cast<double>(body), static_cast<double>(body_b));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_read_touching(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: body, type: Float64
    double body = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_body_read_touching(body, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_body_set_collision(double body, double body_b, double collide)
{
    auto&& __result = jolt_body_set_collision(static_cast<double>(body), static_cast<double>(body_b), static_cast<bool>(collide));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_fixed(double a, double b)
{
    auto&& __result = jolt_constraint_create_fixed(static_cast<double>(a), static_cast<double>(b));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_point(double a, double b, double x, double y, double z)
{
    auto&& __result = jolt_constraint_create_point(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_distance(double a, double b, double x1, double y1, double z1, double x2, double y2, double z2, double minimum, double maximum)
{
    auto&& __result = jolt_constraint_create_distance(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(minimum), static_cast<double>(maximum));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_hinge(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum)
{
    auto&& __result = jolt_constraint_create_hinge(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(ax), static_cast<double>(ay), static_cast<double>(az), static_cast<double>(minimum), static_cast<double>(maximum));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_slider(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum)
{
    auto&& __result = jolt_constraint_create_slider(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(ax), static_cast<double>(ay), static_cast<double>(az), static_cast<double>(minimum), static_cast<double>(maximum));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_cone(double a, double b, double x, double y, double z, double ax, double ay, double az, double angle)
{
    auto&& __result = jolt_constraint_create_cone(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(ax), static_cast<double>(ay), static_cast<double>(az), static_cast<double>(angle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_swing_twist(double a, double b, double x, double y, double z, double ax, double ay, double az, double swing_y, double swing_z, double twist_min, double twist_max)
{
    auto&& __result = jolt_constraint_create_swing_twist(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(ax), static_cast<double>(ay), static_cast<double>(az), static_cast<double>(swing_y), static_cast<double>(swing_z), static_cast<double>(twist_min), static_cast<double>(twist_max));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_six_dof(double a, double b, double x, double y, double z, double rx, double ry, double rz)
{
    auto&& __result = jolt_constraint_create_six_dof(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_pulley(double a, double b, double x1, double y1, double z1, double fixed_x1, double fixed_y1, double fixed_z1, double x2, double y2, double z2, double fixed_x2, double fixed_y2, double fixed_z2, double ratio)
{
    auto&& __result = jolt_constraint_create_pulley(static_cast<double>(a), static_cast<double>(b), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(fixed_x1), static_cast<double>(fixed_y1), static_cast<double>(fixed_z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(fixed_x2), static_cast<double>(fixed_y2), static_cast<double>(fixed_z2), static_cast<double>(ratio));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_gear(double hinge_a, double hinge_b, double ratio)
{
    auto&& __result = jolt_constraint_create_gear(static_cast<double>(hinge_a), static_cast<double>(hinge_b), static_cast<double>(ratio));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_rack(double hinge, double slider, double ratio)
{
    auto&& __result = jolt_constraint_create_rack(static_cast<double>(hinge), static_cast<double>(slider), static_cast<double>(ratio));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_create_path(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: a, type: Float64
    double a = gm::wire::codec::readValue<double>(__br);

    // field: b, type: Float64
    double b = gm::wire::codec::readValue<double>(__br);

    // field: points, type: Buffer
    gm::wire::GMBuffer points = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: loop, type: Bool
    bool loop = gm::wire::codec::readValue<bool>(__br);

    // field: turn, type: Int32
    std::int32_t turn = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_constraint_create_path(a, b, points, offset, count, loop, turn);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_destroy(double constraint)
{
    auto&& __result = jolt_constraint_destroy(static_cast<double>(constraint));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_get(double constraint, double param)
{
    auto&& __result = jolt_constraint_get(static_cast<double>(constraint), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_set(double constraint, double param, double value)
{
    auto&& __result = jolt_constraint_set(static_cast<double>(constraint), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_get_axis(double constraint, double axis, double param)
{
    auto&& __result = jolt_constraint_get_axis(static_cast<double>(constraint), static_cast<std::int32_t>(axis), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_set_axis(double constraint, double axis, double param, double value)
{
    auto&& __result = jolt_constraint_set_axis(static_cast<double>(constraint), static_cast<std::int32_t>(axis), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_set_target(double constraint, double rx, double ry, double rz)
{
    auto&& __result = jolt_constraint_set_target(static_cast<double>(constraint), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_constraint_get_position(double constraint, double which, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_constraint_get_position(static_cast<double>(constraint), static_cast<std::int32_t>(which));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_character_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: def, type: struct JoltCharacterDef
    gm_structs::JoltCharacterDef def = gm::wire::codec::readValue<gm_structs::JoltCharacterDef>(__br);

    auto&& __result = jolt_character_create(world, def);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_destroy(double character)
{
    auto&& __result = jolt_character_destroy(static_cast<double>(character));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_move(double character, double x, double y, double z)
{
    auto&& __result = jolt_character_move(static_cast<double>(character), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_jump(double character)
{
    auto&& __result = jolt_character_jump(static_cast<double>(character));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_cut_jump(double character, double factor)
{
    auto&& __result = jolt_character_cut_jump(static_cast<double>(character), static_cast<double>(factor));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_push(double character, double x, double y, double z)
{
    auto&& __result = jolt_character_push(static_cast<double>(character), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_teleport(double character, double x, double y, double z)
{
    auto&& __result = jolt_character_teleport(static_cast<double>(character), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_get(double character, double param)
{
    auto&& __result = jolt_character_get(static_cast<double>(character), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_set(double character, double param, double value)
{
    auto&& __result = jolt_character_set(static_cast<double>(character), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_character_get_position(double character, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_character_get_position(static_cast<double>(character));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_character_read_contacts(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: character, type: Float64
    double character = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_character_read_contacts(character, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_create(double body, double type)
{
    auto&& __result = jolt_vehicle_create(static_cast<double>(body), static_cast<std::int32_t>(type));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_destroy(double vehicle)
{
    auto&& __result = jolt_vehicle_destroy(static_cast<double>(vehicle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_add_wheel(double vehicle, double x, double y, double z, double radius, double width)
{
    auto&& __result = jolt_vehicle_add_wheel(static_cast<double>(vehicle), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius), static_cast<double>(width));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_get(double vehicle, double param)
{
    auto&& __result = jolt_vehicle_get(static_cast<double>(vehicle), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_set(double vehicle, double param, double value)
{
    auto&& __result = jolt_vehicle_set(static_cast<double>(vehicle), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_wheel_get(double vehicle, double wheel, double param)
{
    auto&& __result = jolt_vehicle_wheel_get(static_cast<double>(vehicle), static_cast<std::int32_t>(wheel), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_wheel_set(double vehicle, double wheel, double param, double value)
{
    auto&& __result = jolt_vehicle_wheel_set(static_cast<double>(vehicle), static_cast<std::int32_t>(wheel), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_drive(double vehicle, double forward, double right, double brake, double hand_brake)
{
    auto&& __result = jolt_vehicle_drive(static_cast<double>(vehicle), static_cast<double>(forward), static_cast<double>(right), static_cast<double>(brake), static_cast<double>(hand_brake));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_vehicle_write_wheels(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vehicle, type: Float64
    double vehicle = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_vehicle_write_wheels(vehicle, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_create()
{
    auto&& __result = jolt_ragdoll_def_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_create_human(double height, double mass)
{
    auto&& __result = jolt_ragdoll_def_create_human(static_cast<double>(height), static_cast<double>(mass));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_add(double def, double parent, double shape, double x, double y, double z, double rx, double ry, double rz)
{
    auto&& __result = jolt_ragdoll_def_add(static_cast<double>(def), static_cast<std::int32_t>(parent), static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_set(double def, double part, double param, double value)
{
    auto&& __result = jolt_ragdoll_def_set(static_cast<double>(def), static_cast<std::int32_t>(part), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_count(double def)
{
    auto&& __result = jolt_ragdoll_def_count(static_cast<double>(def));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_get_shape(double def, double part)
{
    auto&& __result = jolt_ragdoll_def_get_shape(static_cast<double>(def), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_def_destroy(double def)
{
    auto&& __result = jolt_ragdoll_def_destroy(static_cast<double>(def));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_create(double world, double def, double x, double y, double z, double rx, double ry, double rz, double layer, double mask, double first_slot)
{
    auto&& __result = jolt_ragdoll_create(static_cast<double>(world), static_cast<double>(def), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz), static_cast<double>(layer), static_cast<double>(mask), static_cast<std::int32_t>(first_slot));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_destroy(double ragdoll)
{
    auto&& __result = jolt_ragdoll_destroy(static_cast<double>(ragdoll));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_count(double ragdoll)
{
    auto&& __result = jolt_ragdoll_count(static_cast<double>(ragdoll));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_get_body(double ragdoll, double part)
{
    auto&& __result = jolt_ragdoll_get_body(static_cast<double>(ragdoll), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_get_constraint(double ragdoll, double part)
{
    auto&& __result = jolt_ragdoll_get_constraint(static_cast<double>(ragdoll), static_cast<std::int32_t>(part));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_set_pose(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: ragdoll, type: Float64
    double ragdoll = gm::wire::codec::readValue<double>(__br);

    // field: matrices, type: Buffer
    gm::wire::GMBuffer matrices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seconds, type: Float64
    double seconds = gm::wire::codec::readValue<double>(__br);

    auto&& __result = jolt_ragdoll_set_pose(ragdoll, matrices, offset, seconds);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_follow_pose(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: ragdoll, type: Float64
    double ragdoll = gm::wire::codec::readValue<double>(__br);

    // field: matrices, type: Buffer
    gm::wire::GMBuffer matrices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: strength, type: Float64
    double strength = gm::wire::codec::readValue<double>(__br);

    auto&& __result = jolt_ragdoll_follow_pose(ragdoll, matrices, offset, strength);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_read_pose(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: ragdoll, type: Float64
    double ragdoll = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_ragdoll_read_pose(ragdoll, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_set(double ragdoll, double param, double value)
{
    auto&& __result = jolt_ragdoll_set(static_cast<double>(ragdoll), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_ragdoll_impulse(double ragdoll, double x, double y, double z)
{
    auto&& __result = jolt_ragdoll_impulse(static_cast<double>(ragdoll), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_create_cloth(double columns, double rows, double cell)
{
    auto&& __result = jolt_soft_def_create_cloth(static_cast<std::int32_t>(columns), static_cast<std::int32_t>(rows), static_cast<double>(cell));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_create_ball(double radius, double detail)
{
    auto&& __result = jolt_soft_def_create_ball(static_cast<double>(radius), static_cast<std::int32_t>(detail));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_create_cube(double width, double cells)
{
    auto&& __result = jolt_soft_def_create_cube(static_cast<double>(width), static_cast<std::int32_t>(cells));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_create_mesh(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: vertices, type: Buffer
    gm::wire::GMBuffer vertices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stride, type: Int32
    std::int32_t stride = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: vertex_count, type: Int32
    std::int32_t vertex_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: indices, type: Buffer
    gm::wire::GMBuffer indices = __buffer_queue.front();
    __buffer_queue.pop();

    // field: index_offset, type: Int32
    std::int32_t index_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_count, type: Int32
    std::int32_t index_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: index_type, type: Int32
    std::int32_t index_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_soft_def_create_mesh(vertices, offset, stride, vertex_count, indices, index_offset, index_count, index_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_pin(double def, double vertex, double mass)
{
    auto&& __result = jolt_soft_def_pin(static_cast<double>(def), static_cast<std::int32_t>(vertex), static_cast<double>(mass));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_set(double def, double param, double value)
{
    auto&& __result = jolt_soft_def_set(static_cast<double>(def), static_cast<std::int32_t>(param), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_get(double def, double param)
{
    auto&& __result = jolt_soft_def_get(static_cast<double>(def), static_cast<std::int32_t>(param));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_def_destroy(double def)
{
    auto&& __result = jolt_soft_def_destroy(static_cast<double>(def));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_create(double world, double def, double mass, double x, double y, double z, double rx, double ry, double rz)
{
    auto&& __result = jolt_soft_create(static_cast<double>(world), static_cast<double>(def), static_cast<double>(mass), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(rx), static_cast<double>(ry), static_cast<double>(rz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_count_vertices(double body)
{
    auto&& __result = jolt_soft_count_vertices(static_cast<double>(body));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_write_mesh(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: body, type: Float64
    double body = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_soft_write_mesh(body, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_get_vertex(double body, double vertex, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = jolt_soft_get_vertex(static_cast<double>(body), static_cast<std::int32_t>(vertex));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltVec3>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_soft_move_vertex(double body, double vertex, double x, double y, double z)
{
    auto&& __result = jolt_soft_move_vertex(static_cast<double>(body), static_cast<std::int32_t>(vertex), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_soft_wind(double body, double x, double y, double z, double seconds)
{
    auto&& __result = jolt_soft_wind(static_cast<double>(body), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_raycast(world, x, y, z, dx, dy, dz, mask, ignore, flags);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_raycast_all(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_raycast_all(world, x, y, z, dx, dy, dz, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_raycast_many(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: rays, type: Buffer
    gm::wire::GMBuffer rays = __buffer_queue.front();
    __buffer_queue.pop();

    // field: rays_offset, type: Int32
    std::int32_t rays_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_raycast_many(world, rays, rays_offset, count, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_shapecast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: rx, type: Float64
    double rx = gm::wire::codec::readValue<double>(__br);

    // field: ry, type: Float64
    double ry = gm::wire::codec::readValue<double>(__br);

    // field: rz, type: Float64
    double rz = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shapecast(world, shape, x, y, z, rx, ry, rz, dx, dy, dz, mask, ignore, flags);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct JoltHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__jolt_shapecast_all(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: rx, type: Float64
    double rx = gm::wire::codec::readValue<double>(__br);

    // field: ry, type: Float64
    double ry = gm::wire::codec::readValue<double>(__br);

    // field: rz, type: Float64
    double rz = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_shapecast_all(world, shape, x, y, z, rx, ry, rz, dx, dy, dz, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_overlap(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: rx, type: Float64
    double rx = gm::wire::codec::readValue<double>(__br);

    // field: ry, type: Float64
    double ry = gm::wire::codec::readValue<double>(__br);

    // field: rz, type: Float64
    double rz = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_overlap(world, shape, x, y, z, rx, ry, rz, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_overlap_sphere(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: radius, type: Float64
    double radius = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_overlap_sphere(world, x, y, z, radius, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_overlap_box(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: z1, type: Float64
    double z1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: z2, type: Float64
    double z2 = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_overlap_box(world, x1, y1, z1, x2, y2, z2, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_overlap_point(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    // field: ignore, type: Float64
    double ignore = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_overlap_point(world, x, y, z, mask, ignore, flags, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_debug_build(double world, double flags, double x, double y, double z, double distance)
{
    auto&& __result = jolt_debug_build(static_cast<double>(world), static_cast<std::int32_t>(flags), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(distance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_debug_count_lines()
{
    auto&& __result = jolt_debug_count_lines();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_debug_read_triangles(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_debug_read_triangles(buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__jolt_debug_read_lines(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = jolt_debug_read_lines(buffer, offset);
    return static_cast<double>(__result);
}

