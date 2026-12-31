if (scene != undefined) scene.draw();
if (record) exit;
if (page == 3)
{
    demo_text(24, DEMO_H - 40, "< P", #e8d5b0, 1.4);
    demo_text(DEMO_W - 150, DEMO_H - 40, "next: N >", #e8d5b0, 1.4);
    demo_text(DEMO_W / 2 - 60, DEMO_H - 40, $"{show_kind + 1} / {array_length(shows)}  {shows[show_kind]}", #e8d5b0, 1.4);
    if (!demo_small()) demo_text(DEMO_W - 190, 56, $"Q: look ({looks[global.jt_look]})", #e8d5b0);
    if (slow > 3 && global.jt_look > 0) demo_text(DEMO_W / 2 - 170, 86, "Slow on this computer? Press Q for the simple look", c_white, 1.2);
}
for (var _i = 0; _i < 4; _i++)
{
    var _w = DEMO_W / 4, _x = _i * _w;
    draw_set_color(tabs[_i] == page ? #2f6f8f : #26313d);
    draw_rectangle(_x + 2, 4, _x + _w - 3, 40, false);
    demo_text(_x + 14, 13, names[_i]);
}
if (!jolt_is_ready()) { demo_text(24, 60, "loading..."); exit; }
if (page == 1)
{
    var _t = global.jt_state, _n = array_length(_t.lines);
    demo_text(24, 56, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = max(0, _n - 27); _i < _n; _i++) demo_text(24, 96 + (_i - max(0, _n - 27)) * 22, _t.lines[_i], #c9d6e2);
}
if (page == 2) { demo_text(24, 56, "What it costs", c_white, 1.4); bench.draw(); }
