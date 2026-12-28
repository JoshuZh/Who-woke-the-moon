shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never, depth_test_disabled, blend_mix;
stencil_mode read, compare_not_equal, 2;
// Under the bright line a wider dark one: you stand out on pale ground too.
#define THROUGH
#define HALO
#define DARK
#include "res://art/creature.gdshaderinc"
