/// The demo's controller: shows one page at a time, and runs the autotest
names = ["F1 Showcase", "F2 Playground", "F3 Tests", "F4 Benchmark"];
tabs = [3, 0, 1, 2]; // the pages behind them
show_kind = 0;
global.jt_look = demo_small() ? 0 : 1; // the showcase's look (Q): 0 simple, 1 quick, 2 full; films always have the full one
looks = ["simple", "quick", "full"];
slow = 0; // seconds that a page of the showcase was slow
shows = ["Dominoes", "Castle", "Race", "Rope bridge", "Stairs", "Soft things", "Robot", "Marble machine", "Ten thousand", "Two worlds"]; // the pages of the showcase
make_show = function(_kind, _auto)
{
    switch (_kind)
    {
        case 0: case 1: return new ShowScene(_kind, _auto);
        case 2: return new ToyRace(_auto);
        case 3: return new ToyBridge(_auto);
        case 4: return new ToyFigures(_auto);
        case 5: return new ToySoft(_auto);
        case 6: return new ToyRobot(_auto);
        case 7: return new ToyMachine(_auto);
        case 8: return new ToyFlood(_auto);
        case 9: return new ToyTwins(_auto);
    }
};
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
    slow = 0;
    // the showcase is drawn at twice the size and made smaller, for smooth edges
    var _big = _page == 3 && show_kind < 2 && global.jt_look > 0 && !demo_small() ? 2 : 1; // the toys do that themselves
    if (film != "") surface_resize(application_surface, 1920 * _big, 1080 * _big);
    else surface_resize(application_surface, DEMO_W * _big, DEMO_H * _big);
    gpu_set_texfilter(_big == 2);
    if (_page == 3) scene = make_show(show_kind, autotest || record);
    else if (_page == 0) scene = new DemoScene(autotest);
    else if (_page == 1) { if (!variable_global_exists("jt_state") || global.jt_state.done) jt_start(); }
    else if (bench == undefined || bench.done) bench = new JoltBench();
};

// Unattended run: GMJOLT_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, pictures of the world, the
// benchmark, then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMJOLT_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [1, 0, 3, 2];
// GMJOLT_SHOW=1: both scenes of the showcase as pictures, 30 for a second, in the folder show
record = os_browser == browser_not_a_browser && environment_get_variable("GMJOLT_SHOW") != "";
// GMJOLT_FILM=<page>:<first frame>:<last frame>:<every>: a page at 1920 x 1080, 60 pictures for a second, in the folder film
film = os_browser == browser_not_a_browser ? environment_get_variable("GMJOLT_FILM") : "";
if (film != "")
{
    var _w = string_split(film, ":");
    film_from = real(_w[1]);
    film_to = real(_w[2]);
    film_every = real(_w[3]);
    show_kind = real(_w[0]);
    record = true;
    film_out = -1;
}
if (record) global.jt_look = 2;
record_frame = 0;
page_lines = []; // how fast the pages of the showcase are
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
else open_page(3);
