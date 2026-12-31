/// @desc Pages and the autotest
if (!jolt_is_ready()) exit; // a browser that loads the WebAssembly part late
if (!autotest)
{
    for (var _i = 0; _i < 4; _i++) if (keyboard_check_pressed(vk_f1 + _i)) open_page(tabs[_i]);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(tabs[clamp(device_mouse_x_to_gui(0) div (DEMO_W / 4), 0, 3)]);
    if (page == 3 && !record)
    {
        var _next = keyboard_check_pressed(ord("N")) - keyboard_check_pressed(ord("P"));
        if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > DEMO_H - 60)
        {
            var _mx = device_mouse_x_to_gui(0);
            if (_mx > DEMO_W - 190) _next = 1;
            else if (_mx < 190) _next = -1;
        }
        if (_next != 0) { show_kind = (show_kind + _next + array_length(shows)) mod array_length(shows); open_page(3); }
        if (keyboard_check_pressed(ord("R"))) open_page(3);
        if (keyboard_check_pressed(ord("Q"))) { global.jt_look = (global.jt_look + 1) mod 3; open_page(3); } // quick, full (for a fast graphics card), simple
        slow = fps < 25 ? slow + delta_time / 1000000 : 0;
    }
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
    if (page == 3)
    {
        // a picture in the middle of each scene (early in a browser: without a graphics card it draws less than one a second)
        var _when = os_browser == browser_not_a_browser ? 300 : 20;
        if (frames == 60) show_since = get_timer();
        if (frames == _when && _when > 60) array_push(page_lines, $"page {show_kind + 1}, {looks[global.jt_look]} look: {string_format((_when - 60) * 1000000 / (get_timer() - show_since), 0, 1)} frames for a second, physics {scene.ms} ms");
        if (frames == _when)
        {
            shot = $"show{show_kind + 1}" + (global.jt_look == 0 && !demo_small() && os_browser == browser_not_a_browser ? "_simple" : "");
            if (os_browser != browser_not_a_browser) still = 30;
        }
        if (frames == _when + 2)
        {
            if (show_kind < (os_browser != browser_not_a_browser || demo_small() ? 1 : array_length(shows) - 1)) { show_kind++; frames = 0; open_page(3); }
            else if (global.jt_look == 1 && os_browser == browser_not_a_browser) { global.jt_look = 0; show_kind = 0; frames = 0; open_page(3); } // once more, simple
            else { show_kind = 0; _over = true; }
        }
    }
    if (_over)
    {
        if (page == 1 || page == 2)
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
            for (var _i = 0; _i < array_length(page_lines); _i++) _text += "SHOW " + page_lines[_i] + "\n";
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
