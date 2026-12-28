shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never, depth_test_disabled, blend_mix;
stencil_mode read, compare_not_equal, 2;
// A thin bright line round your hero, over everything, for as long as the screen is full.
#define THROUGH
#define HALO
#include "res://art/creature.gdshaderinc"
