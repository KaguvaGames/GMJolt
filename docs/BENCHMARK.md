# Benchmark

Made by page 3 of the demo (`scr_jt_bench`), in GameMaker's VM, runtime 2024.14.4.268, 2026-12-13. YYC was not measured. Milliseconds; the machines had other work at the same time: trust the sizes, not the digits.

| | Mac mini M1 | iOS simulator (M1) | Android emulator (M1) | HTML5, Edge | Windows PC, very busy |
|---|---|---|---|---|---|
| a step with 500 boxes in a heap, 1 thread | 1.0 | 1.2 | 1.2 | 5.5 | 11 |
| a step with 2000 boxes, 1 thread | 6.5 | 7.6 | 7.6 | 47 | 75 |
| the same with threads | 2.8 (7) | 4.0 (4) | 4.7 (2) | - | 22 (7) |
| 1000 matrices in one call, `jolt_world_write_matrices` | 0.017 | 0.035 | 0.13 | 0.1 | 0.2 |
| 1000 `matrix_build` in GML, to compare | 0.26 | 0.32 | 1.4 | 1.3 | 5.6 |
| 1000 positions and angles one by one, `jolt_body_get_transform` | 2.2 | 12 | **81** | 8.3 | 46 |
| 1000 heights one by one, `jolt_body_get` | 0.15 | 9.4 | **187** | 0.4 | 3.8 |
| 1000 rays one by one, `jolt_raycast` | 4.0 | 9.5 | **334** | 17 | 68 |
| 1000 rays in one call, `jolt_raycast_many` | 0.22 | 0.26 | 0.39 | 1.5 | 1.7 |
| keeping a state of 1000 boxes, 559 KB | 0.86 | 1.0 | 5.4 | 8.3 | 8.4 |
| going back to it | 0.38 | 0.46 | 1.4 | 2.0 | 4.5 |
| back 8 steps and forward again | 12 | 20 | 48 | 140 | 91 |

The Windows PC did builds for other projects meanwhile; plain GML was 20 times slower on it than on the Mac too. In the Ubuntu machine that runs inside it the numbers were twice as large again, so they are left out.

On a real Pixel 9 (2026-12-22): 500 boxes 1.5 ms, 2000 boxes 9.7 ms (4.3 with 4 threads), 1000 matrices in one call 0.17 ms against 77 ms one call at a time, 1000 rays in one call 0.53 ms against 81 ms, rollback of 8 steps 21 ms.

What this says:

- **Ask for everything at once.** A call for each body is what costs, not the physics: on Android one call takes 0.08 to 0.3 ms, so 100 of them are half a frame. One call brings the matrices of 1000 bodies in a tenth of a millisecond.
- The matrices come faster than GML could build them from positions and angles.
- Bodies that sleep cost almost nothing. These heaps are awake.
- Threads pay off from some hundred moving bodies on.
- Rollback: 8 steps with 1000 boxes fit in a frame on a fast machine. Keep the worlds of online games small: a few dozen bodies take a fraction of a millisecond.

## The same on every platform: what it costs

`tests/run.sh bench`, C++ alone, 4000 boxes in a tower, Mac mini M1, calm, the same three times:

| | 1 thread | 7 threads |
|---|---|---|
| as shipped, the same to the last bit everywhere | 10.2 ms | 3.7 ms |
| without it | 9.8 ms | 3.6 ms |

4 %, so there is no switch for it. On PC processors it was not measured.
