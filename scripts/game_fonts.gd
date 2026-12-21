extends RefCounted
## Silkscreen pixel fonts. Regular is the project's default font (see theme/game_theme.tres, set in
## Project Settings > GUI > Theme > Custom). It is only drawn correctly at size 8, or multiples of 8.
## Text drawn from code (draw_string) does not use the theme, so it takes the font from here.

const REGULAR := preload("res://fonts/Silkscreen/Silkscreen-Regular.ttf")
const BOLD := preload("res://fonts/Silkscreen/Silkscreen-Bold.ttf")
const BASE_SIZE := 8
