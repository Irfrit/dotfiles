-- Keep the mouse cursor locked to the game window so it can't escape onto
-- other monitors while a Steam game is running fullscreen.
o.window("steam_app_.*", { confine_pointer = true })
