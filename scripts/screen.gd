extends RefCounted
## Internal game resolution. To change it, edit it here AND in
## Project Settings > Display > Window (viewport width/height and window size).
## Integer scales at 1080p: 384x216 (5x), 480x270 (4x), 640x360 (3x).
## The game prints a warning in the console if the two values differ.

const WIDTH := 480
const HEIGHT := 270
const SIZE := Vector2(WIDTH, HEIGHT)
