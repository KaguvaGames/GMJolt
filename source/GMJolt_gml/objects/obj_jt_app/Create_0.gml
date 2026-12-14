/// The demo's controller: shows one page at a time, and runs the autotest
names = ["F1 Playground", "F2 Tests", "F3 Benchmark"];
page = -1;
scene = undefined;
bench = undefined;
draw_set_font(-1);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);
surface_resize(application_surface, DEMO_W, DEMO_H);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page == 0) scene = new DemoScene(autotest);
    else if (_page == 1) { if (!variable_global_exists("jt_state") || global.jt_state.done) jt_start(); }
    else if (bench == undefined || bench.done) bench = new JoltBench();
};

// Unattended run: GMJOLT_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, pictures of the world, the
// benchmark, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMJOLT_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [1, 0, 2];
turn = -1;
shots = 0;
shot = "";
hold = false;
still = 0;
frames = 0;
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"JT: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmjolt_autotest_log.txt");
        if (variable_global_exists("jt_state")) for (var _i = 0; _i < array_length(global.jt_state.lines); _i++) file_text_write_string(_f, global.jt_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
else open_page(0);
