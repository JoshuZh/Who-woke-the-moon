shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never, depth_test_disabled, blend_mix;
stencil_mode read, compare_equal, 1;          // the second pass: seen through your own shots
#include "res://art/skybeam.gdshaderinc"
