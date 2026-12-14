# Guide

1. [Axes, units and angles](#axes-units-and-angles) 2. [Time](#time) 3. [Bodies and shapes](#bodies-and-shapes) 4. [Drawing](#drawing)
5. [Who collides with whom](#who-collides-with-whom) 6. [Events](#events) 7. [Questions](#questions) 8. [Constraints](#constraints)
9. [Characters](#characters) 10. [Vehicles](#vehicles) 11. [Ragdolls](#ragdolls) 12. [Soft bodies](#soft-bodies) 13. [Threads](#threads) 14. [Trouble](#trouble)

Every function and number is described in [spec.gmidl](../source/GMJolt_gml/extensions/GMJolt/source/spec.gmidl).

## Axes, units and angles

**Axes are GameMaker's.** x goes right and y goes down the room, as always, and **z goes up**: gravity is `(0, 0, -9.81)`. Seen from above, with the y axis pointing down the
screen, that is a *left-handed* system. The demo's camera is the usual one for it:

```gml
var _view = matrix_build_lookat(x, y, z, x + dcos(yaw) * dcos(pitch), y + dsin(yaw) * dcos(pitch), z + dsin(pitch), 0, 0, 1);
var _proj = matrix_build_projection_perspective_fov(-60, -window_get_width() / window_get_height(), 0.1, 500);
```

With it, someone who looks along +x has +y at their right hand. If your camera has a positive field of view and aspect (and up is +z), the picture is mirrored and +y is at the
left: set `JoltWorldParam.RightHanded` to 1 so that cars steer the way the player expects. If your game has z pointing *down* (gravity `(0, 0, 9.81)`) or uses y as up, nothing else
is needed: characters and vehicles stand against gravity. `JoltWorldParam.UpX` to `UpZ` say it yourself.

**Units are metres.** A person is 1.8 high, a box 1 wide. Jolt works well for things between 0.1 and 10 metres and speeds up to 500 m/s. If your game is drawn in pixels, say how
many make a metre *before anything else*: `jolt_set_units(32)`. All lengths, speeds, forces and defaults are then in your units; `gravity_z` is still yours to give: `-9.81 * 32`
(a `JoltWorldDef` without it gets that by itself). Keep the world within some kilometres of the origin: numbers are 32-bit, and 10 km away they only have steps of 1 mm.

Mass is in kilograms. Unless you say otherwise a body has the weight of its volume in water (`JoltShapeParam.Density` 1000): a box of 1 m weighs a tonne.

**Angles are degrees, and the three of `matrix_build`.** `matrix_build(t.x, t.y, t.z, t.rx, t.ry, t.rz, 1, 1, 1)` with a `jolt_body_get_transform` is the body's matrix. Turning
speeds, torques, hinges and twists go the same way: `jolt_body_set_turn(b, 0, 0, 90)` makes `rz` grow by 90 a second. Positive angles turn as `image_angle` and `direction` do, so a thing
that should look where it goes has `rz = point_direction(0, 0, velocity_x, velocity_y)`. `dcos` and `dsin` go the other way round in a room whose y points down:
`rz = -darctan2(velocity_y, velocity_x)`.

## Time

```gml
// Step
jolt_world_update(world, delta_time / 1000000);
```

That runs as many steps of 1/60 s as have passed (`JoltWorldParam.StepRate`), so the game plays the same at 30, 60 or 144 frames per second. What you read afterwards (matrices,
`jolt_body_get_transform`, characters) lies between the last two steps, so it moves smoothly; that shows things up to 1/60 s late. `JoltWorldParam.Interpolate` 0 turns it off.
Time that would need more than `MaxSteps` (5) steps is dropped: the game then goes slower instead of freezing.

Forces (`jolt_body_force`, `jolt_body_float`, `jolt_soft_wind`) and moving platforms (`jolt_body_move_to`) belong into every step, not every frame:

```gml
jolt_world_update_with(world, delta_time / 1000000, function(_seconds)
{
    jolt_body_move_to(lift, 0, 0, lift_height(), 0, 0, 0, _seconds);
});
```

Games with their own fixed steps, such as network games, call `jolt_world_step(world, 1 / 60)`.

## Bodies and shapes

A **shape** is a form, a **body** is a thing in the world with a shape. Any number of bodies may share one shape; do share it, it saves time and memory. A shape may be destroyed as
soon as its bodies are made.

| Body | |
|---|---|
| `JoltBody.Static` | ground, walls. Costs nothing while nobody touches it |
| `JoltBody.Kinematic` | lifts, doors: goes where you say (`jolt_body_move_to`, or a velocity), pushes others, is never pushed |
| `JoltBody.Dynamic` | falls, rolls, is pushed |

```gml
box = jolt_shape_create_box(1, 1, 1, -1);
crate = jolt_body_create(world, box, JoltBody.Dynamic, x, y, 5, 0, 0, 0);
ball = jolt_body_create_def(world, { shape: sphere, x: 3, z: 8, mass: 2, bounce: 0.6, user: real(id), slot: 4, bullet: true });
```

- **Level geometry:** `jolt_shape_create_mesh_vbuff(vertex_buffer, stride)` takes a vertex buffer that is not frozen yet. Meshes and height fields are for static and kinematic bodies.
  A height field stores each height in one byte, between the lowest and the highest of the few corners around it: a cliff of 20 units is right to 0.04 units, gentle ground far better.
  Triangles have a front; bodies and rays pass through the back. If things fall through, give `flip = true`.
- **Moving things** need solid shapes: box, sphere, capsule, cylinder, hull, or a compound of several (`jolt_shape_create_compound`). A hull is the convex shape around points: a chair
  becomes a block, so build it from five boxes.
- **Ground:** `jolt_shape_create_heightfield` from a buffer of heights. **Worlds of blocks:** `jolt_shape_create_blocks` from a buffer of block numbers.
- **Large meshes** take time to build (about half a second per million triangles on a fast computer, several times that on phones). Keep the result: `jolt_shape_write`, and `jolt_shape_read` when the game starts.
- `JoltBodyParam.Bullet` 1 for things so fast or thin that they would pass through a wall between two steps.
- `JoltBodyParam.InternalEdges` 1 for balls and wheels that roll over meshes and trip over the edges between triangles.
- Change a body with `jolt_body_set`, read it with `jolt_body_get`. Pushing: `jolt_body_impulse` (once), `jolt_body_force` (during a step).
- Bodies at rest fall asleep and cost nothing. Moving or destroying something wakes what lies on it.

## Drawing

**One call for all transforms.** On Android a call into an extension costs about 0.05 ms, so asking 500 bodies one by one takes longer than the physics. Give each body a *slot*: the number of
its matrix in a buffer.

```gml
// Create
matrices = jolt_buffer_create(1000 * 64);
batch = new JoltBatch(box);                                       // the picture of the shape; or your own vertex buffer
jolt_body_set(crate, JoltBodyParam.Slot, 7);                      // or slot: 7 in a definition, or first_slot of jolt_body_create_many

// Step, after the update
jolt_world_write_matrices(world, matrices, 0, 0, false);          // false: only what moved

// Draw, with a 3D camera
jolt_shader_begin(0.4, 0.3, -1);                                  // where the sunlight goes
batch.draw(matrices, 0, 1000);                                    // slots 0 to 999, 32 in one draw call
jolt_shader_end();
```

- 16 numbers per slot, in GameMaker's order: `matrix_set(matrix_world, jolt_matrix(matrices, 7))` draws one thing your own way. For your own shader pass them with
  `shader_set_uniform_f_buffer`; `shd_jolt` shows how.
- `JoltBodyParam.ScaleX` to `ScaleZ` make the picture larger than the model, for bodies of different sizes that share one vertex buffer.
- Slots of destroyed or disabled bodies become zeros: nothing is drawn there. Use them again.
- Wheels of vehicles (`JoltWheelParam.Slot`), characters and the parts of ragdolls have slots too.
- **Instances** that should follow their body: `user: real(id)` in the definition and `jolt_world_sync(world)` after the update. It sets `x, y, z, rx, ry, rz` of every instance that moved, in one call.
- **Shadows:** a `JoltShadow`; the demo uses it.
- **What is wrong?** `jolt_world_draw(world)` draws the physics itself.

## Who collides with whom

`Layer` says what a body is, `Mask` what it collides with: 30 bits each. Two bodies collide when each one's mask has a layer of the other.

```gml
#macro LAYER_GROUND 1
#macro LAYER_PLAYER 2
#macro LAYER_SHOT 4
jolt_body_set(shot, JoltBodyParam.Layer, LAYER_SHOT);
jolt_body_set(shot, JoltBodyParam.Mask, ~(LAYER_SHOT | LAYER_PLAYER)); // not with other shots, not with players
```

Bodies of the same `Group` (above 0) never collide: the parts of one machine. `jolt_body_set_collision(a, b, false)` is for a single pair. Bodies joined by a constraint don't collide
unless `JoltConstraintParam.Collide` is 1. Static bodies never collide with static or kinematic ones.

A **sensor** (`JoltBodyParam.Sensor` 1) only notices: give it `JoltEvents.Touch`, and `jolt_body_read_touching` says who is inside.

## Events

Bodies make events when you ask: `jolt_body_set(body, JoltBodyParam.Events, JoltEvents.Touch)`. One of the two is enough.

```gml
jolt_world_each_event(world, function(_e)               // right after the update, in the same frame
{
    if (_e.kind == JoltEvent.Begin && _e.hit_speed > 4) audio_play_sound(snd_bump, 1, false);
});
```

`jolt_world_on_contact(world, callback)` calls a function instead, one frame later, as GameMaker does with callbacks of extensions. An event has both bodies, their `User` numbers, the place, the
normal from a to b and how fast they hit. `Break` comes when a constraint broke.

## Questions

```gml
var _hit = jolt_raycast(world, x, y, z, dx * 100, dy * 100, dz * 100, -1, me, 0); // the vector is the whole way
if (_hit != undefined) effect(_hit.x, _hit.y, _hit.z, _hit.body);
```

`jolt_raycast_many` asks many rays in one call. `jolt_shapecast` moves a shape along and finds the first thing it meets, `jolt_overlap` finds what a shape touches, `jolt_overlap_sphere` what is in a
blast. Those that find several write records of 56 bytes: `jolt_hits_to_array(jolt_scratch(...), count)` makes structs of them. Questions see the world as it is after the last step.

## Constraints

Places and axes are given in the world, at the moment the constraint is made. `b = 0` fixes a body to the world.

| | |
|---|---|
| `fixed` | glue |
| `point`, `cone`, `swing_twist` | ball joints: free, with a limit, like a shoulder |
| `distance` | a rod, a rope (minimum 0), a spring (`LimitFrequency`) |
| `hinge` | doors, wheels, wrecking balls |
| `slider` | drawers, lifts |
| `six_dof` | every direction by itself |
| `pulley`, `gear`, `rack`, `path` | machines, rails |

A **motor** drives a hinge, a slider, a path or an axis: `Motor` to `JoltMotor.Speed` with `MotorSpeed`, or to `JoltMotor.Position` with `MotorTarget`. `BreakForce` and `BreakTorque` let it break.

## Characters

```gml
player = jolt_character_create(world, { x: 2, y: 3, z: 0, height: 1.8, radius: 0.3, jump_speed: 5, slot: 0 });
// Step, before the update
jolt_character_move(player, _dx * 5, _dy * 5, 0);       // the speed it wants, until the next call
if (_jump) jolt_character_jump(player);
// Draw
var _p = jolt_character_get_position(player);            // the feet
```

It climbs steps up to `StepHeight`, walks on slopes up to `MaxSlope` and slides down steeper ones, stays on the ground over edges and stairs, rides on lifts and turntables, pushes bodies with
`Strength`, and can be pushed. Jumps forgive: `CoyoteTime` after an edge, `JumpBuffer` before landing. `jolt_character_cut_jump` makes short hops when the button is released. Setting `Height` crouches;
standing up gives `JoltError.NoRoom` under a low roof. `Fly` 1 is for swimming and flying. Others collide with its capsule, find it with rays and get events from it like from any body.

## Vehicles

The body looks along its own +x, its wheels are listed front first.

```gml
var _shape = jolt_shape_create_centered(jolt_shape_create_box(4, 1.8, 0.8, -1), 0, 0, -0.4); // low centre of mass: it doesn't fall over
body = jolt_body_create_def(world, { shape: _shape, z: 1.5, mass: 1500 });
car = jolt_vehicle_create(body, JoltVehicle.Wheels);
jolt_vehicle_add_wheel(car,  1.4, -0.8, -0.1, 0.35, 0.25); // where the suspension is fixed, radius, width
jolt_vehicle_add_wheel(car,  1.4,  0.8, -0.1, 0.35, 0.25); // wheels in front steer
jolt_vehicle_add_wheel(car, -1.4, -0.8, -0.1, 0.35, 0.25); // those behind drive
jolt_vehicle_add_wheel(car, -1.4,  0.8, -0.1, 0.35, 0.25);
// Step
jolt_vehicle_drive(car, _gas, _steer, 0, _hand_brake);     // -1 to 1; right is positive
```

`JoltVehicle.Tracks` is a tank (wheels on each side make a track), `JoltVehicle.Motorcycle` leans into curves. Engine, gears, grip and suspension are `JoltVehicleParam` and `JoltWheelParam`.
`jolt_vehicle_write_wheels` gives the matrices of the wheels, for a picture whose axle is y.

## Ragdolls

`jolt_ragdoll_def_create_human(1.8, 75)` describes a person of 16 parts; `jolt_ragdoll_def_add` builds anything else. `jolt_ragdoll_create` makes its bodies. For a character that is animated and then
falls, write the matrices of the bones into a buffer and call `jolt_ragdoll_set_pose(ragdoll, buffer, 0, 1 / 60)`: the parts start with the speed the animation had. `jolt_ragdoll_follow_pose` pulls
towards a pose with a strength: 0 is limp, 0.3 is dazed. `jolt_ragdoll_read_pose` gives the matrices back for your skinned model.
The parts have `JoltBodyParam.Bullet` on: thin legs would go through the ground after a long fall.

## Soft bodies

Cloth (`jolt_soft_def_create_cloth`, pinned with `jolt_soft_def_pin`), balloons (`_ball` with `JoltBodyParam.Pressure`), jelly (`_cube`; it keeps its shape, and is softer with a larger `JoltSoftParam.Shear` and `Stretch`), or any mesh. `jolt_soft_to_vbuff(body, buffer)` makes a new
vertex buffer every frame, so keep them small: a flag of 12 x 8 points costs little, one of 60 x 60 does not. They collide with everything except each other.

## Threads

Steps use the cores of the machine: on an Apple M1, 2000 boxes in a heap take 2.6 ms instead of 6.6. With the extension GMJobs its threads are used, so that the game has one set of them; without it GMJolt starts its own.
`jolt_set_threads(1)` keeps all work on the game's thread. Browsers always have one. The results are the same, to the last bit, with any number.

## Trouble

- `jolt_last_error()` says what went wrong in the last call.
- **Falls through the floor:** triangles face down (`flip`), too fast (`Bullet`), or thinner than a few cm. Make floors thick boxes where you can.
- **Nothing moves:** is `jolt_world_update` called, with seconds and not microseconds?
- **Slow, as if on the moon:** the game is in pixels and `jolt_set_units` is missing.
- **Stacks wobble, heavy on light:** keep the ratio below 1 to 10, or raise `SubSteps`.
- **Data behind a copied part changes, only in browsers:** GameMaker's `buffer_copy` copies to the end of the source there. `jolt_buffer_copy` copies what you ask for.
- **Nothing is drawn into a surface, only in browsers:** it is still set as a texture of the shader. `JoltShadow` takes care of its own map.
- `JoltError.LimitReached`: more bodies than `max_bodies` (4096 unless you say so).
