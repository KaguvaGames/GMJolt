if (film != "" && (record_frame < film_from || (record_frame - film_from) mod film_every != 0)) exit; // not a picture that is kept
if (scene != undefined) scene.draw_world(); else draw_clear(#18202a);
