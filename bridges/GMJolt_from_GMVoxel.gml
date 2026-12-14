// GMJolt + GMVoxel: blocks that bodies collide with. Copy this into a script of a game that has both extensions.

/// @func JoltVoxels(world, voxels, size, height, [scale])
/// @desc Keeps one static body per chunk. world: of GMJolt. voxels: of GMVoxel. size, height: the numbers given to voxel_world_create.
///       scale: units per block, with block 0, 0, 0 at the origin.
///       .chunk(cx, cy, cz) makes or makes again the body of one chunk: call it when a chunk was filled, and for the chunks next to it.
///       .block(x, y, z) after voxel_set: the chunk of that block, and its neighbours when it is at the border.
///       .solid(type, yes): water and plants are not solid. Say it before the chunks are made.
///       .destroy()
function JoltVoxels(_world, _voxels, _size, _height, _scale = 1) constructor
{
    world = _world;
    voxels = _voxels;
    size = _size;
    height = _height;
    scale = _scale;
    friction = 0.6;
    bodies = {};
    blocks = jolt_buffer_create((_size + 2) * (_size + 2) * (_height + 2) * 2);
    table = buffer_create(1, buffer_fixed, 1);
    table_size = 0;

    static solid = function(_type, _yes)
    {
        if (_type >= table_size)
        {
            buffer_resize(table, _type + 1);
            for (var _i = table_size; _i <= _type; _i++) buffer_poke(table, _i, buffer_u8, _i != 0);
            table_size = _type + 1;
        }
        buffer_poke(table, _type, buffer_u8, _yes);
    };

    static chunk = function(_cx, _cy, _cz)
    {
        var _key = $"{_cx},{_cy},{_cz}", _old = bodies[$ _key];
        if (_old != undefined) { jolt_body_destroy(_old); struct_remove(bodies, _key); }
        if (!voxel_chunk_exists(voxels, _cx, _cy, _cz)) return;
        // one block more all around, so that sides between two chunks are left out
        var _x = _cx * size, _y = _cy * size, _z = _cz * height;
        voxel_read_box(voxels, _x - 1, _y - 1, _z - 1, _x + size, _y + size, _z + height, blocks, 0, buffer_u16);
        var _shape = jolt_shape_create_blocks(blocks, 0, JoltHeights.U16, size + 2, size + 2, height + 2, 1, scale, table, table_size);
        if (_shape == 0) return; // all air
        var _body = jolt_body_create(world, _shape, JoltBody.Static, _x * scale, _y * scale, _z * scale, 0, 0, 0);
        jolt_shape_destroy(_shape);
        jolt_body_set(_body, JoltBodyParam.Friction, friction);
        bodies[$ _key] = _body;
    };

    static block = function(_x, _y, _z)
    {
        var _cx = floor(_x / size), _cy = floor(_y / size), _cz = floor(_z / height), _bx = _x - _cx * size, _by = _y - _cy * size, _bz = _z - _cz * height;
        chunk(_cx, _cy, _cz);
        if (_bx == 0) chunk(_cx - 1, _cy, _cz);
        if (_bx == size - 1) chunk(_cx + 1, _cy, _cz);
        if (_by == 0) chunk(_cx, _cy - 1, _cz);
        if (_by == size - 1) chunk(_cx, _cy + 1, _cz);
        if (_bz == 0) chunk(_cx, _cy, _cz - 1);
        if (_bz == height - 1) chunk(_cx, _cy, _cz + 1);
        jolt_world_wake(world, (_x - 1) * scale, (_y - 1) * scale, (_z - 1) * scale, (_x + 2) * scale, (_y + 2) * scale, (_z + 2) * scale);
    };

    static destroy = function()
    {
        struct_foreach(bodies, function(_key, _body) { jolt_body_destroy(_body); });
        bodies = {};
        buffer_delete(blocks);
        buffer_delete(table);
    };
}
