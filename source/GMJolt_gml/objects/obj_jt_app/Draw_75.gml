/// @desc Pictures for the autotest: after the GUI is drawn
if (film != "")
{
    if (record_frame >= film_from && (record_frame - film_from) mod film_every == 0)
    {
        if (!surface_exists(film_out)) film_out = surface_create(1920, 1080);
        surface_set_target(film_out);
        gpu_set_blendenable(false);
        gpu_set_texfilter(true);
        draw_surface_stretched(application_surface, 0, 0, 1920, 1080);
        gpu_set_blendenable(true);
        surface_reset_target();
        surface_save(film_out, $"film/{string_replace_all(string_format(record_frame, 5, 0), " ", "0")}.png");
        show_debug_message($"JT FILM {record_frame}: {fps_real} fps, physics {scene.ms} ms, {jolt_world_get(scene.world, JoltWorldParam.MovingBodies)} of {jolt_world_get(scene.world, JoltWorldParam.Bodies)} bodies move");
    }
    if (++record_frame > film_to) game_end();
    exit;
}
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
