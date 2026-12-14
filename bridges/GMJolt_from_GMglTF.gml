// GMJolt + GMglTF: collision shapes from 3D models. Copy this into a script of a game that has both extensions.

/// @func jolt_shape_from_gltf(model, [convex], [node_name])
/// @desc The triangles of a model in its rest pose as one shape. convex = false: exactly its triangles, for static and kinematic bodies.
///       convex = true: the convex shape around it, for bodies that fall. node_name: only this node, for models with a simple shape just for
///       collisions (leave that node out when drawing).
/// @returns {Real} a shape for jolt_body_create, or 0
function jolt_shape_from_gltf(_model, _convex = false, _node_name = undefined)
{
    var _parts = [], _total = 0, _stride = gltf_vertex_stride(GltfVertex.Position); // only positions
    var _nodes = gltf_node_count(_model), _only = _node_name == undefined ? -1 : gltf_node_find(_model, _node_name);
    if (_node_name != undefined && _only < 0) return 0;
    for (var _n = 0; _n < _nodes; _n++)
    {
        if (_only >= 0 && _n != _only) continue;
        var _mesh = gltf_node_mesh(_model, _n);
        if (_mesh < 0) continue;
        for (var _p = 0; _p < gltf_primitive_count(_model, _mesh); _p++)
        {
            var _count = gltf_primitive_vertex_count(_model, _mesh, _p);
            if (_count <= 0) continue;
            array_push(_parts, [_mesh, _p, _n, _total]);
            _total += _count;
        }
    }
    if (_total == 0) return 0;
    var _buffer = jolt_buffer_create(_total * _stride);
    for (var _i = 0; _i < array_length(_parts); _i++)
    {
        var _a = _parts[_i];
        gltf_primitive_write(_model, _a[0], _a[1], GltfVertex.Position, _buffer, _a[3] * _stride, 0, _a[2], true);
    }
    var _shape = _convex ? jolt_shape_create_hull(_buffer, 0, _stride, _total) : jolt_shape_create_mesh(_buffer, 0, _stride, _total, _buffer, 0, 0, JoltIndex.None);
    buffer_delete(_buffer);
    return _shape;
}
