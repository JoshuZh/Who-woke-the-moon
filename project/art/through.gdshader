shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never, blend_mix;
// Your hero again, in its own colours: only where a crowd or a wall is in front, so you never lose yourself.
#define THROUGH
#include "res://art/creature.gdshaderinc"
