# The same on every machine: lockstep, rollback, replays

Two worlds that were built by the same calls in the same order and stepped the same number of times with the same length are **the same to the last bit**, on every platform GMJolt runs on: Windows, macOS
(Apple and Intel), Linux, Android, iOS and browsers, with any number of threads. GMJolt uses Jolt's cross-platform deterministic build for that.

`jolt_world_hash(world)` gives 16 letters for everything that moves. Compare them between players now and then: different letters mean the games have drifted apart.

What your game has to do:

- Use `jolt_world_step(world, 1 / 60)`, with a number of steps all players agree on. `jolt_world_update` with `delta_time` gives every player other steps.
- Do the same calls in the same order. Not "for each instance", whose order may differ, but by player number or by the order in which things were made.
- Give the same numbers. `dsin`, `sqrt`, `power` and the like may differ in the last bit between platforms: send the players' *input* as whole numbers, or round before using a result:
  `round(dcos(angle) * 4096) / 4096`.
- Don't use `random()` unless all have the same seed and draw in the same order.

## Rollback

```gml
// every step
states[tick mod 16] = jolt_world_save(world);               // free the one that was there with jolt_state_destroy
apply_input(inputs[tick]);
jolt_world_step(world, 1 / 60);
tick++;

// the input of another player for `when` came late
jolt_world_restore(world, states[when mod 16]);
for (var _t = when; _t < tick; _t++)
{
    if (_t > when) { jolt_state_destroy(states[_t mod 16]); states[_t mod 16] = jolt_world_save(world); }
    apply_input(inputs[_t]);
    jolt_world_step(world, 1 / 60);
}
```

A state has bodies, speeds, contacts, constraints with their motors and limits, characters, vehicles, ragdolls and soft bodies, everything you set on them, and what exists: things destroyed since then come back with the
same numbers, newer ones disappear. Things that were made again after a restore by the same calls get the same numbers as the first time.

Not in a state: shapes and changes of height fields, settings of the world (`jolt_world_set`), and what your game keeps itself.

After a restore the matrices, `jolt_world_each_moved` and `jolt_world_sync` report everything that jumped. Events are made again by the steps that are played again: play sounds only for steps that are new.

## A player who joins

The new player builds the level with the same calls, then gets a state as bytes: `jolt_state_count_bytes`, `jolt_state_write`, and there `jolt_state_read` and `jolt_world_restore`. **Both worlds must hold the same
bodies, constraints and so on, made in the same order.** The bytes are checked against damage, not against malice: take them from your own server.
