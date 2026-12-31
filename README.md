# GMJolt

![A castle of 2,799 bricks under fire, in the demo](docs/castle.jpg)

3D physics for GameMaker: [Jolt Physics](https://github.com/jrouwe/JoltPhysics) 5.7.0, the engine of Horizon Forbidden West and Death Stranding 2. Every function starts with `jolt_`.

- **Bodies:** static, kinematic and dynamic; boxes, balls, capsules, cylinders, cones, convex hulls, triangle meshes, height fields, worlds of blocks and compounds, from buffers and vertex buffers.
- **Joints and motors:** hinges, sliders, ropes, springs, ball joints, gears, pulleys, rails; they can break.
- **A character** that climbs steps, slides down steep slopes, rides on lifts and pushes crates. **Vehicles:** cars, tanks, motorcycles. **Ragdolls. Cloth, balloons and jelly.**
- **Questions:** rays, moving shapes, overlaps; thousands in one call. Sensors and contact events.
- **Fast from GML:** all transforms come in one buffer, as matrices ready to draw, smooth at any frame rate. 32 bodies per draw call with the shader that comes with it.
- **The same on every platform, to the last bit:** saving and restoring the world for [rollback netcode and replays](docs/NETWORK.md).

```gml
// Create
world = jolt_world_create(0, 0, -9.81);                                              // z goes up, units are metres
var _ground = jolt_shape_create_box(100, 100, 2, -1), _box = jolt_shape_create_box(1, 1, 1, -1);
jolt_body_create(world, _ground, JoltBody.Static, 0, 0, -1, 0, 0, 0);
for (var _i = 0; _i < 500; _i++)
{
    var _b = jolt_body_create(world, _box, JoltBody.Dynamic, random(10), random(10), 2 + _i * 0.3, random(360), random(360), 0);
    jolt_body_set(_b, JoltBodyParam.Slot, _i);                                       // its matrix in the buffer
}
matrices = jolt_buffer_create(500 * 64);
batch = new JoltBatch(_box);

// Step
jolt_world_update(world, delta_time / 1000000);
jolt_world_write_matrices(world, matrices, 0, 0, false);

// Draw, with a 3D camera
jolt_shader_begin(0.4, 0.3, -1);
batch.draw(matrices, 0, 500);
jolt_shader_end();
```

Instances can follow their bodies instead: `jolt_world_sync(world)` sets `x, y, z, rx, ry, rz` of all that moved. **[The guide](docs/GUIDE.md)** explains the rest: axes, units and angles first.

## When to use it

**A good choice for:**

- 3D games with falling boxes, cars, ragdolls, ropes or cloth, which GameMaker's own 2D physics can't do.
- 3D characters that climb steps, ride on lifts and push crates.
- Online games with rollback: the physics can be saved and restored, and every tested platform gave the same result.

**Better with something else:**

- 2D games: GMBox2D3 is made for them, and GameMaker's built-in physics needs no extension.
- A player who only walks through a 3D level made of boxes: the walker in GMTrenchBroom does it in plain GML.
- Web games where every KB counts: it adds 530 KB to the download, and phone browsers were not tested.

## Status

2026-12-13. The self-test makes 468 checks and ends with a hash of a world with boxes, a character, a car, a ragdoll and cloth; it was the same on every platform below.

| | Runs | Not tried |
|---|---|---|
| Windows x64 | self-test, demo | a processor without SSE4.2 |
| macOS | self-test and demo on an M1 | Intel Macs (the library has both) |
| Linux x64 | self-test in an Ubuntu 24.04 virtual machine, library built for 22.04 | |
| HTML5 | self-test (468 passed, 0 failed, 2026-12-31), and the demo played with keys and mouse, in Edge: all ten pages of the showcase in the simple and the quick look, no script or shader errors | Firefox, Safari, phone browsers |
| Android | self-test on a real Pixel 9 (Android 17), 468 checks, same hash, in 36 s; self-test and demo in an Android 15 emulator, arm64 | other phones; the 32-bit and x86_64 libraries are only built |
| iOS 15 and later | self-test on a real iPhone 13 (iOS 27.2), 468 checks, same hash, and in the simulator | older iPhones |

All of it in GameMaker's VM, runtime 2024.14.4.268; YYC was not tried. The C++ tests also pass under the address, undefined behaviour and thread sanitizers.

## Speed

Milliseconds on a Mac mini M1, in GameMaker's VM:

| | |
|---|---|
| a step with 2000 boxes in a heap, all awake | 6.5, with 7 threads 2.8 |
| the matrices of 1000 bodies, one call | 0.017 (`matrix_build` in GML: 0.26) |
| 1000 rays, one call | 0.22 (one by one: 4.0) |
| keeping a state of 1000 boxes, going back to it | 0.86, 0.38 |

On Android every call into an extension is expensive, 0.08 to 0.3 ms: read everything with one call.

More, and how it was measured: [docs/BENCHMARK.md](docs/BENCHMARK.md).

## Files to copy

The extensions `GMJolt` and `ExtensionCore`, the scripts `GMJolt_API`, `GMJolt_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`, and the shader `shd_jolt` if you draw with `JoltBatch`.
`GMJolt_Tools` is needed: it runs the callbacks. For GMJobs, GMglTF, GMVoxel and GMTerrain see [docs/BRIDGES.md](docs/BRIDGES.md).

## Things to know

- **Processors:** on Windows, Linux and Intel Macs the library needs SSE4.2 and popcnt, which every PC processor since 2009 (Intel) and 2011 (AMD) has. Without them `jolt_is_ready()` is meant to be
  false and every call to return 0; that was not tried on such a PC. AVX is not needed. ARM: every 64-bit processor, and 32-bit ones with NEON.
- **HTML5:** 530 KB more to download (gzipped), one thread, WebAssembly with SIMD: Chrome and Edge 91, Firefox 89, Safari 16.4 and later. Only Edge was tested.
- Meshes and height fields can't move by physics (only as kinematic bodies).
- Soft bodies don't collide with each other.
- A world has at most 1,000,000 bodies, a game 64 worlds. Numbers are 32-bit: stay within some kilometres of the origin.

## Demo

[source/GMJolt_gml/GMJolt.yyp](source/GMJolt_gml/GMJolt.yyp): F1 the showcase, ten pages (N or the lower right corner: the next one, P: the one before, R: start again, Q: another look); F2 a playground with a wall, a hanging bridge, a lift, a wrecking ball, a car, ragdolls, cloth and a character; F3 the self-test, F4 the benchmark.

| Page | What it shows | Play |
| --- | --- | --- |
| Dominoes, Castle | 2,304 dominoes in a spiral; 2,799 bricks to shoot at | click: shoot |
| Race | a vehicle with an engine and wheels jumps through a wall of blocks | arrows or touch: drive, space: hand brake |
| Rope bridge | constraints with a `BreakForce`: it swings, carries marbles, and breaks | space: push, click: an iron ball |
| Stairs | ragdolls: wooden figures | click: one more figure |
| Soft things | soft bodies: cloth, a balloon, jelly | click: a marble |
| Robot | a character that climbs steps, rides a lift and pushes crates | arrows or touch: walk, space: jump |
| Marble machine | hinges with a motor, gears, a pulley, a pendulum | space: let the pendulum go, click: a marble |
| Ten thousand | 10,164 balls at once (2,016 on phones and in browsers) | click: a blast |
| Two worlds | two worlds that stay equal to the last bit, wound back with saved states | space: a ball in both, hold B or touch the left side: back in time |

On a Mac mini M1 the physics of the falling castle takes 6.1 ms or less in 95 of 100 frames. The look of the first two pages is the shader `shd_jt_show`, that of the others `shd_jt_toy` and `shd_jt_lens` (with a `_live` and a `_simple` copy) and the script `scr_jt_kit`, all part of the demo: copy them if you like them.

The showcase has three looks, and Q changes between them. It never changes by itself: below 25 frames a second it only says that Q has a simpler one.

| Look | What it draws | Mac mini M1 | PC with an Intel HD Graphics 630 |
| --- | --- | --- | --- |
| Quick (at the start) | soft shadows, blur in the distance | 40 to 60 fps, ten thousand 20 | 9 to 28 fps, ten thousand 5 |
| Simple (at the start on phones and in browsers) | fewer samples for shadows and mirrors, smaller shadow maps, no blur | 50 to 60 fps, ten thousand 25 | 28 to 60 fps, dominoes 14, castle 17, ten thousand 6 |
| Full | more samples for each pixel, for a fast graphics card and for films | not playable: about 1 picture a second at 1920 x 1080 | not measured |

In Edge on the same Intel HD Graphics 630 the simple look had 48 to 61 fps in the race, the bridge, the soft things and the marble machine, 33 on the stairs, 20 to 52 with the robot, about 30 with the dominoes,
18 to 32 with the 2,016 balls, 16 to 18 with the two worlds and 12 to 14 in the falling castle (2026-12-31, one look at each).

`GMJOLT_SHOW=1` saves the first two pages as pictures, 30 for each second, in the folder `show` of the save folder. `GMJOLT_FILM=<page from 0>:<first frame>:<last frame>:1` saves any page
at 1920 x 1080, 60 for each second, in the folder `film`. It uses the full look and is not real time: the physics moves on 1/60 s for each picture. In a film a script plays (it drives
the car, walks the robot, drops the figures and shoots), the race, the bridge and the castle have moments in slow motion, and the dominoes run at 1.9 times their real speed.

`GMJOLT_AUTOTEST=1`, the argument `-autotest`, or `?autotest=1` in a browser runs everything, writes `gmjolt_autotest_log.txt` and pictures to the save folder, and quits. The log ends with `RESULT=PASS` or
`RESULT=FAIL`.

- Windows: `tools/windows/jt_task.ps1`. macOS: `bash tools/mac/jt_run_mac.sh`. HTML5: `bash tools/web/run_web.sh`. With `QUERY= JT_GPU=1 PLAN=tools/web/plan_pages.json` before it, it plays all ten pages in two looks on the graphics card, with a picture of each. Android: `tools/windows/jt_apk.ps1 -Autotest`.
- C++ alone, with the address, undefined behaviour and thread sanitizers: `tests/run.sh`.

## Building

extgen makes the glue code. Edit `tools/make_spec.py` and `source/src`, then run `bash tools/mac/extgen.sh`, which also puts the fixes for HTML5 and plain structs back.

- Windows `tools/windows/jt_build.ps1`, Linux `tools/linux/jt_build.sh` (in Ubuntu 22.04), macOS preset `macos-release`.
- Android `tools/windows/jt_android.ps1 -Root <repo> -Ndk <NDK r27+>`, iOS `tools/mac/jt_ios_build.sh`, HTML5 `tools/web/build_wasm.sh`.
- The demo's project files are written by `tools/gen_demo_yy.py`.

Jolt is in `source/third_party/jolt`, unchanged. Where it came from, and its checksum, is in `VERSION.txt` there.

## Support

GMJolt is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMJolt: free to use, also in games you sell. Your game's credits must say "Uses GMJolt by Kaguva". See [LICENSE](LICENSE).
Jolt Physics: MIT, © 2021 Jorrit Rouwe; its text is in the same file. Ship Jolt's with your game.
