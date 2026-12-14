// The benchmark: what physics costs a frame. Every number is the median of several runs, on the game's own thread. One task
// per frame, so that the window goes on.

function JoltBench() constructor
{
    lines = [];
    done = false;
    task = 0;
    matrices = jolt_buffer_create(2000 * 64);
    rays = jolt_buffer_create(1000 * 24);
    hits = jolt_buffer_create(1000 * 56);
    for (var _i = 0; _i < 1000; _i++)
    {
        buffer_poke(rays, _i * 24, buffer_f32, (_i mod 40) - 20);
        buffer_poke(rays, _i * 24 + 4, buffer_f32, (_i div 40) - 12);
        buffer_poke(rays, _i * 24 + 8, buffer_f32, 60);
        buffer_poke(rays, _i * 24 + 20, buffer_f32, -70);
    }
    world = 0;
    bodies = [];

    /// A heap of boxes that fell down
    static build = function(_count)
    {
        jolt_destroy_all();
        world = jolt_world_create(0, 0, -9.81);
        var _floor = jolt_shape_create_box(200, 200, 2, -1), _box = jolt_shape_create_box(1, 1, 1, -1);
        jolt_body_create(world, _floor, JoltBody.Static, 0, 0, -1, 0, 0, 0);
        bodies = [];
        for (var _i = 0; _i < _count; _i++)
        {
            var _b = jolt_body_create(world, _box, JoltBody.Dynamic, (_i mod 10) * 1.3 + (_i div 100) * 0.1, ((_i div 10) mod 10) * 1.3, 1 + (_i div 100) * 1.2, 0, 0, _i);
            jolt_body_set(_b, JoltBodyParam.Slot, _i);
            jolt_body_set(_b, JoltBodyParam.AllowSleep, 0);
            array_push(bodies, _b);
        }
        repeat (90) jolt_world_step(world, 1 / 60);
    };
    /// Milliseconds of one call, the median of `runs`
    static measure = function(_runs, _function)
    {
        var _times = [];
        for (var _i = 0; _i < _runs; _i++)
        {
            var _t = get_timer();
            _function();
            array_push(_times, (get_timer() - _t) / 1000);
        }
        array_sort(_times, true);
        return _times[_runs div 2];
    };
    static tell = function(_what, _ms, _more = "") { array_push(lines, $"{string_format(_ms, 8, 3)} ms  {_what}{_more}"); show_debug_message("JT: BENCH " + array_last(lines)); };

    static one_step = function() { jolt_world_step(world, 1 / 60); };
    tasks = [
        function()
        {
            jolt_set_threads(1);
            build(500);
            tell("a step with 500 boxes in a heap, 1 thread", measure(40, one_step));
            build(2000);
            tell("a step with 2000 boxes in a heap, 1 thread", measure(20, one_step));
        },
        function()
        {
            jolt_set_threads(-1);
            build(2000);
            tell("a step with 2000 boxes in a heap", measure(20, one_step), $", {jolt_world_get(world, JoltWorldParam.Threads)} threads");
            build(1000);
        },
        function()
        {
            tell("1000 positions and angles, one call for each (jolt_body_get_transform)", measure(10, function() { for (var _i = 0; _i < 1000; _i++) jolt_body_get_transform(bodies[_i]); }));
            tell("1000 heights, one call for each (jolt_body_get)", measure(10, function() { for (var _i = 0; _i < 1000; _i++) jolt_body_get(bodies[_i], JoltBodyParam.Z); }));
            tell("1000 matrices in one call (jolt_world_write_matrices)", measure(20, function() { jolt_world_write_matrices(world, matrices, 0, 0, true); }));
            tell("1000 matrix_build in GML, to compare", measure(10, function() { for (var _i = 0; _i < 1000; _i++) matrix_build(_i, 1, 2, 10, 20, 30, 1, 1, 1); }));
        },
        function()
        {
            tell("1000 rays, one call for each (jolt_raycast)", measure(5, function()
            {
                for (var _i = 0; _i < 1000; _i++) jolt_raycast(world, (_i mod 40) - 20, (_i div 40) - 12, 60, 0, 0, -70, -1, 0, 0);
            }));
            tell("1000 rays in one call (jolt_raycast_many)", measure(10, function() { jolt_raycast_many(world, rays, 0, 1000, -1, 0, 0, hits, 0); }));
        },
        function()
        {
            states = [];
            var _ms = measure(10, function() { array_push(states, jolt_world_save(world)); });
            tell("keeping a state of 1000 boxes (jolt_world_save)", _ms, $", {jolt_state_count_bytes(states[0]) div 1024} KB");
            tell("going back to it (jolt_world_restore)", measure(10, function() { jolt_world_restore(world, states[0]); }));
            tell("going back 8 steps and forward again, as rollback netcode does", measure(5, function() { jolt_world_restore(world, states[0]); repeat (8) jolt_world_step(world, 1 / 60); }));
            for (var _i = 0; _i < array_length(states); _i++) jolt_state_destroy(states[_i]);
        }
    ];

    static step = function()
    {
        if (done) return;
        if (task < array_length(tasks)) { var _f = tasks[task++]; _f(); return; }
        jolt_destroy_all();
        buffer_delete(matrices);
        buffer_delete(rays);
        buffer_delete(hits);
        done = true;
    };
    static draw = function()
    {
        for (var _i = 0; _i < array_length(lines); _i++) demo_text(24, 100 + _i * 30, lines[_i], #c9d6e2, 1.2);
        if (!done) demo_text(24, 100 + array_length(lines) * 30, "measuring...", #f2cc8f, 1.2);
    };
}
