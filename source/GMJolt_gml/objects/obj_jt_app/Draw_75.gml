/// @desc Pictures for the autotest: after the GUI is drawn
if (record && scene != undefined)
{
    if (record_frame & 1) screen_save(game_save_id + $"show/{show_kind}_{string_replace_all(string_format(record_frame div 2, 4, 0), " ", "0")}.png");
    if (++record_frame >= (show_kind == 0 ? 780 : 600))
    {
        record_frame = 0;
        if (++show_kind > 1) game_end(); else open_page(3);
    }
}
if (shot != "")
{
    show_debug_message($"JT: shot {shot} .");
    if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmjolt_autotest_{shot}.png");
    shot = "";
}
