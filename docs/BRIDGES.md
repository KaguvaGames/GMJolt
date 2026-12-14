# With other extensions

GMJolt needs none of them. The folder [bridges](../bridges) has one script for each: copy it into a script of a game that has both extensions.

| Extension | |
|---|---|
| **GMJobs** | nothing to copy. When it is in the game, steps use its threads |
| **GMglTF** | `jolt_shape_from_gltf(model, [convex], [node_name])`: the collision shape of a 3D model, or of one of its nodes |
| **GMVoxel** | `JoltVoxels(world, voxels, size, height, [scale])`: a static body per chunk that is made again when blocks change |
| **GMTerrain** | `jolt_body_create_terrain(world, terrain)`: the land with its holes; `jolt_body_update_terrain` after digging |

```gml
// GMVoxel
land = new JoltVoxels(world, voxels, 16, 64);
land.solid(BLOCK_WATER, false);
land.chunk(cx, cy, cz);             // for each chunk that was filled, when the chunks next to it are filled too
voxel_set(voxels, x, y, z, 0);
land.block(x, y, z);                // after a change
```

Anything else that has triangles or heights: `jolt_shape_create_mesh` takes vertices and indices from buffers with any stride, `jolt_shape_create_heightfield` heights as f32, u16, u8 or s16, and
`jolt_shape_create_blocks` grids of u8 or u16 numbers. A buffer from `buffer_create_from_vertex_buffer` works too, as `jolt_shape_create_mesh_vbuff` shows.

`tools/with_bridges.py` makes a copy of the demo with the three other extensions (they must lie beside this repo) and [bridges/test_bridges.gml](../bridges/test_bridges.gml), which checks all the functions above.
