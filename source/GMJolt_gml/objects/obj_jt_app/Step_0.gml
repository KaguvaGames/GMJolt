/// @desc Pages and the autotest
if (!jolt_is_ready()) exit; // a browser that loads the WebAssembly part late
if (!autotest)
{
    for (var _i = 0; _i < 3; _i++) if (keyboard_check_pressed(vk_f1 + _i)) open_page(_i);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / 3), 0, 2));
}
else
{
    if (still > 0) { still--; exit; }
    frames++;
    if (turn < 0 && frames < 30) exit; // let the window appear
    var _over = turn < 0 || (page == 1 && global.jt_state.done && frames > 5) || (page == 2 && bench.done);
    if (page == 0)
    {
        // one picture after the other
        if (frames == 1) when = demo_place(scene, shots);
        if (frames == when)
        {
            shot = $"scene{shots + 1}";
            if (os_browser != browser_not_a_browser) still = 30; // the picture is taken from outside, some time later
        }
        if (frames == when + 2) { shots++; frames = 0; _over = shots >= DEMO_SHOTS; }
    }
    if (_over)
    {
        if (page > 0)
        {
            if (!hold) { hold = true; shot = page == 1 ? "tests" : "benchmark"; exit; } // one more frame for the picture
            hold = false;
        }
        turn++;
        frames = 0;
        if (turn < array_length(order)) open_page(order[turn]);
        else
        {
            var _t = global.jt_state, _text = $"{jolt_get_version()} on os {os_type}, browser {os_browser}\n", _result = _t.failed == 0 ? "PASS" : "FAIL";
            for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
            for (var _i = 0; _i < array_length(bench.lines); _i++) _text += "BENCH " + bench.lines[_i] + "\n";
            _text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
            show_debug_message($"JT: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
            autotest = false;
            if (os_browser == browser_not_a_browser)
            {
                var _f = file_text_open_write("gmjolt_autotest_log.txt");
                file_text_write_string(_f, _text);
                file_text_close(_f);
                game_end();
            }
            exit;
        }
    }
}
if (scene != undefined) scene.step();
if (page == 1) jt_step();
if (page == 2 && !bench.done) bench.step();
