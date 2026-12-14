// GMJolt + GMTerrain: ground that bodies collide with. Copy this into a script of a game that has both extensions.

/// @func jolt_body_create_terrain(world, terrain, [x], [y], [z])
/// @desc A static body with the heights and holes of a whole terrain, its point 0, 0 at x, y, z. For maps of up to 4096 x 4096 points; larger
///       ones need a body per region (the last four arguments: first point and size). Its shape stays alive for jolt_body_update_terrain:
///       jolt_shape_destroy(jolt_body_get(body, JoltBodyParam.Shape)) before the body goes.
/// @returns {Real} the body, or 0
function jolt_body_create_terrain(_world, _terrain, _x = 0, _y = 0, _z = 0, _first_x = 0, _first_y = 0, _columns = undefined, _rows = undefined)
{
    var _info = terrain_get_info(_terrain), _cell = _info.cell_size;
    _columns ??= _info.cells_x + 1 - _first_x;
    _rows ??= _info.cells_y + 1 - _first_y;
    var _heights = jolt_buffer_create(_columns * _rows * 4), _holes = jolt_buffer_create(_columns * _rows);
    terrain_read_heights(_terrain, _first_x, _first_y, _columns, _rows, _heights, 0);
    // A hole of the terrain is a cell; one of a height field is a corner, and all cells around it go. So only corners inside larger holes count
    terrain_read_holes(_terrain, _first_x, _first_y, _columns - 1, _rows - 1, _holes, 0);
    var _w = _columns - 1, _n = _w * (_rows - 1);
    for (var _i = 0; _i < _n; _i++)
    {
        if (buffer_peek(_holes, _i, buffer_u8) == 0) continue;
        var _cx = _i mod _w, _cy = _i div _w;
        if (_cx == 0 || _cy == 0 || buffer_peek(_holes, _i - 1, buffer_u8) == 0 || buffer_peek(_holes, _i - _w, buffer_u8) == 0 || buffer_peek(_holes, _i - _w - 1, buffer_u8) == 0) continue;
        buffer_poke(_heights, (_cy * _columns + _cx) * 4, buffer_f32, -1000000000);
    }
    var _shape = jolt_shape_create_heightfield(_heights, 0, JoltHeights.F32, _columns, _rows, _cell, 1, -1000000000), _body = 0;
    buffer_delete(_heights);
    buffer_delete(_holes);
    if (_shape != 0)
    {
        _body = jolt_body_create(_world, _shape, JoltBody.Static, _x + _first_x * _cell, _y + _first_y * _cell, _z, 0, 0, 0);
    }
    return _body;
}

/// @func jolt_body_update_terrain(body, terrain, point_x, point_y, width, height, [first_x], [first_y])
/// @desc After a brush changed the heights of these points (not for holes). New heights must lie between the lowest and the highest of the start:
///       when the land may go further, make the body again.
/// @returns {Real} JoltError
function jolt_body_update_terrain(_body, _terrain, _px, _py, _width, _height, _first_x = 0, _first_y = 0)
{
    var _heights = jolt_buffer_create(_width * _height * 4);
    terrain_read_heights(_terrain, _px, _py, _width, _height, _heights, 0);
    var _error = jolt_shape_heightfield_set(jolt_body_get(_body, JoltBodyParam.Shape), _px - _first_x, _py - _first_y, _width, _height, _heights, 0);
    buffer_delete(_heights);
    var _t = jolt_body_get_transform(_body), _c = terrain_get_info(_terrain).cell_size;
    jolt_world_wake(jolt_body_get(_body, JoltBodyParam.World), _t.x + (_px - _first_x - 1) * _c, _t.y + (_py - _first_y - 1) * _c, -1000000, _t.x + (_px - _first_x + _width) * _c, _t.y + (_py - _first_y + _height) * _c, 1000000);
    return _error;
}
